-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-------------MODULES
const PlayersDataManager = require("./PlayerDataManager")
const ChickenSkinsInfo = require("@game/ReplicatedStorage/Shared/ModuleScripts/ShopItemsInfo/ChickenSkinsInfo")

-------------EVENTS
const SendSelectedChickenSkinEvent = ReplicatedStorage.Shared.Events.SendSelectedChickenSkin

-------------VARIABLES

local CurrentPlayersSkins: {[Player]: string} = {}


------------FUNCTION
const function PutChickenSkin(Player: Player, SkinName: string)
    
    if (not Player.Character) then Player.CharacterAdded:Wait() end 
    
    const Character = Player.Character
    if (not Character) then return end 

    const SkinAccesories: Folder? = Character:FindFirstChild("SkinAccesories") :: Folder
    if (not SkinAccesories) then return end 

    SkinAccesories:ClearAllChildren()

    const SkinInfo = ChickenSkinsInfo[SkinName]

    for i, SkinPart in SkinInfo do 
        const ChickenPart = Character:WaitForChild(SkinPart.ChickenPartName, 3) :: Part
        if (not ChickenPart) then 
            print("Didnt find chicken part")
            continue end 
        
        const ClonedAccesory = SkinPart.AccesoryModel:Clone()
        ClonedAccesory:PivotTo(ChickenPart.CFrame)

        const NewWeld = Instance.new("WeldConstraint")
        NewWeld.Part0 = ChickenPart
        NewWeld.Part1 = ClonedAccesory.PrimaryPart

        NewWeld.Parent = ClonedAccesory
        ClonedAccesory.Parent = SkinAccesories
    end 

end 


local function SendSkinInfo(Player: Player) 
    const PlayerProfile = PlayersDataManager:GetProfile(Player)
    if (not PlayerProfile) then return end 

    --We do skins only client-side because of performance and syncronization issues 
    task.wait(2)
    SendSelectedChickenSkinEvent:FireAllClients(Player.UserId, PlayerProfile.Data.SelectedChickenSkin)

    CurrentPlayersSkins[Player] = PlayerProfile.Data.SelectedChickenSkin
end 

local function CharacterAdded(Character: Model, Player: Player) 
    task.spawn(function()
        const PlayerProfile = PlayersDataManager:GetProfile(Player)
        if (not PlayerProfile) then return end 

        const SkinName = PlayerProfile.Data.SelectedChickenSkin

        PutChickenSkin(Player, SkinName)
        --SendSkinInfo(Player)
    end)
    
end 

-------------MODULE
const ChickenSkinsManager = {}

function ChickenSkinsManager:Init()
    for i, player in Players:GetPlayers() do 
        if (not player.Character) then continue end 

        CharacterAdded(player.Character, player)

        player.CharacterAdded:Connect(function(a0: Model)
            CharacterAdded(a0, player)
        end)
    end 

    Players.PlayerAdded:Connect(function(Player: Player)
        for player, skin in CurrentPlayersSkins do 
            SendSelectedChickenSkinEvent:FireClient(Player, player.UserId, skin)
            task.wait()
        end 

        Player.CharacterAdded:Connect(function(a0: Model)
            CharacterAdded(a0, Player)
        end)
    end)

    
end 

function ChickenSkinsManager:UpdateChickenSkin(Player: Player)
    if (not Player.Character) then return end 
    CharacterAdded(Player.Character, Player)
end 


return ChickenSkinsManager