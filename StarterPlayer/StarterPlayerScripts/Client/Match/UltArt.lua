local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ultimates = require(ReplicatedStorage.Shared.Defs.Ultimates)

local LowEnd = require(script.Parent.Parent.LowEnd)
local Kit = require(script.Parent.Parent.UI.Kit)
local TileStrip = require(script.Parent.Parent.Pixel.TileStrip)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local PixelArt = require(script.Parent.Parent.PixelArt)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Shapes = require(script.Parent.Parent.Shapes)
local Sounds = require(script.Parent.Parent.Sounds)

local UltArt = {}

local color = Color3.fromRGB(255, 210, 70)
local color2 = Color3.fromRGB(255, 222, 130)
local color3 = Color3.fromRGB(12, 14, 30)

local function track(state, p)
	if not p then
		return p
	end

	state.fxLoops = state.fxLoops or {}
	state.fxSerials = state.fxSerials or {}
	table.insert(state.fxLoops, p)
	state.fxSerials[p] = p.serial

	return p
end

UltArt.track = track

function UltArt.satReticle(object, p, p2, p3: number)
	local v = object:fx()
	object:later(p, p.T(0), function()
		local v2 = track(p, v:play("fx_ult_sat_reticle", p2.x, p2.y, {
			loop = true,
			fps = 8,
			z = 29,
			always = true
		}))

		if not v2 then
			return
		end

		object:step(p, function(_, p4): boolean
			if p3 <= p4 then
				v:stop(v2)
				return true
			end

			v:move(v2, p2.x, p2.y)
			return false
		end)
	end)
end

function UltArt.satBeam(object, p, p2, at: number, p3: number)
	local v = object:fx()
	local effects = object.matchView.effects
	local v2

	if
		object:has("fx_ult_sat_beam_drop")
		and object:has("fx_ult_sat_beam_flow")
		and object:has("fx_ult_sat_beam_out")
	then
		v2 = {
			{
				at = at - 0.25,
				name = "fx_ult_sat_beam_drop",
				first = 1,
				count = 6,
				fps = 24
			},
			{
				at = at,
				name = "fx_ult_sat_beam_flow",
				first = 1,
				count = 8,
				fps = 20,
				loop = true
			},
			{
				at = at + p3 - 0.21,
				name = "fx_ult_sat_beam_out",
				first = 1,
				count = 5,
				fps = 24
			}
		}
	else
		v2 = {
			{ at = at, first = 1, count = 3, fps = 15 },
			{
				at = at + 0.2,
				first = 4,
				count = 1,
				fps = 8,
				loop = true
			},
			{
				at = at + p3 - 0.17,
				first = 5,
				count = 2,
				fps = 12
			}
		}
	end

	object:artPhases(p, v2[1].name or "fx_ult_sat_beam", function()
		return p2.x, p2.y
	end, v2, { z = 30 })
	local v3 = LowEnd.pick(0.07, 0.1, 0.18)
	local v4 = at
	local count = 0
	object:step(p, function(_, p4): boolean
		if at + p3 <= p4 then
			return true
		end

		if not (v4 <= p4) then
			return false
		end

		v4 = p4 + v3
		count += 1
		local v5 = math.random() * 6.283185307179586
		local v6 = 20 + math.random() * 55
		local v7 = p2.x + math.cos(v5) * v6
		local v8 = p2.y + math.sin(v5) * v6 * 0.6

		if count % 5 == 0 then
			v:play("fx_boom_m", v7, v8, { z = 31, color = color2, always = true })
			effects:sparks(v7, v8, -1.5707963267948966, color, 6)
		else
			v:play("fx_boom_s", v7, v8, { z = 31 })
		end

		return false
	end)
end

local function cloudLift(object, state, fxUltThunderCloud)
	local matchView = object.matchView
	local view = matchView.view
	local unit = object:fx().sprites.unit
	local frame = fxUltThunderCloud.frames[1]
	local v = fxUltThunderCloud.anchor[2] * unit
	local v2 = 60 + (frame[4] - fxUltThunderCloud.anchor[2]) * unit
	local pos, v3 = object:posOf(state.slot)
	local success, result = pcall(function()
		local topBarBottom = Kit.topBarBottom()
		local wavePanel = matchView.hud and matchView.hud.wavePanel

		if wavePanel and wavePanel.Visible then
			topBarBottom = math.max(
				topBarBottom,
				wavePanel.AbsolutePosition.Y + wavePanel.AbsoluteSize.Y + GuiService:GetGuiInset().Y
			)
		end

		local y = view:getScreenSize().Y

		return (v3 or view.cameraY) - view.cameraY - v + (y / 2 - topBarBottom - 6) / view.scale
	end)

	if success and pos then
		return (math.clamp(result, v2, 260))
	end

	return 260
end

function UltArt.thunderhead(object, state, p: number, p2: number)
	local v = object:fx()
	local drone = nil
	local v2 = nil
	local cloudLift2 = cloudLift(object, state, v.sprites:get("fx_ult_thunder_cloud"))
	state.cloudLift = cloudLift2
	local function place(p3: number)
		local pos, v3 = object:posOf(state.slot)

		if not pos then
			return nil, nil, nil
		end

		local v4 = math.clamp(p3 / math.max(0.1, p), 0, 1)
		return pos, v3, v3 - 40 - (cloudLift2 - 60) * v4
	end

	object:later(state, 0, function()
		local pos, v3 = object:posOf(state.slot)
		local v4

		if pos then
			local v5 = math.clamp(0 / math.max(0.1, p), 0, 1)
			v4 = v3 - 40 - (cloudLift2 - 60) * v5
		else
			pos = nil
		end

		if pos then
			drone = track(state, v:play("fx_ult_thunder_drone", pos, v4, {
				first = 1,
				count = 2,
				fps = 20,
				loop = true,
				z = 41,
				always = true
			}))

			state.drone = drone
		end
	end)
	object:later(state, p * 0.5, function()
		local v3 = p * 0.5
		local pos, v4 = object:posOf(state.slot)

		if pos then
			local v5 = math.clamp(v3 / math.max(0.1, p), 0, 1)
			local _ = v4 - 40 - (cloudLift2 - 60) * v5
		else
			pos = nil
			v4 = nil
		end

		if pos then
			v2 = track(state, v:play("fx_ult_thunder_cloud", pos, v4 - cloudLift2, {
				loop = true,
				fps = 10,
				layer = "Enemies",
				z = 930000,
				always = true
			}))
		end
	end)
	local v3 = 0
	local v4 = 1
	local v5 = 0
	object:step(state, function(_, p3): boolean
		local pos, v6 = object:posOf(state.slot)
		local v7

		if pos then
			local v8 = math.clamp(p3 / math.max(0.1, p), 0, 1)
			v7 = v6 - 40 - (cloudLift2 - 60) * v8
		else
			pos = nil
			v6 = nil
		end

		if pos then
			state.cloudAt = { pos, v6 - cloudLift2 }

			if drone then
				v:move(drone, pos, v7)
			end

			if v2 then
				v:move(v2, pos, v6 - cloudLift2)
			end
		end

		local finaleAt = state.finaleAt

		if finaleAt and v2 and not v2.stopped then
			local finaleWarn = state.finaleWarn or 0.5
			local v8 = 1
			local imageTransparency = 0

			if finaleAt <= p3 then
				imageTransparency = math.round(math.clamp((p3 - finaleAt) / (state.finaleFade or 0.5), 0, 1) * 10) / 10
				v8 = 0.55
			elseif finaleAt - finaleWarn <= p3 then
				local v9 = (p3 - (finaleAt - finaleWarn)) / finaleWarn
				v8 = math.round((1 - 0.44999999999999996 * v9) * 20) / 20

				if v3 <= p3 then
					v3 = p3 + 0.16 - 0.11 * v9
					UltArt.thunderStrike(object, state)
				end
			end

			if v8 ~= v4 then
				v4 = v8
				v2.slot.label.ImageColor3 = Color3.new(v8, v8, (math.min(1, v8 * 1.08)))
			end

			if imageTransparency ~= v5 then
				v5 = imageTransparency
				v2.slot.label.ImageTransparency = imageTransparency

				if drone and not drone.stopped then
					drone.slot.label.ImageTransparency = imageTransparency
				end
			end
		end

		if not (p2 <= p3) then
			return false
		end

		if drone then
			v:stop(drone)
		end

		if v2 then
			v:stop(v2)
		end

		return true
	end)
end

function UltArt.thunderFinale(object, p, p2: number, p3: number, p4: number, p5: number)
	local v = object:fx()

	if not v then
		return false, false
	end

	local sprites = v.sprites
	local see = p.mine and 0 or 0.3
	UltArt.thunderStrike(object, p)
	local v2 = false

	if sprites:get("fx_ult_thunder_bolt_big") then
		v2 = v:play("fx_ult_thunder_bolt_big", p4, p5, {
			fps = 16,
			layer = "Enemies",
			z = 940001,
			see = see,
			always = true
		}) ~= nil
	else
		UltArt.thunderBolt(object, p, p2, p3, p4, p5)
	end

	local v3

	if sprites:get("fx_ult_thunder_ring") then
		v3 = v:play("fx_ult_thunder_ring", p4, p5, {
			fps = 14,
			layer = "Marks",
			z = 33,
			see = see,
			always = true
		}) ~= nil
	else
		v3 = false
	end

	return v2, v3
end

function UltArt.thunderStrike(object, data)
	local v = object:fx()
	local cloudAt = data.cloudAt

	if not (v and cloudAt) then
		return
	end

	v:play("fx_ult_thunder_cloud_strike", cloudAt[1], cloudAt[2], {
		fps = 20,
		layer = "Enemies",
		z = 930001,
		always = true
	})

	local drone = data.drone

	if drone and not drone.stopped then
		drone.first = 3
		drone.count = 2
		object:later(data, object.clock - data.startClock + 0.1, function()
			if not drone.stopped then
				drone.first = 1
				drone.count = 2
			end
		end)
	end
end

local v = { 64, 96, 128, 160 }

function UltArt.thunderBolt(object, p, _: number, p2: number, p3: number, p4: number): boolean
	local v2 = object:fx()

	if not v2 then
		return false
	end

	local sprites = v2.sprites
	local unit = sprites.unit
	local v3 = math.max(1, (p4 - p2) / unit)
	local v4 = 1e999
	local v5 = nil

	for _, v6 in v do
		local formatted = `fx_ult_thunder_bolt_${v6}`

		if not (sprites:get(formatted) and math.abs(v6 - v3) < v4) then
			continue
		end

		v4 = math.abs(v6 - v3)
		v5 = formatted
	end

	if not v5 then
		return false
	end

	local v6 = math.max(1, #sprites:get(v5).frames // 2)
	local v7 = math.random(1, v6)
	local see = p.mine and 0 or 0.3
	local v8 = track(p, v2:play(v5, p3, p4, {
		first = 2 * v7 - 1,
		count = 1,
		loop = true,
		layer = "Enemies",
		z = 940000,
		see = see,
		always = true
	}))

	if v8 then
		local serial = v8.serial
		local clock = object.clock
		object:step(p, function(): boolean
			if v8.serial ~= serial or v8.released then
				return true
			end

			local v9 = object.clock - clock

			if v9 >= 0.12 then
				v2:stop(v8)
				return true
			end

			if v9 >= 0.06 and v8.first ~= 2 * v7 then
				v8.first = 2 * v7
			end

			return false
		end)
	end

	if sprites:get("fx_ult_thunder_hit") then
		v2:play("fx_ult_thunder_hit", p3, p4, { fps = 16, layer = "Marks", z = 32, see = see })
	end

	return true
end

local v2 = {
	"fx_ult_barrage_round",
	"fx_ult_barrage_dynamite",
	"fx_ult_barrage_pineapple",
	"fx_ult_barrage_c4"
}
UltArt.BIG_FLIGHT = 0.4

function UltArt.bomb(object, p, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number, flag: boolean?)
	local v3 = object:fx()
	local v4 = track(
		p,
		v3:play(flag and "fx_ult_barrage_big" or v2[(p2 - 1) % #v2 + 1], p3, p4, {
			loop = true,
			fps = 24,
			z = 32,
			always = true
		})
	)

	if not v4 then
		return
	end

	local v5 = (flag and 80 or 44) * v3.sprites.unit
	local clock = object.clock
	object:step(p, function(): boolean
		local v6 = (object.clock - clock) / math.max(0.05, p7)

		if v6 >= 1 then
			v3:stop(v4)
			return true
		end

		v3:move(v4, p3 + (p5 - p3) * v6, p4 + (p6 - p4) * v6 - v5 * 4 * v6 * (1 - v6))
		return false
	end)
end

local v3 = { Color3.fromRGB(70, 130, 190), Color3.fromRGB(196, 236, 252), Color3.fromRGB(246, 252, 255) }

function UltArt.whiteoutSpikes(object, p, p2: number, p3: number, p4: number)
	local v4 = object:fx()
	local v5 = LowEnd.pick(36, 24, 12)

	for i = 1, v5 do
		local v6 = (i - 1) / v5 * 6.283185307179586
		local v7 = p2 + math.cos(v6) * p4
		local v8 = p3 + math.sin(v6) * p4
		v4:play("fx_ult_whiteout_spike", v7, v8, {
			first = 1,
			count = 4,
			fps = 10,
			z = 20,
			always = true
		})
		local v9 = object.clock - p.startClock
		object:later(p, v9 + 0.4, function()
			local v10 = track(p, v4:play("fx_ult_whiteout_spike", v7, v8, {
				first = 4,
				count = 1,
				fps = 10,
				loop = true,
				z = 20,
				always = true
			}))

			object:later(p, v9 + 2.6, function()
				if v10 then
					v4:stop(v10)
				end

				v4:play("fx_ice_shards", v7, v8, { z = 21 })
			end)
		end)
	end
end

function UltArt.whiteoutBlizzard(object, p, p2: number, p3: number, p4: number): boolean
	if LowEnd.low() then
		return false
	end

	local v4 = object:fx()
	local unit = v4.sprites.unit
	local layer = object:layer("Aura")
	local v5 = LowEnd.pick(0.02, 0.01, 0)
	local random = Random.new(p.id or 1)
	local v6 = {}
	local v7 = {}

	for i = 0, 10 do
		local v8 = i * 0.068 + 0.28
		local v9 = p2 * v8
		local number = random:NextNumber(1.4, 3.2)
		local integer = random:NextInteger(4, 9)
		local holder = v4.sprites:holder(layer, 3)
		holder.Rotation = math.deg((random:NextNumber(0, 6.283185307179586)))
		object:track(p, holder)

		for _ = 1, math.max(6, (math.round(number * v9 / unit * integer * v5))) do
			local number2 = random:NextNumber(0, number)
			local v10 = v9 / unit + (random:NextNumber() - 0.5) * integer
			local frame = Instance.new("Frame")
			frame.BorderSizePixel = 0
			frame.Size = UDim2.fromOffset(1, 1)
			frame.Position = UDim2.fromOffset(
				math.round(math.cos(number2) * v10),
				(math.round(math.sin(number2) * v10))
			)
			local backgroundColor

			if random:NextNumber() < 0.3 then
				backgroundColor = v3[1]
			else
				backgroundColor = v3[random:NextInteger(2, 3)]
			end

			frame.BackgroundColor3 = backgroundColor

			frame.BackgroundTransparency = 1
			frame.Parent = holder
			table.insert(v6, frame)
		end

		v7[i + 1] = {
			frame = holder,
			speed = math.deg(1.6 - v8 * 0.9)
		}
	end

	local v8 = { "fx_frost_flake_s", "fx_frost_flake_m", "fx_frost_flake_l" }
	local v9 = {}

	for i = 1, LowEnd.pick(26, 13, 0) do
		v9[i] = {
			name = v8[(i - 1) % 3 + 1],
			a = random:NextNumber(0, 6.283185307179586),
			r = p2 * random:NextNumber(0.25, 0.95)
		}
	end

	local v10 = 1
	object:step(p, function(p5, p6): boolean
		if p6 < p3 then
			return false
		end

		local pos, v11 = object:posOf(p.slot)

		if not pos then
			return false
		end

		local v12 = math.clamp((p6 - p3) / 0.25, 0, 1) * math.clamp((p4 - p6) / 0.5, 0, 1)
		local backgroundTransparency = 1 - math.round(v12 * 10) * 0.88 / 10

		if backgroundTransparency ~= v10 then
			v10 = backgroundTransparency

			for _, v13 in v6 do
				v13.BackgroundTransparency = backgroundTransparency
			end
		end

		for _, v13 in v7 do
			v13.frame.Position = UDim2.fromScale(v4.sprites:snap(pos), v4.sprites:snap(v11))
			v13.frame.Rotation += v13.speed * p5
		end

		for _, v13 in v9 do
			local v14 = v13.r / p2
			v13.a += (1.6 - 0.9 * v14) * p5
			local v15 = pos + math.cos(v13.a) * v13.r
			local v16 = v11 + math.sin(v13.a) * v13.r

			if v13.entry or not (v12 > 0) then
				if v13.entry then
					v4:move(v13.entry, v15, v16)
				end
			else
				v13.entry = track(p, v4:play(v13.name, v15, v16, {
					loop = true,
					z = 4,
					layer = "Aura",
					always = true
				}))
			end
		end

		if not (p4 <= p6) then
			return false
		end

		for _, v13 in v9 do
			if v13.entry then
				v4:stop(v13.entry)
			end
		end

		return true
	end)

	return true
end

UltArt.BOT_FALL = 0.35
UltArt.BOT_POP = 0.14

function UltArt.botRainSky(object, p, p2: number, p3: number, items)
	local v4 = object:fx()
	local sprites = v4.sprites
	local unit = sprites.unit
	local view = object.matchView.view
	local fxUltBotrainStripe = sprites:get("fx_ult_botrain_stripe")
	local v5, v6

	if fxUltBotrainStripe then
		local v7 = math.ceil(view:getVisibleSize() / unit) + 48
		v5 = sprites:holder(object:layer("Effects"), 70)
		object:track(p, v5)
		v6 = TileStrip.area(v5, sprites, fxUltBotrainStripe, v7, 6, 1)
	else
		v5 = nil
		v6 = nil
	end

	local v7 = {}

	if sprites:get("fx_ult_botrain_plane") then
		for k, item in items do
			v7[k] = {
				at = item,
				back = k % 2 == 0
			}
		end
	end

	local v8 = 0
	object:step(p, function(_, p4): boolean
		local v9 = p4 - p2
		local visibleSize, v10 = view:getVisibleSize()

		if v5 then
			local v11 = v9 * 20 % 16
			v5.Position = UDim2.fromScale(
				sprites:snap(view.cameraX - visibleSize / 2 - (24 + v11) * unit),
				math.floor((view.cameraY - v10 / 2 + 0 / view.scale) / unit) * unit
			)

			local v12 = math.floor(v9 * 4) % 2 + 1

			if v12 ~= v8 and v6 then
				v8 = v12
				v6:setFrame(v12)
			end
		end

		for _, v11 in v7 do
			if v11.done or p4 < v11.at then
				continue
			end

			local v12 = (p4 - v11.at) / 1.7

			if v12 >= 1 then
				v11.done = true

				if v11.entry then
					v4:stop(v11.entry)
				end
			else
				local v13 = v10 + 160 * unit
				local v14 = view.cameraX + (v11.back and 0.15 or -0.15) * visibleSize
				local v15 = view.cameraY + (v11.back and -1 or 1) * (v13 / 2 - v13 * v12)

				if v11.entry then
					v4:move(v11.entry, v14, v15)
				else
					v11.entry = track(p, v4:play("fx_ult_botrain_plane", v14, v15, {
						loop = true,
						z = 69,
						color = color3,
						see = 0.45,
						rotation = v11.back and 180 or 0,
						always = true
					}))

					if not v11.entry then
						v11.done = true
					end
				end
			end
		end

		return p3 - p2 <= v9
	end)
end

function UltArt.bot(object, p, p2: number, p3: number, p4: number, flag: boolean)
	local v4 = object:fx()
	local unit = v4.sprites.unit
	local v5 = math.min(UltArt.BOT_FALL, p4)
	local v6 = p2 - 70 * unit
	local v7 = p3 - 120 * unit
	object:later(p, p4 - v5, function()
		local v8 = track(p, v4:play("fx_ult_botrain_fall", v6, v7, {
			loop = true,
			z = 33,
			always = true
		}))

		if not v8 then
			return
		end

		local clock = object.clock
		object:step(p, function(): boolean
			local v9 = (object.clock - clock) / math.max(0.05, v5)

			if v9 >= 1 then
				v4:stop(v8)
				return true
			end

			v9 *= v9
			v4:move(v8, v6 + (p2 - v6) * v9, v7 + (p3 - v7) * v9)
			return false
		end)
	end)
	object:later(p, p4, function()
		v4:play("fx_ult_botrain_land", p2, p3, { fps = 15, z = 33, always = true })
	end)

	if not flag then
		object:later(p, p4 + UltArt.BOT_POP, function()
			v4:play("fx_boom_l", p2, p3, { z = 34 })
		end)
	end
end

function UltArt.plagueFog(object, p, data, p2: number, p3: number, see: number)
	local v4 = object:fx()
	local sprites = v4.sprites
	local unit = sprites.unit
	local view = object.matchView.view
	local fxUltPlagueFog = sprites:get("fx_ult_plague_fog")
	local frames = fxUltPlagueFog.frames
	local v5 = frames[1][3]
	local v6 = frames[1][4]
	local sheet = sprites.data.sheets[fxUltPlagueFog.sheet]
	local layer = object:layer("Marks")
	local x = data.x
	local y = data.y
	local v7 = math.max(200, data.reach or 1500)
	local v8 = math.max(0.1, data.spread or 1.5)
	local v9 = see * 0.8200000000000001 + 0.18
	local v10 = LowEnd.pick(4, 2, 1)
	local v11 = (v5 % v10 ~= 0 or v6 % v10 ~= 0) and 1 or v10

	local v12 = nil
	local function build(sub: number)
		if v12 then
			v12.holder:Destroy()
		end

		local visibleSize, v13 = view:getVisibleSize()
		local v14 = v5 // sub
		local v15 = v6 // sub
		local v16 = (math.ceil(visibleSize / unit / v5) + 1) * sub
		local v17 = (math.ceil(v13 / unit / v6) + 1) * sub
		local holder = sprites:holder(layer, 40)
		object:track(p, holder)
		local cells = table.create(v16 * v17)

		for i = 0, v17 - 1 do
			for j = 0, v16 - 1 do
				local imageLabel = Instance.new("ImageLabel")
				imageLabel.BackgroundTransparency = 1
				imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated

				if sheet.content then
					imageLabel.ImageContent = sheet.content
				else
					imageLabel.Image = sheet.image
				end

				imageLabel.Size = UDim2.fromOffset(v14, v15)
				imageLabel.Position = UDim2.fromOffset(j * v14, i * v15)
				imageLabel.ImageRectSize = Vector2.new(v14, v15)
				imageLabel.ImageTransparency = 1
				imageLabel.Parent = holder
				table.insert(cells, {
					label = imageLabel,
					dx = j % sub * v14,
					dy = i % sub * v15,
					px = j * v14 + v14 / 2,
					py = i * v15 + v15 / 2,
					see = 1
				})
			end
		end

		v12 = {
			holder = holder,
			cells = cells,
			sub = sub,
			w = visibleSize,
			h = v13,
			frame = 0,
			ox = 1e999,
			oy = 1e999
		}
	end

	local v13 = {}
	local v14 = LowEnd.pick(40, 20, 8)
	local function dropPuffs()
		for _, v15 in v13 do
			if v15.entry.serial ~= v15.serial or v15.entry.released then
				continue
			end

			v4:stop(v15.entry)
		end

		table.clear(v13)
	end
	p.cleanups = p.cleanups or {}
	table.insert(p.cleanups, dropPuffs)
	local function placePuffs(p4: number, p5: number)
		local visibleSize, v15 = view:getVisibleSize()
		local v16 = 20 * unit
		local v17 = view.cameraX - visibleSize / 2 - v16
		local v18 = view.cameraX + visibleSize / 2 + v16
		local v19 = view.cameraY - v15 / 2 - v16
		local v20 = view.cameraY + v15 / 2 + v16

		local v21 = math.clamp(math.floor(6.283185307179586 * p4 / (48 * unit)), 1, 4000)
		local v22 = 0

		for i = 0, v21 - 1 do
			local v23 = i / v21 * 6.283185307179586 + p5 * 0.5
			local v24 = x + math.cos(v23) * p4
			local v25 = y + math.sin(v23) * p4

			if not (v17 < v24 and v24 < v18 and v19 < v25 and v25 < v20) then
				continue
			end

			v22 += 1
			local v26 = v13[v22]

			if v26 then
				v4:move(v26.entry, v24, v25)
			else
				local entry = v4:play("fx_ult_plague_puff", v24, v25, {
					loop = true,
					layer = "Marks",
					z = 41,
					see = see,
					always = true
				})

				if entry then
					v13[v22] = { entry = entry, serial = entry.serial }
				else
					v22 -= 1
					break
				end
			end

			if v14 <= v22 then
				break
			end
		end

		for i = v22 + 1, #v13 do
			v4:move(v13[i].entry, -1000000, -1000000)
		end
	end

	local v15 = 1
	object:step(p, function(_, p4): boolean
		if p4 < p2 then
			return false
		end

		if p3 <= p4 then
			dropPuffs()
			return true
		end

		local v16 = p4 - p2
		local v17 = v7 * math.clamp(v16 / v8, 0, 1)
		local v18 = v17 < v7
		local sub = not v18 and 1 or v11
		local visibleSize, v19 = view:getVisibleSize()

		if not v12 or v12.sub ~= sub or v12.w + 1 < visibleSize or v12.h + 1 < v19 then
			build(sub)
		end

		if not v18 and #v13 > 0 then
			dropPuffs()
		end

		local v20 = math.clamp(p3 - p4, 0, 1)
		local v21 = 1 - (1 - v9) * math.round(v20 * 10) / 10

		local v22 = -math.floor(v16 * 6)
		local v23 = -math.floor(v16 * 2)
		local v24 = (view.cameraX - visibleSize / 2) / unit
		local v25 = (view.cameraY - v19 / 2) / unit
		local ox = math.floor((v24 - v22) / v5) * v5 + v22
		local oy = math.floor((v25 - v23) / v6) * v6 + v23
		local v26 = ox ~= v12.ox or oy ~= v12.oy

		if v26 then
			local v27 = v12
			v12.ox = ox
			v27.oy = oy
			v12.holder.Position = UDim2.fromScale(ox * unit, oy * unit)
		end

		local frame2 = math.floor(v16 * 3) % #frames + 1

		if frame2 ~= v12.frame then
			v12.frame = frame2
			local frame = frames[frame2]

			for _, cell in v12.cells do
				cell.label.ImageRectOffset = Vector2.new(frame[1] + cell.dx, frame[2] + cell.dy)
			end
		end

		if v18 then
			local v27 = v17 * v17

			for _, cell in v12.cells do
				local v28 = (ox + cell.px) * unit - x
				local v29 = (oy + cell.py) * unit - y
				local v30 = not (v28 * v28 + v29 * v29 <= v27) and 1 or v21

				if cell.see == v30 then
					continue
				end

				cell.see = v30
				cell.label.ImageTransparency = v30
			end

			placePuffs(v17, v16)
		elseif v21 ~= v15 or v26 then
			for _, cell in v12.cells do
				if cell.see == v21 then
					continue
				end

				cell.see = v21
				cell.label.ImageTransparency = v21
			end
		end

		v15 = v21
		return false
	end)
end

local v4 = { 0.17, 0.34 }

function UltArt.winterFrost(object, p, p2: number, p3: number)
	local sprites = object:fx().sprites
	local unit = sprites.unit
	local view = object.matchView.view
	local fxUltWinterEdge = sprites:get("fx_ult_winter_edge")
	local fxUltWinterCorner = sprites:get("fx_ult_winter_corner")
	local visibleSize, v5 = view:getVisibleSize()
	local v6 = math.ceil(visibleSize / unit / 2) * 2 + 2
	local v7 = math.ceil(v5 / unit / 2) * 2 + 2
	local v8 = fxUltWinterEdge.frames[1][4]
	local holder = sprites:holder(object:layer("Effects"), 5100)
	object:track(p, holder)
	local areas = {}
	local function side(p4: number, rotation: number, p5: number, p6: number)
		local area = TileStrip.area(holder, sprites, fxUltWinterEdge, p4, v8, 1, 1)
		area.frame.AnchorPoint = Vector2.new(0.5, 0.5)
		area.frame.Position = UDim2.fromOffset(p5, p6)
		area.frame.Rotation = rotation
		table.insert(areas, area)
	end
	side(v6, 0, v6 // 2, v8 // 2)
	side(v6, 180, v6 // 2, v7 - v8 // 2)
	side(v7, -90, v8 // 2, v7 // 2)
	side(v7, 90, v6 - v8 // 2, v7 // 2)
	local slots = {}

	if fxUltWinterCorner then
		local slot = Sprites.slot(holder, 2)
		slot.label.ImageTransparency = 1
		slots[1] = slot
		local slot2 = Sprites.slot(holder, 2)
		slot2.label.ImageTransparency = 1
		slots[2] = slot2
	end

	local v9 = p3 * 0.6 + 0.4
	local v10 = 0
	local v11 = -1
	local v12 = p2 + 0.4
	object:step(p, function(_, p4): boolean
		local v13 = view.cameraX - v6 * unit / 2
		local v14 = view.cameraY - v7 * unit / 2
		holder.Position = UDim2.fromScale(sprites:snap(v13), sprites:snap(v14))
		local v15 = p4 < v4[1] and 1 or p4 < v4[2] and 2 or 3

		if v15 ~= v10 then
			v10 = v15

			for _, v16 in areas do
				v16:setFrame(v10)
			end

			if fxUltWinterCorner then
				sprites:apply(slots[1], fxUltWinterCorner, v10, false, 1, 0, 0)
				sprites:apply(slots[2], fxUltWinterCorner, v10, true, 1, v6, 0)
			end
		end

		local v16 = math.clamp((p4 - v12) / 0.2, 0, 1)
		local imageTransparency = v9 + (1 - v9) * math.round(v16 * 10) / 10

		if imageTransparency == v11 then
			return v16 >= 1
		end

		v11 = imageTransparency

		for _, v17 in areas do
			v17:setTransparency(imageTransparency)
		end

		for _, v17 in slots do
			v17.label.ImageTransparency = imageTransparency
		end

		return v16 >= 1
	end)
end

function UltArt.winterSnow(object, state, p: number, p2: number, see: number)
	local v5 = object:fx()
	local sprites = v5.sprites
	local unit = sprites.unit
	local view = object.matchView.view
	local fxUltWinterStreak = sprites:get("fx_ult_winter_streak")

	local random = Random.new(state.id or 1)
	local v6 = { "fx_frost_flake_s", "fx_frost_flake_m", "fx_frost_flake_l" }

	local v7 = {}

	for i = 1, LowEnd.pick(60, 30, 12) do
		local v8 = not fxUltWinterStreak or random:NextNumber() < 0.45
		v7[i] = {
			x = random:NextNumber(),
			y = random:NextNumber(),
			v = random:NextNumber(90, 240),
			phase = random:NextNumber(0, 6),
			name = not v8 and "fx_ult_winter_streak" or v6[random:NextInteger(1, 3)],
			size = random:NextInteger(1, 3)
		}
	end

	local v8 = {}
	local function stopAll()
		for _, v9 in v8 do
			if v9.entry.serial ~= v9.serial or v9.entry.released then
				continue
			end

			v5:stop(v9.entry)
		end

		table.clear(v8)
	end
	state.cleanups = state.cleanups or {}
	table.insert(state.cleanups, stopAll)
	object:step(state, function(_, p3): boolean
		if p3 < p then
			return false
		end

		if p2 <= p3 then
			stopAll()
			return true
		end

		local visibleSize, v9 = view:getVisibleSize()
		local v10 = visibleSize / unit
		local v11 = v9 / unit
		local v12 = p3 - p
		local v13 = view.cameraX - visibleSize / 2
		local v14 = view.cameraY - v9 / 2

		for k, v15 in v7 do
			local v16 = (v15.x * v10 + v12 * v15.v) % v10
			local v17 = (v15.y * v11 + v12 * v15.v * 0.35 + math.sin(v12 * 3 + v15.phase) * 4) % v11
			local v18 = v13 + v16 * unit
			local v19 = v14 + v17 * unit
			local v20 = v8[k]

			if v20 then
				v5:move(v20.entry, v18, v19)
			else
				local v21 = v15.name == "fx_ult_winter_streak"
				local name = v15.name
				local first

				if v21 then
					first = v15.size
				end

				local entry = v5:play(name, v18, v19, {
					loop = true,
					first = first,
					count = v21 and 1 or nil,
					z = 5050,
					see = see,
					always = true
				})

				if entry then
					v8[k] = { entry = entry, serial = entry.serial }
				end
			end
		end

		return false
	end)
end

function UltArt.winterCrack(object, p, p2: number, p3: number, see: number)
	local v5 = object:fx()
	local view = object.matchView.view
	local v6 = p3 - p2 + 0.6
	object:later(p, p2, function()
		local v7 = track(p, v5:play("fx_ult_winter_crack", view.cameraX, view.cameraY, {
			loop = true,
			fps = 16,
			scale = 2,
			z = 5105,
			see = see,
			always = true
		}))

		if not v7 then
			return
		end

		local serial = v7.serial
		local clock = object.clock
		local v8 = false
		object:step(p, function(): boolean
			local v9 = object.clock - clock

			if v7.serial ~= serial or v7.released then
				return true
			end

			if v6 <= v9 then
				v5:stop(v7)
				return true
			end

			if not v8 and v9 >= 0.1875 then
				v8 = true
				v7.first = 4
				v7.count = 1
			end

			v5:move(v7, view.cameraX, view.cameraY)
			return false
		end)
	end)
end

local v5 = {
	Color3.fromRGB(16, 6, 26),
	Color3.fromRGB(70, 22, 110),
	Color3.fromRGB(180, 70, 240),
	Color3.fromRGB(236, 160, 255),
	Color3.fromRGB(255, 232, 255)
}

local function reaperPlace(object, p, p2, flag: boolean)
	local unit = object:fx().sprites.unit
	local view = object.matchView.view
	local v6, v7

	if p.mine and view.cameraX then
		v6 = view.cameraX
		v7 = view.cameraY
	else
		local v8
		v6, v8 = object:posOf(p.slot)

		if not v6 then
			return nil, nil, nil, nil
		end

		v7 = v8 - 30
	end

	local frame = p2.frames[1]
	local v8 = frame[3]
	local v9 = frame[4]
	local _, v10 = view:getVisibleSize()
	local v11 = v7 - math.min(10, (math.max(0, v10 / unit / 2 - v9 * 2 / 2))) * unit
	local v12 = (p2.anchor[1] - v8 / 2) * 2 * unit

	if flag then
		v12 = -v12
	end

	return v6, v11, v6 + v12, v11 + (p2.anchor[2] - v9 / 2) * 2 * unit
end

function UltArt.reaperFigure(object, p, p2: number, see: number)
	local v6 = object:fx()
	local unit = v6.sprites.unit
	local flipped = object:facingOf(p.slot) < 0
	local fxUltReaperReady = v6.sprites:get("fx_ult_reaper_ready")
	local v7 = nil
	local serial = nil
	local function show(p3: string, first: number, count: number, loop: boolean)
		if v7 and v7.serial == serial and not v7.released then
			v6:stop(v7)
		end

		local _, _, v8, v9 = reaperPlace(object, p, v6.sprites:get(p3) or fxUltReaperReady, flipped)
		v7 = track(p, v6:play(p3, v8 or 0, v9 or 0, {
			first = first,
			count = count,
			fps = 10,
			loop = loop,
			flipped = flipped,
			scale = 2,
			layer = "Enemies",
			z = 929000,
			see = see,
			always = true
		}))

		serial = v7 and v7.serial
	end
	object:later(p, 0, function()
		show("fx_ult_reaper_ready", 1, 4, true)
	end)
	object:later(p, p2 - 0.05, function()
		show("fx_ult_reaper_slash", 1, 1, true)
	end)
	object:later(p, p2 + 0.6, function()
		show("fx_ult_reaper_slash", 2, 3, true)
	end)
	object:step(p, function(_, p3): boolean
		if p2 + 0.9 <= p3 then
			if v7 and v7.serial == serial and not v7.released then
				v6:stop(v7)
			end

			return true
		else
			if not v7 or v7.serial ~= serial then
				return false
			end

			if v7.sprite and v7.sprite.frames and v7.first == 1 and v7.count == 4 and p3 >= 0.38 then
				local v8 = v7
				v7.first = 4
				v8.count = 1
			end

			local v8, v9, v10, v11 = reaperPlace(object, p, v7.sprite or fxUltReaperReady, flipped)

			if not v10 then
				return false
			end

			p.reaperCenter = { v8, v9 }
			local v12 = not (p2 - 0.05 <= p3 and p3 < p2 + 0.1) and 0 or 8 * unit
			local v13 = v7

			if flipped then
				v12 = -v12
			end

			v6:move(v13, v10 + v12, v11)

			return false
		end
	end)
end

function UltArt.reaperSouls(object, p, p2: number, see: number)
	local v6 = object:fx()
	local unit = v6.sprites.unit
	local v7 = LowEnd.pick(24, 12, 6)
	object:later(p, p2, function()
		local pos, v8 = object:posOf(p.slot)

		if not pos then
			return
		end

		local v9 = {}

		for _, view in object.matchView.enemies.views do
			if view.onScreen and #v9 < v7 then
				table.insert(v9, { x = view.x, y = view.y })
			end
		end

		local clock = object.clock
		local v10 = {}

		for _, v11 in v9 do
			local delay = 0.04 + math.abs(v11.x - pos) / unit * 0.0004
			table.insert(v10, {
				x = v11.x,
				y = v11.y - 10 * unit,
				delay = delay
			})
		end

		object:step(p, function(): boolean
			local v11 = object.clock - clock
			local reaperCenter = p.reaperCenter
			local v12, v13

			if reaperCenter then
				v12 = reaperCenter[1]
				v13 = reaperCenter[2]
			else
				local pos2, v14 = object:posOf(p.slot)
				v12 = pos2 or pos
				v13 = (v14 or v8) - 60 * unit
			end

			local v14 = false

			for _, v15 in v10 do
				local v16 = v11 - v15.delay

				if v16 < 0 then
					v14 = true
				elseif v16 <= 0.5 then
					v14 = true
					local v17 = v16 / 0.5
					local v18 = v15.x + (v12 - v15.x) * v17 * v17
					local v19 = v15.y + (v13 - v15.y) * v17 * v17 - math.sin(v17 * 3.141592653589793) * 18 * unit

					if v15.entry then
						if v15.entry.serial == v15.serial then
							v6:move(v15.entry, v18, v19)
						end
					else
						v15.entry = track(
							p,
							v6:play("fx_ult_reaper_soul", v18, v19, {
								loop = true,
								z = 5150,
								see = see,
								always = true
							})
						)

						v15.serial = v15.entry and v15.entry.serial
					end
				elseif v15.entry then
					if v15.entry.serial == v15.serial and not v15.entry.released then
						v6:stop(v15.entry)
					end

					v15.entry = nil
				end
			end

			return not v14
		end)
	end)
end

function UltArt.reaperTear(object, p, p2: number, imageTransparency: number): boolean
	local sprites = object:fx().sprites
	local unit = sprites.unit
	local view = object.matchView.view
	local visibleSize, v6 = view:getVisibleSize()
	local v7 = math.ceil(visibleSize / unit) + 2
	local v8 = math.ceil(v6 / unit) + 2

	if not PixelUi.canBake(0) then
		return false
	end

	local editable = PixelArt.newEditable(Vector2.new(v7, v8), "Bake")

	if not editable then
		return false
	end

	local v9 = v7 * -0.09375
	local v10 = v8 * (1 / 18)
	local v11 = v7 * 1.09375
	local v12 = v8 * (35 / 36)
	local v13 = v8 * (4 / 45)
	local v14 = v11 - v9
	local v15 = v12 - v10
	local v16 = math.sqrt(v14 * v14 + v15 * v15)
	local v17 = v14 / v16
	local v18 = v15 / v16
	local v19 = -v18
	local random = Random.new(23)
	local v20 = {}

	for i = 0, 40 do
		v20[i] = 0.65 + random:NextNumber() * 0.7
	end

	local v21 = v13 * 1.35 + 2

	local v22 = math.max(0, (math.floor(math.min(v9, v11) - v21)))
	local v23 = math.min(v7 - 1, (math.ceil(math.max(v9, v11) + v21)))
	local v24 = {}

	for i = 0, v8 - 1 do
		local v25 = v9 + v14 * ((i + 0.5 - v10) / v15)
		local v26 = v21 / math.max(0.2, (math.abs(v18))) + 2

		for j = math.max(v22, (math.floor(v25 - v26))), math.min(v23, (math.ceil(v25 + v26))) do
			local v27 = j + 0.5 - v9
			local v28 = i + 0.5 - v10
			local v29 = (v27 * v17 + v28 * v18) / v16

			if not (v29 >= 0 and v29 <= 1) then
				continue
			end

			local v30 = v27 * v19 + v28 * v17
			local v31 = math.floor(v29 * 40)
			local v32 = v20[v31] * (v30 > 0 and 1 or v20[(v31 + 7) % 41])
			local v34 = v13 * math.sin(3.141592653589793 * v29) ^ 0.6 * v32
			local v35 = math.abs(v30)

			if v35 <= v34 + 1.5 then
				table.insert(v24, {
					i * v7 + j,
					v29,
					v35,
					v34,
					(j + i) % 2 == 1
				})
			end
		end
	end

	local v25 = {}

	for k, v26 in v5 do
		v25[k] = { math.round(v26.R * 255), math.round(v26.G * 255), (math.round(v26.B * 255)) }
	end

	local buf = buffer.create(v7 * v8 * 4)
	local function render(p3: number, p4: number)
		buffer.fill(buf, 0, 0)

		for _, v26 in v24 do
			local v27 = v26[2]

			if not (v27 <= p3) then
				continue
			end

			local v28 = v26[4] * (1 - p4 * 0.8)
			local v29 = v26[3]

			if not (v29 <= v28 + 1.5) then
				continue
			end

			local v30 = v29 / math.max(v28, 0.5)

			if p4 > 0.5 and v30 < 0.8 and v26[5] then
				continue
			end

			local v31

			if p3 < 1 and p3 - v27 < 0.04 then
				v31 = v25[5]
			elseif v30 < 0.55 then
				v31 = v25[1]
			elseif v30 < 0.8 then
				v31 = v25[2]
			else
				v31 = if v30 <= 1 then v25[3] else v25[4]
			end

			local v32 = v26[1] * 4
			buffer.writeu8(buf, v32, v31[1])
			buffer.writeu8(buf, v32 + 1, v31[2])
			buffer.writeu8(buf, v32 + 2, v31[3])
			buffer.writeu8(buf, v32 + 3, 255)
		end

		editable:WritePixelsBuffer(Vector2.zero, Vector2.new(v7, v8), buf)
	end
	local holder = sprites:holder(object:layer("Effects"), 5200)
	object:track(p, holder)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
	imageLabel.ImageContent = Content.fromObject(editable)
	imageLabel.Size = UDim2.fromOffset(v7, v8)
	imageLabel.ImageTransparency = 1
	imageLabel.Parent = holder
	holder.Destroying:Connect(function()
		editable:Destroy()
	end)
	local v26 = nil
	object:step(p, function(_, p3): boolean
		local v27 = p3 - p2

		if v27 < 0 then
			return false
		end

		if v27 >= 0.8 then
			imageLabel.ImageTransparency = 1
			return true
		end

		holder.Position = UDim2.fromScale(
			sprites:snap(view.cameraX - v7 * unit / 2),
			sprites:snap(view.cameraY - v8 * unit / 2)
		)

		local v28 = math.min(1, math.ceil(v27 / 0.1 * 6) / 6)
		local v29 = math.floor(math.clamp((v27 - 0.1 - 0.3) / 0.4, 0, 1) * 8) / 8
		local v30 = v28 * 100 + v29

		if v30 ~= v26 then
			v26 = v30
			render(v28, v29)
			imageLabel.ImageTransparency = imageTransparency
		end

		return false
	end)

	return true
end

function UltArt.reaperSkull(object, p, p2: number, p3: number)
	local v6 = object:fx()
	local view = object.matchView.view
	local unit = v6.sprites.unit
	local _, v7 = view:getVisibleSize()
	local scale = math.max(1, (math.floor(v7 / unit / 180 + 0.5)))
	object:later(p, p2, function()
		local v8 = track(p, v6:play("fx_ult_reaper_skull", view.cameraX, view.cameraY, {
			loop = true,
			scale = scale,
			z = 5250,
			see = 1,
			always = true
		}))

		if not v8 then
			return
		end

		local serial = v8.serial
		local clock = object.clock
		object:step(p, function(): boolean
			if v8.serial ~= serial or v8.released then
				return true
			end

			local v9 = object.clock - clock

			if v9 >= 0.85 then
				v6:stop(v8)
				return true
			end

			local v10

			if v9 < 0.08 then
				v10 = v9 / 0.08
			else
				v10 = v9 < 0.5 and 1 or 1 - (v9 - 0.5) / 0.35
			end

			local v11 = 1 - (1 - p3) * math.round(math.clamp(v10, 0, 1) * 10) / 10
			v8.see = v11
			v8.slot.label.ImageTransparency = v11
			v6:move(v8, view.cameraX, view.cameraY)
			return false
		end)
	end)
end

local function bulwarkForm(i: number): string -- 1 equivalent call inferred from this helper
	if i % 4 == 0 then
		return "side"
	end

	return if i % 2 == 1 then "diag" else "long"
end

local function barrelFrame(p: number, flag: boolean) -- 2 equivalent calls inferred from this helper
	return math.round(p / 0.39269908169872414) % 16 * 2 + (flag and 2 or 1)
end

function UltArt.ironBulwark(object, p, data)
	local sprites = object:fx().sprites
	local unit = sprites.unit
	local layer = object:layer("Players")
	local structures = object.matchView.structures
	local v6 = data.shape.radius + data.wallHalf
	local def = { range = data.flameRange, coneAngle = data.flameCone }
	local v7 = LowEnd.pick(24, 16, 10)
	local bulwarkSegs = {}

	for i = 0, 7 do
		local v8 = bulwarkForm(i) -- inferred equivalent call
		local v9 = i % 2 == 1 and "flame" or "mg"
		local wall = sprites:get(`fx_ult_bulwark_{v9}_{v8}`)
		local gun = sprites:get(`fx_ult_bulwark_gun_{v9}`)

		if not (wall and gun) then
			continue
		end

		local aim = i * 3.141592653589793 / 4
		local frame = wall.frames[1]
		local v10 = frame[3]
		local v11 = frame[4]
		local v12 = wall.anchor[1]
		local v13 = wall.anchor[2]
		local mount = wall.points and wall.points.mount or { v12, 0 }
		local holder = sprites:holder(layer, 1)
		object:track(p, holder)
		local frame2 = Instance.new("Frame")
		frame2.BackgroundTransparency = 1
		frame2.ClipsDescendants = true
		frame2.AnchorPoint = Vector2.new(0, 1)
		frame2.Position = UDim2.fromOffset(-v12, v11 - v13)
		frame2.Size = UDim2.fromOffset(v10, 0)
		frame2.Parent = holder
		local slot = Sprites.slot(frame2, 1)
		sprites:apply(slot, wall, 1, false, 1, v12, v13)
		slot.label.ImageTransparency = data.see
		local slot2 = Sprites.slot(holder, 2)
		slot2.label.ImageTransparency = 1
		local v14 = {
			k = i,
			a = aim,
			mg = v9 == "mg",
			side = v8 == "side",
			holder = holder,
			clip = frame2,
			wall = wall,
			gun = gun,
			barrel = slot2,
			mountX = mount[1] - v12,
			mountY = mount[2] - v13,
			h = v11,
			aim = aim,
			kickAt = -1e999,
			groundX = data.cx + math.cos(aim) * v6,
			groundY = data.cy + math.sin(aim) * v6
		}

		if not v14.mg and structures then
			v14.jet = {
				jet = structures:createJet(def),
				x = v14.groundX,
				y = v14.groundY,
				def = def
			}
			v14.jet.jet.root.ZIndex = 920000
			object:track(p, v14.jet.jet.root)
		end

		table.insert(bulwarkSegs, v14)
	end

	p.bulwarkSegs = bulwarkSegs

	local function muzzleOf(data2, p2: number, p3: number)
		local v8 = data2.gun.points and data2.gun.points.muzzle and data2.gun.points.muzzle[p2]
		local v9 = data2.gun.anchor[1]
		local v10 = data2.gun.anchor[2]

		if v8 then
			v9 = v8[1]
			v10 = v8[2]
		end

		return
			data2.footX + (data2.mountX + v9 - data2.gun.anchor[1]) * unit,
			data2.footY + (data2.mountY + p3 + v10 - data2.gun.anchor[2]) * unit
	end

	p.bulwarkMuzzle = muzzleOf
	local v8 = data.stop + 0.12
	object:step(p, function(p2, p3): boolean
		if data.life <= p3 then
			return true
		end

		if p3 < data.start then
			return false
		end

		local bulwarkRadius = Ultimates.bulwarkRadius(data.shape, p3 - data.start)
		local v9 = math.clamp((p3 - data.start) / 0.12, 0, 1) * (1 - math.clamp((p3 - data.endAt) / 0.4, 0, 1))
		local v10 = p3 < data.stop and math.floor(p3 * 40) % 2 == 1 and 1 or 0
		local v11

		if data.stop + 0.12 <= p3 then
			v11 = p3 < data.endAt
		else
			v11 = false
		end

		for _, v12 in bulwarkSegs do
			local footX = data.cx + math.cos(v12.a) * bulwarkRadius
			local footY = data.cy + math.sin(v12.a) * bulwarkRadius + (not v12.side and 0 or 21 * unit)
			v12.footX = footX
			v12.footY = footY
			v12.holder.Position = UDim2.fromScale(sprites:snap(footX) + v10 * unit, sprites:snap(footY))
			v12.holder.ZIndex = Shapes.depth(footY)
			local vis = math.round(v12.h * v9)

			if vis ~= v12.vis then
				v12.vis = vis
				v12.clip.Size = UDim2.fromOffset(v12.clip.Size.X.Offset, vis)
			end

			local v13 = v12.h - vis
			local v14 = v9 >= 0.85
			local v15 = if v12.mg then v12.aim else v12.a
			local v16 = barrelFrame(v15, v12.mg and object.clock - v12.kickAt < 0.05) -- inferred equivalent call
			sprites:apply(v12.barrel, v12.gun, v16, false, 1, v12.mountX, v12.mountY + v13)
			local imageTransparency = not v14 and 1 or data.see

			if v12.barrel.label.ImageTransparency ~= imageTransparency then
				v12.barrel.label.ImageTransparency = imageTransparency
			end

			if not v12.jet then
				continue
			end

			local v17, v18 = muzzleOf(v12, v16, v13)
			local jet = v12.jet
			local jet2 = v12.jet
			jet.x = v17
			jet2.y = v18
			structures:updateJet(v12.jet, v11, math.deg(v12.a), 0, 0, object.clock, p2, v7, not LowEnd.low())
		end

		if v11 and v8 <= p3 then
			v8 = p3 + 1
			local v12 = object.matchView:volumeAt(data.cx, data.cy) * 0.6

			if Sounds.has("FlameJet") then
				Sounds.play("FlameJet", v12)
			end
		end

		return false
	end)
end

function UltArt.bulwarkShot(p, p2: number, p3: number, aim: number)
	for _, run in p.runs do
		local bulwarkSegs = run.bulwarkSegs

		if not bulwarkSegs or run.ended then
			continue
		end

		for _, bulwarkSeg in bulwarkSegs do
			if not (bulwarkSeg.mg and bulwarkSeg.footX) then
				continue
			end

			local v6 = bulwarkSeg.groundX - p2
			local v7 = bulwarkSeg.groundY - 26 - p3

			if v6 * v6 + v7 * v7 < 100 then
				bulwarkSeg.aim = aim
				bulwarkSeg.kickAt = p.clock
				local v8 = barrelFrame(aim, true) -- inferred equivalent call
				return run.bulwarkMuzzle(bulwarkSeg, v8, bulwarkSeg.h - (bulwarkSeg.vis or bulwarkSeg.h))
			end
		end
	end

	return nil, nil
end

local v6 = { 0.7, 1.3 }

function UltArt.stompCrack(object, p, p2: number, p3: number, see: number)
	local v7 = object:fx()
	local v8 = track(p, v7:play("fx_ult_stomp_crack", p2, p3, {
		first = 1,
		count = 1,
		loop = true,
		layer = "Marks",
		z = 31,
		see = see,
		always = true
	}))

	if not v8 then
		return
	end

	local serial = v8.serial
	local clock = object.clock
	object:step(p, function(): boolean
		if v8.serial ~= serial or v8.released then
			return true
		end

		local v9 = object.clock - clock

		if v9 >= 2 then
			v7:stop(v8)
			return true
		end

		local first = v9 < v6[1] and 1 or v9 < v6[2] and 2 or 3

		if v8.first ~= first then
			v8.first = first
		end

		local v10 = math.clamp((v9 - 1.7) / 0.3, 0, 1)
		local v11 = see + (1 - see) * math.round(v10 * 10) / 10

		if v8.see ~= v11 then
			v8.see = v11
			v8.slot.label.ImageTransparency = v11
		end

		return false
	end)
end

function UltArt.stompRocks(object, p, p2: number, p3: number, see: number)
	local v7 = object:fx()
	local unit = v7.sprites.unit
	local v8 = LowEnd.pick(26, 14, 6)
	local random = Random.new(p.id or 55)
	local v9 = {}

	for i = 0, v8 - 1 do
		local v10 = i / v8 * 6.283185307179586 + random:NextNumber() * 0.25
		local v11 = i % 5 == 0 and "l" or i % 2 == 1 and "m" or "s"
		local number = random:NextNumber(70, 180)
		local v12 = {
			vx = math.cos(v10) * number,
			vy = math.sin(v10) * number * 0.55,
			vz = random:NextNumber(90, 180)
		}

		local entry = track(
			p,
			v7:play(`fx_ult_stomp_rock_{v11}`, p2, p3, {
				loop = true,
				fps = 16,
				see = see,
				always = true
			})
		)

		if not entry then
			continue
		end

		local serial = entry.serial
		v12.entry = entry
		v12.serial = serial
		table.insert(v9, v12)
	end

	if #v9 == 0 then
		return
	end

	local clock = object.clock
	object:step(p, function()
		local v10 = object.clock - clock
		local v11 = v10 >= 0.9
		local v12 = math.clamp((v10 - 0.7) / 0.2, 0, 1)
		local v13 = see + (1 - see) * math.round(v12 * 10) / 10

		for _, v14 in v9 do
			local entry = v14.entry

			if entry.serial ~= v14.serial or entry.released then
				continue
			end

			local v15 = 2 * v14.vz / 520
			local v16 = v14.vz * v10 - 520 * v10 * v10 / 2

			if v15 < v10 then
				local v17 = v10 - v15
				v16 = math.max(0, v14.vz * 0.3 * v17 - 520 * v17 * v17 / 2)
			end

			if v11 or v16 <= 0.5 and v15 + 0.3 < v10 then
				v7:stop(entry)
				v14.entry = { serial = -1 }
			else
				v7:move(entry, p2 + v14.vx * v10 * unit, p3 + (v14.vy * v10 - v16) * unit)

				if entry.see ~= v13 then
					entry.see = v13
					entry.slot.label.ImageTransparency = v13
				end
			end
		end

		return v11
	end)
end

local v7 = { 24, 68 }

local color4 = Color3.fromRGB(16, 14, 24)

local color5 = Color3.fromRGB(255, 196, 172)
local color6 = Color3.fromRGB(255, 120, 96)

local color7 = Color3.new(1, 1, 1)

local function sentryHeadFrame(aim: number, p: number) -- 2 equivalent calls inferred from this helper
	return math.round(aim / 0.39269908169872414) % 16 * 2 + p + 1
end

function UltArt.sentry(object, p, p2: number, p3: number, p4: number, p5: number, imageTransparency: number): boolean
	local v8 = object:fx()
	local sprites = v8.sprites
	local unit = sprites.unit
	local fxUltSentryBase = sprites:get("fx_ult_sentry_base")
	local fxUltSentryHead = sprites:get("fx_ult_sentry_head")

	if not (fxUltSentryBase and fxUltSentryHead) then
		return false
	end

	local holder = sprites:holder(object:layer("Players"), 1)
	object:track(p, holder)
	holder.ZIndex = Shapes.depth(p3)
	holder.Position = UDim2.fromScale(p2, p3 - 100000)
	local slot = Sprites.slot(holder, 1)
	sprites:apply(slot, fxUltSentryBase, 1, false, 1, 0, 0)
	slot.label.ImageTransparency = imageTransparency
	local head = fxUltSentryBase.points and fxUltSentryBase.points.head or { fxUltSentryBase.anchor[1], 0 }
	local headX = head[1] - fxUltSentryBase.anchor[1]
	local headY = head[2] - fxUltSentryBase.anchor[2]
	local slot2 = Sprites.slot(holder, 2)
	slot2.label.ImageTransparency = imageTransparency
	local sentry = {
		x = p2,
		y = p3,
		aim = 0,
		shotAt = -1e999,
		muzzle = 0,
		headX = headX,
		headY = headY,
		head = fxUltSentryHead
	}
	p.sentry = sentry
	local v9 = { fxUltSentryHead, sprites:get("fx_ult_sentry_head_hot"), sprites:get("fx_ult_sentry_head_hotter") }
	local layer = object:layer("Marks")
	local v10 = nil
	local v11 = 0
	local v12 = false
	local v13 = 0
	object:step(p, function(_, p6): boolean
		if p5 <= p6 then
			return true
		end

		if p6 < p4 then
			local v14 = math.min(4, math.floor(p6 / math.max(0.05, p4) * 4) + 1)

			if v14 ~= v11 then
				v11 = v14

				if v10 then
					v10:Destroy()
				end

				local v15 = (v14 - 1) / 3
				local v16 = math.round(v7[1] + (v7[2] - v7[1]) * v15)
				local v17 = math.max(2, (math.round(v16 * 0.45)))
				local v18 = 1 - (v15 * 80 + 80) / 255 * (1 - imageTransparency)
				v10 = PixelUi.ellipse(layer, v16, v17, color4, color4, unit, 30, v18, v18)
				v10.AnchorPoint = Vector2.new(0.5, 0.5)
				v10.Position = UDim2.fromScale(sprites:snap(p2), sprites:snap(p3))
				object:track(p, v10)
			end

			if p4 - 0.15 <= p6 then
				local v15 = (p4 - p6) / 0.15 * 180
				holder.Position = UDim2.fromScale(sprites:snap(p2), sprites:snap(p3 - v15 * unit))
			end
		elseif not v12 then
			v12 = true
			holder.Position = UDim2.fromScale(sprites:snap(p2), sprites:snap(p3))

			if v10 then
				v10:Destroy()
				v10 = nil
			end

			v8:play("fx_kraken_slam_dust", p2, p3 + 2 * unit, { z = 33, see = imageTransparency })
		end

		local v14 = object.clock - sentry.shotAt < 0.15

		if not v14 and v13 <= p6 then
			v13 = p6 + 0.1
			local v15 = p3 - 46
			local v16 = 250000
			local v17 = nil

			for _, view in object.matchView.enemies.views do
				local v18 = view.x - p2
				local v19 = view.y - v15
				local v20 = v18 * v18 + v19 * v19

				if not (v20 < v16) then
					continue
				end

				v17 = view
				v16 = v20
			end

			if v17 then
				sentry.aim = math.atan2(v17.y - v15, v17.x - p2)
			end
		end

		local v15 = not v14 and 0 or math.floor(object.clock * 30) % 2
		local v16 = sentryHeadFrame(sentry.aim, v15) -- inferred equivalent call
		local v17, v18

		if object.clock - sentry.shotAt < 0.05 then
			v17 = -math.round((math.cos(sentry.aim)))
			v18 = -math.round((math.sin(sentry.aim)))
		else
			v17 = 0
			v18 = 0
		end

		local v19 = 1
		local v20 = p5 - 2 <= p6

		if v9[2] and v9[3] then
			if v20 then
				v19 = math.floor(object.clock * 6) % 2 == 0 and 3 or 2
			else
				v19 = sentry.firstShot and object.clock - sentry.firstShot >= 1.2 and 2 or v19
			end
		end

		local v21 = v19 * 1000 + v16 * 9 + (v17 + 1) * 3 + (v18 + 1)

		if v21 ~= sentry.key then
			sentry.key = v21
			sprites:apply(slot2, v9[v19], v16, false, 1, headX + v17, headY + v18)
		end

		local v22 = object.clock - (sentry.heatClock or object.clock)
		sentry.heatClock = object.clock
		sentry.heat = math.clamp((sentry.heat or 0) + (v14 and 0.15 or -0.075) * v22, 0, 1)
		local imageColor = color7

		if not v9[2] then
			imageColor = color7:Lerp(color5, math.floor(sentry.heat * 4) / 4)

			if v20 and math.floor(object.clock * 6) % 2 == 0 then
				imageColor = color6
			end
		end

		if slot2.label.ImageColor3 ~= imageColor then
			slot2.label.ImageColor3 = imageColor
		end

		return false
	end)

	sprites:apply(slot2, fxUltSentryHead, 1, false, 1, headX, headY)
	sentry.key = 1004
	return true
end

function UltArt.sentryParts(object, p: number, p2: number, see: number): boolean
	local v8 = object:fx()
	local fxUltSentryPart = v8 and v8.sprites:get("fx_ult_sentry_part")

	if not fxUltSentryPart then
		return false
	end

	local unit = v8.sprites.unit
	local v9 = LowEnd.pick(8, 6, 4)
	local v10 = #fxUltSentryPart.frames
	local v11 = {}

	for i = 0, v9 - 1 do
		local v12 = i / v9 * 6.283185307179586 + math.random() * 0.5
		local v13 = 60 + math.random() * 90
		local entry = v8:play("fx_ult_sentry_part", p, p2, {
			first = i % v10 + 1,
			count = 1,
			loop = true,
			z = 34,
			see = see,
			always = true
		})

		if entry then
			table.insert(v11, {
				entry = entry,
				serial = entry.serial,
				vx = math.cos(v12) * v13,
				vy = math.sin(v12) * v13 * 0.55,
				vz = 110 + math.random() * 90,
				spin = i % 2 == 0 and 90 or -90
			})
		end
	end

	if #v11 == 0 then
		return false
	end

	local function stopParts()
		for _, v12 in v11 do
			local entry = v12.entry

			if entry.serial ~= v12.serial or entry.released then
				continue
			end

			entry.slot.label.Rotation = 0
			v8:stop(entry)
		end
	end
	local clock = object.clock
	object:linger(function()
		local v12 = object.clock - clock
		local v13 = v12 >= 1.1
		local v14 = math.clamp((v12 - 0.8500000000000001) / 0.25, 0, 1)
		local v15 = see + (1 - see) * math.round(v14 * 10) / 10

		for _, v16 in v11 do
			local entry = v16.entry

			if entry.serial ~= v16.serial or entry.released then
				continue
			end

			local label = entry.slot.label
			local v17 = 2 * v16.vz / 520
			local v18 = 20 + v16.vz * v12 - 520 * v12 * v12 / 2
			local flag

			if v18 <= 0 and v12 > 0.1 then
				local v19 = v12 - (v17 + 0.2)
				v18 = not (v19 > 0) and 0 or math.max(0, v16.vz * 0.25 * v19 - 520 * v19 * v19 / 2)
				flag = v19 > 0.25
			else
				flag = false
			end

			if v13 then
				label.Rotation = 0
				v8:stop(entry)
				v16.entry = { serial = -1 }
			else
				v8:move(entry, p + v16.vx * v12 * unit, p2 + (v16.vy * v12 - math.max(0, v18)) * unit)
				local rotation

				if flag then
					rotation = label.Rotation
				else
					rotation = math.floor(v12 / 0.07) * v16.spin % 360
				end

				if label.Rotation ~= rotation then
					label.Rotation = rotation
				end

				if entry.see ~= v15 then
					entry.see = v15
					label.ImageTransparency = v15
				end
			end
		end

		return v13
	end, stopParts)

	return true
end

function UltArt.sentryShot(object, p: number, p2: number, aim: number)
	local v8 = object:fx()

	for _, run in object.runs do
		local sentrySpot = run.sentrySpot

		if
			sentrySpot
			and not run.sentry
			and not run.ended
			and math.abs(sentrySpot[2] - 46 - p2) < 10
			and math.abs(math.abs(p - sentrySpot[1]) - 22) < 10
		then
			return p, p2, true
		end
	end

	if not v8 then
		return nil, nil, nil
	end

	local unit = v8.sprites.unit

	for _, run in object.runs do
		local sentry = run.sentry

		if
			sentry
			and not run.ended
			and math.abs(sentry.y - 46 - p2) < 10
			and math.abs(math.abs(p - sentry.x) - 22) < 10
		then
			sentry.aim = aim
			sentry.shotAt = object.clock
			sentry.firstShot = sentry.firstShot or object.clock
			sentry.muzzle = 1 - sentry.muzzle
			local v9 = sentryHeadFrame(aim, math.floor(object.clock * 30) % 2) -- inferred equivalent call
			local points = sentry.head.points
			local v10 = points and points[sentry.muzzle == 0 and "muzzleA" or "muzzleB"]
			local v11 = v10 and v10[v9] or sentry.head.anchor
			return
				sentry.x + (sentry.headX + v11[1] - sentry.head.anchor[1]) * unit,
				sentry.y + (sentry.headY + v11[2] - sentry.head.anchor[2]) * unit,
				true
		end
	end

	return nil, nil, nil
end

return UltArt