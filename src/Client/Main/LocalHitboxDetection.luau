-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-------------MODULES

-------------EVENTS
const PlayerHitboxTouched: RemoteEvent = ReplicatedStorage.Shared.Events.PlayerHitboxTouched

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer
const BotsFolder = workspace.Game.Bots

-------------FUNCTIONS
const function CharacterAdded(LocalCharacter: Model)
    const Hitbox: Part = LocalCharacter:WaitForChild("PlayerHitbox", 12) :: Part

    if (not Hitbox) then return warn("Hitbox not found!") end

    Hitbox.Touched:Connect(function(TouchedPart: BasePart)
        if (not LocalPlayer:GetAttribute("BombUser")) then return end 
        if (TouchedPart.Name ~= "PlayerHitbox") then return end
        const Character = TouchedPart.Parent
        const PlayerTouched: Player? = Players:GetPlayerFromCharacter(Character)
        
        if ((not PlayerTouched or PlayerTouched == LocalPlayer) and not BotsFolder:FindFirstChild(Character.Name)) then return end 
        if (PlayerTouched and PlayerTouched:GetAttribute("BombUser")) then return end


        PlayerHitboxTouched:FireServer(PlayerTouched, Character.Name)
    end)
    return
end

-------------MODULE
const LocalHitboxDetection = {}

function LocalHitboxDetection:Init()
    LocalPlayer.CharacterAdded:Connect(CharacterAdded)

    if (LocalPlayer.Character) then 
        CharacterAdded(LocalPlayer.Character) 
        return 
    end

    return
end

return LocalHitboxDetection