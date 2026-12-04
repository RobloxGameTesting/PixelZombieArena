local Crates = require(script.Parent.Crates)
local withCommas = require(script.Parent.Parent.Util.withCommas)

local Store = {}

Store.passes = {
	StarterPack = {
		id = 2005406338,
		order = 1,
		name = "Starter Pack",
		price = 49,
		icon = "starterPack",
		perks = { "15,000 Money", "3 Revive Tickets", "1 Diamond Boost" },
		note = "Only once per player",
		money = 15000,
		revives = 3,
		crates = 1,
		tag = "ONE-TIME DEAL"
	},
	DoubleMoney = {
		id = 2006558344,
		order = 2,
		name = "2x Money",
		price = 299,
		icon = "doubleMoney",
		perks = { "Double Money from every match", "Every wave you survive", "Yours forever" },
		shortPerks = { "2x Money every match", "Every wave you survive", "Yours forever" },
		moneyBonus = 1
	},
	DoubleXp = {
		id = 2070876785,
		order = 3,
		name = "2x XP",
		price = 299,
		icon = "doubleXp",
		perks = { "Double Mastery XP for every class", "Double Camp XP", "Yours forever" },
		shortPerks = { "2x Mastery XP", "2x Camp XP", "Yours forever" },
		line = "Level up every class twice as fast."
	},
	VIP = {
		id = 2006858339,
		order = 4,
		name = "VIP",
		price = 399,
		icon = "vip",
		perks = {
			"+25% Money from every match",
			"1 free revive every match",
			"+200 diamonds at match start",
			"VIP badge on your nameplate"
		},
		shortPerks = {
			"+25% Money every match",
			"1 free revive every match",
			"+200 diamonds at start",
			"VIP badge by your name"
		},
		moneyBonus = 0.25,
		freeRevives = 1,
		startDiamonds = 200
	}
}

Store.products = {
	MoneyPouch = {
		id = 3715940769,
		order = 1,
		name = "Money Pouch",
		price = 49,
		icon = "moneyPouch",
		money = 4000,
		firstDouble = true,
		hint = "Enough for an Uncommon gun"
	},
	MoneyStack = {
		id = 3715940773,
		order = 2,
		name = "Money Stack",
		price = 149,
		icon = "moneyStack",
		money = 15000,
		firstDouble = true,
		hint = "A new class or an Epic gun"
	},
	MoneyBag = {
		id = 3715940781,
		order = 3,
		name = "Money Bag",
		price = 399,
		icon = "moneyBag",
		money = 45000,
		firstDouble = true,
		hint = "Enough for a Legendary gun"
	},
	MoneyVault = {
		id = 3715940786,
		order = 4,
		name = "Money Vault",
		price = 899,
		icon = "moneyVault",
		money = 120000,
		firstDouble = true,
		hint = "An Epic class or two Legendary guns",
		tag = "BEST VALUE"
	},
	Revive = {
		id = 3715940796,
		order = 5,
		name = "Revive Ticket",
		price = 25,
		icon = "reviveTicket",
		revives = 1
	},
	Revive5 = {
		id = 3715973858,
		order = 6,
		name = "5 Revive Tickets",
		price = 99,
		icon = "reviveTickets5",
		revives = 5
	},
	Revive20 = {
		id = 3715973865,
		order = 7,
		name = "20 Revive Tickets",
		price = 299,
		icon = "reviveTickets20",
		revives = 20,
		tag = "BEST VALUE"
	},
	DiamondCrate = {
		id = 3715940802,
		order = 8,
		name = "Diamond Boost",
		price = 35,
		icon = "diamondBoost",
		crates = 1,
		perks = { "+1,000 diamonds in a match", "Saved until you use it" }
	},
	NecroCrate1 = {
		id = 3716859976,
		order = 9,
		name = "Necro Crate",
		price = 79,
		icon = "necroCrate",
		lootSeries = "Necro",
		lootCount = 1
	},
	NecroCrate3 = {
		id = 3716859980,
		order = 10,
		name = "3 Necro Crates",
		price = 199,
		icon = "necroCrate",
		lootSeries = "Necro",
		lootCount = 3
	},
	NecroCrate10 = {
		id = 3716859987,
		order = 11,
		name = "10 Necro Crates",
		price = 649,
		icon = "necroCrate",
		lootSeries = "Necro",
		lootCount = 10,
		tag = "BEST VALUE"
	},
	DojoCrate1 = {
		id = 3721842057,
		order = 17,
		name = "Dojo Crate",
		price = 79,
		icon = "crate",
		lootSeries = "Dojo",
		lootCount = 1
	},
	DojoCrate3 = {
		id = 3721842062,
		order = 18,
		name = "3 Dojo Crates",
		price = 199,
		icon = "crate",
		lootSeries = "Dojo",
		lootCount = 3
	},
	DojoCrate10 = {
		id = 3721842071,
		order = 19,
		name = "10 Dojo Crates",
		price = 649,
		icon = "crate",
		lootSeries = "Dojo",
		lootCount = 10,
		tag = "BEST VALUE"
	},
	StarEgg1 = {
		id = 3728448278,
		order = 20,
		name = "Star Egg",
		price = 49,
		icon = "egg_Star",
		petEggs = 1
	},
	StarEgg3 = {
		id = 3728448282,
		order = 21,
		name = "3 Star Eggs",
		price = 129,
		icon = "egg_Star",
		petEggs = 3
	},
	StarEgg10 = {
		id = 3728448287,
		order = 22,
		name = "10 Star Eggs",
		price = 399,
		icon = "egg_Star",
		petEggs = 10,
		tag = "BEST VALUE"
	},
	KrakenCrate1 = {
		id = 3730540895,
		order = 23,
		name = "Kraken Crate",
		price = 59,
		icon = "krakenCrate",
		lootSeries = "Kraken",
		lootCount = 1
	},
	KrakenCrate3 = {
		id = 3730540905,
		order = 24,
		name = "3 Kraken Crates",
		price = 149,
		icon = "krakenCrate",
		lootSeries = "Kraken",
		lootCount = 3
	},
	KrakenCrate10 = {
		id = 3730540919,
		order = 25,
		name = "10 Kraken Crates",
		price = 499,
		icon = "krakenCrate",
		lootSeries = "Kraken",
		lootCount = 10,
		tag = "BEST VALUE"
	},
	LabCrate1 = {
		id = 3732951337,
		order = 26,
		name = "Lab Crate",
		price = 79,
		icon = "labCrate",
		lootSeries = "Overseer",
		lootCount = 1
	},
	LabCrate3 = {
		id = 3732951343,
		order = 27,
		name = "3 Lab Crates",
		price = 199,
		icon = "labCrate",
		lootSeries = "Overseer",
		lootCount = 3
	},
	LabCrate10 = {
		id = 3732951349,
		order = 28,
		name = "10 Lab Crates",
		price = 649,
		icon = "labCrate",
		lootSeries = "Overseer",
		lootCount = 10,
		tag = "BEST VALUE"
	},
	FrostCrate1 = {
		id = 3733788050,
		order = 29,
		name = "Frost Crate",
		price = 79,
		icon = "frostCrate",
		lootSeries = "Frost",
		lootCount = 1
	},
	FrostCrate3 = {
		id = 3733788078,
		order = 30,
		name = "3 Frost Crates",
		price = 199,
		icon = "frostCrate",
		lootSeries = "Frost",
		lootCount = 3
	},
	FrostCrate10 = {
		id = 3733788106,
		order = 31,
		name = "10 Frost Crates",
		price = 649,
		icon = "frostCrate",
		lootSeries = "Frost",
		lootCount = 10,
		tag = "BEST VALUE"
	},
	HolidayCrate1 = {
		id = 3735670144,
		order = 32,
		name = "Holiday Crate",
		price = 59,
		icon = "holidayCrate",
		lootSeries = "Holiday",
		lootCount = 1
	},
	HolidayCrate3 = {
		id = 3735670154,
		order = 33,
		name = "3 Holiday Crates",
		price = 149,
		icon = "holidayCrate",
		lootSeries = "Holiday",
		lootCount = 3
	},
	HolidayCrate10 = {
		id = 3735670163,
		order = 34,
		name = "10 Holiday Crates",
		price = 499,
		icon = "holidayCrate",
		lootSeries = "Holiday",
		lootCount = 10,
		tag = "BEST VALUE"
	},
	SeasonPremium = {
		id = 3716967671,
		order = 12,
		name = "Season Pass Premium",
		price = 299,
		icon = "seasonPass",
		season = "premium"
	},
	SeasonPremiumPlus = {
		id = 3716967683,
		order = 13,
		name = "Season Pass Premium+",
		price = 999,
		icon = "seasonPass",
		season = "premiumPlus",
		seasonTiers = 15
	},
	SeasonTier1 = {
		id = 3716967697,
		order = 14,
		name = "Season Tier",
		price = 49,
		icon = "seasonTier",
		season = "tiers",
		seasonTiers = 1
	},
	SeasonTier10 = {
		id = 3716967703,
		order = 15,
		name = "10 Season Tiers",
		price = 349,
		icon = "seasonTier",
		season = "tiers",
		seasonTiers = 10
	},
	DailyDeal = {
		id = 3716982053,
		order = 16,
		name = "Daily Deal",
		price = 99,
		icon = "dailyDeal",
		deal = true
	},
	StarterDeal = {
		id = 3736269714,
		order = 17,
		name = "Starter Pack Deal",
		price = 29,
		icon = "starterPack",
		money = 15000,
		revives = 3,
		crates = 1,
		starterDeal = true
	}
}

Store.starterDeal = { product = "StarterDeal", time = 3600 }

function Store.hasStarter(p, p2): boolean
	if p and p.StarterPack then
		return true
	end

	local starterDeal = p2 and p2.starterDeal
	return typeof(starterDeal) == "table" and starterDeal.bought == true
end

Store.dealReleased = false
Store.dealProduct = "DailyDeal"
Store.deals = {
	{
		id = "necro",
		name = "Necro Bundle",
		seriesName = true,
		icon = "necroCrate",
		lootCrates = 2,
		revives = 1,
		needsCrates = true
	},
	{
		id = "survivor",
		name = "Survivor Bundle",
		icon = "reviveTickets5",
		money = 10000,
		revives = 2,
		boosts = 1
	},
	{
		id = "cash",
		name = "Cash Bundle",
		icon = "moneyBag",
		money = 14000,
		boosts = 1
	},
	{
		id = "boost",
		name = "Boost Bundle",
		icon = "diamondBoost",
		revives = 3,
		boosts = 3
	},
	{
		id = "crateCash",
		name = "Crate & Cash",
		icon = "necroCrate",
		lootCrates = 1,
		money = 8000,
		boosts = 1,
		needsCrates = true
	}
}

Store.dealById = {}

for _, deal in Store.deals do
	Store.dealById[deal.id] = deal
end

function Store.dealSeriesOf(p: number)
	return Crates.currentSeries(p * 86400)
end

function Store.dealNameOf(p, p2)
	if p.seriesName and p2 then
		return `{p2.short} Bundle`
	end

	return p.name
end

function Store.dealIconOf(p, p2)
	return if p.lootCrates and p2 then p2.icon else p.icon
end

function Store.dealAvailable(_)
	return Store.dealReleased
end

function Store.dealDay(p: number)
	return (math.floor(p / 86400))
end

function Store.dealOf(p: number, flag: boolean)
	local deals = {}

	for _, deal in Store.deals do
		if flag or not deal.needsCrates then
			table.insert(deals, deal)
		end
	end

	return deals[p % #deals + 1]
end

function Store.dealWorth(data, callback)
	local moneyStack = Store.products.MoneyStack
	return (math.floor((data.money or 0) * callback(moneyStack.key) / moneyStack.money + (data.revives or 0) * callback("Revive") + (data.boosts or 0) * callback("DiamondCrate") + (data.lootCrates or 0) * callback("NecroCrate1")))
end

function Store.dealLines(data, value: string?)
	local v = {}
	local function plural(p: number, p2: string, p3: string)
		if p ~= 1 then
			p2 = p3
		end

		return `{p} {p2}`
	end

	if data.money then
		table.insert(v, `{withCommas(data.money)} Money`)
	end

	if data.lootCrates then
		local v2 = value or "Crate"
		local lootCrates = data.lootCrates
		local v3 = `{v2}s`

		if lootCrates == 1 then
			v3 = v2
		end

		table.insert(v, `{lootCrates} {v3}`)
	end

	if data.revives then
		local revives = data.revives
		table.insert(v, `{revives} {revives == 1 and "Revive Ticket" or "Revive Tickets"}`)
	end

	if data.boosts then
		local boosts = data.boosts
		table.insert(v, `{boosts} {boosts == 1 and "Diamond Boost" or "Diamond Boosts"}`)
	end

	return v
end

Store.ticketPacks = { "Revive", "Revive5", "Revive20" }
Store.ticketPerks = { "Get back up with full health", "Knocks nearby zombies back", "Kept until you need them" }

Store.crateDiamonds = 1000

Store.boostGap = 1
Store.boostTipMatches = 2
Store.lastStandTime = 20
Store.purchaseHold = 30
Store.receiptsKept = 50

Store.byPassId = {}
Store.byProductId = {}

for k, pass in Store.passes do
	pass.key = k
	pass.kind = "pass"
	Store.byPassId[pass.id] = pass
end

for k, product in Store.products do
	product.key = k
	product.kind = "product"

	if product.id then
		Store.byProductId[product.id] = product
	end
end

function Store.get(p: string)
	return Store.passes[p] or Store.products[p]
end

function Store.moneyMultiplier(items)
	local total = 1

	for k in items do
		local pass = Store.passes[k]

		if pass and pass.moneyBonus then
			total += pass.moneyBonus
		end
	end

	return total
end

function Store.ticketSaving(p, callback)
	local revive = Store.products.Revive

	if not p.revives or p == revive then
		return nil
	end

	local v = callback(revive.key) * p.revives
	local v2 = math.floor((1 - callback(p.key) / v) * 100 + 0.5)
	return if v2 > 0 then v2 else nil
end

function Store.worth(data, callback)
	local moneyStack = Store.products.MoneyStack
	local v = (data.money or 0) * callback(moneyStack.key) / moneyStack.money + (data.revives or 0) * callback("Revive") + (data.crates or 0) * callback("DiamondCrate")

	if v > 0 then
		return (math.floor(v))
	end

	return nil
end

function Store.crateSaving(data, callback)
	if not data.lootSeries or data.lootCount <= 1 then
		return nil
	end

	local v = nil

	for _, product in Store.products do
		if product.lootSeries == data.lootSeries and product.lootCount == 1 then
			v = product
		end
	end

	if not v then
		return nil
	end

	local v2 = math.floor((1 - callback(data.key) / (callback(v.key) * data.lootCount)) * 100 + 0.5)
	return if v2 > 0 then v2 else nil
end

function Store.packBonus(data)
	local moneyPouch = Store.products.MoneyPouch

	if not data.money or data.kind ~= "product" or data == moneyPouch then
		return nil
	end

	local v = math.floor((data.money / data.price / (moneyPouch.money / moneyPouch.price) - 1) * 100 + 0.5)
	return if v > 0 then v else nil
end

Store.moneyPacks = { "MoneyPouch", "MoneyStack", "MoneyBag", "MoneyVault" }

function Store.coverPack(p: number, options, _)
	if p <= 0 then
		return nil
	end

	local firstBuys = (options or {}).firstBuys or {}

	for _, moneyPack in Store.moneyPacks do
		local product = Store.products[moneyPack]
		local double

		if product.firstDouble == true then
			double = not firstBuys[moneyPack]
		else
			double = false
		end

		local money

		if double then
			money = product.money * 2
		else
			money = product.money
		end

		if p <= money then
			return { key = moneyPack, money = money, price = product.price, double = double }
		end
	end

	return nil
end

Store.featuredOn = false

Store.cratesStacked = true

Store.shopPlaces = {
	Wipe = true,
	Spectate = true,
	Shortfall = true,
	ShortfallGun = true,
	ShortfallSkill = true,
	ShortfallArmory = true,
	ShortfallClass = true,
	ShortfallOther = true,
	SeasonLine = true,
	ClassTry = true,
	Store = true,
	MoneyPlus = true,
	GetMoney = true,
	CratesLink = true,
	CrateKeeper = true,
	CratesButton = true,
	StoreFeatured = true,
	StoreDeal = true,
	StoreCrates = true,
	StoreSeason = true,
	StorePasses = true,
	StoreMoney = true,
	StoreBoosts = true,
	SeasonTab = true,
	MatchPlus = true,
	MasteryTree = true,
	StoreEggs = true,
	PetsTab = true,
	RaidShop = true,
	HolidayShop = true,
	StarterDeal = true,
	StoreStarterDeal = true,
	ResultPass = true
}

return Store