-------------SERVICES
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local TweenService = game:GetService("TweenService")

-------------MODULES

-------------EVENTS
const CreatePlayerEffect = ReplicatedStorage.Shared.Events.Misc.CreatePlayerEffect 

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer
const LocalGUI = LocalPlayer.PlayerGui
const GameUI = LocalGUI:WaitForChild("GameUI")
const MovementButtonsUI = GameUI.MovementButtonsUI
const SprintBar = MovementButtonsUI.SprintBar
const SprintBar_Fill = SprintBar.Fill

local LocalHumanoid: Humanoid?
local DefaultWalkSpeed = 16

const MaxStamina = 100
const SprintWalkSpeed = 80

const StaminaDrain = 25 -- Per second
const StaminaRegeneration = 20 -- Per second

local CurrentStamina = MaxStamina
local IsSprinting = false

local StoppedSprintingEvent: BindableEvent = Instance.new("BindableEvent")

-------------FUNCTIONS
local DisappearTween: Tween?
local AppearTween: Tween?

local function UpdateStaminaUI()
    local Percentage = math.clamp(CurrentStamina / MaxStamina, 0, 1)

    SprintBar_Fill.Size = UDim2.fromScale(
        Percentage,
        SprintBar_Fill.Size.Y.Scale
    )

    if (not IsSprinting and SprintBar.Visible == true and CurrentStamina == MaxStamina and not DisappearTween) then
--[[         if DisappearTween then
            DisappearTween:Cancel()
        end ]]

        DisappearTween = TweenService:Create(SprintBar, TweenInfo.new(0.25), {GroupTransparency = 1})
        if (not DisappearTween) then return end 

        DisappearTween.Completed:Once(function(PlaybackState: Enum.PlaybackState)
            if not IsSprinting  then
                print("XDD")
                SprintBar.Visible = false
            end
            
            DisappearTween = nil
        end)

        DisappearTween:Play()

    elseif (IsSprinting and not SprintBar.Visible) then
        if DisappearTween then
            DisappearTween:Cancel()
            DisappearTween = nil
        end

        SprintBar.Visible = true
        SprintBar.GroupTransparency = 1

        AppearTween = TweenService:Create(
            SprintBar,
            TweenInfo.new(0.25),
            {GroupTransparency = 0}
        )

        if (not AppearTween) then return end 
        AppearTween:Play()
    end
end

local function CharacterAdded(Character: Model)
    IsSprinting = false

    LocalHumanoid = Character:WaitForChild("Humanoid", 10) :: Humanoid

    if not LocalHumanoid then return end

    DefaultWalkSpeed = LocalHumanoid.WalkSpeed

    LocalHumanoid.WalkSpeed = DefaultWalkSpeed

    CurrentStamina = MaxStamina
    UpdateStaminaUI()
end 

-------------MODULE
const Sprint_Addon = {}
Sprint_Addon.StoppedSprinting = StoppedSprintingEvent
function Sprint_Addon:Init()
    if (LocalPlayer.Character) then
        CharacterAdded(LocalPlayer.Character)
    end 

    LocalPlayer.CharacterAdded:Connect(function(character: Model)
        CharacterAdded(character)
    end)

    RunService.Heartbeat:Connect(function(DeltaTime: number)

        if not LocalHumanoid or LocalHumanoid.Health <= 0 then
            return
        end

        if IsSprinting then
            CurrentStamina -= StaminaDrain * DeltaTime

            if CurrentStamina <= 0 then
                CurrentStamina = 0
                    self:StopSprinting()
            end
        else
            CurrentStamina += StaminaRegeneration * DeltaTime
            CurrentStamina = math.min(CurrentStamina, MaxStamina)
        end

        UpdateStaminaUI()
    end)
end

-- Returns true if sprint was started successfully, false otherwise.
function Sprint_Addon:StartSprinting(): boolean
    if IsSprinting then return false end
    if not LocalHumanoid or LocalHumanoid.Health <= 0 then return false end
    if CurrentStamina <= 0 then return false end

    const WalkSpeed = LocalPlayer:GetAttribute("CurrentWalkSpeed") or LocalHumanoid.WalkSpeed


    IsSprinting = true
    LocalPlayer:SetAttribute("Sprinting", true)
    LocalHumanoid.WalkSpeed = WalkSpeed + 15

    CreatePlayerEffect:FireServer("StartSprint")
    return true
end 

function Sprint_Addon:StopSprinting()
    if not IsSprinting then return end

    IsSprinting = false

    if LocalHumanoid then
        const WalkSpeed = LocalPlayer:GetAttribute("CurrentWalkSpeed") or StarterPlayer.CharacterWalkSpeed
        LocalHumanoid.WalkSpeed = WalkSpeed
    end

    LocalPlayer:SetAttribute("Sprinting", false)
    CreatePlayerEffect:FireServer("StopSprint")
    StoppedSprintingEvent:Fire()
end 

return Sprint_Addon