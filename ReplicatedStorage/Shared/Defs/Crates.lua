local Admins = require(script.Parent.Parent.Admins)
local CampEvent = require(script.Parent.CampEvent)
local Costumes = require(script.Parent.Costumes)
local Classes = require(script.Parent.Classes)
local Guns = require(script.Parent.Guns)
local Missions = require(script.Parent.Missions)
local Raid = require(script.Parent.Raid)
local Season = require(script.Parent.Season)

local Crates = {}
Crates.released = true
Crates.series = {
	Necro = {
		id = "Necro",
		order = 1,
		season = 1,
		short = "Necro",
		feature = {
			title = "NECRO CRATE",
			line = "Skull Cannon · Phantom Rifle · Necromancer class",
			short = "Bone guns + Necromancer"
		},
		name = "Necro Crate",
		bigRoar = true,
		description = "Bone guns and the crate-only Necromancer class",
		icon = "necroCrate",
		image = "rbxassetid://119526513115975",
		openImage = "rbxassetid://72307904270225",
		openScale = 1.2,
		openOffset = Vector2.new(-0.12, -0.27),
		banner = "rbxassetid://106274619160833",
		tint = Color3.fromRGB(172, 92, 255),
		items = {
			{ id = "BonePistol", kind = "gun", weight = 50, refund = 1000 },
			{ id = "Bonebreaker", kind = "gun", weight = 30, refund = 2000 },
			{ id = "PhantomRifle", kind = "gun", weight = 14, refund = 4000 },
			{ id = "SkullCannon", kind = "gun", weight = 5, refund = 8000 },
			{ id = "Necromancer", kind = "class", weight = 1, refund = 20000 }
		},
		pity = {},
		products = { "NecroCrate1", "NecroCrate3", "NecroCrate10" }
	},
	Dojo = {
		id = "Dojo",
		order = 2,
		season = 2,
		opensAt = 1793923200,
		short = "Dojo",
		feature = {
			title = "DOJO CRATE",
			line = "Crescent Katana · Chain Sickle · Ninja class",
			short = "Ninja weapons + Ninja",
			pixelBanner = "banner_DojoCrate"
		},
		name = "Dojo Crate",
		description = "Ninja weapons and the Ninja class",
		icon = "dojoCrate",
		image = "rbxassetid://119526513115975",
		openImage = "rbxassetid://72307904270225",
		openScale = 1.2,
		openOffset = Vector2.new(-0.12, -0.27),
		banner = "rbxassetid://106274619160833",
		tint = Color3.fromRGB(255, 70, 90),
		soundPitch = 1.1,
		bigSound = "KatanaBig",
		sounds = { shake = "DojoShake", open = "DojoOpen", big = "DojoBig" },
		items = {
			{
				id = "ThrowingStars",
				kind = "gun",
				weight = 50,
				refund = 1000,
				name = "Throwing Stars",
				rarity = "Uncommon"
			},
			{
				id = "KunaiVolley",
				kind = "gun",
				weight = 30,
				refund = 2000,
				name = "Kunai Volley",
				rarity = "Rare"
			},
			{
				id = "ChainSickle",
				kind = "gun",
				weight = 14,
				refund = 4000,
				name = "Chain Sickle",
				rarity = "Epic"
			},
			{
				id = "CrescentKatana",
				kind = "gun",
				weight = 5,
				refund = 8000,
				name = "Crescent Katana",
				rarity = "Legendary"
			},
			{
				id = "Ninja",
				kind = "class",
				weight = 1,
				refund = 20000,
				name = "Ninja",
				rarity = "Legendary"
			}
		},
		pity = {},
		products = { "DojoCrate1", "DojoCrate3", "DojoCrate10" }
	},
	Kraken = {
		id = "Kraken",
		order = 3,
		raid = true,
		bigTier = 5,
		sounds = { shake = "KrakenCrateShake", open = "KrakenCrateOpen", big = "KrakenCrateBig" },
		short = "Kraken",
		feature = {
			title = "KRAKEN CRATE",
			line = "Raid guns · Baby Kraken pet · Tidecaller class",
			short = "Raid guns + Tidecaller",
			pixelBanner = "banner_Kraken",
			pixelBannerFallback = "banner_DojoCrate"
		},
		name = "Kraken Crate",
		description = "Raid guns, the Baby Kraken pet and the Tidecaller class",
		icon = "krakenCrate",
		image = "rbxassetid://119526513115975",
		openImage = "rbxassetid://72307904270225",
		openScale = 1.2,
		openOffset = Vector2.new(-0.12, -0.27),
		banner = "rbxassetid://106274619160833",
		tint = Color3.fromRGB(60, 190, 200),
		items = {
			{
				id = "HarpoonPistol",
				kind = "gun",
				weight = 40,
				refund = 250,
				name = "Harpoon Pistol",
				rarity = "Rare"
			},
			{
				id = "TideShotgun",
				kind = "gun",
				weight = 17,
				refund = 500,
				name = "Tide Shotgun",
				rarity = "Epic"
			},
			{
				id = "RiptideRifle",
				kind = "gun",
				weight = 17,
				refund = 500,
				name = "Riptide Rifle",
				rarity = "Epic"
			},
			{
				id = "BabyKraken",
				kind = "pet",
				weight = 17,
				name = "Baby Kraken",
				rarity = "Epic",
				icon = "babyKraken"
			},
			{
				id = "AnchorCannon",
				kind = "gun",
				weight = 8,
				refund = 1500,
				name = "Anchor Cannon",
				rarity = "Legendary"
			},
			{
				id = "Tidecaller",
				kind = "class",
				weight = 1,
				refund = 5000,
				name = "Tidecaller",
				rarity = "Legendary"
			}
		},
		pity = {},
		products = { "KrakenCrate1", "KrakenCrate3", "KrakenCrate10" }
	},
	Overseer = {
		id = "Overseer",
		order = 4,
		raid = true,
		boss = "Overseer",
		bigTier = 5,
		short = "Lab",
		feature = {
			title = "LAB CRATE",
			line = "Lab guns · Watcher pet · Mechanist class",
			short = "Lab guns + Mechanist",
			pixelBanner = "banner_LabCrate",
			pixelBannerFallback = "banner_Kraken"
		},
		name = "Lab Crate",
		description = "Lab guns, the Watcher pet and the Mechanist class",
		art = "Lab",
		icon = "labCrate",
		image = "rbxassetid://119526513115975",
		openImage = "rbxassetid://72307904270225",
		openScale = 1.2,
		openOffset = Vector2.new(-0.12, -0.27),
		banner = "rbxassetid://106274619160833",
		tint = Color3.fromRGB(230, 60, 60),
		items = {
			{
				id = "SyringePistol",
				kind = "gun",
				weight = 35,
				refund = 250,
				name = "Syringe Pistol",
				rarity = "Rare"
			},
			{
				id = "NailGun",
				kind = "gun",
				weight = 22,
				refund = 500,
				name = "Nail Gun",
				rarity = "Epic"
			},
			{
				id = "ShrinkRay",
				kind = "gun",
				weight = 21,
				refund = 500,
				name = "Shrink Ray",
				rarity = "Epic"
			},
			{
				id = "Watcher",
				kind = "pet",
				weight = 12,
				name = "Watcher",
				rarity = "Epic",
				icon = "watcher"
			},
			{
				id = "LaserMinigun",
				kind = "gun",
				weight = 9,
				refund = 1500,
				name = "Photon Lance",
				rarity = "Legendary"
			},
			{
				id = "Mechanist",
				kind = "class",
				weight = 1,
				refund = 5000,
				name = "Mechanist",
				rarity = "Legendary"
			}
		},
		pity = {},
		products = { "LabCrate1", "LabCrate3", "LabCrate10" }
	},
	Frost = {
		id = "Frost",
		order = 5,
		season = 3,
		opensAt = 1796342400,
		short = "Frost",
		feature = {
			title = "FROST CRATE",
			line = "Ice guns · Frostbreaker class",
			short = "Ice guns + Frostbreaker",
			pixelBanner = "banner_FrostCrate"
		},
		name = "Frost Crate",
		description = "Ice guns and the rare Frostbreaker class!",
		art = "Frost",
		sounds = { shake = "FrostShake", open = "FrostOpen", big = "FrostBig" },
		icon = "frostCrate",
		image = "rbxassetid://119526513115975",
		openImage = "rbxassetid://72307904270225",
		openScale = 1.2,
		openOffset = Vector2.new(-0.12, -0.27),
		banner = "rbxassetid://106274619160833",
		tint = Color3.fromRGB(120, 200, 255),
		items = {
			{
				id = "IceSkipper",
				kind = "gun",
				weight = 50,
				refund = 1000,
				name = "Ice Skipper",
				rarity = "Uncommon"
			},
			{
				id = "Shatterblast",
				kind = "gun",
				weight = 30,
				refund = 2000,
				name = "Shatterblast",
				rarity = "Rare"
			},
			{
				id = "IcicleCrossbow",
				kind = "gun",
				weight = 14,
				refund = 4000,
				name = "Icicle Crossbow",
				rarity = "Epic"
			},
			{
				id = "FrostStaff",
				kind = "gun",
				weight = 5,
				refund = 8000,
				name = "Frost Staff",
				rarity = "Legendary"
			},
			{
				id = "Frostbreaker",
				kind = "class",
				weight = 1,
				refund = 20000,
				name = "Frostbreaker",
				rarity = "Legendary"
			}
		},
		pity = {},
		products = { "FrostCrate1", "FrostCrate3", "FrostCrate10" }
	},
	Holiday = {
		id = "Holiday",
		order = 6,
		event = "Xmas2026",
		short = "Holiday",
		name = "Holiday Crate",
		description = "Santa outfit pieces, 3 holiday guns and Jingle Fawn!",
		art = "Holiday",
		sounds = { shake = "HolidayShake", open = "HolidayOpen", big = "HolidayBig" },
		icon = "holidayCrate",
		image = "rbxassetid://119526513115975",
		openImage = "rbxassetid://72307904270225",
		openScale = 1.2,
		openOffset = Vector2.new(-0.12, -0.27),
		banner = "rbxassetid://106274619160833",
		tint = Color3.fromRGB(235, 70, 70),
		tag = "HOLIDAY 2026",
		items = {
			{
				id = "SantaOutfit",
				kind = "group",
				weight = 48,
				refund = 1000,
				refundTokens = 65,
				tag = "Holiday 2026",
				name = "Santa Outfit",
				rarity = "Common",
				icon = "wardrobe",
				items = {
					{ id = "top_santa", kind = "costume", weight = 1, name = "Santa Coat" },
					{ id = "bottom_santapants", kind = "costume", weight = 1, name = "Santa Pants" },
					{ id = "bottom_santaskirt", kind = "costume", weight = 1, name = "Santa Skirt" },
					{ id = "boots_santa", kind = "costume", weight = 1, name = "Santa Boots" },
					{ id = "fg_santaspecs", kind = "costume", weight = 1, name = "Santa Specs" },
					{ id = "cape_holiday", kind = "costume", weight = 1, name = "Holiday Cape" }
				}
			},
			{
				id = "TreeSMG",
				kind = "gun",
				weight = 22,
				refund = 2000,
				refundTokens = 65,
				tag = "Holiday 2026",
				name = "Tree SMG",
				rarity = "Rare"
			},
			{
				id = "JingleFawn",
				kind = "pet",
				weight = 15,
				tag = "Holiday 2026",
				name = "Jingle Fawn",
				rarity = "Epic",
				icon = "pet"
			},
			{
				id = "CandyCaneSniper",
				kind = "gun",
				weight = 10,
				refund = 4000,
				refundTokens = 65,
				tag = "Holiday 2026",
				name = "Candy Cane Sniper",
				rarity = "Epic"
			},
			{
				id = "SnowmanLauncher",
				kind = "gun",
				weight = 5,
				refund = 8000,
				refundTokens = 65,
				tag = "Holiday 2026",
				name = "Snowman Launcher",
				rarity = "Legendary"
			}
		},
		pity = {},
		products = { "HolidayCrate1", "HolidayCrate3", "HolidayCrate10" },
		shopNote = "Open with Gingerbread at the Holiday Shop!"
	}
}
Crates.maxOpen = 10
Crates.bigTier = 4

function Crates.bigTierOf(p)
	if typeof(p) == "table" and typeof(p.bigTier) == "number" then
		return p.bigTier
	end

	return Crates.bigTier
end

Crates.list = {}

for _, v in Crates.series do
	table.insert(Crates.list, v)
	v.byItem = {}

	for _, item in v.items do
		v.byItem[item.id] = item

		if item.kind ~= "group" then
			continue
		end

		for _, item2 in item.items do
			item2.bundle = item.id

			for _, v2 in { "refund", "refundTokens", "tag", "rarity", "icon" } do
				if item2[v2] == nil then
					item2[v2] = item[v2]
				end
			end

			v.byItem[item2.id] = item2
		end
	end

	local total = 0

	for _, item in v.items do
		total += item.weight
	end

	for _, item in v.items do
		if item.kind ~= "group" then
			continue
		end

		local total2 = 0

		for _, item2 in item.items do
			total2 += item2.weight
		end

		for _, item2 in item.items do
			item2.chance = math.round(item.weight / total * item2.weight / total2 * 1000) / 10
		end
	end
end

table.sort(Crates.list, function(a, b): boolean
	return a.order < b.order
end)

local v = {}
function Crates.seriesOf(p: string?)
	if p == nil then
		return nil
	end

	local v2 = Crates.series[p]

	if v2 then
		return v2
	end

	if not v[p] then
		v[p] = {
			id = p,
			name = `{p} Crate`,
			short = p,
			icon = "crate",
			tint = Color3.fromRGB(150, 150, 160),
			items = {},
			byItem = {},
			stub = true
		}
	end

	return v[p]
end

local function realDef(p) -- 4 equivalent calls inferred from this helper
	if p.kind == "gun" then
		return Guns.byId[p.id]
	end

	if p.kind == "class" then
		return Classes[p.id]
	end

	return nil
end

function Crates:defOf()
	local v2 = realDef(self) -- inferred equivalent call

	if v2 then
		return v2
	end

	if not self.stub then
		self.stub = {
			name = self.name or self.id,
			rarity = self.rarity or "Common",
			icon = self.icon or "crate",
			emblem = self.icon or "crate"
		}
	end

	return self.stub
end

function Crates.isOpen(data, p: number)
	if data and data.event then
		for _, item in CampEvent.list do
			if item.id == data.event then
				return p + CampEvent.studioShift() >= item.opensAt and (item.released or CampEvent.studioOpen())
					or CampEvent.studioOpen()
			end
		end

		return false
	end

	if data and data.raid and not Raid.on() or data and data.boss and not Raid.bossOf(data.boss) then
		return false
	end

	return data ~= nil and Season.opened(data, p)
end

function Crates.devOpen(data, p: number)
	if Crates.isOpen(data, p) then
		return true
	end

	if
		data == nil
		or data.opensAt == nil
		or data.raid and not Raid.on()
		or data.boss and not Raid.bossOf(data.boss)
	then
		return false
	end

	return Crates.ready(data)
end

function Crates.exists(p): boolean
	if p.kind == "costume" then
		return Costumes.itemOf(p.id) ~= nil
	end

	return realDef(p) ~= nil -- inferred equivalent call
end

function Crates.ready(p): boolean
	for _, item in p.items do
		if item.kind == "gun" and not realDef(item) then -- inferred equivalent call
			return false
		end
	end

	return true
end

function Crates.openList(p: number)
	local list = {}

	for _, item in Crates.list do
		local v2 = item.event == nil or CampEvent.state(p) == "live"

		if item.sold ~= false and v2 and Crates.isOpen(item, p) then
			table.insert(list, item)
		end
	end

	table.sort(list, function(a, b): boolean
		return (a.season or 0) > (b.season or 0)
	end)

	return list
end

Crates.newDays = 14
function Crates.isNew(p, p2: number): boolean
	if p == nil or p.raid or p.opensAt == nil then
		return false
	end

	local clock = Season.clock(p2)
	return p.opensAt <= clock and clock < p.opensAt + Crates.newDays * 86400
end

function Crates.currentSeries(p: number)
	local current = Season.current(p)
	local list = Crates.openList(p)

	for _, item in list do
		if item.season == current.id then
			return item
		end
	end

	return list[1]
end

function Crates.artOf(p)
	return `crate_{p.art or p.id}`
end

function Crates.iconOf(p)
	local def = Crates.defOf(p)

	if p.kind == "gun" then
		return def.icon
	end

	if p.kind == "class" then
		return def.emblem
	end

	return p.icon or "crate"
end

function Crates.rarityOf(p)
	return Guns.rarities[Crates.defOf(p).rarity]
end

function Crates.owns(data, p)
	if p.kind == "costume" then
		return Costumes.owns(data.costumes, p.id)
	end

	if p.kind ~= "gun" and p.kind ~= "class" then
		return false
	end

	local v2 = if p.kind == "gun" then data.weapons else data.classes
	return v2 ~= nil and v2[p.id] == true
end

function Crates.available(p)
	return Crates.released or Admins.canCheat(p)
end

function Crates.hides(p, p2): boolean
	if p.enabled ~= nil and not Missions.on(p) then
		return true
	end

	if p.crate == nil then
		return false
	end

	if not Crates.available(p2) then
		return true
	end

	if Season.previewing(p2) then
		return false
	end

	local RunService = game:GetService("RunService")
	local v2

	if RunService:IsServer() then
		v2 = os.time()
	else
		v2 = workspace:GetServerTimeNow()
	end

	return not Crates.isOpen(Crates.series[p.crate], v2)
end

function Crates.eventOver(p, p2: number): boolean
	if p == nil or p.event == nil then
		return false
	end

	for _, item in CampEvent.list do
		if item.id == p.event then
			return p2 + CampEvent.studioShift() >= item.endsAt
		end
	end

	return false
end

function Crates.hidesGun(p, p2, flag: boolean)
	if Crates.hides(p, p2) then
		return true
	end

	if flag or p.crate == nil then
		return false
	end

	local RunService = game:GetService("RunService")
	local v2

	if RunService:IsServer() then
		v2 = os.time()
	else
		v2 = workspace:GetServerTimeNow()
	end

	return Crates.eventOver(Crates.series[p.crate], v2)
end

Crates.classPity = 100
local v2 = { id = "class100" }
Crates.classPityId = v2.id

function Crates.classItem(p)
	if p == nil then
		return nil
	end

	for _, item in p.items do
		if item.kind == "class" then
			return item
		end
	end

	return nil
end

function Crates.classLive(p)
	if p == nil or p.kind ~= "class" then
		return false
	end

	local v3 = realDef(p) -- inferred equivalent call
	return v3 ~= nil and (v3.enabled == nil or Missions.on(v3))
end

function Crates.classLeft(p, p2, value: number?)
	local classItem = Crates.classItem(p)

	if classItem == nil or p2 == nil or Crates.owns(p2, classItem) or not Crates.classLive(classItem) then
		return nil
	end

	return (math.max(1, Crates.classPity - (value or 0)))
end

function Crates.odds(data, callback, p, p2: number?)
	local function ownsAll(items): boolean
		for _, item in items do
			if not callback(data.byItem[item]) then
				return false
			end
		end

		return true
	end

	local v3 = data.items
	local v4 = nil

	for _, v5 in data.pity do
		local v6 = v5.untilOwned

		if v6 then
			local flag = true

			for _, item in v5.items do
				if not callback(data.byItem[item]) then
					v6 = false
					flag = false
					break
				end
			end

			if flag then
				v6 = true
			end
		end

		if not v6 and (p[v5.id] or 0) + 1 >= v5.every then
			v4 = v5
			v3 = {}

			for _, item in v5.items do
				local v7 = data.byItem[item]

				if not callback(v7) then
					table.insert(v3, v7)
				end
			end

			if #v3 == 0 then
				for _, item in v5.items do
					table.insert(v3, data.byItem[item])
				end
			end

			break
		end
	end

	if v4 == nil and p2 ~= nil and p2 + 1 >= Crates.classPity then
		local classItem = Crates.classItem(data)

		if classItem and not callback(classItem) and Crates.classLive(classItem) then
			v4 = v2
			v3 = { classItem }
		end
	end

	local total = 0

	for _, v5 in v3 do
		total += v5.weight
	end

	local result = {}

	for _, item in data.items do
		table.insert(result, {
			item = item,
			chance = table.find(v3, item) == nil and 0 or item.weight / total
		})
	end

	return result, v4
end

function Crates.groupPool(p, callback)
	local result = {}
	local result2 = {}

	for _, item in p.items do
		if not Crates.exists(item) then
			continue
		end

		table.insert(result, item)

		if not (callback and callback(item)) then
			table.insert(result2, item)
		end
	end

	if #result2 > 0 then
		return result2
	end

	return if #result > 0 then result else p.items
end

function Crates.unbundle(p, p2: number, callback)
	if p.kind ~= "group" then
		return p
	end

	local groupPool = Crates.groupPool(p, callback)
	local total = 0

	for _, v3 in groupPool do
		total += v3.weight
	end

	local total2 = 0

	for _, v3 in groupPool do
		total2 += v3.weight / total

		if p2 < total2 then
			return v3
		end
	end

	return groupPool[#groupPool]
end

function Crates.groupChances(p, p2, callback)
	local total = 0

	for _, item in p.items do
		total += item.weight
	end

	local groupPool = Crates.groupPool(p2, callback)
	local total2 = 0

	for _, v3 in groupPool do
		total2 += v3.weight
	end

	local result = {}

	for _, item in p2.items do
		result[item.id] = 0
	end

	for _, v3 in groupPool do
		result[v3.id] = math.round(p2.weight / total * v3.weight / total2 * 1000) / 10
	end

	return result
end

function Crates.bundleOdds(p, p2: number)
	local total = 0
	local result = {}

	for _, item in p.items do
		total += item.weight
	end

	for _, item in p.items do
		table.insert(result, {
			item = item,
			chance = p2 * item.weight / total
		})
	end

	return result
end

function Crates.pick(items, p: number)
	local total = 0
	local item = nil

	for _, item2 in items do
		if not (item2.chance > 0) then
			continue
		end

		total += item2.chance
		item = item2.item

		if p < total then
			return item2.item
		end
	end

	return item
end

function Crates.advance(p, p2, p3)
	for _, v3 in p.pity do
		if table.find(v3.items, p3.id) then
			p2[v3.id] = 0
		else
			p2[v3.id] = (p2[v3.id] or 0) + 1
		end
	end
end

return Crates