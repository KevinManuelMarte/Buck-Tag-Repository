-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-------------MODULES

-------------EVENTS
const GameOver_Event: RemoteEvent = ReplicatedStorage.Shared.Events.GameOver

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer

------------FUNCTIONS

const function GameOver() 
    for i, player in Players:GetPlayers() do    

        if (not player.Character) then continue end
        if (player == LocalPlayer) then continue end

        for i, instance  in player.Character:GetChildren() do
            if (instance:IsA("Highlight")) then instance:Destroy() end  
        end 

    end
end

-------------MODULE
const GameOverModule = {}

function GameOverModule:Init()
    GameOver_Event.OnClientEvent:Connect(GameOver)
end

return GameOverModule