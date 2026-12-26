-------------SERVICES
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const ServerStorage = game:GetService("ServerStorage")
const TweenService = game:GetService("TweenService")

-------------MODULES
const MiscUtility = require(ReplicatedStorage.Shared.ModuleScripts.Misc.MiscUtility)

-------------EVENTS

-------------VARIABLES
const CurrentMap_Center = workspace.Game.CurrentMap.Center
const Center_Pos: Vector3 = CurrentMap_Center.Position

const Tornado = ServerStorage.EventsAssets.TornadoModel_Event

local ActiveTornado: typeof(Tornado)? 

-------------FUNCTION

-------------MODULE
const TornadoEvent = {}

function TornadoEvent:StartEvent()

    print("TORNADO INCOMING")
    if (ActiveTornado) then ActiveTornado:Destroy() end 

    const NewTornado = Tornado:Clone()
    NewTornado:PivotTo(CFrame.new(Center_Pos + Vector3.new(0, 10, 0)))
    NewTornado.Parent = workspace
    
    ActiveTornado = NewTornado

end 

function TornadoEvent:StopEvent()
    if (not ActiveTornado) then return end 

    ActiveTornado:Destroy()
end 

return TornadoEvent