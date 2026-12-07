
--========================================================
-- UNIVERSAL SCRIPT INTELLIGENCE X1
-- PUBLIC CLIENT OBSERVER
-- Version: 1.0
--========================================================
-- INSTALL:
-- StarterPlayer > StarterPlayerScripts
--
-- SAFE:
-- Tidak mengubah map.
-- Tidak menghapus objek.
-- Tidak membaca source script.
-- Tidak menjalankan RemoteFunction.
--========================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--========================================================
-- CONFIG
--========================================================

local CONFIG = {
    Title = "USI X1",
    MaxObjects = 12000,
    MaxLogs = 100,
    ScanDelay = 0.15,
    Theme = Color3.fromRGB(15, 17, 23),
    Panel = Color3.fromRGB(25, 28, 37),
    Accent = Color3.fromRGB(0, 190, 255),
    Text = Color3.fromRGB(240, 244, 255),
    Muted = Color3.fromRGB(145, 155, 175),
}

local scanData = {
    Objects = 0,
    Scripts = 0,
    Remotes = 0,
    RemoteEvents = 0,
    RemoteFunctions = 0,
    GUIs = 0,
    Logs = {},
    Inventory = {},
    LastScan = "Belum dipindai",
}

local monitoring = false
local monitored = {}
local currentTab = "DASHBOARD"

--========================================================
-- GUI CREATION
--========================================================

local old = playerGui:FindFirstChild("USI_X1")
if old then
    old:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "USI_X1"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.Parent = playerGui

local scale = Instance.new("UIScale")
scale.Scale = 1
scale.Parent = gui

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local width = camera.ViewportSize.X
    scale.Scale = math.clamp(width / 650, 0.65, 1)
end

updateScale()

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

local function create(class, properties, parent)
    local obj = Instance.new(class)

    for key, value in pairs(properties) do
        obj[key] = value
    end

    obj.Parent = parent
    return obj
end

local main = create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(570, 430),
    Position = UDim2.new(0.5, -285, 0.5, -215),
    BackgroundColor3 = CONFIG.Theme,
    BorderSizePixel = 0,
}, gui)

create("UICorner", {
    CornerRadius = UDim.new(0, 12)
}, main)

create("UIStroke", {
    Color = CONFIG.Accent,
    Thickness = 1.3,
    Transparency = 0.25,
}, main)

-- TOPBAR

local top = create("Frame", {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = CONFIG.Panel,
    BorderSizePixel = 0,
}, main)

create("UICorner", {
    CornerRadius = UDim.new(0, 12)
}, top)

local title = create("TextLabel", {
    Size = UDim2.new(1, -110, 1, 0),
    Position = UDim2.fromOffset(15, 0),
    BackgroundTransparency = 1,
    Text = "◈ UNIVERSAL SCRIPT INTELLIGENCE",
    TextColor3 = CONFIG.Text,
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, top)

local close = create("TextButton", {
    Size = UDim2.fromOffset(35, 32),
    Position = UDim2.new(1, -43, 0, 8),
    BackgroundColor3 = Color3.fromRGB(170, 45, 55),
    Text = "×",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 22,
    Font = Enum.Font.GothamBold,
}, top)

create("UICorner", {
    CornerRadius = UDim.new(0, 7)
}, close)

-- TAB BAR

local tabBar = create("Frame", {
    Position = UDim2.fromOffset(10, 58),
    Size = UDim2.new(1, -20, 0, 36),
    BackgroundTransparency = 1,
}, main)

local tabLayout = create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, tabBar)

local content = create("ScrollingFrame", {
    Position = UDim2.fromOffset(10, 103),
    Size = UDim2.new(1, -20, 1, -113),
    BackgroundColor3 = CONFIG.Panel,
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, main)

create("UICorner", {
    CornerRadius = UDim.new(0, 8)
}, content)

create("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingBottom = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 10),
    PaddingRight = UDim.new(0, 10),
}, content)

local contentLayout = create("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, content)

local function clearContent()
    for _, item in ipairs(content:GetChildren()) do
        if item:IsA("GuiObject") then
            item:Destroy()
        end
    end
end

local function addText(text, height, color)
    return create("TextLabel", {
        Size = UDim2.new(1, -8, 0, height or 30),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or CONFIG.Text,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, content)
end

local function addButton(text, callback)
    local button = create("TextButton", {
        Size = UDim2.new(1, -8, 0, 38),
        BackgroundColor3 = Color3.fromRGB(25, 110, 155),
        Text = text,
        TextColor3 = CONFIG.Text,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
    }, content)

    create("UICorner", {
        CornerRadius = UDim.new(0, 7)
    }, button)

    button.Activated:Connect(callback)
    return button
end

--========================================================
-- SCANNER ENGINE
--========================================================

local function scanGame()
    scanData.Objects = 0
    scanData.Scripts = 0
    scanData.Remotes = 0
    scanData.RemoteEvents = 0
    scanData.RemoteFunctions = 0
    scanData.GUIs = 0
    scanData.Inventory = {}

    local descendants = game:GetDescendants()

    for index, obj in ipairs(descendants) do
        if index > CONFIG.MaxObjects then
            break
        end

        scanData.Objects += 1

        local class = obj.ClassName

        if obj:IsA("LuaSourceContainer") then
            scanData.Scripts += 1

            table.insert(scanData.Inventory, {
                Name = obj.Name,
                Class = class,
                Path = obj:GetFullName(),
            })

        elseif obj:IsA("RemoteEvent") then
            scanData.Remotes += 1
            scanData.RemoteEvents += 1

        elseif obj:IsA("RemoteFunction") then
            scanData.Remotes += 1
            scanData.RemoteFunctions += 1

        elseif obj:IsA("ScreenGui") or obj:IsA("BillboardGui") then
            scanData.GUIs += 1
        end

        if index % 500 == 0 then
            task.wait()
        end
    end

    scanData.LastScan = os.date("%H:%M:%S")
end

--========================================================
-- REMOTE EVENT MONITOR
--========================================================

local function addLog(message)
    table.insert(scanData.Logs, 1,
        os.date("%H:%M:%S") .. " | " .. tostring(message)
    )

    while #scanData.Logs > CONFIG.MaxLogs do
        table.remove(scanData.Logs)
    end
end

local function monitorRemotes()
    local count = 0

    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") and not monitored[obj] then
            monitored[obj] = true

            obj.OnClientEvent:Connect(function(...)
                local args = {...}
                local details = {}

                for i = 1, math.min(#args, 5) do
                    local value = args[i]
                    local kind = typeof(value)

                    if kind == "Instance" then
                        details[i] = value:GetFullName()
                    else
                        details[i] = tostring(value)
                    end
                end

                addLog(
                    "RECEIVED: " .. obj:GetFullName()
                    .. " | Args: " .. table.concat(details, ", ")
                )
            end)

            count += 1
        end
    end

    addLog("Monitoring terpasang pada " .. count .. " RemoteEvent baru.")
end

--========================================================
-- DASHBOARD
--========================================================

local function dashboard()
    clearContent()

    addText("USI X1 / CLIENT INTELLIGENCE", 30, CONFIG.Accent)
    addText("Status: PUBLIC CLIENT OBSERVER", 25, CONFIG.Muted)

    addText("OBJECT INVENTORY: " .. scanData.Objects)
    addText("SCRIPT METADATA: " .. scanData.Scripts)
    addText("REMOTE OBJECTS: " .. scanData.Remotes)
    addText("REMOTE EVENTS: " .. scanData.RemoteEvents)
    addText("REMOTE FUNCTIONS: " .. scanData.RemoteFunctions)
    addText("GUI COMPONENTS: " .. scanData.GUIs)

    addText("Last Scan: " .. scanData.LastScan, 25, CONFIG.Muted)

    addButton("⟳ SCAN ALL", function()
        addLog("Memulai pemindaian...")

        task.spawn(function()
            scanGame()
            monitorRemotes()
            dashboard()
        end)
    end)

    addButton("▶ START LIVE MONITOR", function()
        monitorRemotes()
        monitoring = true
        addLog("Live monitor aktif.")
        dashboard()
    end)

    addButton("■ STOP MONITOR STATUS", function()
        monitoring = false
        addLog("Status monitoring dinonaktifkan. Koneksi event yang sudah dibuat tetap aktif sampai GUI ditutup.")
        dashboard()
    end)
end

--========================================================
-- REMOTE INSPECTOR
--========================================================

local function remoteTab()
    clearContent()

    addText("REMOTE DETECTOR", 30, CONFIG.Accent)
    addText("Remote yang ditemukan di ReplicatedStorage:")

    local found = 0

    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            found += 1
            addText(
                "[" .. obj.ClassName .. "] " .. obj:GetFullName(),
                34
            )
        end
    end

    if found == 0 then
        addText("Tidak ada remote yang ditemukan.")
    end

    addText("Total: " .. found, 25, CONFIG.Accent)
end

--========================================================
-- SCRIPT INVENTORY
--========================================================

local function scriptTab()
    clearContent()

    addText("SCRIPT INVENTORY", 30, CONFIG.Accent)
    addText("Hanya nama, kelas, dan lokasi yang terlihat client.")
    addText("Source code tidak dibaca.", 25, CONFIG.Muted)

    for _, item in ipairs(scanData.Inventory) do
        addText(
            item.Class .. " | " .. item.Name
            .. "\n" .. item.Path,
            48
        )
    end

    if #scanData.Inventory == 0 then
        addText("Tekan SCAN ALL terlebih dahulu.")
    end
end

--========================================================
-- LIVE LOG
--========================================================

local function logTab()
    clearContent()

    addText("LIVE EVENT LOG", 30, CONFIG.Accent)

    if #scanData.Logs == 0 then
        addText("Belum ada event yang diterima.")
    end

    for _, message in ipairs(scanData.Logs) do
        addText(message, 42, CONFIG.Muted)
    end

    addButton("CLEAR LOG", function()
        table.clear(scanData.Logs)
        logTab()
    end)
end

--========================================================
-- GUI INSPECTOR
--========================================================

local function guiTab()
    clearContent()

    addText("GUI INSPECTOR", 30, CONFIG.Accent)

    local found = 0

    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("GuiObject") then
            found += 1

            addText(
                obj.ClassName .. " | " .. obj.Name
                .. "\n" .. obj:GetFullName(),
                42
            )
        end
    end

    addText("GUI Objects: " .. found, 25, CONFIG.Accent)
end

--========================================================
-- SECURITY REPORT
--========================================================

local function reportTab()
    clearContent()

    addText("SECURITY & ACCESS REPORT", 30, CONFIG.Accent)

    addText("CLIENT ACCESS: ACTIVE")
    addText("SERVER SOURCE ACCESS: BLOCKED")
    addText("SERVER STORAGE ACCESS: RESTRICTED")
    addText("DATASTORE ACCESS: NOT AVAILABLE")
    addText("REMOTE INVOCATION: DISABLED")
    addText("MAP MODIFICATION: DISABLED")

    addText("ANALYSIS NOTES", 25, CONFIG.Accent)
    addText("• Client-visible objects can be inventoried.")
    addText("• RemoteEvent messages received by this client can be logged.")
    addText("• RemoteFunction calls are not intercepted.")
    addText("• Hidden server scripts cannot be inspected.")
    addText("• Findings are observations, not proof of vulnerabilities.")
end

--========================================================
-- TAB SYSTEM
--========================================================

local tabs = {
    "DASHBOARD",
    "REMOTES",
    "SCRIPTS",
    "LIVE LOG",
    "GUI",
    "REPORT",
}

local function openTab(name)
    currentTab = name

    if name == "DASHBOARD" then
        dashboard()
    elseif name == "REMOTES" then
        remoteTab()
    elseif name == "SCRIPTS" then
        scriptTab()
    elseif name == "LIVE LOG" then
        logTab()
    elseif name == "GUI" then
        guiTab()
    elseif name == "REPORT" then
        reportTab()
    end
end

for index, name in ipairs(tabs) do
    local button = create("TextButton", {
        Size = UDim2.fromOffset(85, 34),
        BackgroundColor3 = CONFIG.Panel,
        Text = name,
        TextColor3 = CONFIG.Text,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        LayoutOrder = index,
    }, tabBar)

    create("UICorner", {
        CornerRadius = UDim.new(0, 6)
    }, button)

    button.Activated:Connect(function()
        openTab(name)
    end)
end

--========================================================
-- DRAG SUPPORT
--========================================================

local dragging = false
local dragStart
local startPosition

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

--========================================================
-- CLOSE
--========================================================

close.Activated:Connect(function()
    gui:Destroy()
end)

--========================================================
-- INITIALIZE
--========================================================

openTab("DASHBOARD")

task.spawn(function()
    scanGame()
    monitorRemotes()

    if gui.Parent then
        openTab(currentTab)
    end
end)

print("[USI X1] Universal Script Intelligence loaded.")
