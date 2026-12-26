-------------SERVICES
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const Players = game:GetService("Players")

-------------MODULES

-------------VARIABLES
const Assets = ReplicatedStorage.Shared.Assets
const PlayerHitbox = Assets.PlayerHitbox

--------------FUNCTIONS
--Puts a part as the player hitbox
const function SetCharHitbox (PlrCharacter: Model)
    const RootPart = PlrCharacter.PrimaryPart

    if (not RootPart) then return end 

    const NewHitbox = PlayerHitbox:Clone()
    NewHitbox.Name = "PlayerHitbox" --needs a name for identification in the bombs module
    NewHitbox.CFrame = RootPart.CFrame
    NewHitbox.Parent = PlrCharacter

    const NewWeld = Instance.new("WeldConstraint")
    NewWeld.Part0 = RootPart
    NewWeld.Part1 = NewHitbox
    NewWeld.Parent = NewHitbox

    NewHitbox.CollisionGroup = "PlayerHitbox"
end

const function CharacterLoaded (Character: Model)
    SetCharHitbox(Character)
end

-------------MODULE
const PlrsHitboxesManager = {}

function PlrsHitboxesManager:Init()
    for i, player in Players:GetPlayers() do 
        player.CharacterAdded:Connect(CharacterLoaded)

        if (not player.Character) then continue end 
        SetCharHitbox(player.Character)
    end

    Players.PlayerAdded:Connect(function(Player: Player)
        Player.CharacterAdded:Connect(CharacterLoaded)
    end)
    
end

return PlrsHitboxesManager