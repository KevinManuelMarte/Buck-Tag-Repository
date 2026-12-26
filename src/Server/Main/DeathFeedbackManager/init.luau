--This module  is in charge of making players deaths more funny
-------------SERVICES
const Players = game:GetService("Players")

-------------MODULES
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")

-------------EVENTS

-------------VARIABLES
const BotsFolder = workspace.Game.Bots

const DeathSoundsNames = {
    "Die_1",
    "Die_2",
    "Die_3",
    "Die_4",
    "Die_5"
}

------------FUNCTIONS
const CookedChickenColor = Color3.new(0.184314, 0.14902, 0.12549)
local function CookChicken (Character: Model)
    for i, part in Character:GetDescendants() do
        if (not part:IsA("Part") and not part:IsA("MeshPart") and not part:IsA("UnionOperation")) then continue end 
        
        part.Color = CookedChickenColor
    end 
end 

const function CharacterAdded(Character: Model)


    const Humanoid: Humanoid? = Character:WaitForChild("Humanoid", 10) :: Humanoid?

    if (not Humanoid) then return end 

    local function PlayDeathSound()
        if (not Character or not Character.PrimaryPart) then return end  
        --const CharacterPos = Character:GetPivot().Position
        const SelectSoundName: string = DeathSoundsNames[math.random(1, #DeathSoundsNames)]
        --position will be used in case the primary part is nil
        MiscUtility:CreateAndPlaySound(SelectSoundName, Character.PrimaryPart, Character:GetPivot().Position)
    end 

    --The reason because we do this separately is because the bomb does not kill the user inmmediately; instead, it sends
    --them flying first and then kills them after a while, this is because killing a chicken character stops physics from making them
    --fly for some reason, but we still need to play the sound upon the bomb explosion.

    --That is why we use the attribute to detect when a player was hit by the explosion
    Character:GetAttributeChangedSignal("HitByBomb"):Connect(function(...)
        CookChicken(Character)
        PlayDeathSound()
    end)

    Humanoid.Died:Connect(function()
        if (Character:GetAttribute("HitByBomb")) then return end 
        PlayDeathSound()
    end)


end 

-------------MODULE
const DeathSoundsManager = {}

function DeathSoundsManager:Init()
    Players.PlayerAdded:Connect(function(player: Player)
        player.CharacterAdded:Connect(CharacterAdded)
    end)

    --We have to check for players that may have joined before the events code was executed
    for i, player in Players:GetPlayers() do 
        player.CharacterAdded:Connect(CharacterAdded)

        if (player.Character) then 
            CharacterAdded(player.Character)
        end 
    end

    BotsFolder.ChildAdded:Connect(function(a0: Model)
        CharacterAdded(a0)
    end)
end 
return DeathSoundsManager
