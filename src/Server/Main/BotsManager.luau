-------------SERVICES
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local PathfindingService = game:GetService("PathfindingService")
local CollectionService = game:GetService("CollectionService")

--------------MODULES
const MatchData = require("../MatchData")
const HeadBombManager = require("./HeadBombsManager")

-------------VARIABLES
const GenericBotNames = {
    "CoolPlayer123",
    "ShadowNinja",
    "PixelMaster",
    "NoobSlayer",
    "XxDarkWolfxX",
    "ProGamer2024",
    "BlueDragon",
    "SpeedyRunner",
    "LuckyCookie",
    "FireBlaze",
    "CrazyMonkey",
    "EpicBuilder",
    "GoldenFox",
    "StarPlayer",
    "NightHunter",
    "RandomGuy",
    "ChickenKing",
    "HappyPotato",
    "MegaDestroyer",
    "TinyWarrior",
    "FrostyPenguin",
    "SilentGhost",
    "RobloxMaster",
    "DiamondPlayer",
    "MrUnknown",
    "FastNinja",
    "CloudySky",
    "ToxicBanana",
    "LazyCat",
    "SuperPixel",
    "DarkShadow",
    "GamingLegend",
    "WaffleKing",
    "RedPanda",
    "MysticWolf",
    "BlockyHero",
    "CrazyPotato",
    "SilverKnight",
    "EpicChicken",
    "UnknownUser"
}
local ChickenCharacter = ServerStorage.ServerAssets.ChickenCharacter
local BotsFolder = workspace.Game:WaitForChild("Bots")

local UPDATE_INTERVAL = 0.05
local DETECTION_DISTANCE = 500
local ESCAPE_DISTANCE = 17
local PATH_UPDATE_DISTANCE = 8

local Bots = {}
-------------BOT CLASS

local Bot = {}
Bot.__index = Bot

local function GetBot (ID: number)
    for i, bot in Bots do 
        if (bot.ID == ID) then 
            return bot
        end 
    end

    return
end 

local function CharacterHasBomb(Character: Model): boolean
    local Player = Players:GetPlayerFromCharacter(Character)

    if Player then
        return Player:GetAttribute("BombUser") == true
    end

    return Character:GetAttribute("BotHasBomb") :: boolean
end

local function RemoveBotFromTable(ID: number)
    for i, bot in Bots do 
        if (bot.ID == ID and bot) then 
            bot:Destroy()
            table.remove(Bots, i)

            return 
        end 
    end

end 

function Bot.new(ID: number, Position: Vector3)
    local self = setmetatable({}, Bot)

    local Character = ChickenCharacter:Clone()
    Character:PivotTo(CFrame.new(Position))
    Character.Parent = BotsFolder

    self.ID = ID
    self.Character = Character :: typeof(ChickenCharacter)
    self.Humanoid = Character:WaitForChild("Humanoid")
    self.RootPart = Character:WaitForChild("HumanoidRootPart")

    self.HasBomb = false
    self.Target = nil
    self.LastDestination = nil
    self.LastPathUpdate = 0

    self.MovementToken = 0
    self.Destroyed = false

    Character.Name = ID

    Character.Head.UserDataUI.DisplayName.Text = GenericBotNames[math.random(1, #GenericBotNames)]
    Character:GetAttributeChangedSignal("BotHasBomb"):Connect(function(...)
        const BotHasBomb = Character:GetAttribute("BotHasBomb")

        self.HasBomb = BotHasBomb

        if (self.HasBomb) then 
            self.Character.BotHighlight.OutlineColor = Color3.fromRGB(255, 9, 9)
        else 
            self.Character.BotHighlight.OutlineColor = Color3.fromRGB(0, 255, 38)
        end 
    end)

    Character.PlayerHitbox.Touched:Connect(function(TouchedPart: BasePart)
        const TouchedCharacter = TouchedPart.Parent
        if (not self.HasBomb) then return end 
        if (TouchedPart.Name ~= "PlayerHitbox") then return end 
        if (not TouchedCharacter or not TouchedCharacter:IsA("Model")) then return end 

        const TouchedBot =  GetBot(tonumber(TouchedCharacter.Name) :: number)
        const TouchedPlayer = Players:GetPlayerFromCharacter(TouchedCharacter)

        if (TouchedPlayer and TouchedPlayer:GetAttribute("BombUser")) then return end 
        if (not TouchedBot and not TouchedPlayer) then return end 
        if (TouchedBot and TouchedBot.HasBomb) then return end 

        const TransferSucess, OriginalBombDestroyed = HeadBombManager:TransferBomb(Character, TouchedCharacter)


        if (TransferSucess and OriginalBombDestroyed) then 
            self.HasBomb = false 
            Character:SetAttribute("BotHasBomb", false)
            Character.BotHighlight.OutlineColor = Color3.fromRGB(0, 255, 38)
        end 

        if (TouchedBot and TransferSucess) then 
            TouchedBot.HasBomb = true 
            TouchedCharacter:SetAttribute("BotHasBomb", true)
            TouchedCharacter.BotHighlight.OutlineColor = Color3.fromRGB(255, 9, 9)
            
        end 
    end)
    return self
end

function Bot:IsAlive(): boolean
    return not self.Destroyed
        and self.Character.Parent ~= nil
        and self.Humanoid.Health > 0
end

function Bot:SetBomb()
    self.HasBomb = true 
    self.Character:SetAttribute("BotHasBomb", true)
    self.Character.BotHighlight.OutlineColor = Color3.fromRGB(255, 9, 9)
    HeadBombManager:SetBomb(self.Character)
end 


function Bot:FindTarget(): Model?
    local NearestTarget = nil
    local NearestDistance = DETECTION_DISTANCE

    local HasBomb = self.HasBomb

    local function CheckTarget(Character: Model)
        if Character == self.Character then
            return
        end

        local RootPart = Character:FindFirstChild("HumanoidRootPart")
        local Humanoid = Character:FindFirstChildOfClass("Humanoid")

        if not RootPart or not Humanoid or Humanoid.Health <= 0 then
            return
        end

        local TargetHasBomb = CharacterHasBomb(Character)

        if HasBomb and TargetHasBomb then

            return
        end

        if not HasBomb and not TargetHasBomb then
            return
        end

        local Distance = (RootPart.Position - self.RootPart.Position).Magnitude

        if Distance < NearestDistance then
            NearestDistance = Distance
            NearestTarget = Character
        end
    end

    -- Check players
    for _, Player in Players:GetPlayers() do
        if Player.Character then
            CheckTarget(Player.Character)
        end
    end

    -- Check other bots
    for _, BotCharacter in BotsFolder:GetChildren() do
        if BotCharacter:IsA("Model") then
            CheckTarget(BotCharacter)
        end
    end


    return NearestTarget
end

function Bot:GetDestination(Target: Model): Vector3?
    local TargetRoot = Target:FindFirstChild("HumanoidRootPart")

    if not TargetRoot then
        return nil
    end

    if self.HasBomb then
        -- Approach the target to pass the bomb.
        return TargetRoot.Position + TargetRoot.CFrame.LookVector * 8 --produces a smoother chase
    end

    -- Calculate escape direction.
    local AwayDirection = self.RootPart.Position - TargetRoot.Position

    if AwayDirection.Magnitude < 4 then
        AwayDirection = Vector3.new(1, 0, 0)
    end

    AwayDirection = AwayDirection.Unit

    local Angles = {0, 30, -30, 60, -60, 90, -90, 135, -135, 180}

    local RayParams = RaycastParams.new()
    RayParams.FilterType = Enum.RaycastFilterType.Exclude
    RayParams.FilterDescendantsInstances = {self.Character, Target}

    for _, Angle in Angles do
        local Direction = CFrame.fromAxisAngle(
            Vector3.yAxis,
            math.rad(Angle)
        ):VectorToWorldSpace(AwayDirection)

        local Destination = self.RootPart.Position + Direction * ESCAPE_DISTANCE

        local RayOrigin = Destination + Vector3.new(0, 5, 0)
        local RayDirection = Vector3.new(0, -15, 0)

        local Result = workspace:Raycast(RayOrigin, RayDirection, RayParams)

        if Result then
            return Destination
        end
    end

    return self.RootPart.Position
end

function Bot:MoveTo(Position: Vector3)
    if self.LastDestination
        and (Position - self.LastDestination).Magnitude < PATH_UPDATE_DISTANCE
        and os.clock() - self.LastPathUpdate < 2 then
        return
    end

    self.LastDestination = Position
    self.LastPathUpdate = os.clock()

    self.MovementToken += 1
    local Token = self.MovementToken

    task.spawn(function()
        local Path = PathfindingService:CreatePath({
            AgentRadius = 4,
            AgentHeight = 4,
            AgentCanJump = true,
            AgentCanClimb = true,
        })

        local Success = pcall(function()
            Path:ComputeAsync(self.RootPart.Position, Position)
        end)

        if not Success or Token ~= self.MovementToken or not self:IsAlive() then
            return
        end

        if Path.Status ~= Enum.PathStatus.Success then
            self.Humanoid:MoveTo(Position)
            return
        end

        for _, Waypoint in Path:GetWaypoints() do
            if Token ~= self.MovementToken or not self:IsAlive() then
                return
            end

            if Waypoint.Action == Enum.PathWaypointAction.Jump then
                self.Humanoid.Jump = true
        end

            self.Humanoid:MoveTo(Waypoint.Position)

--[[             local Reached = self.Humanoid.MoveToFinished:Wait()

            if not Reached then
                break
            end ]]
        end
    end)
end

function Bot:Update()

    if not self:IsAlive() then
        return
    end

    self.Target = self:FindTarget()

    if not self.Target then
--[[         self.MovementToken += 1
        self.LastDestination = nil
        self.Humanoid:MoveTo(self.RootPart.Position)
 ]]
        local Destination = self.RootPart.Position + Vector3.new(math.random(-400, 400), 0, math.random(-400, 400))

        if Destination then
            self:MoveTo(Destination)
        end
        return
    end

    local Destination = self:GetDestination(self.Target)

    if Destination then
        self:MoveTo(Destination)
    end
end

function Bot:Destroy()
    if self.Destroyed then
        return
    end

    self.Destroyed = true
    self.MovementToken += 1
    self.Target = nil

    self.Character:Destroy()

    
end

-------------BOT MANAGER

local LastID = 0

local BotManager = {
    
}

function BotManager:Init()
    task.defer(function()
            while true do
        BotManager:Update()
        task.wait(UPDATE_INTERVAL)
    end
end)

end 
function BotManager:Spawn(Position: Vector3)
    LastID += 1

    const ID = LastID
    const NewBot = Bot.new(ID, Position)

    table.insert(Bots, NewBot)


    return NewBot
end

function BotManager:Remove(ID: number)
    for i, bot in Bots do 
        if (bot.ID == ID) then 
            bot:Destroy()
            table.remove(Bots, i)
        end 
    end
end

function BotManager:Clear()
    for id, bot in Bots do
        bot:Destroy()
    end 

    
    table.clear(Bots)
end

function BotManager:Get(ID: number)
    return GetBot(ID)
end

function BotManager:GetAll()
    return Bots
end

function BotManager:Update()

    for i = #Bots,  1, -1 do 
        const BotInstance = Bots[i]
        if (not BotInstance) then continue end 

        if not BotInstance:IsAlive() then
            self:Remove()
            RemoveBotFromTable(BotInstance.ID)
            continue
        end

        BotInstance:Update()
    end 

end

function BotManager:SetBomb(BotID: number) 

    const Bot = BotManager:Get(BotID)
    if (not Bot) then return end 

    Bot:SetBomb()

end 

return BotManager
-------------MAIN LOOP

