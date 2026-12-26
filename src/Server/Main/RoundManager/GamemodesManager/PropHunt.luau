-------------SERVICES
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TweenService = game:GetService("TweenService")
const Players = game:GetService("Players")

-------------MODULES
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")


-------------EVENTS

-------------VARIABLES
type ChickenCharacter = typeof(ReplicatedStorage.Client.Assets.ChickenChar)

const CurrentMap = workspace.Game.CurrentMap
const CurrentMap_GamemodeAssets = CurrentMap.GamemodeAssets

local CurrentHideObjects: {Model} = CurrentMap_GamemodeAssets:GetChildren()
local CurrentHidingPlayerObjects: {[Player]: Model?} = {}

local PlayersInRound: {Player} = {}

local GamemodeStarted = false


------------FUNCTION
local PartsToExcludeFromCharacterTransparency = {
    "PlayerHitbox",
    "CollisionPart",
    "BombSphere",
    "BombCord",
    "BombExtraDecoration",
    "HumanoidRootPart",
}

local function SetCharacterTransparency(Character: ChickenCharacter, Transparency: number, UsernameVisible: boolean)
    if (not Character) then return end 
    for i, part in Character:GetDescendants() do 
        if (not part:IsA("MeshPart") and not part:IsA("Part") and not part:IsA("UnionOperation")) then continue end 
        if (table.find(PartsToExcludeFromCharacterTransparency, part.Name)) then continue end 

        part.Transparency = Transparency
    end 
    const Head = Character:FindFirstChild("Head") :: Part?

    if (not Head) then return end 
    Head.UserDataUI.Enabled = UsernameVisible

end 

local function CheckForPlayersInRound()
    table.clear(PlayersInRound)

    for i, player in Players:GetPlayers() do 
        if (not player:GetAttribute("Playing")) then continue end 

        table.insert(PlayersInRound, player)
    end 
end 

local function SetPlayerHideObject(Player: Player): Model?
    const Character: ChickenCharacter? = Player.Character
    if (not Character or not Character.PrimaryPart) then return end 

    const HidingObject = CurrentHideObjects[math.random(1, #CurrentHideObjects)]:Clone()
    if (not HidingObject.PrimaryPart) then 
        return warn("Every hiding object for prop hunt gamemode must have a primary part set")
    end 

    HidingObject.Name = "HidingObject"
    
    const NewMotor6D = Instance.new("WeldConstraint")
    NewMotor6D.Part0 = Character.PrimaryPart
    NewMotor6D.Part1 = HidingObject.PrimaryPart
    NewMotor6D.Parent = HidingObject

    --the cframe calculation is for changing the object position without affecting the original orientation
    local _, Y, _ = Character.PrimaryPart.CFrame:ToOrientation()
    HidingObject:PivotTo(CFrame.new(Character.HumanoidRootPart.FeetAttach.WorldCFrame.Position)*CFrame.Angles(0, Y, 0))
    HidingObject.PrimaryPart.Anchored = false --hiding objects are models with different parts connected to the primary part
    --through weld constraints, its first set to anchored = true so it doesnt fall of the map upon loading
    --but now that we are connecting it to the character it needs to be set to false so the character moves it along 
    HidingObject.Parent = Character

    return HidingObject
end 

local function DestroyPlayerHidingObject(player: Player)
    const HidingObject = CurrentHidingPlayerObjects[player]
    if (not HidingObject) then return end 

    HidingObject:Destroy()
end 
-------------MODULE
const PropHunt = {}

function PropHunt:StartGamemode()
    GamemodeStarted = true 
    CurrentHideObjects = CurrentMap_GamemodeAssets:GetChildren()

    CheckForPlayersInRound()
   
    local function ToggleHidingObject(Player: Player) 
        if (not Player.Character) then return end 
        if (Player.Character:GetAttribute("HitByBomb")) then return end 

        const IsBombUser: boolean? = Player:GetAttribute("BombUser") :: boolean?

        if (not IsBombUser) then
            DestroyPlayerHidingObject(Player)
            SetCharacterTransparency(Player.Character, 1, false)

            const HidingObject = SetPlayerHideObject(Player)
            CurrentHidingPlayerObjects[Player] = HidingObject

        else 
            DestroyPlayerHidingObject(Player)
            SetCharacterTransparency(Player.Character, 0, true)
        end 
    end 

    for i, player in PlayersInRound do 
        player:SetAttribute("PropHuntBombUser", player:GetAttribute("BombUser"))
        ToggleHidingObject(player)

        local ChangedSignal

        ChangedSignal = player:GetAttributeChangedSignal("BombUser"):Connect(function(...)
            if (not GamemodeStarted) then ChangedSignal:Disconnect() return end 
            if (not player:GetAttribute("Playing")) then ChangedSignal:Disconnect() return end
            
            player:SetAttribute("PropHuntBombUser", player:GetAttribute("BombUser"))
            ToggleHidingObject(player)
        end)
    end 
end 

function PropHunt:StopGamemode ()
    GamemodeStarted = false

    for player, object in CurrentHidingPlayerObjects do 
        if (object) then object:Destroy() end 
    end 

    for i, player in Players:GetPlayers() do 
        player:SetAttribute("PropHuntBombUser", nil)

        if (player.Character) then 
            SetCharacterTransparency(player.Character, 0, true )
        end 
    end 

    table.clear(CurrentHidingPlayerObjects)
end 
return PropHunt