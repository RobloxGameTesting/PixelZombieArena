local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enemies = require(ReplicatedStorage.Shared.Defs.Enemies)

local v = {
	Rotwing = {
		radius = 15,
		shadow = { y = 0, w = 22, h = 6 },
		pivotY = 0,
		parts = {
			{
				x = -17,
				y = -24,
				w = 18,
				h = 9,
				color = "wing",
				corner = 2
			},
			{
				x = 17,
				y = -24,
				w = 18,
				h = 9,
				color = "wing",
				corner = 2
			},
			{
				x = -25,
				y = -18,
				w = 7,
				h = 9,
				color = "wingDark"
			},
			{
				x = 25,
				y = -18,
				w = 7,
				h = 9,
				color = "wingDark"
			},
			{
				x = 0,
				y = -4,
				w = 7,
				h = 7,
				color = "skinDark"
			},
			{
				x = 0,
				y = -17,
				w = 16,
				h = 20,
				color = "skin",
				corner = 3
			},
			{
				x = 1,
				y = -34,
				w = 15,
				h = 14,
				color = "skin",
				corner = 3,
				mirror = true
			},
			{
				x = -4,
				y = -43,
				w = 4,
				h = 6,
				color = "skinDark",
				mirror = true
			},
			{
				x = 5,
				y = -43,
				w = 4,
				h = 6,
				color = "skinDark",
				mirror = true
			},
			{
				x = 5,
				y = -35,
				w = 4,
				h = 4,
				color = "eye",
				round = true,
				mirror = true
			},
			{
				x = 5,
				y = -29,
				w = 5,
				h = 2,
				color = "mouth",
				mirror = true
			}
		}
	},
	Zombie = {
		radius = 14,
		shadow = { y = 12, w = 26, h = 8 },
		pivotY = 12,
		parts = {
			{
				x = -4,
				y = 8,
				w = 6,
				h = 9,
				color = "pants"
			},
			{
				x = 4,
				y = 8,
				w = 6,
				h = 9,
				color = "pants"
			},
			{
				x = 8,
				y = -4,
				w = 14,
				h = 5,
				color = "skinDark",
				corner = 2,
				mirror = true
			},
			{
				x = 0,
				y = 0,
				w = 18,
				h = 16,
				color = "shirt",
				corner = 4
			},
			{
				x = -3,
				y = 3,
				w = 6,
				h = 5,
				color = "shirtDark",
				mirror = true
			},
			{
				x = 1,
				y = -13,
				w = 20,
				h = 19,
				color = "skin",
				round = true,
				mirror = true
			},
			{
				x = 5,
				y = -14,
				w = 4,
				h = 4,
				color = "eye",
				mirror = true
			},
			{
				x = -1,
				y = -14,
				w = 4,
				h = 4,
				color = "eye",
				mirror = true
			},
			{
				x = 3,
				y = -8,
				w = 7,
				h = 2,
				color = "mouth",
				mirror = true
			},
			{
				x = 9,
				y = 0,
				w = 15,
				h = 5,
				color = "skin",
				corner = 2,
				mirror = true
			}
		}
	},
	Brute = {
		radius = 24,
		shadow = { y = 20, w = 46, h = 14 },
		pivotY = 20,
		parts = {
			{
				x = -9,
				y = 15,
				w = 12,
				h = 12,
				color = "pants"
			},
			{
				x = 9,
				y = 15,
				w = 12,
				h = 12,
				color = "pants"
			},
			{
				x = -21,
				y = 1,
				w = 12,
				h = 26,
				color = "skinDark",
				corner = 6
			},
			{
				x = 21,
				y = 1,
				w = 12,
				h = 26,
				color = "skinDark",
				corner = 6
			},
			{
				x = 0,
				y = 0,
				w = 38,
				h = 32,
				color = "skin",
				corner = 10
			},
			{
				x = 0,
				y = 4,
				w = 32,
				h = 22,
				color = "shirt",
				corner = 7
			},
			{
				x = 2,
				y = -19,
				w = 22,
				h = 20,
				color = "skin",
				round = true,
				mirror = true
			},
			{
				x = 6,
				y = -20,
				w = 5,
				h = 4,
				color = "eye",
				mirror = true
			},
			{
				x = -1,
				y = -20,
				w = 5,
				h = 4,
				color = "eye",
				mirror = true
			},
			{
				x = 3,
				y = -13,
				w = 9,
				h = 3,
				color = "mouth",
				mirror = true
			}
		}
	},
	Tentacle = {
		radius = 20,
		shadow = { y = 3.4, w = 40, h = 12 },
		pivotY = 3.4,
		parts = {
			{
				x = 0,
				y = 0,
				w = 34,
				h = 14,
				color = "skinDark",
				round = true
			},
			{
				x = 2,
				y = -14,
				w = 18,
				h = 28,
				color = "skin",
				corner = 8
			},
			{
				x = 6,
				y = -36,
				w = 14,
				h = 24,
				color = "skin",
				corner = 7,
				mirror = true
			},
			{
				x = 12,
				y = -54,
				w = 10,
				h = 18,
				color = "skin",
				corner = 5,
				mirror = true
			},
			{
				x = 17,
				y = -66,
				w = 7,
				h = 10,
				color = "skinDark",
				corner = 3,
				mirror = true
			},
			{
				x = -4,
				y = -14,
				w = 6,
				h = 6,
				color = "sucker",
				round = true,
				mirror = true
			},
			{
				x = -4,
				y = -24,
				w = 5,
				h = 5,
				color = "sucker",
				round = true,
				mirror = true
			},
			{
				x = 1,
				y = -38,
				w = 5,
				h = 5,
				color = "sucker",
				round = true,
				mirror = true
			},
			{
				x = 8,
				y = -54,
				w = 4,
				h = 4,
				color = "sucker",
				round = true,
				mirror = true
			}
		}
	},
	KrakenHead = {
		radius = 40,
		shadow = { y = 40, w = 96, h = 22 },
		pivotY = 40,
		parts = {
			{
				x = 0,
				y = 36,
				w = 92,
				h = 14,
				color = "skinDark",
				round = true
			},
			{
				x = 0,
				y = -6,
				w = 82,
				h = 84,
				color = "skin",
				round = true
			},
			{
				x = 16,
				y = -34,
				w = 10,
				h = 8,
				color = "barnacle",
				round = true
			},
			{
				x = -24,
				y = -26,
				w = 8,
				h = 6,
				color = "barnacle",
				round = true
			},
			{
				x = -17,
				y = 17,
				w = 13,
				h = 11,
				color = "eye",
				round = true,
				mirror = true
			},
			{
				x = 17,
				y = 17,
				w = 13,
				h = 11,
				color = "eye",
				round = true,
				mirror = true
			},
			{
				x = -12,
				y = 29,
				w = 26,
				h = 6,
				color = "mouth",
				corner = 3,
				mirror = true
			}
		}
	},
	OverseerClaw = {
		radius = 20,
		shadow = { y = 6, w = 34, h = 10 },
		pivotY = 6,
		parts = {
			{
				x = 0,
				y = -46,
				w = 10,
				h = 52,
				color = "metalDark",
				corner = 2
			},
			{
				x = 0,
				y = -18,
				w = 18,
				h = 14,
				color = "metal",
				corner = 3
			},
			{
				x = -9,
				y = -2,
				w = 6,
				h = 16,
				color = "metal",
				corner = 2,
				mirror = true
			},
			{
				x = 9,
				y = -2,
				w = 6,
				h = 16,
				color = "metal",
				corner = 2,
				mirror = true
			},
			{
				x = 0,
				y = -18,
				w = 6,
				h = 6,
				color = "light",
				round = true
			}
		}
	},
	OverseerEye = {
		radius = 40,
		shadow = { y = 30, w = 70, h = 16 },
		pivotY = 30,
		parts = {
			{
				x = 0,
				y = -4,
				w = 80,
				h = 64,
				color = "metalDark",
				corner = 10
			},
			{
				x = 0,
				y = -4,
				w = 64,
				h = 50,
				color = "metal",
				corner = 8
			},
			{
				x = 0,
				y = -4,
				w = 44,
				h = 38,
				color = "white",
				round = true
			},
			{
				x = 0,
				y = -4,
				w = 22,
				h = 22,
				color = "eye",
				round = true
			},
			{
				x = 0,
				y = -4,
				w = 8,
				h = 8,
				color = "pupil",
				round = true
			}
		}
	},
	Cocoon = {
		radius = 16,
		shadow = { y = 11, w = 34, h = 11 },
		pivotY = 11,
		parts = {
			{
				x = 0,
				y = 9,
				w = 34,
				h = 9,
				color = "skinDark",
				round = true
			},
			{
				x = 0,
				y = -6,
				w = 28,
				h = 34,
				color = "skin",
				round = true
			},
			{
				x = -6,
				y = -6,
				w = 3,
				h = 24,
				color = "glow",
				corner = 1
			},
			{
				x = 6,
				y = -6,
				w = 3,
				h = 24,
				color = "glow",
				corner = 1
			},
			{
				x = -11,
				y = -4,
				w = 6,
				h = 20,
				color = "ridge",
				corner = 3
			},
			{
				x = 11,
				y = -4,
				w = 6,
				h = 20,
				color = "ridge",
				corner = 3
			},
			{
				x = 0,
				y = -21,
				w = 12,
				h = 6,
				color = "skinDark",
				round = true
			},
			{
				x = 0,
				y = -20,
				w = 6,
				h = 3,
				color = "glow",
				round = true
			}
		}
	},
	Bloated = {
		radius = 16,
		shadow = { y = 14, w = 34, h = 11 },
		pivotY = 14,
		parts = {
			{
				x = -6,
				y = 11,
				w = 7,
				h = 7,
				color = "pants"
			},
			{
				x = 6,
				y = 11,
				w = 7,
				h = 7,
				color = "pants"
			},
			{
				x = 13,
				y = -3,
				w = 10,
				h = 5,
				color = "skinDark",
				corner = 2,
				mirror = true
			},
			{
				x = 0,
				y = 0,
				w = 30,
				h = 26,
				color = "belly",
				round = true
			},
			{
				x = -6,
				y = -3,
				w = 7,
				h = 7,
				color = "pustule",
				round = true,
				mirror = true
			},
			{
				x = 5,
				y = 5,
				w = 6,
				h = 6,
				color = "pustule",
				round = true,
				mirror = true
			},
			{
				x = 8,
				y = -6,
				w = 4,
				h = 4,
				color = "pustule",
				round = true,
				mirror = true
			},
			{
				x = 2,
				y = -17,
				w = 16,
				h = 15,
				color = "skin",
				round = true,
				mirror = true
			},
			{
				x = 5,
				y = -18,
				w = 3,
				h = 3,
				color = "eye",
				mirror = true
			},
			{
				x = 0,
				y = -18,
				w = 3,
				h = 3,
				color = "eye",
				mirror = true
			},
			{
				x = 3,
				y = -12,
				w = 6,
				h = 2,
				color = "mouth",
				mirror = true
			}
		}
	},
	SentryBot = {
		radius = 14,
		shadow = { y = 11, w = 28, h = 8 },
		pivotY = 11,
		parts = {
			{
				x = -7,
				y = 8,
				w = 8,
				h = 7,
				color = "dark",
				round = true
			},
			{
				x = 7,
				y = 8,
				w = 8,
				h = 7,
				color = "dark",
				round = true
			},
			{
				x = 0,
				y = 1,
				w = 22,
				h = 13,
				color = "metal",
				corner = 2
			},
			{
				x = 0,
				y = 4,
				w = 22,
				h = 3,
				color = "stripe"
			},
			{
				x = 1,
				y = -9,
				w = 16,
				h = 10,
				color = "metalDark",
				corner = 3,
				mirror = true
			},
			{
				x = 4,
				y = -9,
				w = 4,
				h = 4,
				color = "eye",
				round = true,
				mirror = true
			},
			{
				x = 11,
				y = -4,
				w = 10,
				h = 3,
				color = "dark",
				mirror = true
			}
		}
	},
	PatrolDrone = {
		radius = 10,
		shadow = { y = 14, w = 16, h = 5 },
		pivotY = 14,
		parts = {
			{
				x = -9,
				y = -6,
				w = 10,
				h = 2,
				color = "dark"
			},
			{
				x = 9,
				y = -6,
				w = 10,
				h = 2,
				color = "dark"
			},
			{
				x = -9,
				y = -4,
				w = 2,
				h = 3,
				color = "metalDark"
			},
			{
				x = 9,
				y = -4,
				w = 2,
				h = 3,
				color = "metalDark"
			},
			{
				x = 0,
				y = 0,
				w = 16,
				h = 9,
				color = "metal",
				corner = 3
			},
			{
				x = 0,
				y = 2,
				w = 16,
				h = 2,
				color = "stripe"
			},
			{
				x = 3,
				y = -1,
				w = 4,
				h = 4,
				color = "eye",
				round = true,
				mirror = true
			}
		}
	},
	ShieldBot = {
		radius = 16,
		shadow = { y = 13, w = 30, h = 9 },
		pivotY = 13,
		parts = {
			{
				x = -6,
				y = 10,
				w = 7,
				h = 8,
				color = "dark"
			},
			{
				x = 6,
				y = 10,
				w = 7,
				h = 8,
				color = "dark"
			},
			{
				x = 0,
				y = 0,
				w = 22,
				h = 18,
				color = "metal",
				corner = 3
			},
			{
				x = 0,
				y = 5,
				w = 22,
				h = 3,
				color = "stripe"
			},
			{
				x = 1,
				y = -13,
				w = 14,
				h = 10,
				color = "metalDark",
				corner = 3,
				mirror = true
			},
			{
				x = 4,
				y = -13,
				w = 4,
				h = 3,
				color = "eye",
				mirror = true
			}
		}
	}
}

local palette2 = {
	metal = Color3.fromRGB(120, 126, 142),
	metalDark = Color3.fromRGB(70, 76, 92),
	dark = Color3.fromRGB(36, 38, 46),
	stripe = Color3.fromRGB(240, 196, 40),
	eye = Color3.fromRGB(255, 60, 50)
}

local v2 = {
	Rotwing = {
		shape = "Rotwing",
		wobble = 0,
		palette = {
			skin = Color3.fromRGB(122, 150, 104),
			skinDark = Color3.fromRGB(96, 120, 84),
			wing = Color3.fromRGB(92, 70, 112),
			wingDark = Color3.fromRGB(64, 48, 82),
			eye = Color3.fromRGB(235, 60, 50),
			mouth = Color3.fromRGB(60, 30, 30)
		}
	},
	SentryBot = { shape = "SentryBot", wobble = 0, palette = palette2 },
	PatrolDrone = { shape = "PatrolDrone", wobble = 0, palette = palette2 },
	ShieldBot = { shape = "ShieldBot", wobble = 0, palette = palette2 },
	Walker = {
		shape = "Zombie",
		palette = {
			skin = Color3.fromRGB(125, 175, 95),
			skinDark = Color3.fromRGB(100, 145, 80),
			shirt = Color3.fromRGB(95, 110, 145),
			shirtDark = Color3.fromRGB(70, 80, 110),
			pants = Color3.fromRGB(80, 68, 55),
			eye = Color3.fromRGB(235, 60, 50),
			mouth = Color3.fromRGB(60, 30, 30)
		}
	},
	Runner = {
		shape = "Zombie",
		lean = 12,
		palette = {
			skin = Color3.fromRGB(190, 200, 105),
			skinDark = Color3.fromRGB(160, 170, 85),
			shirt = Color3.fromRGB(175, 65, 60),
			shirtDark = Color3.fromRGB(130, 45, 45),
			pants = Color3.fromRGB(60, 58, 75),
			eye = Color3.fromRGB(255, 235, 90),
			mouth = Color3.fromRGB(70, 40, 30)
		}
	},
	Brute = {
		shape = "Brute",
		palette = {
			skin = Color3.fromRGB(95, 135, 80),
			skinDark = Color3.fromRGB(80, 115, 68),
			shirt = Color3.fromRGB(125, 115, 100),
			pants = Color3.fromRGB(70, 62, 55),
			eye = Color3.fromRGB(235, 60, 50),
			mouth = Color3.fromRGB(50, 25, 25)
		}
	},
	EliteBrute = {
		shape = "Brute",
		palette = {
			skin = Color3.fromRGB(150, 100, 175),
			skinDark = Color3.fromRGB(125, 80, 150),
			shirt = Color3.fromRGB(70, 55, 90),
			pants = Color3.fromRGB(55, 45, 65),
			eye = Color3.fromRGB(255, 220, 90),
			mouth = Color3.fromRGB(40, 20, 40)
		}
	},
	Giant = {
		shape = "Brute",
		wobble = 3,
		palette = {
			skin = Color3.fromRGB(110, 80, 130),
			skinDark = Color3.fromRGB(90, 65, 110),
			shirt = Color3.fromRGB(60, 50, 50),
			pants = Color3.fromRGB(45, 40, 45),
			eye = Color3.fromRGB(255, 230, 80),
			mouth = Color3.fromRGB(30, 15, 25),
			horn = Color3.fromRGB(225, 215, 190)
		},
		extra = {
			{
				x = -5,
				y = -30,
				w = 5,
				h = 11,
				color = "horn",
				corner = 2,
				rotation = -25,
				mirror = true
			},
			{
				x = 9,
				y = -30,
				w = 5,
				h = 11,
				color = "horn",
				corner = 2,
				rotation = 25,
				mirror = true
			}
		}
	},
	FrostWalker = {
		shape = "Zombie",
		palette = {
			skin = Color3.fromRGB(150, 190, 185),
			skinDark = Color3.fromRGB(122, 160, 158),
			shirt = Color3.fromRGB(55, 66, 92),
			shirtDark = Color3.fromRGB(40, 48, 70),
			pants = Color3.fromRGB(48, 48, 58),
			eye = Color3.fromRGB(110, 220, 255),
			mouth = Color3.fromRGB(40, 50, 60)
		}
	},
	Exploder = {
		shape = "Bloated",
		palette = {
			skin = Color3.fromRGB(165, 190, 110),
			skinDark = Color3.fromRGB(140, 165, 95),
			belly = Color3.fromRGB(195, 165, 105),
			pustule = Color3.fromRGB(235, 120, 60),
			pants = Color3.fromRGB(70, 60, 50),
			eye = Color3.fromRGB(255, 90, 60),
			mouth = Color3.fromRGB(70, 30, 30)
		}
	},
	Spitter = {
		shape = "Zombie",
		lean = 6,
		palette = {
			skin = Color3.fromRGB(172, 192, 88),
			skinDark = Color3.fromRGB(146, 166, 72),
			shirt = Color3.fromRGB(98, 78, 62),
			shirtDark = Color3.fromRGB(72, 56, 46),
			pants = Color3.fromRGB(58, 52, 46),
			eye = Color3.fromRGB(255, 240, 120),
			mouth = Color3.fromRGB(130, 210, 60),
			sac = Color3.fromRGB(140, 220, 70)
		},
		extra = {
			{
				x = -9,
				y = -6,
				w = 11,
				h = 13,
				color = "sac",
				round = true,
				mirror = true
			}
		}
	},
	Abomination = {
		shape = "Brute",
		scale = 17 / 12,
		wobble = 3,
		palette = {
			skin = Color3.fromRGB(178, 156, 214),
			skinDark = Color3.fromRGB(140, 116, 182),
			shirt = Color3.fromRGB(74, 52, 98),
			pants = Color3.fromRGB(52, 40, 66),
			eye = Color3.fromRGB(246, 232, 255),
			mouth = Color3.fromRGB(44, 16, 60),
			bone = Color3.fromRGB(236, 226, 202),
			stitch = Color3.fromRGB(62, 40, 78)
		},
		extra = {
			{
				x = -17,
				y = -15,
				w = 5,
				h = 13,
				color = "bone",
				corner = 2,
				rotation = -30,
				mirror = true
			},
			{
				x = 19,
				y = -14,
				w = 5,
				h = 13,
				color = "bone",
				corner = 2,
				rotation = 30,
				mirror = true
			},
			{
				x = 24,
				y = -6,
				w = 4,
				h = 9,
				color = "bone",
				corner = 2,
				rotation = 60,
				mirror = true
			},
			{
				x = -5,
				y = 4,
				w = 14,
				h = 2,
				color = "stitch",
				rotation = 25
			},
			{
				x = 7,
				y = 10,
				w = 11,
				h = 2,
				color = "stitch",
				rotation = -20
			},
			{
				x = 3,
				y = -25,
				w = 10,
				h = 2,
				color = "stitch",
				rotation = 12,
				mirror = true
			}
		}
	},
	KrakenTentacle = {
		shape = "Tentacle",
		wobble = 4,
		palette = {
			skin = Color3.fromRGB(128, 98, 148),
			skinDark = Color3.fromRGB(92, 70, 110),
			sucker = Color3.fromRGB(205, 180, 200)
		}
	},
	KrakenHead = {
		shape = "KrakenHead",
		wobble = 1,
		palette = {
			skin = Color3.fromRGB(118, 92, 140),
			skinDark = Color3.fromRGB(86, 66, 104),
			barnacle = Color3.fromRGB(196, 190, 170),
			eye = Color3.fromRGB(255, 230, 90),
			mouth = Color3.fromRGB(40, 20, 44)
		}
	},
	OverseerArm = {
		shape = "OverseerClaw",
		wobble = 1,
		palette = {
			metal = Color3.fromRGB(168, 174, 186),
			metalDark = Color3.fromRGB(88, 94, 110),
			light = Color3.fromRGB(255, 200, 60)
		}
	},
	OverseerEye = {
		shape = "OverseerEye",
		wobble = 0,
		palette = {
			metal = Color3.fromRGB(150, 156, 170),
			metalDark = Color3.fromRGB(70, 76, 92),
			white = Color3.fromRGB(235, 235, 240),
			eye = Color3.fromRGB(220, 40, 60),
			pupil = Color3.fromRGB(30, 10, 20)
		}
	},
	SporePod = {
		shape = "Cocoon",
		wobble = 1,
		palette = {
			skin = Color3.fromRGB(122, 96, 66),
			skinDark = Color3.fromRGB(82, 64, 46),
			ridge = Color3.fromRGB(104, 86, 66),
			glow = Color3.fromRGB(150, 255, 110)
		}
	},
	FrostGiant = {
		shape = "Brute",
		wobble = 3,
		palette = {
			skin = Color3.fromRGB(175, 205, 220),
			skinDark = Color3.fromRGB(140, 175, 195),
			shirt = Color3.fromRGB(70, 85, 110),
			pants = Color3.fromRGB(55, 60, 75),
			eye = Color3.fromRGB(80, 220, 255),
			mouth = Color3.fromRGB(40, 55, 75),
			ice = Color3.fromRGB(225, 245, 255)
		},
		extra = {
			{
				x = -14,
				y = -14,
				w = 6,
				h = 14,
				color = "ice",
				corner = 2,
				rotation = -30,
				mirror = true
			},
			{
				x = 16,
				y = -14,
				w = 6,
				h = 14,
				color = "ice",
				corner = 2,
				rotation = 30,
				mirror = true
			},
			{
				x = 2,
				y = -31,
				w = 6,
				h = 12,
				color = "ice",
				corner = 2,
				mirror = true
			}
		}
	}
}

local color = Color3.fromRGB(150, 104, 210)

local color2 = Color3.fromRGB(54, 36, 84)

local color3 = Color3.fromRGB(255, 242, 255)
local color4 = Color3.fromRGB(40, 14, 62)
local v3 = { skin = true, skinDark = true, belly = true }

local function mixColor(color5: Color3, color6: Color3, p: number)
	return Color3.fromRGB(
		math.round((color5.R + (color6.R - color5.R) * p) * 255),
		math.round((color5.G + (color6.G - color5.G) * p) * 255),
		(math.round((color5.B + (color6.B - color5.B) * p) * 255))
	)
end

local function ghoulColor(p: string, color5: Color3)
	if p == "eye" then
		return color3
	elseif p == "mouth" then
		return color4
	end

	if v3[p] then
		return mixColor(color5, color, 0.78)
	end

	return mixColor(color5, color2, 0.66)
end

local v4 = { 1.5, 0.42, 0.4 }

local color5 = Color3.fromRGB(120, 24, 30)

local color6 = Color3.fromRGB(255, 226, 92)

local function bloodColor(p: string, color7: Color3)
	if p == "eye" then
		return color6
	end

	if not v3[p] then
		return mixColor(color7, color5, 0.25)
	end

	local v5 = color7.R * 0.299 + color7.G * 0.587 + color7.B * 0.114
	return mixColor(
		color7,
		Color3.new(math.min(1, v5 * v4[1]), math.min(1, v5 * v4[2]), (math.min(1, v5 * v4[3]))),
		0.85
	)
end

local v5 = {}

local function resolve(id: string, callback, palette3: string)
	local v6 = v2[id]
	local look = Enemies[id] and Enemies[id].look

	for _ = 1, 4 do
		if v6 or not look then
			break
		end

		v6 = v2[look]
		look = Enemies[look] and Enemies[look].look
	end

	assert(v6, `Figures: unknown figure {id}`)
	local v7 = v[v6.shape]
	local enemy = Enemies[id]
	local v8 = (not enemy and 1 or enemy.radius / v7.radius) * (v6.scale or 1)
	local palette = v6.palette

	local parts = {}
	local function add(data)
		local color7 = palette[data.color]
		assert(color7, `Figures: {id} has no palette color {data.color}`)

		if callback then
			color7 = callback(data.color, color7)
		end

		table.insert(parts, {
			x = data.x * v8,
			y = data.y * v8,
			w = math.max(1, (math.round(data.w * v8))),
			h = math.max(1, (math.round(data.h * v8))),
			color = color7,
			round = data.round,
			corner = data.corner and data.corner * v8,
			rotation = data.rotation,
			mirror = data.mirror,
			walk = data.walk
		})
	end

	for _, part in v7.parts do
		add(part)
	end

	for _, v9 in v6.extra or {} do
		add(v9)
	end

	return {
		id = id,
		palette = palette3,
		shadow = {
			y = v7.shadow.y * v8,
			w = v7.shadow.w * v8,
			h = v7.shadow.h * v8
		},
		pivotY = v7.pivotY * v8,
		lean = v6.lean or 0,
		wobble = v6.wobble or 6,
		parts = parts
	}
end

local Figures = {}

function Figures.signature(p)
	local values = { (tostring(p.pivotY)) }

	for _, part in p.parts do
		local color7 = part.color
		table.insert(values, table.concat({
			tostring(part.x),
			tostring(part.y),
			tostring(part.w),
			tostring(part.h),
			tostring((math.round(color7.R * 255))),
			tostring((math.round(color7.G * 255))),
			tostring((math.round(color7.B * 255))),
			tostring(part.round),
			tostring(part.corner),
			tostring(part.rotation),
			(tostring(part.mirror))
		}, ","))
	end

	local joined = table.concat(values, ";")
	local v6 = 0

	for i = 1, #joined do
		v6 = (v6 * 31 + string.byte(joined, i)) % 2147483647
	end

	return v6
end

function Figures.get(id: string)
	local v6 = v5[id]

	if not v6 then
		v6 = resolve(id, nil, "normal")
		v5[id] = v6
	end

	return v6
end

function Figures.ghoul(id: string)
	local v6 = "ghoul:" .. id
	local v7 = v5[v6]

	if not v7 then
		v7 = resolve(id, ghoulColor, "ghoul")
		v5[v6] = v7
	end

	return v7
end

function Figures.blood(id: string)
	local v6 = "blood:" .. id
	local v7 = v5[v6]

	if not v7 then
		v7 = resolve(id, bloodColor, "blood")
		v5[v6] = v7
	end

	return v7
end

return Figures