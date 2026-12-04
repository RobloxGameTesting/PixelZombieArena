local Sounds = require(script.Parent.Parent.Sounds)
local GunMotion = {}

function GunMotion.shot(p, p2, p3: number)
	if p2.gesture == "pump" then
		p.pumpAt = p3 + 0.18
	end

	local heat = p2.heat

	if heat then
		if not p.heatShotAt or p3 - p.heatShotAt > 0.3 then
			p.heatFrom = p3
		end

		p.heatShotAt = p3
		p.heat = heat
	end
end

function GunMotion.apply(state, object, p: number, p2: number)
	if not object.setGunVariant then
		return
	end

	local pumpAt = state.pumpAt
	local pumping

	if pumpAt == nil or not (pumpAt <= p) then
		pumping = false
	else
		pumping = p < pumpAt + 0.14
	end

	if pumpAt and pumpAt + 0.14 <= p then
		state.pumpAt = nil
	end

	if pumping ~= (state.pumping == true) then
		state.pumping = pumping
		object:setGunVariant(pumping and "pump" or nil)
	end

	local heat = state.heat

	if not heat then
		return
	end

	local heatGlow = state.heatGlow or 0

	if p - state.heatShotAt <= 0.3 then
		if p - state.heatFrom >= heat.from then
			heatGlow = math.min(1, heatGlow + p2 / 1.2)
		end
	else
		heatGlow = math.max(0, heatGlow - p2 / heat.cool)
	end

	state.heatGlow = heatGlow
	local heatFrame

	if heatGlow > 0 then
		heatFrame = math.min(3, math.floor(heatGlow * 3) + 1)
	end

	if heatFrame ~= state.heatFrame then
		state.heatFrame = heatFrame
		object:setGunHeat(heatFrame)
	end

	if heatGlow <= 0 and p - state.heatShotAt > 0.3 then
		state.heat = nil
	end
end

function GunMotion.reset(state, object)
	state.pumpAt = nil
	state.heat = nil
	state.heatGlow = nil

	if state.pumping then
		state.pumping = false

		if object.setGunVariant then
			object:setGunVariant(nil)
		end
	end

	if state.heatFrame then
		state.heatFrame = nil

		if object.setGunHeat then
			object:setGunHeat(nil)
		end
	end
end

function GunMotion.risePitch(state, data, riseAt: number)
	if not data then
		return 1
	end

	if state.riseAt and riseAt - state.riseAt <= data.window then
		state.riseSteps = math.min(data.max, (state.riseSteps or 0) + 1)
	else
		state.riseSteps = 0
	end

	state.riseAt = riseAt
	return 1 + data.step * state.riseSteps
end

function GunMotion.soundLayers(state, data, p: number, flag: boolean?)
	if p - (state.layerShotAt or -1e999) > 0.35 then
		state.streakAt = p
	end

	state.layerShotAt = p
	local low = data.low

	if low and Sounds.has(low) then
		local v = data.lowVolume

		if not v then
			local baseVolume = Sounds.baseVolume(data.shot)
			local baseVolume2 = Sounds.baseVolume(low)
			v = not (baseVolume and baseVolume2) and 1 or baseVolume * 0.75 / baseVolume2
		end

		Sounds.play(low, v, data.lowPitch or 1)
	end

	local mech = data.mech

	if mech and not flag and Sounds.has(mech) and (not data.mechAfter or p - state.streakAt >= data.mechAfter) then
		if data.mechDelay then
			task.delay(data.mechDelay, Sounds.play, mech)
		else
			Sounds.play(mech)
		end
	end
end

return GunMotion