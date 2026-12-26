-------------SERVICES
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-------------MODULES

-------------EVENTS
const CreatePlayerEffect = ReplicatedStorage.Shared.Events.Misc.CreatePlayerEffect 

-------------VARIABLES

-------------MODULE
const PlayerEffectsManager = {}

function PlayerEffectsManager:Init()
    CreatePlayerEffect.OnServerEvent:Connect(function(Player: Player, EffectName: "DoubleJump", Position: Vector3)
        CreatePlayerEffect:FireAllClients(Player, EffectName, Position)
    end)
end 

return PlayerEffectsManager