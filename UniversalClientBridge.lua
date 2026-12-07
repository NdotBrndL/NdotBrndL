
--========================================================
-- UNIVERSAL CLIENT BRIDGE V2
-- ADVANCED CLIENT DASHBOARD
-- Location: StarterPlayerScripts
--========================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local playerScripts = player:WaitForChild("PlayerScripts")

local CONFIG = {
    NAME = "UniversalClientBridgeV2",
    MAX_LOGS = 60,
    SCAN_DELAY = 0.2,
    DEBUG = true,
}

--========================================================
-- CLEANUP OLD INSTANCE
--========================================================

local oldGui = playerGui:FindFirstChild(CONFIG.NAME)
if oldGui then oldGui:Destroy() end

local oldAPI = playerScripts:FindFirstChild(CONFIG.NAME .. "API")
if oldAPI then oldAPI:Destroy() end

--========================================================
-- CORE DATA
--========================================================

local Bridge = {}

Bridge.Remotes = {}
Bridge.Modules = {}
Bridge.Logs = {}
Bridge.Connections = {}

Bridge.Running = true
Bridge.TotalMessages = 0

local function log(...)
    if CONFIG.DEBUG then
        print("[UCB V2]", ...)
    end
end

local function addLog(message)
    table.insert(Bridge.Logs, 1, {
        Message = tostring(message),
        Time = os.date("%H:%M:%S"),
    })

    while #Bridge.Logs > CONFIG.MAX_LOGS do
        table.remove(Bridge.Logs)
    end
end

--========================================================
-- PUBLIC CLIENT API
--========================================================

local API = Instance.new("Folder")
API.Name = CONFIG.NAME .. "API"
API.Parent = playerScripts

local function makeAPIObject(className, name)
    local object = Instance.new(className)
    object.Name = name
    object.Parent = API
    return object
end

local RemoteDiscovered = makeAPIObject(
    "BindableEvent", "RemoteDiscovered"
)

local RemoteMessage = makeAPIObject(
    "BindableEvent", "RemoteMessage"
)

local ModuleRegistered = makeAPIObject(
    "BindableEvent", "ModuleRegistered"
)

local GetSnapshot = makeAPIObject(
    "BindableFunction", "GetSnapshot"
)

local RegisterModule = makeAPIObject(
    "BindableFunction", "RegisterModule"
)

--========================================================
-- REMOTE INFORMATION
--========================================================

local function getPath(object)
    local parts = {}
    local current = object

    while current and current ~= game do
        table.insert(parts, 1, current.Name)
        current = current.Parent
    end

    return table.concat(parts, ".")
end

local function isRemote(object)
    return object:IsA("RemoteEvent")
        or object:IsA("RemoteFunction")
end

--========================================================
-- DASHBOARD GUI
--========================================================

local gui = Instance.new("ScreenGui")
gui.Name = CONFIG.NAME
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.Parent = playerGui

local scale = Instance.new("UIScale")
scale.Parent = gui

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local viewport = camera.ViewportSize

    scale.Scale = math.clamp(
        math.min(viewport.X / 420, viewport.Y / 600),
        0.65,
        1
    )
end

updateScale()

local main = Instance.new("Frame")
main.Name = "Dashboard"
main.Size = UDim2.fromOffset(360, 470)
main.Position = UDim2.new(0.5, -180, 0.5, -235)
main.BackgroundColor3 = Color3.fromRGB(17, 19, 27)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius =
    UDim.new(0, 14)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(90, 100, 125)
stroke.Transparency = 0.3
stroke.Thickness = 1
stroke.Parent = main

--========================================================
-- TOPBAR
--========================================================

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 55)
top.BackgroundColor3 = Color3.fromRGB(29, 33, 47)
top.BorderSizePixel = 0
top.Parent = main

Instance.new("UICorner", top).CornerRadius =
    UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -65, 1, 0)
title.Position = UDim2.fromOffset(15, 0)
title.BackgroundTransparency = 1
title.Text = "UNIVERSAL BRIDGE V2"
title.TextColor3 = Color3.fromRGB(235, 240, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(38, 34)
close.Position = UDim2.new(1, -48, 0, 10)
close.BackgroundColor3 = Color3.fromRGB(55, 60, 75)
close.Text = "×"
close.TextColor3 = Color3.new(1, 1, 1)
close.TextSize = 22
close.Font = Enum.Font.GothamBold
close.Parent = top

Instance.new("UICorner", close).CornerRadius =
    UDim.new(0, 8)

--========================================================
-- STATUS
--========================================================

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 27)
status.Position = UDim2.fromOffset(12, 63)
status.BackgroundTransparency = 1
status.Text = "● CLIENT ONLINE"
status.TextColor3 = Color3.fromRGB(80, 220, 145)
status.TextSize = 12
status.Font = Enum.Font.GothamBold
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = main

local stats = Instance.new("TextLabel")
stats.Size = UDim2.new(1, -24, 0, 25)
stats.Position = UDim2.fromOffset(12, 91)
stats.BackgroundTransparency = 1
stats.TextColor3 = Color3.fromRGB(180, 190, 210)
stats.TextSize = 11
stats.Font = Enum.Font.Gotham
stats.TextXAlignment = Enum.TextXAlignment.Left
stats.Parent = main

--========================================================
-- TABS
--========================================================

local tabFrame = Instance.new("Frame")
tabFrame.Size = UDim2.new(1, -24, 0, 36)
tabFrame.Position = UDim2.fromOffset(12, 121)
tabFrame.BackgroundTransparency = 1
tabFrame.Parent = main

local function createButton(parent, name, text, position, size)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Text = text
    button.Position = position
    button.Size = size
    button.BackgroundColor3 = Color3.fromRGB(39, 44, 60)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextSize = 11
    button.Font = Enum.Font.GothamBold
    button.Parent = parent

    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 7)

    return button
end

local remoteTab = createButton(
    tabFrame, "RemoteTab", "REMOTES",
    UDim2.fromOffset(0, 0),
    UDim2.new(0.33, -4, 1, 0)
)

local logTab = createButton(
    tabFrame, "LogTab", "LIVE LOG",
    UDim2.new(0.33, 2, 0, 0),
    UDim2.new(0.33, -4, 1, 0)
)

local moduleTab = createButton(
    tabFrame, "ModuleTab", "MODULES",
    UDim2.new(0.66, 4, 0, 0),
    UDim2.new(0.34, -4, 1, 0)
)

--========================================================
-- SEARCH
--========================================================

local search = Instance.new("TextBox")
search.Name = "Search"
search.Size = UDim2.new(1, -24, 0, 34)
search.Position = UDim2.fromOffset(12, 165)
search.BackgroundColor3 = Color3.fromRGB(30, 34, 47)
search.TextColor3 = Color3.new(1, 1, 1)
search.PlaceholderColor3 = Color3.fromRGB(140, 150, 170)
search.PlaceholderText = "Search remote / module..."
search.Text = ""
search.TextSize = 12
search.Font = Enum.Font.Gotham
search.ClearTextOnFocus = false
search.Parent = main

Instance.new("UICorner", search).CornerRadius =
    UDim.new(0, 8)

--========================================================
-- CONTENT LIST
--========================================================

local list = Instance.new("ScrollingFrame")
list.Name = "ContentList"
list.Size = UDim2.new(1, -24, 1, -253)
list.Position = UDim2.fromOffset(12, 207)
list.BackgroundColor3 = Color3.fromRGB(23, 26, 37)
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()
list.Parent = main

Instance.new("UICorner", list).CornerRadius =
    UDim.new(0, 9)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 8)
padding.PaddingBottom = UDim.new(0, 8)
padding.PaddingLeft = UDim.new(0, 8)
padding.PaddingRight = UDim.new(0, 8)
padding.Parent = list

--========================================================
-- BOTTOM BUTTONS
--========================================================

local refresh = createButton(
    main, "Refresh", "REFRESH SCAN",
    UDim2.fromOffset(12, 429),
    UDim2.new(0.5, -18, 0, 29)
)

local toggle = createButton(
    gui, "OpenButton", "UCB V2",
    UDim2.new(1, -115, 0, 80),
    UDim2.fromOffset(100, 38)
)

toggle.Visible = false

--========================================================
-- DISPLAY HELPERS
--========================================================

local currentTab = "REMOTES"

local function clearList()
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("Frame") or child:IsA("TextLabel") then
            child:Destroy()
        end
    end
end

local function createRow(name, detail, color)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -2, 0, 55)
    row.BackgroundColor3 = Color3.fromRGB(36, 41, 55)
    row.BorderSizePixel = 0
    row.Parent = list

    Instance.new("UICorner", row).CornerRadius =
        UDim.new(0, 7)

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, -16, 0, 22)
    nameLabel.Position = UDim2.fromOffset(8, 5)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = name
    nameLabel.TextColor3 = color or Color3.new(1, 1, 1)
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 11
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
    nameLabel.Parent = row

    local detailLabel = Instance.new("TextLabel")
    detailLabel.Size = UDim2.new(1, -16, 0, 20)
    detailLabel.Position = UDim2.fromOffset(8, 28)
    detailLabel.BackgroundTransparency = 1
    detailLabel.Text = detail
    detailLabel.TextColor3 = Color3.fromRGB(160, 170, 190)
    detailLabel.Font = Enum.Font.Gotham
    detailLabel.TextSize = 9
    detailLabel.TextXAlignment = Enum.TextXAlignment.Left
    detailLabel.TextTruncate = Enum.TextTruncate.AtEnd
    detailLabel.Parent = row
end

--========================================================
-- RENDER DASHBOARD
--========================================================

local function render()
    clearList()

    local query = string.lower(search.Text)

    if currentTab == "REMOTES" then
        for remote, info in pairs(Bridge.Remotes) do
            if remote.Parent then
                local text = string.lower(
                    info.Name .. " " .. info.Path
                )

                if query == "" or string.find(text, query, 1, true) then
                    createRow(
                        info.Name,
                        info.Class .. " | " .. info.Path,
                        Color3.fromRGB(100, 190, 255)
                    )
                end
            end
        end

    elseif currentTab == "LOGS" then
        for _, entry in ipairs(Bridge.Logs) do
            if query == "" or string.find(
                string.lower(entry.Message), query, 1, true
            ) then
                createRow(
                    entry.Time,
                    entry.Message,
                    Color3.fromRGB(100, 230, 160)
                )
            end
        end

    elseif currentTab == "MODULES" then
        for name, info in pairs(Bridge.Modules) do
            if query == "" or string.find(
                string.lower(name), query, 1, true
            ) then
                createRow(
                    name,
                    info.Description or "Client module registered",
                    Color3.fromRGB(220, 170, 255)
                )
            end
        end
    end

    local remoteCount = 0
    for remote in pairs(Bridge.Remotes) do
        if remote.Parent then
            remoteCount += 1
        end
    end

    local moduleCount = 0
    for _ in pairs(Bridge.Modules) do
        moduleCount += 1
    end

    stats.Text = string.format(
        "Remotes: %d  |  Modules: %d  |  Messages: %d",
        remoteCount,
        moduleCount,
        Bridge.TotalMessages
    )
end

--========================================================
-- AUTOMATIC REMOTE SCANNER
--========================================================

function Bridge.RegisterRemote(remote)
    if not isRemote(remote) then return end
    if not remote:IsDescendantOf(ReplicatedStorage) then return end
    if Bridge.Remotes[remote] then return end

    local info = {
        Name = remote.Name,
        Path = getPath(remote),
        Class = remote.ClassName,
        Connected = false,
    }

    Bridge.Remotes[remote] = info

    if remote:IsA("RemoteEvent") then
        local connection = remote.OnClientEvent:Connect(function(...)
            Bridge.TotalMessages += 1

            local args = table.pack(...)
            local summary = {}

            for i = 1, math.min(args.n, 4) do
                local value = args[i]
                local kind = typeof(value)

                if kind == "string" or kind == "number"
                    or kind == "boolean" then
                    table.insert(summary, tostring(value))
                else
                    table.insert(summary, "<" .. kind .. ">")
                end
            end

            local message = info.Name .. " received: "
                .. table.concat(summary, ", ")

            addLog(message)
            RemoteMessage:Fire(info, ...)
            render()
        end)

        table.insert(Bridge.Connections, connection)
        info.Connected = true
    end

    addLog("DISCOVERED: " .. info.Path)
    RemoteDiscovered:Fire(info)

    render()
    log("FOUND:", info.Path)
end

function Bridge.Scan()
    local count = 0

    for _, object in ipairs(
        ReplicatedStorage:GetDescendants()
    ) do
        if isRemote(object) then
            Bridge.RegisterRemote(object)
            count += 1
        end
    end

    addLog("SCAN COMPLETE: " .. count .. " REMOTES")
    render()

    return count
end

--========================================================
-- AUTOMATIC MONITOR
--========================================================

table.insert(
    Bridge.Connections,
    ReplicatedStorage.DescendantAdded:Connect(function(object)
        if isRemote(object) then
            task.delay(CONFIG.SCAN_DELAY, function()
                if Bridge.Running then
                    Bridge.RegisterRemote(object)
                end
            end)
        end
    end)
)

table.insert(
    Bridge.Connections,
    ReplicatedStorage.DescendantRemoving:Connect(function(object)
        if Bridge.Remotes[object] then
            Bridge.Remotes[object] = nil
            addLog("REMOTE REMOVED: " .. object.Name)
            render()
        end
    end)
)

--========================================================
-- MODULE REGISTRY
--========================================================

RegisterModule.OnInvoke = function(name, module, description)
    if type(name) ~= "string" or #name == 0 or #name > 80 then
        return false, "Invalid module name"
    end

    if typeof(module) ~= "Instance"
        or not module:IsA("ModuleScript") then
        return false, "Expected ModuleScript"
    end

    Bridge.Modules[name] = {
        Instance = module,
        Description = tostring(description or "Client module"),
    }

    ModuleRegistered:Fire(name)
    addLog("MODULE REGISTERED: " .. name)
    render()

    return true
end

--========================================================
-- SNAPSHOT API
--========================================================

GetSnapshot.OnInvoke = function()
    local result = {
        Player = player.Name,
        RemoteCount = 0,
        ModuleCount = 0,
        TotalMessages = Bridge.TotalMessages,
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

    for name, info in pairs(Bridge.Modules) do
        result.ModuleCount += 1

        table.insert(result.Modules, {
            Name = name,
            Description = info.Description,
        })
    end

    return result
end

--========================================================
-- BUTTON ACTIONS
--========================================================

remoteTab.MouseButton1Click:Connect(function()
    currentTab = "REMOTES"
    render()
end)

logTab.MouseButton1Click:Connect(function()
    currentTab = "LOGS"
    render()
end)

moduleTab.MouseButton1Click:Connect(function()
    currentTab = "MODULES"
    render()
end)

search:GetPropertyChangedSignal("Text"):Connect(render)

refresh.MouseButton1Click:Connect(function()
    Bridge.Scan()
    addLog("MANUAL REFRESH")
    render()
end)

close.MouseButton1Click:Connect(function()
    main.Visible = false
    toggle.Visible = true
end)

toggle.MouseButton1Click:Connect(function()
    main.Visible = true
    toggle.Visible = false
end)

--========================================================
-- VIEWPORT RESPONSIVE
--========================================================

local camera = workspace.CurrentCamera

if camera then
    table.insert(
        Bridge.Connections,
        camera:GetPropertyChangedSignal("ViewportSize"):Connect(
            updateScale
        )
    )
end

--========================================================
-- INITIALIZE
--========================================================

Bridge.Scan()
addLog("UNIVERSAL CLIENT BRIDGE V2 ONLINE")

render()

log("SYSTEM READY")
log("PLAYER:", player.Name)
