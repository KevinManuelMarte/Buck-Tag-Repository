-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-------------MODULES
const MiscUtility = require(ReplicatedStorage.Shared.ModuleScripts.Misc.MiscUtility)

-------------EVENTS

-------------VARIABLES
const CurrentMap_Center = workspace.Game.CurrentMap.Center
const Center_Pos: Vector3 = CurrentMap_Center.Position

const LavaPart = ReplicatedStorage.Shared.Assets.Events.LavaPart

local ActiveLavaPart: typeof(LavaPart)

-------------FUNCTION

-------------MODULE
const LavaFloor = {}

local EventEnabled = false  
function LavaFloor:StartEvent()

    if (ActiveLavaPart) then ActiveLavaPart:Destroy() end 

    const NewLavaPart = LavaPart:Clone()
    NewLavaPart:PivotTo(CFrame.new(Center_Pos - Vector3.new(0, 200, 0)))
    NewLavaPart.Parent = workspace
    ActiveLavaPart = NewLavaPart

    task.spawn(function()
        EventEnabled = true 
        while EventEnabled do 
            if (ActiveLavaPart.Position.Y < (Center_Pos + Vector3.new(0, 25, 0)).Y) then
                ActiveLavaPart.CFrame = CFrame.new(ActiveLavaPart.Position + Vector3.new(0, 0.08, 0))
            end 
            

            for i, player in Players:GetPlayers() do 
                if (not player.Character) then continue end 
                if (not player:GetAttribute("Playing")) then continue end 
                const PlayerPos: Vector3 = player.Character:GetPivot().Position

                if ((PlayerPos.Y + 2.5) >= ActiveLavaPart.Position.Y) then continue end 

                const humanoid = player.Character:FindFirstChildWhichIsA("Humanoid")
                if humanoid and humanoid.Health > 0 then 
                    humanoid.Health = 0
                    MiscUtility:CreateAndPlaySound("LavaKill", nil, PlayerPos)
                end 
            end 

            task.wait()
        end 
    end)


end 

function LavaFloor:StopEvent()
    if (not ActiveLavaPart) then return end 
    EventEnabled = false 
    ActiveLavaPart:Destroy()
end 

return LavaFloor