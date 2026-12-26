-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-------------MODULES
const PlayerDataManager = require("./PlayerDataManager")

-------------TYPES
type Profile = PlayerDataManager.Profile

-------------EVENTS
const UpdatePlayerLocalStatsUI = ReplicatedStorage.Shared.Events.UpdatePlayerLocalStatsUI

-------------VARIABLES
const function AddStatsToPlayer(Player: Player)
    const LeaderStats = Instance.new("Folder")
    LeaderStats.Name = "leaderstats"
    LeaderStats.Parent = Player

    const DonationPoints = Instance.new("NumberValue")
    DonationPoints.Name = "Donation Points"
    DonationPoints.Value = 0
    DonationPoints.Parent = LeaderStats

    const Wins = Instance.new("NumberValue")
    Wins.Name = "Wins"
    Wins.Value = 0
    Wins.Parent = LeaderStats

    const Coins = Instance.new("NumberValue")
    Coins.Name = "Coins"
    Coins.Value = 0
    Coins.Parent = LeaderStats
end

const function UpdateStatsFromProfile (Player: Player)
    local Tries = 0
    local PlayerProfile: Profile? = PlayerDataManager:GetProfile(Player)

    while not PlayerProfile and Tries < 3 do 
        --There is no need to use take.wait, since player data manager already waits some time before giving profile
        --if it is not found at first
        PlayerProfile = PlayerDataManager:GetProfile(Player)
    end

    if (not PlayerProfile) then return end 

    const Leaderstats: Folder? = Player:FindFirstChild("leaderstats") :: Folder
    if (not Leaderstats) then return warn(`Leader stats was not found on {Player}, make sure to create stats for them`) end

    const DonationPoints: NumberValue? = Leaderstats:FindFirstChild("Donation Points") :: NumberValue
    const Wins: NumberValue? = Leaderstats:FindFirstChild("Wins") :: NumberValue
    const Coins: NumberValue? = Leaderstats:FindFirstChild("Coins") :: NumberValue

    if (not DonationPoints or not Wins or not Coins) then return warn("Donation points or wins or coins value in stats not found") end

    DonationPoints.Value = PlayerProfile.Data["Donation Points"]
    Wins.Value = PlayerProfile.Data["Wins"]
    Coins.Value = PlayerProfile.Data["Coins"]

    UpdatePlayerLocalStatsUI:FireClient(Player, PlayerProfile.Data["Coins"])
    return
end

-------------MODULE
const LeaderboardManager = {}

function LeaderboardManager:UpdatePlayerStats(Player: Player)
    UpdateStatsFromProfile(Player)

    
end 

function LeaderboardManager:Init()
    for i, player in Players:GetPlayers() do 
        AddStatsToPlayer(player)
        UpdateStatsFromProfile(player)
    end

    Players.PlayerAdded:Connect(function(Player: Player)
        AddStatsToPlayer(Player)
        UpdateStatsFromProfile(Player)
    end)
end


return LeaderboardManager