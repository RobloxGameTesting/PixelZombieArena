local Waves = require(script.Parent.Waves)

local Difficulty = {}

Difficulty.order = { "Normal", "Hard" }

Difficulty.list = {
	Normal = {
		id = "Normal",
		name = "Normal",
		unlockWave = 0,
		hp = 1,
		count = 1,
		damage = 1,
		speed = 1,
		boss = 1,
		specialsEarlier = 0,
		killDiamonds = 1,
		waveBonus = 1,
		money = 1,
		seasonXp = 1,
		board = "wave"
	},
	Hard = {
		id = "Hard",
		name = "Hard",
		unlockWave = 20,
		hp = 1.5,
		count = 1.2,
		damage = 1.4,
		speed = 1.1,
		boss = 1.5,
		specialsEarlier = 3,
		killDiamonds = 1.15,
		waveBonus = 1.1,
		money = 2,
		seasonXp = 1.5,
		bloodMoon = { speed = 1.15, killDiamonds = 2 },
		night = true,
		board = "hard",
		depthFunnel = "HardDepth"
	}
}

function Difficulty.get(p)
	return Difficulty.list[p] or Difficulty.list.Normal
end

function Difficulty.valid(value): boolean
	return typeof(value) == "string" and Difficulty.list[value] ~= nil
end

function Difficulty.unlocked(p, value: number?): boolean
	local item = Difficulty.list[p]
	return item ~= nil and (value or 0) >= item.unlockWave
end

function Difficulty.isBloodMoon(p, p2: number): boolean
	return p.bloodMoon ~= nil and p2 > 0 and p2 % Waves.bossEvery == 0
end

return Difficulty