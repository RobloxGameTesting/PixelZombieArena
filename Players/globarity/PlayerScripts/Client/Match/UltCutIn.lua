local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local LowEnd = require(script.Parent.Parent.LowEnd)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Style = require(script.Parent.Parent.UI.Style)
local UltButton = require(script.Parent.Parent.UI.UltButton)
local Sounds = require(script.Parent.Parent.Sounds)
local SheetWarm = require(script.Parent.Parent.Pixel.SheetWarm)

local RunService = game:GetService("RunService")
local isStudio = RunService:IsStudio()

local UltCutIn = {}
UltCutIn.__index = UltCutIn

local color = Color3.fromRGB(12, 10, 20)
local color2 = Color3.fromRGB(255, 214, 64)

local v = { 0.16, 0.31 }

local function colorOf(classId: string?) -- 1 equivalent call inferred from this helper
	local v2 = classId and Classes[classId]
	local v3 = v2 and Guns.rarities[v2.rarity]
	return v2 and v2.color or v3 and v3.color or Color3.new(1, 1, 1)
end

local function ease(value: number) -- 3 equivalent calls inferred from this helper
	local v2 = math.clamp(value, 0, 1)
	return 1 - (1 - v2) * (1 - v2)
end

function UltCutIn.new(hud)
	local self = setmetatable({}, UltCutIn)
	self.hud = hud
	self.time = 0
	self.band = nil
	self.mates = {}
	self.mateQueue = {}
	self.bigQueue = {}
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	self.gui = Create("ScreenGui", {
		Name = "UltCutIn",
		DisplayOrder = 2,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		SafeAreaCompatibility = Enum.SafeAreaCompatibility.None,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = playerGui
	})

	return self
end

function UltCutIn.warm(_, items)
	for _, item in items do
		pcall(SheetWarm.keep, `class_{item}`)
	end
end

local function label(p) -- 2 equivalent calls inferred from this helper
	p.BackgroundTransparency = 1
	p.TextColor3 = p.TextColor3 or Color3.new(1, 1, 1)
	return Kit.label(p)
end

local function buildBand(gui, data)
	local absoluteSize = gui.AbsoluteSize
	local backgroundColor = colorOf(data.classId) -- inferred equivalent call
	local height = data.height
	local v2 = Create("Frame", {
		Name = data.name,
		Position = UDim2.new(0, 0, data.top, data.topOffset or 0),
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = data.z,
		Parent = gui
	})

	local v3 = Create("Frame", {
		Name = "Slide",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(-1, 0),
		BackgroundColor3 = color,
		BackgroundTransparency = data.transparency,
		BorderSizePixel = 0,
		Parent = v2
	})

	local v4 = math.max(data.small and 2 or 3, (math.round(height * 0.035)))

	for _, v5 in { 0, 1 } do
		Create("Frame", {
			AnchorPoint = Vector2.new(0, v5),
			Position = UDim2.fromScale(0, v5),
			Size = UDim2.new(1, 0, 0, v4),
			BackgroundColor3 = backgroundColor,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = v3
		})
	end

	local random = Random.new()
	local streaks = {}

	for i = 1, data.streaks do
		local v5 = {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(
				random:NextNumber(0, 1),
				(i - 0.5) / data.streaks + random:NextNumber(-0.04, 0.04)
			),
			Size = UDim2.new(random:NextNumber(0.12, 0.3), 0, 0, (math.max(2, (math.round(v4 * 0.6))))),
			BackgroundColor3 = 0,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 1,
			Parent = 0
		}
		local backgroundColor2

		if i % 3 == 0 then
			backgroundColor2 = backgroundColor
		else
			backgroundColor2 = Color3.new(1, 1, 1)
		end

		v5.BackgroundColor3 = backgroundColor2
		v5.BackgroundTransparency = random:NextNumber(0.55, 0.8)

		v5.Parent = v3
		local frame = Create("Frame", v5)

		table.insert(streaks, {
			frame = frame,
			speed = random:NextNumber(1.2, 2.2),
			x = frame.Position.X.Scale
		})
	end

	local art2 = Create("ImageLabel", {
		Name = "Art",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		ZIndex = 4,
		Parent = v2
	})

	local art = PixelUi.art(art2, `class_{data.classId}`, Enum.ScaleType.Fit)
	local shadow = nil
	local shadowDx = 0

	if art then
		local imageRectSize = art2.ImageRectSize
		local v5 = height * data.artHeight / math.max(1, imageRectSize.Y)
		art2.Size = UDim2.fromOffset(math.round(imageRectSize.X * v5), (math.round(imageRectSize.Y * v5)))
		art2.Position = UDim2.new(0.2, 0, 0, (math.round(height * data.artTop)))
		shadow = Create("ImageLabel", {
			Name = "Shadow",
			BackgroundTransparency = 1,
			AnchorPoint = art2.AnchorPoint,
			Size = art2.Size,
			Image = art2.Image,
			ImageRectOffset = art2.ImageRectOffset,
			ImageRectSize = art2.ImageRectSize,
			ResampleMode = Enum.ResamplerMode.Pixelated,
			ImageColor3 = Color3.new(0, 0, 6 / 255),
			ImageTransparency = 0.55,
			ZIndex = 3,
			Parent = v2
		})

		shadowDx = math.round(6 * v5)
		shadow:SetAttribute("DY", (math.round(3 * v5)))
	else
		art2.Visible = false
	end

	local v5 = Create("Frame", {
		Name = "Words",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(1.12, 0.5),
		Size = UDim2.fromOffset(math.round(absoluteSize.X * 0.62), (math.round(height * data.wordsHeight))),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = v2
	})

	local over = {
		Name = "Over",
		AutoLocalize = not data.small,
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromScale(1, data.overShare),
		FontFace = Style.font.heavy,
		TextSize = data.overSize,
		Text = data.over,
		TextColor3 = 0,
		Outline = 2,
		Fit = 0,
		TextTruncate = 0,
		ZIndex = 5,
		Parent = 0
	}
	local textColor

	if data.small then
		textColor = Color3.new(1, 1, 1)
	else
		textColor = backgroundColor:Lerp(Color3.new(1, 1, 1), 0.35)
	end

	over.TextColor3 = textColor

	over.Fit = not data.small and 12 or nil
	local textTruncate

	if data.small then
		textTruncate = Enum.TextTruncate.AtEnd
	end

	over.TextTruncate = textTruncate

	over.Parent = v5
	label(over) -- inferred equivalent call
	label({ -- inferred equivalent call
		Name = "Ult",
		Position = UDim2.fromScale(0, data.overShare - 0.02),
		Size = UDim2.fromScale(1, 1 - data.overShare + 0.02),
		FontFace = Style.font.display,
		TextSize = data.ultSize,
		Text = string.upper(data.ultName),
		TextColor3 = color2,
		Outline = data.small and 2 or 3,
		Fit = data.small and 13 or 16,
		ZIndex = 5,
		Parent = v5
	})

	return {
		root = v2,
		slide = v3,
		art = art2,
		shadow = shadow,
		shadowDx = shadowDx,
		words = v5,
		streaks = streaks,
		hasArt = art
	}
end

local function drawBand(data, p: number, p2: number, p3: number, p4: number)
	local v2 = ease(p / p2) -- inferred equivalent call
	local v3

	if p3 < p then
		v3 = ease((p - p3) / (p4 - p3)) -- inferred equivalent call
	else
		v3 = 0
	end

	data.slide.Position = UDim2.fromScale(v2 + -1 + v3, 0)

	for _, streak in data.streaks do
		local v4 = (streak.x - p * streak.speed) % 1.3 - 0.3
		streak.frame.Position = UDim2.fromScale(v4, streak.frame.Position.Y.Scale)
	end

	if data.hasArt then
		local v4 = 0.2 - (1 - v2) * 0.4 + (math.clamp)(p / p3, 0, 1) * 0.025 + v3 * 1.1
		data.art.Position = UDim2.new(v4, 0, data.art.Position.Y.Scale, data.art.Position.Y.Offset)
		local imageTransparency = math.clamp(v3 * 1.4, 0, 1)
		data.art.ImageTransparency = imageTransparency
		data.shadow.Position = UDim2.new(
			v4,
			data.shadowDx,
			data.art.Position.Y.Scale,
			data.art.Position.Y.Offset + (data.shadow:GetAttribute("DY") or 0)
		)

		data.shadow.ImageTransparency = imageTransparency * 0.44999999999999996 + 0.55
	end

	local v4 = ease((p - 0.04) / p2) -- inferred equivalent call
	data.words.Position = UDim2.fromScale((1 - v4) * 0.5 + 0.62 + v3 * 0.8, 0.5)
end

local function frozenAt(p: number) -- 2 equivalent calls inferred from this helper
	local ultCutInFreeze = isStudio and workspace:GetAttribute("UltCutInFreeze")

	if type(ultCutInFreeze) == "number" then
		return (math.min(p, ultCutInFreeze))
	end

	return p
end

function UltCutIn:mine(classId: string, p: string?)
	if self.band then
		self.band.root:Destroy()
		self.band = nil
	end

	local _, v2 = UltButton.ultOf(classId)
	local class = Classes[classId]
	local height = math.max(60, (math.round(self.gui.AbsoluteSize.Y * 0.3)))
	local gui = self.gui
	local v3 = {
		name = "Band",
		top = 0.16,
		height = height,
		z = 2,
		classId = classId,
		transparency = 0.18,
		streaks = 7,
		artHeight = 1.18,
		artTop = 0.06,
		wordsHeight = 0.7,
		over = 0,
		overShare = 0.32,
		overSize = 0,
		ultName = 0,
		ultSize = 0
	}

	classId = class and class.name or classId
	v3.over = string.upper(classId)

	v3.overSize = math.max(14, (math.round(height * 0.13)))
	v3.ultName = p or v2 or "ULTIMATE"
	v3.ultSize = math.max(22, (math.round(height * 0.3)))
	local band = buildBand(gui, v3)

	band.start = self.time
	self.band = band

	if Sounds.has("UltCutIn") then
		Sounds.play("UltCutIn")
	else
		Sounds.play("ComboTier", 0.9, 0.8)
	end

	self:updateBand()
end

function UltCutIn:updateBand()
	local band = self.band

	if not band then
		return
	end

	local v2 = frozenAt(self.time - band.start) -- inferred equivalent call

	if not (v2 >= 0.75) then
		drawBand(band, v2, 0.12, 0.6, 0.75)
		return
	end

	band.root:Destroy()
	self.band = nil
	local v3 = table.remove(self.bigQueue, 1)

	if v3 then
		self:mine(v3.classId, v3.ultName)
	end
end

function UltCutIn:mate(name: string, classId: string, ultName: string?)
	if isStudio and workspace:GetAttribute("DevUltBigBand") == true then
		if self.band then
			if #self.bigQueue < 12 then
				table.insert(self.bigQueue, { classId = classId, ultName = ultName })
			end
		else
			self:mine(classId, ultName)
		end
	elseif self:bandCovers() or #self.mateQueue > 0 or not self:freeLane() then
		if #self.mateQueue < 12 then
			table.insert(self.mateQueue, { name = name, classId = classId, ultName = ultName })
		end
	else
		self:showMate(name, classId, ultName)
	end
end

function UltCutIn:bandCovers(): boolean
	return self.band ~= nil and (not isStudio or workspace:GetAttribute("UltCutInFreeze") == nil)
end

function UltCutIn:freeLane()
	for k in v do
		local v2 = false

		for _, mate in self.mates do
			v2 = v2 or mate.lane == k
		end

		if not v2 then
			return k
		end
	end

	return nil
end

function UltCutIn:showMate(over: string, classId: string, p: string?)
	local freeLane = self:freeLane()

	if not freeLane then
		return
	end

	local _, v2 = UltButton.ultOf(classId)
	local height = math.max(40, math.round(self.gui.AbsoluteSize.Y * 0.15) - 2)
	local band = buildBand(self.gui, {
		name = "UltMate",
		small = true,
		top = v[freeLane],
		topOffset = freeLane == 2 and 2 or 0,
		height = height,
		z = 1,
		classId = classId,
		transparency = 0.34,
		streaks = LowEnd.pick(5, 4, 2),
		artHeight = 1.6,
		artTop = 0.03,
		wordsHeight = 0.84,
		over = over,
		overShare = 0.36,
		overSize = math.max(14, (math.round(height * 0.22))),
		ultName = p or v2 or "ULTIMATE",
		ultSize = math.max(20, (math.round(height * 0.42)))
	})

	band.lane = freeLane
	band.age = 0
	table.insert(self.mates, band)

	if Sounds.has("UltMateTick") then
		Sounds.play("UltMateTick")
	else
		Sounds.play("CardTick", 1.2, 1.3)
	end

	drawBand(band, 0, 0.12, 0.85, 1)
end

function UltCutIn:updateMates(p: number)
	local bandCovers = self:bandCovers()

	local v2 = not self.band and -1 or self.time - self.band.start
	local v3

	if bandCovers then
		if v2 >= 0.12 then
			v3 = v2 < 0.6
		else
			v3 = false
		end
	else
		v3 = bandCovers
	end

	for i = #self.mates, 1, -1 do
		local mate = self.mates[i]

		if not bandCovers then
			mate.age += p
		end

		local v4 = frozenAt(mate.age) -- inferred equivalent call

		if v4 >= 1 then
			mate.root:Destroy()
			table.remove(self.mates, i)
		else
			if mate.root.Visible == v3 then
				mate.root.Visible = not v3
			end

			if not bandCovers then
				drawBand(mate, v4, 0.12, 0.85, 1)
			end
		end
	end

	while not bandCovers and self.mateQueue[1] and self:freeLane() do
		local v4 = table.remove(self.mateQueue, 1)
		self:showMate(v4.name, v4.classId, v4.ultName)
	end
end

function UltCutIn:preview()
	local ultCutInPreview = workspace:GetAttribute("UltCutInPreview")

	if ultCutInPreview == self.previewSeen then
		return
	end

	self.previewSeen = ultCutInPreview

	if type(ultCutInPreview) ~= "string" then
		return
	end

	local v2 = string.gsub(ultCutInPreview, "#.*$", "")
	local v3 = string.match(v2, "^mate:(.+)$")

	if v3 then
		self:mate("XtraProtein", v3)
	elseif Classes[v2] then
		self:mine(v2)
	end
end

function UltCutIn:update(p: number)
	self.time += p

	if isStudio then
		self:preview()
	end

	if self.band then
		self:updateBand()
	end

	if #self.mates > 0 or #self.mateQueue > 0 then
		self:updateMates(p)
	end
end

function UltCutIn:destroy()
	table.clear(self.mateQueue)
	table.clear(self.mates)
	self.band = nil
	self.gui:Destroy()
end

return UltCutIn