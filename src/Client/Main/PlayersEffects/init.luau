-------------SERVICES
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TweenService = game:GetService("TweenService")

-------------MODULES
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")

-------------EVENTS
const CreatePlayerEffect = ReplicatedStorage.Shared.Events.Misc.CreatePlayerEffect 

-------------VARIABLES
const DoubleJumpEffectPart = ReplicatedStorage.Shared.Assets.DoubleJumpEffectPart
const DashCooldownEffectPartic = ReplicatedStorage.Client.Assets.DashCooldownPartic

-------------MODULE
const PlayerEffects = {}

function PlayerEffects:Init()
    CreatePlayerEffect.OnClientEvent:Connect(function(Player: Player, EffectName: "DoubleJump", Position: Vector3)
        const Character: typeof(ReplicatedStorage.Shared.Assets.ChickenChar) = Player.Character

        if (not Character) then return end 
        if (not Character.PrimaryPart) then return end 

        if (EffectName == "DoubleJump") then
            const CharacterPosition = Character:GetPivot().Position

            const BottomPosition = CharacterPosition - Vector3.new(0, 2 , 0)

            const CloudParticlePart = DoubleJumpEffectPart:Clone()
            CloudParticlePart.Position = BottomPosition
            CloudParticlePart.Parent = workspace

            CloudParticlePart.DoubleJumpParticle:Emit(20)
            MiscUtility:CreateAndPlaySound("DoubleJump", nil, BottomPosition)
        
            task.delay(5, function()
                CloudParticlePart:Destroy()
            end)
        elseif (EffectName == "DashUsed") then 
            const DashTrail = Character.HumanoidRootPart.DashTrail
            DashTrail.Enabled = true 

            task.delay(0.3, function()
                DashTrail.Enabled = false
            end)
        elseif (EffectName == "StartSprint") then 
            Character.Head.Running_Sweat.Enabled = true 
        elseif (EffectName == "StopSprint") then 
            Character.Head.Running_Sweat.Enabled = false
        end 

    end)
end 

return PlayerEffects