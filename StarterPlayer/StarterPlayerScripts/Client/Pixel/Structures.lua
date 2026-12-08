local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Snapshot = require(ReplicatedStorage.Shared.Snapshot)
local Glow = require(script.Parent.Glow)
local Sprites = require(script.Parent.Sprites)
local SheetWarm = require(script.Parent.SheetWarm)
local CharacterBake = require(script.Parent.CharacterBake)

local StructureLook = Snapshot.StructureLook
local Gold = Snapshot.StructureFlag.Gold
local Hot = Snapshot.StructureFlag.Hot
local Spinning = Snapshot.StructureFlag.Spinning
local Armed = Snapshot.StructureFlag.Armed

local color = Color3.fromRGB(255, 255, 255)

local color2 = Color3.fromRGB(40, 54, 40)

local v = {
	Tesla = { 22, Color3.fromRGB(140, 210, 255) },
	Medic = { 16, Color3.fromRGB(110, 255, 150) },
	Cryo = { 24, Color3.fromRGB(150, 230, 255) }
}

local color3 = Color3.fromRGB(150, 255, 110)
local object = setmetatable({}, {
	__newindex = function() end
})

local v2 = {
	struct_Wall_wood = { height = 1 },
	struct_Wall_steel = { height = 1.2 },
	struct_Turret_base = { rows = 8, height = 1 },
	struct_Flame_base = { rows = 8, height = 1 },
	struct_Tesla = { rows = 8, inset = 1, height = 1.6 },
	struct_Medic = { rows = 7, inset = 1, height = 1.4 },
	struct_Vent = { rows = 5, inset = 1, height = 1.4 },
	struct_Cryo_base = { rows = 7, inset = 1, height = 1.6 },
	struct_Bunker = { top = 0.15, height = 2 },
	struct_LaserTurret = { rows = 5, inset = 2, height = 1 }
}

local Structures = {}
Structures.__index = Structures

function Structures.new(sprites)
	return (setmetatable({ sprites = sprites }, Structures))
end

local function anchorOf(p) -- 10 equivalent calls inferred from this helper
	return math.round(p.anchor[1]), (math.round(p.anchor[2]))
end

function Structures:shadow(parent, state, p: string, p2: number)
	local v3 = v2[p]
	local v4 = self.sprites:get(p)

	if not (parent and v3 and v4) then
		return nil, nil
	end

	local unit = self.sprites.unit
	local v5 = v4.frames[1][3]
	local v6 = v4.frames[1][4]
	local v7, v8 = anchorOf(v4) -- inferred equivalent call
	local inset = v3.inset or 0
	local rows = v3.rows or v6 - math.round(v6 * (v3.top or 0))
	local v9 = math.max(1, (math.round((2 + 3 * v3.height) / unit)))
	local v10 = math.max(1, (math.round((1 + 2 * v3.height) / unit)))
	local v11 = {
		-v7 + inset + v9,
		p2 - v8 + v6 - rows + v10,
		v5 - inset * 2,
		rows
	}
	local frame = Instance.new("Frame")
	frame.Position = UDim2.fromScale(state.pixelX + v11[1] * unit, state.pixelY + v11[2] * unit)
	frame.Size = UDim2.fromScale(v11[3] * unit, v11[4] * unit)
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	frame.BackgroundTransparency = 0.6799999999999999
	frame.BorderSizePixel = 0
	frame.Parent = parent
	state.groundShadow = frame
	return frame, v11
end

function Structures:body(p, p2, p3, p4: string, p5: number, value: number?)
	local sprites = self.sprites
	local holder = sprites:holder(p, value or 2)
	local slot = Sprites.slot(holder, 1)
	sprites:apply(slot, sprites:get(p4), 1, false, 1, 0, p5)
	self:shadow(p3, p2, p4, p5)
	return slot, holder
end

function Structures:wall(p)
	local v3 = p.look == "steel" and "struct_Wall_steel" or "struct_Wall_wood"
	local sprites = self.sprites

	if not sprites:get(v3) then
		return nil
	end

	local mastery = p.mastery

	local structWallSteelFortress = mastery and mastery.fortressPlate and sprites:get("struct_Wall_steel_fortress")
	local v4 = structWallSteelFortress and "struct_Wall_steel_fortress" or v3
	return function(p2, p3, p4, p5)
		local v5 = sprites:px(p3.size / 2)
		local body, v6 = self:body(p2, p4, p5, v4, v5)

		if not mastery then
			return
		end

		local v7 = mastery.thorns and (mastery.thorns.share >= 0.5 and "struct_Wall_thorns" or "struct_Wall_spikes")
			or nil

		local v8 = mastery.shockWall and not structWallSteelFortress and "struct_Wall_steel_shock" or nil
		local v9 = mastery.lightningRod and "struct_Wall_steel_rod" or nil
		local slots = {}

		for _, v10 in {
			mastery.iron and "struct_Wall_plates" or nil,
			v7,
			v8,
			v9
		} do
			local v11 = sprites:get(v10)

			if not v11 then
				continue
			end

			local slot = Sprites.slot(v6, #slots + 2)
			sprites:apply(slot, v11, 1, false, 1, 0, v5)
			table.insert(slots, slot)
		end

		if structWallSteelFortress then
			function p4.onHurt()
				sprites:apply(body, structWallSteelFortress, 2, false, 1, 0, v5)
				task.delay(0.1, function()
					if body.label.Parent then
						sprites:apply(body, structWallSteelFortress, 1, false, 1, 0, v5)
					end
				end)
			end
		end

		local v10 = sprites:get(v4)
		local structWallWoodGold = sprites:get("struct_Wall_wood_gold")
		local v11 = false
		function p4.setFlags(p6: number)
			local v12

			if structWallWoodGold == nil then
				v12 = false
			else
				v12 = bit32.band(p6, Gold) ~= 0
			end

			if v12 ~= v11 then
				v11 = v12
				local v13 = if v12 then structWallWoodGold else v10
				sprites:apply(body, v13, 1, false, 1, 0, v5)
			end
		end

		local v12 = {}
		function p4.setSeams(flag: boolean, flag2: boolean, flag3: boolean)
			local v13 = sprites:px(p3.size / 2)

			for k, visible in { flag, flag2, flag3 } do
				local v14 = v12[k]

				if visible and not v14 then
					local v15 = sprites:get(k == 3 and "struct_Wall_seam_h" or "struct_Wall_seam_v")

					if v15 then
						v14 = Sprites.slot(v6, 7 + k)
						v12[k] = v14

						if k == 3 then
							sprites:apply(v14, v15, 1, false, 1, 0, v5 - 20)
						else
							local v16

							if k == 1 then
								v16 = -v13
							else
								v16 = v13
							end

							sprites:apply(v14, v15, 1, false, 1, v16, v5 - 10)
						end
					end
				end

				if v14 then
					v14.label.Visible = visible
				end
			end
		end
		local structWallRebuild = sprites:get("struct_Wall_rebuild")
		function p4.setLook(p6: number, p7: number?)
			if
				not structWallRebuild
				or bit32.band(p6, StructureLook.Rebuilt) == 0
				or p7 and bit32.band(p7, StructureLook.Rebuilt) ~= 0
			then
				return
			end

			local slot = Sprites.slot(v6, 9)
			task.spawn(function()
				for i = 1, #structWallRebuild.frames do
					if not slot.label.Parent then
						return
					end

					sprites:apply(slot, structWallRebuild, i, false, 1, 0, v5)
					task.wait(0.1)
				end

				slot.label.Visible = false
			end)
		end
	end
end

function Structures:plate(data)
	local formatted = `struct_{data.kind}`
	local v3 = self.sprites:get(formatted)

	if not v3 then
		return nil
	end

	local sprites = self.sprites
	local mastery = data.mastery
	return function(p, _, p2, _)
		local v4 = v3
		math.round(v4.anchor[1])
		local v5 = math.round(v4.anchor[2]) - math.floor(v3.frames[1][4] / 2)
		local body = self:body(p, p2, nil, formatted, v5)
		p2.blinkRate = Sprites.fps(v3, nil, 3)

		local v6 = v3
		local v7 = v5
		local structMineHidden = mastery and mastery.camo and sprites:get("struct_Mine_hidden") or nil
		local function use(p3) -- 3 equivalent calls inferred from this helper
			v6 = p3
			math.round(p3.anchor[1])
			v7 = math.round(p3.anchor[2]) - math.floor(p3.frames[1][4] / 2)
		end

		if mastery and mastery.doubleBlast and sprites:get("struct_Mine_double") then
			use(sprites:get("struct_Mine_double")) -- inferred equivalent call
		end

		local structTrapArmed

		if data.kind == "Trap" and mastery and mastery.shockToss then
			structTrapArmed = sprites:get("struct_Trap_armed")
		else
			structTrapArmed = nil
		end

		local fxTripLine

		if data.kind == "Trap" and mastery and mastery.tripLine then
			fxTripLine = sprites:get("fx_trip_line")
		end

		if fxTripLine then
			local holder = sprites:holder(p, 1)
			local v8 = sprites:px(data.triggerRadius)

			for i = 1, 8 do
				local v9 = (i - 0.5) / 8 * 3.141592653589793 * 2
				local slot = Sprites.slot(holder, 1)
				slot.label.ImageTransparency = 0.35
				sprites:apply(
					slot,
					fxTripLine,
					1,
					false,
					1,
					math.round(math.cos(v9) * v8) - 4,
					(math.round(math.sin(v9) * v8 * 0.6))
				)
			end
		end

		local v8 = false
		function p2.setLook(p3: number)
			local structMineMega = sprites:get("struct_Mine_mega")
			local structMineSmall = sprites:get("struct_Mine_small")

			if bit32.band(p3, StructureLook.Mega) == 0 or not structMineMega then
				if bit32.band(p3, StructureLook.Small) ~= 0 and structMineSmall then
					use(structMineSmall) -- inferred equivalent call
				end
			else
				v8 = true
				use(structMineMega) -- inferred equivalent call
			end

			sprites:apply(body, v6, 1, false, 1, 0, v7)
		end
		function p2.setLight(flag: boolean)
			local v9 = bit32.band(p2.flags or 0, Armed) ~= 0
			local v10

			if structMineHidden and v9 and not v8 then
				v10 = structMineHidden
			elseif structTrapArmed and v9 then
				v10 = structTrapArmed
			else
				v10 = v6
			end

			math.round(v10.anchor[1])
			sprites:apply(
				body,
				v10,
				flag and 2 or 1,
				false,
				1,
				0,
				math.round(v10.anchor[2]) - math.floor(v10.frames[1][4] / 2)
			)
		end
	end
end

function Structures:turret(p)
	local kind = p.kind
	local formatted = `struct_{kind}_base`
	local formatted2 = `struct_{kind}_head`
	local sprites = self.sprites
	local v3 = sprites:get(formatted2)

	if v3 and sprites:get(formatted) then
		local mastery = p.mastery
		return function(p2, p3, state, p4)
			local unit = sprites.unit
			local v4 = sprites:px(p3.radius * 0.9)
			local body = self:body(p2, state, p4, formatted, v4)
			local slot = Sprites.slot(sprites:holder(p2, 4), 1)
			local v5 = -sprites:px(4)

			local v6 = v3
			local v7 = formatted2

			if mastery and kind == "Turret" then
				if mastery.spinUp then
					v7 = `{formatted2}_rotary`
				elseif mastery.twin then
					v7 = `{formatted2}_twin`
				else
					v7 = formatted2
				end

				v6 = sprites:get(v7) or v3

				if not sprites:get(v7) then
					v7 = formatted2
				end
			elseif mastery and kind == "Flame" then
				if mastery.dragonTurret then
					v7 = `{formatted2}_dragon`
				elseif mastery.inferno then
					v7 = `{formatted2}_inferno`
				else
					v7 = formatted2
				end

				v6 = sprites:get(v7) or v3

				if not sprites:get(v7) then
					v7 = formatted2
				end
			end

			local v8 = v6
			local v9, v10 = anchorOf(v6) -- inferred equivalent call
			local directions = v6.directions or #v6.frames
			local framesPerDirection = v6.framesPerDirection or 1
			local muzzle = v6.points and v6.points.muzzle
			local v11 = v6.points
				and v6.points.muzzleA
				and v6.points.muzzleB
				and { v6.points.muzzleA, v6.points.muzzleB }
			local v12 = 1
			local v13 = 1
			local v14 = 0
			local v15 = 1
			local function paint()
				local v16, v17

				if v14 > 0 then
					local v18 = (v13 - 1) / directions * 3.141592653589793 * 2
					v16 = -math.round(math.cos(v18) * v14)
					v17 = -math.round(math.sin(v18) * v14)
				else
					v16 = 0
					v17 = 0
				end

				sprites:apply(slot, v8, (v13 - 1) * framesPerDirection + v15, false, 1, v16, v5 + v17)
			end

			local function muzzleOf(p5: number, flag: boolean?) -- 2 equivalent calls inferred from this helper
				local v16 = muzzle

				if flag and v11 then
					v16 = v11[v12]
					v12 = 3 - v12
				end

				local v17 = v16 and v16[p5]

				if v17 then
					return v17[1] - v9, v17[2] - v10
				end

				local v18 = (p5 - 1) / directions * 3.141592653589793 * 2
				return math.cos(v18) * v9, math.sin(v18) * v9
			end

			if mastery and kind == "Turret" then
				local v16 = { gold = sprites:get(`{v7}_gold`), hot = sprites:get(`{v7}_hot`) }

				local v17 = sprites:get(formatted)
				local structTurretBaseGold = sprites:get("struct_Turret_base_gold")
				local v18 = false
				local v19 = -1
				function state.setFlags(p5: number)
					if p5 == v19 then
						return
					end

					v19 = p5
					local v20 = bit32.band(p5, Gold) ~= 0
					local v21

					if v20 and v16.gold then
						v21 = v16.gold
					elseif bit32.band(p5, Hot) == 0 or not v16.hot then
						v21 = v6
					else
						v21 = v16.hot
					end

					v8 = v21
					local v22
					v22 = v20 and structTurretBaseGold or v17
					sprites:apply(body, v22, 1, false, 1, 0, v4)
					v18 = bit32.band(p5, Spinning) ~= 0

					if not v18 then
						v15 = 1
					end

					paint()
				end

				if framesPerDirection > 1 then
					function state.tick(p5: number)
						local v20 = not v18 and 1 or math.floor(p5 * 18) % framesPerDirection + 1

						if v20 ~= v15 then
							v15 = v20
							paint()
						end
					end
				end

				local structTurretSwivel = mastery.swivel and sprites:get("struct_Turret_swivel")

				if structTurretSwivel then
					sprites:apply(Sprites.slot(sprites:holder(p2, 3), 1), structTurretSwivel, 1, false, 1, 0, v4)
				end

				local structTurretDeck = mastery.watchtower and sprites:get("struct_Turret_deck")
				local v20

				if structTurretDeck then
					v20 = Sprites.slot(sprites:holder(p2, 1), 1)
				else
					v20 = nil
				end

				if v20 then
					sprites:apply(v20, structTurretDeck, 1, false, 1, 0, v4)
					v20.label.Visible = false
				end

				local fxStar = mastery.veteran and sprites:get("fx_star")
				local slots = {}
				local v21 = v5 - v10 - 3

				if fxStar then
					local holder = sprites:holder(p2, 6)

					for i = 1, StructureLook.StarMax do
						local slot2 = Sprites.slot(holder, 1)
						sprites:apply(slot2, fxStar, 1, false, 1, 0, v21)
						slot2.label.Visible = false
						slots[i] = slot2
					end
				end

				local v22 = 0
				function state.setLook(p5: number)
					if v20 then
						v20.label.Visible = bit32.band(p5, StructureLook.Watchtower) ~= 0
					end

					local v23 = math.min(#slots, p5 // StructureLook.StarUnit)

					if v23 == v22 then
						return
					end

					v22 = v23

					for k, v24 in slots do
						if k <= v23 then
							sprites:apply(v24, fxStar, 1, false, 1, math.round((k - (v23 + 1) / 2) * 5), v21)
						end

						v24.label.Visible = k <= v23
					end
				end
			end

			local function face(p5: number) -- 1 equivalent call inferred from this helper
				v13 = p5
				paint()

				if kind == "Flame" then
					local v16, v17 = muzzleOf(p5, false) -- inferred equivalent call
					state.jetDegrees = math.deg((math.atan2(v17, v16)))
					state.nozzle = math.sqrt(v16 * v16 + v17 * v17) * unit
				end
			end
			local headY = v5 * unit
			state.headX = 0
			state.headY = headY
			state.head = setmetatable({}, {
				__newindex = function(_, p5, p6)
					if p5 == "Rotation" then
						face(math.round(p6 / 360 * directions) % directions + 1) -- inferred equivalent call
					end
				end
			})

			state.barrel = setmetatable({}, {
				__newindex = function(_, p5, p6)
					if p5 == "Position" then
						local v16 = math.round(-p6.X.Offset / unit)

						if v16 ~= v14 then
							v14 = v16
							paint()
						end
					end
				end
			})

			state.pilot = object
			function state.muzzleAt(p5: number)
				local v16, v17 = muzzleOf(math.round(p5 / 6.283185307179586 * directions) % directions + 1, true) -- inferred equivalent call
				return state.pixelX + v16 * unit, state.pixelY + (v5 + v17) * unit
			end

			v13 = 1
			paint()

			if kind == "Flame" then
				local v16 = muzzle and muzzle[1]
				local v17, v18

				if v16 then
					v17 = v16[1] - v9
					v18 = v16[2] - v10
				else
					local v19 = 0 / directions * 3.141592653589793 * 2
					v17 = math.cos(v19) * v9
					v18 = math.sin(v19) * v9
				end

				state.jetDegrees = math.deg((math.atan2(v18, v17)))
				state.nozzle = math.sqrt(v17 * v17 + v18 * v18) * unit
			end
		end
	end

	return nil
end

function Structures:tower(p)
	local kind = p.kind
	local formatted = `struct_{kind}`

	local v3 = kind == "Tesla"
		and p.mastery
		and p.mastery.teslaTower
		and self.sprites:get("struct_Tesla_tower")
		and "struct_Tesla_tower"
		or formatted

	local v4 = kind == "Medic"
		and p.mastery
		and p.mastery.megaStation
		and self.sprites:get("struct_Medic_mega")
		and "struct_Medic_mega"
		or v3

	if kind == "Vent" and p.mastery then
		v4 = p.mastery.plagueLantern and self.sprites:get("struct_Vent_mega") and "struct_Vent_mega"
			or p.mastery.twinLantern and self.sprites:get("struct_Vent_twin") and "struct_Vent_twin"
			or v4
	end

	local sprites = self.sprites
	local v5 = sprites:get(v4)

	if v5 then
		return function(p2, p3, p4, p5)
			local unit = sprites.unit
			local v6 = sprites:px(p3.radius * 0.9)
			local body, v7 = self:body(p2, p4, p5, v4, v6)
			local states = v5.states or {}
			function p4.setFiring(flag: boolean)
				local v8

				if flag then
					v8 = states.firing or 2
				else
					v8 = states.idle or 1
				end

				sprites:apply(body, v5, v8, false, 1, 0, v6)
			end

			local v8, v9 = anchorOf(v5) -- inferred equivalent call
			p4.hpY = math.min(-30, (v6 - v9) * unit - 6)
			local points = v5.points or {}
			local v10 = v[kind]
			local v11

			if kind == "Tesla" then
				v11 = points.orb
			else
				v11 = points.light
			end

			if v10 and v11 then
				Glow.attach(v7, "orbLight", v10[1], v10[2], v11[1] - v8, v6 + v11[2] - v9)
			end

			if kind == "Tesla" and points.orb then
				p4.orbHeight = -(v6 + points.orb[2] - v9) * unit
			elseif kind == "Medic" and (points.light or points.beam) then
				local light = points.light or points.beam
				local beamX = (light[1] - v8) * unit
				local beamY = (v6 + light[2] - v9) * unit
				p4.beamX = beamX
				p4.beamY = beamY
			elseif kind == "Vent" then
				if points.vent then
					p4.ventY = (v6 + points.vent[2] - v9) * unit
				end

				local light = points.light or points.gas

				if light then
					local lightX = (light[1] - v8) * unit
					local lightY = (v6 + light[2] - v9) * unit
					p4.lightX = lightX
					p4.lightY = lightY
					local v12 = light[1] - v8
					local v13 = v6 + light[2] - v9
					p4.ventGlow = Glow.attach(v7, "lantern", 40, color3, v12, v13)
					p4.ventGlass = Glow.attach(v7, "lanternGlass", 10, color3, v12, v13)
					p4.ventGlowSize = 40
				end

				function p4.setCharge()
					sprites:apply(body, v5, states.charge or states.firing or 2, false, 1, 0, v6)
				end
			end
		end
	end

	return nil
end

function Structures:cryo(p)
	local sprites = self.sprites
	local structCryoBase = sprites:get("struct_Cryo_base")
	local structCryoCrystal = sprites:get("struct_Cryo_crystal")

	if not (structCryoBase and structCryoCrystal) then
		return nil
	end

	local structCryoPylon = p.mastery and p.mastery.glacierPylon and sprites:get("struct_Cryo_pylon")

	if structCryoPylon then
		return function(p2, p3, p4, p5)
			local unit = sprites.unit
			local v3 = sprites:px(p3.radius * 0.9)
			local body, v4 = self:body(p2, p4, p5, "struct_Cryo_pylon", v3)
			local v5, v6 = anchorOf(structCryoPylon) -- inferred equivalent call
			local states = structCryoPylon.states or {}

			local v7 = math.max(
				1,
				structCryoPylon.idleFrames or states.firing and states.firing - (states.idle or 1) or math.min(2, #structCryoPylon.frames)
			)

			local fps = Sprites.fps(structCryoPylon, "idle", 4)
			local v8 = fps <= 0 and 4 or fps

			local crystal = structCryoPylon.points and structCryoPylon.points.crystal
				or { structCryoPylon.frames[1][3] / 2, 8 }
			local v9 = crystal[1] - v5
			local v10 = v3 + crystal[2] - v6
			Glow.attach(v4, "orbLight", v.Cryo[1], v.Cryo[2], v9, v10)
			local v11 = 0
			function p4.setBob(p6: number, p7: number?, flag: boolean?)
				local v12

				if flag and states.firing then
					v12 = states.firing
				elseif p7 then
					v12 = (states.idle or 1) + (math.floor(p7 * v8) + p4.id) % v7
				else
					v12 = p6 > 0 and 2 or 1
				end

				if v12 ~= v11 then
					v11 = v12
					sprites:apply(body, structCryoPylon, v12, false, 1, 0, v3)
				end
			end
			p4.hpY = math.min(-30, (v3 - v6 - 1) * unit - 6)
		end
	end

	return function(p2, p3, p4, p5)
		local unit = sprites.unit
		local v3 = sprites:px(p3.radius * 0.9)
		local _, v4 = self:body(p2, p4, p5, "struct_Cryo_base", v3)
		local v5, v6 = anchorOf(structCryoBase) -- inferred equivalent call
		local crystal = structCryoBase.points and structCryoBase.points.crystal or { v5, 0 }
		local v7 = crystal[1] - v5
		local v8 = v3 + crystal[2] - v6
		local slot = Sprites.slot(v4, 2)
		function p4.setBob(p6: number)
			sprites:apply(slot, structCryoCrystal, 1, false, 1, v7, v8 + math.round(p6 / unit))
		end
		p4.setBob(0)
		local frame = structCryoCrystal.frames[1]
		local v9, v10 = anchorOf(structCryoCrystal) -- inferred equivalent call
		Glow.attach(
			v4,
			"orbLight",
			v.Cryo[1],
			v.Cryo[2],
			v7 + (frame[5] or 0) + frame[3] / 2 - v9,
			v8 + (frame[6] or 0) + frame[4] / 2 - v10
		)

		p4.hpY = math.min(-30, (v8 - v10 - 1) * unit - 6)
	end
end

function Structures:bunker(p)
	local sprites = self.sprites

	local v3 = p.mastery
		and p.mastery.fortressBunker
		and sprites:get("struct_Bunker_fortress")
		and "struct_Bunker_fortress"
		or "struct_Bunker"

	local v4 = sprites:get(v3)

	if v4 then
		return function(parent, p2, state, p3)
			local unit = sprites.unit
			local v5 = sprites:px(p2.size / 2)
			local frame = Instance.new("Frame")
			frame.Size = UDim2.fromOffset(0, 0)
			frame.BackgroundTransparency = 1
			frame.ZIndex = 2
			frame.Parent = parent
			state.art = frame

			local holder = sprites:holder(frame, 3)
			sprites:apply(Sprites.slot(holder, 1), v4, 1, false, 1, 0, v5)
			local shadow, v6 = self:shadow(p3, state, v3, v5)

			if shadow and v6 then
				function state.dropShadow(p4: number, p5: number)
					local v7 = math.max(1, (math.round(v6[3] * p4)))
					local v8 = math.max(1, (math.round(v6[4] * p4)))
					local v9 = math.floor((v6[1] * 2 + v6[3] - v7) / 2)
					local v10 = math.floor((v6[2] * 2 + v6[4] - v8) / 2)
					shadow.Position = UDim2.fromScale(state.pixelX + v9 * unit, state.pixelY + v10 * unit)
					shadow.Size = UDim2.fromScale(v7 * unit, v8 * unit)
					shadow.BackgroundTransparency = 1 - p5
				end
			else
				function state.dropShadow() end
			end

			local v7, v8 = anchorOf(v4) -- inferred equivalent call
			local v9 = v4.frames[1][3]
			local v10 = v4.frames[1][4]
			local points = v4.points or {}

			state.seatLamps = {}

			local structBunkerLamp = sprites:get("struct_Bunker_lamp")

			for k, v11 in structBunkerLamp and points.lamps or {} do
				local slot = Sprites.slot(holder, 2)
				sprites:apply(slot, structBunkerLamp, 1, false, 1, v11[1] - v7, v5 + v11[2] - v8)
				slot.label.Visible = false
				state.seatLamps[k] = {
					setOn = function(visible: boolean)
						slot.label.Visible = visible
					end
				}
			end

			for k, v11 in structBunkerLamp and {} or points.lamps or {} do
				local frame2 = Instance.new("Frame")
				frame2.Position = UDim2.fromOffset(v11[1] - v7, v5 + v11[2] - v8)
				frame2.Size = UDim2.fromOffset(2, 1)
				frame2.BackgroundColor3 = color2
				frame2.BorderSizePixel = 0
				frame2.ZIndex = 2
				frame2.Parent = holder
				state.seatLamps[k] = frame2
			end

			local ports = {}

			for k, v11 in points.ports or {} do
				ports[k] = { (v11[1] - v7) * unit, (v5 + v11[2] - v8) * unit }
			end

			local pixelPorts = {
				ports = ports,
				halfX = math.round(v9 * 0.4) * unit,
				topY = (v5 - v8 + math.round(v10 * 0.15)) * unit,
				slitY = 0
			}
			local slitY

			if ports[1] then
				slitY = ports[1][2]
			else
				slitY = (v5 - math.round(v10 * 0.3)) * unit
			end

			pixelPorts.slitY = slitY
			state.pixelPorts = pixelPorts

			function state.setOutline(flag: boolean): boolean
				local mineOutline = state.outlineLabel

				if flag then
					if not mineOutline then
						local spriteOutline = CharacterBake.spriteOutline(sprites, v4, 1)

						if not spriteOutline then
							return false
						end

						local frame2 = v4.frames[1]
						mineOutline = Instance.new("ImageLabel")
						mineOutline.Name = "MineOutline"
						mineOutline.BackgroundTransparency = 1
						mineOutline.ResampleMode = Enum.ResamplerMode.Pixelated
						mineOutline.ImageContent = spriteOutline.content
						mineOutline.ImageColor3 = color
						mineOutline.Size = UDim2.fromOffset(spriteOutline.w, spriteOutline.h)
						mineOutline.Position = UDim2.fromOffset(
							-v7 + (frame2[5] or 0) - spriteOutline.pad,
							v5 - v8 + (frame2[6] or 0) - spriteOutline.pad
						)

						mineOutline.Parent = sprites:holder(frame, 1)
						state.outlineLabel = mineOutline
					end

					mineOutline.ImageTransparency = 0
				elseif mineOutline then
					mineOutline.ImageTransparency = 1
				end

				return true
			end
		end
	end

	return nil
end

function Structures:laser(_)
	local sprites = self.sprites
	local structLaserTurret = sprites:get("struct_LaserTurret")
	local structLaserTurretHead = sprites:get("struct_LaserTurret_head")

	if structLaserTurret and structLaserTurretHead then
		local structLaserTurretBarrel = sprites:get("struct_LaserTurret_barrel")
		return function(p, p2, state, p3)
			local unit = sprites.unit
			local v3 = sprites:px((p2.radius or 20) * 0.5)
			self:body(p, state, p3, "struct_LaserTurret", v3)
			local v4, v5 = anchorOf(structLaserTurret) -- inferred equivalent call
			local head = structLaserTurret.points and structLaserTurret.points.head or { v4, v5 - 9 }
			local v6 = head[1] - v4
			local v7 = v3 + head[2] - v5
			local v8, v9 = anchorOf(structLaserTurretHead) -- inferred equivalent call
			local directions = structLaserTurretHead.directions or #structLaserTurretHead.frames
			local v10

			if structLaserTurretBarrel and structLaserTurretBarrel.points and structLaserTurretBarrel.points.lens then
				v10 = structLaserTurretBarrel
			else
				v10 = structLaserTurretHead
			end

			local lens = v10.points and v10.points.lens
			local v11, v12 = anchorOf(v10) -- inferred equivalent call
			local slot = Sprites.slot(sprites:holder(p, 4), 1)
			local v13 = structLaserTurretBarrel and sprites:holder(p, 5)
			local v14 = v13 and Sprites.slot(v13, 1)
			local directions2 = structLaserTurretBarrel
				and (structLaserTurretBarrel.directions or #structLaserTurretBarrel.frames)
			local v15 = 0
			local function face(p4: number)
				if p4 ~= v15 then
					v15 = p4
					sprites:apply(slot, structLaserTurretHead, p4, false, 1, v6, v7)

					if v14 then
						local v16

						if directions2 == directions then
							v16 = p4
						else
							v16 = (p4 - 1) % directions2 + 1
						end

						sprites:apply(v14, structLaserTurretBarrel, v16, false, 1, v6, v7)

						local barrelBehind = directions / 2 + 1 < p4
						state.barrelBehind = barrelBehind
						v13.ZIndex = barrelBehind and 3 or 5
					end
				end
			end
			local function frameOf(p4: number) -- 1 equivalent call inferred from this helper
				return math.round(p4 / 6.283185307179586 * directions) % directions + 1
			end

			state.head = setmetatable({}, {
				__newindex = function(_, p4, p5)
					if p4 == "Rotation" then
						face(math.round(p5 / 360 * directions) % directions + 1)
					end
				end
			})

			function state.lensAt(p4: number)
				local v16 = frameOf(p4) -- inferred equivalent call
				local v17 = lens and lens[v16]
				local v18

				if v17 then
					v18 = v17[1] - v11
				else
					v18 = math.cos(p4) * v8
				end

				local v19

				if v17 then
					v19 = v17[2] - v12
				else
					v19 = math.sin(p4) * v8
				end

				return state.pixelX + (v6 + v18) * unit, state.pixelY + (v7 + v19) * unit
			end

			state.hpY = (v7 - v9 - 3) * unit
			face(1)
		end
	end

	return nil
end

function Structures:arm(p)
	local sprites = self.sprites
	local v3 = p.mastery
		and p.mastery.elderArm
		and sprites:get("struct_KrakenArm_elder")
		and "struct_KrakenArm_elder"
		or "struct_KrakenArm"

	local v4 = sprites:get(v3)

	if not (v4 and v4.anims) then
		return nil
	end

	local anims = v4.anims
	local animFps = v4.animFps or {}
	local animLoop = v4.animLoop or {}

	local v5 = {}

	for i = 1, 8 do
		local v6 = sprites:get(v3 .. "_slam_" .. i)

		if v6 then
			v5[i] = v6
		else
			v5 = nil
			break
		end
	end

	if v5 then
		for _, v6 in v5 do
			SheetWarm.keep(v6.sheet)
		end
	end

	return function(p2, _, p3, p4)
		local body = self:body(p2, p3, p4, v3, 0)
		local v6 = "rise"
		local v7 = nil
		local v8 = 0
		local v9 = false
		local v10 = false
		local v11 = nil
		local v12 = v4

		function p3.armPlay(p5: string, flag: boolean?, p6: number?)
			if v6 == "sink" then
				return
			end

			if p5 == "slam" and v5 and p6 and v5[p6] then
				local v13 = v5[p6]
				v6 = "slamDir"
				v7 = nil
				v9 = false
				v11 = v13
			elseif anims[p5] then
				local v13

				if p5 == "slam" then
					v13 = flag == true
				else
					v13 = false
				end

				v6 = p5
				v7 = nil
				v9 = v13
				v11 = nil
			end
		end
		function p3.armTick(p5: number)
			v7 = v7 or p5

			if v6 == "slamDir" and v11 then
				local v13 = math.floor((p5 - v7) * (v11.fps or 12)) + 1

				if v13 <= #v11.frames then
					if v13 == v8 and v12 == v11 then
						return
					end

					v8 = v13
					v12 = v11
					v10 = false
					sprites:apply(body, v11, v13, false, 1, 0, 0)

					return
				end

				v6 = "idle"
				v7 = p5
				v11 = nil
			end

			local v13 = anims[v6] or anims.idle
			local v14 = math.floor((p5 - v7) * (animFps[v6] or 8)) + 1

			if #v13 < v14 then
				if animLoop[v6] then
					v14 = (v14 - 1) % #v13 + 1
				elseif v6 == "sink" then
					v14 = #v13
				else
					v13 = anims.idle
					v14 = 1
					v6 = "idle"
					v7 = p5
					v9 = false
				end
			end

			local v15 = v13[v14]

			if v15 and (v15 ~= v8 or v9 ~= v10 or v12 ~= v4) then
				v8 = v15
				v10 = v9
				v12 = v4
				sprites:apply(body, v4, v15, v9, 1, 0, 0)
			end
		end
	end
end

function Structures:drawer(p)
	local kind = p.kind

	if kind == "Wall" then
		return self:wall(p)
	end

	if kind == "Mine" or kind == "Trap" then
		return self:plate(p)
	end

	if kind == "Turret" or kind == "Flame" then
		return self:turret(p)
	end

	if kind == "Tesla" or kind == "Medic" or kind == "Vent" then
		return self:tower(p)
	end

	if kind == "Cryo" then
		return self:cryo(p)
	elseif kind == "Bunker" then
		return self:bunker(p)
	elseif kind == "Arm" then
		return self:arm(p)
	elseif kind == "Laser" then
		return self:laser(p)
	end

	return nil
end

return Structures