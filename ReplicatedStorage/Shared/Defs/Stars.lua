local Pets = require(script.Parent.Pets)

local Stars = {}

Stars.board = {
	{
		stars = 5,
		reward = { money = 4000 }
	},
	{
		stars = 15,
		reward = { crates = 1, revives = 2 }
	},
	{
		stars = 30,
		reward = { money = 8000, boosts = 1, eggs = 1 }
	},
	{
		stars = 50,
		reward = { crates = 1 }
	},
	{
		stars = 80,
		reward = { money = 15000, boosts = 1, eggs = 1 }
	},
	{
		stars = 110,
		reward = { hat = "hat_cat" },
		big = true
	},
	{
		stars = 160,
		reward = { wing = "wings_butterfly" },
		big = true
	},
	{
		stars = 175,
		reward = { crates = 1, money = 12000, revives = 3, eggs = 1 }
	},
	{
		stars = 225,
		reward = { wing = "wings_angel" },
		big = true
	},
	{
		stars = 265,
		reward = { crates = 1, boosts = 1 }
	},
	{
		stars = 305,
		reward = { wing = "wings_bat" },
		big = true
	},
	{
		stars = 360,
		reward = { crates = 1, money = 17000, revives = 3, eggs = 1 }
	},
	{
		stars = 390,
		reward = { extra = "fx_gold_stars" },
		big = true
	}
}

Stars.repeating = { every = 50, money = 7500, crateEvery = 4, eggEvery = 2 }
Stars.costumeFallbackMoney = 15000

function Stars.lastStars()
	return Stars.board[#Stars.board].stars
end

function Stars.repeatsReached(p: number)
	return (math.max(0, (p - Stars.lastStars()) // Stars.repeating.every))
end

function Stars.repeatReward(p: number)
	local repeating = Stars.repeating
	return {
		money = repeating.money,
		crates = p % repeating.crateEvery == 0 and 1 or nil,
		eggs = p % repeating.eggEvery == 0 and 1 or nil
	}
end

function Stars.eggsOf(p)
	return if p.eggs and Pets.on() then p.eggs else 0
end

function Stars.got(p: number, p2: number)
	return (bit32.btest(p, (bit32.lshift(1, p2 - 1))))
end

function Stars.view(data)
	local total = data.total or 0
	local bar = data.bar or 0
	local repeats = data.repeats or 0
	local result = {
		total = total,
		slots = {},
		ready = 0,
		repeatsReady = 0,
		nextBig = nil
	}

	for k, v in Stars.board do
		local v2 = Stars.got(bar, k) and "got" or v.stars <= total and "ready" or "locked"
		result.slots[k] = v2

		if v2 == "ready" then
			result.ready += 1
		end

		if not v.big or v2 == "got" or result.nextBig then
			continue
		end

		result.nextBig = k
	end

	result.repeatsReady = math.max(0, Stars.repeatsReached(total) - repeats)
	return result
end

return Stars