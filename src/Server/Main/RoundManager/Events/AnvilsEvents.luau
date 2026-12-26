-------------SERVICES
const ReplicatedStorage = game:GetService("ReplicatedStorage")


-------------MODULES
const MiscUtility = require(ReplicatedStorage.Shared.ModuleScripts.Misc.MiscUtility)

-------------EVENTS

-------------VARIABLES
const CurrentMap_Center = workspace.Game.CurrentMap.Center
const Center_Pos: Vector3 = CurrentMap_Center.Position

const Anvil = ReplicatedStorage.Shared.Assets.Events.AnvilCollisionHitbox

local EventActive = false
const Anvils = table.create(200)

-------------FUNCTION
const function OnAnvilTouch(Anvil: typeof(Anvil), HitPart: Part)
    --MiscUtility:CreateAndPlaySound("Explosion", Meteorite)


    if (not HitPart.Parent) then return end 
    if (HitPart.Name ~= "PlayerHitbox") then return end 

    const Humanoid = HitPart.Parent:FindFirstChildWhichIsA("Humanoid")

    if (not Humanoid) then return end 
    
    Humanoid.Health = 0

end 

-------------MODULE
const AnvilsEvent = {}

function AnvilsEvent:StartEvent()

    EventActive = true
    task.defer(function()
        while EventActive do 
            const RandomPos: Vector3 = Center_Pos + Vector3.new(math.random(-100, 100), 2000, math.random(-100, 100))

            const NewAnvil = Anvil:Clone()
            NewAnvil.Anchored = true --As there is a weld constraint connecting the anvil hitbox to the anvil mesh,
            --you have to anchor the anvil hitbox first and then deanchor when already in position
            NewAnvil:PivotTo(CFrame.new(RandomPos))
            NewAnvil.CollisionGroup = "EventsObjects"
            NewAnvil.AnvilMesh.CollisionGroup = "EventsObjects"
            NewAnvil.Parent = workspace

            NewAnvil.Anchored = false 

            table.insert(Anvils, NewAnvil)

            local TouchedEvent
            TouchedEvent = NewAnvil.Touched:Connect(function(HitPart: Part)
                task.delay(2, function()
                    if (TouchedEvent) then 
                        Anvil.CanCollide = false
                        Anvil.AnvilMesh.CanCollide = true
                        TouchedEvent:Disconnect()
                    end 
                end)

                OnAnvilTouch(NewAnvil, HitPart)
            end)

            task.wait(5)
        end
    end)
end 

function AnvilsEvent:StopEvent()
    EventActive = false

    for i, anvil in Anvils do 
        anvil:Destroy()
    end 

end 

return AnvilsEvent