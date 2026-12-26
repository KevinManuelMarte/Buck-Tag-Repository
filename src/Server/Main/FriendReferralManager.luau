-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-------------MODULES
const PlayerDataManager = require("./PlayerDataManager")

-------------EVENTS
const ServerMessage = ReplicatedStorage.Shared.Events.Misc.ServerMessage

-------------VARIABLES

-------------FUNCTIONS

-- Function to check and mark referral
local function onPlayerAdded(player: Player)
    local joinData = player:GetJoinData()
    local referredByPlayerId: number = joinData.ReferredByPlayerId

    if (not referredByPlayerId) then return end

    const InviterPlayer = Players:GetPlayerByUserId(referredByPlayerId)
    if (not InviterPlayer) then return end 

    ServerMessage:FireAllClients(`<font color="#FF4FEB">{InviterPlayer.DisplayName}</font> invited <font color="#FF70F2">{player.DisplayName}</font> into the game!`)

    const InvitedProfile = PlayerDataManager:GetProfile(player)
    const InviterProfile = PlayerDataManager:GetProfile(InviterPlayer)

    if (not InviterProfile or not InvitedProfile) then return end 
    
    if (table.find(InviterProfile.Data.ReferredUserIDs, player.UserId)) then return end 
    table.insert(InviterProfile.Data.ReferredUserIDs, player.UserId)

    if referredByPlayerId and referredByPlayerId ~= 0 then
        -- Reward inviter and invitee

        InvitedProfile.Data.Coins += 15
        InviterProfile.Data.Coins += 15
    end
end
-------------MODULE
const FriendsReferralManager = {}

function FriendsReferralManager:Init()
    for i, player in Players:GetPlayers() do 
        onPlayerAdded(player)
    end 

    Players.PlayerAdded:Connect(function(player: Player)
        onPlayerAdded(player)
    end)
end 

return FriendsReferralManager