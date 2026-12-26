-------------SERVICES

-------------MODULES
const GameplayFeedback = require("@self/GameplayFeedback")
const ChickenCharacterHandler = require("@self/ChickenCharacterHandler")
const ChickenSkinsHandler = require("@self/ChickenSkinsHandler")
const CreateExplosionsVFXHandler = require("@self/CreateExplosionsVFXHandler")
const CharacterMovement = require("@game/ReplicatedStorage/Client/ModuleScripts/CharacterMovement")
const PlayerEffects = require("@self/PlayersEffects")
const SoundsListeningToCharacter = require("@self/SoundsListeningToCharacter") 
const TeleportHandler = require("@self/TeleportHandler")
const DonationsPlatforms = require("@self/DonationsPlatforms")
const JoinGroupPlatform = require("@self/JoinGroupPlatform")
const InviteFriendsPlatform = require("@self/InviteFriendsPlatform")
const CheckOutSkinsPlatform = require("@self/CheckOutSkinsPlatform")
const _WaterTxtAnimModule = require("@self/WaterTextureAnimation")
const GameMusicManager = require("@self/GameMusicManager")
const LocalHitboxDetection = require("@self/LocalHitboxDetection")
const SpectatorUserXRays = require("@self/SpectatorUserXRays")
const PlayerMarkers = require("@self/PlayerMarkers")
const GameOver = require("@self/GameOverModule.luau")

const SpectatorMode = require("@self/SpectatorMode")
const TopBarIconsModule = require("@self/TopBarIconsModule.luau")
const Chrono = require("@game/ReplicatedStorage/Shared/ModuleScripts/Libraries/chrono")

const ChatTagsHandler = require("@self/ChatTagsHandler")
const ServerMessagesHandler = require("@self/ServerMessagesHandler")

--Skins
--const BombsSkins = require("@self/BombsSkins")

--Interface
const MiscUI_Module = require("@game/ReplicatedStorage/Client/ModuleScripts/Interface/MiscUI_Module")
const DailyRewardsUI_Module = require("@game/ReplicatedStorage/Client/ModuleScripts/Interface/DailyRewardsUI_Module")
const RoundUI_Module = require("@game/ReplicatedStorage/Client/ModuleScripts/Interface/RoundUI_Module")
const GameOverUI_Module = require("@game/ReplicatedStorage/Client/ModuleScripts/Interface/GameOverUI_Module")
const NotificationTextUI_Module = require("@game/ReplicatedStorage/Client/ModuleScripts/Interface/NotificationTextUI_Module")
const ShopUI_Module = require("@game/ReplicatedStorage/Client/ModuleScripts/Interface/ShopUI_Module")

--MISC
const InWorldNotifications = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/InWorldNotifications")

-------------VARIABLES
Chrono.Start() --Chrono is a better replicator for games so players actually see where other players are, as Roblox default
--replicators have some delay when sending characters info.

GameplayFeedback:Init()
ChickenCharacterHandler:Init()
ChickenSkinsHandler:Init()
CreateExplosionsVFXHandler:Init()
PlayerMarkers:Init()
PlayerEffects:Init()
CharacterMovement:Init()
SoundsListeningToCharacter:Init() --Roblox sets sounds listener to camera instead of character by default, this module changes that
TeleportHandler:Init()
GameOver:Init()
DonationsPlatforms:Init()
CheckOutSkinsPlatform:Init()
JoinGroupPlatform:Init()
InviteFriendsPlatform:Init()
GameMusicManager:Init()

SpectatorMode:Init()
ChatTagsHandler:Init()
TopBarIconsModule:Init()
LocalHitboxDetection:Init()

InWorldNotifications:Init()
--BombsSkins:Init()

ServerMessagesHandler:Init()

--Init interface modules
MiscUI_Module:Init()
DailyRewardsUI_Module:Init()
RoundUI_Module:Init()
GameOverUI_Module:Init()
--MovementButtonsUI_Module:Init()
NotificationTextUI_Module:Init()
ShopUI_Module:Init()

