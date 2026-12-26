local CameraShake = require(script.Parent)

local presets = {

	-- Quick but vigorous shake
	Impact = function()
		CameraShake.new(2.5, 3, 1.5, Vector3.new(1, 1, 1), Vector3.new(3, 1, 3), 0.2)
	end,
	
	-- Short and subtle vibration; low magnitude and slow fade
	Vibration = function()
		CameraShake.new(0.5, 1, 2, Vector3.new(1, 1, 1), Vector3.new(4, 0, 0), 0.015)
	end,

	-- Add your own presets here!
	
}

return presets