-------------------SERVICES
const TweenService = game:GetService("TweenService")
const RunService = game:GetService("RunService")
const BadgeService = game:GetService("BadgeService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
const SoundService = game:GetService("SoundService")

-------------------VARIABLES
const TweeningTexts = {}
const GameSounds = SoundService.Sounds

-------------------MODULE
local module = {}




--Returns a bindable event that fires the moment the tween is completed
function module:tweenScale(startScale : number, endScale : number, tweenInfo : TweenInfo, model : Model): BindableEvent
	local elapsed = 0
	local scale = 0
	local tweenConnection

	local Bindable = Instance.new("BindableEvent")
	
	local function onStep(deltaTime : number)
		elapsed = math.min(elapsed + deltaTime, tweenInfo.Time)

		local alpha = TweenService:GetValue(elapsed / tweenInfo.Time, tweenInfo.EasingStyle, tweenInfo.EasingDirection)
		
		scale = startScale + alpha * (endScale - startScale)

		model:ScaleTo(scale)

		if elapsed == tweenInfo.Time then
			Bindable:Fire()
			tweenConnection:Disconnect()
		end
		
	end

	tweenConnection = RunService.Heartbeat:Connect(onStep)
	
	return Bindable
end


function module:awardBadge(player: Player, badgeId: number)
	task.defer(function()
		-- Fetch badge information
		local success, badgeInfo = pcall(BadgeService.GetBadgeInfoAsync, BadgeService, badgeId)
		if success then
			-- Confirm that badge can be awarded
			if badgeInfo.IsEnabled then
				-- Award badge
				local awarded, errorMessage = pcall(BadgeService.AwardBadgeAsync, BadgeService, player.UserId, badgeId)
				if not awarded then
					warn("Error while awarding badge:", errorMessage)
				end
			end
		else
			warn("Error while fetching badge info!")
		end
	end)
end

function module:Animate2DTextPositionTransition (Label: TextLabel,
	InitialOffset: UDim2, 
	FinalPosition: UDim2, 
	InitialTransparency: number, 
	FinalTransparency: number, 
	Color: Color3,
	Text: string)
	
	const NewLabel = Label:Clone()
	NewLabel.TextColor3 = Color
	NewLabel.Text = Text
	NewLabel.TextTransparency = InitialTransparency
	--NewLabel.Position = UDim2.new(OGPosition.X.Scale, InitialOffset.X.Offset,OGPosition.Y.Scale, InitialOffset.Y.Offset)
	NewLabel.TextXAlignment = Enum.TextXAlignment.Right
	NewLabel.Parent = Label.Parent
	const TransitionTween = TweenService:Create(NewLabel, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextTransparency = FinalTransparency, Position = FinalPosition})
	
	TransitionTween.Completed:Connect(function()
		NewLabel:Destroy()
	end)
	
	TransitionTween:Play()
end

function module:IsPositionInArea(Position: Vector3, AreaSize: Vector3, AreaPosition: Vector3): boolean
	local HalfSize: Vector3 = AreaSize / 2

	return Position.X >= AreaPosition.X - HalfSize.X
		and Position.X <= AreaPosition.X + HalfSize.X
		and Position.Z >= AreaPosition.Z - HalfSize.Z
		and Position.Z <= AreaPosition.Z + HalfSize.Z
end

function module:TouchedPartEffect(Part: Part)

	local EffectPart = Part:Clone() --clone it first
	EffectPart.Transparency = 0.5
	EffectPart.CastShadow = false
	EffectPart.Parent = workspace
	
	const ExtraSize: Vector3 = Vector3.new(10, 0, 10)
	const Info: TweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	const EffectTween: Tween = TweenService:Create(EffectPart, Info, {Size = EffectPart.Size + ExtraSize})
	
	EffectTween.Completed:Connect(function()
		const TransparencyTween = TweenService:Create(EffectPart, Info, {Transparency = 1})
		
		TransparencyTween.Completed:Connect(function()
			EffectPart:Destroy()
		end)

		TransparencyTween:Play()
	end)
	EffectTween:Play()

end

const CreateSound = ReplicatedStorage.Shared.Events.Misc.CreateSound



--If no parent is given and a position is, position will be used to create a non-collideable part to play the sound in
function module:CreateAndPlaySound (SoundName: string, Parent: Instance?, Position: Vector3?) 

	if (RunService:IsServer()) then 
		CreateSound:FireAllClients(SoundName, Parent, Position)
		return
	end 
	const Sound: Sound? = GameSounds:FindFirstChild(SoundName)
	if (not Sound) then return warn(`Sound {SoundName} not found!`) end

	const NewSound: Sound = Sound:Clone()
	NewSound.Parent = Parent or workspace --parent is workspace if no parent given

	if (Position and not Parent) then 
		const SoundPart: Part = Instance.new("Part")
		SoundPart.Position = Position
		SoundPart.Transparency = 1
		SoundPart.CanCollide = false 
		SoundPart.Anchored = true
		NewSound.Parent = SoundPart
		SoundPart.Parent = workspace

		task.delay(NewSound.TimeLength, function()
			SoundPart:Destroy()
		end)
	end

		

	NewSound:Play()

	NewSound.Ended:Connect(function(a0: string)
		NewSound:Destroy()
	end)

	return NewSound
end 

function module:ChangePlrSpeedAndJmp (Player: Player, WalkSpeed: number, JumpPower: number)
    if (not Player.Character) then return end 

    const Humanoid: Humanoid? = Player.Character:FindFirstChildWhichIsA("Humanoid")
    if (not Humanoid) then return end

    Humanoid.JumpPower = JumpPower
    Humanoid.WalkSpeed = WalkSpeed

	Player:SetAttribute("CurrentWalkSpeed", WalkSpeed)

end

--Intended for bots, use the other one for players
function module:ChangeCharSpeedAndJmp (Character: Model, WalkSpeed: number, JumpPower: number)
	if (not Character) then return end 
	
    const Humanoid: Humanoid? = Character:FindFirstChildWhichIsA("Humanoid")
	if (not Humanoid) then return end 

    Humanoid.JumpPower = JumpPower
    Humanoid.WalkSpeed = WalkSpeed

end

if (RunService:IsClient()) then 
	CreateSound.OnClientEvent:Connect(function(...)
		module:CreateAndPlaySound(...)
	end)
end 

return module
