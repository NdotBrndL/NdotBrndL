
-- THE BUNKER | EXECUTION CHECK
-- Diagnostic only. No map changes.

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local side = RunService:IsServer() and "SERVER" or "CLIENT"

print("========== THE BUNKER CHECK ==========")
print("Execution side:", side)
print("PlaceId:", game.PlaceId)
print("JobId:", game.JobId)

if RunService:IsClient() then
    print("Local player:", Players.LocalPlayer.Name)
end

print("======================================")
