-------------SERVICES
const ReplicatedStorage =  game:GetService("ReplicatedStorage")
const Players = game:GetService("Players")
local Preloaded = game:GetService("Preloaded")

-------------MODULES

-------------EVENTS
const PutPlayerMarkers = ReplicatedStorage.Shared.Events.Misc.PutPlayerMarkers

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer
const MarkerBillboard = ReplicatedStorage.Shared.Assets.MarkerBillBoard
const PlayerMarkerHighlight = ReplicatedStorage.Shared.Assets.PlayerMarkerHighlight

const CreatedMarkers: {[Player]: typeof(MarkerBillboard)} = {}
------------FUNCTION

const function PutMarker (Player: Player, Message: string, Color: Color3) 
    if (not Player:GetAttribute("Playing")) then return end 

    const Character = Player.Character
    if (not Character) then return end 

    const Humanoid = Character:FindFirstChildWhichIsA("Humanoid")
    if (not Humanoid or Humanoid.Health <= 0) then return end 

    const Head: Part? = Character:FindFirstChild("Head")
    if (not Head) then return end 

    --If character gets destroyed then the marker will be aswell and it wont work
    if (CreatedMarkers[Player] and CreatedMarkers[Player].Parent == nil) then 
        CreatedMarkers[Player] = nil
    end 

--[[     const Marker = CreatedMarkers[Player] or MarkerBillboard:Clone()
    Marker.Message.Text = Message
    Marker.Message.TextColor3 = Color
    Marker.MarkerImage.ImageColor3 = Color
    Marker.Parent = Head

    Marker.Enabled = true  ]]
--[[     CreatedMarkers[Player] = Marker ]]

    const MarkerHighlight = CreatedMarkers[Player] or PlayerMarkerHighlight:Clone()
    MarkerHighlight.Name = "PlayingHighlight"
    MarkerHighlight.Enabled = true
    MarkerHighlight.OutlineColor = Color
    MarkerHighlight.Parent = Player.Character

    CreatedMarkers[Player] = MarkerHighlight
end 

const function CheckForMarkers(PutMarkers: boolean?)
    const BombUser = LocalPlayer:GetAttribute("BombUser")

    for i, marker in CreatedMarkers do 
        marker.Enabled = false 
    end 

    if (not PutMarkers or LocalPlayer:GetAttribute("PropHuntBombUser")) then return end 
    if (not LocalPlayer:GetAttribute("Playing")) then return end 

    for i, player in Players:GetPlayers() do
        if (not player:GetAttribute("Playing")) then continue end 
        if (BombUser) then
            PutMarker(player, "RUN AWAY", Color3.new(1, 0.701961, 0))
        else 
            PutMarker(player, "CATCH", Color3.fromRGB(0, 140, 255))
        end 

        
    end 

end 
-------------MODULE
const PlayerMarkers = {}

function PlayerMarkers:Init()

    LocalPlayer:GetAttributeChangedSignal("BombUser"):Connect(function(...)
        CheckForMarkers(true)
    end) 

    LocalPlayer:GetAttributeChangedSignal("Playing"):Connect(function(...)
        CheckForMarkers(LocalPlayer:GetAttribute("Playing"))
    end) 

    LocalPlayer:GetAttributeChangedSignal("PropHuntBombUser"):Connect(function(...)
        const IsPropHuntBombUser = LocalPlayer:GetAttribute("PropHuntBombUser")

        CheckForMarkers(not IsPropHuntBombUser)
    end)

    
    PutPlayerMarkers.OnClientEvent:Connect(function(PutMarkers: boolean)
        --CheckForMarkers(PutMarkers)
    end)
end 

return PlayerMarkers