local Looks = require(script.Parent.Parent.Looks)
local Season = require(script.Parent.Season)
local CampEvent = require(script.Parent.CampEvent)
local Towers = require(script.Parent.Towers)
local Thumbs = require(script.Parent.Thumbs)
local withCommas = require(script.Parent.Parent.Util.withCommas)

local Costumes = {}

Costumes.items = {
	outfit_skeleton = { season = 1 },
	shoes_bone = { season = 1 },
	outfit_necrolord = { season = 1 },
	boots_necro = { season = 1 },
	shoes_tabi = { season = 2 },
	top_shinobi = { season = 2 },
	bottom_shinobi = { season = 2 },
	boots_shinobi = { season = 2 },
	hat_ninjamask = { season = 2 },
	top_shadowninja = { season = 2 },
	bottom_shadowninja = { season = 2 },
	boots_snow = { season = 3 },
	hat_frostmage = { season = 3 },
	top_knit = { season = 3 },
	bottom_snowpants = { season = 3 },
	hat_trapper = { season = 3 },
	top_frostmage = { season = 3 },
	bottom_frostmage = { season = 3 },
	hat_santa = { event = "Xmas2026", tower = 50 },
	top_santa = { event = "Xmas2026", crate = "Holiday" },
	bottom_santapants = { event = "Xmas2026", crate = "Holiday" },
	bottom_santaskirt = { event = "Xmas2026", crate = "Holiday" },
	boots_santa = { event = "Xmas2026", crate = "Holiday" },
	fg_santaspecs = { event = "Xmas2026", crate = "Holiday" },
	cape_holiday = { event = "Xmas2026", crate = "Holiday" },
	hat_reindeer = { event = "Xmas2026", tower = 400 },
	wings_ice_crystal = { event = "Xmas2026", tower = 200, towerHard = true },
	fx_blizzard = { event = "Xmas2026", tower = 400, towerHard = true },
	hair_twintails = { price = 8000 },
	hair_halfup = { price = 8000 },
	hair_shaggy = { price = 8000 },
	face_sparkly = { price = 4000 },
	face_blush = { price = 4000 },
	face_fierce = { price = 4000 },
	face_scar = { price = 4000 },
	outfit_sailor = { price = 15000 },
	outfit_techwear = { price = 15000 },
	outfit_ranger = { price = 15000 },
	outfit_puffer = { price = 15000 },
	shoes_maryjane = { price = 5000 },
	boots_fur = { price = 5000 },
	shoes_neon = { price = 5000 },
	hat_fox = { price = 10000 },
	hat_catphones = { price = 6000 },
	hair_swept = { price = 8000 },
	hair_waves = { price = 8000 },
	top_racer = { price = 9000 },
	bottom_racer = { price = 6000 },
	boots_racer = { price = 5000 },
	top_idol = { price = 9000 },
	bottom_idol = { price = 6000 },
	boots_idol = { price = 5000 },
	face_wink = { price = 4000 },
	face_dreamy = { price = 4000 },
	tail_fox = { price = 10000 },
	wings_butterfly = { achievement = 160 },
	wings_angel = { achievement = 225 },
	wings_bat = { achievement = 305 },
	fx_sparkles = { price = 10000 },
	fx_hearts = { price = 10000 },
	fx_snow = { price = 10000 },
	hat_cat = { achievement = 110 },
	fx_gold_stars = { achievement = 390 },
	fx_buddy_sparks = { invite = 1 },
	hat_crown_gold = { rank = 3 },
	hat_crown_silver = { rank = 10 },
	hat_towercrown = { towerCrown = 10 },
	hat_towercrown_gold = { towerCrown = 3 },
	hat_paw_beanie = { book = "Camp", grade = 1 },
	fx_paw_prints = { book = "Camp", grade = 2 },
	hat_night_cap = { book = "Moon", grade = 1 },
	fx_moonlight = { book = "Moon", grade = 2 },
	hat_dojo_band = { book = "Dojo", grade = 1 },
	fx_neon_steps = { book = "Dojo", grade = 2 },
	hat_earmuffs = { book = "Winter", grade = 1 },
	fx_snow_steps = { book = "Winter", grade = 2 },
	fg_round = { price = 4000 },
	fg_sun = { price = 5000 },
	fg_sqtint = { price = 6000 },
	fg_visor = { price = 8000 },
	hat_crescentberet = { price = 8000 },
	hat_devilhorns = { price = 6000 },
	top_crescent = { price = 15000 },
	bottom_crescentskirt = { price = 8000 },
	bottom_crescentpants = { price = 8000 },
	shoes_crescentboots = { price = 5000 },
	cape_crescent = { price = 10000 },
	hat_bunnyears = { firstPurchase = true },
	fg_scanner = { firstWeek = true },
	hat_travelerhat = { merchant = true },
	hat_maidband = { merchant = true },
	dress_maid = { merchant = true },
	hair_shadowbangs = { merchant = true },
	wings_mini_angel = { merchant = true },
	hair_topknot = { merchant = true },
	hat_merchant = { npcOnly = true }
}
Costumes.FIRST_PURCHASE = "hat_bunnyears"

for _, reward in Thumbs.rewards do
	Costumes.items[reward.id] = {
		thumbs = reward.at,
		thumbsOn = reward.on == true
	}
end

for k, v in Looks.PARTS do
	local item = Costumes.items[v.outfit]

	if not item then
		continue
	end

	local v2 = { outfit = v.outfit }

	if item.price then
		v2.price = v.category == "top" and 9000 or 6000
	elseif item.season then
		v2.season = item.season
	end

	Costumes.items[k] = v2
end

Costumes.sets = {}

Costumes.SET_NAMES = { racer = "Racer", idol = "Pop Idol" }
local v = { racer = "boots_racer", idol = "boots_idol" }

local v2 = {}

for k, v3 in Looks.PARTS do
	if not (v3.category == "top" and Costumes.items[k] and Costumes.items[k].price) then
		continue
	end

	local top, bottom = Looks.setParts(v3.key)
	local v4 = bottom and Costumes.items[bottom]

	if not (top == k and v4 and v4.price) then
		continue
	end

	local v5 = { top = top, bottom = bottom, boots = v[v3.key] }
	Costumes.sets[v3.key] = v5

	for _, v6 in { v5.top, v5.bottom, v5.boots } do
		v2[v6] = v3.key
	end
end

local v3 = { "top", "bottom", "boots" }

Costumes.wardrobe2 = {
	{ "hair", "hair_swept" },
	{ "hair", "hair_waves" },
	{ "top", "top_racer" },
	{ "bottom", "bottom_racer" },
	{ "boots", "boots_racer" },
	{ "top", "top_idol" },
	{ "bottom", "bottom_idol" },
	{ "boots", "boots_idol" },
	{ "hat", "hat_bandana" },
	{ "hat", "hat_police" },
	{ "face", "face_wink" },
	{ "face", "face_dreamy" }
}

function Costumes.setOf(p: string?)
	if p then
		return v2[p]
	end

	return nil
end

function Costumes.setPieces(p: string?)
	local v4 = p and Costumes.sets[p]
	local result = {}

	if v4 then
		for _, slot in v3 do
			if v4[slot] then
				table.insert(result, { slot = slot, id = v4[slot] })
			end
		end
	end

	return result
end

function Costumes.setMissing(p: string?, p2)
	local result = {}
	local total = 0

	for _, v4 in Costumes.setPieces(p) do
		if Costumes.owns(p2, v4.id) then
			continue
		end

		table.insert(result, v4)
		total += Costumes.priceOf(v4.id) or 0
	end

	return result, total
end

function Costumes.itemOf(p: string?)
	local item = Looks.item(p)

	if item then
		return item
	end

	if p then
		return Looks.PARTS[p]
	end

	item = nil
	return item
end

function Costumes.locked(p: string?): boolean
	return p ~= nil and Costumes.items[p] ~= nil
end

function Costumes.owns(p, p2: string?): boolean
	if not (p2 and p) then
		return false
	end

	if p[p2] then
		return true
	end

	local item = Costumes.items[p2]

	if item and item.outfit then
		return p[item.outfit] == true
	end

	local splitOutfit, v4 = Looks.splitOutfit(p2)
	return Looks.PARTS[splitOutfit].outfit == p2 and p[splitOutfit] == true and p[v4] == true
end

function Costumes.wearable(p, p2: string?)
	return not Costumes.locked(p2) or Costumes.owns(p, p2)
end

local v4 = nil
local v5 = nil
function Costumes.shown(p, p2: string, p3: number)
	if Looks.faceGearGated(p2) then
		return false
	end

	local item = Costumes.items[p2]

	if item and item.npcOnly then
		return false
	end

	if item and item.merchant then
		v5 = v5 or require(script.Parent.Merchant)

		if not v5.on() then
			return Costumes.owns(p, p2)
		end
	end

	if item and (item.firstWeek or item.thumbs and not item.thumbsOn) then
		return Costumes.owns(p, p2)
	end

	if item and item.book then
		v4 = v4 or require(script.Parent.Pets)

		if not v4.bookOn() then
			return false
		end

		local v6 = v4.pageById[item.book]

		if v6 and not v4.pageOpen(v6, p3) then
			return Costumes.owns(p, p2)
		end
	end

	local v6 = item and item.season and Season.byId[item.season]

	if v6 and Season.clock(p3) < v6.startsAt or item and item.towerHard and not Towers.hardOn() then
		return Costumes.owns(p, p2)
	end

	if item and item.towerCrown then
		return Costumes.crownTower(p3) ~= nil or Costumes.owns(p, p2)
	end

	if item and item.event then
		local state, v7 = CampEvent.state(p3)

		if state ~= "live" or not v7 or v7.id ~= item.event then
			return Costumes.owns(p, p2)
		end
	end

	return true
end

function Costumes.priceOf(p: string?)
	local v6 = p and Costumes.items[p]
	return v6 and v6.price or nil
end

function Costumes.isAchievement(p: string?): boolean
	return Costumes.achievementStars(p) ~= nil
end

function Costumes.achievementStars(p: string?)
	local v6 = p and Costumes.items[p]
	return v6 and v6.achievement or nil
end

function Costumes.inviteOf(p: string?)
	local v6 = p and Costumes.items[p]
	return v6 and v6.invite or nil
end

function Costumes.thumbsOf(p: string?)
	local v6 = p and Costumes.items[p]
	return v6 and v6.thumbs or nil
end

function Costumes.bookOf(p: string?)
	local v6 = p and Costumes.items[p]

	if v6 and v6.book then
		return v6.book, v6.grade or 0
	end

	return nil, nil
end

function Costumes.rankOf(p: string?)
	local v6 = p and Costumes.items[p]
	return v6 and v6.rank or nil
end

function Costumes.rankRewards(p: number?)
	local result = {}

	if not p or p < 1 then
		return result
	end

	for k, item in Costumes.items do
		if item.rank and p <= item.rank then
			table.insert(result, k)
		end
	end

	table.sort(result, function(a, b): boolean
		return Costumes.items[a].rank < Costumes.items[b].rank
	end)

	return result
end

function Costumes.rewardOf(p: string)
	local item = Costumes.items[p]
	local v6 = item and item.season and Season.byId[item.season]

	if not v6 then
		return nil
	end

	local outfit = item.outfit or p

	for k, tier in v6.tiers do
		for _, v7 in { "free", "premium" } do
			for _, v8 in tier[v7] do
				if v8.kind == "costume" and v8.id == outfit then
					return v6, k, v7
				end
			end
		end
	end

	return nil
end

function Costumes.crownTower(p: number?)
	local state, v6 = CampEvent.state(p or math.floor((workspace:GetServerTimeNow())))

	if state ~= "live" or not v6 then
		return nil, false
	end

	for _, item in Towers.list do
		if item.medalTitle and not item.hard and item.event == v6.id then
			local v7 = false

			for _, item2 in Towers.list do
				if item2.hardOf == item.id and item2.medalTitle then
					v7 = true
				end
			end

			return item, v7
		end
	end

	return nil, false
end

function Costumes.unlockText(p: string)
	local price = Costumes.priceOf(p)

	if price then
		return `Unlock for {withCommas(price)} money`
	end

	local rank = Costumes.rankOf(p)

	if rank then
		return `Finish a leaderboard season in the Top {rank}`
	end

	local achievementStars = Costumes.achievementStars(p)

	if achievementStars then
		return `Earn {achievementStars} stars in Quests`
	end

	local book, v6 = Costumes.bookOf(p)

	if book then
		if v6 == 1 then
			return `Fill the {book} page in Gold in the Pet Book`
		elseif v6 == 2 then
			return `Fill the {book} page in Rainbow in the Pet Book`
		end

		return `Collect every {book} pet in the Pet Book`
	else
		local thumbs = Costumes.thumbsOf(p)

		if thumbs then
			return `Get {thumbs} thumbs up from other players`
		end

		local item = Costumes.items[p]

		if item and item.towerCrown then
			local crownTower, v7 = Costumes.crownTower()
			local v8 = not crownTower and "Gift Tower" or crownTower.name

			if v7 then
				return `Finish in the {v8} Top {item.towerCrown} (Normal or Hard)`
			end

			return `Finish in the {v8} Top {item.towerCrown}`
		elseif item and item.tower then
			if item.towerHard then
				return `Reach step {item.tower} in the Gift Tower (Hard)`
			end

			return `Reach step {item.tower} in the Gift Tower`
		else
			if item and item.crate then
				return `Find it in {item.crate} Crates`
			end

			if item and item.firstWeek then
				return "From the 7-Day Quest"
			end

			if item and item.merchant then
				return "Sold by the Mystery Merchant"
			end

			if item and item.firstPurchase then
				return "Gift with your first Robux purchase"
			end

			if Costumes.inviteOf(p) then
				return "Invite a friend and finish a match together"
			end

			local reward, v7, v8 = Costumes.rewardOf(p)

			if not reward then
				return "Locked"
			end

			if v8 == "premium" then
				return `Unlock in {reward.name} Premium · Tier {v7}`
			end

			return `Unlock in {reward.name} Pass · Tier {v7}`
		end
	end
end

function Costumes:filter(p, p2)
	for k, item in self do
		if typeof(item) ~= "string" or Costumes.wearable(p, item) then
			continue
		end

		local v6 = p2 and p2[k]

		if v6 and Costumes.wearable(p, v6) then
			self[k] = v6
		else
			local v7

			if k == "top" or k == "bottom" then
				v7 = Looks.DEFAULT[k]
			end

			self[k] = v7
		end
	end

	return self
end

return Costumes