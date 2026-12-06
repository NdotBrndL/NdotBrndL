
--================================--
--       HEIGHT CHANGER PRO
--================================--

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer

local height = 1.0
local MIN_HEIGHT = 0.5
local MAX_HEIGHT = 5.0
local STEP = 0.1

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "HeightChangerPRO"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- MAIN PANEL
local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(280, 235)
main.Position = UDim2.new(0.5, -140, 0.5, -117)
main.BackgroundColor3 = Color3.fromRGB(25, 20, 38)
main.Parent = gui

Instance.new("UICorner", main).CornerRadius =
    UDim.new(0, 14)

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(160, 80, 255)
outline.Thickness = 2
outline.Parent = main

-- TITLE
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 45)
title.BackgroundColor3 = Color3.fromRGB(90, 40, 145)
title.Text = "HEIGHT CHANGER PRO"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.Parent = main

Instance.new("UICorner", title).CornerRadius =
    UDim.new(0, 12)

-- HEIGHT DISPLAY
local display = Instance.new("TextLabel")
display.Size = UDim2.new(1, 0, 0, 40)
display.Position = UDim2.fromOffset(0, 55)
display.BackgroundTransparency = 1
display.TextColor3 = Color3.fromRGB(220, 190, 255)
display.Font = Enum.Font.GothamBold
display.TextSize = 22
display.Parent = main

-- APPLY HEIGHT
local function apply()
    height = math.clamp(
        math.floor(height * 10 + 0.5) / 10,
        MIN_HEIGHT,
        MAX_HEIGHT
    )

    display.Text = string.format(
        "Height: %.1fx", height
    )

    local character = player.Character

    if character then
        pcall(function()
            character:ScaleTo(height)
        end)
    end
end

-- BUTTON CREATOR
local function makeButton(text, x, y, w, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(w, 42)
    b.Position = UDim2.fromOffset(x, y)
    b.BackgroundColor3 = Color3.fromRGB(115, 55, 175)
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextSize = 18
    b.Font = Enum.Font.GothamBold
    b.Parent = main

    Instance.new("UICorner", b).CornerRadius =
        UDim.new(0, 9)

    b.MouseButton1Click:Connect(callback)

    return b
end

-- MINUS
makeButton("-", 20, 110, 65, function()
    height = height - STEP
    apply()
end)

-- PLUS
makeButton("+", 195, 110, 65, function()
    height = height + STEP
    apply()
end)

-- RESET
makeButton("RESET", 85, 170, 110, function()
    height = 1.0
    apply()
end)

-- OPEN / CLOSE
local toggle = Instance.new("TextButton")
toggle.Size = UDim2.fromOffset(102, 42)
toggle.Position = UDim2.new(0, 500, 0, -40)
toggle.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
toggle.Text = "CLOSE"
toggle.TextColor3 = Color3.new(255, 255, 255)
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 15
toggle.Parent = gui

Instance.new("UICorner", toggle).CornerRadius =
    UDim.new(0, 10)

local opened = true

toggle.MouseButton1Click:Connect(function()
    opened = not opened
    main.Visible = opened
    toggle.Text = opened and "CLOSE" or "OPEN"
end)

-- DRAG PANEL
local dragging = false
local dragStart
local startPos

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then

        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
    ) then

        local delta = input.Position - dragStart

        main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- RESPAWN
player.CharacterAdded:Connect(function()
    task.wait(1)
    apply()
end)

apply()

--================================--
--           FINISH
--================================--
