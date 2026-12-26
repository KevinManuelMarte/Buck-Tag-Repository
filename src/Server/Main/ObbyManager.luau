-------------SERVICES
const Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

-------------EVENTS
-------------MODULES
const PlrsDataManager = require("./PlayerDataManager")
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")

-------------VARIABLES
const Obby = workspace.OBBY
const Obby_KillParts = Obby.KillParts
const Obby_CollectionCoins = Obby.CoinsCollection

-------------FUNCTIONS

--Used for coins in the obby to check if there is any player near them to collect thme
const function ObbyCoin_CheckForPlayerTouched (Coin: MeshPart, TouchedPart: Part) 
    if (Coin:GetAttribute("Collected")) then return end        
    const CoinPosition: Vector3 = Coin.Position

    local character: Model? = TouchedPart.Parent :: Model?
    if (not character) then return end
    
    local humanoidRootPart: Part? = character:FindFirstChild("HumanoidRootPart") :: Part
    if (not humanoidRootPart) then return end
    
    local distance: number = (humanoidRootPart.Position - CoinPosition).Magnitude
    if (distance > 6) then return end
    
    const Player = Players:GetPlayerFromCharacter(character)
    if (not Player) then return end

    const Profile = PlrsDataManager:GetProfile(Player)
    if (not Profile) then return end
    
    Profile.Data.Coins += 30

    Coin:SetAttribute("Collected", true)
    
    task.delay(60, function()
        Coin:SetAttribute("Collected", false)
        Coin.Transparency = 0
    end)

    --Positive feedback part for the player
    MiscUtility:CreateAndPlaySound("Obby_CoinCollect", Coin)
    const OriginalSize: Vector3 = Coin.Size
    const IncreaseSizeTween: Tween = TweenService:Create(Coin, TweenInfo.new(0.1), {Size = Coin.Size * 1.5})
    const DecreaseSizeTween: Tween = TweenService:Create(Coin, TweenInfo.new(0.1), {Size = OriginalSize})
    const TransparencyTween: Tween = TweenService:Create(Coin, TweenInfo.new(0.3), {Transparency = 0.8})

    IncreaseSizeTween.Completed:Connect(function(a0: Enum.PlaybackState)
        DecreaseSizeTween:Play()
        TransparencyTween:Play()
    end)

    IncreaseSizeTween:Play()
end 

const function InitObbyKillParts() 
    for i, part in Obby_KillParts:GetChildren() do
        if (not part:IsA("MeshPart") and not part:IsA("Part")) then continue end
        
        part.Touched:Connect(function(part: Part)
            if (not part.Parent) then return end
            local player = game.Players:GetPlayerFromCharacter(part.Parent)
            if (not player) then return end
            
            player.Character.Humanoid.Health = 0
        end)
    end
end

const function InitObbyCollectionCoins()
    const Rotate360TweenInfo: TweenInfo = TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1)
    
    for i, Coin: MeshPart in Obby_CollectionCoins:GetChildren() do

        if (not Coin:IsA("MeshPart")) then continue end
        
        Coin.Touched:Connect(function(TouchedPart)
            ObbyCoin_CheckForPlayerTouched(Coin, TouchedPart)
        end)
        
        const Rotate360Tween: Tween = TweenService:Create(Coin, Rotate360TweenInfo, {CFrame = CFrame.new(Coin.Position)*CFrame.Angles(0, math.rad(-180), 0)})
        Rotate360Tween:Play()

    end


end

---------------MODULE
const ObbyManager = {}

--Start the obby kill parts and coins collection systems
function ObbyManager:Init()
    InitObbyKillParts()
    InitObbyCollectionCoins()
end

return ObbyManager

