local Workspace = game:GetService("Workspace")

local InputMode = require(script.Parent.InputMode)
local Platform = require(script.Parent.Platform)
local Settings = require(script.Parent.Settings)

local v = {
	shot = {
		keys = {
			{ 0, 1 },
			{ 35, 0.4 },
			{ 70, 0 }
		},
		gap = 0.07,
		padOnly = true
	},
	hit = {
		keys = {
			{ 0, 1 },
			{ 60, 0.6 },
			{ 140, 0 }
		},
		gap = 0.12
	},
	boom = {
		keys = {
			{ 0, 1 },
			{ 90, 0.85 },
			{ 260, 0.35 },
			{ 420, 0 }
		},
		gap = 0.15
	},
	dash = {
		keys = {
			{ 0, 0.7 },
			{ 40, 0.2 },
			{ 80, 0 }
		},
		gap = 0.2
	},
	crack = {
		keys = {
			{ 0, 0.55 },
			{ 30, 0.2 },
			{ 70, 0 }
		},
		gap = 0.15
	},
	stomp = {
		keys = {
			{ 0, 0.9 },
			{ 50, 0.5 },
			{ 120, 0 }
		},
		gap = 0.2
	},
	notify = {
		keys = {
			{ 0, 0.8 },
			{ 50, 0 },
			{ 110, 0.8 },
			{ 170, 0 }
		},
		gap = 0.3
	},
	down = {
		keys = {
			{ 0, 1 },
			{ 200, 0.9 },
			{ 450, 0.5 },
			{ 700, 0 }
		},
		gap = 1
	},
	alarm = {
		keys = {
			{ 0, 0.9 },
			{ 120, 0 },
			{ 220, 0.9 },
			{ 340, 0 },
			{ 440, 0.9 },
			{ 600, 0 }
		},
		gap = 1
	}
}

local v2 = {}
local nows = {}
local v3 = true

local function effectFor(p: string)
	local v4 = v2[p]

	if v4 ~= nil or not v3 then
		return v4
	end

	local success, result = pcall(function()
		local hapticEffect = Instance.new("HapticEffect")
		hapticEffect.Type = Enum.HapticEffectType.Custom
		hapticEffect.Parent = Workspace
		return hapticEffect
	end)

	if success then
		v2[p] = result
		return result
	end

	v3 = false

	return v4
end

return {
	play = function(p: string, value: number?)
		local v4 = v[p]

		if not v4 or v4.padOnly and not InputMode.isGamepad() or Platform.psSafe("haptics") then
			return
		end

		local v5 = math.clamp((value or 1) * Settings.get("vibration"), 0, 1)

		if v5 <= 0.02 then
			return
		end

		local now = os.clock()

		if now - (nows[p] or -1e999) < v4.gap then
			return
		end

		local v6 = v2[p]

		if v6 == nil and v3 then
			local success, result = pcall(function()
				local hapticEffect = Instance.new("HapticEffect")
				hapticEffect.Type = Enum.HapticEffectType.Custom
				hapticEffect.Parent = Workspace
				return hapticEffect
			end)

			if success then
				v2[p] = result
				v6 = result
			else
				v3 = false
			end
		end

		if not v6 then
			return
		end

		nows[p] = now
		pcall(function()
			local floatCurveKeys = {}

			for _, key in v4.keys do
				table.insert(floatCurveKeys, FloatCurveKey.new(key[1], key[2] * v5, Enum.KeyInterpolationMode.Linear))
			end

			v6:SetWaveformKeys(floatCurveKeys)
			v6:Play()
		end)
	end
}