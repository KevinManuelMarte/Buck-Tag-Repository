-------------SERVICES
const Players = game:GetService("Players")


-------------MODULES

-------------EVENTS

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer
const Character = script.Parent

const RootPart = Character:WaitForChild("HumanoidRootPart")
const Humanoid: Humanoid = Character.Humanoid
const Animator: Animator = Humanoid:FindFirstChildWhichIsA("Animator") :: Animator

const AttachRootPart = Instance.new("Attachment")
AttachRootPart.Parent = RootPart



----PHYSICS FOR GLIDING / FLYING DURING FREE FALL VARIABLES

local CurrentAnim: AnimationTrack?

const StatesAnimations: {[Enum.HumanoidStateType]:  AnimationTrack} = {
    [Enum.HumanoidStateType.Landed] = Animator:LoadAnimation(script.ChickenStandingAnim),
    [Enum.HumanoidStateType.Jumping] = Animator:LoadAnimation(script.JumpAnim),
    [Enum.HumanoidStateType.Freefall] = Animator:LoadAnimation(script.JumpAnim),
    [Enum.HumanoidStateType.Running] = Animator:LoadAnimation(script.WalkAnim),
}

const ChickenAlteredAnim = Animator:LoadAnimation(script.ChickenAltered)




LocalPlayer:GetAttributeChangedSignal("BombUser"):Connect(function(...)
    const IsBombUser = LocalPlayer:GetAttribute("BombUser")

    if (IsBombUser) then ChickenAlteredAnim:Play() end 
end)

Humanoid.StateChanged:Connect(function(PreviousState: Enum.HumanoidStateType, NewState: Enum.HumanoidStateType)
    const State = Humanoid:GetState()
    const Anim = StatesAnimations[State]

	


    	--We handle running anim later
	if (State == Enum.HumanoidStateType.Running) then return end 
    if (PreviousState == Enum.HumanoidStateType.Landed and NewState == Enum.HumanoidStateType.Running) then
        StatesAnimations[Enum.HumanoidStateType.Landed]:Play()
        return 
    end 
    if (not Anim) then return end
    if (CurrentAnim and CurrentAnim ~= Anim) then CurrentAnim:Stop() end 

    CurrentAnim = Anim
    Anim:Play()
    
end)

Humanoid.Running:Connect(function(speed: number)
    if (speed <= 3 and StatesAnimations[Enum.HumanoidStateType.Running] == CurrentAnim and CurrentAnim) then 
        CurrentAnim:Stop()

        CurrentAnim = StatesAnimations[Enum.HumanoidStateType.Landed]
        CurrentAnim:Play()
    elseif (speed > 5) then 
        if (CurrentAnim ~= StatesAnimations[Enum.HumanoidStateType.Running] and CurrentAnim) then CurrentAnim:Stop() end 
        CurrentAnim = StatesAnimations[Enum.HumanoidStateType.Running]
        StatesAnimations[Enum.HumanoidStateType.Running]:Play()
    end 
end)

Humanoid.FallingDown:Connect(function(a0: boolean)
    --Chicken character can not get up
    Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
end)

