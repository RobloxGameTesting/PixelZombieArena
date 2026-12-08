local Shop = {}
Shop.healthStep = 20
Shop.maxHealthLevel = 20

function Shop.healthPrice(p: number)
	return p * 15 + 25 + p * 5 * p
end

Shop.diamondCapWave = 50

function Shop.capWave(p: number)
	return (math.min(p, Shop.diamondCapWave))
end

function Shop.diamondsPerKill(p, p2: number, p3: number?)
	local v = (p.diamonds or 1) * (1 + 0.08 * (Shop.capWave(p2) - 1))

	if p3 and p3 ~= 1 then
		return v / p3
	end

	return (math.max(1, (math.round(v))))
end

function Shop.waveBonus(p: number)
	return 50 + 6 * Shop.capWave(p)
end

Shop.supply = {
	fromWave = 3,
	interval = { 30, 45 },
	partyRate = 0.25,
	maxOnGround = 2,
	fallTime = 0.8,
	life = 20,
	blink = 4,
	pickupRadius = 36,
	distance = { 220, 560 },
	healChance = 0.5,
	heal = 0.25,
	battery = {
		fromWave = 30,
		mix = { heal = 0.5, diamonds = 0.25, battery = 0.25 },
		gain = 15,
		deepFrom = 100,
		deepGain = 25,
		maxOnGround = 1
	}
}

function Shop.supplyDiamonds(p: number)
	return math.max(1, Shop.capWave(p)) * 20 + 100
end

Shop.teamKillShare = 0.3

Shop.removeRefund = 0.2

Shop.gunPowerStep = 0.15
Shop.gunPowerMax = 5

function Shop.gunPowerPrice(p: number)
	return p * 300 + 600
end

Shop.skipBonusShare = 0.2

Shop.comboWindow = 3
Shop.comboTiers = {
	{ at = 10, bonus = 0.1 },
	{ at = 25, bonus = 0.2 },
	{ at = 50, bonus = 0.3 },
	{ at = 100, bonus = 0.4 }
}

function Shop.comboTier(p: number)
	local v = 0
	local v2 = 0

	for k, comboTier in Shop.comboTiers do
		if not (comboTier.at <= p) then
			continue
		end

		v2 = comboTier.bonus
		v = k
	end

	return v, v2
end

Shop.placeCell = 44

function Shop.onGrid(p): boolean
	return p.kind == "Wall"
		or p.kind == "Turret"
		or p.kind == "Flame"
		or p.kind == "Tesla"
		or p.kind == "Bunker"
		or p.kind == "Medic"
		or p.kind == "Cryo"
		or p.kind == "Vent"
		or p.kind == "Arm"
		or p.kind == "Laser"
end

function Shop.placeCellOf(p: number, p2: number)
	local placeCell = Shop.placeCell
	return math.round(p / placeCell) * placeCell, math.round(p2 / placeCell) * placeCell
end

function Shop.placeCenterOf(p, p2: number, p3: number)
	local placeCell = Shop.placeCell

	if (p.cells or 1) % 2 == 0 then
		return (math.floor(p2 / placeCell) + 0.5) * placeCell, (math.floor(p3 / placeCell) + 0.5) * placeCell
	end

	return Shop.placeCellOf(p2, p3)
end

function Shop.placeCentersOf(p, p2: number, p3: number)
	if (p.cells or 1) % 2 ~= 0 then
		local placeCell, v = Shop.placeCellOf(p2, p3)
		return { Vector2.new(placeCell, v) }
	end

	local placeCell = Shop.placeCell
	local placeCell2, v = Shop.placeCellOf(p2, p3)
	local vector2s = {}

	for _, v2 in { -0.5, 0.5 } do
		for _, v3 in { -0.5, 0.5 } do
			table.insert(vector2s, Vector2.new(placeCell2 + v2 * placeCell, v + v3 * placeCell))
		end
	end

	table.sort(vector2s, function(a, b): boolean
		local v2 = (a.X - p2) ^ 2 + (a.Y - p3) ^ 2
		local v3 = (b.X - p2) ^ 2 + (b.Y - p3) ^ 2

		if v2 ~= v3 then
			return v2 < v3
		end

		if a.X == b.X then
			return a.Y < b.Y
		end

		return a.X < b.X
	end)

	return vector2s
end

function Shop.coveredCells(p, p2: number, p3: number)
	local cells = p.cells or 1
	local placeCell = Shop.placeCell
	local vector2s = {}

	for i = 1, cells do
		for j = 1, cells do
			local v = (i - (cells + 1) / 2) * placeCell
			local v2 = (j - (cells + 1) / 2) * placeCell
			table.insert(vector2s, Vector2.new(p2 + v, p3 + v2))
		end
	end

	return vector2s
end

function Shop.isPlaced(p)
	return Shop.onGrid(p) or p.kind == "Mine" or p.kind == "Trap"
end

function Shop.gearPrice(data, p: number)
	local v = data.price + (data.priceStep or 0) * p

	if data.maxPrice then
		return (math.min(v, data.maxPrice))
	end

	return v
end

Shop.activeStackCap = 2

function Shop.stackedTime(p: number, p2: number)
	return (math.max(p, (math.min(p + p2, p2 * Shop.activeStackCap))))
end

return Shop