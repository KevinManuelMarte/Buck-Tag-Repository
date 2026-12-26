-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-------------MODULES


-------------EVENTS
const TeleportPlayer: RemoteEvent = ReplicatedStorage.Shared.Events.TeleportPlayer

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer

-------------FUNCTIONS
local function GetLocalCharacterHRP() : BasePart?
    if (not LocalPlayer.Character) then LocalPlayer.CharacterAdded:Wait() end 

    return LocalPlayer.Character.PrimaryPart
end
-------------MODULE
const TeleportHandler = {}

function TeleportHandler:Init()
    --If you are wondering why we teleport locally instead of in the server, its because it has less delay and is less prone to bugs
    --due to chrono not correctly teleporting players that are laggy when done server-side
    TeleportPlayer.OnClientEvent:Connect(function(TeleportPosition: Vector3)
        const LocalHRP: BasePart? = GetLocalCharacterHRP()

        if (not LocalHRP) then return end

        LocalHRP.CFrame = CFrame.new(TeleportPosition)
    end)
end 

return TeleportHandler