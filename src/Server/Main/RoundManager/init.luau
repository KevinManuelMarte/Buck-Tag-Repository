--Connected Discord-Github / Roblox username is WoloPoint and Discord one is kevin__developer
--Discord username: kevin__developer

--ROUND MANAGER CODE


----------------------SERVICES
-- retrieve services once and reuse their references instead of repeatedly looking them up.
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const RunService = game:GetService("RunService")


-----------------------EVENTS
-- these references are resolved up front so missing event objects fail during initialization, not mid-round.
const UpdateRoundUI_Event: RemoteEvent = ReplicatedStorage.Shared.Events.UpdateRoundUI_Event
const SpectatorXRays_Event: RemoteEvent = ReplicatedStorage.Shared.Events.SpectatorUserXRays

const PutPlayerMarkers = ReplicatedStorage.Shared.Events.Misc.PutPlayerMarkers
const ServerMessage = ReplicatedStorage.Shared.Events.Misc.ServerMessage

---------------------MODULES
-- managers keep map loading, rewards, bombs, bots, and gamemode rules separate from round-state control.
const Enumerations = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/Enumerations")
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")
const LeaderboardManager = require("./LeaderboardManager")
const GamemodesManager = require("@self/GamemodesManager")
const EventsManager = require("@self/EventsManager")

const BotsManager = require("./BotsManager")
const BadgesManager = require("./BadgesManager")
const PlayerDataManager = require("./PlayerDataManager")
const HeadBombsManager  = require("./HeadBombsManager")
const MapLoader = require("./MapLoader")

const MatchData = require("../MatchData")

---------------------events
-- remote events below are the client-facing part of the round lifecycle.
const GameOver_Event: RemoteEvent = ReplicatedStorage.Shared.Events.GameOver
const TeleportPlayer: RemoteEvent = ReplicatedStorage.Shared.Events.TeleportPlayer

---------------------variables
const RoundStarted: BoolValue = workspace.Game.RoundStarted

--round settings
-- seconds are used throughout the manager so countdown values can be sent directly to the ui.
const Max_RoundTime_Seconds: number = 2 * 60 --2 minutes
local Intermission_RoundTime_Seconds: number = 10 --For waiting for the round to start at intermission stage
local RoundTime_Seconds: number = Intermission_RoundTime_Seconds --start at 30 seconds
local RoundState: number = Enumerations.RoundStatus.Intermission

-- studio's shorter test interval speeds up iteration without changing live-server timing.
if (RunService:IsStudio()) then 
    Intermission_RoundTime_Seconds = 10
end 

--lobby data
const LobbySpawn = workspace.Lobby.SpawnLocation

--round data
local _PlayersInRound: {Player} = {}

--current map data
const CurrentMap_Spawns = workspace.Game.CurrentMap.Spawns

local StartingTime = tick()
local RoundStartedTime = nil
local RoundsDone = 0


-- use matching keys across the configuration tables below; each mode must have an entry in every table.
const AvailableGamemodes = {
    "NORMAL",
    "MEGA BOMB",
    "LAST ONE WINS",
    "FALLING FLOOR",
    "PAINT THE FLOOR",
    "PROP HUNT",
}




-- colors are presentation data only; the server sends the selected mode name and color to the ui.
const GamemodeColors = {
    ["NORMAL"] = Color3.fromRGB(255, 255, 255),
    ["LAST ONE WINS"] = Color3.fromRGB(255, 31, 31),
    ["MEGA BOMB"] = Color3.new(1, 0.333333, 0),
    ["FALLING FLOOR"] = Color3.new(0.584314, 0, 1),
    ["PAINT THE FLOOR"] = Color3.new(0.07451, 0.831373, 1),
    ["PROP HUNT"] = Color3.new(0.235294, 1, 0.062745)
}

-- explosion delay is separate from total round duration because modes can change bomb pacing.
const GamemodeBombExplosionTimes = {
    ["NORMAL"] = Max_RoundTime_Seconds - 6,
    ["LAST ONE WINS"] = 22,
    ["MEGA BOMB"] = 18,
    ["FALLING FLOOR"] = 16,
    ["PAINT THE FLOOR"] = 16,
    ["PROP HUNT"] = 30,
}

-- each mode owns its duration so the main state machine does not need mode-specific timer branches.
const GamemodeRoundsTime = {
    ["NORMAL"] = Max_RoundTime_Seconds,
    ["LAST ONE WINS"] = 3 * 60 + 30,
    ["MEGA BOMB"] = 5 * 60 + 30,
    ["FALLING FLOOR"] = 3 * 60 + 30,
    ["PAINT THE FLOOR"] = 3 * 60 + 30,
     ["PROP HUNT"] = 3 * 60 + 30
}

-- map type controls which map pool the loader searches, keeping incompatible map mechanics out of a mode.
const GamemodesMapsType = {
    ["NORMAL"] = "NormalMaps",
    ["LAST ONE WINS"] = "NormalMaps",
    ["MEGA BOMB"] = "NormalMaps",
    ["FALLING FLOOR"] = "FallingFloor",
    ["PAINT THE FLOOR"] = "PaintTheFloor",
    ["PROP HUNT"] = "PropHunt" 
}

-- disabling random events prevents extra mechanics from interfering with modes that already modify the arena.
const GamemodesEventsEnabled = {
    ["NORMAL"] = true,
    ["LAST ONE WINS"] = true,
    ["MEGA BOMB"] = true,
    ["FALLING FLOOR"] = false,
    ["PAINT THE FLOOR"] = false,
    ["PROP HUNT"] = true,
}
--------------------------functions
-- Chooses random players from an array, making sure each entry in the returned array is unique
const function SelectPlayersRandomly (AvailablePlayers: {Player}, Quantity: number) : {Player}?
    local AvailablePlayers_Cloned = table.clone(AvailablePlayers) --So we dont delete data that can be used later
    if (Quantity >= #AvailablePlayers) then
        return warn(`There are not enough players to select`)
    end

    local SelectedPlayers: {Player} = {}

    for i = 1, Quantity, 1 do 
        -- choose from the shrinking copy so every remaining player has an equal chance.
        local RandomIndex: number = math.random(1, #AvailablePlayers_Cloned)
        local SelectedPlayer: Player = AvailablePlayers_Cloned[RandomIndex] 

        table.insert(SelectedPlayers, SelectedPlayer)
        -- removing the chosen entry guarantees the next iteration cannot pick the same player.
        table.remove(AvailablePlayers_Cloned, RandomIndex)
    end

    return SelectedPlayers
end

-- cleanup is defensive: characters may disappear between the player list lookup and humanoid lookup.
const function KillAllPlayers()
    for i, player in Players:GetPlayers() do 
        if (not player.Character) then continue end
        
        local humanoid = player.Character:FindFirstChildWhichIsA("Humanoid")

        if (humanoid) then humanoid.Health = 0 end
    end 
end 

-- the empty-spawn fallback prevents an indexing error, but map configuration should still provide at least one spawn.
const function GetRandomSpawnFromCurrentMap (): Part
    local CurrentSpawns = CurrentMap_Spawns:GetChildren()
    local SelectedSpawn: Part? = CurrentSpawns[math.random(1, #CurrentSpawns)]

    if (not SelectedSpawn) then 
        warn("No spawn was found!")
        return Instance.new("Part")
    end 

    return SelectedSpawn
end

-- teleport through the client event because the client-side teleport handler owns the movement transition.
-- due to using chrono module, there are some times where we have to also change the player character
--cframe from the server aswell
const function TeleportAllPlayersToSpawn() 
    for i, player in Players:GetPlayers() do 
        if (not player.Character) then continue end 
        if (player:GetAttribute("BombUser")) then 
            HeadBombsManager:DeleteBomb(player)
        end 

        -- reset this attribute before sending the player out of the match.
        player:SetAttribute("Playing", false)

        TeleportPlayer:FireClient(player, LobbySpawn.Position + Vector3.new(math.random(0, 12), 8, math.random(0, 12)))

        
    end
end

-- this is a recovery check, not an elimination check; falling below the map should not automatically remove a participant.
--checks for absent players in lobby that are supposed to be playing in the round
const function CheckForAbsentPlayers() 
    for i, player in _PlayersInRound do 
        local Character = player.Character
        if (not Character) then continue end 

        local PlayerPos: Vector3 = Character:GetPivot().Position
        if (PlayerPos.Y > -10) then 
            local Spawn = GetRandomSpawnFromCurrentMap()
            TeleportPlayer:FireClient(player, Spawn.Position)

        end 
    end 
end 

-- the win type selects the reward amount, while the winners array determines who receives it.
const function DeclareWinners(Winners: {Player}, WinType: "BombUsers" | "Runners" | "LastOne" | "PAINT THE FLOOR" | "None")
    local CoinsRewards = {
        ["Runners"] = 20,
        ["BombUsers"] = 5,
        ["LastOne"] = 40,
        ["PAINT THE FLOOR"] = 40,
        ["FALLING BLOCKS"] = 30,
        ["None"] = 5,
    }

    -- remote payloads should contain serializable identifiers rather than player instances.
    local WinnersIDs: {number} = {}
    local WinReward: number = CoinsRewards[WinType]
    for i, Winner in Winners do 
        table.insert(WinnersIDs, Winner.UserId)
        -- reward persistence can yield, so it runs independently from the winner announcement.
        task.spawn(function()
            if (not Winner) then return end 
            local Profile = PlayerDataManager:GetProfile(Winner)

            -- profiles may not be ready or may have failed to load; avoid writing through a missing profile.
            if (Profile) then 
                Profile.Data.Wins += 1
                Profile.Data.Coins += WinReward

                PlayerDataManager:UpdatePlayerGlobalStats(Winner)
                BadgesManager:CheckForBadges(Winner, "Wins")
                LeaderboardManager:UpdatePlayerStats(Winner)
            end
        end)

        if (not Winner) then return end 
        ServerMessage:FireAllClients(`<font color="#76ff7a">{Winner.DisplayName}</font> has won the round! They get <font color="#fff099">{WinReward}</font> coins as a reward!`)
    end 

    GameOver_Event:FireAllClients(WinnersIDs, WinType, WinReward)

end 

const function GetAlivePlayers(): {Player}
    const AlivePlayers = {}

    for i, player in _PlayersInRound do 
        if (not player.Character) then continue end 

        const Humanoid = player.Character:WaitForChild("Humanoid", 6) :: Humanoid

        if (Humanoid and Humanoid.Health > 0) then 
            table.insert(AlivePlayers, player)
        end 
    end 

    return AlivePlayers
end 

-- bots use the same bomb pressure as players so a low-population round can still reach an ending condition.
const function GiveBombsToBots()
    const AliveBots  = BotsManager:GetAll()
    local BotsWithBombsAmount: number = math.ceil(#AliveBots / 2)

    for i, bot in AliveBots do 
        if (BotsWithBombsAmount <= 0) then break end 
        if (bot.HasBomb) then continue end 

        bot:SetBomb()
        BotsWithBombsAmount -=1 

    end 
end 
-- return true only after declaring the result; the caller uses that value to enter the ending state.
const function CheckRoundFinish (): boolean
    if (RoundTime_Seconds <= 0) then 
        
        return true 
    end

    local BombUsersLeft: boolean = false

    for i, player in _PlayersInRound do 
        if (player:GetAttribute("BombUser") == true) then 
            BombUsersLeft = true
         end
    end 

-- bots are counted separately because their manager objects expose state differently from player instances.
    local AliveBots = BotsManager:GetAll()
    local BombBots = {}
    local BombUsers = {}
    local Runners = {}
    local Winners = {}
    local BotsHaveBombs = false

    for i, player in _PlayersInRound do 
        if (player:GetAttribute("BombUser")) then 
            table.insert(BombUsers, player)
        else 
            table.insert(Runners, player)
        end 
    end 

    for i, bot in AliveBots do 
        if (bot.HasBomb or bot.Character:GetAttribute("BotHasBomb")) then
            table.insert(BombBots, bot)
            BotsHaveBombs = true 
        end 
    end 

-- normal mode has team-style outcomes, while other modes use survival or score-based outcomes below.
    if (MatchData.Gamemode == "NORMAL") then 
        if (RoundTime_Seconds <= 0) then 
            DeclareWinners(_PlayersInRound, "Runners")
            return true
        elseif (#BombUsers > 0 and #Runners <= 0 and #BombBots == #AliveBots) then
            Winners = BombUsers
            DeclareWinners(Winners, "BombUsers")
            return true
        elseif (#Runners > 0 and #BombUsers <= 0 and not BotsHaveBombs) then
            print("sss")
            Winners = Runners
            DeclareWinners(Winners, "Runners")
            return true
        elseif (#Runners <=0 and #BombUsers <= 0) then
            print('w')
            DeclareWinners(Winners, "None")
            return true
        
        end 
-- paint mode is score-based, so the highest score matters more than which side currently has a bomb.
    elseif (MatchData.Gamemode == "PAINT THE FLOOR") then
        if (((#_PlayersInRound <= 1 and #AliveBots < 1) or (#_PlayersInRound < 1 and #AliveBots > 0)) or RoundTime_Seconds <= 0) then 
            local PlayerWithMostPoints 
            local MaxPoints 

            for i, player in Players:GetPlayers() do 
                local Points: number? = player:GetAttribute("PaintFloorPoints")
                if (not Points) then continue end 

                if (not MaxPoints or MaxPoints < Points) then 
                    PlayerWithMostPoints = player
                    MaxPoints = Points
                end 
            end 

            --declare winners
            DeclareWinners({PlayerWithMostPoints}, "PAINT THE FLOOR")
            return true
        end 

    else
-- remaining modes use a last-survivor condition, with the timer acting as a hard upper bound.
        if (((#_PlayersInRound <= 1 and #AliveBots < 1) or (#_PlayersInRound < 1 and #AliveBots > 0)) or RoundTime_Seconds <= 0 ) then 
            local Text = MatchData.Gamemode == "FALLING BLOCKS" and "FALLING BLOCKS" or "LastOne"
            DeclareWinners(_PlayersInRound, Text)
            return true 
        end 
    end 

-- when no bomb holder exists, assign bombs again so the core tag mechanic cannot stall.
    if (not BombUsersLeft and #_PlayersInRound > 1 and #GetAlivePlayers() > 1) then 
        task.wait(1)
        -- assigning a fraction of the participants spreads bomb pressure across the remaining runners.
        const SelectedUsers = SelectPlayersRandomly(_PlayersInRound, math.ceil(#_PlayersInRound / 4))

        if (not SelectedUsers) then return false end --If this happens, players in the round died somehow before this code was executed

        for i, player in SelectedUsers do
            if (player.Character and player.Character:GetAttribute("HitByBomb")) then continue end
            if (not player.Character) then continue end 
            
            const CharacterHumanoid = player.Character:FindFirstChildWhichIsA("Humanoid")

            if (CharacterHumanoid and CharacterHumanoid.Health <= 0) then continue end
            HeadBombsManager:SetBomb(player.Character)
        end

                -- reveal markers only once the round is active, not during map preparation.
        PutPlayerMarkers:FireAllClients(true)
    elseif (not BombUsersLeft and #_PlayersInRound == 1 and #AliveBots >= 1 and not BotsHaveBombs) then 
        GiveBombsToBots()
    end

    return false
end

-- the state machine is sequential: each branch performs one phase's work before the next loop iteration.
local function StartCheckingRoundStatus ()
    while task.wait(1) do

        if (RoundState == Enumerations.RoundStatus.Intermission) then


            RoundTime_Seconds -= 1
            UpdateRoundUI_Event:FireAllClients("Intermission", RoundTime_Seconds)

            if (RoundTime_Seconds > 0) then continue end 
            math.randomseed((tick() + math.random(1, 1000)) - StartingTime)
            
            MatchData.Gamemode = AvailableGamemodes[math.random(1, #AvailableGamemodes)]
        
            RoundTime_Seconds = 10
            RoundStartedTime = tick()
            RoundState = Enumerations.RoundStatus.Preparation

            -- the list is refreshed at match start so all current players are considered participants.
            _PlayersInRound = Players:GetPlayers()
            MapLoader:LoadRandomMap(GamemodesMapsType[MatchData.Gamemode])
            
            task.wait(1)
            BotsManager:Clear()

            if (#_PlayersInRound <= 1) then 
                for i = 1, 5, 1 do 
                    BotsManager:Spawn(GetRandomSpawnFromCurrentMap().Position)
                end 

            end
            for i, player in _PlayersInRound do 
                
                if (not player.Character) then continue end
                MiscUtility:ChangePlrSpeedAndJmp(player, MatchData.RoundWalkSpeed, MatchData.RoundJumpPower)
                local Spawn = GetRandomSpawnFromCurrentMap()
                TeleportPlayer:FireClient(player, Spawn.Position)
            end

            MiscUtility:CreateAndPlaySound("RoundStart")
            
            

        -- preparation is intentionally separate from progression so clients can load in before damage and bombs begin.
        elseif (RoundState == Enumerations.RoundStatus.Preparation) then 
            RoundTime_Seconds -= 1
            UpdateRoundUI_Event:FireAllClients("PREPARE FOR BATTLE", RoundTime_Seconds)
            CheckForAbsentPlayers()
            if (RoundTime_Seconds > 0) then continue end 
            -- this replicated value lets other systems distinguish preparation from active gameplay.
            -- other server systems can now safely enable gameplay-only behavior.
            RoundStarted.Value = true

            -- changing the state gates the next loop iteration into active-match processing.
            RoundState = Enumerations.RoundStatus.Progressing
            RoundTime_Seconds = GamemodeRoundsTime[MatchData.Gamemode]
            MatchData.BombWaitExplosionTime = GamemodeBombExplosionTimes[MatchData.Gamemode]
            MatchData.RoundTimeLeft = RoundTime_Seconds

            GiveBombsToBots()
            
            -- scale the initial bomb group with server population to avoid overwhelming small matches.
            const QuantityBombPlayers = math.ceil(#_PlayersInRound / 10)
            const SelectedBombPlayers: {Player} = SelectPlayersRandomly(_PlayersInRound, QuantityBombPlayers) or {}

            if (#SelectedBombPlayers <= 0 and #BotsManager:GetAll() < 1) then
                warn("For some reason there were not selected bomb players")
                RoundTime_Seconds = Intermission_RoundTime_Seconds
                RoundState = Enumerations.RoundStatus.Intermission

                KillAllPlayers()
                continue
            end

            const CurrentRoundStartedTime: number = RoundStartedTime

            for i, player in _PlayersInRound do 
                player:SetAttribute("ChickensTagged", 0)
                MiscUtility:ChangePlrSpeedAndJmp(player, MatchData.RoundWalkSpeed, MatchData.RoundJumpPower)
                if (table.find(SelectedBombPlayers, player)) then
                    MiscUtility:CreateAndPlaySound("BombUserActivation", player.Character.PrimaryPart)
                    HeadBombsManager:SetBomb(player.Character) 
                end

                -- character removal usually means death or reset; remove the player from this round only if this is still the same match.
                player.CharacterRemoving:Once(function()
                    --this check is done to prevent the situation where a player would die before the next round started,
                    --removing them from the players in round table and therefore not counting them as players

                    -- callbacks from an older character must not remove a player from a newer round.
                    if (RoundStartedTime ~= CurrentRoundStartedTime) then return end 
                    -- the callback is guarded by the round timestamp, so this removal targets the current match.
                    local playerIndex = table.find(_PlayersInRound, player)
                    if playerIndex then
                        table.remove(_PlayersInRound, playerIndex)
                    end
                    SpectatorXRays_Event:FireClient(player)
                    -- reset this replicated flag before sending the player out of the match.
                    player:SetAttribute("Playing", false)
                    player:SetAttribute("Spectator", true)
                end)


                player:SetAttribute("Playing", true)
            end
           
            
        -- mode managers and random events are started once, at the beginning of progression.
        elseif (RoundState == Enumerations.RoundStatus.Progressing) then
            MatchData.RoundTimeLeft = RoundTime_Seconds
            CheckForAbsentPlayers()
            if (CheckRoundFinish()) then 
                -- defer cleanup to the ending branch so all modes share one cleanup path.
                RoundState = Enumerations.RoundStatus.Ending
                continue
            elseif (RoundTime_Seconds == GamemodeRoundsTime[MatchData.Gamemode]) then 
                -- reveal markers only once the round is active, not during map preparation.
                PutPlayerMarkers:FireAllClients(true)
                GamemodesManager:StartGamemodeManager(MatchData.Gamemode)
                if (GamemodesEventsEnabled[MatchData.Gamemode]) then 
                    -- the mode configuration decides whether a random event is compatible.
                    EventsManager:StartRandomEvent()
                end 
            end	

            RoundTime_Seconds -= 1
            UpdateRoundUI_Event:FireAllClients(`<font color="#{GamemodeColors[MatchData.Gamemode]:ToHex()}">{MatchData.Gamemode}</font>`, RoundTime_Seconds)
            
        -- cleanup happens before deciding whether to chain another round or return to the lobby.
        elseif (RoundState == Enumerations.RoundStatus.Ending) then
            BotsManager:Clear()
            RoundStartedTime = tick()
            PutPlayerMarkers:FireAllClients(false)
            GamemodesManager:StopGamemodeManager()
            EventsManager:StopCurrentEvent()
            -- disable gameplay-only behavior before players are returned to the lobby.
            RoundStarted.Value = false
            
            for i, player in Players:GetPlayers() do 

                MiscUtility:ChangeCharSpeedAndJmp(player.Character, game.StarterPlayer.CharacterWalkSpeed, game.StarterPlayer.CharacterJumpPower)
                if (player:GetAttribute("BombUser")) then 
                    HeadBombsManager:DeleteBomb(player.Name, player)
                end 

                player:SetAttribute("Spectator", nil)
            end




            -- bonus rounds keep a low-population server active, but the counter guarantees the chain is finite.
            --this little part here is just so mathes can last to 3 rounds if there arent enough players
            --in the game
            if (#Players:GetPlayers() < 15 and RoundsDone < 3) then 
                math.randomseed((tick() + math.random(1, 1000)) - StartingTime)
                MatchData.Gamemode = AvailableGamemodes[math.random(1, #AvailableGamemodes)]
                MapLoader:LoadRandomMap(GamemodesMapsType[MatchData.Gamemode])
                RoundsDone += 1

                RoundState = Enumerations.RoundStatus.Preparation
                RoundTime_Seconds = 7

                UpdateRoundUI_Event:FireAllClients("Too few players, starting another round", RoundTime_Seconds)

                _PlayersInRound = Players:GetPlayers()


                for i, player in _PlayersInRound do 
                    -- reset these attributes before sending the player out of the match.
                    player:SetAttribute("Playing", false)
                    player:SetAttribute("Spectator", false)

                    if (not player.Character) then
                        continue 
                    end

                    MiscUtility:ChangeCharSpeedAndJmp(player.Character, MatchData.RoundWalkSpeed, MatchData.RoundJumpPower)
                    
                    if (player.Character.Humanoid.Health <= 0) then continue end

                    const Spawn = GetRandomSpawnFromCurrentMap()
                    TeleportPlayer:FireClient(player, Spawn.Position)

                end

                if (#_PlayersInRound <= 1) then 
                    for i = 1, 5, 1 do 
                        BotsManager:Spawn(GetRandomSpawnFromCurrentMap().Position)
                    end 
                end
                
                continue
            end 

            TeleportAllPlayersToSpawn()

            RoundState = Enumerations.RoundStatus.Intermission
            RoundTime_Seconds = 45
            UpdateRoundUI_Event:FireAllClients("Intermission", RoundTime_Seconds)

            _PlayersInRound = {}
            RoundsDone = 0

            
        end
        
        
    end
end 

-- this handler covers respawns during map transitions so players do not appear at the lobby spawn mid-setup.
const function CharacterAdded(Character: Model) 
    const Player: Player = Players:GetPlayerFromCharacter(Character)

    if (RoundState == Enumerations.RoundStatus.Preparation or RoundState == Enumerations.RoundStatus.Ending) then 
        const Spawn = GetRandomSpawnFromCurrentMap()

        --Due to using Chrono module for better player-server sync, we have to do this 
        --when spawning the character because the game bugs if it is not done this way.
        TeleportPlayer:FireClient(Player, Spawn.Position)
        Character:PivotTo(Spawn.CFrame)

        MiscUtility:ChangePlrSpeedAndJmp(Player, MatchData.RoundWalkSpeed, MatchData.RoundJumpPower)

        if (not table.find(_PlayersInRound, Player)) then 
            table.insert(_PlayersInRound, Player)
        end 
        
    end
end

--------------------------module
const RoundManager = {}

-- I just liked to defer the loop because it looks cleaner that way in my opinion,
-- activat the loop first and then put all the player connecitons below
function RoundManager:Init()
    task.defer(StartCheckingRoundStatus)
    
    Players.PlayerAdded:Connect(function(Player: Player)
        Player.CharacterAdded:Connect(CharacterAdded)
        Player.CharacterAppearanceLoaded:Connect(CharacterAdded)

    end)

-- remove the exact player reference so a disconnected user cannot remain in winner or alive checks.
    Players.PlayerRemoving:Connect(function(player: Player, a1: Enum.PlayerExitReason)
        const index = table.find(_PlayersInRound, player)

        if (index) then table.remove(_PlayersInRound, index) end
    end)

    --in case code got executed after some players ahd already joined
    for i, Player in Players:GetPlayers() do 
        Player.CharacterAppearanceLoaded:Connect(CharacterAdded)
    end 

end 

return RoundManager
