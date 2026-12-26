-------------SERVICES

-------------MODULES

-------------EVENTS

-------------VARIABLES
const GamemodesManagers = {
    ["FALLING FLOOR"] = require("@self/FallingFloor"),
    ["PAINT THE FLOOR"] = require("@self/PaintTheFloor"),
    ["PROP HUNT"] = require("@self/PropHunt")
}

local CurrentGamemodeManager

-------------MODULE
const GamemodesManager = {}

function GamemodesManager:StartGamemodeManager(Gamemode: string)
    CurrentGamemodeManager = GamemodesManagers[Gamemode]

    if (not CurrentGamemodeManager) then return end 
    CurrentGamemodeManager:StartGamemode()
end 

function GamemodesManager:StopGamemodeManager()
    if (not CurrentGamemodeManager) then return end 
    CurrentGamemodeManager:StopGamemode()
end 

return GamemodesManager