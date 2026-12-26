-------------SERVICES
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const MarketplaceService = game:GetService("MarketplaceService")
const Players = game:GetService("Players")

-------------MODULES
const PlayerDataManager = require("./PlayerDataManager")
const DailyRewardsInfo = require("@game/ReplicatedStorage/Shared/ModuleScripts/DailyRewardsInfo")
const ShopItemsInfo = require("@game/ReplicatedStorage/Shared/ModuleScripts/ShopItemsInfo")
const LeaderboardManager = require("./LeaderboardManager")

-------------EVENTS
const DailyRewardClaim = ReplicatedStorage.Shared.Events.DailyRewardsClaim
const SendDailyRewardsInfo = ReplicatedStorage.Shared.Events.SendDailyRewardsInfo
const ServerMessage = ReplicatedStorage.Shared.Events.Misc.ServerMessage

-------------VARIABLES
local ItemsTypesColors = {
    ["Coins"] = Color3.new(1, 0.898039, 0.223529),
    ["BombSkin"] = Color3.new(0.203922, 0.776471, 1),
    ["ChatTitle"] = Color3.new(0.282353, 1, 0.603922)
}

local ItemsTypesCorrected = {
    ["Coins"] = "coins",
    ["BombSkin"] = "bomb skin",
    ["ChatTitle"] = "chat title"
}
-------------FUNCTIONS
const function PlayerAdded(player: Player) 
    const PlayerProfile = PlayerDataManager:GetProfile(player)
    if (not PlayerProfile) then return end 

    SendDailyRewardsInfo:FireClient(player, PlayerProfile.Data.DailyStreak, PlayerProfile.Data.CanClaimDailyReward)
end

-------------MODULE
const DailyRewardsManager = {}

function DailyRewardsManager:Init()
    for i, player in Players:GetPlayers() do 
        PlayerAdded(player)
    end 

    Players.PlayerAdded:Connect(function(player: Player)
        PlayerAdded(player)
    end)

    DailyRewardClaim.OnServerEvent:Connect(function(player: Player, ...)
        const PlayerProfile = PlayerDataManager:GetProfile(player)
        if (not PlayerProfile) then return end 
        if (not PlayerProfile.Data.CanClaimDailyReward or PlayerProfile.Data.DailyRewardClaimed) then return end 

        PlayerProfile.Data.CanClaimDailyReward = false 
        PlayerProfile.Data.DailyRewardClaimed = true
        const ClaimedReward = DailyRewardsInfo[PlayerProfile.Data.DailyStreak]

        PlayerProfile.Data.DailyStreak = 1
        if (ClaimedReward.Type == "Coins") then 
            PlayerProfile.Data.Coins += ClaimedReward.Amount
            ServerMessage:FireAllClients(`<font color="#FFFFFF">{player.DisplayName}</font> <font color="#C9C9C9">claimed</font> <font color="#FFF500">{ClaimedReward.Amount}</font> <font color="#C9C9C9">coins as their daily reward!</font>`)
            LeaderboardManager:UpdatePlayerStats(player)
        else 
            const AvailableNonOwnedShopItems = {}
            const AvailableItemsNames = {}

            for ItemName, item in ShopItemsInfo do 
                if (item.Type ~= ClaimedReward.Type) then continue end 
                if (PlayerProfile.Data.BoughtItems[ItemName]) then continue end 
                if (ItemName == "Default" or ItemName == "Default Title") then continue end 
                if (ItemName == "Member" or ItemName == "JoinGroup") then continue end 

                if (item.WinsRequired and item.WinsRequired <= PlayerProfile.Data.Wins) then continue end 
                if (item.GamepassID) then 
                    const _, HasGamepassInfo = pcall(function(...)
                        return MarketplaceService:GetPassOwnershipAsync(player, item.GamepassID)
                    end)

                    if (HasGamepassInfo and HasGamepassInfo.Owned) then continue end 
                end 

                table.insert(AvailableItemsNames, ItemName)
                table.insert(AvailableNonOwnedShopItems, item)
            end 

            local ItemName
            local ItemColorText = ItemsTypesColors[ClaimedReward.Type]
            local ItemTypeTextCorrected = ItemsTypesCorrected[ClaimedReward.Type]

            if (#AvailableNonOwnedShopItems <= 0) then 
                ServerMessage:FireAllClients(`<font color="#FFFFFF">{player.DisplayName}</font> <font color="#C9C9C9">claimed a</font> <font color="#{ItemColorText:ToHex()}">{ItemTypeTextCorrected}</font> <font color="#C9C9C9">random reward. Unfortunately, there are no non-owned items of this type for them, they have them all!!</font>`)
                return
            elseif (#AvailableNonOwnedShopItems == 1) then 
                ItemName = AvailableItemsNames[1]
            else 
                ItemName = AvailableItemsNames[math.random(1, #AvailableItemsNames)]
            end 
            
            ServerMessage:FireAllClients(`<font color="#FFFFFF">{player.DisplayName}</font> <font color="#C9C9C9">has claimed a</font> <font color="#{ItemColorText:ToHex()}">{ItemName}</font> {ItemTypeTextCorrected} <font color="#C9C9C9"> as their daily reward!!</font>`)

            PlayerProfile[ItemName] = true
        end 

        

    end)
end 

return DailyRewardsManager