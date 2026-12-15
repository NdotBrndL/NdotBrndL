
-- NDOT AUTO SAVE OUTFIT
-- R15 / R6 Compatible
-- Client Side

local Players = game:GetService("Players")
local AvatarEditorService = game:GetService("AvatarEditorService")

local player = Players.LocalPlayer

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "NDOT_AutoSaveOutfit"
gui.ResetOnSpawn = false

local button = Instance.new("TextButton")
button.Name = "SaveOutfit"
button.Size = UDim2.fromOffset(155, 42)
button.Position = UDim2.new(0.5, -77, 0.8, 0)
button.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.TextSize = 14
button.Font = Enum.Font.GothamBold
button.Text = "SAVE OUTFIT"
button.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 9)
corner.Parent = button

gui.Parent = player:WaitForChild("PlayerGui")

-- SAVE FUNCTION
button.Activated:Connect(function()
    local character = player.Character
        or player.CharacterAdded:Wait()

    local humanoid = character:WaitForChild("Humanoid")

    local description = humanoid:GetAppliedDescription()

    button.Text = "OPENING..."

    AvatarEditorService:PromptCreateOutfit(
        description,
        humanoid.RigType
    )

    button.Text = "SAVE OUTFIT"
end)

-- RESULT
AvatarEditorService.PromptCreateOutfitCompleted:Connect(
    function(result, failureType)
        print("NDOT OUTFIT RESULT:", result)
        print("FAILURE TYPE:", failureType)
    end
)
