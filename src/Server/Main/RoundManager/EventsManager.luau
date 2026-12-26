local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Events = require(ReplicatedStorage.Shared.ModuleScripts.Libraries.chrono.Shared.Events)
-------------SERVICES

-------------MODULES

-------------EVENTS

-------------VARIABLES
const EventsFolder = script.Parent.Events
const EventsModules: {ModuleScript} = EventsFolder:GetChildren()

local CurrentEvent_Module = nil

-------------MODULE
const EventsManager = {}

function EventsManager:StartRandomEvent()

    CurrentEvent_Module = require(EventsModules[math.random(1, #EventsModules)])
    CurrentEvent_Module:StartEvent()
end

function EventsManager:StopCurrentEvent()
    if (CurrentEvent_Module) then 
        CurrentEvent_Module:StopEvent()
    end
end

return EventsManager