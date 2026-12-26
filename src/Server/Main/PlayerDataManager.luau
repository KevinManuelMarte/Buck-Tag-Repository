------------------------SERVICES
const Players = game:GetService("Players")
const DataStoreService = game:GetService("DataStoreService")

------------------------MODULES
const ProfileStore = require("@game/ReplicatedStorage/Shared/ModuleScripts/Libraries/ProfileStore")
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")

-----------------------VARIABLES
const GlobalWinsData = DataStoreService:GetOrderedDataStore("GlobalWinsData")
const GlobalDonationsData = DataStoreService:GetOrderedDataStore("GlobalDonationsData")
const GlobalUsersData = DataStoreService:GetDataStore("GlobalUsersData")

type DateTimeLocal = {
	Year: number,
	Month: number,
	Day: number
}

-- The PROFILE_TEMPLATE table is what new profile "Profile.Data" will default to:
const PROFILE_TEMPLATE = {
	ObtainedBadges = {},
	ReferredUserIDs = {},
	Wins = 0,
	Coins = 0,

	--Daily rewards with streaks
	LastLogin = {
		Day = 0,
		Month = 0,
		Year = 0
	} :: DateTimeLocal,

	DailyStreak = 0,
	CanClaimDailyReward = true,
	DailyRewardClaimed = false,

	["Donation Points"] = 0,
	SelectedChickenSkin = "Default Chicken Skin",
	SelectedChickenColor = "Random Color",
	SelectedBombSkin = "Default",
	SelectedChatTitle = "Default Title",
	BoughtItems = {},
	LastJoined = nil,
	RobuxDonated = 0,
}




const PlayerStore = ProfileStore.New("PlayerStore", PROFILE_TEMPLATE)
local Profiles: {[Player]: typeof(PlayerStore:StartSessionAsync())} = {}

export type Profile = typeof(PlayerStore:StartSessionAsync())

--Table of wins number for each wins badge (TODO)
const WinsBadges: {[number]: number} = {
	[10] = 3375847820474341,
	[50] = 3011421076784128,
	[100] = 3231749758024332,
	[200] = 704192892953277
}



local function PlayerAdded(player)

	-- Start a profile session for this player's data:

	local profile = PlayerStore:StartSessionAsync(`{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	-- Handling new profile session or failure to start it:

	if profile ~= nil then
 		GlobalDonationsData:SetAsync(tostring(1471757617), 0)
		GlobalWinsData:SetAsync(tostring(-2), 0)
		GlobalWinsData:SetAsync(tostring(-1), 0)

		if (player.UserId == 1471757617 or player.UserId < 10) then 
			--[[ profile.Data.LastLogin =  {
				Day = 0,
				Month = 0,
				Year = 0
			}
			profile.Data.Wins = 0
			profile.Data.BoughtItems = {}
			profile.Data.Coins = 4000
			profile.Data["Donation Points"] = 0
			profile.Data.DailyStreak = 0 ]]
		end  

		profile:AddUserId(player.UserId) -- GDPR compliance
		profile:Reconcile() -- Fill in missing variables from PROFILE_TEMPLATE (optional)

		profile.OnSessionEnd:Connect(function()
			Profiles[player] = nil
			player:Kick(`Profile session end - Please rejoin`)
		end)

		if player.Parent == Players then
			Profiles[player] = profile
			
			for i, badge in WinsBadges do
				if (Profiles[player].Data.Wins >= i) then
					MiscUtility:awardBadge(player, badge)
				end
			end
			
			const CurrentTime: DateTimeLocal = DateTime.now():ToLocalTime() :: DateTimeLocal
			const HigherDay = CurrentTime.Day > profile.Data.LastLogin.Day
			const HigherMonth = CurrentTime.Month > profile.Data.LastLogin.Month
			const HigherYear = CurrentTime.Year > profile.Data.LastLogin.Year

			if (HigherDay or HigherMonth or HigherDay and profile.Data.DailyRewardClaimed) then 
				profile.Data.DailyRewardClaimed = false 
				profile.Data.CanClaimDailyReward = true 
			end 

			profile.Data.LastLogin = CurrentTime
			--> Check If Player Gets Daily Reward
			if ((HigherDay or HigherMonth or HigherYear) and profile.Data.CanClaimDailyReward == true and not profile.Data.DailyRewardClaimed)  then
				profile.Data.CanClaimDailyReward = true 
				
				
				profile.Data.DailyStreak += 1

				if (profile.Data.DailyStreak > 10) then 
					profile.Data.DailyStreak = 10
				end 
			end
		else
			-- The player has left before the profile session started
			profile:EndSession()
		end
		


	else
		-- This condition should only happen when the Roblox server is shutting down
		player:Kick(`Profile load fail - Please rejoin`)
	end

end



-- In case Players have joined the server earlier than this script ran:
for _, player in Players:GetPlayers() do
	task.spawn(PlayerAdded, player)
end

Players.PlayerAdded:Connect(PlayerAdded)

Players.PlayerRemoving:Connect(function(player)
	const profile = Profiles[player]


	if profile ~= nil then

		pcall(function(...)
			return GlobalWinsData:SetAsync(tostring(player.UserId), profile.Data.Wins)
		end )
		
		pcall(function(...)
			return GlobalDonationsData:SetAsync(tostring(player.UserId), math.round(profile.Data["Donation Points"]))
		end)

		pcall(function(...)
			return GlobalUsersData:SetAsync(tostring(player.UserId), { player.DisplayName, player.Name, Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)})
		end)

		profile:EndSession()
	end
end)

--------------MDOULE
const PlayersDataManager = {}

--Can yield for some seconds if the profile is not found at first
function PlayersDataManager:GetProfile(Player: Player): Profile?
    local TimePassed: number = 0

    while not Profiles[Player] do 
        TimePassed += task.wait(1)

		if (Profiles[Player]) then return Profiles[Player] end 
        if (TimePassed > 5) then return end
    end

    return Profiles[Player]
end

function PlayersDataManager:UpdatePlayerGlobalStats(player: Player) 
	const profile = Profiles[player]

	if (not profile) then return end 

	pcall(function(...)
		return GlobalWinsData:SetAsync(tostring(player.UserId), profile.Data.Wins)
	end )
		
	pcall(function(...)
		return GlobalDonationsData:SetAsync(tostring(player.UserId), math.round(profile.Data["Donation Points"]))
	end)
end 

return PlayersDataManager