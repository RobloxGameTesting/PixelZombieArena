local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Fx = require(script.Parent.Parent.Fx)
local LowEnd = require(script.Parent.Parent.LowEnd)

local Glow = {}
Glow.live = true
local isStudio = RunService:IsStudio()

Glow.KINDS = {
	bullet = {
		alpha = 0.7,
		priority = 1,
		thick = 2.35,
		long = 1.25,
		pad = 6
	},
	bulletAlly = {
		alpha = 0.78,
		priority = 2,
		thick = 2.35,
		long = 1.25,
		pad = 6
	},
	bulletMachine = {
		alpha = 0.84,
		priority = 3,
		thick = 2.2,
		long = 1.1,
		pad = 4
	},
	shard = {
		alpha = 0.88,
		priority = 1,
		thick = 1.4,
		long = 1,
		pad = 2
	},
	shardAlly = {
		alpha = 0.92,
		priority = 2,
		thick = 1.4,
		long = 1,
		pad = 2
	},
	orb = { alpha = 0.68, priority = 1, round = 2.2 },
	orbAlly = { alpha = 0.76, priority = 2, round = 2.2 },
	flash = {
		alpha = 0.55,
		priority = 1,
		size = { s = 16, m = 22, l = 30, xl = 38 }
	},
	flashAlly = {
		alpha = 0.66,
		priority = 2,
		size = { s = 14, m = 18, l = 24, xl = 30 }
	},
	flashMachine = {
		alpha = 0.82,
		priority = 3,
		size = { s = 12, m = 16, l = 20, xl = 24 }
	},
	spark = { alpha = 0.6, priority = 1, size = 14 },
	blast = { alpha = 0.3, priority = 1, spread = 2, life = 0.4 },
	shock = { alpha = 0.6, priority = 1, spread = 1.2, life = 0.3 },
	bolt = { alpha = 0.45, priority = 1, spread = 1.4, life = 0.25 },
	arc = { alpha = 0.62, priority = 2, spread = 1.5, life = 0.15 },
	fire = { alpha = 0.55, priority = 2, spread = 1.5 },
	sparkle = { alpha = 0.55, priority = 1, spread = 1.6, life = 0.3 },
	kanji = { alpha = 0.5, priority = 1, spread = 1, life = 0.6 },
	void = { alpha = 0.5, priority = 1, spread = 1.3 },
	beam = { alpha = 0.45, priority = 1, thick = 3.5 },
	orbLight = { alpha = 0.55, priority = 2, size = 20 },
	lantern = { alpha = 0.5, priority = 2 },
	lanternGlass = { alpha = 0.62, priority = 2, front = true },
	poisoned = { alpha = 0.6, priority = 3 },
	flameJet = { alpha = 0.62, priority = 2, max = 6 },
	laserHit = { alpha = 0.5, priority = 2, max = 6 },
	pulse = { alpha = 0.45, priority = 1 },
	towerReward = { alpha = 0.42, priority = 1 },
	gas = { alpha = 0.55, priority = 2, spread = 1.4, life = 0.35 },
	firePool = { alpha = 0.42, priority = 2 },
	frostField = { alpha = 0.68, priority = 2 },
	ghoulEyes = { alpha = 0.5, priority = 2 },
	minion = { alpha = 0.62, priority = 2 },
	burn = { alpha = 0.55, priority = 2 },
	campLight = { alpha = 0.66, priority = 1 },
	campFire = { alpha = 0.58, priority = 1 },
	campWindow = { alpha = 0.72, priority = 1, front = true },
	pickup = { alpha = 0.5, priority = 1, size = 34 },
	roofLamp = { alpha = 0.78, priority = 1 },
	roofNeon = { alpha = 0.62, priority = 1 },
	roofCar = { alpha = 0.58, priority = 2 },
	roofBeacon = { alpha = 0.62, priority = 3 },
	subwayNeon = { alpha = 0.6, priority = 2 },
	subwayAlert = { alpha = 0.45, priority = 1 },
	labNeon = { alpha = 0.6, priority = 2 },
	labGate = { alpha = 0.45, priority = 1 },
	labBoss = { alpha = 0.6, priority = 1 },
	wear = { alpha = 0.55, priority = 3 },
	pet = { alpha = 0.58, priority = 3 },
	brawlerFist = { alpha = 0.5, priority = 1, spread = 1.25, life = 0.3 },
	brawlerTrail = { alpha = 0.72, priority = 1, spread = 0.85 },
	brawlerCharge = { alpha = 0.55, priority = 1, spread = 0.55, life = 0.3 },
	brawlerHit = { alpha = 0.45, priority = 1, spread = 1.8, life = 0.3 },
	brawlerRing = { alpha = 0.68, priority = 1, spread = 0.85, life = 0.3 },
	mechShot = { alpha = 0.6, priority = 2, spread = 1.3 },
	mechLink = { alpha = 0.68, priority = 2, thick = 3 },
	mechThrust = { alpha = 0.62, priority = 3 },
	laserLens = { alpha = 0.55, priority = 2, max = 6 },
	laserBeam = { alpha = 0.62, priority = 2, max = 6, thick = 3 },
	handBeam = { alpha = 0.5, priority = 1, max = 4 },
	handTail = { alpha = 0.74, priority = 2, max = 4 },
	handMark = { alpha = 0.6, priority = 2, max = 16 },
	handMuzzle = { alpha = 0.5, priority = 1, max = 4 },
	frostBody = { alpha = 0.5, priority = 1 },
	petFrost = { alpha = 0.62, priority = 2, spread = 1 },
	petBreath = { alpha = 0.8, priority = 2, spread = 0.75 },
	frostShard = { alpha = 0.66, priority = 2, max = 24 }
}

local color = Color3.fromRGB(255, 150, 60)
local color2 = Color3.fromRGB(150, 220, 255)
local color3 = Color3.fromRGB(176, 96, 255)
local color4 = Color3.fromRGB(255, 90, 220)
local color5 = Color3.fromRGB(170, 215, 255)
local color6 = Color3.fromRGB(255, 206, 80)
local color7 = Color3.fromRGB(255, 60, 50)
local color8 = Color3.fromRGB(255, 120, 60)
local color9 = Color3.fromRGB(255, 110, 210)
local color10 = Color3.fromRGB(190, 110, 255)
Glow.SPRITES = {
	fx_boom_s = { kind = "blast", color = color },
	fx_boom_m = { kind = "blast", color = color },
	fx_boom_l = { kind = "blast", color = color },
	fx_boom_slug_s = { kind = "blast", color = color },
	fx_boom_slug_l = { kind = "blast", color = color },
	fx_burst_chain = { kind = "blast", color = color },
	fx_boss_boom = { kind = "blast", color = color },
	fx_gas_burst = { kind = "blast", color = color },
	fx_meteor_impact = { kind = "blast", color = Color3.fromRGB(255, 120, 50) },
	fx_boom_frost = { kind = "blast", color = color2 },
	fx_boom_soul = { kind = "blast", color = color3 },
	fx_boom_plasma = { kind = "blast", color = color4 },
	fx_void_burst = { kind = "blast", color = Color3.fromRGB(150, 80, 255) },
	fx_implosion_burst = { kind = "blast", color = Color3.fromRGB(200, 90, 255) },
	fx_shock = { kind = "shock", color = Color3.fromRGB(255, 236, 170) },
	fx_bolt_sky = { kind = "bolt", color = color5 },
	fx_arc = { kind = "arc", color = Color3.fromRGB(140, 230, 255) },
	fx_fire = { kind = "fire", color = color },
	fx_fire_big = { kind = "fire", color = color },
	fx_fire_trail = { kind = "fire", color = color },
	fx_fire_hop = { kind = "fire", color = color },
	fx_meteor = { kind = "fire", color = Color3.fromRGB(255, 130, 60) },
	fx_blackhole = { kind = "void", color = Color3.fromRGB(140, 70, 255) },
	fx_gas_pop = { kind = "gas", color = Color3.fromRGB(160, 232, 80) },
	fx_poison_sparkle = { kind = "sparkle", color = Color3.fromRGB(150, 255, 110) },
	fx_kanji_zan = { kind = "kanji", color = Color3.fromRGB(255, 80, 100) },
	fx_kanji_senzan = { kind = "kanji", color = Color3.fromRGB(255, 120, 170) },
	fx_crit_star = { kind = "sparkle", color = Color3.fromRGB(255, 220, 90) },
	fx_overkill_hit = { kind = "sparkle", color = Color3.fromRGB(255, 140, 80) },
	fx_time_burst = { kind = "sparkle", color = color5 },
	fx_ricochet_spark = { kind = "sparkle", color = Color3.fromRGB(255, 226, 120) },
	fx_brawler_fist_jab = { kind = "brawlerFist", color = color6 },
	fx_brawler_fist_hook = { kind = "brawlerFist", color = color6 },
	fx_brawler_burst_jab = { kind = "brawlerFist", color = color6 },
	fx_brawler_burst_hook = { kind = "brawlerFist", color = color6 },
	fx_brawler_burst_tiger = { kind = "brawlerFist", color = color6 },
	fx_brawler_hook_arc = { kind = "brawlerFist", color = color6 },
	fx_brawler_tiger = { kind = "brawlerFist", color = color6 },
	fx_brawler_tiger_charge = { kind = "brawlerCharge", color = color6 },
	fx_brawler_jab_hit = { kind = "brawlerHit", color = color6 },
	fx_brawler_hook_hit = { kind = "brawlerHit", color = color6 },
	fx_brawler_tiger_hit = { kind = "brawlerHit", color = color6 },
	fx_brawler_spark_jab = { kind = "sparkle", color = color6 },
	fx_brawler_spark_hook = { kind = "sparkle", color = color6 },
	fx_brawler_spark_tiger = { kind = "sparkle", color = color6 },
	fx_brawler_tiger_ring = { kind = "brawlerRing", color = color6 },
	fx_brawler_kick_ring = { kind = "brawlerRing", color = color6 },
	fx_brawler_kick_trail = { kind = "brawlerTrail", color = color6 },
	fx_spark_zap = { kind = "arc", color = color7 },
	fx_spark_hit = { kind = "sparkle", color = color7 },
	fx_skymech_flash = { kind = "sparkle", color = color7 },
	fx_proj_skylaser = { kind = "mechShot", color = color7 },
	fx_laser_hit = { kind = "sparkle", color = color7 },
	fx_proj_minimissile = { kind = "mechShot", color = color8 },
	fx_minimissile_boom = { kind = "blast", color = color8 },
	fx_skymech_dive_trail = { kind = "fire", color = color8 },
	fx_skymech_crash = { kind = "blast", color = color8 },
	fx_serum_burst = { kind = "blast", color = color9 },
	fx_shrink_hit = { kind = "sparkle", color = color10 },
	fx_shrink_end = { kind = "sparkle", color = color10 },
	fx_watcher_orb = { kind = "mechShot", color = color7 },
	fx_watcher_pop = { kind = "blast", color = color7 },
	fx_orb_burst = { kind = "blast", color = color2 },
	fx_orb_hit = { kind = "sparkle", color = color2 },
	fx_glacier_break = { kind = "blast", color = color2 },
	fx_glacier_s_break = { kind = "blast", color = color2 },
	fx_glacier_spikes = { kind = "sparkle", color = color2 },
	fx_glacier_s_spikes = { kind = "sparkle", color = color2 },
	fx_glacier_ring = { kind = "shock", color = color2 }
}

local color11 = Color3.fromRGB(156, 212, 255)
local v = -1
local v2 = 160
local v3 = { 0, 80, 160 }

local v4 = { 1, 0.6, 0.35 }

for k, kind in {
	fx_pet_frost_bark = "shock",
	fx_pet_blizzard = "petFrost",
	fx_pet_frost_breath = "petBreath",
	fx_pet_snowball_splat = "blast",
	fx_pet_frost_hit = "sparkle"
} do
	for _, v5 in { "", "_gold", "_rainbow" } do
		Glow.SPRITES[k .. v5] = { kind = kind, color = color11 }
	end
end

local v5 = 0
local v6 = {}
local v7 = false
local v8 = -1e999
local v9 = {}

function Glow.enabled()
	if not isStudio then
		return Glow.live
	end

	local now = os.clock()

	if now - v8 > 0.25 then
		v8 = now
		local glowOff = Workspace:GetAttribute("GlowOff") == true

		if glowOff ~= v7 then
			v7 = glowOff

			for k in v9 do
				k.glow.ImageTransparency = glowOff and 1 or k.glowSpec.alpha
			end
		end
	end

	return not v7
end

if isStudio then
	Workspace:GetAttributeChangedSignal("GlowOff"):Connect(function()
		v8 = -1e999
		Glow.enabled()
	end)
end

function Glow.label(parent, value: number?)
	local glow = Instance.new("ImageLabel")
	glow.Name = "Glow"
	glow.BackgroundTransparency = 1
	glow.Image = Fx.GLOW
	glow.ImageTransparency = 1
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Size = UDim2.fromOffset(0, 0)
	glow.ZIndex = value or 0
	glow.Parent = parent
	return glow
end

function Glow:take(glowKind: string): boolean
	local glowSpec = Glow.KINDS[glowKind]

	if not (glowSpec and self.glow and Glow.enabled()) then
		Glow.off(self)
		return false
	end

	if v ~= LowEnd.version then
		v = LowEnd.version
		v2 = v3[LowEnd.tier()]

		if v2 == 0 then
			for k in v9 do
				Glow.off(k)
			end
		end
	end

	if not self.glowOn then
		if v5 >= v2 * v4[glowSpec.priority] or glowSpec.max and (v6[glowKind] or 0) >= glowSpec.max then
			return false
		end

		v5 += 1
		v6[glowKind] = (v6[glowKind] or 0) + 1
		self.glowOn = true
		self.glowKind = glowKind
	end

	self.glowSpec = glowSpec
	return true
end

function Glow:off()
	if self.glowOn then
		self.glowOn = false
		v5 -= 1
		local glowKind = self.glowKind

		if glowKind then
			self.glowKind = nil
			v6[glowKind] = math.max(0, (v6[glowKind] or 1) - 1)
		end
	end

	if self.glow and self.glow.ImageTransparency ~= 1 then
		self.glow.ImageTransparency = 1
	end
end

function Glow.round(p, p2: number, imageColor: Color3, value: number?, value2: number?)
	local glow = p.glow
	glow.Rotation = 0
	glow.Size = UDim2.fromOffset(p2, p2)
	glow.Position = UDim2.fromOffset(value or 0, value2 or 0)
	glow.ImageColor3 = imageColor
	glow.ImageTransparency = p.glowSpec.alpha
end

function Glow.attach(instance, p: string, p2: number, color12: Color3, p3: number?, p4: number?)
	local v10 = Glow.KINDS[p]
	local v11 = {
		glow = Glow.label(instance, v10 and v10.front and 2 or 0)
	}

	if not Glow.take(v11, p) then
		v11.glow:Destroy()
		return nil
	end

	Glow.round(v11, p2, color12, p3, p4)
	v9[v11] = true
	instance.Destroying:Connect(function()
		v9[v11] = nil
		Glow.off(v11)
	end)
	return v11.glow
end

function Glow:adopt(p: string): boolean
	local v10 = { glow = self }

	if not Glow.take(v10, p) then
		return false
	end

	self.Image = Fx.GLOW
	self.ImageTransparency = v10.glowSpec.alpha
	v9[v10] = true
	self.Destroying:Connect(function()
		v9[v10] = nil
		Glow.off(v10)
	end)
	return true
end

function Glow.count(p: string?)
	if p then
		return v6[p] or 0
	end

	return v5
end

function Glow.sweep()
	for k in v9 do
		if k.glow:IsDescendantOf(game) then
			continue
		end

		v9[k] = nil
		Glow.off(k)
	end
end

return Glow