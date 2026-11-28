local RunService = game:GetService("RunService")

local Guns = require(script.Parent.Defs.Guns)

local isStudio = RunService:IsStudio()

local GunFeel = {}

local object = setmetatable({}, { __mode = "k" })
local v = nil
local v2 = -1e999

function GunFeel.stage()
	local now = os.clock()

	if v and now - v2 <= 0.25 then
		return v
	end

	v2 = now
	local v3 = Guns.feelStage

	if isStudio then
		v3 = workspace:GetAttribute("FeelOff") == true and 0 or Guns.feelStageStudio
	end

	if v3 ~= v then
		v = v3
		table.clear(object)
	end

	return v3
end

local function merge(p, items)
	for k, item in items do
		local v3 = p[k]

		if type(item) == "table" and type(v3) == "table" then
			for k2, v4 in item do
				v3[k2] = v4
			end
		else
			p[k] = item
		end
	end
end

local function build(data, stage: number)
	local defaults = {
		kick = data.recoil or 0,
		camKick = nil,
		shake = data.shake or 0,
		flash = {
			size = data.flash,
			color = data.flashColor,
			letter = data.flashSize,
			spin = data.flashSpin,
			sprite = data.flashSprite
		},
		tracer = { kind = data.tracer, length = data.tracerLength, every = nil },
		impact = { color = data.sparkColor, sparks = nil },
		push = nil,
		stop = nil,
		sound = {
			shot = data.sound,
			pitch = data.pitch or 1
		},
		casing = data.casing,
		gesture = nil,
		heat = nil
	}

	local feel = data.feel

	if feel and stage > 0 then
		for i = 1, stage do
			local v3 = feel[i]

			if v3 then
				merge(defaults, v3)
			end
		end
	end

	return defaults
end

function GunFeel.of(p)
	local stage = GunFeel.stage()
	local v3 = object[p]

	if not v3 then
		v3 = build(p, stage)
		object[p] = v3
	end

	return v3
end

return GunFeel