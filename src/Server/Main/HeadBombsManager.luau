-------------SERVICES
local Players = game:GetService("Players")
local Preloaded = game:GetService("Preloaded")
const ServerScriptService = game:GetService("ServerScriptService")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TweenService = game:GetService("TweenService")

-------------MODULES
const MatchData = require("../MatchData")
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")
local InWorldNotifications = require(ReplicatedStorage.Shared.ModuleScripts.Misc.InWorldNotifications)
const BombSkinsInfo = require("@game/ReplicatedStorage/Shared/ModuleScripts/ShopItemsInfo")
const PlayerDataManager = require("./PlayerDataManager")

-------------EVENTS
const PlayerHitboxTouched: RemoteEvent = ReplicatedStorage.Shared.Events.PlayerHitboxTouched
const CreateExplosionVFX_Event: RemoteEvent = ReplicatedStorage.Shared.Events.Misc.CreateExplosionVFX
const BombUserXRays_Event: RemoteEvent = ReplicatedStorage.Shared.Events.BombUserXRays
const NotificationText_Event: RemoteEvent = ReplicatedStorage.Shared.Events.Misc.NotificationTextEvent
const GiveCoinsToPlayer_Event: BindableEvent = ServerScriptService.GiveCoinsToPlayer
const BombUserActivated: RemoteEvent = ReplicatedStorage.Shared.Events.Misc.BombUserActivated

const PutPlayerMarkers = ReplicatedStorage.Shared.Events.Misc.PutPlayerMarkers

const ServerMessage = ReplicatedStorage.Shared.Events.Misc.ServerMessage

const SendPlayerFlying = ReplicatedStorage.Shared.Events.SendPlayerFlying

-------------TYPES
type ActiveBomb = {
    BombCharacter: Model,
    BombSkin: string,
    BombModel: typeof(ReplicatedStorage.Shared.Assets.HeadBombModel), --This gives us luau intellisense with everything that the bomb model has
    BombWeld: WeldConstraint,
    BombExplosion: Explosion,
    TimeCounter: TextLabel,
    TimeLeft: number,
    Transferrable: boolean,
}

-------------VARIABLES
type ChickenChar = typeof(ReplicatedStorage.Client.Assets.ChickenChar)
const BotsFolder = workspace.Game.Bots
const Assets = ReplicatedStorage.Shared.Assets
const BombModel = Assets.HeadBombModel

const ActiveBombs: {[string]: ActiveBomb} = {}
const CachedBombModels: {typeof(BombModel)} = {}
const CachedWelds: {WeldConstraint} = {}
--Tweening infos for player feedback 
const LowTimeTweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 1, true)

--The more a name appears here, the more likely is its sound to appear
const TransferringBombAudiosNames = {

    "TransferBomb",
    "TransferBomb2",
    "TransferBomb2",
    "TransferBomb3",
    "TransferBomb3",
    "TransferBomb5",
    "TransferBomb5",
    "TransferBomb_RubberChicken"
}

const DeathMessages = {
    "got a little too close to the bomb!",
    "forgot to pass the bomb!",
    "exploded into pieces!",
    "couldn't handle the heat!",
    "went out with a bang!",
    "couldn't outrun the fuse!",
    "had a blast!",
    "became a human firework!",
    "didn't make it in time!",
    "is now part of the scenery.",
    "failed bomb disposal training.",
    "couldn't escape the explosion!",
    "was caught in the blast!",
    "ran out of time!",
    "got blown away!",
}

local BombPassMessages: {string} = {
    "Passed the hot potato!",
    "Said NOT IT!",
    "Shared the explosive love!",
    "Gave someone a little surprise!",
    "Got rid of their problem!",
    "Passed the ticking time bomb!",
    "Made it someone else's problem!",
    "Chose violence!",
    "Delivered a special package!",
    "Said goodbye to the bomb!",
    "Just changed someone's plans!",
    "Doesn't want to explode today!",
    "Passed the spicy chicken!",
    "Outsourced the explosion!",
    "Rejected the bomb!",
    "Gave someone a ticking present!",
    "Played hot potato!",
    "Transferred the danger!",
    "Escaped certain doom!",
    "Passed the responsibility!",
    "Said good luck!",
    "Found a new victim!",
    "Spread the chaos!",
    "Made a quick delivery!",
    "Passed the problem along!",
}
-------------FUNCTIONS

const function ExplodeCharacter(BombCharacter: ChickenChar, player: Player?, CharacterOrientationAsFlyingDirection: boolean)
    if (player and player:GetAttribute("BombUser") and BombCharacter ~= player.Character) then return end 


    const UserCharacter: ChickenChar = player and player.Character or BombCharacter
    const CharacterPrimaryPart = UserCharacter.PrimaryPart
    const CharacterHumanoid = UserCharacter:FindFirstChildWhichIsA("Humanoid")

    if (CharacterHumanoid) then 
        CharacterHumanoid.BreakJointsOnDeath = false 
       
    end     

    const RandomDirection: Vector3 = Vector3.new(math.random(-200, 200), 1, math.random(-200, 200)).Unit
    const FlyDirection: Vector3 = CharacterOrientationAsFlyingDirection and RandomDirection or (BombCharacter:GetPivot().Position - UserCharacter:GetPivot().Position).Unit
    
    
    UserCharacter:SetAttribute("HitByBomb", true)

    SendPlayerFlying:FireAllClients(UserCharacter, FlyDirection)
    ServerMessage:FireAllClients(`<font color="#dc143c">{player and player.DisplayName or "BOT"}  {DeathMessages[math.random(1, #DeathMessages)]}</font>`)
    InWorldNotifications:CreateNotification(BombCharacter:GetPivot().Position, string.upper(DeathMessages[math.random(1, #DeathMessages)]), Color3.fromRGB(255, 111, 111))
    
   
    --If we dont disable dead state inmmediately after dying then the character wont be sent flying
    
    
    task.delay(1, function()
       CharacterHumanoid.Health = 0
    end)


--[[     const LinearVelAttachment = Instance.new("Attachment")
    const LinearVelocity = Instance.new("LinearVelocity")
    LinearVelocity.Attachment0 = LinearVelAttachment
    LinearVelocity.MaxForce = 140000
    LinearVelocity.VectorVelocity = (FlyDirection * 160) * Vector3.new(1,0,1) + Vector3.new(0, 70, 0)

    const UpperTorso: BasePart? = UserCharacter:FindFirstChild("UpperTorso") :: BasePart?
    const Torso: BasePart? = UserCharacter:FindFirstChild("Torso") :: BasePart?

    --We have to attach linear velocity to the torsos because putting it into the root parts
    --when the character humanoid health is zero for some reason only ends up moving the root part only
    if (UpperTorso) then 
        LinearVelAttachment.Parent = UpperTorso
        LinearVelocity.Parent = UpperTorso --R15 torso
    elseif (Torso) then 

        LinearVelAttachment.Parent = Torso
        LinearVelocity.Parent = Torso --R6 torso
    end ]]



--[[     task.delay(0.5, function()
        LinearVelocity:Destroy()
    end) ]]



    

end 

const function StartCheckingActiveBombs()

    while task.wait(1) do
        for k: string, ActiveBomb in ActiveBombs do
            --If this ever happens it means that the bomb model has disappeared for whatever reason
            if (not ActiveBomb.BombModel:FindFirstChild("BombSphere")) then 
                HeadBombsManager:DeleteBomb(ActiveBomb.BombCharacter.Name)
                continue
            end

            const NewTimeLeft = ActiveBomb.TimeLeft - 1
            ActiveBomb.TimeLeft = NewTimeLeft
            ActiveBomb.TimeCounter.Text = NewTimeLeft
            
            if (NewTimeLeft == 6) then 
                MiscUtility:CreateAndPlaySound("JustBeforeBombExplosion", ActiveBomb.BombModel:FindFirstChild("BombSphere"))
            end 

            if (NewTimeLeft <= 10) then 
                const LowTimeTextTween = TweenService:Create(ActiveBomb.TimeCounter, LowTimeTweenInfo, {TextColor3 = Color3.new(1, 0, 0)})
                const LowTimeBombRepeatCount = 10 / NewTimeLeft
                const LowTimeBombTweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, LowTimeBombRepeatCount, true)
                const LowTimeBombTween = TweenService:Create(ActiveBomb.BombModel.BombSphere, LowTimeBombTweenInfo, {Color = Color3.new(0.984314, 0.007843, 0.007843)})
                
                LowTimeTextTween:Play()
                LowTimeBombTween:Play()
                
                task.spawn(function()
                    if (NewTimeLeft > 3) then return end
                    for i = 0, 3 - NewTimeLeft, 1 do 
                        const TickSound: Sound? = MiscUtility:CreateAndPlaySound("Bomb_Tick", ActiveBomb.BombModel.BombSphere)
                        if (not TickSound) then continue end
                        TickSound.Volume = 0.3 / NewTimeLeft
                       
                        task.wait(TickSound.TimeLength )
                    end
                end)

                LowTimeBombTween.Completed:Connect(function(a)
                end)
            end 

            if (NewTimeLeft <= 0) then 
                const BombPosition: Vector3 = ActiveBomb.BombModel:GetPivot().Position
        
                
    
                MiscUtility:CreateAndPlaySound("Explosion", nil, BombPosition)
                
                const BombUser: Player? = Players:GetPlayerFromCharacter(ActiveBomb.BombCharacter)
                HeadBombsManager:DeleteBomb(ActiveBomb.BombCharacter.Name, BombUser)  
                if (MatchData.Gamemode == "MEGA BOMB") then 
                    for i, player in Players:GetPlayers() do 
                        if (not ActiveBomb.BombCharacter or not ActiveBomb.BombCharacter.PrimaryPart) then continue end 
                        if (not player.Character or not player.Character.PrimaryPart) then continue end 

                        if (player == BombUser) then 
                            ExplodeCharacter(ActiveBomb.BombCharacter, player, true)
                        else
                            if ((ActiveBomb.BombCharacter:GetPivot().Position-player.Character:GetPivot().Position).Magnitude > 20) then continue end 
                            ExplodeCharacter(ActiveBomb.BombCharacter, player, false)
                        end
                    end

                    for i, bot: Model in BotsFolder:GetChildren() do 
                        if (not ActiveBomb.BombCharacter or not ActiveBomb.BombCharacter.PrimaryPart) then continue end 
                        
                        if (bot == ActiveBomb.BombCharacter) then 
                            ExplodeCharacter(ActiveBomb.BombCharacter, nil, true)
                        else 
                            if ((ActiveBomb.BombCharacter:GetPivot().Position-bot:GetPivot().Position).Magnitude > 20) then continue end 
                            ExplodeCharacter(bot, nil, false)
                        end 

                    end 

                   
                else 
  
                    ExplodeCharacter(ActiveBomb.BombCharacter, BombUser, true)
                end 
                CreateExplosionVFX_Event:FireAllClients(BombPosition, ActiveBomb.BombSkin, MatchData.Gamemode == "MEGA BOMB")
                
            end

            
        end
    end
end

-------------MODULE
HeadBombsManager = {}

--Can either be a player character or a normal rig with humanoid and a head. If given a player character
-- the bomb skin info will be used to color
function HeadBombsManager:SetBomb (Character: typeof(ReplicatedStorage.Client.Assets.ChickenChar), TimeBeforeExploding: number?, TimeBeforeTransferrable: number?, TripCharacter: boolean?)
    if (not Character) then return end 
    if (not Character.PrimaryPart) then return end 
    if (Character:GetAttribute("HitByBomb")) then return end 
    const Player: Player? = Players:GetPlayerFromCharacter(Character)
    BombUserActivated:FireAllClients(Player)

    const Humanoid: Humanoid? = Character:FindFirstChildWhichIsA("Humanoid")

    if (not Humanoid or Humanoid.Health <= 0) then return end 

    const BombPosAtt: Attachment = Character.HumanoidRootPart.BombPos
    const PlayerProfile = Player and PlayerDataManager:GetProfile(Player) or nil

    if (Player and not PlayerProfile) then 
        warn(`Could not find player profile of {Player.DisplayName}. Necessary to get selected bomb skin data`)
        return
    end 

    const SelectedSkinInfo = PlayerProfile and BombSkinsInfo[PlayerProfile.Data.SelectedBombSkin] or BombSkinsInfo["Default"]
    local NewBombModel = BombModel:Clone()

    if (not NewBombModel:FindFirstChild("BombSphere") and CachedBombModels[1]) then
       NewBombModel = BombModel:Clone()
       table.remove(CachedBombModels, 1)  
    end 

    
    NewBombModel.BombSphere.Color = Color3.fromRGB(17, 17, 17)
    NewBombModel.BombSphere.BombUI.TimeCounter.Text = TimeBeforeExploding or MatchData.BombWaitExplosionTime 
    NewBombModel:PivotTo(CFrame.new(BombPosAtt.WorldPosition) * CFrame.Angles(math.rad(90), 0, 0))
    NewBombModel:ScaleTo(0.1)

    MiscUtility:tweenScale(0, MatchData.Gamemode == "MEGA BOMB" and 2.8 or 1, TweenInfo.new(0.3), NewBombModel)
    --NewBombModel:ScaleTo(MatchData.Gamemode == "MEGA BOMB" and 2.8 or 1)
    NewBombModel.Parent = Character

    if (Humanoid) then 
        Character.Destroying:Connect(function()
            HeadBombsManager:DeleteBomb(Character.Name)
        end)
    end 

    for SkinPartName, SkinPartInfo in SelectedSkinInfo.Parts do 
        const Part: MeshPart = NewBombModel:FindFirstChild(SkinPartName)

        if (not Part) then 
            warn("Could not find part " .. SkinPartName)
            continue 
        end 

        Part.Color = SkinPartInfo.Color
        Part.Material = SkinPartInfo.Material
    end 
    
    const NewWeld = Instance.new("WeldConstraint")
    NewWeld.Enabled = true
    NewWeld.Name = "BombWeld"
    NewWeld.Part0 = NewBombModel.PrimaryPart
    NewWeld.Part1 = Character.Torso
    NewWeld.Parent = NewBombModel

    --This is just a safeguard to avoid bots characters destroying but the whole cached data stuff


    if (TripCharacter) then
        Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
    end 
   
    table.remove(CachedBombModels, 1)
    table.remove(CachedWelds, 1)

    const BombExplosion = Instance.new("Explosion")
    BombExplosion.BlastRadius = 20


    const NewActiveBomb: ActiveBomb = {
        BombCharacter = Character,
        BombSkin = PlayerProfile and PlayerProfile.Data.SelectedBombSkin or "Default",
        BombModel = NewBombModel,
        BombWeld = NewWeld,
        BombExplosion = BombExplosion,
        TimeCounter = NewBombModel.BombSphere.BombUI.TimeCounter,
        TimeLeft = TimeBeforeExploding or MatchData.BombWaitExplosionTime ,
        Transferrable = false
    }
    
    if (MatchData.Gamemode ~= "NORMAL" and Player) then 
        MiscUtility:ChangeCharSpeedAndJmp(Character, MatchData.RoundWalkSpeed + 15, MatchData.RoundJumpPower + 5)  
    end 

    task.delay(TimeBeforeTransferrable or 1.3, function()
        NewActiveBomb.Transferrable = true
    end)
    
    ActiveBombs[Character.Name] = NewActiveBomb

    if (Player) then 
        Player:SetAttribute("BombUser", true)
        Player.CharacterRemoving:Once(function(a0: Model)
            HeadBombsManager:DeleteBomb(Player.Name)
        end)

        BombUserXRays_Event:FireClient(Player, "Enable")
        
        
        NotificationText_Event:FireClient(Player, "YOU GOT THE BOMB", Color3.new(1, 0, 0), 0.3, "YouGotBomb")
        
    end 

    PutPlayerMarkers:FireAllClients(true)
end

--Returns true if the transfer was succesful, returns a second boolean "false" if the gamemode was normal,
--thats the boolean to indicate the original bomb stayed or got destroyed
function HeadBombsManager:TransferBomb (OriginalBombCharacter: Model?, TouchedCharacter: Model): (boolean?, boolean?)
    if (not OriginalBombCharacter or not TouchedCharacter) then return end 
    if (OriginalBombCharacter == TouchedCharacter) then return end 
    if (TouchedCharacter:GetAttribute("BotHasBomb")) then return end 

    const OriginalBombUser = Players:GetPlayerFromCharacter(OriginalBombCharacter)
    const TouchedPlayer = Players:GetPlayerFromCharacter(TouchedCharacter)

    --For players only check
    if (OriginalBombUser and not OriginalBombUser:GetAttribute("BombUser")) then return end 
    if (TouchedPlayer and TouchedPlayer:GetAttribute("BombUser")) then return end 
 

    --For bots characters only
    if (not OriginalBombUser and not OriginalBombCharacter:GetAttribute("BotHasBomb")) then return end
    const OGActiveBomb: ActiveBomb = ActiveBombs[OriginalBombCharacter.Name]

    if (not OGActiveBomb) then return end 
    if (OGActiveBomb.Transferrable == false) then return end 

    if (OriginalBombUser) then 
        print("TAGGED SOMEONE")
        const ChickensTaggedUntilNow = OriginalBombUser:GetAttribute("ChickensTagged") or 0 :: number
        OriginalBombUser:SetAttribute("ChickensTagged", ChickensTaggedUntilNow + 1)
        OriginalBombUser:SetAttribute("TaggedSomeoneRecently", true)

        if (not TouchedPlayer and not TouchedCharacter:GetAttribute("BotHasBomb")) then 
            TouchedCharacter:SetAttribute("BotHasBomb", true)
        end

        task.delay(0.15, function()
            OriginalBombUser:SetAttribute("TaggedSomeoneRecently", nil)
        end)
        
    end 

    MiscUtility:CreateAndPlaySound(TransferringBombAudiosNames[math.random(1, #TransferringBombAudiosNames)], TouchedCharacter.PrimaryPart, OGActiveBomb.BombModel:GetPivot().Position )

    HeadBombsManager:SetBomb(TouchedCharacter, OGActiveBomb.TimeLeft, nil, true)
    PutPlayerMarkers:FireAllClients(true)

    if (OriginalBombUser) then 
        ServerMessage:FireClient(OriginalBombUser, `<font color="#c0c0c0">You tagged</font> <font color="#dc143c">{ TouchedPlayer and TouchedPlayer.DisplayName or "BOT"}!</font> <font color="#c0c0c0">You get</font> <font color="#ffff00">2</font> <font color="#c0c0c0">coins!</font>`)
        GiveCoinsToPlayer_Event:Fire(OriginalBombUser, "Tag")
    end 

    if (MatchData.Gamemode == "NORMAL") then return true, false  end 
 
    
   
    HeadBombsManager:DeleteBomb(OriginalBombCharacter.Name)

    return true, true

end

function HeadBombsManager:DeleteBomb(CharacterName: string, Player: Player?)
    const PlrActiveBomb = ActiveBombs[CharacterName]

    if (not PlrActiveBomb) then return end 

    PlrActiveBomb.BombModel.Parent = nil
    PlrActiveBomb.BombWeld.Enabled = false 

    Player = Player or Players:GetPlayerFromCharacter(PlrActiveBomb.BombCharacter)

    if (Player) then 
        BombUserXRays_Event:FireClient(Player, "Disable")
        Player:SetAttribute("BombUser", false)
    end 

    ActiveBombs[CharacterName] = nil
    
    if (MatchData.Gamemode ~= "NORMAL" and PlrActiveBomb.BombCharacter and PlrActiveBomb.BombCharacter.Parent ~= nil and Player) then 
        MiscUtility:ChangeCharSpeedAndJmp(PlrActiveBomb.BombCharacter, MatchData.RoundWalkSpeed, MatchData.RoundJumpPower)
    end 


    table.insert(CachedBombModels, PlrActiveBomb.BombModel)

end

--Starts the checking of active bombs and all of that
function HeadBombsManager:Init ()
    PlayerHitboxTouched.OnServerEvent:Connect(function(p1: Player, p2: Player?, BotName: string?)
        if (not p1.Character) then return end
        if (p2 and p2.Character and p1:DistanceFromCharacter(p2.Character:GetPivot().Position) > 20) then return end 

        HeadBombsManager:TransferBomb(p1.Character, p2 and p2.Character or BotsFolder:FindFirstChild(BotName))    
    end)

    task.defer(StartCheckingActiveBombs)
end 

return HeadBombsManager