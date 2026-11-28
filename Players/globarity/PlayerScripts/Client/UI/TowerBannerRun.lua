local Character = require(script.Parent.Parent.Pixel.Character)
local Create = require(script.Parent.Create)
local GuiShown = require(script.Parent.Parent.Util.GuiShown)
local Look = require(script.Parent.Parent.Look)
local LowEnd = require(script.Parent.Parent.LowEnd)
local PixelUi = require(script.Parent.PixelUi)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)

local ART_SCALE = PixelUi.ART_SCALE

local v = { "log", "gift", "candy", "ice" }

local v2 = { 14, 26 }
local v3 = { 1, 3 }
local v4 = { 4, 11 }

local color = Color3.fromRGB(40, 50, 96)

local color2 = Color3.fromRGB(240, 246, 255)
local v5 = { 22, 12, 0 }
local v6 = { 8, 18 }

local TowerBannerRun = {}
TowerBannerRun.__index = TowerBannerRun

local v7 = nil
local function sheet() -- 1 equivalent call inferred from this helper
	if not v7 then
		v7 = Sprites.shared()
	end

	return v7
end

local function materials()
	local result = {}

	if not PixelUi.on() then
		return result
	end

	for _, v8 in v do
		local formatted = `tower_{v8}`

		if not (PixelUi.sprite(`{formatted}_l`) and PixelUi.sprite(`{formatted}_m`)) then
			continue
		end

		if not (PixelUi.sprite(`{formatted}_r`) and PixelUi.sprite(`{formatted}_one`)) then
			continue
		end

		table.insert(result, formatted)
	end

	return result
end

function TowerBannerRun:new(width: number, height: number, p: number, zIndex: number, zIndex2: number)
	local kinds = materials()

	if #kinds == 0 then
		return nil
	end

	local object = setmetatable({}, TowerBannerRun)
	object.banner = self
	object.width = width
	object.height = height
	object.kinds = kinds
	object.random = Random.new()
	object.z = zIndex
	object.perArt = ART_SCALE
	object.charXDesign = math.max(430, p - 150)

	object.charHeight = math.min(44 * ART_SCALE, height * 0.7)
	object.time = 0
	object.lowWait = 0
	object.wx = 0
	object.phase = 0
	object.landedAt = -1
	object.airborne = false
	object.pose = { idle = 0, emote = {} }
	object.platforms = {}
	self.BackgroundColor3 = color

	object.cityLayer = Create("Frame", {
		Name = "City",
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		Parent = self
	})

	object.city = {}

	if PixelUi.sprite("tower_city") then
		for i = 1, 2 do
			local create = Create("ImageLabel", {
				BackgroundTransparency = 1,
				ImageTransparency = 0,
				ResampleMode = Enum.ResamplerMode.Pixelated,
				ZIndex = zIndex,
				Parent = object.cityLayer
			})

			PixelUi.paint(create, "tower_city")
			object.city[i] = create
		end
	end

	object.snowLayer = Create("Frame", {
		Name = "Snow",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		Parent = self
	})

	object.flakes = {}

	for _ = 1, LowEnd.pick(v5[1], v5[2], v5[3]) do
		local v8 = {
			x = object.random:NextNumber(),
			y = object.random:NextNumber(),
			size = object.random:NextNumber() < 0.3 and 2 or 1,
			fall = object.random:NextNumber(v6[1], v6[2]),
			sway = object.random:NextNumber(0, 6.283185307179586)
		}

		v8.frame = Create("Frame", {
			BackgroundColor3 = color2,
			BackgroundTransparency = v8.size == 1 and 0.2 or 0,
			BorderSizePixel = 0,
			ZIndex = zIndex,
			Parent = object.snowLayer
		})

		table.insert(object.flakes, v8)
	end

	object.world = Create("Frame", {
		Name = "Platforms",
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		Parent = self
	})

	object.stand = Create("Frame", {
		Name = "Runner",
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = zIndex2,
		Parent = self
	})

	if not object:makeCharacter(Look.get()) then
		object:destroy()
		return nil
	end

	object.stopLook = Look.onChanged(function(p2)
		object:makeCharacter(p2)
	end)

	self.Destroying:Connect(function()
		object:destroy()
	end)

	object:addPlatform(-45, 0, 4)
	object:fill()
	object:layoutAll()
	object:step(0)
	return object
end

function TowerBannerRun:makeCharacter(p): boolean
	if self.character then
		self.character:destroy()
		self.character = nil
	end

	local success, result = pcall(function()
		return Character.bind(sheet()).newUi(self.stand, p, self.charHeight, true) -- inferred equivalent call
	end)

	if not (success and result) then
		return false
	end

	result:setFacing(1)
	function result.onFit(perArt: number)
		if perArt > 0 and math.abs(perArt - self.perArt) > 1e-6 then
			self.perArt = perArt
			self:layoutAll()
		end
	end
	self.character = result

	if result.rootScale and result.rootScale.Scale > 0 then
		self.perArt = result.rootScale.Scale
	end

	return true
end

function TowerBannerRun:artSize()
	return self.width / self.perArt, self.height / self.perArt
end

function TowerBannerRun:addPlatform(x0: number, p: number, p2: number)
	local kind = self.kinds[self.random:NextInteger(1, #self.kinds)]
	local v8 = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = self.z,
		Parent = self.world
	})

	local tiles = {}

	for i = 1, p2 do
		local v9

		if p2 == 1 then
			v9 = `{kind}_one`
		elseif i == 1 then
			v9 = `{kind}_l`
		elseif i == p2 then
			v9 = `{kind}_r`
		else
			v9 = `{kind}_m`
		end

		local create = Create("ImageLabel", {
			BackgroundTransparency = 1,
			ResampleMode = Enum.ResamplerMode.Pixelated,
			ZIndex = self.z,
			Parent = v8
		})

		PixelUi.paint(create, v9)
		tiles[i] = create
	end

	local v9 = {
		x0 = x0,
		x1 = x0 + p2 * 15,
		y = p,
		group = v8,
		tiles = tiles
	}
	table.insert(self.platforms, v9)
	self:layoutPlatform(v9)
	return v9
end

function TowerBannerRun:layoutPlatform(data)
	local perArt = self.perArt
	data.group.Position = UDim2.fromOffset(data.x0 * perArt, -data.y * perArt)

	for k, tile in data.tiles do
		tile.Position = UDim2.fromOffset((k - 1) * 15 * perArt, 0)
		tile.Size = UDim2.fromOffset(15 * perArt, 13 * perArt)
	end
end

function TowerBannerRun:layoutAll()
	for _, platform in self.platforms do
		self:layoutPlatform(platform)
	end

	local perArt = self.perArt
	local size, v8 = PixelUi.size("tower_city")

	for _, v9 in self.city do
		v9.Size = UDim2.fromOffset(size * perArt, v8 * perArt)
	end

	for _, flake in self.flakes do
		flake.frame.Size = UDim2.fromOffset(flake.size * perArt, flake.size * perArt)
	end

	self.lastKey = nil
end

function TowerBannerRun:fill()
	local artSize = self:artSize()
	local v8 = self.charXDesign / self.perArt
	local v9 = self.wx - v8 + artSize + 30
	local v10 = self.platforms[#self.platforms]

	while v10.x0 < v9 do
		local v11 = self.random:NextNumber() < 0.18 and -5 or self.random:NextInteger(v4[1], v4[2])
		v10 = self:addPlatform(
			v10.x1 + self.random:NextInteger(v2[1], v2[2]),
			v10.y + v11,
			self.random:NextInteger(v3[1], v3[2])
		)
	end

	local v11 = self.wx - v8 - 30

	while #self.platforms > 2 and self.platforms[1].x1 < v11 and self.platforms[2].x1 < self.wx do
		table.remove(self.platforms, 1).group:Destroy()
	end
end

function TowerBannerRun:bodyAt(p: number)
	local platforms = self.platforms

	for k, platform in platforms do
		if p < platform.x1 - 3 then
			local v8 = platform.x0 + (k > 1 and 4 or 0)
			local platform2 = platforms[k - 1]

			if v8 <= p or not platform2 then
				return platform.y, platform.y, false, false
			end

			local v9 = platform2.x1 - 3
			local v10 = math.clamp((p - v9) / math.max(1, v8 - v9), 0, 1)
			local v11 = platform.y - platform2.y
			local v12 = math.max(v11, 0) * 0.5 + 6
			local v13 = platform2.y + v11 * v10
			return v13 + v12 * 4 * v10 * (1 - v10), v13, true, v10 < 0.5
		end
	end

	local platform = platforms[#platforms]
	return platform.y, platform.y, false, false
end

function TowerBannerRun:update(p: number)
	GuiShown.newFrame()

	if not GuiShown.check(self.banner) then
		return
	end

	if LowEnd.low() then
		self.lowWait += p

		if self.lowWait < 0.1 then
			return
		end

		p = self.lowWait
		self.lowWait = 0
	end

	self:step((math.min(p, 0.25)))
end

function TowerBannerRun:step(p: number)
	self.time += p
	self.wx += p * 38
	self:fill()
	local perArt = self.perArt
	local artSize, v8 = self:artSize()
	local v9 = math.round(self.charXDesign / perArt)
	local bodyAt, v10, airborne, v11 = self:bodyAt(self.wx)
	local v12 = math.round(v8) - 12
	local v13 = math.round(self.wx) - v9
	local v14 = math.round(v10)
	local formatted = `{v13},{v14}`

	if formatted ~= self.lastKey then
		self.lastKey = formatted
		self.world.Position = UDim2.fromOffset(-v13 * perArt, (v12 + v14) * perArt)
	end

	self.stand.Position = UDim2.fromOffset(v9 * perArt, (v12 - (math.round(bodyAt) - v14)) * perArt)

	if #self.city > 0 then
		local size = PixelUi.size("tower_city")
		local v15 = math.round(v13 * 0.25) % size

		for k, v16 in self.city do
			v16.Position = UDim2.fromOffset(((k - 1) * size - v15) * perArt, 12 * perArt)
		end
	end

	for _, flake in self.flakes do
		flake.y = (flake.y + flake.fall * p / v8) % 1
		flake.x = (flake.x + (p * -13.299999999999999 + math.sin(self.time * 1.1 + flake.sway) * 0.08) / artSize) % 1
		flake.frame.Position = UDim2.fromOffset(
			math.round(flake.x * artSize) * perArt,
			math.round(flake.y * v8) * perArt
		)
	end

	local pose = self.pose
	local emote = pose.emote
	table.clear(emote)
	pose.walk = nil
	pose.feetOverride = nil

	if airborne then
		if v11 then
			emote.near = -30
			emote.far = 205
			pose.feetOverride = {
				{ -1, -2 },
				{ 1, -3 }
			}
		else
			emote.near = -55
			emote.far = 225
			pose.feetOverride = {
				{ -2, 0 },
				{ 2, -1 }
			}
		end
	else
		if self.airborne then
			self.landedAt = self.time
		end

		self.phase = (self.phase + p * 12) % 6.283185307179586
		pose.walk = self.phase

		if self.time - self.landedAt < 0.12 then
			emote.body = 2
		end
	end

	self.airborne = airborne
	pose.idle = self.time

	if self.character then
		self.character:setPoseAim(pose, 0, 0)
	end
end

function TowerBannerRun:destroy()
	if self.stopLook then
		self.stopLook()
		self.stopLook = nil
	end

	if self.character then
		self.character:destroy()
		self.character = nil
	end

	for _, v8 in { "cityLayer", "snowLayer", "world", "stand" } do
		if not self[v8] then
			continue
		end

		self[v8]:Destroy()
		self[v8] = nil
	end

	self.platforms = {}
end

return TowerBannerRun