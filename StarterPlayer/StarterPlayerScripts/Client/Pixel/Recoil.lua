local Juice = require(script.Parent.Juice)
local LowEnd = require(script.Parent.Parent.LowEnd)

local Recoil = {}
Recoil.KICK_PX = 1 / 6
Recoil.KICK_MAX = 3
Recoil.KICK_LIFT_HEAVY = 0.5
Recoil.KICK_LIFT_FAST = 0
Recoil.CASING_SPEED = 1.5
Recoil.CASING_UP = 1.3
Recoil.CASING_LIFE = 0.85
Recoil.BIG_CASING_RECOIL = 14
local v = {
	{ 0.035, 1, 1, true },
	{ 0.06, 0.5, 0.5, true },
	{ 0.08, 0.25, 0, false },
	{ 0.13, -1, -0.25, false }
}

local v2 = {
	{ 0.035, 2 },
	{ 0.07, 1 }
}
local v3 = { s = "m", m = "l", l = "xl" }

function Recoil.isHeavy(p: number, p2: number): boolean
	return p >= 14 or p2 <= 0.06
end

function Recoil:record(shotAmount: number, shotGap: number, p: string?)
	if p ~= nil then
		self.shotAt = nil
		return
	end

	self.shotAt = os.clock()
	self.shotAmount = shotAmount
	self.shotGap = shotGap
	self.shotHeavy = Recoil.isHeavy(shotAmount, shotGap)
end

local RunService = game:GetService("RunService")
local isStudio = RunService:IsStudio()
local v4 = false
local v5 = -1e999
local function poseOn(): boolean -- 1 equivalent call inferred from this helper
	if not isStudio then
		return true
	end

	local now = os.clock()

	if now - v5 > 0.25 then
		v5 = now
		v4 = workspace:GetAttribute("PoseOff") == true
	end

	return not v4
end

function Recoil:viewFrame()
	if not self.shotAt then
		return nil
	end

	local shotFrame = self.shotFrame

	if not shotFrame then
		shotFrame = {
			push = 0,
			lift = 0,
			body = 0,
			squash = 0,
			lean = 0,
			stoop = 0,
			head = 0,
			tilt = 0,
			still = false
		}
		self.shotFrame = shotFrame
	end

	local v6 = os.clock() - self.shotAt
	local frame, lift, body, squash = Recoil.frame(v6, self.shotAmount, self.shotGap, self.shotHeavy)
	shotFrame.push = frame
	shotFrame.lift = lift
	shotFrame.body = body
	shotFrame.squash = squash
	shotFrame.lean = 0
	shotFrame.stoop = 0
	shotFrame.head = 0
	shotFrame.tilt = 0
	shotFrame.still = false

	if not Juice.on() or not self.isLocal and LowEnd.deep() then
		return shotFrame
	end

	if v6 < self.shotGap + 0.2 then
		shotFrame.lean = self.shotHeavy and 2 or 1

		if poseOn() then -- inferred equivalent call
			local _shotHeavy = self.shotHeavy
			shotFrame.stoop = 1
			shotFrame.tilt = 1
			shotFrame.still = true
		end
	end

	if self.shotGap >= 0.1 and v6 >= 0.017 and v6 < 0.07 then
		shotFrame.head = self.shotHeavy and 2 or 1
	end

	return shotFrame
end

function Recoil.peak(p: number, p2: number)
	if p2 >= 0.25 then
		return (math.clamp(math.round(p * 0.25), 2, 4))
	end

	return (math.clamp(math.round(p * 0.25), 1, 2))
end

function Recoil.frame(p: number, p2: number, p3: number, flag: boolean)
	local peak = Recoil.peak(p2, p3)

	if p3 >= 0.25 then
		local v6 = p2 * 0.5

		for _, v7 in v do
			if p < v7[1] then
				local v8

				if v7[2] < 0 then
					v8 = v7[2]
				else
					v8 = math.round(peak * v7[2])
				end

				local v9 = flag and v7[4] and 1 or 0
				return v8, v6 * v7[3], v9, v9
			end
		end

		return 0, 0, 0, 0
	elseif p < math.min(0.035, p3 * 0.5) then
		local selected = flag and 1 or 0
		return peak, p2 * 0.3, selected, selected
	else
		return 0, 0, 0, 0
	end
end

function Recoil.cameraKick(p: number, p2: number)
	for _, v6 in v2 do
		if p < v6[1] then
			if p2 >= 0.25 then
				return v6[2]
			end

			return (math.min(1, v6[2]))
		end
	end

	return 0
end

function Recoil.cameraOffset(data, p: number, p2: number)
	if not data or p2 <= 0 then
		return 0, 0
	end

	local cameraKick = Recoil.cameraKick(os.clock() - data.at, data.gap)

	if cameraKick <= 0 then
		return 0, 0
	end

	local v6 = math.max(1, (math.round(cameraKick * math.min(1, p2 * 2))))
	return math.round(math.cos(data.angle) * v6) * p, math.round(math.sin(data.angle) * v6) * p
end

function Recoil.flashLetter(object, p: string)
	local v6 = v3[p]
	return if v6 and object:get(`fx_flash_{v6}`) then v6 else p
end

return Recoil