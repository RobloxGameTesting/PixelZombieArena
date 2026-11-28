local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local SoundSprite = require(script.Parent.SoundSprite)

local v = {}

for _, childName in {
	"SoundSprite2",
	"SoundSprite3",
	"SoundSprite4",
	"SoundSprite5",
	"SoundSprite6",
	"SoundSprite7",
	"SoundSprite8",
	"SoundSprite9",
	"SoundSprite11",
	"SoundSprite12",
	"SoundSprite13",
	"SoundSprite14",
	"SoundSprite15",
	"SoundSprite16",
	"SoundSprite17",
	"SoundSprite18",
	"SoundSprite19",
	"SoundSprite20",
	"SoundSprite21",
	"SoundSprite22"
} do
	local child = script.Parent:FindFirstChild(childName)
	local module

	if child then
		module = require(child)
	end

	if module and module.sfx and module.sounds then
		table.insert(v, { name = childName, sprite = module, ok = false, keeper = nil })
	end
end

local v2 = {
	Pistol = {
		volume = 0.23,
		pitch = 1,
		spread = 0.06,
		gap = 0.03,
		fallback = { "snap.mp3", 0.5, 1 }
	},
	Revolver = {
		volume = 0.28,
		pitch = 1,
		spread = 0.05,
		gap = 0.05,
		fallback = { "snap.mp3", 0.55, 0.78 }
	},
	SMG = {
		volume = 0.17,
		pitch = 1,
		spread = 0.07,
		gap = 0.03,
		steady = true,
		fallback = { "snap.mp3", 0.35, 1.25 }
	},
	Shotgun = {
		volume = 0.28,
		pitch = 1,
		spread = 0.05,
		gap = 0.05,
		fallback = { "collide.wav", 0.6, 1.5 }
	},
	Rifle = {
		volume = 0.2,
		pitch = 1,
		spread = 0.05,
		gap = 0.03,
		fallback = { "snap.mp3", 0.4, 0.8 }
	},
	AK47 = {
		volume = 0.22,
		pitch = 1,
		spread = 0.05,
		gap = 0.03,
		fallback = { "snap.mp3", 0.4, 0.9 }
	},
	Minigun = {
		volume = 0.2,
		pitch = 1,
		spread = 0.08,
		gap = 0.03,
		steady = true,
		fallback = { "snap.mp3", 0.3, 1.35 }
	},
	LowThump = { volume = 0.21, pitch = 1, spread = 0.04, gap = 0.05 },
	ShotgunPump = { volume = 0.17, pitch = 1, spread = 0.03, gap = 0.2 },
	RifleBolt = { volume = 0.19, pitch = 1, spread = 0.03, gap = 0.2 },
	MinigunRattle = {
		volume = 0.07,
		pitch = 1,
		spread = 0.06,
		gap = 0.12,
		steady = true
	},
	Equip1 = { volume = 0.18, pitch = 1, spread = 0.02, gap = 0.2 },
	Equip2 = { volume = 0.18, pitch = 1, spread = 0.02, gap = 0.2 },
	Equip3 = { volume = 0.18, pitch = 1, spread = 0.02, gap = 0.2 },
	Equip4 = { volume = 0.18, pitch = 1, spread = 0.02, gap = 0.2 },
	Affordable = { volume = 0.2, pitch = 1, spread = 0, gap = 0.5 },
	FlareGun = {
		volume = 0.24,
		pitch = 1,
		spread = 0.05,
		gap = 0.08,
		fallback = { "snap.mp3", 0.45, 0.6 }
	},
	DragonsBreath = {
		volume = 0.28,
		pitch = 1,
		spread = 0.05,
		gap = 0.08,
		fallback = { "collide.wav", 0.6, 1.3 }
	},
	BonePistol = {
		volume = 0.27,
		pitch = 1,
		spread = 0.05,
		gap = 0.05,
		fallback = { "snap.mp3", 0.55, 0.7 }
	},
	Bonebreaker = {
		volume = 0.28,
		pitch = 1,
		spread = 0.05,
		gap = 0.08,
		fallback = { "collide.wav", 0.6, 1.3 }
	},
	PhantomRifle = {
		volume = 0.22,
		pitch = 1,
		spread = 0.05,
		gap = 0.04,
		fallback = { "snap.mp3", 0.45, 0.75 }
	},
	SkullCannon = {
		volume = 0.26,
		pitch = 1,
		spread = 0.06,
		gap = 0.08,
		fallback = { "collide.wav", 0.45, 1.6 }
	},
	SkullBurst = {
		volume = 0.34,
		pitch = 1,
		spread = 0.08,
		gap = 0.08,
		fallback = { "collide.wav", 0.8, 0.5 }
	},
	SniperRifle = {
		volume = 0.32,
		pitch = 1,
		spread = 0.04,
		gap = 0.1,
		fallback = { "snap.mp3", 0.7, 0.6 }
	},
	GrenadeLauncher = {
		volume = 0.25,
		pitch = 1,
		spread = 0.06,
		gap = 0.08,
		fallback = { "collide.wav", 0.45, 1.8 }
	},
	RayGun = {
		volume = 0.24,
		pitch = 1,
		spread = 0.06,
		gap = 0.06,
		fallback = { "electronicpingshort.wav", 0.3, 1.6 }
	},
	PlasmaPop = {
		volume = 0.2,
		pitch = 1,
		spread = 0.1,
		gap = 0.05,
		fallback = { "collide.wav", 0.35, 1.4 }
	},
	Buzzsaw = {
		volume = 0.26,
		pitch = 1,
		spread = 0.05,
		gap = 0.08,
		fallback = { "collide.wav", 0.5, 2 }
	},
	SeekerRifle = {
		volume = 0.2,
		pitch = 1,
		spread = 0.05,
		gap = 0.04,
		fallback = { "snap.mp3", 0.4, 0.95 }
	},
	GatlingCannon = {
		volume = 0.12,
		pitch = 1,
		spread = 0.06,
		gap = 0.025,
		steady = true,
		fallback = { "snap.mp3", 0.3, 1.1 }
	},
	ThrowingStars = {
		volume = 0.22,
		pitch = 1,
		spread = 0.06,
		gap = 0.05,
		fallback = { "snap.mp3", 0.35, 1.6 }
	},
	KunaiVolley = {
		volume = 0.26,
		pitch = 1,
		spread = 0.05,
		gap = 0.08,
		fallback = { "snap.mp3", 0.4, 1.4 }
	},
	KunaiPop = {
		volume = 0.16,
		pitch = 1,
		spread = 0.1,
		gap = 0.04,
		fallback = { "collide.wav", 0.3, 1.6 }
	},
	ChainSickle = {
		volume = 0.24,
		pitch = 1,
		spread = 0.05,
		gap = 0.08,
		fallback = { "collide.wav", 0.4, 1.8 }
	},
	CrescentKatana = {
		volume = 0.2,
		pitch = 1,
		spread = 0.06,
		gap = 0.06,
		fallback = { "collide.wav", 0.4, 2 }
	},
	KatanaBig = {
		volume = 0.32,
		pitch = 1,
		spread = 0.04,
		gap = 0.1,
		fallback = { "collide.wav", 0.6, 1.4 }
	},
	ShurikenStorm = {
		volume = 0.3,
		pitch = 1,
		spread = 0.04,
		gap = 0.2,
		fallback = { "snap.mp3", 0.4, 1.8 }
	},
	Substitution = {
		volume = 0.3,
		pitch = 1,
		spread = 0.04,
		gap = 0.2,
		fallback = { "collide.wav", 0.4, 1.2 }
	},
	ThousandCuts = {
		volume = 0.36,
		pitch = 1,
		spread = 0,
		gap = 0.3,
		fallback = { "collide.wav", 0.6, 1.6 }
	},
	DojoShake = {
		volume = 0.16,
		pitch = 1,
		spread = 0.03,
		gap = 0.04,
		steady = true
	},
	DojoOpen = { volume = 0.27, pitch = 1, spread = 0, gap = 0.3 },
	DojoBig = { volume = 0.34, pitch = 1, spread = 0, gap = 0.5 },
	KrakenCrateShake = {
		volume = 0.16,
		pitch = 1,
		spread = 0.03,
		gap = 0.04,
		steady = true
	},
	KrakenCrateBig = { volume = 0.34, pitch = 1, spread = 0, gap = 0.5 },
	HolidayShake = {
		volume = 0.16,
		pitch = 1,
		spread = 0.03,
		gap = 0.04,
		steady = true
	},
	HolidayOpen = { volume = 0.27, pitch = 1, spread = 0, gap = 0.3 },
	HolidayBig = { volume = 0.34, pitch = 1, spread = 0, gap = 0.5 },
	FrostShake = {
		volume = 0.16,
		pitch = 1,
		spread = 0.03,
		gap = 0.04,
		steady = true
	},
	FrostOpen = { volume = 0.27, pitch = 1, spread = 0, gap = 0.3 },
	FrostBig = { volume = 0.34, pitch = 1, spread = 0, gap = 0.5 },
	NinjaKanji = { volume = 0.26, pitch = 1, spread = 0, gap = 0.3 },
	NinjaZan = {
		volume = 0.11,
		pitch = 1,
		spread = 0.06,
		gap = 0.1,
		steady = true
	},
	NinjaPoof = { volume = 0.3, pitch = 1, spread = 0.04, gap = 0.2 },
	PetIaiDraw = { volume = 0.22, pitch = 1, spread = 0.04, gap = 0.2 },
	PetIaiWave = { volume = 0.24, pitch = 1, spread = 0.05, gap = 0.2 },
	PetShurikenSpin = { volume = 0.18, pitch = 1, spread = 0.05, gap = 0.25 },
	PetShurikenHit = {
		volume = 0.12,
		pitch = 1,
		spread = 0.08,
		gap = 0.06,
		steady = true
	},
	PetFoxWhirl = { volume = 0.24, pitch = 1, spread = 0.04, gap = 0.5 },
	PetFoxBurst = { volume = 0.3, pitch = 1, spread = 0.04, gap = 0.5 },
	PetFoxBlock = {
		volume = 0.1,
		pitch = 1,
		spread = 0.08,
		gap = 0.12,
		steady = true
	},
	PetTongue = { volume = 0.22, pitch = 1, spread = 0.05, gap = 0.2 },
	PetSlap = {
		volume = 0.12,
		pitch = 1,
		spread = 0.08,
		gap = 0.05,
		steady = true
	},
	PetGulp = { volume = 0.16, pitch = 1, spread = 0.05, gap = 0.3 },
	PetShadowPoof = { volume = 0.26, pitch = 1, spread = 0.05, gap = 0.15 },
	PetShadowSwing = { volume = 0.3, pitch = 1, spread = 0.03, gap = 0.12 },
	KrakenRise = { volume = 0.8, pitch = 1, spread = 0.04, gap = 0.3 },
	KrakenSlam = { volume = 0.75, pitch = 1, spread = 0.05, gap = 0.25 },
	KrakenSweep = { volume = 0.8, pitch = 1, spread = 0.04, gap = 0.35 },
	KrakenRoar = { volume = 1, pitch = 1, spread = 0.03, gap = 0.8 },
	KrakenJetCharge = { volume = 0.5, pitch = 1, spread = 0, gap = 0.5 },
	KrakenJet = { volume = 0.5, pitch = 1, spread = 0.03, gap = 0.3 },
	KrakenSink = { volume = 0.75, pitch = 1, spread = 0.04, gap = 0.35 },
	KrakenDive = { volume = 0.9, pitch = 1, spread = 0, gap = 0.5 },
	KrakenDeathBoom = { volume = 0.85, pitch = 1, spread = 0.03, gap = 0.03 },
	KrakenHeadFall = { volume = 1, pitch = 1, spread = 0, gap = 1 },
	KrakenArmSummon = { volume = 0.5, pitch = 1, spread = 0.04, gap = 0.2 },
	KrakenCrateOpen = { volume = 0.5, pitch = 1, spread = 0, gap = 0.3 },
	HeliRotor = { volume = 0.5, pitch = 1, spread = 0, gap = 0.5 },
	Maelstrom = { volume = 0.5, pitch = 1, spread = 0.03, gap = 0.3 },
	TidalWave = { volume = 0.5, pitch = 1, spread = 0.04, gap = 0.2 },
	KrakenScreechRise = { volume = 0.8, pitch = 1, spread = 0.05, gap = 0.25 },
	KrakenScreechHurt = { volume = 0.8, pitch = 1, spread = 0.05, gap = 0.25 },
	KrakenHeadRoar = { volume = 0.9, pitch = 1, spread = 0.03, gap = 0.6 },
	KrakenHeadHurt = { volume = 0.7, pitch = 1, spread = 0.05, gap = 0.5 },
	KrakenHeadDeath = { volume = 1, pitch = 1, spread = 0, gap = 1 },
	RaidSiren = { volume = 0.45, pitch = 1, spread = 0, gap = 1 },
	PetSnare = { volume = 0.3, pitch = 1, spread = 0.05, gap = 0.15 },
	PetSwoop = { volume = 0.24, pitch = 1, spread = 0.05, gap = 0.2 },
	PetQuills = { volume = 0.22, pitch = 1, spread = 0.05, gap = 0.2 },
	PetEcho = { volume = 0.22, pitch = 1, spread = 0.04, gap = 0.3 },
	PetComet = { volume = 0.26, pitch = 1, spread = 0.04, gap = 0.3 },
	PetMoonbeam = { volume = 0.3, pitch = 1, spread = 0.03, gap = 0.15 },
	PetSnowThrow = { volume = 0.25, pitch = 1, spread = 0.04, gap = 0.1 },
	PetSnowSplat = { volume = 0.3, pitch = 1, spread = 0.05, gap = 0.08 },
	PetBark = { volume = 0.32, pitch = 1, spread = 0.04, gap = 0.2 },
	PetRoar = { volume = 0.35, pitch = 1, spread = 0.03, gap = 0.3 },
	PetFrostBreath = { volume = 0.3, pitch = 1, spread = 0.03, gap = 0.3 },
	PetSlide = { volume = 0.26, pitch = 1, spread = 0.04, gap = 0.3 },
	PetFrostTouch = { volume = 0.2, pitch = 1, spread = 0.06, gap = 0.12 },
	PetGiftBell = { volume = 0.28, pitch = 1, spread = 0.04, gap = 0.1 },
	PetGiftPop = { volume = 0.3, pitch = 1, spread = 0.05, gap = 0.08 },
	BrawlJab = { volume = 0.35, pitch = 1, spread = 0.06, gap = 0.05 },
	BrawlHook = { volume = 0.45, pitch = 1, spread = 0.05, gap = 0.08 },
	BrawlTigerBoom = { volume = 0.6, pitch = 1, spread = 0.03, gap = 0.15 },
	BrawlTigerRoar = { volume = 0.45, pitch = 1, spread = 0.03, gap = 0.3 },
	BrawlKickSwing = { volume = 0.4, pitch = 1, spread = 0.05, gap = 0.15 },
	BrawlKickBurst = { volume = 0.22, pitch = 1, spread = 0.08, gap = 0.04 },
	KiCharge = { volume = 0.35, pitch = 1, spread = 0.03, gap = 0.2 },
	KiFly = { volume = 0.35, pitch = 1, spread = 0.04, gap = 0.15 },
	KiBurst = { volume = 0.55, pitch = 1, spread = 0.03, gap = 0.15 },
	LabArmWarn = { volume = 0.55, pitch = 1, spread = 0.02, gap = 0.3 },
	LabArmDown = { volume = 0.7, pitch = 1, spread = 0.03, gap = 0.2 },
	LabArmGrab = { volume = 0.6, pitch = 1, spread = 0.03, gap = 0.2 },
	LabLaserCharge = { volume = 0.55, pitch = 1, spread = 0.02, gap = 0.3 },
	LabLaserFire = { volume = 0.55, pitch = 1, spread = 0.02, gap = 0.3 },
	LabShot = { volume = 0.25, pitch = 1, spread = 0.05, gap = 0.06 },
	LabShutter = { volume = 0.6, pitch = 1, spread = 0.03, gap = 0.15 },
	LabDrone = { volume = 0.35, pitch = 1, spread = 0.04, gap = 0.2 },
	LabSentryFire = { volume = 0.3, pitch = 1, spread = 0.05, gap = 0.08 },
	LabJailLock = { volume = 0.6, pitch = 1, spread = 0.03, gap = 0.2 },
	LabGlassCrack = { volume = 0.45, pitch = 1, spread = 0.04, gap = 0.1 },
	LabGlassBreak = { volume = 0.65, pitch = 1, spread = 0.03, gap = 0.2 },
	LabCoreAlarm = { volume = 0.5, pitch = 1, spread = 0, gap = 1 },
	LabArmCollapse = { volume = 0.75, pitch = 1, spread = 0.03, gap = 0.3 },
	LabEyeDeath = { volume = 0.85, pitch = 1, spread = 0, gap = 1 },
	LabGate = { volume = 0.55, pitch = 1, spread = 0.02, gap = 0.5 },
	LabSentryAim = { volume = 0.3, pitch = 1, spread = 0.05, gap = 0.15 },
	LabBlast = { volume = 0.45, pitch = 1, spread = 0.05, gap = 0.12 },
	LabFire = { volume = 0.15, pitch = 1, spread = 0, gap = 1 },
	MechLaserOn = { volume = 0.5, pitch = 1, spread = 0.04, gap = 0.12 },
	MechLaserLoop = { volume = 0.35, pitch = 1, spread = 0, gap = 1 },
	MechLaserHeat = { volume = 0.45, pitch = 1, spread = 0.03, gap = 0.3 },
	MechSparkZap = {
		volume = 0.45,
		pitch = 1,
		spread = 0.08,
		gap = 0.1,
		steady = true,
		borrow = { "TeslaZap", 1.5, 0.06 }
	},
	SkyMechSummon = {
		volume = 0.7,
		pitch = 1,
		spread = 0,
		gap = 0.5,
		borrow = { "MechPowerUp", 1, 0.28 }
	},
	SkyMechHover = { volume = 0.3, pitch = 1, spread = 0, gap = 1 },
	SkyMechBolt = {
		volume = 0.35,
		pitch = 1,
		spread = 0.06,
		gap = 0.1,
		borrow = { "Laser", 1.55, 0.0286 }
	},
	SkyMechMissile = {
		volume = 0.45,
		pitch = 1,
		spread = 0.05,
		gap = 0.2,
		borrow = { "RocketLaunch", 1.45, 0.039 }
	},
	SkyMechWarn = { volume = 0.6, pitch = 1, spread = 0, gap = 0.5 },
	SkyMechDive = {
		volume = 0.7,
		pitch = 1,
		spread = 0.03,
		gap = 0.3,
		borrow = { "MeteorFall", 1.25, 0.26 }
	},
	SkyMechBreak = { volume = 0.6, pitch = 1, spread = 0.04, gap = 0.2 },
	VoiceSkyOnline = { volume = 0.8, pitch = 1, spread = 0, gap = 1 },
	VoiceSkyTarget = { volume = 0.7, pitch = 1, spread = 0, gap = 5 },
	VoiceSkyMissiles = { volume = 0.7, pitch = 1, spread = 0, gap = 4 },
	VoiceSkyDestruct = { volume = 0.8, pitch = 1, spread = 0, gap = 1 },
	PodFall = {
		volume = 0.5,
		pitch = 1,
		spread = 0.03,
		gap = 0.3,
		borrow = { "Throw", 0.55, 0.1 }
	},
	BurrowRumble = {
		volume = 0.5,
		pitch = 1,
		spread = 0.05,
		gap = 0.2,
		borrow = { "Shockwave", 0.55, 0.16 }
	},
	BurrowBurst = {
		volume = 0.6,
		pitch = 1,
		spread = 0.06,
		gap = 0.15,
		borrow = { "AbomSmash", 0.7, 0.24 }
	},
	BurrowDig = {
		volume = 0.45,
		pitch = 1,
		spread = 0.08,
		gap = 0.15,
		borrow = { "Break", 0.6, 0.16 }
	},
	PodLand = {
		volume = 0.7,
		pitch = 1,
		spread = 0.05,
		gap = 0.15,
		borrow = { "AbomSmash", 0.8, 0.195 }
	},
	PodOpen = {
		volume = 0.6,
		pitch = 1,
		spread = 0.05,
		gap = 0.15,
		borrow = { "GasPop", 0.85, 0.112 }
	},
	CrawlerChirp = {
		volume = 0.35,
		pitch = 1,
		spread = 0.1,
		gap = 0.15,
		steady = true
	},
	PodBreak = {
		volume = 0.6,
		pitch = 1,
		spread = 0.06,
		gap = 0.1,
		borrow = { "Break", 0.8, 0.16 }
	},
	PodCrumble = {
		volume = 0.5,
		pitch = 1,
		spread = 0.05,
		gap = 0.2,
		borrow = { "Impact", 0.7, 0.12 }
	},
	SplitterShatter = {
		volume = 0.7,
		pitch = 1,
		spread = 0.06,
		gap = 0.1,
		borrow = { "Break", 1.3, 0.11 }
	},
	HarpoonPistol = {
		volume = 0.28,
		pitch = 1,
		spread = 0.05,
		gap = 0.05,
		borrow = { "Revolver", 0.85, 0.28 }
	},
	TideShotgun = {
		volume = 0.28,
		pitch = 1,
		spread = 0.05,
		gap = 0.05,
		borrow = { "Shotgun", 0.8, 0.28 }
	},
	RiptideRifle = {
		volume = 0.2,
		pitch = 1,
		spread = 0.05,
		gap = 0.03,
		borrow = { "Rifle", 0.9, 0.2 }
	},
	AnchorCannon = {
		volume = 0.25,
		pitch = 1,
		spread = 0.06,
		gap = 0.08,
		borrow = { "GrenadeLauncher", 0.7, 0.25 }
	},
	SyringeShot = {
		volume = 0.3,
		pitch = 1,
		spread = 0.06,
		gap = 0.05,
		borrow = { "Throw", 1.4, 0.2 }
	},
	SerumPop = {
		volume = 0.32,
		pitch = 1,
		spread = 0.08,
		gap = 0.06,
		borrow = { "Break", 1.3, 0.25 }
	},
	NailStick = {
		volume = 0.18,
		pitch = 1,
		spread = 0.1,
		gap = 0.08,
		borrow = { "MetalClang", 1.6, 0.1 }
	},
	ShrinkZap = {
		volume = 0.3,
		pitch = 1,
		spread = 0.05,
		gap = 0.08,
		borrow = { "Laser", 1.4, 0.15 }
	},
	ShrinkPop = {
		volume = 0.22,
		pitch = 1,
		spread = 0.08,
		gap = 0.06,
		borrow = { "PlasmaPop", 1.6, 0.18 }
	},
	PhotonOn = { volume = 0.3, pitch = 1, spread = 0.04, gap = 0.15 },
	PhotonLoop = {
		volume = 0.22,
		pitch = 1,
		spread = 0,
		gap = 1,
		steady = true
	},
	PhotonOff = { volume = 0.2, pitch = 1, spread = 0.04, gap = 0.15 },
	WyrmCall = {
		volume = 0.5,
		pitch = 1,
		spread = 0,
		gap = 1,
		borrow = { "AbomSmash", 0.6, 0.55 }
	},
	WyrmBreath = {
		volume = 0.4,
		pitch = 1,
		spread = 0,
		gap = 1,
		steady = true
	},
	WyrmIceShatter = {
		volume = 0.3,
		pitch = 1,
		spread = 0.06,
		gap = 0.15,
		borrow = { "IceShatter", 1, 0.3 }
	},
	GlacierShatter = {
		volume = 0.55,
		pitch = 1,
		spread = 0.04,
		gap = 0.3,
		borrow = { "Explosion", 0.8, 0.45 }
	},
	FrostShardTing = {
		volume = 0.12,
		pitch = 1,
		spread = 0.1,
		gap = 0.08,
		steady = true
	},
	GlacierLand = {
		volume = 0.55,
		pitch = 1,
		spread = 0.04,
		gap = 0.25,
		borrow = { "AbomSmash", 0.7, 0.26 }
	},
	SkipperThrow = {
		volume = 0.28,
		pitch = 1,
		spread = 0.06,
		gap = 0.05,
		borrow = { "Throw", 1.35, 0.26 }
	},
	ShatterblastBoom = {
		volume = 0.3,
		pitch = 1,
		spread = 0.05,
		gap = 0.1,
		borrow = { "Shotgun", 0.78, 0.3 }
	},
	CrossbowShot = {
		volume = 0.24,
		pitch = 1,
		spread = 0.05,
		gap = 0.05,
		borrow = { "Revolver", 1.25, 0.22 }
	},
	StaffLance = {
		volume = 0.16,
		pitch = 1,
		spread = 0.08,
		gap = 0.06,
		borrow = { "Laser", 1.7, 0.1 }
	},
	StaffBigLance = {
		volume = 0.24,
		pitch = 1,
		spread = 0.04,
		gap = 0.1,
		borrow = { "StaffLance", 0.85, 0.24 }
	},
	UltReaper = { volume = 0.9, pitch = 1, spread = 0, gap = 0.3 },
	UltWinterShatter = { volume = 0.9, pitch = 1, spread = 0, gap = 0.3 },
	UltWinterWind = { volume = 0.4, pitch = 1, spread = 0, steady = true },
	UltWinterBreak = { volume = 0.9, pitch = 1, spread = 0, gap = 0.3 },
	UltBulwark = { volume = 0.9, pitch = 1, spread = 0, gap = 0.3 },
	UltTitanSquad = { volume = 0.9, pitch = 1, spread = 0, gap = 0.3 },
	UltBotRain = { volume = 0.9, pitch = 1, spread = 0, gap = 0.3 },
	UltMiracle = { volume = 0.8, pitch = 1, spread = 0, gap = 0.3 },
	UltBarrage = { volume = 0.9, pitch = 1, spread = 0, gap = 0.3 },
	UltWhiteout = { volume = 0.9, pitch = 1, spread = 0, gap = 0.3 },
	UltSatellite = { volume = 0.9, pitch = 1, spread = 0, gap = 0.3 },
	UltSentry = { volume = 0.9, pitch = 1, spread = 0, gap = 0.3 },
	UltThunderhead = { volume = 0.8, pitch = 1, spread = 0, gap = 0.3 },
	UltPlagueFog = { volume = 0.9, pitch = 1, spread = 0, gap = 0.3 },
	UltSkyStomp = { volume = 0.9, pitch = 1, spread = 0, gap = 0.3 },
	UltIssen = { volume = 0.9, pitch = 1, spread = 0, gap = 0.3 },
	ArcGun = {
		volume = 0.17,
		pitch = 1,
		spread = 0.08,
		gap = 0.05,
		fallback = { "electronicpingshort.wav", 0.25, 2.2 }
	},
	Turret = {
		volume = 0.12,
		pitch = 1,
		spread = 0.1,
		gap = 0.05,
		steady = true,
		fallback = { "clickfast.wav", 0.3, 1.3 }
	},
	Drone = {
		volume = 0.1,
		pitch = 1,
		spread = 0.1,
		gap = 0.05,
		steady = true,
		fallback = { "clickfast.wav", 0.25, 1.9 }
	},
	Laser = { volume = 0.13, pitch = 1, spread = 0.06, gap = 0.12 },
	FlameJet = { volume = 0.15, pitch = 1, spread = 0.08, gap = 0.4 },
	FlameLoop = { volume = 0.15, pitch = 1, spread = 0, gap = 0 },
	FlameIgnite = { volume = 0.18, pitch = 1, spread = 0.05, gap = 0.15 },
	FlameOut = { volume = 0.14, pitch = 1, spread = 0.05, gap = 0.15 },
	Hit = {
		volume = 0.17,
		pitch = 1,
		spread = 0.15,
		gap = 0.04,
		steady = true,
		fallback = { "hit.wav", 0.2, 1.3 }
	},
	Kill = {
		volume = 0.225,
		pitch = 1,
		spread = 0.18,
		gap = 0.07,
		fallback = { "splat.wav", 0.44, 1 }
	},
	Explosion = {
		volume = 0.37,
		pitch = 1,
		spread = 0.08,
		gap = 0.08,
		fallback = { "collide.wav", 0.85, 0.55 }
	},
	SmallExplosion = {
		volume = 0.2,
		pitch = 1,
		spread = 0.12,
		gap = 0.04,
		fallback = { "collide.wav", 0.4, 0.9 }
	},
	Impact = {
		volume = 0.3,
		pitch = 1,
		spread = 0.1,
		gap = 0.08,
		fallback = { "collide.wav", 0.5, 0.8 }
	},
	Hurt = {
		volume = 0.27,
		pitch = 1,
		spread = 0.1,
		gap = 0.12,
		fallback = { "hit.wav", 0.55, 0.75 }
	},
	Downed = {
		volume = 0.3,
		pitch = 1,
		spread = 0,
		gap = 0.3,
		fallback = { "uuhhh.mp3", 0.6, 1 }
	},
	Break = {
		volume = 0.2,
		pitch = 1,
		spread = 0.1,
		gap = 0.1,
		fallback = { "collide.wav", 0.5, 1.4 }
	},
	Place = {
		volume = 0.23,
		pitch = 1,
		spread = 0.05,
		gap = 0.05,
		fallback = { "action_jump_land.mp3", 0.7, 0.7 }
	},
	PlaceMetal = {
		volume = 0.23,
		pitch = 1,
		spread = 0.05,
		gap = 0.05,
		fallback = { "metal.ogg", 0.5, 1 }
	},
	Throw = { volume = 0.17, pitch = 1, spread = 0.1, gap = 0.05 },
	Shockwave = {
		volume = 0.27,
		pitch = 1,
		spread = 0.06,
		gap = 0.08,
		fallback = { "collide.wav", 0.5, 0.8 }
	},
	Molotov = { volume = 0.23, pitch = 1, spread = 0.06, gap = 0.08 },
	Ping = { volume = 0.2, pitch = 1, spread = 0, gap = 0.2 },
	Buff = { volume = 0.22, pitch = 1, spread = 0, gap = 0.2 },
	BunkerLand = {
		volume = 0.37,
		pitch = 1,
		spread = 0.04,
		gap = 0.2,
		fallback = { "collide.wav", 0.6, 0.45 }
	},
	DroneUp = { volume = 0.18, pitch = 1, spread = 0.06, gap = 0.15 },
	ZombieGroan = { volume = 0.15, pitch = 1, spread = 0.15, gap = 0.6 },
	ZombieDeath1 = { volume = 0.1125, pitch = 1, spread = 0, gap = 0.1 },
	ZombieDeath2 = { volume = 0.1125, pitch = 1, spread = 0, gap = 0.1 },
	ZombieDeath3 = { volume = 0.1125, pitch = 1, spread = 0, gap = 0.1 },
	ZombieDeath4 = { volume = 0.1125, pitch = 1, spread = 0, gap = 0.1 },
	ComboTier = {
		volume = 0.22,
		pitch = 1,
		spread = 0,
		gap = 0.2,
		fallback = { "electronicpingshort.wav", 0.35, 1.4 }
	},
	MultiKill = {
		volume = 0.3,
		pitch = 1,
		spread = 0.04,
		gap = 0.5,
		fallback = { "collide.wav", 0.55, 0.5 }
	},
	PierceDing = {
		volume = 0.16,
		pitch = 1,
		spread = 0,
		gap = 0.03,
		fallback = { "electronicpingshort.wav", 0.22, 2 }
	},
	Disintegrate = { volume = 0.14, pitch = 1, spread = 0.1, gap = 0.06 },
	MetalClang = {
		volume = 0.16,
		pitch = 1,
		spread = 0.12,
		gap = 0.12,
		fallback = { "metal.ogg", 0.3, 1.4 }
	},
	TeslaZap = {
		volume = 0.15,
		pitch = 1,
		spread = 0.12,
		gap = 0.1,
		steady = true,
		fallback = { "electronicpingshort.wav", 0.15, 2.2 }
	},
	Overclock = {
		volume = 1,
		pitch = 1,
		spread = 0,
		gap = 0.3,
		fallback = { "electronicpingshort.wav", 0.4, 1 }
	},
	MedBeam = {
		volume = 0.13,
		pitch = 1,
		spread = 0.06,
		gap = 0.25,
		steady = true,
		fallback = { "electronicpingshort.wav", 0.15, 1.7 }
	},
	Defib = {
		volume = 0.23,
		pitch = 1,
		spread = 0,
		gap = 0.2,
		fallback = { "collide.wav", 0.5, 1.3 }
	},
	FrostBurst = {
		volume = 0.15,
		pitch = 1,
		spread = 0.06,
		gap = 0.08,
		fallback = { "collide.wav", 0.45, 1.5 }
	},
	AbsoluteZero = {
		volume = 0.18,
		pitch = 1,
		spread = 0,
		gap = 0.3,
		fallback = { "collide.wav", 0.55, 1.25 }
	},
	CryoHiss = {
		volume = 0.05,
		pitch = 1,
		spread = 0.08,
		gap = 0.3,
		steady = true
	},
	IceShatter = {
		volume = 0.13,
		pitch = 1,
		spread = 0.06,
		gap = 0.06,
		steady = true,
		fallback = { "collide.wav", 0.35, 1.9 }
	},
	LockOn = {
		volume = 0.12,
		pitch = 1,
		spread = 0,
		gap = 0.15,
		fallback = { "electronicpingshort.wav", 0.3, 1.6 }
	},
	RailShot = {
		volume = 0.4,
		pitch = 1,
		spread = 0.04,
		gap = 0.1,
		fallback = { "snap.mp3", 0.7, 0.6 }
	},
	CardLegendary = {
		volume = 0.22,
		pitch = 1,
		spread = 0,
		gap = 0.5,
		fallback = { "electronicpingshort.wav", 0.4, 1.2 }
	},
	ThunderStrike = {
		volume = 0.3,
		pitch = 1,
		spread = 0.05,
		gap = 0.06,
		fallback = { "collide.wav", 0.5, 1.6 }
	},
	BlackHole = {
		volume = 0.25,
		pitch = 1,
		spread = 0,
		gap = 0.5,
		fallback = { "collide.wav", 0.4, 0.5 }
	},
	VoidBurst = {
		volume = 0.34,
		pitch = 1,
		spread = 0.04,
		gap = 0.2,
		fallback = { "collide.wav", 0.5, 0.7 }
	},
	MeteorFall = {
		volume = 0.26,
		pitch = 1,
		spread = 0.04,
		gap = 0.3,
		fallback = { "collide.wav", 0.4, 0.6 }
	},
	TimeWarpStart = {
		volume = 0.22,
		pitch = 1,
		spread = 0,
		gap = 1,
		fallback = { "electronicpingshort.wav", 0.3, 0.5 }
	},
	TimeWarpEnd = {
		volume = 0.2,
		pitch = 1,
		spread = 0,
		gap = 1,
		fallback = { "electronicpingshort.wav", 0.25, 0.7 }
	},
	PinballBounce = {
		volume = 0.15,
		pitch = 1,
		spread = 0,
		gap = 0.06,
		steady = true,
		fallback = { "electronicpingshort.wav", 0.25, 1.8 }
	},
	FireStep = {
		volume = 0.1,
		pitch = 1,
		spread = 0.08,
		gap = 0.15,
		steady = true,
		fallback = { "collide.wav", 0.15, 1.4 }
	},
	ChainBlast = {
		volume = 0.2,
		pitch = 1,
		spread = 0.04,
		gap = 0.04,
		steady = true,
		fallback = { "collide.wav", 0.35, 1.2 }
	},
	AirSupportFly = {
		volume = 0.22,
		pitch = 1,
		spread = 0,
		gap = 1,
		fallback = { "collide.wav", 0.3, 0.4 }
	},
	BossPopChain = {
		volume = 0.22,
		pitch = 1,
		spread = 0.04,
		gap = 0.02,
		fallback = { "collide.wav", 0.4, 0.9 }
	},
	BossBomberPass = {
		volume = 0.4,
		pitch = 1,
		spread = 0,
		gap = 2,
		fallback = { "collide.wav", 0.4, 0.5 }
	},
	CardDeal = {
		volume = 0.12,
		pitch = 1,
		spread = 0,
		gap = 0.04,
		steady = true,
		fallback = { "button.wav", 0.2, 1.4 }
	},
	CardFlip = {
		volume = 0.12,
		pitch = 1,
		spread = 0,
		gap = 0.04,
		steady = true,
		fallback = { "button.wav", 0.2, 1.6 }
	},
	CardShineRare = {
		volume = 0.12,
		pitch = 1,
		spread = 0,
		gap = 0.2,
		fallback = { "electronicpingshort.wav", 0.2, 1.3 }
	},
	CardShineEpic = {
		volume = 0.14,
		pitch = 1,
		spread = 0,
		gap = 0.2,
		fallback = { "electronicpingshort.wav", 0.22, 1.1 }
	},
	CardHover = {
		volume = 0.06,
		pitch = 1,
		spread = 0,
		gap = 0.05,
		steady = true,
		category = "ui",
		fallback = { "button.wav", 0.12, 1.8 }
	},
	CardPick = {
		volume = 0.16,
		pitch = 1,
		spread = 0,
		gap = 0.2,
		fallback = { "electronicpingshort.wav", 0.25, 1.2 }
	},
	CardLevelUp = {
		volume = 0.15,
		pitch = 1,
		spread = 0,
		gap = 0.2,
		fallback = { "electronicpingshort.wav", 0.25, 1.5 }
	},
	MasteryIgnite = {
		volume = 0.14,
		pitch = 1,
		spread = 0,
		gap = 0.05,
		category = "ui",
		fallback = { "electronicpingshort.wav", 0.2, 1.3 }
	},
	MasteryKeystone = {
		volume = 0.26,
		pitch = 1,
		spread = 0,
		gap = 0.5,
		category = "ui",
		fallback = { "electronicpingshort.wav", 0.3, 0.9 }
	},
	MasteryReset = {
		volume = 0.16,
		pitch = 1,
		spread = 0,
		gap = 0.3,
		category = "ui",
		fallback = { "electronicpingshort.wav", 0.22, 0.8 }
	},
	CardSlot = {
		volume = 0.12,
		pitch = 1,
		spread = 0,
		gap = 0.08,
		fallback = { "button.wav", 0.2, 1.2 }
	},
	CardTick = {
		volume = 0.1,
		pitch = 1,
		spread = 0,
		gap = 0.5,
		fallback = { "button.wav", 0.18, 1 }
	},
	TeamLegendary = {
		volume = 0.14,
		pitch = 1,
		spread = 0,
		gap = 0.5,
		fallback = { "electronicpingshort.wav", 0.22, 1 }
	},
	CardLegendaryCharge = {
		volume = 0.15,
		pitch = 1,
		spread = 0,
		gap = 0.5,
		fallback = { "electronicpingshort.wav", 0.2, 0.8 }
	},
	CardCombo = {
		volume = 0.18,
		pitch = 1,
		spread = 0,
		gap = 0.5,
		fallback = { "electronicpingshort.wav", 0.3, 1.3 }
	},
	CardComboClash = {
		volume = 0.16,
		pitch = 1,
		spread = 0,
		gap = 0.3,
		fallback = { "collide.wav", 0.3, 1.2 }
	},
	FlaskShatter = {
		volume = 0.23,
		pitch = 1,
		spread = 0.06,
		gap = 0.08,
		fallback = { "collide.wav", 0.45, 1.6 }
	},
	GasCloud = {
		volume = 0.1,
		pitch = 1,
		spread = 0.06,
		gap = 0.2,
		steady = true
	},
	GasPuff = {
		volume = 0.08,
		pitch = 1,
		spread = 0.08,
		gap = 0.25,
		steady = true
	},
	GasPop = {
		volume = 0.16,
		pitch = 1,
		spread = 0.04,
		gap = 0.05,
		steady = true,
		fallback = { "collide.wav", 0.3, 1.8 }
	},
	LevelUp = {
		volume = 0.22,
		pitch = 1,
		spread = 0,
		gap = 0.3,
		fallback = { "electronicpingshort.wav", 0.4, 1.3 }
	},
	RewardPop = {
		volume = 0.2,
		pitch = 1,
		spread = 0,
		gap = 0.04,
		fallback = { "electronicpingshort.wav", 0.4, 1.5 }
	},
	Dash = {
		volume = 0.35,
		pitch = 1,
		spread = 0.08,
		gap = 0.1,
		fallback = { "action_jump.mp3", 0.45, 1.3 }
	},
	JetJump = {
		volume = 0.26,
		pitch = 1,
		spread = 0.06,
		gap = 0.1,
		fallback = { "collide.wav", 0.4, 1.6 }
	},
	RocketLaunch = {
		volume = 0.13,
		pitch = 1,
		spread = 0.12,
		gap = 0.04,
		fallback = { "collide.wav", 0.2, 2 }
	},
	MechStep = {
		volume = 0.24,
		pitch = 1,
		spread = 0.08,
		gap = 0.12,
		fallback = { "action_jump_land.mp3", 0.6, 0.5 }
	},
	MechAlarm = {
		volume = 0.2,
		pitch = 1,
		spread = 0,
		gap = 0.08,
		fallback = { "electronicpingshort.wav", 0.4, 1.6 }
	},
	MechPowerUp = { volume = 0.28, pitch = 1, spread = 0, gap = 0.5 },
	RaiseDead = {
		volume = 0.3,
		pitch = 1,
		spread = 0.04,
		gap = 0.15,
		fallback = { "HalloweenGhost.wav", 0.5, 1.4 }
	},
	Abomination = {
		volume = 0.34,
		pitch = 1,
		spread = 0.04,
		gap = 0.2,
		fallback = { "action_jump_land.mp3", 0.6, 0.6 }
	},
	AbomSmash = {
		volume = 0.26,
		pitch = 1,
		spread = 0.08,
		gap = 0.1,
		fallback = { "action_jump_land.mp3", 0.5, 0.7 }
	},
	DeathMarch = {
		volume = 0.32,
		pitch = 1,
		spread = 0,
		gap = 0.2,
		fallback = { "HalloweenGhost.wav", 0.6, 1.1 }
	},
	WraithBurst = {
		volume = 0.2,
		pitch = 1,
		spread = 0.06,
		gap = 0.03,
		fallback = { "collide.wav", 0.4, 1.4 }
	},
	WaveStart = {
		volume = 0.27,
		pitch = 1,
		spread = 0,
		gap = 0.5,
		fallback = { "electronicpingshort.wav", 0.5, 0.6 }
	},
	WaveClear = {
		volume = 0.27,
		pitch = 1,
		spread = 0,
		gap = 0.5,
		fallback = { "victory.wav", 0.45, 1 }
	},
	Boss = {
		volume = 0.37,
		pitch = 1,
		spread = 0,
		gap = 1,
		fallback = { "HalloweenGhost.wav", 0.6, 0.8 }
	},
	Buy = {
		volume = 0.2,
		pitch = 1,
		spread = 0,
		gap = 0.05,
		fallback = { "electronicpingshort.wav", 0.5, 1.2 }
	},
	Purchase = {
		volume = 0.22,
		pitch = 1,
		spread = 0,
		gap = 0.5,
		fallback = { "electronicpingshort.wav", 0.5, 1.2 }
	},
	Denied = {
		volume = 0.17,
		pitch = 1,
		spread = 0,
		gap = 0.15,
		fallback = { "button.wav", 0.4, 0.6 }
	},
	ResultOpen = {
		volume = 0.24,
		pitch = 1,
		spread = 0,
		gap = 0.5,
		borrow = { "WaveClear", 1, 0.24 }
	},
	ResultBest = {
		volume = 0.16,
		pitch = 1,
		spread = 0,
		gap = 1,
		borrow = { "LevelUp", 1.05, 0.16 }
	},
	ResultFirework = {
		volume = 0.07,
		pitch = 1,
		spread = 0.1,
		gap = 0.15,
		borrow = { "SmallExplosion", 1.6, 0.07 }
	},
	ResultPop = {
		volume = 0.1,
		pitch = 1,
		spread = 0,
		gap = 0.05,
		category = "ui",
		borrow = { "UIToggle", 1, 0.1 }
	},
	StandAlarm = {
		volume = 0.17,
		pitch = 1,
		spread = 0,
		gap = 1,
		borrow = { "MechAlarm", 0.7, 0.17 }
	},
	StandTick = {
		volume = 0.16,
		pitch = 1,
		spread = 0,
		gap = 0.3,
		borrow = { "UIToggle", 0.75, 0.16 }
	},
	UIClick = {
		volume = 0.17,
		pitch = 1,
		spread = 0.04,
		gap = 0.04,
		category = "ui",
		fallback = { "button.wav", 0.35, 1.4 }
	},
	UIOpen = {
		volume = 0.13,
		pitch = 1,
		spread = 0,
		gap = 0.1,
		category = "ui",
		fallback = { "electronicpingshort.wav", 0.22, 1.6 }
	},
	UIToggle = {
		volume = 0.15,
		pitch = 1,
		spread = 0.03,
		gap = 0.04,
		category = "ui",
		fallback = { "clickfast.wav", 0.35, 1.1 }
	}
}

local v3 = SoundSprite.sfx ~= nil

local function markFresh(p: string?) -- 5 equivalent calls inferred from this helper
	local v4 = p and v2[p]

	if v4 then
		v4.fresh = true
	end
end

local Sounds = {}

local v4 = {}

local v5 = {}
local v6 = {}
local v7 = nil

for _, v8 in {
	"LowThump",
	"ShotgunPump",
	"RifleBolt",
	"Equip1",
	"Equip2",
	"Equip3",
	"Equip4",
	"KrakenDeathBoom"
} do
	markFresh(v8) -- inferred equivalent call
end

for _, item in Guns.list do
	if type(item.sound) == "string" then
		markFresh(item.sound) -- inferred equivalent call
	end

	for _, v8 in item.feel or {} do
		local sound = v8.sound

		if not sound then
			continue
		end

		markFresh(sound.shot) -- inferred equivalent call
		markFresh(sound.low) -- inferred equivalent call
		markFresh(sound.mech) -- inferred equivalent call
	end
end

local RunService = game:GetService("RunService")
local isStudio = RunService:IsStudio()
local v8 = false
local v9 = -1e999
local v10 = -1e999
local v11 = {}
local function auditCount(p: string, p2: number)
	local now = os.clock()

	if now - v9 > 0.5 then
		v9 = now
		v8 = workspace:GetAttribute("SoundAudit") == true
	end

	if not v8 then
		return
	end

	local v12 = v11[p]

	if not v12 then
		v12 = { 0, 0, 0, 0, 0 }
		v11[p] = v12
	end

	v12[p2] += 1

	if now - v10 > 1 then
		v10 = now

		for k, list in v11 do
			SoundService:SetAttribute("Audit_" .. k, table.concat(list, ","))
		end
	end
end
local v12 = { master = 1, effects = 1, ui = 1, music = 1 }

function Sounds.setVolume(p: string, value: number)
	if v12[p] then
		v12[p] = math.clamp(value, 0, 1)
	end
end

function Sounds.volumeOf(p: string)
	return v12.master * (v12[p] or 1)
end

local function regionOf(p: string)
	for _, v13 in v do
		local selected = v13.ok and v13.sprite.sounds[p]

		if selected then
			return v13.sprite.sfx, selected
		end
	end

	local v13 = v3 and SoundSprite.sounds[p]

	if v13 then
		return SoundSprite.sfx, v13
	end

	return nil, nil
end

local function getVoices(name: string)
	local v13 = v4[name]

	if v13 ~= nil then
		return v13 or nil
	end

	local v14 = v2[name]

	if not v14 then
		v4[name] = false
		return nil
	end

	local soundId, v15 = regionOf(name)
	local v16 = v14.volume
	local pitch = v14.pitch
	local v17 = v14.fallback

	if not v15 and v14.borrow then
		local v18 = v2[v14.borrow[1]]
		soundId, v15 = regionOf(v14.borrow[1])
		v16 = v14.borrow[3]
		pitch = v14.borrow[2]

		if not v15 and v18 and v18.borrow and v2[v18.borrow[1]] then
			soundId, v15 = regionOf(v18.borrow[1])
			v16 = v16 / v18.volume * v18.borrow[3]
			pitch *= v18.borrow[2]
		end

		if not v17 and v18 and v18.fallback then
			local v19 = v16 / v18.volume
			v17 = { v18.fallback[1], v18.fallback[2] * v19, v18.fallback[3] * pitch }
		end
	end

	if not (v15 or v17) then
		v4[name] = false
		return nil
	end

	if not v15 then
		soundId = "rbxasset://sounds/" .. v17[1]
	end

	local region

	if v15 then
		region = NumberRange.new(v15.start, v15.start + v15.length)
	end

	local v18 = {
		name = name,
		list = {},
		soundId = soundId,
		region = region,
		next = 1,
		lastPlayed = -1e999,
		start = not v15 and 0 or v15.start,
		length = 0,
		live = 0,
		volume = 0,
		pitch = 0
	}
	local length

	if v15 then
		length = v15.length
	end

	v18.length = length
	v18.live = {}
	local v19

	if v15 then
		v19 = v16 * (v15.gain or 1)
	else
		v19 = v17[2]
	end

	v18.volume = v19 * (v14.steady and 1 or 1.25)

	if not v15 then
		pitch = v17[3]
	end

	v18.pitch = pitch

	v4[name] = v18
	return v18
end

local function newSound(data, SoundService2) -- 2 equivalent calls inferred from this helper
	local sound = Instance.new("Sound")
	sound.Name = data.name
	sound.SoundId = data.soundId

	if data.region then
		sound.PlaybackRegionsEnabled = true
		sound.PlaybackRegion = data.region
	end

	sound.Parent = SoundService2
	return sound
end

local function voiceOf(voices)
	local list = voices.list

	for _, item in list do
		if not item.IsPlaying then
			return item
		end
	end

	if #list < 4 then
		local sound = newSound(voices, SoundService) -- inferred equivalent call
		table.insert(list, sound)
		return sound
	else
		local item = list[voices.next]
		voices.next = voices.next % #list + 1
		return item
	end
end

task.spawn(function()
	while true do
		task.wait(2)
		local now = os.clock()

		for _, v13 in v4 do
			local list = v13 and v13.list

			if not (list and #list ~= 0) then
				continue
			end

			local v14 = now - v13.lastPlayed
			local v15 = v14 >= 45 and 0 or v14 >= 8 and 1 or #list

			for i = #list, v15 + 1, -1 do
				if not list[i].IsPlaying then
					table.remove(list, i):Destroy()
				end
			end

			v13.next = 1
		end
	end
end)

local function dropSprite()
	if not v3 then
		return
	end

	v3 = false

	for _, v13 in v4 do
		if not v13 then
			continue
		end

		for _, item in v13.list do
			item:Destroy()
		end

		for _, v14 in v13.live do
			v14:Destroy()
		end
	end

	table.clear(v4)
	table.clear(v5)

	for _, v13 in v6 do
		v13.sound:Destroy()
	end

	table.clear(v6)

	if v7 then
		v7:Destroy()
		v7 = nil
	end

	warn("[Sounds] sound sprite failed to load, using fallback sounds")
end

local function probeSprite(sfx: string, name: string, fn) -- 2 equivalent calls inferred from this helper
	task.spawn(function()
		local sound = Instance.new("Sound")
		sound.Name = name
		sound.SoundId = sfx
		sound.Parent = SoundService
		local v13 = false
		pcall(ContentProvider.PreloadAsync, ContentProvider, { sound }, function(_, p)
			v13 = p == Enum.AssetFetchStatus.Success
		end)
		local v14 = os.clock() + 15

		while v13 and not sound.IsLoaded and os.clock() < v14 do
			task.wait(0.25)
		end

		if v13 and sound.IsLoaded and sound.TimeLength > 0 then
			fn(sound)
		else
			sound:Destroy()
			fn(nil)
		end
	end)
end

if v3 then
	local sfx = SoundSprite.sfx
	local function fn(instance)
		if instance and v3 then
			v7 = instance
			return
		end

		if instance then
			instance:Destroy()
		end

		dropSprite()
	end

	probeSprite(sfx, "SpriteKeeper", fn) -- inferred equivalent call
end

for k, v13 in v do
	local sfx = v13.sprite.sfx
	local name = "SpriteKeeper" .. k + 1
	local function fn(keeper)
		if not keeper then
			warn(`[Sounds] {v13.name} failed to load, its sounds keep the old ones`)
			return
		end

		v13.keeper = keeper
		v13.ok = true
		local sounds = v13.sprite.sounds

		for k2, v14 in v4 do
			local v15 = v2[k2]
			local v16 = v15 and v15.borrow and sounds[v15.borrow[1]]

			if not (sounds[k2] or v16) then
				continue
			end

			if v14 then
				for _, item in v14.list do
					item:Destroy()
				end
			end

			v4[k2] = nil
		end
	end

	probeSprite(sfx, name, fn) -- inferred equivalent call
end

function Sounds.preload()
	local keepers = { v7 }

	for _, v13 in v do
		table.insert(keepers, v13.keeper)
	end

	for _, v13 in keepers do
		task.spawn(function()
			pcall(ContentProvider.PreloadAsync, ContentProvider, { v13 })
		end)
	end
end

function Sounds.has(p: string): boolean
	local _, v13 = regionOf(p)
	return v13 ~= nil and v2[p] ~= nil
end

function Sounds.length(p: string)
	local _, v13 = regionOf(p)
	return v13 and v13.length
end

function Sounds.baseVolume(p: string)
	local v13 = v2[p]
	return v13 and v13.volume
end

function Sounds.loop(p, name: string, p2: number): boolean
	local v13 = v2[name]
	local soundId, v14 = regionOf(name)

	if not (v13 and v14) then
		return false
	end

	local v15 = v6[p]

	if not v15 or v15.name ~= name then
		if v15 then
			v15.sound:Destroy()
		end

		local sound = Instance.new("Sound")
		sound.Name = "Loop_" .. name
		sound.SoundId = soundId
		sound.PlaybackRegionsEnabled = true
		sound.PlaybackRegion = NumberRange.new(v14.start, v14.start + v14.length)
		sound.LoopRegion = sound.PlaybackRegion
		sound.Looped = true
		sound.PlaybackSpeed = v13.pitch
		sound.Parent = SoundService
		v15 = {
			sound = sound,
			name = name,
			start = v14.start,
			gain = v13.volume * (v14.gain or 1) * (v13.steady and 1 or 1.25)
		}

		v6[p] = v15
	end

	if v15.tween then
		v15.tween:Cancel()
		v15.tween = nil
	end

	local sound = v15.sound
	sound.Volume = v15.gain * p2 * v12.master * v12[v13.category or "effects"]

	if not sound.IsPlaying then
		sound.TimePosition = v15.start
		sound:Play()
	end

	return true
end

function Sounds.stopLoop(p, duration: number)
	local v13 = v6[p]

	if not v13 or v13.tween or not v13.sound.IsPlaying then
		return
	end

	local tween = TweenService:Create(v13.sound, TweenInfo.new(duration), { Volume = 0 })
	v13.tween = tween
	tween.Completed:Connect(function()
		if v13.tween == tween then
			v13.tween = nil
			v13.sound:Stop()
		end
	end)
	tween:Play()
end

local function dropFresh(list, instance)
	local index = table.find(list, instance)

	if index then
		table.remove(list, index)
	end

	local index2 = table.find(v5, instance)

	if index2 then
		table.remove(v5, index2)
	end

	instance:Destroy()
end

local function playFresh(voices, volume: number, playbackSpeed: number)
	local live = voices.live

	if #live >= 8 then
		dropFresh(live, live[1])
	end

	if #v5 >= 24 then
		local v13 = v5[1]
		local v14 = v4[v13.Name]
		dropFresh(not v14 and {} or v14.live, v13)
	end

	local sound = newSound(voices) -- inferred equivalent call
	sound.Volume = volume
	sound.PlaybackSpeed = playbackSpeed
	sound.Parent = SoundService
	sound.TimePosition = voices.start
	sound:Play()
	table.insert(live, sound)
	table.insert(v5, sound)
	local function finish()
		if table.find(live, sound) then
			dropFresh(live, sound)
		end
	end
	sound.Ended:Once(finish)
	task.delay(not voices.length and 3 or voices.length / playbackSpeed + 0.25, finish)
end

function Sounds.play(name: string, value: number?, value2: number?, value3: number?)
	local v13 = v2[name]
	local v14 = v12.master * v12[v13 and v13.category or "effects"]

	if not v13 or value and value <= 0.02 or v14 <= 0.01 then
		return
	end

	local voices = getVoices(name)

	if not voices then
		return
	end

	local now = os.clock()

	if isStudio then
		auditCount(name, 1)
	end

	if now - voices.lastPlayed < v13.gap then
		if isStudio then
			auditCount(name, 2)
		end
	else
		voices.lastPlayed = now
		local volume = voices.volume * (value or 1) * v14
		local playbackSpeed = voices.pitch * (value2 or 1) * (1 + (math.random() * 2 - 1) * v13.spread)

		if v13.fresh then
			if isStudio then
				auditCount(name, 3)
			end

			playFresh(voices, volume, playbackSpeed)
		else
			local v15 = voiceOf(voices)

			if isStudio then
				auditCount(name, 3)

				if v15.IsPlaying then
					auditCount(name, 4)
				end

				if v15:GetAttribute("Played") then
					auditCount(name, 5)
				end

				v15:SetAttribute("Played", true)
			end

			v15.Volume = volume
			v15.PlaybackSpeed = playbackSpeed
			v15.TimePosition = voices.start + math.max(0, value3 or 0)
			v15:Play()
		end
	end
end

return Sounds