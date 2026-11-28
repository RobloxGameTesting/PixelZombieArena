local v = {
	Survivor = { image = 75706397719201, w = 482, h = 270 },
	Marksman = { image = 74144024872375, w = 486, h = 271 },
	Engineer = { image = 104764887632672, w = 490, h = 273 },
	Medic = { image = 99925740485481, w = 491, h = 274 },
	Demolitionist = { image = 86393187626225, w = 482, h = 270 },
	Cryo = { image = 118233906455127, w = 483, h = 270 },
	Chemist = { image = 94850630509553, w = 481, h = 270 },
	Brawler = { image = 125595060221313, w = 481, h = 270 },
	Sentinel = { image = 123365893185516, w = 480, h = 270 },
	Titan = { image = 75689516072437, w = 492, h = 275 },
	Necromancer = { image = 103594523943446, w = 482, h = 270 },
	Ninja = { image = 93865925086284, w = 486, h = 270 },
	Tidecaller = { image = 109645438330375, w = 490, h = 274 },
	Mechanist = { image = 78825199829592, w = 483, h = 270 },
	Frostbreaker = { image = 80088769630677, w = 485, h = 271 }
}

return {
	of = function(p: string)
		return v[p]
	end
}