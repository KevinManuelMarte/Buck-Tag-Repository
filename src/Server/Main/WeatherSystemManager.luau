-------------SERVICES
const GameLighting = game:GetService("Lighting")
-------------MODULES

-------------EVENTS

-------------VARIABLES


-------------MODULE
const WeatherSystem = {}

--This "weather system" is just a day and night cycle lmao
function WeatherSystem:Init()
    task.defer(function() 
        while task.wait(1) do 
            GameLighting.ClockTime += 0.01
        end
    end)
end

return WeatherSystem