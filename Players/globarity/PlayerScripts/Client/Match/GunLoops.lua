local RunService = game:GetService("RunService")

local CrashBits = require(script.Parent.Parent.CrashBits)
local Sounds = require(script.Parent.Parent.Sounds)

local v = {
	Minigun = { loop = "MinigunLoop", stop = "MinigunLoopEnd", beat = 0.05, interval = 0.05 },
	SMG = { loop = "SMGLoop", stop = "SMGLoopEnd", beat = 0.085, interval = 0.085 },
	GatlingCannon = {
		loop = "GatlingLoop",
		stop = "GatlingLoopEnd",
		beat = 0.032,
		interval = 0.032,
		spun = true,
		baked = 1.12
	},
	StaffLance = {
		loop = "StaffLanceLoop",
		stop = "StaffLanceLoopEnd",
		beat = 0.06,
		interval = 0.06
	}
}

local v2 = { StaffLance = "StaffBigLance" }

local function muted(): boolean -- 3 equivalent calls inferred from this helper
	return Sounds.volumeOf("effects") <= 0.01
end

local GunLoops = {}
GunLoops.__index = GunLoops

function GunLoops.warm(items)
	if not CrashBits.on(CrashBits.LOOP) or muted() then -- inferred equivalent call
		return
	end

	for _, item in items do
		local v3 = v[item]

		if v3 then
			Sounds.has(v3.loop)
		end
	end
end

function GunLoops.new()
	local object = setmetatable({ mine = nil, others = {}, starts = {}, broken = false }, GunLoops)

	object.connection = RunService.Heartbeat:Connect(function()
		if object.broken then
			return
		end

		local success, result = pcall(object.update, object)

		if not success then
			object:fail(result)
		end
	end)
	return object
end

function GunLoops:fail(p)
	if not self.broken then
		self.broken = true
		warn(`[GunLoops] {p}`)
	end

	pcall(self.stopAll, self)
end

local function matches(p, p2: number?): boolean -- 2 equivalent calls inferred from this helper
	return p2 ~= nil and math.abs(p2 / p.interval - 1) <= 0.04
end

local function startEntry(p, def, volume: number, speed: number): boolean
	p.handle = Sounds.startLoop(def.loop, volume, speed)
	p.def = def
	p.speed = speed
	p.volume = volume
	p.onAt = os.clock()
	p.endAt = nil
	return p.handle ~= nil
end

local function requestStop(state, p: number) -- 6 equivalent calls inferred from this helper
	if state.handle and not state.endAt then
		local v3 = state.def.beat / state.speed
		state.endAt = p + v3 - (p - state.onAt) % v3
	end
end

local function retempo(state, p: number, now: number): boolean -- 1 equivalent call inferred from this helper
	if not (state.handle and math.abs(state.speed - p) > 0.001) then
		return false
	end

	requestStop(state, now) -- inferred equivalent call
	return true
end

local function finishEntry(state, flag: boolean, value: number?)
	local handle = state.handle
	local rattle = state.rattle
	state.handle = nil
	state.rattle = nil
	state.endAt = nil
	local v3 = flag and 0.02 or value or 0
	local v4 = not handle or pcall(Sounds.endLoop, handle, v3)

	local v5 = not rattle or pcall(Sounds.endLoop, rattle, v3)

	if flag and handle and v4 then
		Sounds.play(state.def.stop, state.volume, state.speed)
	end

	if flag and rattle and v5 then
		Sounds.play("MinigunRattleEnd", state.volume)
	end
end

function GunLoops:shootLocal(data, p: number, p2: number, value: number?, p3: number): boolean
	local now = os.clock()
	local def = v[data.shot]
	local mine = self.mine

	if def then
		if mine and mine.name ~= data.shot then
			finishEntry(mine, true)
			mine = nil
		end

		if not mine then
			mine = { name = data.shot, lastShot = -1e999, startedAt = now }
			self.mine = mine
		end

		local v3 = not mine.released and now - mine.lastShot <= 0.25

		if not v3 then
			mine.startedAt = now
		end

		mine.released = false
		mine.lastShot = now

		if not CrashBits.on(CrashBits.LOOP) or muted() then -- inferred equivalent call
			return false
		end

		if not (p3 > 1.2) and matches(def, p * p3 / math.max(0.01, p2)) and not (def.spun and (value or 0) < 1) then -- inferred equivalent call
			local speed = (def.baked and 1 or data.pitch or 1) * p3

			if retempo(mine, speed, now) then -- inferred equivalent call
				return true
			end

			if not mine.handle then
				if not (v3 and Sounds.has(def.loop)) then
					return false
				end

				mine.handle = Sounds.startLoop(def.loop, 1, speed)
				mine.def = def
				mine.speed = speed
				mine.volume = 1
				mine.onAt = os.clock()
				mine.endAt = nil

				if mine.handle == nil then
					return false
				end
			end

			mine.endAt = nil

			if data.mech ~= "MinigunRattle" or mine.rattle or not (now - mine.startedAt >= (data.mechAfter or 0)) then
				return true
			end

			local rattle

			if Sounds.has("MinigunRattleLoop") then
				rattle = Sounds.startLoop("MinigunRattleLoop", 1)
			end

			mine.rattle = rattle

			return true
		end

		requestStop(mine, now) -- inferred equivalent call
		return mine.handle ~= nil
	end

	if mine and mine.handle then
		if data.shot and v2[mine.name] == data.shot then
			mine.lastShot = now
		else
			requestStop(mine, now) -- inferred equivalent call
		end
	end

	return false
end

function GunLoops:localShot(p, p2: number, p3: number, p4: number?, value: number?)
	if self.broken then
		return false, false
	end

	local success, result = pcall(self.shootLocal, self, p, p2, p3, p4, value or 1)

	if not success then
		self:fail(result)
		return false, false
	end

	return result, self.mine ~= nil and self.mine.rattle ~= nil
end

function GunLoops.localFiring(p, flag: boolean)
	local mine = p.mine

	if not flag and mine and not (mine.released or p.broken) then
		mine.released = true
		requestStop(mine, os.clock()) -- inferred equivalent call
	end
end

function GunLoops.shootOther(p, p2: number, p3, p4, volume: number, value: number?): boolean
	local def = v[p4.shot]
	local now = os.clock()

	if def then
		local v3 = p.starts[p2]

		if not v3 or v3.name ~= p4.shot or now - v3.lastShot > 0.25 then
			v3 = { name = p4.shot, startedAt = now, lastShot = -1e999 }
			p.starts[p2] = v3
		end

		local v4 = v3.lastShot > 0
		v3.lastShot = now

		if not CrashBits.on(CrashBits.LOOP) or muted() then -- inferred equivalent call
			return false
		end

		if volume <= 0.02 then
			local other = p.others[p4.shot]

			if other then
				other.shooters[p2] = nil
			end

			return false
		else
			if (value or 1) > 1.2 then
				return false
			end

			if not (matches(def, p3.interval) and not (def.spun and now - v3.startedAt < (p3.spinTime or 0))) then -- inferred equivalent call
				return false
			end

			local v5 = p.others[p4.shot]

			if not v5 then
				v5 = { shooters = {} }
				p.others[p4.shot] = v5
			end

			if not v5.handle then
				if not (v4 and Sounds.has(def.loop)) then
					return false
				end

				local count = 0

				for _, other in p.others do
					if other.handle then
						count += 1
					end
				end

				if count >= 2 then
					return false
				end

				local speed = (p4.pitch or 1) / (def.baked or 1) * (value or 1)
				local volume2 = volume * 0.9
				v5.handle = Sounds.startLoop(def.loop, volume2, speed)
				v5.def = def
				v5.speed = speed
				v5.volume = volume2
				v5.onAt = os.clock()
				v5.endAt = nil

				if v5.handle == nil then
					return false
				end
			end

			v5.endAt = nil
			v5.shooters[p2] = { at = now, volume = volume }
			return true
		end
	else
		local start = p.starts[p2]
		local v3 = start and p.others[start.name]
		local v4 = v3 and v3.shooters[p2]

		if not v4 then
			return false
		end

		if p4.shot and v2[start.name] == p4.shot then
			v4.at = now
			start.lastShot = now
		else
			v3.shooters[p2] = nil
		end

		return false
	end
end

function GunLoops:remoteShot(p: number, p2, p3, p4: number, p5: number?)
	if self.broken then
		return false
	end

	local success, result = pcall(self.shootOther, self, p, p2, p3, p4, p5)

	if success then
		return result
	end

	self:fail(result)
	return false
end

function GunLoops.update(p)
	local now = os.clock()
	local v3 = CrashBits.on(CrashBits.LOOP)
	local mine = p.mine

	if mine and mine.handle then
		if not v3 or now - mine.lastShot > 0.25 then
			requestStop(mine, now) -- inferred equivalent call
		end

		if mine.endAt and mine.endAt <= now then
			finishEntry(mine, true)
		else
			Sounds.setLoopVolume(mine.handle, 1)

			if mine.rattle then
				Sounds.setLoopVolume(mine.rattle, 1)
			end
		end
	end

	for _, other in p.others do
		if not other.handle then
			continue
		end

		local maxVolume = 0

		for k, shooter in other.shooters do
			if now - shooter.at > 0.22 then
				other.shooters[k] = nil
			else
				maxVolume = math.max(maxVolume, shooter.volume)
			end
		end

		if v3 and not (maxVolume <= 0) then
			other.volume = maxVolume * 0.9
			Sounds.setLoopVolume(other.handle, other.volume)
		else
			requestStop(other, now) -- inferred equivalent call
		end

		if other.endAt and other.endAt <= now then
			finishEntry(other, true)
		end
	end
end

function GunLoops:stopAll(value: number?)
	if self.mine then
		local mine = self.mine
		local handle = mine.handle
		local rattle = mine.rattle
		mine.handle = nil
		mine.rattle = nil
		mine.endAt = nil

		local v3 = value or 0

		if handle then
			pcall(Sounds.endLoop, handle, v3)
		end

		if rattle then
			pcall(Sounds.endLoop, rattle, v3)
		end

		self.mine = nil
	end

	for _, other in self.others do
		local handle = other.handle
		local rattle = other.rattle
		other.handle = nil
		other.rattle = nil
		other.endAt = nil

		local v3 = value or 0

		if handle then
			pcall(Sounds.endLoop, handle, v3)
		end

		if rattle then
			pcall(Sounds.endLoop, rattle, v3)
		end
	end

	table.clear(self.others)
	table.clear(self.starts)
end

function GunLoops:destroy()
	self.broken = true
	self.connection:Disconnect()
	self:stopAll()
end

return GunLoops