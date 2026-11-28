local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Fx = require(script.Parent.Parent.Fx)
local Gamepad = require(script.Parent.Parent.Gamepad)
local InputMode = require(script.Parent.Parent.InputMode)
local Haptics = require(script.Parent.Parent.Haptics)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Create)
local HolidayDeco = require(script.Parent.HolidayDeco)
local Kit = require(script.Parent.Kit)
local PetArt = require(script.Parent.PetArt)
local PixelUi = require(script.Parent.PixelUi)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)

local v = Vector2.new(1100, 700)
local v2 = Vector2.new(550, 300)
local v3 = 340

local vector2 = Vector2.new(22, 8)

local v4 = Vector2.new(150, 206)

local compact = false
local v5 = {
	STAGE = Vector2.new(1100, 460),
	CENTER = Vector2.new(550, 180),
	CRATE_SIZE = 240,
	CARD = Vector2.new(210, 270),
	TEXT = 30,
	SCROLL_TIME = 0.25,
	ARROW = 56,
	ROW_MARGIN = 110
}

local CrateOpening = {}
CrateOpening.__index = CrateOpening

local function costumeArt(p, p2) -- 2 equivalent calls inferred from this helper
	if p2.kind ~= "costume" or typeof(p2.id) ~= "string" then
		return false
	end

	local v6 = "icon_item_" .. p2.id
	return PixelUi.sprite(v6) ~= nil and PixelUi.art(p, v6)
end

local function infoOf(p, p2)
	if p.infoOf then
		return p.infoOf(p2)
	end

	local v6 = p.byItem[p2.id]
	return v6, Crates.defOf(v6), Crates.rarityOf(v6)
end

function CrateOpening.new(parent, list)
	local object = setmetatable({}, CrateOpening)
	compact = Kit.compact()
	object.compact = compact

	if compact then
		local stage = v5.STAGE
		local center = v5.CENTER
		local CRATE_SIZE = v5.CRATE_SIZE
		local card = v5.CARD
		v = stage
		v2 = center
		v3 = CRATE_SIZE
		v4 = card
	end

	object.phase = "idle"
	object.time = 0
	local overlay = Kit.overlay({
		Name = "CrateOpening",
		Visible = false,
		ZIndex = 80,
		BackgroundTransparency = 0.05,
		Parent = parent
	})

	object.root = overlay

	Create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Selectable = false,
		ZIndex = 80,
		Parent = overlay
	}).Activated:Connect(function()
		object:skip()
	end)
	local v6 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(v.X, v.Y),
		BackgroundTransparency = 1,
		ZIndex = 81,
		Parent = overlay
	})

	object.stage = v6
	object.scale = Create("UIScale", { Parent = v6 })
	Kit.fit(object.scale, parent, v, 10, 1.25, list)

	object.rays = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v2.X, v2.Y),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 82,
		Parent = v6
	})

	object.rayBars = {}

	local pixelRays = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(960, 960),
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		ZIndex = 82
	})

	if PixelUi.art(pixelRays, "crate_sunburst") then
		pixelRays.Parent = object.rays
		object.pixelRays = pixelRays
		local frames, pixelRayFps = PixelUi.frames("crate_sunburst")
		object.pixelRayFrames = frames
		object.pixelRayFps = pixelRayFps
		table.insert(object.rayBars, (setmetatable({}, {
			__newindex = function(_, p, p2)
				if p == "BackgroundColor3" then
					pixelRays.ImageColor3 = p2
				elseif p == "BackgroundTransparency" then
					pixelRays.ImageTransparency = p2
				end
			end
		})))
	else
		pixelRays:Destroy()
	end

	for i = 1, object.pixelRays and 0 or 8 do
		local create = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(1300, 34),
			Rotation = (i - 1) * 180 / 8,
			BackgroundColor3 = color2,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 82,
			Parent = object.rays
		}, { Create("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.3, 0.75),
					NumberSequenceKeypoint.new(0.5, 0.45),
					NumberSequenceKeypoint.new(0.7, 0.75),
					NumberSequenceKeypoint.new(1, 1)
				})
			}) })

		table.insert(object.rayBars, create)
	end

	local pixelSparks = PixelUi.on()
	local glow

	if pixelSparks then
		glow = PixelUi.flatGlow(PixelUi.ART_SCALE, {
			Position = UDim2.fromOffset(v2.X, v2.Y),
			Size = UDim2.fromOffset(300, 300),
			ImageTransparency = 1,
			ZIndex = 83,
			Parent = v6
		}, false, 8)
	else
		glow = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(v2.X, v2.Y),
			Size = UDim2.fromOffset(300, 300),
			BackgroundTransparency = 1,
			Image = Fx.GLOW,
			ImageTransparency = 1,
			ZIndex = 83,
			Parent = v6
		})
	end

	object.glow = glow

	object.wisps = {}

	for i = 1, 6 do
		table.insert(object.wisps, Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(26, 26),
			BackgroundTransparency = 1,
			Image = pixelSparks and "" or Fx.GLOW,
			ImageTransparency = 1,
			ZIndex = 85,
			Parent = v6
		}))

		object.wisps[i]:SetAttribute("Phase", i / 6)
	end

	object.crate = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v2.X, v2.Y),
		Size = UDim2.fromOffset(v3, v3),
		BackgroundTransparency = 1,
		ZIndex = 84,
		Parent = v6
	})

	object.crateScale = Create("UIScale", { Parent = object.crate })
	object.openCrate = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 84,
		Parent = v6
	})

	object.openScale = Create("UIScale", { Parent = object.openCrate })

	object.sparks = {}
	object.pixelSparks = pixelSparks

	for _ = 1, 18 do
		local sparks = object.sparks
		local v7

		if pixelSparks then
			v7 = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 86,
				Parent = v6
			})
		else
			v7 = Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
				Image = Fx.GLOW,
				ZIndex = 86,
				Parent = v6
			})
		end

		table.insert(sparks, v7)
	end

	local v7 = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 87,
		Parent = v6
	})

	object.big = v7
	local icon = Kit.icon
	local v8 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v2.X, v2.Y - 10),
		Size = 0,
		ZIndex = 88,
		Parent = 0
	}
	local size

	if compact then
		size = UDim2.fromOffset(200, 200)
	else
		size = UDim2.fromOffset(280, 280)
	end

	v8.Size = size

	v8.Parent = v7
	object.bigIcon = icon("star", v8)

	object.bigIconScale = Create("UIScale", { Parent = object.bigIcon })
	object.bigTier = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(v2.X, compact and 10 or 40),
		Size = UDim2.fromOffset(900, 70),
		FontFace = font.display,
		Text = "",
		TextSize = 64,
		Outline = 4,
		ZIndex = 88,
		Parent = v7
	})

	object.bigTierScale = Create("UIScale", { Parent = object.bigTier })
	object.bigName = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(v2.X, v2.Y + (compact and 110 or 150)),
		Size = UDim2.fromOffset(900, 50),
		FontFace = font.display,
		Text = "",
		TextSize = 44,
		Outline = 3,
		ZIndex = 88,
		Parent = v7
	})

	object.bigNote = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(v2.X, v2.Y + (compact and 164 or 202)),
		Size = UDim2.fromOffset(900, compact and 44 or 34),
		FontFace = font.heavy,
		RichText = true,
		Text = "",
		TextSize = not compact and 24 or v5.TEXT,
		Outline = 2,
		ZIndex = 88,
		Parent = v7
	})

	object.bigBand = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(v2.X, object.bigName.Position.Y.Offset - vector2.Y),
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		ZIndex = 87,
		Parent = v7
	})

	if compact then
		object.grid = Create("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.fromScale(1, 1),
			ScrollingDirection = Enum.ScrollingDirection.X,
			ScrollBarThickness = 0,
			ElasticBehavior = Enum.ElasticBehavior.Never,
			Selectable = false,
			ZIndex = 87,
			Parent = v6
		})

		local function arrow(p: number)
			local v9 = Create("TextButton", {
				AnchorPoint = Vector2.new(p > 0 and 1 or 0, 0.5),
				Position = UDim2.new(p > 0 and 1 or 0, 0, 0, v2.Y),
				Size = UDim2.fromOffset(v5.ARROW + 24, 160),
				BackgroundTransparency = 1,
				Text = "",
				Visible = false,
				ZIndex = 92,
				Parent = v6
			})

			local icon2 = Kit.icon("play", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(v5.ARROW, v5.ARROW),
				ZIndex = 93,
				Parent = v9
			})

			if p < 0 then
				Kit.flipIcon(icon2)
			end

			v9.Activated:Connect(function()
				object:scrollCards(p)
			end)
			return { button = v9, icon = icon2 }
		end

		object.moreRight = arrow(1)
		object.moreLeft = arrow(-1)
	else
		object.grid = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 87,
			Parent = v6
		})
	end

	object.summary = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(v2.X, v.Y - (compact and 138 or 150)),
		Size = UDim2.fromOffset(compact and 1080 or 900, compact and 40 or 30),
		FontFace = font.heavy,
		RichText = true,
		Text = "",
		TextSize = not compact and 22 or v5.TEXT,
		Fit = 16,
		Outline = 2,
		Visible = false,
		ZIndex = 88,
		Parent = v6
	})

	local v9 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0, v2.X, 1, compact and -10 or -26),
		Size = UDim2.fromOffset(0, compact and 72 or 66),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 88,
		Parent = v6
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 16),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	object.buttons = v9
	local button = Kit.button
	local size2

	if compact then
		size2 = UDim2.fromOffset(340, 72)
	else
		size2 = UDim2.fromOffset(250, 66)
	end

	object.againButton = button({
		LayoutOrder = 1,
		Size = size2,
		Kind = "accent",
		Text = "Open Again",
		TextSize = not compact and 26 or v5.TEXT,
		ZIndex = 89,
		OnClick = function()
			if object.onAgain then
				object.onAgain(object.count)
			end
		end,
		Parent = v9
	})

	object.againButton.label.FontFace = font.display
	object.againButton.face.SelectionOrder = -1
	local button2 = Kit.button
	local size3

	if compact then
		size3 = UDim2.fromOffset(220, 72)
	else
		size3 = UDim2.fromOffset(200, 66)
	end

	object.doneButton = button2({
		LayoutOrder = 2,
		Size = size3,
		Kind = "primary",
		Text = "Done",
		TextSize = not compact and 26 or v5.TEXT,
		ZIndex = 89,
		OnClick = function()
			object:close()
		end,
		Parent = v9
	})

	object.doneButton.label.FontFace = font.display
	object.hint = Kit.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0, v2.X, 1, compact and -16 or -30),
		Size = UDim2.fromOffset(600, compact and 40 or 26),
		FontFace = font.medium,
		Text = Kit.isTouch() and "Tap to skip" or "Click to skip",
		TextSize = not compact and 17 or v5.TEXT,
		TextColor3 = color.textDim,
		ZIndex = 88,
		Parent = v6
	})

	object.flash = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color2,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 95,
		Parent = overlay
	})

	table.insert(list, {
		Disconnect = Gamepad.register(v6, {
			priority = 20,
			back = function()
				if object.phase == "done" then
					object:close()
				else
					object:skip()
				end
			end
		})
	})
	return object
end

function CrateOpening.isOpen(p)
	return p.root.Visible
end

function CrateOpening:begin(series, count: number, p)
	self.series = series
	self.count = count
	self.onAgain = p.OnAgain
	self.onClosed = p.OnClosed
	self.results = nil
	self.resultsAt = nil
	self.phase = "shake"
	self.time = 0
	self.nextTick = 0.35
	self.ticks = 0
	self.color = color2
	self.best = nil
	local crackArt

	if series.artName then
		crackArt = series.artName()
	else
		crackArt = Crates.artOf(series)
	end

	local v6

	if series.paint then
		v6 = series.paint(self.crate, false)
		series.paint(self.openCrate, true)
	else
		local art = PixelUi.art(self.crate, crackArt)
		v6 = PixelUi.art(self.openCrate, `{crackArt}_open`) and art
	end

	local cratePixelUnit

	if v6 then
		cratePixelUnit = v3 / math.max(1, (PixelUi.size(crackArt)))
	end

	self.cratePixelUnit = cratePixelUnit

	if not (v6 and PixelUi.frames(crackArt) >= 2) then
		crackArt = nil
	end

	self.crackArt = crackArt
	self.cracked = false

	if not (v6 or series.paint) then
		self.crate.Image = series.image
		self.openCrate.Image = series.openImage

		for _, v7 in { self.crate, self.openCrate } do
			v7.ImageRectSize = Vector2.zero
			v7.ResampleMode = Enum.ResamplerMode.Default
		end
	end

	self.crate.Visible = true
	self.crate.Rotation = 0
	self.crate.ImageTransparency = 0
	self.crateScale.Scale = 0.6
	self.openCrate.Visible = false
	self.openCrate.ImageTransparency = 0
	local v7

	if v6 then
		v7 = v3
	else
		v7 = v3 * series.openScale
	end

	self.openCrate.Size = UDim2.fromOffset(v7, v7)
	local v8

	if v6 then
		v8 = Vector2.zero
	else
		v8 = series.openOffset * v3
	end

	self.openCrate.Position = UDim2.fromOffset(v2.X - v3 / 2 + v8.X + v7 / 2, v2.Y - v3 / 2 + v8.Y + v7 / 2)

	self.openScale.Scale = 1

	for _, rayBar in self.rayBars do
		if self.pixelRays then
			rayBar.BackgroundColor3 = series.tint
		end

		rayBar.BackgroundTransparency = self.pixelRays and 0.85 or 1
	end

	self.glow.ImageTransparency = 1
	self.glow.ImageColor3 = series.tint

	for _, spark in self.sparks do
		spark.Size = UDim2.fromOffset(0, 0)
	end

	self.big.Visible = false
	self.grid:ClearAllChildren()

	if self.compact then
		self.moreRight.button.Visible = false
		self.moreLeft.button.Visible = false
	end

	self.summary.Visible = false
	self.buttons.Visible = false

	if not self.hintPad then
		self.hintPad = Kit.keyBadge(nil, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(0.5, -34, 0.5, 0),
			Size = UDim2.fromOffset(30, 30),
			ZIndex = 89,
			Parent = self.hint
		}, Enum.KeyCode.ButtonB, true)
	end

	self.hint.Text = InputMode.isGamepad() and "Skip" or Kit.isTouch() and "Tap to skip" or "Click to skip"
	self.hint.Visible = true
	self.flash.BackgroundTransparency = 1
	self.root.Visible = true
	Sounds.play("UIOpen")
end

function CrateOpening:setResults(p)
	if self.phase == "idle" then
		return
	end

	local series = self.series
	local clone = table.clone(p)

	for k, v6 in clone do
		v6.order = k
	end

	table.sort(clone, function(a, b)
		local series2 = series
		local v6

		if series2.infoOf then
			local _, v7
			_, v7, v6 = series2.infoOf(a)
		else
			local v7 = series2.byItem[a.id]
			Crates.defOf(v7)
			v6 = Crates.rarityOf(v7)
		end

		local series3 = series
		local v7

		if series3.infoOf then
			local _, v8
			_, v8, v7 = series3.infoOf(b)
		else
			local v8 = series3.byItem[b.id]
			Crates.defOf(v8)
			v7 = Crates.rarityOf(v8)
		end

		if v6.order ~= v7.order then
			return v6.order > v7.order
		end

		if a.new == b.new then
			return a.order < b.order
		end

		return a.new
	end)

	self.results = clone
	self.resultsAt = self.time
	local v6 = clone[1]
	local v7

	if series.infoOf then
		local _, v8
		_, v8, v7 = series.infoOf(v6)
	else
		local v8 = series.byItem[v6.id]
		Crates.defOf(v8)
		v7 = Crates.rarityOf(v8)
	end

	self.best = clone[1]
	self.color = v7.color
end

function CrateOpening:setCanAgain(flag: boolean)
	self.canAgain = flag
	self.againButton.root.Visible = flag
	self.againButton.setText(`{self.series and self.series.againVerb or "Open"} {self.count or 1} Again`)
end

function CrateOpening:skip()
	if self.phase == "shake" or self.phase == "burst" then
		if self.results then
			if self.phase == "shake" then
				self:burst()
			end

			self:showCards(true)
		end
	elseif self.phase == "big" then
		self:showCards(true)
	elseif self.phase == "cards" then
		self:finishCards()
	end
end

function CrateOpening:close()
	self.phase = "idle"
	self.root.Visible = false
	self.grid:ClearAllChildren()

	if self.onClosed then
		self.onClosed()
	end
end

function CrateOpening:burst()
	self.phase = "burst"
	self.burstAt = self.time
	self.crate.Visible = false
	self.openCrate.Visible = true
	self.openScale.Scale = 1.15
	Kit.tween(self.openScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	self.flash.BackgroundTransparency = 0.05
	Kit.tween(self.flash, 0.55, { BackgroundTransparency = 1 })

	for _, rayBar in self.rayBars do
		rayBar.BackgroundColor3 = self.color
		rayBar.BackgroundTransparency = 0.15
	end

	self.glow.ImageColor3 = self.color
	self.glow.ImageTransparency = 0.15
	self.glow.Size = UDim2.fromOffset(640, 640)

	for k, spark in self.sparks do
		local v6 = k / #self.sparks * 3.141592653589793 * 2 + math.random() * 0.3
		local v7 = 200 + math.random() * 220
		local v8 = 18 + math.random() * 22
		local udim = UDim2.fromOffset(v2.X + math.cos(v6) * v7, v2.Y + math.sin(v6) * v7)
		local v9 = if k % 3 == 0 then color2 else self.color
		spark.Position = UDim2.fromOffset(v2.X, v2.Y)

		if self.pixelSparks then
			local v10 = math.round(v8 / 2 / PixelUi.ART_SCALE) * PixelUi.ART_SCALE
			spark.BackgroundColor3 = v9
			spark.BackgroundTransparency = 0
			spark.Size = UDim2.fromOffset(v10, v10)
			Kit.tween(
				spark,
				0.7 + math.random() * 0.4,
				{
					Position = udim,
					Size = UDim2.fromOffset(PixelUi.ART_SCALE, PixelUi.ART_SCALE),
					BackgroundTransparency = 1
				},
				Enum.EasingStyle.Quart
			)
		else
			spark.ImageColor3 = v9
			spark.ImageTransparency = 0
			spark.Size = UDim2.fromOffset(v8, v8)
			Kit.tween(
				spark,
				0.7 + math.random() * 0.4,
				{ Position = udim, Size = UDim2.fromOffset(4, 4), ImageTransparency = 1 },
				Enum.EasingStyle.Quart
			)
		end
	end

	local soundPitch = self.series.soundPitch or 1
	local open = self.series.sounds and self.series.sounds.open

	if open and Sounds.has(open) then
		Sounds.play(open, 1, 1)
	else
		Sounds.play("MultiKill", 1, 1.15 * soundPitch)
		Sounds.play("Explosion", 0.5, 1.5 * soundPitch)
	end

	Haptics.play("boom", 0.8)
end

function CrateOpening:fitBigBand()
	local maxValue = 0

	for _, v6 in { self.bigName, self.bigNote } do
		local x = v6.AbsoluteSize.X
		local v7

		if x > 0 then
			v7 = v6.TextBounds.X / x * v6.Size.X.Offset
		else
			v7 = #v6.ContentText * v6.TextSize * 0.6
		end

		if v6.ContentText ~= "" then
			maxValue = math.max(maxValue, v7)
		end
	end

	local v6

	if self.bigNote.ContentText == "" then
		v6 = self.bigName
	else
		v6 = self.bigNote
	end

	local v7 = self.bigName.Position.Y.Offset - vector2.Y
	local v8 = v6.Position.Y.Offset + v6.Size.Y.Offset + vector2.Y
	self.bigBand.Size = UDim2.fromOffset(math.ceil(maxValue) + vector2.X * 2, v8 - v7)
end

function CrateOpening:showBig()
	self.phase = "big"
	self.bigAt = self.time
	local series = self.series
	local best = self.best
	local v6, v7, v8

	if series.infoOf then
		v6, v7, v8 = series.infoOf(best)
	else
		v6 = series.byItem[best.id]
		v7 = Crates.defOf(v6)
		v8 = Crates.rarityOf(v6)
	end

	if self.series.drawItem then
		self.series.drawItem(self.bigIcon, v6)
	elseif v6.kind == "pet" and not Kit.hasIcon(Crates.iconOf(v6)) then
		PetArt.drawPet(self.bigIcon, v6.id)
	else
		local petFigure = self.bigIcon:FindFirstChild("PetFigure")

		if petFigure then
			petFigure:Destroy()
		end

		if not costumeArt(self.bigIcon, v6) then -- inferred equivalent call
			self.bigIcon.ResampleMode = Enum.ResamplerMode.Default
			Kit.setIcon(self.bigIcon, Crates.iconOf(v6))
		end
	end

	self.bigTier.Text = `{string.upper(v8.name)}!`
	self.bigTier.TextColor3 = v8.color:Lerp(color2, 0.15)
	self.bigName.Text = v7.name
	local bigNote = self.bigNote
	local text

	if self.best.new then
		text = v6.kind == "class" and "<font color=\"#00FF6E\">NEW CLASS!</font>"
			or v6.kind == "pet" and "<font color=\"#00FF6E\">NEW PET!</font>"
			or "<font color=\"#00FF6E\">NEW!</font>"
	elseif self.best.medals then
		text = `<font color="#7FE3F0">+{self.best.medals} Medals</font>`
	elseif self.best.money then
		text = `<font color="#8EE470">+{withCommas(self.best.money)} Money</font>`
	elseif self.best.refund then
		text = `Already owned · <font color="#8EE470">+{withCommas(self.best.refund)} Money</font>`
	elseif self.best.refundTokens then
		text = `Already owned · <font color="#F0B070">+{withCommas(self.best.refundTokens)} Gingerbread</font>`
	else
		text = `Already owned · {not self.series.dupeText and "+1" or self.series.dupeText()}`
	end

	bigNote.Text = text

	self:fitBigBand()
	self.big.Visible = true
	self.bigIconScale.Scale = 0.1
	Kit.tween(self.bigIconScale, 0.6, { Scale = 1 }, Enum.EasingStyle.Back)
	self.bigTierScale.Scale = 2.2
	Kit.tween(self.bigTierScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
	Kit.tween(self.openCrate, 0.3, { ImageTransparency = 1 })

	for _, rayBar in self.rayBars do
		rayBar.BackgroundColor3 = v8.color
	end

	self.flash.BackgroundTransparency = 0.35
	Kit.tween(self.flash, 0.5, { BackgroundTransparency = 1 })
	local soundPitch = self.series.soundPitch or 1
	local big = self.series.sounds and self.series.sounds.big

	if big and Sounds.has(big) then
		Sounds.play(big, 1, 1)
	else
		Sounds.play("WaveClear", 1, soundPitch)

		if self.series.bigRoar then
			Sounds.play("Boss", 0.5, 1.25 * soundPitch)
		elseif Sounds.has("CardLegendary") then
			Sounds.play("CardLegendary", 1, soundPitch)
		else
			Sounds.play("LevelUp", 1, 1.1 * soundPitch)
		end

		if self.series.bigSound then
			Sounds.play(self.series.bigSound, 1, 1)
		end
	end

	Haptics.play("notify", 1)
end

local function resultCard(grid, series, result, vector2_2: Vector2)
	local v6, v7, v8

	if series.infoOf then
		v6, v7, v8 = series.infoOf(result)
	else
		v6 = series.byItem[result.id]
		v7 = Crates.defOf(v6)
		v8 = Crates.rarityOf(v6)
	end

	local color3 = v8.color
	local v9 = PixelUi.on()
	local v10 = v8.order >= Crates.bigTierOf(series)
	local parent

	if v9 then
		parent = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
			Size = UDim2.fromOffset(v4.X, v4.Y),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 88,
			Parent = grid
		})
	else
		parent = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
			Size = UDim2.fromOffset(v4.X, v4.Y),
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			ZIndex = 88,
			Parent = grid
		}, {
			Create("UICorner", { CornerRadius = Style.radius.medium }),
			Create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(color.header:Lerp(color3, 0.2), color.panel:Lerp(color3, 0.45))
			}),
			Create("UIStroke", {
				Color = color3,
				Thickness = v10 and 4 or 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			})
		})
	end

	local create = Create("UIScale", { Scale = 0, Parent = parent })

	if v9 then
		PixelUi.image("ui_card", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color2:Lerp(color3, 0.3),
			ZIndex = 0,
			Parent = parent
		})

		PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color3,
			ZIndex = 0,
			Parent = parent
		})

		if v10 then
			local v11 = 4 * PixelUi.ART_SCALE
			PixelUi.image("ui_card_edge", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -v11, 1, -v11),
				ImageColor3 = color3,
				ZIndex = 0,
				Parent = parent
			})
		end
	end

	Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 62),
		Size = UDim2.fromOffset(150, 150),
		BackgroundTransparency = 1,
		Image = v9 and "" or Fx.GLOW,
		ImageColor3 = color3,
		ImageTransparency = v10 and 0.25 or 0.5,
		ZIndex = 89,
		Parent = parent
	})

	local icon = Kit.icon(series.drawItem and "star" or Crates.iconOf(v6), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 62),
		Size = UDim2.fromOffset(98, 98),
		ZIndex = 90,
		Parent = parent
	})

	if series.drawItem then
		series.drawItem(icon, v6)
	elseif v6.kind == "pet" and not Kit.hasIcon(Crates.iconOf(v6)) then
		PetArt.drawPet(icon, v6.id)
	else
		costumeArt(icon, v6) -- inferred equivalent call
	end

	Kit.label({
		Position = UDim2.fromOffset(v9 and 8 or 4, compact and 108 or 112),
		Size = UDim2.new(1, v9 and -16 or -8, 0, compact and 68 or 40),
		FontFace = font.heavy,
		Text = v7.name,
		TextSize = not compact and 17 or v5.TEXT,
		Fit = not compact and 13 or v5.TEXT,
		TextWrapped = true,
		Outline = 1.5,
		ZIndex = 90,
		Parent = parent
	})

	local label = Kit.label
	local v11 = {
		Position = UDim2.fromOffset(0, compact and 176 or 150),
		Size = UDim2.new(1, 0, 0, compact and 36 or 18),
		FontFace = font.heavy,
		Text = 0,
		TextSize = 0,
		TextColor3 = 0,
		Outline = 1.5,
		ZIndex = 90,
		Parent = 0
	}
	local text

	if v6.kind == "class" and not compact then
		text = `{v8.name} class`
	else
		text = v8.name
	end

	v11.Text = text
	v11.TextSize = not compact and 14 or v5.TEXT
	v11.TextColor3 = color3:Lerp(color2, 0.25)

	v11.Parent = parent
	label(v11)

	if result.new then
		local parent2

		if v9 then
			parent2 = PixelUi.image("ui_chip", {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, -9),
				Size = UDim2.fromOffset(0, compact and 40 or 26),
				AutomaticSize = Enum.AutomaticSize.X,
				ImageColor3 = color.guide,
				ZIndex = 90,
				Parent = parent
			})

			Create("UIPadding", {
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
				Parent = parent2
			})
		else
			parent2 = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, -8),
				Size = UDim2.fromOffset(0, 26),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = color.guide,
				BorderSizePixel = 0,
				ZIndex = 90,
				Parent = parent
			}, {
				Create("UICorner", { CornerRadius = Style.radius.small }),
				Create("UIStroke", {
					Color = color.panelEdge,
					Thickness = 2,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				}),
				Create("UIPadding", {
					PaddingLeft = UDim.new(0, 10),
					PaddingRight = UDim.new(0, 10)
				})
			})
		end

		Kit.label({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.heavy,
			Text = v6.kind == "class" and "NEW CLASS!" or v6.kind == "pet" and "NEW PET!" or "NEW!",
			TextSize = not compact and 15 or v5.TEXT,
			TextColor3 = color.textDark,
			ZIndex = 91,
			Parent = parent2
		})
	elseif result.refundTokens and not (result.refund or result.money or result.medals or result.refundMedals) then
		local v12 = {
			{ text = "+", display = true, color = HolidayDeco.TOKEN_COLOR }
		}

		for _, v13 in HolidayDeco.tokenParts(withCommas(result.refundTokens)) do
			table.insert(v12, v13)
		end

		Kit.inlineRow({
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -6),
			Size = UDim2.new(1, -16, 0, compact and 44 or 30),
			TextSize = not compact and 20 or v5.TEXT,
			MinSize = 12,
			ZIndex = 90,
			Parent = parent
		}).set(v12)
	elseif result.refund or result.money then
		local parent2 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -6),
			Size = UDim2.fromOffset(0, compact and 44 or 30),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			ZIndex = 90,
			Parent = parent
		}, { Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 4),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) })

		local icon2 = Kit.icon
		local size

		if compact then
			size = UDim2.fromOffset(34, 34)
		else
			size = UDim2.fromOffset(26, 26)
		end

		icon2("money", { Size = size, LayoutOrder = 1, ZIndex = 90, Parent = parent2 })

		Kit.label({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.display,
			Text = `+{withCommas(result.refund or result.money)}`,
			TextSize = not compact and 20 or v5.TEXT,
			TextColor3 = color.money,
			Outline = 2,
			LayoutOrder = 2,
			ZIndex = 90,
			Parent = parent2
		})
	else
		local label2 = Kit.label
		local v12 = {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -6),
			Size = UDim2.new(1, -16, 0, compact and 44 or 30),
			FontFace = font.display,
			Text = 0,
			TextColor3 = 0,
			Fit = 0,
			TextSize = 0,
			Outline = 2,
			ZIndex = 90,
			Parent = 0
		}
		local text2

		if result.medals or result.refundMedals then
			text2 = `+{result.medals or result.refundMedals} Medals`
		elseif result.refundTokens then
			text2 = `+{withCommas(result.refundTokens)} Gingerbread`
		else
			text2 = not series.dupeText and "+1" or series.dupeText()
		end

		v12.Text = text2
		local textColor

		if result.refundTokens then
			textColor = Color3.fromRGB(240, 176, 112)
		end

		v12.TextColor3 = textColor
		v12.Fit = result.refundTokens and 12 or nil
		v12.TextSize = not compact and 20 or v5.TEXT

		v12.Parent = parent
		label2(v12)
	end

	return parent, create, v8
end

function CrateOpening:showCards(flag: boolean)
	self.phase = "cards"
	self.cardsAt = self.time
	self.big.Visible = false
	self.grid:ClearAllChildren()
	self.openCrate.Visible = false
	self.hint.Visible = not flag
	local results = self.results
	local count = #results
	local size

	if compact then
		size = count == 1 and 1.1 or 1
	else
		size = count == 1 and 1.6 or count <= 3 and 1.3 or 1
	end

	local v6

	if compact then
		v6 = count
	else
		v6 = math.min(count, 5)
	end

	local v7 = math.ceil(count / v6)
	local v8 = v4.X * size + 14
	local v9 = v4.Y * size + 14
	local v10 = v2.Y - (v7 - 1) * v9 / 2 + (v7 > 1 and 20 or 10)

	local rowWidth = count * v8 + 14
	local v11 = compact and v.X < rowWidth

	if v11 then
		rowWidth = v5.ROW_MARGIN * 2 + count * v8
	end

	local v12

	if v11 then
		v12 = rowWidth / 2
	else
		v12 = v2.X
	end

	if compact then
		self.grid.CanvasSize = UDim2.new(0, math.max(v.X, rowWidth), 1, 0)
		self.grid.CanvasPosition = Vector2.zero
		self.rowWidth = rowWidth
	end

	self.cardViews = {}

	for k, result in results do
		local v13 = (k - 1) % v6
		local v14 = math.floor((k - 1) / v6)
		local v15 = v12 + (v13 - (math.min(v6, count - v14 * v6) - 1) / 2) * v8
		local v16 = v10 + v14 * v9

		local _, scale, rarity = resultCard(self.grid, self.series, result, Vector2.new(v15, v16))
		table.insert(self.cardViews, {
			scale = scale,
			size = size,
			rarity = rarity,
			shown = false,
			right = v15 + v8 / 2
		})
	end

	for _, rayBar in self.rayBars do
		rayBar.BackgroundTransparency = self.pixelRays and 0.8 or 0.55
	end

	self.glow.ImageTransparency = 0.45

	if flag then
		self:finishCards()
	end
end

function CrateOpening:finishCards()
	for _, cardView in self.cardViews do
		if cardView.shown then
			continue
		end

		cardView.shown = true
		cardView.scale.Scale = cardView.size
	end

	self.phase = "done"
	self.hint.Visible = false

	if self.compact then
		self:scrollTo(0)
	end

	local total = 0
	local total2 = 0
	local total3 = 0
	local count = 0
	local total4 = 0
	local count2 = 0

	for _, result in self.results do
		total += (result.medals or 0) + (result.refundMedals or 0)
		total2 += result.money or 0
		total3 += result.refundTokens or 0

		if result.new then
			count += 1
		elseif result.refund then
			total4 += result.refund
		elseif not (result.medals or result.money or result.refundMedals or result.refundTokens) then
			count2 += 1
		end
	end

	local v6 = {}

	if count > 0 then
		table.insert(v6, `<font color="#00FF6E">{count} new</font>`)
	end

	if total2 > 0 then
		table.insert(v6, `<font color="#8EE470">+{withCommas(total2)} Money</font>`)
	end

	if total > 0 then
		table.insert(v6, `<font color="#7FE3F0">+{total} Medals</font>`)
	end

	if total4 > 0 then
		table.insert(v6, `<font color="#8EE470">+{withCommas(total4)} Money</font> from items you own`)
	end

	if total3 > 0 then
		table.insert(v6, `<font color="#F0B070">+{withCommas(total3)} Gingerbread</font> from items you own`)
	end

	if count2 > 0 and self.series.extraText then
		table.insert(v6, self.series.extraText(count2))
	end

	self.summary.Text = table.concat(v6, "  ·  ")
	local summary = self.summary
	summary.Visible = #v6 > 0 and #self.results > 1
	self.buttons.Visible = true
	self.againButton.root.Visible = self.canAgain == true
end

function CrateOpening:update(p: number)
	if self.phase == "idle" then
		return
	end

	self.time += p
	local time = self.time

	if self.pixelRays then
		local pixelRayFrame = math.floor(time * self.pixelRayFps) % self.pixelRayFrames + 1

		if pixelRayFrame ~= self.pixelRayFrame then
			self.pixelRayFrame = pixelRayFrame
			PixelUi.paint(self.pixelRays, "crate_sunburst", pixelRayFrame)
		end
	else
		self.rays.Rotation = (self.rays.Rotation + p * 18) % 360
	end

	if self.phase == "shake" then
		if time < 0.35 then
			local v6 = time / 0.35
			self.crateScale.Scale = 0.6 + 0.4 * (1 - (1 - v6) ^ 3)
			self.crate.Position = UDim2.fromOffset(v2.X, v2.Y - 140 * (1 - v6) ^ 2)
		else
			self.crateScale.Scale = 1
			local v6 = math.clamp((time - 0.35) / 1.45, 0, 1)
			local v7 = v6 * 10 * v6 + 2
			local cratePixelUnit = self.cratePixelUnit

			if cratePixelUnit then
				self.crate.Rotation = 0
				self.crate.Position = UDim2.fromOffset(
					v2.X + math.round(math.sin(time * 31) * v7 * 1.6 / cratePixelUnit) * cratePixelUnit,
					v2.Y - math.round(math.abs((math.sin(time * 19))) * 8 / cratePixelUnit) * cratePixelUnit
				)
			else
				self.crate.Rotation = math.sin(time * 38) * v7
				self.crate.Position = UDim2.fromOffset(
					v2.X + math.sin(time * 31) * v7 * 0.9,
					v2.Y + math.abs((math.sin(time * 19))) * -4
				)
			end

			local v8 = v6 * 380 + 300
			self.glow.Size = UDim2.fromOffset(v8, v8)
			self.glow.ImageTransparency = 0.75 - v6 * 0.5

			local v9 = not self.resultsAt and 0 or math.clamp((time - self.resultsAt) / 0.4, 0, 1)
			self.glow.ImageColor3 = self.series.tint:Lerp(self.color, v9)

			if self.nextTick <= time then
				self.ticks += 1
				self.nextTick = time + (1 - v6 * 0.35) * 0.32
				local shake = self.series.sounds and self.series.sounds.shake

				if shake and Sounds.has(shake) then
					Sounds.play(shake, 1, 0.92 + 0.06 * self.ticks)
				else
					Sounds.play("Place", 0.8, (0.9 + 0.12 * self.ticks) * (self.series.soundPitch or 1))
				end

				Haptics.play("hit", v6 * 0.4 + 0.25)
			end
		end

		for _, wisp in self.wisps do
			local v6 = (time * 0.7 + wisp:GetAttribute("Phase")) % 1
			wisp.Position = UDim2.fromOffset(v2.X + math.sin(v6 * 9 + time) * 80, v2.Y - 40 - v6 * 220)
			wisp.ImageColor3 = self.series.tint
			wisp.ImageTransparency = 0.2 + 0.8 * v6
		end

		local v6

		if self.results == nil or not (time >= 1.7999999999999998) then
			v6 = false
		else
			v6 = (self.resultsAt or 0) + 0.45 <= time
		end

		if
			self.crackArt
			and not self.cracked
			and self.results ~= nil
			and time >= 1.3499999999999999
			and (self.resultsAt or 0) + 0.45 - 0.45 <= time
		then
			self.cracked = true
			PixelUi.paint(self.crate, self.crackArt, 2)
			Sounds.play("Break", 0.5, 1.4)
		end

		if v6 then
			for _, wisp in self.wisps do
				wisp.ImageTransparency = 1
			end

			self:burst()
		elseif not self.results and time > 6 then
			self:close()
		end
	elseif self.phase == "burst" then
		if self.burstAt + 0.5 <= time then
			local series = self.series
			local best = self.best
			local v6

			if series.infoOf then
				local _, v7
				_, v7, v6 = series.infoOf(best)
			else
				local v7 = series.byItem[best.id]
				Crates.defOf(v7)
				v6 = Crates.rarityOf(v7)
			end

			if v6.order >= Crates.bigTierOf(self.series) then
				self:showBig()
			else
				self:showCards(false)
			end
		end
	elseif self.phase == "big" then
		if not self.cratePixelUnit then
			self.bigIcon.Rotation = math.sin(time * 2) * 4
		end

		if self.bigAt + 2.2 <= time then
			self:showCards(false)
		end
	elseif self.phase == "cards" then
		local v6 = time - self.cardsAt

		for k, cardView in self.cardViews do
			if cardView.shown or not ((k - 1) * 0.09 <= v6) then
				continue
			end

			cardView.shown = true
			cardView.scale.Scale = cardView.size * 0.2
			Kit.tween(cardView.scale, 0.35, { Scale = cardView.size }, Enum.EasingStyle.Back)
			Sounds.play("RewardPop", 0.9, (0.85 + 0.12 * cardView.rarity.order) * (self.series.soundPitch or 1))

			if self.compact and cardView.right > v.X then
				self:scrollTo(cardView.right + v5.ROW_MARGIN - v.X)
			end
		end

		if #self.cardViews * 0.09 + 0.3 <= v6 then
			self:finishCards()
		end
	end

	if self.compact and (self.phase == "cards" or self.phase == "done") then
		self:updateMore()
	end
end

function CrateOpening:scrollTo(value: number)
	local grid = self.grid
	local v6 = grid.AbsoluteSize.X / v.X
	local v7 = math.max(0, (self.rowWidth or 0) - v.X)
	Kit.tween(grid, v5.SCROLL_TIME, {
		CanvasPosition = Vector2.new(math.clamp(value, 0, v7) * v6, 0)
	})
end

function CrateOpening:scrollCards(p: number)
	local v6 = self.grid.AbsoluteSize.X / v.X
	self:scrollTo((not (v6 > 0) and 0 or self.grid.CanvasPosition.X / v6) + p * (v.X - v4.X))
end

function CrateOpening:updateMore()
	local grid = self.grid
	local v6 = grid.AbsoluteSize.X / v.X
	local v7 = self.phase == "done"
	local v8 = not (v6 > 0) and 0 or grid.CanvasPosition.X / v6
	local v9 = math.max(0, (self.rowWidth or 0) - v.X)
	local v10 = math.abs((math.sin(self.time * 5))) * 8
	self.moreRight.button.Visible = v7 and v8 < v9 - 4
	self.moreLeft.button.Visible = v7 and v8 > 4
	self.moreRight.icon.Position = UDim2.new(0.5, v10, 0.5, 0)
	self.moreLeft.icon.Position = UDim2.new(0.5, -v10, 0.5, 0)
end

return CrateOpening