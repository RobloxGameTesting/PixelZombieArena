local RunService = game:GetService("RunService")

local Costumes = require(script.Parent.Costumes)
local Crates = require(script.Parent.Crates)
local Pets = require(script.Parent.Pets)
local Season = require(script.Parent.Season)

local Merchant = {}
Merchant.enabled = true
Merchant.every = 14400
Merchant.stay = 1200
Merchant.offset = 0
Merchant.soonBefore = 1800
Merchant.boxVisits = 3
Merchant.boxCratePrice = 250000
Merchant.boxEggPrice = 200000
Merchant.slots = 4
Merchant.pool = {
	{
		id = "hat_travelerhat",
		kind = "costume",
		name = "Traveler's Hat",
		price = 50000,
		max = 1,
		weight = 1.5,
		pieces = { "hat_travelerhat" }
	},
	{
		id = "hat_maidband",
		kind = "costume",
		name = "Maid Ribbon",
		price = 40000,
		max = 1,
		weight = 1.5,
		pieces = { "hat_maidband" }
	},
	{
		id = "dress_maid",
		kind = "costume",
		name = "Maid Dress",
		price = 80000,
		max = 1,
		weight = 1.5,
		pieces = { "dress_maid" }
	},
	{
		id = "hair_shadowbangs",
		kind = "costume",
		name = "Shadow Bangs",
		price = 40000,
		max = 1,
		weight = 1.5,
		pieces = { "hair_shadowbangs" }
	},
	{
		id = "wings_mini_angel",
		kind = "costume",
		name = "Maid Wings",
		price = 60000,
		max = 1,
		weight = 1.5,
		pieces = { "wings_mini_angel" }
	},
	{
		id = "revive",
		kind = "revives",
		name = "Revive Ticket",
		price = 60000,
		max = 2,
		weight = 3,
		amount = 1
	},
	{
		id = "boost",
		kind = "boosts",
		name = "Diamond Boost",
		price = 70000,
		max = 1,
		weight = 3,
		amount = 1
	},
	{
		id = "egg:Camp",
		kind = "egg",
		egg = "Camp",
		name = "Camp Egg",
		price = 5000,
		was = Pets.eggs.Camp.price,
		max = 3,
		weight = 3,
		random = true
	},
	{
		id = "egg:Moon",
		kind = "egg",
		egg = "Moon",
		name = "Moon Egg",
		price = 20000,
		was = Pets.eggs.Moon.price,
		max = 1,
		weight = 2,
		random = true
	}
}

Merchant.byId = {}

for k, v in Merchant.pool do
	v.order = k
	Merchant.byId[v.id] = v
end

Merchant.npcHat = "hat_merchant"
Merchant.npcHatFallback = "hat_ninjamask"

Merchant.npc = {
	name = "Mystery Merchant",
	prompt = "Mystery Merchant",
	look = {
		hair = "hair_short",
		hairColor = Color3.fromRGB(40, 36, 44),
		face = "face_cocky",
		top = "top_shadowninja",
		bottom = "bottom_shadowninja",
		boots = "boots_combat"
	},
	greetings = { "Hehe... rare goods, Money only!", "Fresh from far away." },
	leaving = "See you around!"
}

function Merchant.on()
	if Merchant.enabled == true then
		return true
	elseif Merchant.enabled == "studio" then
		return (RunService:IsStudio())
	else
		return false
	end
end

local function step(p: number) -- 1 equivalent call inferred from this helper
	return p * 48271 % 2147483647
end

local function roll(p: number, p2: number, p3: number) -- 3 equivalent calls inferred from this helper
	local v = (p % 2147483647 + p2 % 2147483647 * 7919 + p3) % 2147483647
	return step((v == 0 and 1 or v) * 48271 % 2147483647 * 48271 % 2147483647) -- inferred equivalent call
end

local function shiftOf() -- 1 equivalent call inferred from this helper
	if RunService:IsStudio() then
		local merchantTimeShift = workspace:GetAttribute("MerchantTimeShift")

		if typeof(merchantTimeShift) == "number" then
			return merchantTimeShift
		end
	end

	return 0
end

function Merchant.visit(p: number, flag: boolean?)
	local v = shiftOf() -- inferred equivalent call
	local v2 = p + v - Merchant.offset
	local v3 = v2 // Merchant.every
	local v4 = v2 - v3 * Merchant.every
	local v5 = v3 * Merchant.every + Merchant.offset - v
	local v6 = v5 + Merchant.every

	if v4 < Merchant.stay then
		return v3, true, v5 + Merchant.stay, v6
	end

	local v7 = flag == true
	local v8

	if flag then
		v8 = v6
	else
		v8 = v5 + Merchant.stay
	end

	return v3, v7, v8, v6
end

function Merchant.boxVisit(p: number, p2: number): boolean
	local v = p2 // Merchant.boxVisits
	return p2 % Merchant.boxVisits == roll(p, v, 271828) % Merchant.boxVisits -- inferred equivalent call
end

function Merchant.boxPool(p: number)
	local clock = Season.clock(p)
	local result = {}

	for _, item in Season.list do
		if clock < item.endsAt then
			continue
		end

		for _, item2 in Crates.list do
			if item2.season ~= item.id or (item2.event or item2.raid or item2.boss) then
				continue
			end

			table.insert(result, {
				id = `crate:{item2.id}`,
				kind = "crate",
				series = item2.id,
				name = item2.name,
				price = Merchant.boxCratePrice,
				max = 1,
				box = true,
				random = true
			})
		end

		local v = Pets.starOpen() and Pets.eggs.Star.seasons[item.id]

		if not (v and Pets.eggOf(`Star:{item.id}`)) then
			continue
		end

		table.insert(result, {
			id = `egg:Star:{item.id}`,
			kind = "egg",
			egg = `Star:{item.id}`,
			name = v.name,
			price = Merchant.boxEggPrice,
			max = 1,
			box = true,
			random = true
		})
	end

	return result
end

function Merchant.boxFor(p: number, p2: number, p3: number, flag: boolean?)
	if not (flag or Merchant.boxVisit(p, p2)) then
		return nil
	end

	local boxPool = Merchant.boxPool(p3)

	if #boxPool == 0 then
		return nil
	end

	return boxPool[roll(p, p2, 314159) % #boxPool + 1] -- inferred equivalent call
end

local function costumeReady(p): boolean
	for _, piece in p.pieces do
		local item = Costumes.itemOf(piece)

		if not item or item.soon then
			return false
		end
	end

	return true
end

local function idSalt(id: string) -- 1 equivalent call inferred from this helper
	local v = 0

	for i = 1, #id do
		v = (v * 31 + string.byte(id, i)) % 2147483647
	end

	return v
end

local function mixLuck(p: number, p2: number)
	local v = bit32.bxor(
		bit32.bxor(p, p2) % 2147483647 * 48271 % 2147483647 * 48271 % 2147483647,
		(p2 * 3 + 1) % 2147483647
	) % 2147483647 * 48271 % 2147483647 * 48271 % 2147483647
	return if v == 0 then 1 else v
end

local function offered(p, p2) -- 1 equivalent call inferred from this helper
	if p.kind == "costume" then
		return costumeReady(p)
	end

	return p.kind ~= "egg" or not (p2 and p2.blocked) and Pets.on() and Pets.eggOf(p.egg) ~= nil
end

function Merchant.pick(p: number, p2: number, p3)
	local v = roll(p, p2, 161803) -- inferred equivalent call
	local v2 = {}

	for _, v3 in Merchant.pool do
		if not offered(v3, p3) then -- inferred equivalent call
			continue
		end

		local v4 = idSalt(v3.id) -- inferred equivalent call
		local v5 = bit32.bxor(
			bit32.bxor(v, v4) % 2147483647 * 48271 % 2147483647 * 48271 % 2147483647,
			(v4 * 3 + 1) % 2147483647
		) % 2147483647 * 48271 % 2147483647 * 48271 % 2147483647
		table.insert(v2, {
			item = v3,
			score = math.log((v5 == 0 and 1 or v5) / 2147483647) / v3.weight
		})
	end

	table.sort(v2, function(a, b): boolean
		if a.score == b.score then
			return a.item.order < b.item.order
		end

		return a.score > b.score
	end)

	local v3 = {}

	for i = 1, math.min(Merchant.slots, #v2) do
		table.insert(v3, v2[i].item)
	end

	table.sort(v3, function(a, b): boolean
		return a.order < b.order
	end)

	local ids = {}

	for _, v4 in v3 do
		table.insert(ids, v4.id)
	end

	return ids
end

function Merchant.fixedSlots(p, p2: number)
	if typeof(p) == "table" and p.n == p2 and typeof(p.slots) == "table" then
		return p.slots
	end

	return nil
end

function Merchant.stock(p: number, p2: number, p3: number, p4)
	local result = {}

	for _, v in Merchant.fixedSlots(p4 and p4.merchant, p2) or Merchant.pick(p, p2, p4) do
		local v2 = Merchant.byId[v]

		if v2 then
			table.insert(result, v2)
		end
	end

	local boxFor = Merchant.boxFor(p, p2, p3, p4 and p4.box)

	if boxFor then
		table.insert(result, boxFor)
	end

	return result
end

function Merchant.find(items, value)
	if typeof(value) ~= "string" then
		return nil
	end

	for _, item in items do
		if item.id == value then
			return item
		end
	end

	return nil
end

function Merchant.stateOf(p, p2: number?)
	local v = typeof(p) ~= "table" and {} or p

	if typeof(v.n) ~= "number" then
		v.n = -1
	end

	if typeof(v.got) ~= "table" then
		v.got = {}
	end

	if typeof(v.seen) ~= "number" then
		v.seen = -1
	end

	if v.slots ~= nil then
		local v2

		if typeof(v.slots) == "table" then
			v2 = #v.slots <= #Merchant.pool
		else
			v2 = false
		end

		if v2 then
			for _, slot in v.slots do
				if typeof(slot) ~= "string" then
					v2 = false
					break
				end
			end
		end

		if not v2 then
			v.slots = nil
		end
	end

	if p2 and v.n ~= p2 then
		v.n = p2
		v.slots = nil
		v.got = {}
	end

	return v
end

function Merchant.view(data, p: number, flag: boolean?)
	if not (Merchant.on() or flag) then
		return nil
	end

	local v = Merchant.visit(p)
	local got = {}

	if typeof(data) == "table" and data.n == v and typeof(data.got) == "table" then
		for k, v2 in data.got do
			if not (typeof(k) == "string" and typeof(v2) == "number") then
				continue
			end

			got[k] = v2
		end
	end

	local fixedSlots = Merchant.fixedSlots(data, v)
	local slots

	if fixedSlots then
		slots = table.clone(fixedSlots)
	end

	local seen

	if typeof(data) == "table" then
		seen = data.seen
	end

	return { n = v, slots = slots, got = got, seen = seen }
end

function Merchant.timeText(p: number)
	local v = math.max(0, (math.floor(p)))

	if v >= 3600 then
		return `{v // 3600}h {v % 3600 // 60}m`
	end

	if v >= 60 then
		return `{math.ceil(v / 60)}m`
	end

	return `{v}s`
end

return Merchant