local ReplicatedStorage = game:GetService("ReplicatedStorage")
-------------SERVICES

-------------MODULES
const BotsManager = require("@self/BotsManager")
const ChickenCharactersSkins = require("@self/ChickenCharactersManager")
const ChickenCharactersManager = require("@self/ChickenCharactersManager")
const FriendsReferralManager = require("@self/FriendReferralManager")
const BadgesManager = require("@self/BadgesManager")
const ShopItemsManager = require("@self/ShopItemsManager")
const PlayersEffectsManager = require("@self/PlayersEffectsManager")
const RoundManager = require("@self/RoundManager")
const HeadBombsManager = require("@self/HeadBombsManager")
const PlrsHitboxesManager = require("@self/PlayerHitboxesManager")
const WeatherSystemManager = require("@self/WeatherSystemManager")
local ChickenSkinsManager = require(script.ChickenSkinsManager)
const LeaderboardManager = require("@self/LeaderboardManager")
const GlobalLeaderboardsManager = require("@self/GlobalLeaderboardsManager")
const MarketplaceReceiptManager = require("@self/MarketplaceReceiptManager")
const PlayersRoleInGroupManager = require("@self/PlayersRoleInGroupManager")
const DeathFeedbackManager = require("@self/DeathFeedbackManager")
const GiveCoinsManager = require("@self/GiveCoinsManager")
const Chrono = require("@game/ReplicatedStorage/Shared/ModuleScripts/Libraries/chrono")
const DailyRewardsManager = require("@self/DailyRewardsManager")


-------------VARIABLES
BotsManager:Init()
ChickenCharactersManager:Init()
DailyRewardsManager:Init()
FriendsReferralManager:Init()
BadgesManager:Init()
GiveCoinsManager:Init()
PlayersRoleInGroupManager:Init()
PlayersEffectsManager:Init()
ShopItemsManager:Init()
DeathFeedbackManager:Init()
GlobalLeaderboardsManager:Init()
--ObbyManager:Init()
ChickenSkinsManager:Init()
RoundManager:Init()
HeadBombsManager:Init()
PlrsHitboxesManager:Init()
LeaderboardManager:Init()
MarketplaceReceiptManager:Init()
WeatherSystemManager:Init()
Chrono.Start() --Chrono is a better replicator for games so players actually see where other players are, as Roblox default
--replicators have some delay when sending characters info.

