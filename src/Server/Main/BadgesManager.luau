-------------SERVICES
const BadgeService = game:GetService("BadgeService")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const Players = game:GetService("Players")

-------------MODULES
const PlayerDataManager = require("./PlayerDataManager")

-------------EVENTS
const ServerMessage = ReplicatedStorage.Shared.Events.Misc.ServerMessage

-------------FUNCTIONS

local function awardBadge(player, badgeId)
	-- Fetch badge information
	local success, badgeInfo = pcall(function()
		return BadgeService:GetBadgeInfoAsync(badgeId)
	end)

	if success then
		-- Confirm that badge can be awarded
		if badgeInfo.IsEnabled then
			-- Award badge
			local awarded, errorMessage = pcall(BadgeService.AwardBadgeAsync, BadgeService, player.UserId, badgeId)
			if not awarded then
				warn("Error while awarding badge:", errorMessage)
			end

            return awarded, badgeInfo
		end
	else
		warn("Error while fetching badge info: " .. badgeInfo)
	end

    return
end

-------------VARIABLES
const Badges = {
    ["Wins"] = {
        [5] = 3633442456087352,
        [10] = 3206053537805299,
        [25] = 1407267598604882,
        [50] = 3324337162037926,
        [100] = 750830271832254,
    },
    ["Welcome"] = {
        [1] = 1698987092717511, --BUCK BUCK BADGE
        [2] = 2152167421132988 --ALPHA CHICKEN 
    },
}

-------------MODULE
const BadgesManager = {}

function BadgesManager:Init()
    for i, player in Players:GetPlayers() do 
        BadgesManager:CheckForBadges(player, "Wins")
        BadgesManager:CheckForBadges(player, "Welcome")
    end 

    Players.PlayerAdded:Connect(function(player: Player)
        task.wait(2)
        BadgesManager:CheckForBadges(player, "Wins")
        BadgesManager:CheckForBadges(player, "Welcome")
    end)
end 

function BadgesManager:CheckForBadges(Player: Player, BadgeCheckType: "Wins" | "Welcome")
    const Badges = Badges[BadgeCheckType]
    if (not Badges) then return warn(`Badges of type {BadgeCheckType} not found!`) end 

    const PlayerProfile = PlayerDataManager:GetProfile(Player)
    if (not PlayerProfile) then return end 

    for Requirement: number, BadgeID: number in Badges do 
        if (table.find(PlayerProfile.Data.ObtainedBadges, BadgeID)) then continue end 
        if (BadgeCheckType == "Wins" and PlayerProfile.Data.Wins < Requirement) then continue end 

        const Awarded: boolean, BadgeInfo: {[string]: any} = awardBadge(Player, BadgeID)

        if (Awarded) then 
            ServerMessage:FireAllClients(`<font color="#FFFFFF">{Player.DisplayName} (@{Player.Name}) got the</font> <font color="#FFFD5E">{BadgeInfo.Name}</font> <font color="#DBDBDB">badge</font>!`)
            table.insert(PlayerProfile.Data.ObtainedBadges, BadgeID)
        end 

    end 
    return
end 

return BadgesManager