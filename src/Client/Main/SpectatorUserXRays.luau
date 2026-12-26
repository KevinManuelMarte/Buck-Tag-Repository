-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-------------MODULES

-------------EVENTS
const SpectatorXRays_Event: RemoteEvent = ReplicatedStorage.Shared.Events.SpectatorUserXRays

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer

const PlayerHighlight = ReplicatedStorage.Shared.Assets.PlayerHighlight

------------FUNCTIONS
const function ChangeHighlightOnBombUser (IsBombUser: boolean, Highlight: Highlight) 
    Highlight.FillColor = IsBombUser and Color3.new(1, 0.537255, 0.043137) or Color3.new(0.988235, 0.988235, 0.988235)
    Highlight.OutlineColor = IsBombUser and Color3.new(1, 0.537255, 0.043137) or Color3.new(0.988235, 0.988235, 0.988235)
end

const function SpectatorXRays(Toggle: "Enable" | "Disable") 
    for i, player in Players:GetPlayers() do    

        if (not player.Character) then continue end
        if (not player:GetAttribute("Playing")) then continue end 
        if (player == LocalPlayer) then continue end
        if (player.Character:FindFirstChild("BombUserHighlight")) then continue end
        const Highlight = PlayerHighlight:Clone()
        Highlight.Parent  =  player.Character

        ChangeHighlightOnBombUser(player:GetAttribute("BombUser"), Highlight)

        player:GetAttributeChangedSignal("BombUser"):Connect(function()
            const IsBombUser = player:GetAttribute("BombUser")
            ChangeHighlightOnBombUser(IsBombUser, Highlight)
        end)
        
    end
end

-------------MODULE
const SpectatorXRaysModule = {}

function SpectatorXRaysModule:Init()
    SpectatorXRays_Event.OnClientEvent:Connect(SpectatorXRays)
end

return SpectatorXRaysModule