local Guns = {}

Guns.slots = {
	{ name = "Pistol", price = 0 },
	{ name = "Shotgun / SMG", price = 150 },
	{ name = "Rifle", price = 500 },
	{ name = "Heavy", price = 1200 }
}

Guns.defaults = { "Pistol", "Shotgun", "AK47", "Minigun" }

Guns.rarities = {
	Common = {
		name = "Common",
		order = 1,
		color = Color3.fromRGB(190, 197, 210),
		upgradeBase = 300
	},
	Uncommon = {
		name = "Uncommon",
		order = 2,
		color = Color3.fromRGB(110, 214, 112),
		upgradeBase = 450
	},
	Rare = { name = "Rare", order = 3, color = Color3.fromRGB(88, 170, 255), upgradeBase = 600 },
	Epic = { name = "Epic", order = 4, color = Color3.fromRGB(186, 112, 255), upgradeBase = 1200 },
	Legendary = {
		name = "Legendary",
		order = 5,
		color = Color3.fromRGB(255, 184, 64),
		upgradeBase = 2500
	}
}
Guns.maxLevel = 7
Guns.saveMax = 5
Guns.abilityMax = 5
Guns.damagePerLevel = 0.15
Guns.dualOffset = 10
Guns.list = {
	{
		id = "Pistol",
		name = "Pistol",
		feel = {
			[2] = {
				sound = {
					rise = { window = 0.4, step = 0.04, max = 4 }
				}
			}
		},
		description = "A light, accurate starter pistol",
		slot = 1,
		rarity = "Common",
		price = 0,
		icon = "pistol",
		damage = 5,
		interval = 0.32,
		pellets = 1,
		spread = 0,
		jitter = 2,
		speed = 1250,
		range = 560,
		pierce = 0,
		knockback = 70,
		bulletRadius = 5,
		muzzle = 32,
		muzzleHeight = -23,
		color = Color3.fromRGB(255, 214, 90),
		shake = 1.5,
		flash = 16,
		recoil = 10,
		sound = "Pistol",
		pitch = 1
	},
	{
		id = "Shotgun",
		name = "Shotgun",
		feel = {
			{
				sound = { low = "LowThump", lowPitch = 0.9, mech = "ShotgunPump", mechDelay = 0.18 }
			},
			{ gesture = "pump" }
		},
		description = "Sweeps a cone of zombies at close range",
		slot = 2,
		rarity = "Common",
		price = 0,
		icon = "shotgun",
		muzzle = 45,
		muzzleHeight = -21,
		hold = {
			scale = 4.8,
			grip = { 44, 94 },
			support = { 86, 86 },
			tilt = 15
		},
		damage = 5,
		interval = 0.75,
		pellets = 6,
		spread = 26,
		jitter = 3,
		speed = 1100,
		range = 380,
		pierce = 0,
		knockback = 160,
		bulletRadius = 4,
		color = Color3.fromRGB(255, 170, 80),
		shake = 6,
		flash = 26,
		recoil = 18,
		casing = "shell",
		sound = "Shotgun",
		pitch = 1
	},
	{
		id = "Rifle",
		name = "Carbine",
		description = "A modern carbine. Faster and steadier than the AK, pierces one extra zombie",
		slot = 3,
		rarity = "Uncommon",
		price = 6000,
		icon = "rifle",
		muzzle = 44,
		muzzleHeight = -24,
		hold = {
			scale = 5.2,
			grip = { 53, 92 },
			support = { 94, 78 },
			tilt = 0
		},
		damage = 16,
		interval = 0.15,
		pellets = 1,
		spread = 0,
		jitter = 1.2,
		speed = 1600,
		range = 700,
		pierce = 1,
		knockback = 60,
		bulletRadius = 5,
		color = Color3.fromRGB(255, 240, 160),
		shake = 2.5,
		flash = 18,
		recoil = 12,
		sound = "Rifle",
		pitch = 1
	},
	{
		id = "Minigun",
		name = "Minigun",
		feel = {
			{
				sound = { mech = "MinigunRattle", mechAfter = 1 }
			},
			{
				heat = { from = 1, cool = 1 }
			}
		},
		description = "Nonstop heavy fire that pierces two extra zombies",
		slot = 4,
		rarity = "Common",
		price = 0,
		icon = "minigun",
		muzzle = 56,
		muzzleHeight = -15,
		hold = {
			scale = 5.4,
			grip = { 20, 70 },
			support = { 65, 80 },
			tilt = 0
		},
		damage = 19,
		interval = 0.05,
		pellets = 1,
		spread = 0,
		jitter = 7,
		speed = 1650,
		range = 620,
		pierce = 2,
		knockback = 35,
		bulletRadius = 5,
		color = Color3.fromRGB(255, 120, 90),
		shake = 1.4,
		flash = 18,
		recoil = 6,
		sound = "Minigun",
		pitch = 1
	},
	{
		id = "Revolver",
		name = "Revolver",
		feel = {
			{
				sound = { low = "LowThump", lowPitch = 1.1 }
			}
		},
		description = "Slow, but every shot hits hard and pierces one extra zombie",
		slot = 1,
		rarity = "Rare",
		price = 4500,
		icon = "revolver",
		muzzle = 41,
		muzzleHeight = -25,
		hold = {
			scale = 2.8,
			grip = { 44, 95 },
			tilt = 9
		},
		damage = 13,
		interval = 0.55,
		pellets = 1,
		spread = 0,
		jitter = 1,
		speed = 1450,
		range = 620,
		pierce = 1,
		knockback = 130,
		bulletRadius = 6,
		color = Color3.fromRGB(255, 196, 120),
		bulletKind = "rifle",
		flashSize = "l",
		shake = 3.5,
		flash = 22,
		recoil = 16,
		sound = "Revolver",
		pitch = 1
	},
	{
		id = "SMG",
		name = "SMG",
		description = "Fires very fast but spreads wide",
		slot = 2,
		rarity = "Rare",
		price = 8000,
		icon = "smg",
		muzzle = 33,
		muzzleHeight = -19,
		hold = {
			scale = 3.9,
			grip = { 66, 80 },
			support = { 106, 78 },
			tilt = 0
		},
		damage = 5,
		interval = 0.085,
		pellets = 1,
		spread = 0,
		jitter = 11,
		speed = 1300,
		range = 460,
		pierce = 0,
		knockback = 30,
		bulletRadius = 4,
		color = Color3.fromRGB(255, 226, 120),
		bulletKind = "pellet",
		flashSize = "s",
		shake = 1.2,
		flash = 14,
		recoil = 6,
		sound = "SMG",
		pitch = 1
	},
	{
		id = "AK47",
		name = "AK-47",
		description = "A rugged automatic rifle. Steady fire that pierces one extra zombie",
		slot = 3,
		rarity = "Common",
		price = 0,
		icon = "assaultRifle",
		muzzle = 47,
		muzzleHeight = -26,
		hold = {
			scale = 5.2,
			grip = { 50, 94 },
			support = { 92, 80 },
			tilt = 9
		},
		damage = 15,
		interval = 0.17,
		pellets = 1,
		spread = 0,
		jitter = 3,
		speed = 1600,
		range = 650,
		pierce = 1,
		knockback = 60,
		bulletRadius = 5,
		color = Color3.fromRGB(140, 230, 255),
		shake = 1.8,
		flash = 17,
		recoil = 8,
		sound = "AK47",
		pitch = 1
	},
	{
		id = "DualPistols",
		name = "Dual Pistols",
		description = "A pistol in each hand. Fires faster, a little less accurate",
		slot = 1,
		rarity = "Uncommon",
		price = 1800,
		icon = "dualPistols",
		dual = true,
		damage = 5,
		interval = 0.21,
		pellets = 1,
		spread = 0,
		jitter = 4,
		speed = 1250,
		range = 540,
		pierce = 0,
		knockback = 60,
		bulletRadius = 5,
		muzzle = 32,
		muzzleHeight = -23,
		color = Color3.fromRGB(255, 214, 90),
		shake = 1.3,
		flash = 14,
		recoil = 8,
		sound = "Pistol",
		pitch = 1.08
	},
	{
		id = "FlareGun",
		name = "Flare Gun",
		description = "Fires slow flares that set zombies on fire",
		slot = 1,
		rarity = "Epic",
		price = 10000,
		icon = "flareGun",
		muzzle = 40,
		muzzleHeight = -26,
		hold = {
			scale = 2.7,
			grip = { 38, 90 },
			tilt = 0
		},
		upgrades = {
			{ stat = "burnDps", step = 0.12, label = "Burn", format = "perSecond" }
		},
		damage = 10,
		interval = 0.45,
		pellets = 1,
		spread = 0,
		jitter = 1.5,
		speed = 900,
		range = 560,
		pierce = 0,
		knockback = 90,
		bulletRadius = 7,
		burnDps = 6,
		burnTime = 3,
		tracer = "flare",
		color = Color3.fromRGB(255, 110, 60),
		bulletTint = true,
		bulletSprite = "fx_bullet_flare",
		shake = 2.5,
		flash = 20,
		flashColor = Color3.fromRGB(255, 84, 48),
		recoil = 12,
		casing = "shell",
		sound = "FlareGun",
		pitch = 1
	},
	{
		id = "CombatShotgun",
		name = "Combat Shotgun",
		feel = {
			{
				sound = {
					low = "LowThump",
					lowPitch = 0.95,
					mech = "ShotgunPump",
					mechDelay = 0.18
				}
			},
			{ gesture = "pump" }
		},
		description = "A heavier shotgun. Same spread, harder pellets",
		slot = 2,
		rarity = "Uncommon",
		price = 3500,
		icon = "combatShotgun",
		muzzle = 42,
		muzzleHeight = -25,
		hold = {
			scale = 4.8,
			grip = { 52, 92 },
			support = { 96, 84 },
			tilt = 0
		},
		damage = 6.5,
		interval = 0.75,
		pellets = 6,
		spread = 26,
		jitter = 3,
		speed = 1150,
		range = 400,
		pierce = 0,
		knockback = 180,
		bulletRadius = 4,
		color = Color3.fromRGB(255, 170, 80),
		shake = 6.5,
		flash = 27,
		recoil = 19,
		casing = "shell",
		sound = "Shotgun",
		pitch = 0.9
	},
	{
		id = "DragonsBreath",
		name = "Dragon's Breath",
		feel = {
			{
				sound = {
					low = "LowThump",
					lowPitch = 0.85,
					mech = "ShotgunPump",
					mechDelay = 0.18
				}
			},
			{ gesture = "pump" }
		},
		description = "Fire shells: every pellet sets the zombie it hits on fire",
		slot = 2,
		rarity = "Epic",
		price = 15000,
		icon = "dragonsBreath",
		muzzle = 35,
		muzzleHeight = -23,
		hold = {
			scale = 4.8,
			grip = { 55, 91 },
			support = { 94, 86 },
			tilt = 3
		},
		upgrades = {
			{ stat = "burnDps", step = 0.12, label = "Burn", format = "perSecond" }
		},
		damage = 5,
		interval = 0.8,
		pellets = 7,
		spread = 30,
		jitter = 4,
		speed = 1000,
		range = 320,
		pierce = 0,
		knockback = 150,
		bulletRadius = 4.5,
		burnDps = 4,
		burnTime = 2,
		tracer = "fire",
		color = Color3.fromRGB(255, 140, 40),
		bulletTint = true,
		bulletSprite = "fx_bullet_ember",
		shake = 6,
		flash = 30,
		flashColor = Color3.fromRGB(255, 120, 36),
		recoil = 18,
		casing = "shell",
		sound = "DragonsBreath",
		pitch = 1
	},
	{
		id = "BattleRifle",
		name = "Battle Rifle",
		feel = {
			{
				sound = { low = "LowThump", lowPitch = 1.15 }
			}
		},
		description = "A heavy battle rifle. Big hits that pierce one extra zombie",
		slot = 3,
		rarity = "Rare",
		price = 12000,
		icon = "battleRifle",
		muzzle = 44,
		muzzleHeight = -23,
		hold = {
			scale = 5.2,
			grip = { 54, 91 },
			support = { 95, 80 },
			tilt = 0
		},
		damage = 22,
		interval = 0.17,
		pellets = 1,
		spread = 0,
		jitter = 1.5,
		speed = 1650,
		range = 720,
		pierce = 1,
		knockback = 80,
		bulletRadius = 5,
		color = Color3.fromRGB(255, 236, 150),
		shake = 2.8,
		flash = 19,
		recoil = 13,
		sound = "Rifle",
		pitch = 0.9
	},
	{
		id = "SniperRifle",
		name = "Sniper Rifle",
		feel = {
			{
				sound = { low = "LowThump", lowPitch = 1.1, mech = "RifleBolt", mechDelay = 0.25 }
			}
		},
		description = "Slow, huge shots that tear through a whole line of zombies",
		slot = 3,
		rarity = "Epic",
		price = 20000,
		icon = "sniperRifle",
		muzzle = 55,
		muzzleHeight = -23,
		hold = {
			scale = 6,
			grip = { 36, 90 },
			support = { 78, 84 },
			tilt = 0
		},
		damage = 75,
		interval = 0.55,
		pellets = 1,
		spread = 0,
		jitter = 0.3,
		speed = 3300,
		range = 950,
		pierce = 5,
		knockback = 150,
		bulletRadius = 5,
		tracerLength = 150,
		color = Color3.fromRGB(220, 245, 255),
		traceLine = true,
		shake = 4.5,
		flash = 24,
		recoil = 20,
		sound = "SniperRifle",
		pitch = 1
	},
	{
		id = "HeavyMinigun",
		name = "Heavy Minigun",
		feel = {
			{
				sound = { mech = "MinigunRattle", mechAfter = 1 }
			},
			{
				heat = { from = 1, cool = 1 }
			}
		},
		description = "A bigger minigun with harder bullets",
		slot = 4,
		rarity = "Uncommon",
		price = 10000,
		icon = "heavyMinigun",
		muzzle = 57,
		muzzleHeight = -18,
		hold = {
			scale = 5.6,
			grip = { 22, 72 },
			support = { 67, 84 },
			tilt = 0
		},
		damage = 24,
		interval = 0.05,
		pellets = 1,
		spread = 0,
		jitter = 7,
		speed = 1650,
		range = 640,
		pierce = 2,
		knockback = 40,
		bulletRadius = 5.5,
		color = Color3.fromRGB(255, 110, 80),
		bulletTint = true,
		shake = 1.6,
		flash = 20,
		recoil = 7,
		sound = "Minigun",
		pitch = 0.88
	},
	{
		id = "GrenadeLauncher",
		name = "Grenade Launcher",
		feel = {
			{
				sound = { low = "LowThump", lowPitch = 0.8 }
			}
		},
		description = "Fires grenades that blow up on the first zombie they hit",
		slot = 4,
		rarity = "Rare",
		price = 18000,
		icon = "grenadeLauncher",
		muzzle = 41,
		muzzleHeight = -21,
		hold = {
			scale = 5,
			grip = { 58, 84 },
			support = { 100, 86 },
			tilt = 0
		},
		upgrades = {
			{ stat = "blastRadius", step = 0.05, label = "Blast radius" }
		},
		damage = 120,
		blastRadius = 95,
		blastKnockback = 260,
		interval = 0.55,
		pellets = 1,
		spread = 0,
		jitter = 2,
		speed = 750,
		range = 560,
		pierce = 0,
		knockback = 0,
		bulletRadius = 7,
		projectile = { icon = "grenadeShell", size = 34 },
		color = Color3.fromRGB(255, 196, 72),
		shake = 3,
		flash = 22,
		recoil = 16,
		sound = "GrenadeLauncher",
		pitch = 1
	},
	{
		id = "Flamethrower",
		name = "Flamethrower",
		description = "Sprays a cone of fire that burns every zombie close in front of you",
		slot = 4,
		rarity = "Epic",
		price = 32000,
		icon = "flamethrower",
		muzzle = 47,
		muzzleHeight = -24,
		hold = {
			scale = 5.2,
			grip = { 30, 90 },
			support = { 72, 78 },
			tilt = 0
		},
		upgrades = {
			{ stat = "range", step = 0.03, label = "Range" }
		},
		flame = true,
		coneAngle = 55,
		damage = 13,
		interval = 0.1,
		burnDps = 6,
		burnTime = 2,
		pellets = 1,
		spread = 0,
		jitter = 0,
		speed = 0,
		range = 240,
		pierce = 0,
		knockback = 0,
		bulletRadius = 0,
		color = Color3.fromRGB(255, 140, 50),
		shake = 0.4,
		flash = 0,
		recoil = 2,
		sound = "FlameJet",
		pitch = 1
	},
	{
		id = "ArcGun",
		name = "Arc Gun",
		description = "Fires lightning that jumps from zombie to zombie",
		slot = 4,
		rarity = "Legendary",
		price = 55000,
		icon = "arcGun",
		muzzle = 41,
		muzzleHeight = -21,
		hold = {
			scale = 5,
			grip = { 48, 90 },
			support = { 90, 84 },
			tilt = 0
		},
		upgrades = {
			{ stat = "chainRange", step = 0.06, label = "Chain range" }
		},
		damage = 65,
		chains = 5,
		chainRange = 150,
		chainFalloff = 0.88,
		interval = 0.18,
		pellets = 1,
		spread = 0,
		jitter = 1,
		speed = 2400,
		range = 600,
		pierce = 0,
		knockback = 30,
		bulletRadius = 5,
		tracerLength = 90,
		color = Color3.fromRGB(150, 215, 255),
		bulletTint = true,
		shake = 1.6,
		flash = 18,
		flashColor = Color3.fromRGB(110, 255, 235),
		flashSprite = "fx_flash_arc",
		bulletSprite = "fx_bullet_arc",
		recoil = 8,
		casing = "sparks",
		ventCount = 2,
		sound = "ArcGun",
		pitch = 1
	},
	{
		id = "LaserRifle",
		name = "Blaster Rifle",
		description = "Fires blue blaster bolts that blast through every zombie in their path",
		slot = 3,
		rarity = "Legendary",
		price = 40000,
		icon = "laserRifle",
		muzzle = 44,
		muzzleHeight = -22,
		hold = {
			scale = 5.4,
			grip = { 58, 92 },
			support = { 100, 90 },
			tilt = 0
		},
		upgrades = {
			{ stat = "range", step = 0.05, label = "Range" }
		},
		bolt = true,
		damage = 18,
		interval = 0.15,
		pellets = 1,
		spread = 0,
		jitter = 0.6,
		speed = 2200,
		range = 760,
		pierce = 99,
		knockback = 25,
		bulletRadius = 6,
		tracerLength = 46,
		color = Color3.fromRGB(70, 160, 255),
		flashColor = Color3.fromRGB(120, 200, 255),
		flashSprite = "fx_flash_blaster",
		shake = 1.8,
		flash = 18,
		recoil = 8,
		casing = "vent",
		sound = "Laser",
		pitch = 1.35
	},
	{
		id = "BonePistol",
		name = "Bone Pistol",
		description = "A heavy bone revolver. Slower, but every shot hits hard",
		slot = 1,
		rarity = "Uncommon",
		price = 0,
		crate = "Necro",
		icon = "bonePistol",
		muzzle = 41,
		muzzleHeight = -25,
		hold = {
			scale = 2.8,
			grip = { 40, 88 },
			tilt = 2
		},
		damage = 9,
		interval = 0.36,
		pellets = 1,
		spread = 0,
		jitter = 1.5,
		speed = 1350,
		range = 600,
		pierce = 0,
		knockback = 110,
		bulletRadius = 5.5,
		color = Color3.fromRGB(240, 226, 196),
		shake = 2.6,
		flash = 18,
		flashColor = Color3.fromRGB(176, 96, 255),
		flashSprite = "fx_flash_necro",
		bulletSprite = "fx_bullet_bone",
		sparkColor = Color3.fromRGB(240, 232, 214),
		recoil = 13,
		casing = "bone",
		sound = "BonePistol",
		pitch = 1,
		killFx = "soul"
	},
	{
		id = "Bonebreaker",
		name = "Bonebreaker",
		feel = {
			{
				sound = { low = "LowThump", lowPitch = 0.9, mech = "ShotgunPump", mechDelay = 0.18 }
			},
			{ gesture = "pump" }
		},
		description = "Fires bone shards that punch through one zombie each. Kills burst into splinters",
		slot = 2,
		rarity = "Rare",
		price = 0,
		crate = "Necro",
		icon = "bonebreaker",
		muzzle = 42,
		muzzleHeight = -23,
		hold = {
			scale = 4.8,
			grip = { 54, 86 },
			support = { 96, 82 },
			tilt = 0
		},
		damage = 5,
		interval = 0.78,
		pellets = 6,
		spread = 26,
		jitter = 3,
		speed = 1150,
		range = 400,
		pierce = 1,
		knockback = 150,
		bulletRadius = 4,
		tracerLength = 16,
		color = Color3.fromRGB(236, 222, 190),
		shake = 6,
		flash = 26,
		flashColor = Color3.fromRGB(176, 96, 255),
		flashSprite = "fx_flash_necro",
		bulletSprite = "fx_bullet_bone_pellet",
		sparkColor = Color3.fromRGB(240, 232, 214),
		recoil = 18,
		casing = "boneBig",
		sound = "Bonebreaker",
		pitch = 1,
		killFx = "soul",
		splinters = { count = 2, share = 0.35, spread = 32 }
	},
	{
		id = "PhantomRifle",
		name = "Phantom Rifle",
		description = "Fires phantom rounds that pass through cover and pierce two zombies",
		slot = 3,
		rarity = "Epic",
		price = 0,
		crate = "Necro",
		icon = "phantomRifle",
		muzzle = 52,
		muzzleHeight = -23,
		hold = {
			scale = 5.8,
			grip = { 45, 90 },
			support = { 87, 84 },
			tilt = 0
		},
		damage = 30,
		interval = 0.22,
		pellets = 1,
		spread = 0,
		jitter = 1,
		speed = 2200,
		range = 820,
		pierce = 2,
		knockback = 90,
		bulletRadius = 5,
		tracerLength = 110,
		ghost = true,
		trail = "soul",
		color = Color3.fromRGB(196, 120, 255),
		shake = 2.6,
		flash = 20,
		flashColor = Color3.fromRGB(176, 96, 255),
		flashSprite = "fx_flash_necro",
		bulletSprite = "fx_bullet_soul",
		sparkColor = Color3.fromRGB(176, 96, 255),
		recoil = 12,
		casing = "bone",
		sound = "PhantomRifle",
		pitch = 1,
		killFx = "soul"
	},
	{
		id = "SkullCannon",
		name = "Skull Cannon",
		feel = {
			{
				sound = { low = "LowThump", lowPitch = 0.75 }
			}
		},
		description = "Fires a burning skull that tears through every zombie on its way and explodes where you aim",
		slot = 4,
		rarity = "Legendary",
		price = 0,
		crate = "Necro",
		icon = "skullCannon",
		muzzle = 44,
		muzzleHeight = -22,
		hold = {
			scale = 5.2,
			grip = { 46, 86 },
			support = { 88, 82 },
			tilt = 0
		},
		upgrades = {
			{ stat = "burstRadius", step = 0.04, label = "Blast radius" }
		},
		damage = 37,
		aimBurst = true,
		burstRadius = 105,
		burstDamage = 90,
		burstKnockback = 240,
		interval = 0.46,
		pellets = 1,
		spread = 0,
		jitter = 1.5,
		speed = 950,
		range = 620,
		pierce = 99,
		knockback = 60,
		bulletRadius = 9,
		projectile = { icon = "skullShell", size = 44 },
		trail = "soul",
		color = Color3.fromRGB(196, 112, 255),
		shake = 3.4,
		flash = 24,
		flashColor = Color3.fromRGB(176, 96, 255),
		flashSprite = "fx_flash_necro",
		sparkColor = Color3.fromRGB(176, 96, 255),
		recoil = 17,
		casing = false,
		sound = "SkullCannon",
		pitch = 1,
		killFx = "soul"
	},
	{
		id = "RayGun",
		name = "Ray Gun",
		description = "Shoots glowing plasma balls that pop on the first zombie and hit every zombie around it",
		slot = 1,
		rarity = "Legendary",
		price = 25000,
		icon = "rayGun",
		muzzle = 42,
		muzzleHeight = -24,
		hold = {
			scale = 2.8,
			grip = { 34, 95 },
			tilt = 0
		},
		upgrades = {
			{ stat = "blastRadius", step = 0.05, label = "Blast radius" }
		},
		damage = 16,
		blastRadius = 60,
		blastKnockback = 150,
		blastLook = "plasma",
		blastSound = "PlasmaPop",
		interval = 0.4,
		pellets = 1,
		spread = 0,
		jitter = 1.5,
		speed = 950,
		range = 560,
		pierce = 0,
		knockback = 0,
		bulletRadius = 8,
		orb = true,
		tracerLength = 22,
		trail = "plasma",
		casing = "vent",
		sparkColor = Color3.fromRGB(255, 140, 225),
		color = Color3.fromRGB(255, 70, 200),
		shake = 2.4,
		flash = 20,
		flashColor = Color3.fromRGB(255, 90, 220),
		flashSprite = "fx_flash_ray",
		recoil = 12,
		sound = "RayGun",
		pitch = 1
	},
	{
		id = "Buzzsaw",
		name = "Buzzsaw",
		description = "Launches three spinning saw blades that rip through every zombie in their path",
		slot = 2,
		rarity = "Legendary",
		price = 32000,
		icon = "buzzsaw",
		muzzle = 39,
		muzzleHeight = -21,
		hold = {
			scale = 5,
			grip = { 58, 90 },
			support = { 98, 90 },
			tilt = 0
		},
		upgrades = {
			{ stat = "range", step = 0.05, label = "Range" }
		},
		damage = 8,
		interval = 0.62,
		pellets = 3,
		spread = 24,
		jitter = 2,
		speed = 640,
		range = 420,
		pierce = 99,
		knockback = 50,
		bulletRadius = 10,
		projectile = { icon = "sawBlade", size = 36, spin = 1080 },
		trail = "none",
		casing = false,
		sparkColor = Color3.fromRGB(255, 236, 170),
		color = Color3.fromRGB(255, 196, 90),
		shake = 4,
		flash = 18,
		muzzleSparks = true,
		recoil = 14,
		sound = "Buzzsaw",
		pitch = 1
	},
	{
		id = "SeekerRifle",
		name = "Seeker Rifle",
		description = "Smart rounds curve through the air to chase down zombies. Each one pierces one extra zombie",
		slot = 3,
		rarity = "Epic",
		price = 24000,
		icon = "seekerRifle",
		muzzle = 48,
		muzzleHeight = -22,
		hold = {
			scale = 5.6,
			grip = { 52, 93 },
			support = { 95, 90 },
			tilt = 0
		},
		upgrades = {
			{ stat = "homingRange", step = 0.08, label = "Homing range" }
		},
		damage = 26,
		interval = 0.19,
		pellets = 1,
		spread = 0,
		jitter = 4,
		speed = 1250,
		range = 760,
		pierce = 1,
		knockback = 60,
		bulletRadius = 5,
		homing = { cone = 80, turn = 540 },
		homingRange = 240,
		tracerLength = 40,
		sparkColor = Color3.fromRGB(158, 242, 210),
		color = Color3.fromRGB(99, 199, 77),
		bulletTint = true,
		shake = 2.4,
		flash = 18,
		flashColor = Color3.fromRGB(99, 199, 77),
		flashSprite = "fx_flash_seeker",
		recoil = 11,
		casing = "sparks",
		ventColor = Color3.fromRGB(150, 255, 90),
		ventCount = 1,
		sound = "SeekerRifle",
		pitch = 1
	},
	{
		id = "GatlingCannon",
		name = "Gatling Cannon",
		feel = {
			{
				sound = { mech = "MinigunRattle", mechAfter = 1 }
			},
			{
				heat = { from = 1, cool = 1 }
			}
		},
		description = "Spins up to a blazing fire rate. Hold the trigger to shred the horde. Pierces two extra zombies",
		slot = 4,
		rarity = "Epic",
		price = 38000,
		icon = "gatlingCannon",
		muzzle = 59,
		muzzleHeight = -18,
		hold = {
			scale = 5.8,
			grip = { 20, 72 },
			support = { 64, 84 },
			tilt = 0
		},
		upgrades = {
			{ stat = "spinTime", step = -0.08, label = "Spin-up time", format = "seconds" }
		},
		damage = 22,
		interval = 0.032,
		spinUp = { from = 0.1, cool = 1.2 },
		spinTime = 1.1,
		pellets = 1,
		spread = 0,
		jitter = 7,
		speed = 1700,
		range = 640,
		pierce = 2,
		knockback = 30,
		bulletRadius = 6,
		color = Color3.fromRGB(233, 194, 90),
		bulletColor = Color3.fromRGB(255, 206, 64),
		bulletTint = true,
		flashSpin = true,
		shake = 1.6,
		flash = 20,
		recoil = 6,
		sound = "GatlingCannon",
		pitch = 1
	},
	{
		id = "ThrowingStars",
		name = "Throwing Stars",
		description = "Throws razor stars in a fast stream. Misses stick in the ground for a moment",
		slot = 1,
		rarity = "Uncommon",
		price = 0,
		crate = "Dojo",
		icon = "throwingStars",
		muzzle = 42,
		muzzleHeight = -4,
		damage = 7,
		interval = 0.28,
		pellets = 1,
		spread = 0,
		jitter = 1.5,
		speed = 1100,
		range = 520,
		pierce = 0,
		knockback = 60,
		bulletRadius = 6,
		projectile = { icon = "shuriken", size = 18, spin = 1440 },
		trail = "none",
		casing = false,
		gesture = "throw",
		stick = true,
		color = Color3.fromRGB(214, 220, 234),
		sparkColor = Color3.fromRGB(236, 240, 248),
		shake = 1.2,
		flash = 0,
		recoil = 8,
		sound = "ThrowingStars",
		pitch = 1
	},
	{
		id = "KunaiVolley",
		name = "Kunai Volley",
		description = "Throws four kunai in a fan. Each one sticks in a zombie and pops a moment later, hitting everything around it",
		slot = 2,
		rarity = "Rare",
		price = 0,
		crate = "Dojo",
		icon = "kunaiVolley",
		muzzle = 53,
		muzzleHeight = -4,
		upgrades = {
			{ stat = "popRadius", step = 0.03, label = "Pop radius" }
		},
		damage = 6,
		interval = 0.75,
		pellets = 4,
		spread = 22,
		jitter = 2,
		speed = 900,
		range = 320,
		pierce = 0,
		knockback = 40,
		bulletRadius = 6,
		popRadius = 45,
		popDelay = 0.5,
		popShare = 1,
		projectile = { icon = "kunai", size = 36 },
		trail = "none",
		casing = false,
		gesture = "throw",
		color = Color3.fromRGB(255, 96, 128),
		sparkColor = Color3.fromRGB(255, 150, 180),
		shake = 2.4,
		flash = 0,
		recoil = 11,
		sound = "KunaiVolley",
		pitch = 1
	},
	{
		id = "ChainSickle",
		name = "Chain Sickle",
		description = "Throws a sickle on a chain. It whirls at the end, then flies back to you, cutting every zombie both ways",
		slot = 3,
		rarity = "Epic",
		price = 0,
		crate = "Dojo",
		icon = "chainSickle",
		muzzle = 50,
		muzzleHeight = -4,
		upgrades = {
			{ stat = "spinRadius", step = 0.03, label = "Whirl radius" }
		},
		damage = 12,
		interval = 0.5,
		pellets = 1,
		spread = 0,
		jitter = 1,
		speed = 900,
		range = 320,
		pierce = 99,
		knockback = 30,
		bulletRadius = 10,
		returning = true,
		spinRadius = 60,
		spinDamage = 12,
		maxFlying = 2,
		projectile = { icon = "sickle", size = 26, spin = 1080 },
		trail = "none",
		casing = false,
		gesture = "throw",
		color = Color3.fromRGB(196, 202, 220),
		sparkColor = Color3.fromRGB(236, 240, 248),
		shake = 2.2,
		flash = 0,
		recoil = 12,
		sound = "ChainSickle",
		pitch = 1
	},
	{
		id = "CrescentKatana",
		name = "Crescent Katana",
		description = "Each swing sends a crescent wave through every zombie in its path. Every fifth swing is a huge wave",
		slot = 4,
		rarity = "Legendary",
		price = 0,
		crate = "Dojo",
		icon = "crescentKatana",
		muzzle = 60,
		muzzleHeight = -8,
		upgrades = {
			{ stat = "range", step = 0.05, label = "Range" }
		},
		damage = 52,
		interval = 0.25,
		pellets = 1,
		spread = 0,
		jitter = 0,
		speed = 1400,
		range = 320,
		pierce = 99,
		knockback = 70,
		bulletRadius = 34,
		bigEvery = 5,
		bigDamage = 2,
		bigRadius = 68,
		bigRange = 420,
		bigSound = "KatanaBig",
		projectile = { icon = "crescent", size = 82 },
		trail = "none",
		casing = false,
		gesture = "swing",
		color = Color3.fromRGB(255, 120, 160),
		sparkColor = Color3.fromRGB(255, 176, 204),
		shake = 2.6,
		flash = 0,
		recoil = 14,
		sound = "CrescentKatana",
		pitch = 1
	},
	{
		id = "HarpoonPistol",
		name = "Harpoon Pistol",
		description = "Fires harpoons that pierce two zombies and pin the last one in place for a moment. Soaks zombies (slower).",
		soakTime = 1.5,
		slot = 1,
		rarity = "Rare",
		price = 0,
		crate = "Kraken",
		icon = "harpoonPistol",
		muzzle = 51,
		muzzleHeight = -10,
		hold = {
			scale = 2.8,
			grip = { 34, 95 },
			tilt = 0
		},
		upgrades = {
			{ stat = "pinTime", step = 0.05, label = "Pin time" }
		},
		damage = 12,
		interval = 0.6,
		pellets = 1,
		spread = 0,
		jitter = 1,
		speed = 1100,
		range = 560,
		pierce = 2,
		knockback = 20,
		bulletRadius = 6,
		pinTime = 0.6,
		pinImmune = 1,
		projectile = { icon = "harpoon", size = 24 },
		trail = "none",
		casing = false,
		sparkColor = Color3.fromRGB(150, 240, 240),
		color = Color3.fromRGB(70, 210, 220),
		shake = 2.2,
		flash = 16,
		flashColor = Color3.fromRGB(90, 230, 230),
		recoil = 11,
		sound = "HarpoonPistol",
		pitch = 1
	},
	{
		id = "TideShotgun",
		name = "Tide Shotgun",
		description = "Blasts seven water pellets that shove zombies far back. Soaks zombies (slower).",
		soakTime = 1.5,
		slot = 2,
		rarity = "Epic",
		price = 0,
		crate = "Kraken",
		icon = "tideShotgun",
		muzzle = 60,
		muzzleHeight = -9,
		hold = {
			scale = 5,
			grip = { 58, 90 },
			support = { 98, 90 },
			tilt = 0
		},
		upgrades = {
			{ stat = "shove", step = 0.05, label = "Push" }
		},
		damage = 5,
		interval = 0.65,
		pellets = 7,
		spread = 30,
		jitter = 2,
		speed = 900,
		range = 300,
		pierce = 1,
		knockback = 0,
		bulletRadius = 6,
		shove = 40,
		shoveCap = 120,
		projectile = { icon = "tidePellet", size = 22 },
		trail = "none",
		casing = false,
		sparkColor = Color3.fromRGB(200, 245, 255),
		color = Color3.fromRGB(90, 200, 255),
		shake = 4,
		flash = 20,
		flashColor = Color3.fromRGB(110, 210, 255),
		recoil = 16,
		sound = "TideShotgun",
		pitch = 1
	},
	{
		id = "RiptideRifle",
		name = "Riptide Rifle",
		description = "Rounds pierce two zombies. Every fifth shot is a riptide that pierces everything and pushes zombies back. Soaks zombies (slower).",
		soakTime = 1.5,
		slot = 3,
		rarity = "Epic",
		price = 0,
		crate = "Kraken",
		icon = "riptideRifle",
		muzzle = 67,
		muzzleHeight = -9,
		hold = {
			scale = 5.4,
			grip = { 58, 92 },
			support = { 100, 90 },
			tilt = 0
		},
		upgrades = {
			{ stat = "range", step = 0.05, label = "Range" }
		},
		damage = 6,
		interval = 0.19,
		pellets = 1,
		spread = 0,
		jitter = 1.5,
		speed = 2000,
		range = 680,
		pierce = 1,
		knockback = 20,
		bulletRadius = 6,
		bigEvery = 5,
		bigDamage = 1.5,
		bigRadius = 14,
		bigRange = 680,
		bigPierce = 99,
		bigShove = 50,
		bigProjectile = { icon = "riptideShot", size = 40 },
		bigSound = "SniperRifle",
		tracerLength = 26,
		casing = false,
		sparkColor = Color3.fromRGB(150, 230, 255),
		color = Color3.fromRGB(70, 190, 240),
		shake = 1.6,
		flash = 15,
		flashColor = Color3.fromRGB(80, 210, 240),
		recoil = 7,
		sound = "RiptideRifle",
		pitch = 1
	},
	{
		id = "AnchorCannon",
		name = "Anchor Cannon",
		description = "Fires a heavy anchor that cuts through zombies on its way and crashes down where you aim, smashing everything around it. Soaks zombies (slower).",
		soakTime = 2,
		slot = 4,
		rarity = "Legendary",
		price = 0,
		crate = "Kraken",
		icon = "anchorCannon",
		muzzle = 69,
		muzzleHeight = -12,
		hold = {
			scale = 5,
			grip = { 48, 90 },
			support = { 90, 84 },
			tilt = 0
		},
		upgrades = {
			{ stat = "burstRadius", step = 0.04, label = "Blast radius" }
		},
		damage = 14,
		interval = 0.35,
		aimBurst = true,
		burstMinTravel = 10,
		pellets = 1,
		spread = 0,
		jitter = 0.5,
		speed = 1150,
		range = 520,
		pierce = 99,
		knockback = 40,
		bulletRadius = 12,
		burstRadius = 110,
		burstDamage = 100,
		burstKnockback = 260,
		burstLook = "anchor",
		burstSound = "AbomSmash",
		chained = true,
		projectile = { icon = "anchorShot", size = 34 },
		trail = "none",
		casing = false,
		sparkColor = Color3.fromRGB(190, 220, 230),
		color = Color3.fromRGB(110, 170, 190),
		shake = 4.5,
		flash = 18,
		flashColor = Color3.fromRGB(110, 210, 230),
		recoil = 18,
		sound = "AnchorCannon",
		pitch = 1
	},
	{
		id = "SyringePistol",
		name = "Syringe Pistol",
		description = "Shoots serum darts. A zombie with a dart in it bursts when it dies, hitting zombies nearby.",
		slot = 1,
		rarity = "Rare",
		price = 0,
		crate = "Overseer",
		icon = "syringePistol",
		muzzle = 51,
		muzzleHeight = -13,
		hold = {
			scale = 2.8,
			grip = { 34, 95 },
			tilt = 0
		},
		upgrades = {
			{ stat = "serumRadius", step = 0.04, label = "Burst radius" }
		},
		damage = 12,
		interval = 0.5,
		pellets = 1,
		spread = 0,
		jitter = 1,
		speed = 1690,
		range = 600,
		pierce = 0,
		knockback = 30,
		bulletRadius = 6,
		serum = { time = 3, share = 0.7 },
		serumRadius = 55,
		projectile = { icon = "syringe", size = 20 },
		trail = "none",
		tracerLength = 20,
		casing = "vent",
		ventColor = Color3.fromRGB(255, 120, 210),
		color = Color3.fromRGB(235, 225, 240),
		sparkColor = Color3.fromRGB(255, 130, 220),
		shake = 1.8,
		flash = 12,
		flashColor = Color3.fromRGB(255, 110, 210),
		recoil = 9,
		sound = "SyringeShot",
		pitch = 1
	},
	{
		id = "NailGun",
		name = "Nail Gun",
		description = "Sprays five nails. Nails stick in the floor for a moment and hurt zombies that walk over them.",
		slot = 2,
		rarity = "Epic",
		price = 0,
		crate = "Overseer",
		icon = "nailGun",
		muzzle = 60,
		muzzleHeight = -10,
		hold = {
			scale = 5,
			grip = { 58, 90 },
			support = { 98, 90 },
			tilt = 0
		},
		upgrades = {
			{ stat = "spikeTime", step = 0.05, label = "Nail time" }
		},
		damage = 6.5,
		interval = 0.6,
		pellets = 5,
		spread = 26,
		jitter = 2,
		speed = 1000,
		range = 320,
		pierce = 0,
		knockback = 30,
		bulletRadius = 6,
		spike = { radius = 22, share = 0.5, gap = 0.5 },
		spikeTime = 2.5,
		projectile = { icon = "nail", size = 16 },
		trail = "none",
		casing = "sparks",
		ventCount = 1,
		ventColor = Color3.fromRGB(255, 150, 110),
		color = Color3.fromRGB(190, 196, 206),
		sparkColor = Color3.fromRGB(255, 190, 150),
		shake = 3.2,
		flash = 18,
		flashColor = Color3.fromRGB(255, 120, 90),
		recoil = 14,
		sound = "Shotgun",
		pitch = 1.25
	},
	{
		id = "ShrinkRay",
		name = "Shrink Ray",
		description = "Shrinks zombies for 2 seconds. Shrunk zombies move slower and take 20% more damage.",
		slot = 3,
		rarity = "Epic",
		price = 0,
		crate = "Overseer",
		icon = "shrinkRay",
		muzzle = 67,
		muzzleHeight = -10,
		hold = {
			scale = 5.6,
			grip = { 52, 93 },
			support = { 95, 90 },
			tilt = 0
		},
		upgrades = {
			{ stat = "shrinkTime", step = 0.06, label = "Shrink time" }
		},
		damage = 25,
		interval = 0.19,
		pellets = 1,
		spread = 0,
		jitter = 1.5,
		speed = 2470,
		range = 760,
		projectile = { icon = "shrink", size = 26 },
		trail = "none",
		pierce = 1,
		knockback = 40,
		bulletRadius = 5,
		shrink = { bonus = 0.2, slow = 0.3, scale = 0.65 },
		shrinkTime = 2,
		tracerLength = 34,
		bulletTint = true,
		color = Color3.fromRGB(200, 90, 255),
		sparkColor = Color3.fromRGB(120, 240, 255),
		casing = "sparks",
		ventCount = 1,
		ventColor = Color3.fromRGB(120, 240, 255),
		shake = 2,
		flash = 16,
		flashColor = Color3.fromRGB(190, 110, 255),
		recoil = 9,
		sound = "ShrinkZap",
		pitch = 1
	},
	{
		id = "LaserMinigun",
		name = "Photon Lance",
		description = "Hold to fire a red laser that burns through the first 7 zombies in a line. The beam grows stronger as it spins up.",
		slot = 4,
		rarity = "Legendary",
		price = 0,
		crate = "Overseer",
		icon = "laserMinigun",
		muzzle = 67,
		muzzleHeight = -12,
		hold = {
			scale = 5.8,
			grip = { 20, 72 },
			support = { 64, 84 },
			tilt = 0
		},
		upgrades = {
			{ stat = "range", step = 0.04, label = "Range" }
		},
		beam = {
			from = 0.45,
			width = 7,
			widthMax = 12,
			hits = 7,
			drawWidth = 7,
			drawWidthMax = 11
		},
		damage = 28,
		interval = 0.05,
		spinUp = { from = 0.15, cool = 1 },
		spinTime = 1.2,
		pellets = 1,
		spread = 0,
		jitter = 0,
		speed = 3000,
		range = 500,
		pierce = 6,
		knockback = 0,
		bulletRadius = 0,
		color = Color3.fromRGB(255, 50, 50),
		casing = false,
		shake = 0.5,
		flash = 0,
		recoil = 3,
		sound = "Laser",
		pitch = 0.75
	},
	{
		id = "IceSkipper",
		name = "Ice Skipper",
		description = "Flings an ice disc that skips forward twice after it hits. Slows zombies a little.",
		slot = 1,
		rarity = "Uncommon",
		price = 0,
		crate = "Frost",
		icon = "iceSkipper",
		muzzle = 56,
		muzzleHeight = -10,
		hold = {
			scale = 2.8,
			grip = { 34, 95 },
			tilt = 0
		},
		damage = 5,
		interval = 0.3,
		pellets = 1,
		spread = 0,
		jitter = 1.5,
		speed = 1000,
		range = 520,
		pierce = 0,
		knockback = 30,
		bulletRadius = 7,
		skip = {
			count = 2,
			step = 120,
			radius = 30,
			damage = 3,
			gap = 0.09
		},
		tracerLength = 16,
		color = Color3.fromRGB(150, 220, 255),
		bulletColor = Color3.fromRGB(200, 240, 255),
		bulletTint = true,
		bulletSprite = "fx_bullet_ice_disc",
		chillTime = 1.5,
		sparkColor = Color3.fromRGB(220, 245, 255),
		casing = false,
		shake = 1.2,
		flash = 14,
		flashColor = Color3.fromRGB(170, 230, 255),
		recoil = 8,
		sound = "SkipperThrow",
		pitch = 1
	},
	{
		id = "Shatterblast",
		name = "Shatterblast",
		description = "Fires a heavy chunk of ice that shatters when it hits, spraying shards in every direction. Slows zombies a little.",
		slot = 2,
		rarity = "Rare",
		price = 0,
		crate = "Frost",
		icon = "shatterblast",
		muzzle = 65,
		muzzleHeight = -12,
		hold = {
			scale = 5,
			grip = { 58, 90 },
			support = { 98, 90 },
			tilt = 0
		},
		upgrades = {
			{ stat = "shatterRange", step = 0.04, label = "Shard reach", format = "count" }
		},
		damage = 20,
		interval = 0.65,
		pellets = 1,
		spread = 0,
		jitter = 1,
		speed = 900,
		range = 220,
		pierce = 0,
		knockback = 60,
		bulletRadius = 10,
		shards = 12,
		shardDamage = 2,
		shatterCone = 360,
		shatterRange = 180,
		color = Color3.fromRGB(170, 225, 255),
		bulletColor = Color3.fromRGB(210, 240, 255),
		bulletTint = true,
		bulletSprite = "fx_bullet_ice_chunk",
		chillTime = 1.5,
		sparkColor = Color3.fromRGB(220, 245, 255),
		casing = false,
		shake = 3,
		flash = 18,
		flashColor = Color3.fromRGB(170, 230, 255),
		recoil = 14,
		sound = "ShatterblastBoom",
		pitch = 1
	},
	{
		id = "IcicleCrossbow",
		name = "Icicle Crossbow",
		description = "Heavy icicle bolts pierce three zombies and push each one back. Slows zombies a little.",
		slot = 3,
		rarity = "Epic",
		price = 0,
		crate = "Frost",
		icon = "icicleCrossbow",
		muzzle = 65,
		muzzleHeight = -15,
		hold = {
			scale = 5.4,
			grip = { 58, 92 },
			support = { 100, 90 },
			tilt = 0
		},
		damage = 40,
		interval = 0.3,
		pellets = 1,
		spread = 0,
		jitter = 1,
		speed = 1400,
		range = 600,
		pierce = 3,
		knockback = 0,
		bulletRadius = 6,
		shove = 40,
		tracerLength = 30,
		color = Color3.fromRGB(140, 210, 255),
		bulletColor = Color3.fromRGB(200, 238, 255),
		bulletTint = true,
		bulletSprite = "fx_bullet_ice_bolt",
		chillTime = 1.5,
		sparkColor = Color3.fromRGB(220, 245, 255),
		casing = false,
		shake = 1.8,
		flash = 15,
		flashColor = Color3.fromRGB(150, 220, 255),
		recoil = 9,
		sound = "CrossbowShot",
		pitch = 1
	},
	{
		id = "FrostStaff",
		name = "Frost Staff",
		description = "An ice staff that rapid-fires ice lances. Every 8th lance is a giant one that pierces the whole line. Slows zombies a little.",
		slot = 4,
		rarity = "Legendary",
		price = 0,
		crate = "Frost",
		icon = "frostStaff",
		muzzle = 78,
		muzzleHeight = -5,
		hold = {
			scale = 2.8,
			grip = { 34, 95 },
			tilt = 0
		},
		damage = 26,
		interval = 0.06,
		pellets = 1,
		spread = 0,
		jitter = 5,
		speed = 1300,
		range = 580,
		pierce = 3,
		knockback = 10,
		bulletRadius = 8,
		cast = { time = 0.15, linger = 0.4 },
		bigEvery = 8,
		bigDamage = 3,
		bigRadius = 14,
		bigRange = 580,
		bigPierce = 99,
		bigFalloff = 0.9,
		bigSound = "StaffBigLance",
		tracerLength = 26,
		color = Color3.fromRGB(150, 220, 255),
		bulletColor = Color3.fromRGB(210, 244, 255),
		bulletTint = true,
		bulletSprite = "fx_bullet_ice_lance",
		chillTime = 1.5,
		sparkColor = Color3.fromRGB(220, 245, 255),
		casing = false,
		shake = 0.6,
		flash = 8,
		flashColor = Color3.fromRGB(170, 230, 255),
		recoil = 3,
		sound = "StaffLance",
		pitch = 1
	}
}

Guns.boneSplinter = {
	speed = 720,
	range = 150,
	pierce = 0,
	knockback = 40,
	bulletRadius = 4,
	tracerLength = 18,
	trail = "bone",
	color = Color3.fromRGB(255, 249, 234),
	bulletSprite = "fx_bullet_bone_pellet"
}

Guns.iceShard = {
	speed = 350,
	range = 180,
	chillTime = 1.5,
	skipOrigin = true,
	pierce = 0,
	knockback = 30,
	bulletRadius = 8,
	tracerLength = 16,
	trail = "none",
	color = Color3.fromRGB(200, 240, 255),
	bulletColor = Color3.fromRGB(220, 246, 255),
	bulletTint = true,
	bulletSprite = "fx_bullet_ice_shard",
	glowKind = "shard",
	glowColor = Color3.fromRGB(110, 190, 255),
	sparkColor = Color3.fromRGB(220, 245, 255),
	casing = false
}

local function holidayGun(base: string, items)
	for _, item in Guns.list do
		if item.id == base then
			local clone = table.clone(item)

			for k, item2 in items do
				clone[k] = item2
			end

			clone.base = base
			table.insert(Guns.list, clone)
			break
		end
	end
end
holidayGun("SniperRifle", {
	id = "CandyCaneSniper",
	name = "Candy Cane Sniper",
	description = "A peppermint sniper rifle. Each shot pierces up to 5 zombies.",
	price = 0,
	crate = "Holiday",
	icon = "xmasCaneSniper",
	bulletSprite = "fx_bullet_candy",
	bulletRotate = true
})

holidayGun("GrenadeLauncher", {
	id = "SnowmanLauncher",
	name = "Snowman Launcher",
	description = "Fires snowballs from its carrot nose. They burst into snow!",
	rarity = "Legendary",
	damage = 130,
	interval = 0.35,
	blastRadius = 110,
	price = 0,
	crate = "Holiday",
	icon = "xmasSnowLauncher",
	projectile = { icon = "grenadeShell", pixel = "snowball", size = 34 },
	trail = "none",
	blastLook = "snowball",
	blastSound = "FrostBurst",
	casing = false
})

holidayGun("SMG", {
	id = "TreeSMG",
	name = "Tree SMG",
	description = "A little Christmas tree that sprays ornaments. They pop into sparkles!",
	rarity = "Rare",
	price = 0,
	crate = "Holiday",
	icon = "xmasTreeSmg",
	bulletSprites = { "fx_bullet_ornament_red", "fx_bullet_ornament_green", "fx_bullet_ornament_gold" },
	hitPops = { "fx_ornament_pop_red", "fx_ornament_pop_green", "fx_ornament_pop_gold" },
	casing = false
})

Guns.byId = {}
Guns.bySlot = { {}, {}, {}, {} }

for k, item in Guns.list do
	item.index = k
	Guns.byId[item.id] = item
	table.insert(Guns.bySlot[item.slot], item)
end

local PixelSwitch = require(script.Parent.PixelSwitch)
local v = {
	Pistol = { 40, -10 },
	Shotgun = { 58, -10 },
	Rifle = { 60, -10 },
	Minigun = { 76, -12 },
	Revolver = { 49, -9 },
	SMG = { 58, -9 },
	AK47 = { 56, -10 },
	DualPistols = { 40, -10 },
	FlareGun = { 45, -9 },
	CombatShotgun = { 56, -10 },
	DragonsBreath = { 56, -9 },
	BattleRifle = { 58, -10 },
	SniperRifle = { 60, -9 },
	HeavyMinigun = { 80, -12 },
	GrenadeLauncher = { 69, -12 },
	Flamethrower = { 78, -12 },
	ArcGun = { 69, -12 },
	LaserRifle = { 60, -10 },
	BonePistol = { 45, -10 },
	Bonebreaker = { 51, -9 },
	PhantomRifle = { 60, -9 },
	SkullCannon = { 76, -12 },
	RayGun = { 45, -10 },
	Buzzsaw = { 56, -9 },
	SeekerRifle = { 60, -7 },
	GatlingCannon = { 85, -13 },
	CandyCaneSniper = { 60, -9 },
	SnowmanLauncher = { 69, -12 },
	TreeSMG = { 58, -9 }
}
local pixelMuzzle

if PixelSwitch.config.mode == "on" then
	pixelMuzzle = true
else
	local RunService = game:GetService("RunService")
	pixelMuzzle = RunService:IsStudio() and workspace:GetAttribute("PixelMuzzle") == true
end

Guns.pixelMuzzle = pixelMuzzle

if Guns.pixelMuzzle then
	for k, v2 in v do
		local v3 = Guns.byId[k]

		if not v3 then
			continue
		end

		local muzzle = v2[1]
		local muzzleHeight = v2[2]
		v3.muzzle = muzzle
		v3.muzzleHeight = muzzleHeight
	end
end

for _, list in Guns.bySlot do
	table.sort(list, function(a, b): boolean
		local order = Guns.rarities[a.rarity].order
		local order2 = Guns.rarities[b.rarity].order

		if order ~= order2 then
			return order < order2
		end

		if (a.crate ~= nil) == (b.crate ~= nil) then
			return a.price < b.price
		end

		return b.crate ~= nil
	end)
end

Guns.upgradeSlotScale = { 1, 1.25, 1.5, 1.75 }

Guns.upgradeLevelScale = { 1, 2, 4, 6, 9, 13, 18 }
function Guns.upgradeScale(p: number)
	local upgradeLevelScale = Guns.upgradeLevelScale
	return upgradeLevelScale[math.clamp(p + 1, 1, #upgradeLevelScale)]
end

function Guns.upgradePrice(p, p2: number)
	return math.round(Guns.rarities[p.rarity].upgradeBase * (Guns.upgradeSlotScale[p.slot] or 1) * Guns.upgradeScale(p2) / 50) * 50
end

function Guns.levelOf(p, p2: string)
	local levels = p and p.levels
	local v2

	if typeof(levels) == "table" then
		v2 = levels[p2]
	end

	if typeof(v2) ~= "number" or v2 ~= v2 or v2 < 1 then
		return 0
	end

	local v3 = math.floor((math.min(v2, Guns.maxLevel)))

	if v3 < Guns.saveMax then
		return v3
	end

	local v4

	if typeof(p.gunPlus) == "table" then
		v4 = p.gunPlus[p2]
	end

	if typeof(v4) == "number" and v4 == v4 and not (v4 < 1) then
		return (math.max(v3, (math.min(Guns.saveMax + math.floor(v4), Guns.maxLevel))))
	end

	return v3
end

function Guns.canPlus(p, p2: string): boolean
	local gunPlus = p.gunPlus

	if gunPlus == nil then
		return true
	end

	if typeof(gunPlus) ~= "table" then
		return false
	end

	for k in gunPlus do
		if typeof(k) ~= "string" then
			return false
		end
	end

	return gunPlus[p2] == nil or typeof(gunPlus[p2]) == "number"
end

function Guns:setLevel(p: string, p2: number, flag: boolean?)
	local v2 = math.clamp(math.floor(p2), 0, Guns.maxLevel)
	local levels = self.levels
	local v3

	if v2 > 0 then
		v3 = math.min(v2, Guns.saveMax)
	end

	levels[p] = v3
	local v4 = v2 - Guns.saveMax

	if v4 > 0 then
		if self.gunPlus == nil then
			self.gunPlus = {}
		end

		self.gunPlus[p] = v4
	elseif flag and typeof(self.gunPlus) == "table" then
		self.gunPlus[p] = nil
	end
end

function Guns.levelBonus(p: number)
	return Guns.damagePerLevel * p
end

function Guns.damageAt(p, p2: number)
	return p.damage * (1 + Guns.levelBonus(p2))
end

local v2 = {}
function Guns.at(p, value: number?)
	local v3 = math.clamp(math.floor(value or 0), 0, Guns.abilityMax)

	if v3 == 0 or not p.upgrades then
		return p
	end

	local v4 = v2[p.id]

	if not v4 then
		v4 = {}
		v2[p.id] = v4
	end

	local result = v4[v3]

	if result then
		return result
	end

	result = table.clone(p)

	for _, upgrade in p.upgrades do
		result[upgrade.stat] = p[upgrade.stat] * (1 + upgrade.step * v3)
	end

	v4[v3] = result

	return result
end

local function reachUpgrade()
	local shatterblast = Guns.byId.Shatterblast

	if not (shatterblast and shatterblast.upgrades) then
		return nil, nil
	end

	for _, upgrade in shatterblast.upgrades do
		if upgrade.stat == "shatterRange" then
			return shatterblast, upgrade
		end
	end

	return shatterblast, nil
end

function Guns.shardReachLevel(p)
	local shatterblast = Guns.byId.Shatterblast
	local v3

	if shatterblast and shatterblast.upgrades then
		for _, upgrade in shatterblast.upgrades do
			if upgrade.stat == "shatterRange" then
				v3 = upgrade
				break
			end
		end
	else
		shatterblast = nil
	end

	if shatterblast and v3 and p.shatterRange then
		return (math.clamp(math.round((p.shatterRange / shatterblast.shatterRange - 1) / v3.step), 0, Guns.abilityMax))
	end

	return 0
end

function Guns.shardReach(value: number)
	local shatterblast = Guns.byId.Shatterblast
	local v3

	if shatterblast and shatterblast.upgrades then
		for _, upgrade in shatterblast.upgrades do
			if upgrade.stat == "shatterRange" then
				v3 = upgrade
				break
			end
		end
	else
		shatterblast = nil
	end

	if not shatterblast then
		return Guns.iceShard.range
	end

	local v4 = not v3 and 0 or v3.step
	return shatterblast.shatterRange * (1 + v4 * math.clamp(value, 0, Guns.abilityMax))
end

local object = setmetatable({}, { __mode = "k" })
function Guns.withRange(p, p2: number)
	if math.abs(p2 - 1) < 1e-6 or not p.range then
		return p
	end

	local v3 = object[p]

	if not v3 then
		v3 = {}
		object[p] = v3
	end

	local v4 = math.round(p2 * 1000)
	local v5 = v3[v4]

	if not v5 then
		v5 = table.clone(p)
		v5.range = p.range * p2
		v3[v4] = v5
	end

	return v5
end

local object2 = setmetatable({}, { __mode = "k" })
function Guns.bigSwing(data)
	local v3 = object2[data]

	if v3 then
		return v3
	end

	local v4 = Guns.byId[data.id] or data
	local clone = table.clone(data)
	clone.damage = data.damage * data.bigDamage
	clone.bulletRadius = data.bigRadius
	clone.range = data.bigRange * data.range / v4.range

	if data.bigProjectile then
		clone.projectile = table.clone(data.bigProjectile)
		clone.trail = "none"
	elseif data.projectile then
		clone.projectile = table.clone(data.projectile)
		clone.projectile.size = data.projectile.size * 2
	end

	if data.bigPierce then
		clone.pierce = data.bigPierce
	end

	if data.bigShove then
		clone.shove = data.bigShove
	end

	if data.bigFalloff then
		clone.pierceFalloff = data.bigFalloff
	end

	if data.bulletSprite and not data.bigProjectile then
		clone.bulletScale = 2
	end

	clone.sound = data.bigSound or data.sound
	clone.recoil = data.recoil * 1.5
	clone.shake = data.shake * 2
	clone.big = true
	object2[data] = clone
	return clone
end

Guns.speedScale = 1.3

Guns.feelStage = 2
Guns.feelStageStudio = 2

function Guns.bulletSpeed(data)
	if data.projectile or data.homing or data.orb then
		return data.speed
	end

	return data.speed * Guns.speedScale
end

function Guns.fireInterval(p, value: number?)
	local spinUp = p.spinUp

	if not spinUp then
		return p.interval
	end

	local v3 = math.clamp(value or 0, 0, 1)
	return 1 / (1 / spinUp.from + (1 / p.interval - 1 / spinUp.from) * v3)
end

function Guns.spinAfter(p, p2: number, flag: boolean, p3: number)
	local spinUp = p.spinUp

	if not spinUp then
		return 0
	end

	if flag then
		return (math.min(1, p2 + p3 / p.spinTime))
	end

	return (math.max(0, p2 - p3 / spinUp.cool))
end

function Guns.castStep(p, state, flag: boolean, p2: number, p3): boolean
	local cast = p.cast

	if cast then
		local v3 = p3 or p

		if state.key ~= v3 then
			state.key = v3
			state.charge = 0
			state.linger = 0
		end

		if flag then
			state.linger = cast.linger

			if state.charge < cast.time then
				state.charge = math.min(cast.time, state.charge + p2)
			end

			return state.charge >= cast.time
		end

		if state.charge >= cast.time and state.linger > 0 then
			state.linger -= p2

			if state.linger <= 0 then
				state.charge = 0
				state.linger = 0
			end
		else
			state.charge = 0
			state.linger = 0
		end

		return false
	end

	state.charge = 0
	state.linger = 0
	state.key = nil
	return true
end

function Guns.newCast()
	return { charge = 0, linger = 0, key = nil }
end

return Guns