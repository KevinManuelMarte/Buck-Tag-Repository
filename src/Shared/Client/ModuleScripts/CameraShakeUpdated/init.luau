--[[

Camera Shake Updated
by dizzyco123

This module provides an easy way to add camera shakes to your game.
Be sure CameraShake.new() is only called in a LocalScript.
Meant to be a simpler but more reliable version of the "EZ Camera Shake" by Sleitnick, 
	because I was running into many issues using it.

HOW TO USE :

	- Require the module (change path to where module is) as well as presets (optional)
	
		local CameraShake = require(ReplicatedStorage.CameraShakeUpdated)
		local CameraShakePresets = require(ReplicatedStorage.CameraShakeUpdated.Presets)
		
		
	- Create a custom camera shake instantly
		
		CameraShake.new(2.5, 3, 1.5, Vector3.new(1, 1, 1), Vector3.new(3, 1, 3), 0.2)
		
		
	- Create a camera shake from preset (see the "Presets" ModuleScript to add your own or edit) 
	
		CameraShakePresets["Impact"]
		

CAMERA SHAKE VALUES :

	1. Magnitude (number)
		- How vigorous the shake will be; how far in each direction the camera can shake
		- Higher number, more strength
		- Try 2!
		
	2. Roughness (number)
		- Determines how "rough" the shaking will be
		- Higher number = smoother, lower number = sharper
		- The time, in seconds, each jut in a direction will take
		- Try 3!
		
	3. Duration (number)
		- How long the shake will last, in seconds
		
	4. PositionInfluence (Vector3)
		- How much the shake will affect each positional axis
		- Relative to world
		- Try Vector3.new(1, 1, 1)!
		
	5. RotationInfluence (Vector3)
		- How much the shake will affect each positional axis
		- Relative to world
		- Try Vector3.new(1, 1, 1)!
		
	6. FadeOut (number)
		- The amount the Magnitude will fade out by along the duration of the shake (subtracted each frame)
		- Higher number = faster fade out
		- Try 0.2!
]]--

local CameraShake = {}

local Camera : Camera = workspace.CurrentCamera

local TweenService : TweenService = game:GetService("TweenService")
local RunService : RunService = game:GetService("RunService")

function CameraShake.new(Magnitude1 : number, Roughness : number, Duration : number, PositionInfluence : Vector3, RotationInfluence : Vector3, FadeOut : number)
	local Magnitude : number = Magnitude1
	local StartTime = os.clock()
	
	repeat
		-- Get a random offsetted CFrame based on CameraShake.new values
		local OffsetCF : CFrame = CameraShake._RandomizeOffset(Magnitude, PositionInfluence, RotationInfluence)

		RunService.RenderStepped:Wait() 
		local BeforeCF : CFrame =  Camera.CFrame
		local GoalCF : CFrame = BeforeCF * OffsetCF
		
		local LerpStart = os.clock()
		
		repeat 
			GoalCF = BeforeCF * OffsetCF
			Camera.CFrame = Camera.CFrame:Lerp(GoalCF, 0.5)
			RunService.RenderStepped:Wait() 
		until os.clock() - LerpStart >= Roughness / 100
		
		Magnitude = math.clamp(Magnitude - FadeOut, 0, Magnitude1)
		
	until os.clock() - StartTime >= Duration
end

local InfiniteShakeConnection: RBXScriptConnection? = nil

function CameraShake.StartInfiniteShake(Magnitude: number, Roughness: number, PositionInfluence: Vector3, RotationInfluence: Vector3)
	if InfiniteShakeConnection then
		return
	end

	InfiniteShakeConnection = RunService.RenderStepped:Connect(function()
		local OffsetCF: CFrame = CameraShake._RandomizeOffset(
			Magnitude,
			PositionInfluence,
			RotationInfluence
		)

		Camera.CFrame = Camera.CFrame:Lerp(Camera.CFrame * OffsetCF, 0.5)
	end)
end

function CameraShake.StopInfiniteShake()
	if InfiniteShakeConnection then
		InfiniteShakeConnection:Disconnect()
		InfiniteShakeConnection = nil
	end
end

function CameraShake._RandomizeOffset(Magnitude : number, PositionInfluence : Vector3, RotationInfluence : Vector3)
	-- Random position
	local PositionOffset : Vector3 = Vector3.new(
		math.random(-1, 1) * Magnitude,
		math.random(-1, 1) * Magnitude,
		math.random(-1, 1) * Magnitude
	)
	PositionOffset *= PositionInfluence

	-- Random rotation
	local RotationOffset : Vector3 = Vector3.new(
		math.random(-1, 1) * Magnitude,
		math.random(-1, 1) * Magnitude,
		math.random(-1, 1) * Magnitude
	)
	RotationOffset *= RotationInfluence

	-- Combine into CFrame
	local OffsetCF : CFrame = CFrame.new(PositionOffset) * CFrame.Angles(math.rad(RotationOffset.X), math.rad(RotationOffset.Y), math.rad(RotationOffset.Z))
	return OffsetCF
end

return CameraShake