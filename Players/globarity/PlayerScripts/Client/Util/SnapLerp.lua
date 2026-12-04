local RunService = game:GetService("RunService")

local SnapLerp = {}
SnapLerp.INTERPOLATION_TIME = 0.085
local INTERPOLATION_TIME = SnapLerp.INTERPOLATION_TIME

local isStudio = RunService:IsStudio()
local v = false

if isStudio then
	local function read() -- 1 equivalent call inferred from this helper
		v = workspace:GetAttribute("SnapLerpOff") == true
	end

	read() -- inferred equivalent call
	workspace:GetAttributeChangedSignal("SnapLerpOff"):Connect(read)
end

local v2 = {}
local v3 = {}
local v4 = 0
local v5 = -1e999
local v6 = nil
local v7 = 0
local v8 = INTERPOLATION_TIME
local v9 = os.clock()
local v10 = 0
local flag = false
local v11 = 0
local count = 0
local count2 = 0

function SnapLerp.arrive(p: number)
	local now = os.clock()

	if p < v5 then
		v4 = 0
		v6 = nil
		flag = false
	else
		if p == v5 and v6 then
			flag = true
			return
		end

		if flag then
			flag = false
			v4 = 0
			v6 = v10 - now
		end
	end

	v5 = p
	local count3 = 0

	for i = 1, v4 do
		if not (now - v2[i] <= 1.5) then
			continue
		end

		count3 += 1
		local v12 = v2[i]
		local v13 = v3[i]
		v2[count3] = v12
		v3[count3] = v13
	end

	count3 += 1
	local v12 = p - now
	v2[count3] = now
	v3[count3] = v12
	v4 = count3
	local v13 = -1e999
	local v14 = 1e999

	for i = 1, count3 do
		local v15 = v3[i]

		if v13 < v15 then
			v13 = v15
		end

		if v15 < v14 then
			v14 = v15
		end
	end

	v8 = INTERPOLATION_TIME + math.max(0, v13 - v14 - 0.034)
	v7 = v13 - v8

	if not v6 or math.abs(v7 - v6) > 1 then
		v6 = v7
	end
end

function SnapLerp.hold()
	if v6 then
		flag = true
	end
end

function SnapLerp.isFrozen()
	return flag
end

function SnapLerp.frame()
	local now = os.clock()
	local v12 = math.clamp(now - v9, 0, 0.1)
	v9 = now
	local v13 = v6

	if v13 and flag then
		v10 = math.min(v10 + v12, v5)
	elseif v13 then
		local v14

		if v7 < v13 then
			v14 = math.max(v7, v13 - v12 * 0.5)
		else
			v14 = math.min(v7, v13 + v12 * 0.1)
		end

		v6 = v14
		v10 = now + v14
	end

	if isStudio and v11 <= now then
		v11 = now + 0.25
		workspace:SetAttribute("SnapLerpDelay", math.floor(v8 * 1000 + 0.5) / 1000)
		workspace:SetAttribute("SnapLerpSteps", count)
		workspace:SetAttribute("SnapLerpLate", count2)
	end
end

local function buffered(p) -- 2 equivalent calls inferred from this helper
	local v12 = not v

	if v12 then
		if v6 == nil then
			return false
		end

		return (p.hn or 0) > 0
	end

	return v12
end

local function remember(state, p: number, p2: number, serverT: number)
	local hs = state.hs
	local hx = state.hx
	local hy = state.hy
	local v12 = state.hn or 0

	if not hs then
		hs = table.create(8)
		hx = table.create(8)
		hy = table.create(8)
		state.hs = hs
		state.hx = hx
		state.hy = hy
		local serverT2 = state.serverT

		if serverT2 and serverT2 < serverT then
			local serverX = state.serverX
			local serverY = state.serverY
			hs[1] = serverT2
			hx[1] = serverX
			hy[1] = serverY
			v12 = 1
		end
	end

	local v13 = v12 > 0 and serverT - hs[v12] > 0.5 and 0 or v12

	if v13 > 0 and serverT <= hs[v13] then
		hx[v13] = p
		hy[v13] = p2
	else
		if v13 == 8 then
			for i = 1, 8 - 1 do
				local v14 = hs[i + 1]
				local v15 = hx[i + 1]
				local v16 = hy[i + 1]
				hs[i] = v14
				hx[i] = v15
				hy[i] = v16
			end

			v13 = 8 - 1
		end

		local hn = v13 + 1
		hs[hn] = serverT
		hx[hn] = p
		hy[hn] = p2
		state.hn = hn
	end
end

function SnapLerp:target(p: number, p2: number, serverT: number?)
	local serverT2 = self.serverT
	local vx, vy

	if serverT2 and serverT and serverT2 < serverT and serverT - serverT2 <= 0.5 then
		local v12 = serverT - serverT2
		vx = (p - self.serverX) / v12
		vy = (p2 - self.serverY) / v12

		if vx * vx + vy * vy > 490000 then
			vx = 0
			vy = 0
		end
	else
		vx = 0
		vy = 0
	end

	if serverT then
		remember(self, p, p2, serverT)
	end

	self.vx = vx
	self.vy = vy
	self.serverX = p
	self.serverY = p2
	self.serverT = serverT

	local x = self.x
	local y = self.y
	self.fromX = x
	self.fromY = y
	self.toX = p
	self.toY = p2
	self.t = 0
	self.age = 0
end

function SnapLerp:place(p: number, p2: number)
	self.fromX = p
	self.fromY = p2
	self.toX = p
	self.toY = p2
	self.t = 1
	self.vx = 0
	self.vy = 0

	if self.hs then
		local hs = self.hs
		local hx = self.hx
		local hy = self.hy
		hs[1] = v10
		hx[1] = p
		hy[1] = p2
		self.hn = 1
	end
end

function SnapLerp:step(p: number)
	local v12 = math.min(1, self.t + p / INTERPOLATION_TIME)
	self.t = v12
	local age = (self.age or 0) + p
	self.age = age

	if isStudio then
		count += 1
	end

	if buffered(self) then -- inferred equivalent call
		local hn = self.hn
		local hs = self.hs
		local hx = self.hx
		local hy = self.hy
		local v13 = v10

		if hs[hn] <= v13 then
			if isStudio then
				count2 += 1
			end

			local v14 = math.min(v13 - hs[hn], 0.25)
			return hx[hn] + (self.vx or 0) * v14, hy[hn] + (self.vy or 0) * v14
		end

		for i = hn, 2, -1 do
			local v14 = hs[i - 1]

			if v14 <= v13 then
				local v15 = (v13 - v14) / (hs[i] - v14)
				return hx[i - 1] + (hx[i] - hx[i - 1]) * v15, hy[i - 1] + (hy[i] - hy[i - 1]) * v15
			end
		end

		return hx[1], hy[1]
	else
		local v13 = self.fromX + (self.toX - self.fromX) * v12
		local v14 = self.fromY + (self.toY - self.fromY) * v12
		local v15 = age - INTERPOLATION_TIME

		if v or not (v15 > 0) or not self.vx or self.vx == 0 and self.vy == 0 then
			return v13, v14
		end

		if isStudio then
			count2 += 1
		end

		local v16 = math.min(v15, 0.25)
		v13 += self.vx * v16
		v14 += self.vy * v16

		return v13, v14
	end
end

function SnapLerp.delay()
	return v8
end

function SnapLerp.lead(data)
	if buffered(data) then -- inferred equivalent call
		return data.vx or 0, data.vy or 0, v8 - INTERPOLATION_TIME
	end

	return (data.toX - data.fromX) / (1 / 15), (data.toY - data.fromY) / (1 / 15), 0
end

return SnapLerp