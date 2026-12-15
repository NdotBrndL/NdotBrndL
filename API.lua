local Players = game:GetService("Players")
local AvatarEditorService = game:GetService("AvatarEditorService")

local player = Players.LocalPlayer
local button = script.Parent

button.Activated:Connect(function()
    local character = player.Character or player.CharacterAdded:Wait()
    local humanoid = character:WaitForChild("Humanoid")

    local description = humanoid:GetAppliedDescription()

    AvatarEditorService:PromptCreateOutfit(
        description,
        humanoid.RigType
    )
end)

AvatarEditorService.PromptCreateOutfitCompleted:Connect(
    function(result, failureType)
        print("Hasil:", result)
        print("Keterangan:", failureType)
    end
)
