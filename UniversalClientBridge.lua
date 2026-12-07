
--==================================================
-- UNIVERSAL CLIENT BRIDGE PRO
-- Automatic Remote Scanner + Connector + Monitor
--==================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
local PlayerScripts = Player:WaitForChild("PlayerScripts")

local CONFIG = {
    NAME = "UniversalClientBridgeAPI",
    SCAN_ON_START = true,
    MONITOR_NEW_REMOTES = true,
    AUTO_LISTEN = true,
    DEBUG = true,
}

local Bridge = {}
Bridge.Remotes = {}
Bridge.Connections = {}
Bridge.Modules = {}

local function log(...)
    if CONFIG.DEBUG then
        print("[UCB PRO]", ...)
    end
end

local function warnLog(...)
    warn("[UCB PRO]", ...)
end

--==================================================
-- API FOLDER
--==================================================

local oldAPI = PlayerScripts:FindFirstChild(CONFIG.NAME)

if oldAPI then
    oldAPI:Destroy()
end

local API = Instance.new("Folder")
API.Name = CONFIG.NAME
API.Parent = PlayerScripts

local function createBindable(className, name)
    local object = Instance.new(className)
    object.Name = name
    object.Parent = API
    return object
end

local RemoteDiscovered = createBindable(
    "BindableEvent", "RemoteDiscovered"
)

local RemoteMessage = createBindable(
    "BindableEvent", "RemoteMessage"
)

local ModuleRegistered = createBindable(
    "BindableEvent", "ModuleRegistered"
)

local GetSnapshot = createBindable(
    "BindableFunction", "GetSnapshot"
)

local SendEvent = createBindable(
    "BindableFunction", "SendEvent"
)

local InvokeFunction = createBindable(
    "BindableFunction", "InvokeFunction"
)

--==================================================
-- REMOTE IDENTIFICATION
--==================================================

local function getPath(object)
    local path = object.Name
    local parent = object.Parent

    while parent and parent ~= ReplicatedStorage do
        path = parent.Name .. "." .. path
        parent = parent.Parent
    end

    return "ReplicatedStorage." .. path
end

local function isValidRemote(object)
    return object:IsA("RemoteEvent")
        or object:IsA("RemoteFunction")
end

--==================================================
-- AUTOMATIC REMOTE CONNECTOR
--==================================================

function Bridge.RegisterRemote(remote)
    if not isValidRemote(remote) then
        return
    end

    if not remote:IsDescendantOf(ReplicatedStorage) then
        return
    end

    if Bridge.Remotes[remote] then
        return
    end

    local info = {
        Name = remote.Name,
        Path = getPath(remote),
        Class = remote.ClassName,
        Instance = remote,
        Connected = false,
    }

    Bridge.Remotes[remote] = info

    -- Listen to server messages
    if CONFIG.AUTO_LISTEN
        and remote:IsA("RemoteEvent") then

        local connection = remote.OnClientEvent:Connect(
            function(...)
                RemoteMessage:Fire(
                    info,
                    ...
                )

                log("SERVER MESSAGE:", info.Path)
            end
        )

        table.insert(Bridge.Connections, connection)
        info.Connected = true
    end

    RemoteDiscovered:Fire(info)

    log("REMOTE FOUND:", info.Path, info.Class)
end

--==================================================
-- AUTOMATIC SCANNER
--==================================================

function Bridge.Scan()
    local count = 0

    for _, object in ipairs(
        ReplicatedStorage:GetDescendants()
    ) do

        if isValidRemote(object) then
            Bridge.RegisterRemote(object)
            count += 1
        end
    end

    log("SCAN COMPLETE:", count, "REMOTES")

    return count
end

--==================================================
-- AUTOMATIC MONITOR
--==================================================

if CONFIG.MONITOR_NEW_REMOTES then
    local connection =
        ReplicatedStorage.DescendantAdded:Connect(
            function(object)

                if isValidRemote(object) then
                    task.defer(function()
                        Bridge.RegisterRemote(object)
                    end)
                end
            end
        )

    table.insert(Bridge.Connections, connection)
end

--==================================================
-- SAFE OUTGOING COMMUNICATION
--==================================================

local function validateRemote(remote, className)
    if typeof(remote) ~= "Instance" then
        return false
    end

    if not remote:IsDescendantOf(ReplicatedStorage) then
        return false
    end

    return remote:IsA(className)
end

-- RemoteEvent: explicit request only
SendEvent.OnInvoke = function(remote, ...)
    if not validateRemote(remote, "RemoteEvent") then
        return false, "Invalid RemoteEvent"
    end

    local success, err = pcall(function()
        remote:FireServer(...)
    end)

    if not success then
        warnLog("SEND ERROR:", err)
        return false, tostring(err)
    end

    return true, "Request sent"
end

-- RemoteFunction: explicit request only
InvokeFunction.OnInvoke = function(remote, ...)
    if not validateRemote(remote, "RemoteFunction") then
        return false, "Invalid RemoteFunction"
    end

    local args = table.pack(...)

    local success, result = pcall(function()
        return remote:InvokeServer(
            table.unpack(args, 1, args.n)
        )
    end)

    if not success then
        warnLog("INVOKE ERROR:", result)
        return false, tostring(result)
    end

    return true, result
end

--==================================================
-- CLIENT MODULE REGISTRY
--==================================================

function Bridge.RegisterModule(name, module)
    if type(name) ~= "string" then
        return false
    end

    Bridge.Modules[name] = module

    ModuleRegistered:Fire(name)

    log("MODULE REGISTERED:", name)

    return true
end

--==================================================
-- SNAPSHOT API
--==================================================

GetSnapshot.OnInvoke = function()
    local result = {
        Player = Player.Name,
        RemoteCount = 0,
        Remotes = {},
        Modules = {},
    }

    for remote, info in pairs(Bridge.Remotes) do
        if remote.Parent then
            result.RemoteCount += 1

            table.insert(result.Remotes, {
                Name = info.Name,
                Path = info.Path,
                Class = info.Class,
                Connected = info.Connected,
            })
        end
    end

    for name in pairs(Bridge.Modules) do
        table.insert(result.Modules, name)
    end

    return result
end

--==================================================
-- START SYSTEM
--==================================================

if CONFIG.SCAN_ON_START then
    Bridge.Scan()
end

log("UNIVERSAL CLIENT BRIDGE READY")
log("PLAYER:", Player.Name)

--==================================================
-- END
--==================================================
