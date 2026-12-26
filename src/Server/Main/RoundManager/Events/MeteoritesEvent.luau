-------------SERVICES
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TweenService = game:GetService("TweenService")

-------------MODULES
const MiscUtility = require(ReplicatedStorage.Shared.ModuleScripts.Misc.MiscUtility)

-------------EVENTS

-------------VARIABLES
const CurrentMap_Center = workspace.Game.CurrentMap.Center
const Center_Pos: Vector3 = CurrentMap_Center.Position

const Meteorite = ReplicatedStorage.Shared.Assets.Events.Meteorite
const Meteorite_FallingMarker = ReplicatedStorage.Shared.Assets.Events.Markers.Meteorite_FallingMarker

const MarkerRayParams = RaycastParams.new()
MarkerRayParams.FilterType = Enum.RaycastFilterType.Include
MarkerRayParams:AddToFilter(workspace.Game.CurrentMap.Assets)

const MarkerTransparencyTweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true)

const CreateExplosionVFX_Event: RemoteEvent = ReplicatedStorage.Shared.Events.Misc.CreateExplosionVFX

local EventActive = false

local MeteoritesAssets = {}

-------------FUNCTION
const function OnMeteoriteTouch(Meteorite: typeof(Meteorite), Marker: typeof(Meteorite_FallingMarker)?, HitPart: Part)
    MiscUtility:CreateAndPlaySound("Explosion", Meteorite)
    const Explosion = Instance.new("Explosion")
    Explosion.BlastRadius = 20
    Explosion.BlastPressure = 20
    Explosion.Position = Meteorite.Position
    Explosion.Visible = false 
    Explosion.Parent = workspace


    CreateExplosionVFX_Event:FireAllClients(Meteorite.Position, "Meteorite")
    table.insert(MeteoritesAssets, Meteorite)
    if (Marker) then Marker:Destroy() end


end 

const function CreateMeteoriteFallMarker(MeteoritePos: Vector3): typeof(Meteorite_FallingMarker)?
    const MarkerRay = workspace:Raycast(MeteoritePos, Vector3.new(0, -4000, 0), MarkerRayParams)

    if (MarkerRay) then 
        const NewMarker = Meteorite_FallingMarker:Clone()
        NewMarker.Position = MarkerRay.Position
        NewMarker.Parent = workspace

        const MarkerMeteoriteImageBillBoard = NewMarker.MeteoriteImageBillboard


        const MarkerMeteoriteBillboardTween = TweenService:Create(MarkerMeteoriteImageBillBoard, MarkerTransparencyTweenInfo, {StudsOffset = Vector3.new(0, 5, 0)})

        MarkerMeteoriteBillboardTween:Play()


        NewMarker.Name = "MeteoriteMarker"
        return NewMarker
    end 

    return
end 
-------------MODULE
const MeteoritesEvent = {}

function MeteoritesEvent:StartEvent()
    EventActive = true
    task.defer(function()
        while EventActive do 
            const MeteoritePos = Center_Pos + Vector3.new(math.random(-80, 80), 2000, math.random(-80, 80))

            const NewMeteorite = Meteorite:Clone()
            NewMeteorite.Position = MeteoritePos
            NewMeteorite.Parent = workspace

            const FallMarker = CreateMeteoriteFallMarker(MeteoritePos)
            local TouchedEvent 
            TouchedEvent = NewMeteorite.Touched:Connect(function(HitPart: Part)
                if (not HitPart:IsDescendantOf(workspace.Game.CurrentMap.Assets)) then return end 
                OnMeteoriteTouch(NewMeteorite, FallMarker, HitPart)

                TouchedEvent:Disconnect()
            end)

            task.wait(5)
        end
    end)
end 

function MeteoritesEvent:StopEvent()
    EventActive = false

    for i, asset in MeteoritesAssets do 
        asset:Destroy()
    end 
end 

return MeteoritesEvent