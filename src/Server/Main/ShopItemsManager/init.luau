-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const MarketplaceService = game:GetService("MarketplaceService")
const ServerScriptService = game:GetService("ServerScriptService")

-------------MODULES
const ShopItemsInfo = require("@game/ReplicatedStorage/Shared/ModuleScripts/ShopItemsInfo")
const PlayerDataManager = require("./PlayerDataManager")
const LeaderboardManager = require("./LeaderboardManager")
const ChickenSkinsManager = require("./ChickenSkinsManager")

-------------EVENTS
const ShopItemEquipped: RemoteEvent = ReplicatedStorage.Shared.Events.ShopItemEquipped
const ShopItemsBought: RemoteEvent = ReplicatedStorage.Shared.Events.ShopItemsBought
const ServerMessage = ReplicatedStorage.Shared.Events.Misc.ServerMessage
const SendSelectedChickenSkinEvent = ReplicatedStorage.Shared.Events.SendSelectedChickenSkin

-------------REMOTE FUNCITONS
const EquipShopItem: RemoteFunction = ReplicatedStorage.Shared.RemoteFunctions.EquipShopItem

-------------VARIABLES
const CoinsProductsIDs = {
    ["50 Coins"] = 3738545503,
    ["100 Coins"] = 3738545604,
    ["200 Coins"] = 3738545733,
    ["500 Coins"] = 3738545860,
}
-------------FUNCTIONS
local function PlayerAdded(player: Player)
    const PlayerProfile = PlayerDataManager:GetProfile(player)
    if (not PlayerProfile) then return end 

    for ItemName, item in ShopItemsInfo do     
        if (PlayerProfile.Data.BoughtItems[ItemName]) then continue end 

        const _, HasGamepassInfo = pcall(function(...)
            return MarketplaceService:GetPassOwnershipAsync(player, item.GamepassID)
        end)

        if (HasGamepassInfo and HasGamepassInfo.Owned) then PlayerProfile.Data.BoughtItems[ItemName] = true end 
    end 


    if (not PlayerProfile.Data.BoughtItems[PlayerProfile.Data.SelectedBombSkin] ) then 
        PlayerProfile.Data.SelectedBombSkin = "Default"
    end 

    if (not PlayerProfile.Data.BoughtItems[PlayerProfile.Data.SelectedChatTitle]) then 
        PlayerProfile.Data.SelectedChatTitle = "Default Title"
    end 

    if (not PlayerProfile.Data.BoughtItems[PlayerProfile.Data.SelectedChickenSkin]) then 
        print("HERE WHAT")
        PlayerProfile.Data.SelectedChickenSkin = "Default Chicken Skin"
    end 

    player:SetAttribute("ChatTitle", PlayerProfile.Data.SelectedChatTitle)
    ShopItemEquipped:FireClient(player, PlayerProfile.Data.SelectedChatTitle, "ChatTitle")
    ShopItemEquipped:FireClient(player, PlayerProfile.Data.SelectedBombSkin, "BombSkin")
    ShopItemEquipped:FireClient(player, PlayerProfile.Data.SelectedChickenSkin, "ChickenSkin")

    ShopItemsBought:FireClient(player, PlayerProfile.Data.BoughtItems)


end 

const function EquipItem(Player: Player, ItemName: string, Type: "BombSkin" | "ChatTitle" | "Coins" | "ChickenSkin", Permanent: any)
    const PlayerProfile = PlayerDataManager:GetProfile(Player)
    if (not PlayerProfile) then return end 
    if (Type == "BombSkin") then 
        PlayerProfile.Data.SelectedBombSkin = ItemName
    elseif (Type == "ChatTitle") then 
        PlayerProfile.Data.SelectedChatTitle = ItemName
        Player:SetAttribute("ChatTitle", ItemName)
    elseif (Type == "ChickenSkin") then 
        PlayerProfile.Data.SelectedChickenSkin = ItemName
        ChickenSkinsManager:UpdateChickenSkin(Player)
    end 


    print(Permanent)
    if (not Permanent) then return end 
    PlayerProfile.Data.BoughtItems[ItemName] = true
end 



-------------MODULE
const ShopItemsManager = {}

function ShopItemsManager:Init()
    for i, player in Players:GetPlayers() do
        PlayerAdded(player)
    end 

    Players.PlayerAdded:Connect(function(player: Player)
        PlayerAdded(player)
    end)


    EquipShopItem.OnServerInvoke = function(player: Player, ItemName: string, Type: "BombSkin" | "ChatTitle" | "Coins" | "ChickenSkin", Method: "Equip" | "GetWithCoins")
        const Item = ShopItemsInfo[ItemName]
        const PlayerProfile = PlayerDataManager:GetProfile(player)
        
        if (Type == "Coins") then 
            MarketplaceService:PromptProductPurchase(player, CoinsProductsIDs[ItemName])
            return true
        end 

        if (not PlayerProfile) then return end 
        if (not Item) then return false end
        if (PlayerProfile.Data.BoughtItems[ItemName]) then
            print("ALREADY B OUGHT")
            EquipItem(player, ItemName, Type)
            return true 
        end 

        const sucess, HasGamepassInfo = pcall(function(...)
            return MarketplaceService:GetPassOwnershipAsync(player, Item.GamepassID)
        end)


        if (not sucess and Item.GamepassID) then return false end 

        const DoesntHaveGamepass = (not HasGamepassInfo.Active and not HasGamepassInfo.Owned) and Item.GamepassID
        const DoesntHaveEnoughWins = Item.WinsRequired and PlayerProfile.Data.Wins < Item.WinsRequired
        const DoesntHaveEnoughCoins = Item.CoinsRequired and PlayerProfile.Data.Coins < Item.CoinsRequired

        if (Method == "GetWithCoins") then 

            if (DoesntHaveEnoughCoins) then
                return false 
            elseif (not DoesntHaveEnoughCoins) then 
                local Translation = {
                    ["BombSkin"] = "bomb skin",
                    ["ChatTitle"] = "chat title",
                    ["Coins"] = "coins"
                    
                }
                ServerMessage:FireAllClients(`<font color="#FFFFFF">{player.DisplayName}</font> <font color="#D9D9D9">has bought the</font> <font color="#{Item.ItemColor:ToHex()}">{ItemName}</font> <font color="#D9D9D9">{Translation[Type]}!</font>`)

                PlayerProfile.Data.Coins -= Item.CoinsRequired
                LeaderboardManager:UpdatePlayerStats(player)

                EquipItem(player,  ItemName, Type, true)
                return true 

            end 
        end 

        --If it has no gamepass ID, its a free Item or the default one
        if (DoesntHaveGamepass and DoesntHaveEnoughWins) then 
            MarketplaceService:PromptGamePassPurchase(player, Item.GamepassID)
            return false
        end 

        if (DoesntHaveEnoughWins and not Item.GamepassID) then return end 

        if (ItemName == "JoinGroup" or ItemName == "Member" ) then 
            const sucess, IsInGroup = pcall(function(...)
                return player:IsInGroupAsync(537476045)
            end)
            if (not sucess or not IsInGroup) then return false, "JoinGroup" end 
        end 

        EquipItem(player,  ItemName, Type, ((HasGamepassInfo and HasGamepassInfo.Owned) or not DoesntHaveEnoughWins))
        return true 
    end 

end 

return ShopItemsManager