--!native
local Enemies = require(script.Parent.Defs.Enemies)
local Gear = require(script.Parent.Defs.Gear)

local Snapshot = {}

Snapshot.Phase = {
	Waiting = 0,
	Intermission = 1,
	Active = 2,
	Over = 3,
	Cards = 4
}

Snapshot.PlayerFlag = {
	Downed = 1,
	Firing = 2,
	Invincible = 4,
	Sheltered = 8,
	Mech = 16,
	Hidden = 32
}

Snapshot.EnemyFlag = {
	Fuse = 1,
	Frozen = 2,
	Burning = 4,
	Hurt = 8,
	Stunned = 16,
	Attack = 32,
	Chilled = 64,
	Blood = 128
}

Snapshot.StructureFlag = {
	Armed = 1,
	Firing = 2,
	Overclocked = 4,
	Gold = 8,
	Hot = 16,
	Spinning = 32
}

Snapshot.StructureLook = {
	Twin = 1,
	Rotary = 2,
	Swivel = 4,
	Piercing = 8,
	Watchtower = 16,
	StarUnit = 32,
	StarMax = 5,
	Bounce = 1,
	Camo = 2,
	Double = 4,
	Mega = 8,
	Small = 16,
	Spikes = 1,
	Iron = 2,
	Thorns = 4,
	Rebuilt = 8,
	Snap = 16,
	Fortress = 32,
	Shock = 64,
	Rod = 128,
	Tower = 1
}

Snapshot.Section = { Structures = 1, StructureChanges = 2, Poison = 4, PoisonFull = 8 }

Snapshot.MinionFlag = { Abomination = 1, Attack = 2, FaceLeft = 4, Hurt = 8 }
Snapshot.TURRET_GUN = 255
Snapshot.DRONE_GUN = 254
Snapshot.MECH_GUN = 253
Snapshot.SPLINTER_GUN = 252
Snapshot.BIG_SWING_GUN = 251
Snapshot.SHURIKEN_GUN = 250
Snapshot.NPC_GUN = 249
Snapshot.ULT_TURRET_GUN = 242
Snapshot.ICE_SHARD_GUN = 248
Snapshot.ICE_SHARD_LEVELS = 5

function Snapshot.iceShardGun(p: number)
	return Snapshot.ICE_SHARD_GUN - math.clamp(math.floor(p), 0, Snapshot.ICE_SHARD_LEVELS)
end

function Snapshot.iceShardLevel(p: number)
	if p <= Snapshot.ICE_SHARD_GUN and Snapshot.ICE_SHARD_GUN - Snapshot.ICE_SHARD_LEVELS <= p then
		return Snapshot.ICE_SHARD_GUN - p
	end

	return nil
end

Snapshot.HIT_DIRECT = 8
Snapshot.HIT_CRIT = 16
Snapshot.HIT_SLOT_MASK = 7

local function indexNames(items)
	local result = {}

	for k in items do
		table.insert(result, k)
	end

	table.sort(result)
	local result2 = {}

	for k, v in result do
		result2[v] = k
	end

	return result, result2
end

local enemyTypes, enemyTypeIndex = indexNames(Enemies)
Snapshot.enemyTypes = enemyTypes
Snapshot.enemyTypeIndex = enemyTypeIndex

assert(#Snapshot.enemyTypes < 64, "too many enemy types for the tier bits")
local gearTypes, gearTypeIndex = indexNames(Gear)
Snapshot.gearTypes = gearTypes
Snapshot.gearTypeIndex = gearTypeIndex

local function u8(p: number) -- 3 equivalent calls inferred from this helper
	return (math.clamp(math.round(p), 0, 255))
end

local function u16(p: number) -- 7 equivalent calls inferred from this helper
	return (math.clamp(math.round(p), 0, 65535))
end

function Snapshot.shareByte(p: number)
	return u8(p * 255) -- inferred equivalent call
end

function Snapshot.angleWord(p: number)
	return math.round(p % 6.283185307179586 * 10430.219195527361) % 65536
end

local function writePosition(buf: buffer, offset: number, p: number) -- 12 equivalent calls inferred from this helper
	buffer.writei16(buf, offset, (math.clamp(math.round(p * 4), -32768, 32767)))
end

local function readPosition(buf: buffer, offset: number) -- 12 equivalent calls inferred from this helper
	return buffer.readi16(buf, offset) / 4
end

local function writeAngle(buf: buffer, offset: number, p: number) -- 5 equivalent calls inferred from this helper
	buffer.writeu16(buf, offset, (Snapshot.angleWord(p)))
end

local function readAngle(buf: buffer, offset: number) -- 5 equivalent calls inferred from this helper
	return buffer.readu16(buf, offset) / 10430.219195527361
end

local function writeStructure(buf: buffer, offset: number, data)
	buffer.writeu16(buf, offset, data.id)
	buffer.writeu8(buf, offset + 2, data.kindIndex)
	buffer.writeu8(buf, offset + 3, data.owner)
	writePosition(buf, offset + 4, data.x) -- inferred equivalent call
	writePosition(buf, offset + 6, data.y) -- inferred equivalent call
	writeAngle(buf, offset + 8, data.angle) -- inferred equivalent call
	buffer.writeu8(buf, offset + 10, (Snapshot.shareByte(data.hpShare)))
	buffer.writeu8(buf, offset + 11, data.flags)
	buffer.writeu8(buf, offset + 12, data.look or 0)
end

local function readStructure(buf: buffer, offset: number, object)
	object:structure(
		buffer.readu16(buf, offset),
		buffer.readu8(buf, offset + 2),
		buffer.readu8(buf, offset + 3),
		readPosition(buf, offset + 4), -- inferred equivalent call
		readPosition(buf, offset + 6), -- inferred equivalent call
		readAngle(buf, offset + 8), -- inferred equivalent call
		buffer.readu8(buf, offset + 10) / 255,
		buffer.readu8(buf, offset + 11),
		(buffer.readu8(buf, offset + 12))
	)
end

function Snapshot.encode(data)
	local players = data.players
	local enemies = data.enemies
	local enemyHp = data.enemyHp
	local bosses = data.bosses
	local minions = data.minions
	local structures = data.structures
	local structureChanges = data.structureChanges
	local poison = data.poison
	local shots = data.shots
	local hits = data.hits

	local v = #players * 19 + 15 + 2 + #enemies * 8 + 2 + #enemyHp * 3 + 1 + #bosses * 4 + 2 + #minions * 10 + (not structures and 0 or #structures * 13 + 2) + (not structureChanges and 0 or #structureChanges.added * 13 + 6 + #structureChanges.removed * 2 + #structureChanges.updated * 7) + (not poison and 0 or #poison / 2 * 3 + 2) + 2 + #shots * 8 + 2 + #hits * 6
	local buf = buffer.create(v)

	local total = 0

	if structures then
		total += Snapshot.Section.Structures
	end

	if structureChanges then
		total += Snapshot.Section.StructureChanges
	end

	if poison then
		total += Snapshot.Section.Poison

		if data.poisonFull then
			total += Snapshot.Section.PoisonFull
		end
	end

	buffer.writef32(buf, 0, data.time)
	buffer.writeu16(buf, 4, u16(data.wave)) -- inferred equivalent call
	buffer.writeu8(buf, 6, data.phase)
	buffer.writeu16(buf, 7, u16(data.timeLeft * 10)) -- inferred equivalent call
	buffer.writeu16(buf, 9, u16(data.remaining)) -- inferred equivalent call
	buffer.writeu16(buf, 11, u16(data.teamKills)) -- inferred equivalent call
	buffer.writeu8(buf, 13, total)
	local v2 = 14

	buffer.writeu8(buf, v2, #players)
	local v3 = v2 + 1

	for _, player in players do
		buffer.writeu8(buf, v3, player.slot)
		writePosition(buf, v3 + 1, player.x) -- inferred equivalent call
		writePosition(buf, v3 + 3, player.y) -- inferred equivalent call
		writeAngle(buf, v3 + 5, player.aim) -- inferred equivalent call
		buffer.writeu16(buf, v3 + 7, u16(math.ceil(player.hp))) -- inferred equivalent call
		buffer.writeu16(buf, v3 + 9, u16(player.maxHp)) -- inferred equivalent call
		buffer.writeu8(buf, v3 + 11, player.flags)
		buffer.writeu8(buf, v3 + 12, player.gun)
		buffer.writeu32(buf, v3 + 13, (math.clamp(math.floor(player.diamonds), 0, 4294967295)))
		buffer.writeu8(buf, v3 + 17, u8(player.healthLevel)) -- inferred equivalent call
		buffer.writeu8(buf, v3 + 18, u8(player.drones or 0)) -- inferred equivalent call
		v3 += 19
	end

	buffer.writeu16(buf, v3, #enemies)
	local v4 = v3 + 2

	for _, enemy in enemies do
		buffer.writeu16(buf, v4, enemy.id)

		buffer.writeu8(buf, v4 + 2, enemy.typeIndex + (enemy.tier or 0) * 64)
		buffer.writeu8(buf, v4 + 3, enemy.flags)
		writePosition(buf, v4 + 4, enemy.x) -- inferred equivalent call
		writePosition(buf, v4 + 6, enemy.y) -- inferred equivalent call
		v4 += 8
	end

	buffer.writeu16(buf, v4, #enemyHp)
	local v5 = v4 + 2

	for _, v6 in enemyHp do
		buffer.writeu16(buf, v5, v6.id)
		buffer.writeu8(buf, v5 + 2, (Snapshot.shareByte(v6.hpShare)))
		v5 += 3
	end

	buffer.writeu8(buf, v5, #bosses)
	local v6 = v5 + 1

	for _, boss in bosses do
		buffer.writeu16(buf, v6, boss.id)
		buffer.writeu16(buf, v6 + 2, (math.clamp(math.round(boss.hpShare * 65535), 0, 65535)))
		v6 += 4
	end

	buffer.writeu16(buf, v6, #minions)
	local v7 = v6 + 2

	for _, minion in minions do
		buffer.writeu16(buf, v7, minion.id)
		buffer.writeu8(buf, v7 + 2, minion.typeIndex)
		buffer.writeu8(buf, v7 + 3, minion.owner)
		buffer.writeu8(buf, v7 + 4, minion.flags)
		writePosition(buf, v7 + 5, minion.x) -- inferred equivalent call
		writePosition(buf, v7 + 7, minion.y) -- inferred equivalent call
		buffer.writeu8(buf, v7 + 9, (Snapshot.shareByte((math.clamp(minion.life, 0, 1)))))
		v7 += 10
	end

	if structures then
		buffer.writeu16(buf, v7, #structures)
		v7 += 2

		for _, structure in structures do
			writeStructure(buf, v7, structure)
			v7 += 13
		end
	end

	if structureChanges then
		buffer.writeu16(buf, v7, #structureChanges.added)
		local v8 = v7 + 2

		for _, v9 in structureChanges.added do
			writeStructure(buf, v8, v9)
			v8 += 13
		end

		buffer.writeu16(buf, v8, #structureChanges.removed)
		local v9 = v8 + 2

		for _, value in structureChanges.removed do
			buffer.writeu16(buf, v9, value)
			v9 += 2
		end

		buffer.writeu16(buf, v9, #structureChanges.updated)
		v7 = v9 + 2

		for _, v10 in structureChanges.updated do
			buffer.writeu16(buf, v7, v10.id)
			writeAngle(buf, v7 + 2, v10.angle) -- inferred equivalent call
			buffer.writeu8(buf, v7 + 4, (Snapshot.shareByte(v10.hpShare)))
			buffer.writeu8(buf, v7 + 5, v10.flags)
			buffer.writeu8(buf, v7 + 6, v10.look or 0)
			v7 += 7
		end
	end

	if poison then
		buffer.writeu16(buf, v7, #poison // 2)
		v7 += 2

		for i = 1, #poison, 2 do
			buffer.writeu16(buf, v7, poison[i])
			buffer.writeu8(buf, v7 + 2, poison[i + 1])
			v7 += 3
		end
	end

	buffer.writeu16(buf, v7, #shots)
	local v8 = v7 + 2

	for _, shot in shots do
		buffer.writeu8(buf, v8, shot.slot)
		buffer.writeu8(buf, v8 + 1, shot.gun)
		writePosition(buf, v8 + 2, shot.x) -- inferred equivalent call
		writePosition(buf, v8 + 4, shot.y) -- inferred equivalent call
		writeAngle(buf, v8 + 6, shot.angle) -- inferred equivalent call
		v8 += 8
	end

	buffer.writeu16(buf, v8, #hits)
	local v9 = v8 + 2

	for _, hit in hits do
		buffer.writeu16(buf, v9, hit.id)
		buffer.writeu16(buf, v9 + 2, u16(hit.damage)) -- inferred equivalent call
		buffer.writeu8(buf, v9 + 4, (Snapshot.shareByte(hit.hpShare)))
		buffer.writeu8(buf, v9 + 5, hit.source)
		v9 += 6
	end

	return buf
end

function Snapshot.decode(buf: buffer, object)
	local v = buffer.readu8(buf, 13)
	object:header(
		buffer.readf32(buf, 0),
		buffer.readu16(buf, 4),
		buffer.readu8(buf, 6),
		buffer.readu16(buf, 7) / 10,
		buffer.readu16(buf, 9),
		buffer.readu16(buf, 11),
		v
	)

	local v2 = 14

	local v3 = buffer.readu8(buf, v2)
	local v4 = v2 + 1

	for _ = 1, v3 do
		object:player(
			buffer.readu8(buf, v4),
			readPosition(buf, v4 + 1), -- inferred equivalent call
			readPosition(buf, v4 + 3), -- inferred equivalent call
			readAngle(buf, v4 + 5), -- inferred equivalent call
			buffer.readu16(buf, v4 + 7),
			buffer.readu16(buf, v4 + 9),
			buffer.readu8(buf, v4 + 11),
			buffer.readu8(buf, v4 + 12),
			buffer.readu32(buf, v4 + 13),
			buffer.readu8(buf, v4 + 17),
			(buffer.readu8(buf, v4 + 18))
		)

		v4 += 19
	end

	local v5 = buffer.readu16(buf, v4)
	local v6 = v4 + 2

	for _ = 1, v5 do
		local v7 = buffer.readu8(buf, v6 + 2)
		object:enemy(
			buffer.readu16(buf, v6),
			v7 % 64,
			buffer.readu8(buf, v6 + 3),
			readPosition(buf, v6 + 4), -- inferred equivalent call
			readPosition(buf, v6 + 6), -- inferred equivalent call
			v7 // 64
		)

		v6 += 8
	end

	local v7 = buffer.readu16(buf, v6)
	local v8 = v6 + 2

	for _ = 1, v7 do
		object:enemyHp(buffer.readu16(buf, v8), buffer.readu8(buf, v8 + 2) / 255)
		v8 += 3
	end

	local v9 = buffer.readu8(buf, v8)
	local v10 = v8 + 1

	for _ = 1, v9 do
		object:boss(buffer.readu16(buf, v10), buffer.readu16(buf, v10 + 2) / 65535)
		v10 += 4
	end

	local v11 = buffer.readu16(buf, v10)
	local v12 = v10 + 2

	for _ = 1, v11 do
		object:minion(
			buffer.readu16(buf, v12),
			buffer.readu8(buf, v12 + 2),
			buffer.readu8(buf, v12 + 3),
			buffer.readu8(buf, v12 + 4),
			readPosition(buf, v12 + 5), -- inferred equivalent call
			readPosition(buf, v12 + 7), -- inferred equivalent call
			buffer.readu8(buf, v12 + 9) / 255
		)

		v12 += 10
	end

	if bit32.band(v, Snapshot.Section.Structures) ~= 0 then
		local v13 = buffer.readu16(buf, v12)
		v12 += 2

		for _ = 1, v13 do
			readStructure(buf, v12, object)
			v12 += 13
		end
	end

	if bit32.band(v, Snapshot.Section.StructureChanges) ~= 0 then
		local v13 = buffer.readu16(buf, v12)
		local v14 = v12 + 2

		for _ = 1, v13 do
			readStructure(buf, v14, object)
			v14 += 13
		end

		local v15 = buffer.readu16(buf, v14)
		local v16 = v14 + 2

		for _ = 1, v15 do
			object:structureRemoved((buffer.readu16(buf, v16)))
			v16 += 2
		end

		local v17 = buffer.readu16(buf, v16)
		v12 = v16 + 2

		for _ = 1, v17 do
			object:structureUpdate(
				buffer.readu16(buf, v12),
				readAngle(buf, v12 + 2), -- inferred equivalent call
				buffer.readu8(buf, v12 + 4) / 255,
				buffer.readu8(buf, v12 + 5),
				(buffer.readu8(buf, v12 + 6))
			)

			v12 += 7
		end
	end

	if bit32.band(v, Snapshot.Section.Poison) ~= 0 then
		if bit32.band(v, Snapshot.Section.PoisonFull) ~= 0 and object.poisonFull then
			object:poisonFull()
		end

		local v13 = buffer.readu16(buf, v12)
		v12 += 2

		for _ = 1, v13 do
			if object.poison then
				object:poison(buffer.readu16(buf, v12), (buffer.readu8(buf, v12 + 2)))
			end

			v12 += 3
		end
	end

	local v13 = buffer.readu16(buf, v12)
	local v14 = v12 + 2

	for _ = 1, v13 do
		object:shot(
			buffer.readu8(buf, v14),
			buffer.readu8(buf, v14 + 1),
			readPosition(buf, v14 + 2), -- inferred equivalent call
			readPosition(buf, v14 + 4), -- inferred equivalent call
			readAngle(buf, v14 + 6) -- inferred equivalent call
		)

		v14 += 8
	end

	local v15 = buffer.readu16(buf, v14)
	local v16 = v14 + 2

	for _ = 1, v15 do
		object:hit(
			buffer.readu16(buf, v16),
			buffer.readu16(buf, v16 + 2),
			buffer.readu8(buf, v16 + 4) / 255,
			(buffer.readu8(buf, v16 + 5))
		)

		v16 += 6
	end
end

Snapshot.LobbyFlag = {
	FacingRight = 1,
	Moving = 2,
	Seated = 4,
	Range = 8,
	Firing = 16,
	Hidden = 32
}

function Snapshot.encodeLobby(list)
	local total = 1

	for _, item in list do
		total += 6

		if bit32.band(item.flags, Snapshot.LobbyFlag.Range) ~= 0 then
			total += 3
		end
	end

	local buf = buffer.create(total)
	buffer.writeu8(buf, 0, #list)
	local total2 = 1

	for _, item in list do
		buffer.writeu8(buf, total2, item.slot)
		writePosition(buf, total2 + 1, item.x) -- inferred equivalent call
		writePosition(buf, total2 + 3, item.y) -- inferred equivalent call
		buffer.writeu8(buf, total2 + 5, item.flags)
		total2 += 6

		if bit32.band(item.flags, Snapshot.LobbyFlag.Range) == 0 then
			continue
		end

		writeAngle(buf, total2, item.aim or 0) -- inferred equivalent call
		buffer.writeu8(buf, total2 + 2, (math.clamp(item.gun or 0, 0, 255)))
		total2 += 3
	end

	return buf
end

function Snapshot.decodeLobby(buf: buffer, callback)
	local total = 1

	for _ = 1, buffer.readu8(buf, 0) do
		local v = buffer.readu8(buf, total)
		local position = readPosition(buf, total + 1) -- inferred equivalent call
		local position2 = readPosition(buf, total + 3) -- inferred equivalent call
		local v2 = buffer.readu8(buf, total + 5)
		total += 6
		local v3, v4

		if bit32.band(v2, Snapshot.LobbyFlag.Range) ~= 0 then
			v3 = readAngle(buf, total) -- inferred equivalent call
			v4 = buffer.readu8(buf, total + 2)

			if v4 == 0 then
				v4 = nil
			end

			total += 3
		end

		callback(v, position, position2, v2, v3, v4)
	end
end

return Snapshot