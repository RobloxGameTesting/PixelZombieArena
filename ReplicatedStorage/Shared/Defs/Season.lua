local RunService = game:GetService("RunService")

local Admins = require(script.Parent.Parent.Admins)
local Leaderboards = require(script.Parent.Leaderboards)

local Season = {}
Season.released = true
Season.maxTier = 40
Season.tierXp = 700
Season.maxXp = (Season.maxTier - 1) * Season.tierXp

Season.waveXp = 15
Season.killXp = 0
Season.matchXpCap = 450

Season.crateSwapMoney = 6000

Season.freeCrateSwapMoney = 3000
Season.tierRefund = 5000

Season.crateFromSeason = 3

Season.freeCratesAt = 1796515200
Season.premiumRefund = 50000

local function money(bonusCrateMoney: number) -- 1 equivalent call inferred from this helper
	return { kind = "money", amount = bonusCrateMoney }
end

local function revives(amount: number)
	return { kind = "revives", amount = amount }
end

local function boost(amount: number) -- 34 equivalent calls inferred from this helper
	return { kind = "boost", amount = amount }
end

local function crate(value: string?, value2: number?) -- 1 equivalent call inferred from this helper
	return {
		kind = "crate",
		series = value or "Necro",
		amount = value2 or 1
	}
end

local function costume(id: string)
	return { kind = "costume", id = id }
end

local function egg(p: string, value: number?) -- 12 equivalent calls inferred from this helper
	return {
		kind = "egg",
		key = p,
		amount = value or 1
	}
end

Season.bonusEvery = 2100
Season.bonusMax = 60
Season.bonusCycle = {
	{ kind = "money", amount = 3000 },
	boost(1), -- inferred equivalent call
	{ kind = "money", amount = 3000 },
	{ kind = "revives", amount = 1 },
	{ kind = "money", amount = 5000 }
}
Season.bonusCrateEvery = 10
Season.bonusCrates = 3
Season.bonusCrateMoney = 10000

local function dojo(value: number?)
	return {
		kind = "crate",
		series = "Dojo",
		amount = value or 1
	}
end

local function starEgg()
	return egg("Star:2") -- inferred equivalent call
end

local function frost(value: number?)
	return {
		kind = "crate",
		series = "Frost",
		amount = value or 1
	}
end

local function frostEgg()
	return egg("Star:3") -- inferred equivalent call
end

Season.list = {
	{
		id = 1,
		name = "Season 1",
		title = "Rise of the Dead",
		startsAt = 1791504000,
		endsAt = 1793923200,
		poster = "rbxassetid://90224374708010",
		tint = Color3.fromRGB(172, 92, 255),
		tiers = {
			{
				{ kind = "crate", series = "Necro", amount = 1 },
				{ kind = "crate", series = "Necro", amount = 1 }
			},
			{
				{ kind = "money", amount = 1000 },
				{ kind = "money", amount = 2000 }
			},
			{
				{ kind = "money", amount = 1000 },
				{ kind = "money", amount = 2500 }
			},
			{
				boost(1), -- inferred equivalent call
				{ kind = "revives", amount = 1 }
			},
			{
				{ kind = "money", amount = 1500 },
				boost(2) -- inferred equivalent call
			},
			{
				{ kind = "revives", amount = 1 },
				{ kind = "money", amount = 2500 }
			},
			{
				{ kind = "money", amount = 1500 },
				{ kind = "crate", series = "Necro", amount = 1 }
			},
			{
				{ kind = "money", amount = 1500 },
				boost(1) -- inferred equivalent call
			},
			{
				{ kind = "money", amount = 2000 },
				{ kind = "money", amount = 3000 }
			},
			{
				{ kind = "crate", series = "Necro", amount = 1 },
				{ kind = "revives", amount = 2 }
			},
			{
				{ kind = "money", amount = 2000 },
				{ kind = "crate", series = "Necro", amount = 1 }
			},
			{
				{ kind = "money", amount = 2000 },
				{ kind = "money", amount = 3500 }
			},
			{
				{ kind = "money", amount = 2000 },
				boost(1) -- inferred equivalent call
			},
			{
				boost(1), -- inferred equivalent call
				{ kind = "crate", series = "Necro", amount = 1 }
			},
			{
				{ kind = "costume", id = "shoes_bone" },
				{ kind = "revives", amount = 2 }
			},
			{
				{ kind = "money", amount = 2500 },
				{ kind = "money", amount = 4000 }
			},
			{
				{ kind = "revives", amount = 1 },
				{ kind = "revives", amount = 2 }
			},
			{
				{ kind = "money", amount = 2500 },
				{ kind = "crate", series = "Necro", amount = 1 }
			},
			{
				{ kind = "money", amount = 2500 },
				{ kind = "money", amount = 4500 }
			},
			{
				{ kind = "crate", series = "Necro", amount = 1 },
				{ kind = "costume", id = "boots_necro" }
			},
			{
				{ kind = "money", amount = 2500 },
				boost(2) -- inferred equivalent call
			},
			{
				{ kind = "money", amount = 3000 },
				{ kind = "crate", series = "Necro", amount = 1 }
			},
			{
				{ kind = "money", amount = 3000 },
				{ kind = "money", amount = 5000 }
			},
			{
				boost(1), -- inferred equivalent call
				{ kind = "revives", amount = 2 }
			},
			{
				{ kind = "costume", id = "outfit_skeleton" },
				{ kind = "money", amount = 5500 }
			},
			{
				{ kind = "money", amount = 3000 },
				{ kind = "crate", series = "Necro", amount = 1 }
			},
			{
				{ kind = "revives", amount = 1 },
				boost(2) -- inferred equivalent call
			},
			{
				{ kind = "money", amount = 3000 },
				{ kind = "money", amount = 6000 }
			},
			{
				{ kind = "money", amount = 3500 },
				{ kind = "revives", amount = 3 }
			},
			{
				{ kind = "crate", series = "Necro", amount = 1 },
				{ kind = "money", amount = 7000 }
			},
			{
				{ kind = "money", amount = 3500 },
				{ kind = "crate", series = "Necro", amount = 1 }
			},
			{
				{ kind = "money", amount = 3500 },
				{ kind = "money", amount = 7000 }
			},
			{
				{ kind = "money", amount = 3500 },
				boost(2) -- inferred equivalent call
			},
			{
				boost(1), -- inferred equivalent call
				{ kind = "money", amount = 8000 }
			},
			{
				{ kind = "money", amount = 4000 },
				boost(3) -- inferred equivalent call
			},
			{
				{ kind = "revives", amount = 1 },
				{ kind = "crate", series = "Necro", amount = 1 }
			},
			{
				{ kind = "money", amount = 4000 },
				{ kind = "money", amount = 10000 }
			},
			{
				{ kind = "money", amount = 4000 },
				{ kind = "revives", amount = 3 }
			},
			{
				{ kind = "money", amount = 5000 },
				{ kind = "crate", series = "Necro", amount = 1 }
			},
			{
				{ kind = "crate", series = "Necro", amount = 1 },
				{ kind = "costume", id = "outfit_necrolord" }
			}
		}
	},
	{
		id = 2,
		name = "Season 2",
		title = "Neon Dojo",
		startsAt = 1793923200,
		endsAt = 1796342400,
		poster = "rbxassetid://90224374708010",
		pixelPoster = "poster_Season2",
		pixelBanner = "banner_Season2",
		tint = Color3.fromRGB(255, 70, 90),
		cards = "red",
		perks = {
			signature = "Shadow Ninja outfit (Exclusive)",
			more = "Ninja Mask and Shadow Tabi"
		},
		featured = "Unlock the Shadow Ninja outfit!",
		tiers = {
			{
				{ kind = "crate", series = "Dojo", amount = 1 },
				{ kind = "crate", series = "Dojo", amount = 1 }
			},
			{
				{ kind = "money", amount = 1000 },
				{ kind = "money", amount = 2000 }
			},
			{
				{ kind = "money", amount = 1000 },
				{ kind = "money", amount = 2500 }
			},
			{
				boost(1), -- inferred equivalent call
				{ kind = "revives", amount = 1 }
			},
			{
				{ kind = "money", amount = 1500 },
				boost(2) -- inferred equivalent call
			},
			{
				{ kind = "revives", amount = 1 },
				{ kind = "money", amount = 2500 }
			},
			{
				{ kind = "money", amount = 1500 },
				{ kind = "crate", series = "Dojo", amount = 1 }
			},
			{
				{ kind = "money", amount = 1500 },
				boost(1) -- inferred equivalent call
			},
			{
				{ kind = "money", amount = 2000 },
				{ kind = "money", amount = 3000 }
			},
			{
				{ kind = "crate", series = "Dojo", amount = 1 },
				{ kind = "revives", amount = 2 }
			},
			{
				{ kind = "money", amount = 2000 },
				{ kind = "crate", series = "Dojo", amount = 1 }
			},
			{
				{
					egg("Star:2"), -- inferred equivalent call
					{ kind = "money", amount = 2000 }
				},
				{ kind = "money", amount = 3500 }
			},
			{
				{ kind = "money", amount = 2000 },
				boost(1) -- inferred equivalent call
			},
			{
				boost(1), -- inferred equivalent call
				{ kind = "crate", series = "Dojo", amount = 1 }
			},
			{
				{ kind = "costume", id = "shoes_tabi" },
				{ kind = "revives", amount = 2 }
			},
			{
				{ kind = "money", amount = 2500 },
				{
					egg("Star:2"), -- inferred equivalent call
					{ kind = "money", amount = 4000 }
				}
			},
			{
				{ kind = "revives", amount = 1 },
				{ kind = "revives", amount = 2 }
			},
			{
				{ kind = "money", amount = 2500 },
				{ kind = "crate", series = "Dojo", amount = 1 }
			},
			{
				{ kind = "money", amount = 2500 },
				{ kind = "money", amount = 4500 }
			},
			{
				{ kind = "crate", series = "Dojo", amount = 1 },
				{ kind = "costume", id = "boots_shinobi" }
			},
			{
				{ kind = "money", amount = 2500 },
				boost(2) -- inferred equivalent call
			},
			{
				{ kind = "money", amount = 3000 },
				{ kind = "crate", series = "Dojo", amount = 1 }
			},
			{
				{ kind = "money", amount = 3000 },
				{ kind = "money", amount = 5000 }
			},
			{
				boost(1), -- inferred equivalent call
				{ kind = "revives", amount = 2 }
			},
			{
				{
					{ kind = "costume", id = "top_shinobi" },
					{ kind = "costume", id = "bottom_shinobi" }
				},
				{ kind = "money", amount = 5500 }
			},
			{
				{ kind = "money", amount = 3000 },
				{ kind = "crate", series = "Dojo", amount = 1 }
			},
			{
				{ kind = "revives", amount = 1 },
				boost(2) -- inferred equivalent call
			},
			{
				{ kind = "money", amount = 3000 },
				{
					egg("Star:2"), -- inferred equivalent call
					{ kind = "money", amount = 6000 }
				}
			},
			{
				{ kind = "money", amount = 3500 },
				{ kind = "revives", amount = 3 }
			},
			{
				{ kind = "crate", series = "Dojo", amount = 1 },
				{ kind = "costume", id = "hat_ninjamask" }
			},
			{
				{ kind = "money", amount = 3500 },
				{ kind = "crate", series = "Dojo", amount = 1 }
			},
			{
				{ kind = "money", amount = 3500 },
				{ kind = "money", amount = 7000 }
			},
			{
				{
					egg("Star:2"), -- inferred equivalent call
					{ kind = "money", amount = 3500 }
				},
				boost(2) -- inferred equivalent call
			},
			{
				boost(1), -- inferred equivalent call
				{ kind = "money", amount = 8000 }
			},
			{
				{ kind = "money", amount = 4000 },
				boost(3) -- inferred equivalent call
			},
			{
				{ kind = "revives", amount = 1 },
				{ kind = "crate", series = "Dojo", amount = 1 }
			},
			{
				{ kind = "money", amount = 4000 },
				{
					egg("Star:2"), -- inferred equivalent call
					{ kind = "money", amount = 10000 }
				}
			},
			{
				{ kind = "money", amount = 4000 },
				{ kind = "revives", amount = 3 }
			},
			{
				{ kind = "money", amount = 5000 },
				{ kind = "crate", series = "Dojo", amount = 1 }
			},
			{
				{ kind = "crate", series = "Dojo", amount = 1 },
				{
					{ kind = "costume", id = "top_shadowninja" },
					{ kind = "costume", id = "bottom_shadowninja" },
					{ kind = "crate", series = "Dojo", amount = 2 }
				}
			}
		}
	},
	{
		id = 3,
		name = "Season 3",
		title = "Deep Freeze",
		startsAt = 1796342400,
		endsAt = 1798761600,
		poster = "rbxassetid://90224374708010",
		pixelPoster = "poster_Season3",
		pixelBanner = "banner_Season3",
		tint = Color3.fromRGB(120, 200, 255),
		cards = "ice",
		perks = {
			signature = "Frost Mage Robe (Exclusive)",
			more = "Frost Mage Hat and Trapper Hat"
		},
		featured = "Brave the coldest season yet!",
		camp = "winter",
		tiers = {
			{
				{ kind = "crate", series = "Frost", amount = 1 },
				{ kind = "crate", series = "Frost", amount = 1 }
			},
			{
				{ kind = "money", amount = 1000 },
				{ kind = "money", amount = 2000 }
			},
			{
				{ kind = "money", amount = 1000 },
				{ kind = "money", amount = 2500 }
			},
			{
				boost(1), -- inferred equivalent call
				{ kind = "revives", amount = 1 }
			},
			{
				{ kind = "money", amount = 1500 },
				boost(2) -- inferred equivalent call
			},
			{
				{ kind = "revives", amount = 1 },
				{ kind = "money", amount = 2500 }
			},
			{
				{ kind = "money", amount = 1500 },
				{ kind = "crate", series = "Frost", amount = 1 }
			},
			{
				{ kind = "money", amount = 1500 },
				boost(1) -- inferred equivalent call
			},
			{
				{ kind = "money", amount = 2000 },
				{ kind = "money", amount = 3000 }
			},
			{
				{ kind = "crate", series = "Frost", amount = 1 },
				{ kind = "revives", amount = 2 }
			},
			{
				{ kind = "money", amount = 2000 },
				{ kind = "crate", series = "Frost", amount = 1 }
			},
			{
				{
					egg("Star:3"), -- inferred equivalent call
					{ kind = "money", amount = 2000 }
				},
				{ kind = "money", amount = 3500 }
			},
			{
				{ kind = "money", amount = 2000 },
				boost(1) -- inferred equivalent call
			},
			{
				boost(1), -- inferred equivalent call
				{ kind = "crate", series = "Frost", amount = 1 }
			},
			{
				{ kind = "costume", id = "boots_snow" },
				{ kind = "revives", amount = 2 }
			},
			{
				{ kind = "money", amount = 2500 },
				{
					egg("Star:3"), -- inferred equivalent call
					{ kind = "money", amount = 4000 }
				}
			},
			{
				{ kind = "revives", amount = 1 },
				{ kind = "revives", amount = 2 }
			},
			{
				{ kind = "money", amount = 2500 },
				{ kind = "crate", series = "Frost", amount = 1 }
			},
			{
				{ kind = "money", amount = 2500 },
				{ kind = "money", amount = 4500 }
			},
			{
				{ kind = "crate", series = "Frost", amount = 1 },
				{ kind = "costume", id = "hat_frostmage" }
			},
			{
				{ kind = "money", amount = 2500 },
				boost(2) -- inferred equivalent call
			},
			{
				{ kind = "money", amount = 3000 },
				{ kind = "crate", series = "Frost", amount = 1 }
			},
			{
				{ kind = "money", amount = 3000 },
				{ kind = "money", amount = 5000 }
			},
			{
				boost(1), -- inferred equivalent call
				{ kind = "revives", amount = 2 }
			},
			{
				{
					{ kind = "costume", id = "top_knit" },
					{ kind = "costume", id = "bottom_snowpants" }
				},
				{ kind = "money", amount = 5500 }
			},
			{
				{ kind = "money", amount = 3000 },
				{ kind = "crate", series = "Frost", amount = 1 }
			},
			{
				{ kind = "revives", amount = 1 },
				boost(2) -- inferred equivalent call
			},
			{
				{ kind = "money", amount = 3000 },
				{
					egg("Star:3"), -- inferred equivalent call
					{ kind = "money", amount = 6000 }
				}
			},
			{
				{ kind = "money", amount = 3500 },
				{ kind = "revives", amount = 3 }
			},
			{
				{ kind = "crate", series = "Frost", amount = 1 },
				{ kind = "costume", id = "hat_trapper" }
			},
			{
				{ kind = "money", amount = 3500 },
				{ kind = "crate", series = "Frost", amount = 1 }
			},
			{
				{ kind = "money", amount = 3500 },
				{ kind = "money", amount = 7000 }
			},
			{
				{
					egg("Star:3"), -- inferred equivalent call
					{ kind = "money", amount = 3500 }
				},
				boost(2) -- inferred equivalent call
			},
			{
				boost(1), -- inferred equivalent call
				{ kind = "money", amount = 8000 }
			},
			{
				{ kind = "money", amount = 4000 },
				boost(3) -- inferred equivalent call
			},
			{
				{ kind = "revives", amount = 1 },
				{ kind = "crate", series = "Frost", amount = 1 }
			},
			{
				{ kind = "money", amount = 4000 },
				{
					egg("Star:3"), -- inferred equivalent call
					{ kind = "money", amount = 10000 }
				}
			},
			{
				{ kind = "money", amount = 4000 },
				{ kind = "revives", amount = 3 }
			},
			{
				{ kind = "money", amount = 5000 },
				{ kind = "crate", series = "Frost", amount = 1 }
			},
			{
				{ kind = "crate", series = "Frost", amount = 1 },
				{
					{ kind = "costume", id = "top_frostmage" },
					{ kind = "costume", id = "bottom_frostmage" },
					{ kind = "crate", series = "Frost", amount = 2 }
				}
			}
		}
	}
}

Season.byId = {}

for _, item in Season.list do
	Season.byId[item.id] = item
	local tiers = {}

	for k, tier in item.tiers do
		local v = {}

		for k2, v2 in { "free", "premium" } do
			local v3 = tier[k2]
			v[v2] = v3 == nil and {} or v3.kind and { v3 } or v3

			for _, v4 in v[v2] do
				if v4.kind == "egg" then
					v.eggs = true
				end
			end
		end

		v.signature = k == Season.maxTier
		tiers[k] = v
	end

	item.tiers = tiers
end

function Season.clock(p: number)
	return p + Leaderboards.timeShift()
end

function Season.opened(p, p2: number): boolean
	return p == nil or p.opensAt == nil or Season.clock(p2) >= p.opensAt
end

Season.previewAttribute = "PreviewSeasonItems"
function Season.previewing(instance): boolean
	return instance ~= nil and instance:GetAttribute(Season.previewAttribute) == true
end

function Season.current(p: number)
	local clock = Season.clock(p)
	local v = nil

	for _, item in Season.list do
		if item.startsAt <= clock then
			v = item
		end
	end

	if not v then
		return Season.list[1], "upcoming"
	end

	if clock < v.endsAt then
		return v, "active"
	end

	return v, "ended"
end

function Season.campTheme(p: number)
	if RunService:IsStudio() then
		local campWinter = workspace:GetAttribute("CampWinter")

		if campWinter == true then
			return "winter"
		elseif campWinter == false then
			return nil
		end
	end

	local current, v = Season.current(p)
	return if v == "active" then current.camp else nil
end

function Season.available(p)
	return Season.released or Admins.canCheat(p)
end

function Season.tierOf(p: number)
	return (math.min(Season.maxTier, 1 + p // Season.tierXp))
end

function Season.progressOf(p: number)
	if Season.tierOf(p) >= Season.maxTier then
		return 0, 0
	end

	return p % Season.tierXp, Season.tierXp
end

function Season.matchXp(p: number, p2: number)
	return (math.min(Season.matchXpCap, Season.waveXp * math.max(0, p - 1) + math.floor(p2 * Season.killXp)))
end

function Season.hasBit(p: number, p2: number): boolean
	return p // 2 ^ (p2 - 1) % 2 == 1
end

function Season.withBit(p: number, p2: number)
	if Season.hasBit(p, p2) then
		return p
	end

	return p + 2 ^ (p2 - 1)
end

local v = nil
function Season.eggShown(p)
	v = v or require(script.Parent.Pets)
	return v.on() and v.eggOf(p.key) ~= nil
end

function Season.rewardsOf(p, p2: number, p3: string, flag: boolean?, p4: number?)
	local tier = p.tiers[p2]
	local v2 = not tier and {} or tier[p3]

	if p3 == "free" and flag and not (p4 and p2 < p4) then
		flag = false
	end

	if not (flag or tier and tier.eggs) then
		return v2
	end

	local result = {}
	local v3

	if p3 == "free" then
		v3 = Season.freeCrateSwapMoney
	else
		v3 = Season.crateSwapMoney
	end

	for _, v4 in v2 do
		if v4.kind == "egg" then
			if Season.eggShown(v4) then
				if flag and p3 ~= "free" then
					table.insert(result, {
						kind = "money",
						amount = Season.crateSwapMoney * (v4.amount or 1),
						swapped = true,
						egg = true
					})
				else
					table.insert(result, v4)
				end
			end
		elseif flag and v4.kind == "crate" then
			table.insert(result, {
				kind = "money",
				amount = v3 * v4.amount,
				swapped = true
			})
		else
			table.insert(result, v4)
		end
	end

	return result
end

function Season.premiumHighlights(p)
	local id = nil
	local total = 0
	local v2 = nil
	local total2 = 0
	local v3 = nil

	for i = 1, Season.maxTier do
		for _, v4 in p.tiers[i].premium do
			if v4.kind == "crate" then
				total2 += v4.amount
				v3 = v3 or v4.series
			elseif v4.kind == "egg" then
				if Season.eggShown(v4) then
					total += v4.amount or 1
					v2 = v2 or v4.key
				end
			elseif v4.kind == "costume" and i == Season.maxTier and not id then
				id = v4.id
			end
		end
	end

	return total2, id, v3, total, v2
end

local v2 = { "egg", "crate", "costume", "money", "boost", "revives" }
function Season.passedPremium(p, p2: number, flag: boolean?)
	local v3 = {}

	for i = 1, math.min(p2, Season.maxTier) do
		for _, v4 in Season.rewardsOf(p, i, "premium", flag) do
			local v5 = v3[v4.kind]

			if not v5 then
				v5 = { kind = v4.kind, amount = 0 }
				v3[v4.kind] = v5
			end

			if v4.kind == "costume" then
				v5.amount += 1
				v5.ids = v5.ids or {}
				table.insert(v5.ids, v4.id)
			else
				v5.amount += v4.amount or 0
				v5.series = v5.series or v4.series
				v5.key = v5.key or v4.key
			end
		end
	end

	local result = {}

	for _, v4 in v2 do
		if v3[v4] and v3[v4].amount > 0 then
			table.insert(result, v3[v4])
		end
	end

	return result
end

function Season:crateSeriesOf()
	if self.crateSeries ~= nil then
		return self.crateSeries or nil
	end

	self.crateSeries = false

	for i = 1, Season.maxTier do
		for _, v3 in { "free", "premium" } do
			for _, v4 in self.tiers[i][v3] do
				if v4.kind ~= "crate" or self.crateSeries then
					continue
				end

				self.crateSeries = v4.series
			end
		end
	end

	return self.crateSeries or nil
end

function Season.bonusReward(p, p2: number, p3: number)
	if p2 % Season.bonusCrateEvery ~= 0 then
		return Season.bonusCycle[(p2 - 1) % #Season.bonusCycle + 1]
	end

	local crateSeries = Season.crateSeriesOf(p)

	if crateSeries and p3 < Season.bonusCrates then
		return crate(crateSeries) -- inferred equivalent call
	end

	return money(Season.bonusCrateMoney) -- inferred equivalent call
end

function Season.bonusReached(p)
	return (math.min((typeof(p.over) ~= "number" and 0 or p.over) // Season.bonusEvery, Season.bonusMax))
end

function Season.bonusReady(p)
	local v3 = typeof(p.overGot) ~= "number" and 0 or p.overGot
	return (math.max(0, Season.bonusReached(p) - v3))
end

function Season.bonusProgress(p)
	local v3 = typeof(p.over) ~= "number" and 0 or p.over

	if Season.bonusReached(p) >= Season.bonusMax then
		return Season.bonusEvery, Season.bonusEvery
	end

	return v3 % Season.bonusEvery, Season.bonusEvery
end

function Season.claimableCount(data, p: string?)
	local v3 = data and Season.byId[data.id]

	if not v3 or p == "upcoming" then
		return 0
	end

	local count = 0

	for i = 1, Season.tierOf(data.xp) do
		local tier = v3.tiers[i]

		if #tier.free > 0 and not Season.hasBit(data.free, i) then
			count += 1
		end

		if not data.premium or not (#tier.premium > 0) or Season.hasBit(data.paid, i) then
			continue
		end

		count += 1
	end

	return count + Season.bonusReady(data)
end

return Season