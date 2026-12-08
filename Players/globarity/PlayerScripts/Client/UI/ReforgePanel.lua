local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Reforge = require(ReplicatedStorage.Shared.Defs.Reforge)
local Daily = require(ReplicatedStorage.Shared.Defs.Daily)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Create = require(script.Parent.Create)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local Left = Enum.TextXAlignment.Left
local color2 = Color3.new(1, 1, 1)

local color3 = Color3.fromRGB(6, 6, 14)
local color4 = Color3.fromRGB(155, 232, 255)
local color5 = Color3.fromRGB(143, 184, 255)
local color6 = Color3.fromRGB(44, 42, 72)

local vector2 = Vector2.new(42, 38)
local vector2_2 = Vector2.new(39, 9)
local v = { 0.2, 0.06, 0.09, 0.11, 0.14 }

local v2 = {
	{ 0, 1.7 },
	{ 0.06, 1.35 },
	{ 0.11, 0.85 },
	{ 0.17, 1.08 },
	{ 0.22, 1 }
}

local v3 = {
	Heavy = Color3.fromRGB(255, 95, 95),
	Rapid = Color3.fromRGB(160, 228, 74),
	Longshot = Color3.fromRGB(96, 146, 255),
	Steady = Color3.fromRGB(70, 220, 180),
	Punchy = Color3.fromRGB(222, 165, 110),
	Lucky = Color3.fromRGB(255, 200, 50),
	Piercing = Color3.fromRGB(180, 140, 255),
	Slayer = Color3.fromRGB(255, 120, 184),
	Burning = Color3.fromRGB(255, 142, 50),
	Shock = Color3.fromRGB(255, 240, 80),
	Frost = Color3.fromRGB(155, 232, 255)
}

local v4 = {
	Heavy = "pcard_SharpShots",
	Rapid = "pcard_QuickTrigger",
	Longshot = "pcard_LongShot",
	Steady = "steadyAim",
	Punchy = "pcard_Knockback",
	Lucky = "pcard_LuckyHit",
	Burning = "pcard_BurningRounds",
	Piercing = "pcard_Pierce",
	Slayer = "pcard_BossHunter",
	Shock = "pcard_StaticShots",
	Frost = "fxSnowflake"
}

local function iconOf(p, flag: boolean?) -- 1 equivalent call inferred from this helper
	if flag and Kit.hasIcon(`{p.icon}Small`) then
		return `{p.icon}Small`
	end

	if Kit.hasIcon(p.icon) then
		return p.icon
	end

	local v5 = v4[p.id]
	return if v5 and Kit.hasIcon(v5) then v5 else nil
end

local function colorOf(data) -- 10 equivalent calls inferred from this helper
	return data.uiColor or v3[data.id] or data.color or color2
end

local v5 = {
	Burning = { band = "Sets zombies on fire!", value = "%s%% chance per hit" },
	Shock = { band = "Zaps nearby zombies!", value = "15%% chance to hit %s more" },
	Frost = { band = "Freezes zombies!", value = "After %s%% health lost to Frost shots" }
}

local function elementValue(data, tier: number) -- 1 equivalent call inferred from this helper
	local v6 = v5[data.id]

	if not v6 then
		return nil
	end

	local v7 = data.values[tier]
	local value = v6.value

	if data.percent then
		v7 = math.round(v7 * 100)
	end

	return string.format(value, (tostring(v7)))
end

local function paintFrame(p, p2: string, p3: number) -- 4 equivalent calls inferred from this helper
	PixelUi.paint(p, p2, p3)
	p.ScaleType = Enum.ScaleType.Fit
	p.ResampleMode = Enum.ResamplerMode.Pixelated
end

local function label(parent, position, size, text, fontFace, textSize, options)
	local v6 = {
		Position = position,
		Size = size,
		Text = text,
		FontFace = fontFace,
		TextSize = textSize,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = parent
	}

	for k, v7 in options or {} do
		v6[k] = v7
	end

	return Kit.label(v6)
end

local ReforgePanel = {}
ReforgePanel.__index = ReforgePanel

function ReforgePanel.new(options)
	local object = setmetatable({}, ReforgePanel)
	object.options = options
	object.parent = options.parent
	object.touch = options.touch
	object.request = options.request
	object.time = 0
	object.holder = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = object.parent
	})
	return object
end

function ReforgePanel:q(p, p2)
	return if self.touch then p else p2
end

local function starRow(parent, position: UDim2, p: number, p2: number?)
	local v6 = p2 and 2 or 6
	local v7 = p2 or Reforge.tiers
	local v8 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = position,
		Size = UDim2.fromOffset(v7 * (p + v6) - v6, p),
		BackgroundTransparency = 1,
		Parent = parent
	})

	local v9 = {}

	for i = 1, v7 do
		v9[i] = Kit.snapIcon(Kit.icon("star", {
			Position = UDim2.fromOffset((i - 1) * (p + v6), 0),
			Size = UDim2.fromOffset(p, p),
			ImageTransparency = 0.8,
			Parent = v8
		}))
	end

	local v10 = { root = v8, lit = 0 }
	function v10.light(lit: number)
		v10.lit = lit

		for k, v11 in v9 do
			v11.ImageTransparency = k <= lit and 0 or 0.8
		end
	end
	return v10
end

function ReforgePanel.stars(parent, p: number, p2: number, position: UDim2)
	local v6 = starRow(parent, position, p2, p)
	v6.light(p)
	return v6.root
end

function ReforgePanel.iconOf(p)
	return iconOf(p, true)
end

function ReforgePanel.itemsOf(p, p2: number, flag: boolean?)
	local count = 0
	local result = {}

	for _, v6 in p and p.traits or {} do
		count += 1

		if Reforge.byId[v6.id] then
			table.insert(result, v6)
		end
	end

	if flag and count < Reforge.openSlots(p2) then
		table.insert(result, "?")
	end

	return result
end

function ReforgePanel.itemRow(list, p: number, p2)
	local v6 = #list * (p + 4) - 4
	p2.Size = UDim2.fromOffset(v6, p)
	p2.BackgroundTransparency = 1
	local parent = Create("Frame", p2)

	for k, item in list do
		local v7 = (k - 1) * (p + 4)

		if item == "?" then
			local v8 = p - 6
			label(Create("Frame", {
				Position = UDim2.fromOffset(v7 + 3, 3),
				Size = UDim2.fromOffset(v8, v8),
				BackgroundColor3 = color6,
				BorderSizePixel = 0,
				Parent = parent
			}, { Create("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Thickness = 2,
					Color = color4
				}) }), UDim2.new(), UDim2.fromScale(1, 1), "?", font.display, math.floor(v8 * 0.8), {
				TextColor3 = color4
			})
		else
			local v8 = iconOf(Reforge.byId[item.id], true)

			if v8 then
				Kit.snapIcon(Kit.icon(v8, {
					Position = UDim2.fromOffset(v7, 0),
					Size = UDim2.fromOffset(p, p),
					Parent = parent
				}))
			end
		end
	end

	return parent, v6
end

function ReforgePanel:nameIcons(list, p: number)
	local powerIcons = self:FindFirstChild("PowerIcons")

	if powerIcons then
		powerIcons:Destroy()
	end

	local size = self:GetAttribute("PowerWidth")

	if not size then
		size = self.Size
		self:SetAttribute("PowerWidth", size)
	end

	if #list == 0 then
		self.Size = size
		return
	end

	local _, v6 = ReforgePanel.itemRow(list, p, {
		Name = "PowerIcons",
		AnchorPoint = Vector2.new(0, 0.5),
		Parent = self
	})

	self.Size = size - UDim2.fromOffset(v6 + 6, 0)
	local function place()
		local powerIcons2 = self:FindFirstChild("PowerIcons")
		local x = self.AbsoluteSize.X

		if not powerIcons2 or x <= 0 then
			return
		end

		local v7 = self.TextBounds.X

		if self.TextXAlignment == Enum.TextXAlignment.Center then
			v7 = (x + v7) / 2
		end

		powerIcons2.Position = UDim2.new(v7 / x, 6, 0.5, 0)
	end

	if not self:GetAttribute("PowerBound") then
		self:SetAttribute("PowerBound", true)
		self:GetPropertyChangedSignal("TextBounds"):Connect(place)
		self:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	end

	place()
end

local class = {}
class.__index = class

function class.new(parent, udim: UDim2, size: number, flag: boolean?)
	local self = setmetatable({ size = size, center = udim, rays = {}, lights = {} }, class)
	self.root = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = udim,
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		Parent = parent
	})

	if PixelUi.on() and PixelUi.sprite("icon_reforgeSlot") then
		self.slot = Create("ImageLabel", {
			Size = UDim2.fromOffset(size, size),
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = self.root
		})

		paintFrame(self.slot, "icon_reforgeSlot", 1) -- inferred equivalent call

		if not flag then
			Kit.snapIcon(self.slot)
		end
	else
		self.box = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.86, 0.86),
			BackgroundColor3 = Color3.fromRGB(20, 18, 29),
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = self.root
		})

		self.edge = Create("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Thickness = math.max(4, (math.round(size / 18))),
			Parent = self.box
		})
	end

	local v6 = math.round(size * (13 / 24))
	self.iconHolder = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(v6, v6),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = self.root
	})

	self.pop = Create("UIScale", { Parent = self.iconHolder })
	self.icon = Create("ImageLabel", {
		Size = UDim2.fromOffset(v6, v6),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		Visible = false,
		ZIndex = 4,
		Parent = self.iconHolder
	})

	Kit.snapIcon(self.icon)
	self:dim(false)
	return self
end

function class:frame(p: number)
	if self.slot then
		paintFrame(self.slot, "icon_reforgeSlot", p) -- inferred equivalent call
	else
		local edge = self.edge
		local color7

		if p == 3 then
			color7 = color4
		else
			color7 = Color3.fromRGB(124, 134, 156)
		end

		edge.Color = color7
	end
end

function class:dim(flag: boolean)
	if self.slot then
		local slot = self.slot
		local imageColor

		if flag then
			imageColor = Color3.fromRGB(110, 110, 122)
		else
			imageColor = color2
		end

		slot.ImageColor3 = imageColor
	else
		local edge = self.edge
		local color7

		if flag then
			color7 = Color3.fromRGB(58, 64, 78)
		else
			color7 = Color3.fromRGB(124, 134, 156)
		end

		edge.Color = color7
	end
end

function class.setIcon(p, p2: string?)
	p.icon.Visible = p2 ~= nil

	if p2 then
		Kit.setIcon(p.icon, p2)
	end

	p.icon.ImageTransparency = 0
end

function class:lock()
	self:frame(1)
	self:dim(true)
	self:setIcon("lock")
end

function class:lockAt(p: number)
	self:lock()
	self.icon.Visible = false
	local v6 = math.round(self.size * 0.36)
	Kit.snapIcon(Kit.icon("lock", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.34),
		Size = UDim2.fromOffset(v6, v6),
		ZIndex = 4,
		Parent = self.root
	}))

	Kit.label({
		Position = UDim2.fromScale(0, 0.48),
		Size = UDim2.fromScale(1, 0.38),
		Text = `+{p}`,
		FontFace = font.display,
		TextSize = math.round(self.size * 0.29),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = color.selected,
		Outline = 2,
		ZIndex = 5,
		Parent = self.root
	})
end

function class:cover()
	if self.coverFrame then
		return self.coverFrame
	end

	local coverFrame = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = self.root
	})

	self.coverFrame = coverFrame
	local pixelSnap = self.slot and self.slot:FindFirstChild("PixelSnap")

	if pixelSnap then
		coverFrame.Size = UDim2.fromScale(pixelSnap.Scale, pixelSnap.Scale)
		pixelSnap:GetPropertyChangedSignal("Scale"):Connect(function()
			coverFrame.Size = UDim2.fromScale(pixelSnap.Scale, pixelSnap.Scale)
		end)
	end

	return self.coverFrame
end

function class:stars(p: number?, p2: number?)
	if self.starRoot then
		self.starRoot:Destroy()
		self.starRoot = nil
	end

	if p and p2 then
		local starRoot = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 6,
			Parent = self:cover()
		})

		local v6 = starRow(starRoot, UDim2.new(0.5, 0, 1, -math.floor(p2 * 0.8)), p2, p)
		v6.light(p)
		v6.root.ZIndex = 6
		self.starRoot = starRoot
	end
end

function class:number(p: number, flag: boolean, p2: number)
	local v6 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.05, 0.08),
		Size = UDim2.fromOffset(p2, p2),
		BackgroundColor3 = 0,
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = 0
	}
	local backgroundColor

	if flag then
		backgroundColor = color.selected
	else
		backgroundColor = Color3.fromRGB(124, 134, 156)
	end

	v6.BackgroundColor3 = backgroundColor

	v6.Parent = self:cover()
	label(
		Create("Frame", v6, {
			Create("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Thickness = 2,
				Color = Color3.new(0, 0, 0)
			})
		}),
		UDim2.new(),
		UDim2.fromScale(1, 1),
		tostring(p),
		font.heavy,
		math.round(p2 * 0.72),
		{ TextColor3 = Color3.fromRGB(16, 18, 26), ZIndex = 7 }
	)
end

function class:ring()
	Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 8, 1, 8),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = self:cover()
	}, { Create("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			LineJoinMode = Enum.LineJoinMode.Miter,
			Thickness = 4,
			Color = color.selected
		}) })
end

function class:empty()
	self:dim(false)
	self:frame(2)
	self:setIcon(nil)
	self.question = Kit.label({
		Size = UDim2.fromScale(1, 1),
		Text = "?",
		FontFace = font.display,
		TextSize = math.round(self.size * 0.34),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = color4,
		Outline = 2,
		ZIndex = 4,
		Parent = self.root
	})
end

function class:breathe(p: number)
	local lit = p % 1.4 < 0.7

	if lit ~= self.lit then
		self.lit = lit
		self:frame(lit and 3 or 2)

		if self.question then
			self.question.TextTransparency = lit and 0 or 0.35
		end

		self:glow(color4, lit and 0.8 or 1)
	end
end

function class:ask(visible: boolean)
	if self.question then
		self.question.Visible = visible
	end
end

function class:full(data)
	self:dim(false)
	self:ask(false)
	self:frame(1)
	self:setIcon(iconOf(data, false)) -- inferred equivalent call
	self:glow(colorOf(data), 0.8) -- inferred equivalent call
end

function class:glow(imageColor: Color3, imageTransparency: number)
	if self.flat then
		return
	end

	if #self.lights == 0 then
		local parent = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 1,
			Parent = self.root
		})

		local pixelSnap = self.slot and self.slot:FindFirstChild("PixelSnap")

		if pixelSnap then
			local create = Create("UIScale", { Scale = pixelSnap.Scale, Parent = parent })
			pixelSnap:GetPropertyChangedSignal("Scale"):Connect(function()
				create.Scale = pixelSnap.Scale
			end)
		end

		for k, v6 in { 1.24, 1.12 } do
			self.lights[k] = PixelUi.flatGlow(PixelUi.ART_SCALE, {
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(self.size * v6, self.size * v6),
				ZIndex = 1,
				Parent = parent
			})
		end
	end

	for _, light in self.lights do
		light.ImageColor3 = imageColor
		light.ImageTransparency = imageTransparency
	end
end

function class:hammerOn()
	if self.hammer or not (PixelUi.on() and PixelUi.sprite("icon_reforgeHammer")) then
		return
	end

	local v6 = self.size / 48
	local size, v7 = PixelUi.size("icon_reforgeHammer")
	self.hammer = Create("ImageLabel", {
		Position = UDim2.fromOffset((vector2_2.X - vector2.X) * v6, (vector2_2.Y - vector2.Y) * v6),
		Size = UDim2.fromOffset(size * v6, v7 * v6),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = self.slot or self.root
	})

	paintFrame(self.hammer, "icon_reforgeHammer", 1) -- inferred equivalent call
end

function class:spin(p: number, list)
	local spinIndex = math.floor(p / 0.09)

	if spinIndex ~= self.spinIndex then
		self.spinIndex = spinIndex
		local item = list[spinIndex % #list + 1]
		local v6 = `{item.icon}White`

		if not Kit.hasIcon(v6) then
			if Kit.hasIcon(item.icon) then
				v6 = item.icon
			else
				v6 = v4[item.id]

				if not (v6 and Kit.hasIcon(v6)) then
					v6 = nil
				end
			end
		end

		self:setIcon(v6)
		self.icon.ImageTransparency = 0.15
	end

	local v6 = p % 0.6
	local hammerFrame = #v

	for k, v7 in v do
		if v6 < v7 then
			hammerFrame = k
			break
		end

		v6 -= v7
	end

	if hammerFrame == self.hammerFrame then
		return
	end

	self.hammerFrame = hammerFrame

	if self.hammer then
		paintFrame(self.hammer, "icon_reforgeHammer", hammerFrame) -- inferred equivalent call
	end

	local v7 = hammerFrame == 3
	self.root.Position = self.center + UDim2.fromOffset(0, v7 and 3 or 0)

	if v7 then
		Sounds.play("MetalClang", 0.8, p * 0.12 + 0.9)
	end
end

function class:slam(data)
	if self.hammer then
		self.hammer:Destroy()
		self.hammer = nil
	end

	self.root.Position = self.center
	self:full(data)
	self:burst(colorOf(data)) -- inferred equivalent call
	self:slamAt(0)
end

function class:burst(color7: Color3)
	for i = 1, 10 do
		local rays = self.rays
		local v6 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(i % 2 == 0 and 9 or 6, i % 2 == 0 and 9 or 6),
			BackgroundColor3 = 0,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = 0
		}
		local backgroundColor = if i % 2 == 0 then color7 else color2
		v6.BackgroundColor3 = backgroundColor

		v6.Parent = self.root
		rays[i] = Create("Frame", v6)
	end
end

function class:burstAt(p: number)
	local v6 = math.clamp(p / 0.4, 0, 1)
	local v7 = self.size * ((1 - (1 - v6) ^ 2) * 0.3 + 0.46)

	for k, ray in self.rays do
		local v8 = (k - 0.5) * 2 * 3.141592653589793 / 10
		ray.Position = UDim2.new(0.5, math.round(math.cos(v8) * v7), 0.5, (math.round(math.sin(v8) * v7)))
		ray.BackgroundTransparency = v6 < 0.6 and 0 or v6 < 1 and 0.5 or 1
	end
end

function class:slamAt(p: number)
	local scale = 1

	for _, v6 in v2 do
		if v6[1] <= p then
			scale = v6[2]
		end
	end

	if self.pop.Scale ~= scale then
		self.pop.Scale = scale
	end

	self:burstAt(p)

	for _, light in self.lights do
		light.ImageTransparency = p < 0.14 and 0.4 or p < 0.34 and 0.6 or 0.8
	end
end

function ReforgePanel:set(profile, gun, level: number, owned: boolean)
	local v6

	if self.gun == nil or gun == nil then
		v6 = false
	else
		v6 = self.gun.id == gun.id
	end

	self.profile = profile
	self.gun = gun
	self.level = level
	self.owned = owned
	local reforge = profile.reforge
	local justGot = self.justGot

	if justGot and reforge and reforge.guns[justGot.gun] then
		for _, v7 in reforge.guns[justGot.gun].traits or {} do
			if v7.slot == justGot.slot then
				self.justGot = nil
				break
			end
		end
	end

	if v6 and reforge ~= nil and self:openCount() > 0 then
		if self.mode == "roll" or self.mode == "slam" or self.mode == "unlock" or self.mode == "ok" then
			return
		end

		if self.mode == "choice" and reforge.pending and reforge.pending.gun == gun.id then
			return
		end
	end

	self:build(v6)
end

function ReforgePanel:openCount()
	if self.owned then
		return (Reforge.openSlots(self.level))
	end

	return 0
end

function ReforgePanel:rebuild()
	self:build(true)
end

function ReforgePanel:select(slot: number)
	if self.mode or self.overlay or slot == self.slot then
		return
	end

	Sounds.play("UIClick")
	self.slot = slot
	self.padSlot = self:padInside()
	self:build(true)
end

local function firstSlot(list, count: number) -- 1 equivalent call inferred from this helper
	for i = 1, count do
		if not list[i] then
			return i
		end
	end

	return 1
end

function ReforgePanel:build(flag: boolean)
	local profile = self.profile
	local gun = self.gun
	local reforge = profile and profile.reforge
	local picked = flag and self.picked
	local padSlot = self.padSlot
	self.picked = nil
	self.mode = nil
	self.padSlot = nil
	self:clear()

	if not (gun and reforge) then
		self:closeOverlay()
		return
	end

	local count = self:openCount()
	local v6

	if flag then
		if self.shownOpen == nil then
			v6 = false
		else
			v6 = self.shownOpen < count
		end
	else
		v6 = flag
	end

	self.shownOpen = count

	if not (flag and count > 0) then
		self:closeOverlay()
	end

	if count > 0 and not self.logged then
		self.logged = true
		self.request:FireServer("ReforgeOpen")
	end

	local pending = reforge.pending

	if count > 0 and pending and pending.gun ~= gun.id and Guns.byId[pending.gun] then
		self:head(false)
		self.slot = nil
		self:buildElsewhere(Guns.byId[pending.gun])
	else
		local entries = self:entriesOf(gun)
		local v7

		if pending and pending.gun == gun.id then
			v7 = pending
		end

		if not pending then
			self.autoPicked = nil
		end

		if v7 then
			self.slot = v7.slot
		elseif v6 and not entries[count] then
			self.slot = count
		elseif not (flag and self.slot) then
			self.slot = firstSlot(entries, count) -- inferred equivalent call
		end

		local slot = self.slot
		local entry = entries[slot]

		if count < slot then
			self:head(false)
			self:buildLocked(entries, count)
			self:padTo(self.smalls[slot].button, self:padInside())
		elseif entry and not Reforge.byId[entry.id] or v7 and not Reforge.byId[v7.id] then
			self:head(false)
			self:buildUnknown(entries, count)
		else
			if v7 then
				if entry and (v7.id ~= entry.id or not (v7.tier >= entry.tier)) then
					self:head(true)
					self:buildDuo(entry, entries, count)
					self:finishDuo(v7)
					return
				else
					local formatted = `{v7.gun}:{v7.slot}:{v7.id}:{v7.tier}`

					if self.autoPicked ~= formatted then
						self.autoPicked = formatted
						self.request:FireServer("ReforgePick", { keep = false })
					end
				end
			end

			self:head(true)
			self:buildSlot(entry, entries, count)
			local v8

			if padSlot then
				v8 = self.smalls[slot].button
			else
				v8 = self.button.face
			end

			self:padTo(v8, self:padInside())

			if v6 and not entry then
				self:startUnlock()
			elseif entry and picked then
				local firstElement = self:isFirstElement(entry.id)
				self.skipAll = false
				self:startSlam(entry, function()
					self:rebuild()

					if firstElement then
						self:elementHint(entry.id)
					end
				end)
			end

			if v6 then
				self.noticed = true
			end

			if
				count > 0
				and not self.noticed
				and self.options.onNotice
				and next(reforge.guns) == nil
				and reforge.first
				and next(reforge.first)
			then
				self.noticed = true
				self.options.onNotice("Your guns have power slots! First reforges are free.")
			end
		end
	end
end

function ReforgePanel.freeButton(p)
	local freeRoot = p.freeRoot

	if freeRoot and freeRoot.Parent and freeRoot.Visible and p.mode == nil then
		return freeRoot
	end

	return nil
end

function ReforgePanel.isHiding(p, p2): boolean
	return p.mode == "roll" and p.rollGun == p2.id
end

function ReforgePanel:entriesOf(p)
	local gun = self.profile.reforge.guns[p.id]
	local result = {}

	for _, v6 in gun and gun.traits or {} do
		result[v6.slot] = v6
	end

	local justGot = self.justGot

	if justGot and justGot.gun == p.id then
		local v6 = result[justGot.slot]

		if not v6 or v6.id == justGot.id and v6.tier < justGot.tier then
			result[justGot.slot] = justGot
		end
	end

	return result
end

function ReforgePanel:entryOf(p)
	local v6 = self:entriesOf(p)[self.slot]
	return if v6 and Reforge.byId[v6.id] then v6 else nil
end

function ReforgePanel:others()
	local v6 = {}

	for k, v7 in self:entriesOf(self.gun) do
		table.insert(v6, { slot = k, id = v7.id, tier = v7.tier })
	end

	return Reforge.others(v6, self.slot)
end

function ReforgePanel:addsUp(p)
	local v6 = {
		{ slot = self.slot, id = p.id, tier = p.tier }
	}
	local v7 = false

	for k, v8 in self:entriesOf(self.gun) do
		if k == self.slot then
			continue
		end

		v7 = v7 or v8.id == p.id
		table.insert(v6, { slot = k, id = v8.id, tier = v8.tier })
	end

	local v8

	if v7 then
		v8 = ShopParts.totalText(self.gun, v6, p.id)
	end

	if v8 then
		return `Adds up: {string.match(v8, "^%S+")}` .. (string.match(v8, " %(max%)$") or "")
	end

	return nil
end

function ReforgePanel:elementElsewhere()
	for k, v6 in self:entriesOf(self.gun) do
		if k ~= self.slot and Reforge.byId[v6.id] and Reforge.isElement(v6.id) then
			return Reforge.byId[v6.id]
		end
	end

	return nil
end

function ReforgePanel:isFirstElement(p: string): boolean
	if self.elementSeen or not Reforge.isElement(p) then
		return false
	end

	for k, gun in self.profile.reforge.guns do
		for _, v6 in gun.traits or {} do
			if Reforge.isElement(v6.id) and (k ~= self.gun.id or v6.slot ~= self.slot) then
				return false
			end
		end
	end

	self.elementSeen = true
	return true
end

function ReforgePanel:clear()
	self.padMoving = self:padInside() or nil
	self.holder:ClearAllChildren()
	self.socket = nil
	self.starView = nil
	self.nameLabel = nil
	self.textLabel = nil
	self.button = nil
	self.duo = nil
	self.guarded = nil
	self.oddsButton = nil
	self.skipButton = nil
	self.skipAct = nil
	self.smalls = nil
	self.slamEntry = nil
	self.slamDone = nil
	self.result = nil
	self.sent = nil
	self.noteLabel = nil
	self.view = nil
end

function ReforgePanel:head(flag: boolean, value: string?)
	self.titleLabel = label(
		self.holder,
		UDim2.fromOffset(16, 6),
		UDim2.new(1, -150, 0, self:q(40, 36)),
		value or "REFORGE",
		font.heavy,
		self:q(26, 20),
		{ Fit = self:q(18, 14), TextColor3 = color.accent, TextXAlignment = Left }
	)

	if not flag then
		return
	end

	local oddsButton = Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -4, 0, 0),
		Size = UDim2.fromOffset(self:q(120, 88), self:q(48, 46)),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 12,
		Parent = self.holder
	})

	self.oddsButton = oddsButton
	local v6 = label(oddsButton, UDim2.new(), UDim2.fromScale(1, 1), "Odds ›", font.heavy, self:q(25, 18), {
		TextColor3 = color5,
		ZIndex = 12
	})

	local function paint(flag2: boolean) -- 4 equivalent calls inferred from this helper
		return function()
			local textColor = if flag2 then color2 else color5
			v6.TextColor3 = textColor
		end
	end

	oddsButton.MouseEnter:Connect(paint(true)) -- inferred equivalent call
	oddsButton.MouseLeave:Connect(paint(false)) -- inferred equivalent call
	oddsButton.SelectionGained:Connect(paint(true)) -- inferred equivalent call
	oddsButton.SelectionLost:Connect(paint(false)) -- inferred equivalent call
	oddsButton.Activated:Connect(function()
		Sounds.play("UIClick")
		self:openOdds()
	end)
end

function ReforgePanel:fitSlot(p: number)
	local x = self.holder.AbsoluteSize.X

	if not self.touch or x <= 0 or not PixelUi.on() then
		return p, false
	end

	local v6 = x / self.options.width

	return math.max(2, (math.floor((p + 6) * v6 / 24))) * 24 / v6, true
end

function ReforgePanel:layout()
	local width = self.options.width
	local height = self.options.height
	local buttonH = self:q(62, 58)
	local noteH = self:q(26, 24)
	local smallTop = self:q(50, 66)
	local v6 = height - smallTop - buttonH - 22
	local small = math.clamp(math.floor(v6 / Reforge.slots) - self:q(12, 24), 52, self:q(86, 81))
	local smallRaw

	if self.touch then
		small, smallRaw = self:fitSlot((math.max(small, 78)))
	else
		smallRaw = false
	end

	local step = math.floor((math.min(small + self:q(18, 28), (v6 + 8 - small) / (Reforge.slots - 1))))
	local sx = width - self:q(24, 24) - small
	local lw = sx - self:q(34, 34)
	local fitSlot, raw = self:fitSlot((math.max(70, (math.min(self:q(157, 165), height - self:q(266, 322), lw - 40)))))
	local v7 = self:q(46, 64)
	local nameY = v7 + fitSlot + self:q(0, 10)
	local starY = nameY + self:q(40, 46)
	local cx = 8 + lw / 2
	return {
		slot = fitSlot,
		raw = raw,
		smallRaw = smallRaw,
		cx = cx,
		cy = v7 + fitSlot / 2,
		center = UDim2.fromOffset(cx, v7 + fitSlot / 2),
		lw = lw,
		small = small,
		smallTop = smallTop,
		step = step,
		sx = sx,
		nameY = nameY,
		starY = starY,
		textY = starY + self:q(30, 38),
		buttonH = buttonH,
		noteH = noteH
	}
end

function ReforgePanel:texts(data, text: string, textColor: Color3, text2: string, p: number)
	self.nameLabel = label(
		self.holder,
		UDim2.fromOffset(8, data.nameY),
		UDim2.fromOffset(data.lw, self:q(40, 44)),
		text,
		font.display,
		self:q(34, 32),
		{ Fit = self:q(20, 18), Outline = 2, TextColor3 = textColor }
	)

	self.textLabel = label(
		self.holder,
		UDim2.fromOffset(8, p),
		UDim2.fromOffset(data.lw, (math.max(24, self.options.height - p - data.buttonH - data.noteH - 12))),
		text2,
		font.bold,
		self:q(24, 18),
		{ Fit = self:q(18, 13), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top }
	)

	self.view = {
		name = self.nameLabel,
		text = self.textLabel,
		x = UDim.new(0, 8),
		w = UDim.new(0, data.lw),
		width = data.lw,
		nameY = data.nameY,
		nameStep = data.starY - data.nameY,
		starStep = data.textY - data.starY,
		bottom = self.options.height - data.buttonH - data.noteH - 12
	}
end

function ReforgePanel:band(state, data)
	if state.band then
		state.band:Destroy()
		state.band = nil
	end

	local v6 = data and v5[data.id]
	state.name.Visible = v6 == nil
	local v7 = state.nameY + state.nameStep

	if v6 then
		local textColor = colorOf(data) -- inferred equivalent call
		local textSize = self:q(40, 34)
		local textSize2 = self:q(21, 20)
		local v8 = self:q(44, 42)
		local v9 = self:q(24, 26)
		local v10 = v8 + (state.plain and 0 or v9) + self:q(0, 4)
		local v11 = Create("Frame", {
			Position = UDim2.new(state.x.Scale, state.x.Offset, 0, state.nameY),
			Size = UDim2.new(state.w.Scale, state.w.Offset, 0, v10),
			BackgroundTransparency = 1,
			ZIndex = 3,
			Parent = self.holder
		})

		local parent = Create(
			"Frame",
			{ Size = UDim2.new(1, 0, 0, v8), BackgroundTransparency = 1, ZIndex = 4, Parent = v11 },
			{ Create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder
				}) }
		)

		local v12 = iconOf(data, true)

		if v12 then
			Kit.snapIcon(Kit.icon(v12, {
				Size = UDim2.fromOffset(self:q(28, 26), self:q(28, 26)),
				LayoutOrder = 1,
				ZIndex = 4,
				Parent = parent
			}))
		end

		label(parent, UDim2.new(), UDim2.fromScale(0, 1), string.upper(data.name), font.display, textSize, {
			AutomaticSize = Enum.AutomaticSize.X,
			TextColor3 = textColor,
			Outline = 2,
			LayoutOrder = 2,
			ZIndex = 4
		})

		if not state.plain then
			label(v11, UDim2.fromOffset(4, v8 - 2), UDim2.new(1, -8, 0, v9), v6.band, font.heavy, textSize2, {
				Fit = self:q(18, 14),
				Outline = 1.5,
				ZIndex = 4
			})
		end

		state.band = v11
		v7 = state.nameY + v10 + self:q(4, 7)
	end

	if state.plain then
		return
	end

	local v8 = v7 + state.starStep

	if state.stars then
		local root = state.stars.root
		root.Position = UDim2.new(root.Position.X.Scale, root.Position.X.Offset, 0, v7)
	end

	state.text.Position = UDim2.new(state.text.Position.X.Scale, state.text.Position.X.Offset, 0, v8)
	state.text.Size = UDim2.new(state.text.Size.X.Scale, state.text.Size.X.Offset, 0, (math.max(24, state.bottom - v8)))
	state.textH = math.max(24, state.bottom - v8)
end

function ReforgePanel:fillText(data, p, p2: string?)
	local v6 = elementValue(Reforge.byId[p.id], p.tier) -- inferred equivalent call

	if data.plain then
		data.text.TextWrapped = v6 == nil
		v6 = v6 and v5[p.id].band
	end

	data.text.RichText = true
	data.text.Text = v6 or Reforge.text(self.gun, p.id, p.tier)

	if p2 and not (v6 and self.touch and data.textH < 56) then
		data.text.Text ..= `\n<font color="#{color.textDim:ToHex()}">{p2}</font>`
	end
end

function ReforgePanel:buildSockets(data, list, p: number)
	local slot = self.slot
	local function line(p2: number, p3: number, p4: number, p5: number)
		Create("Frame", {
			Position = UDim2.fromOffset(math.floor(p2), (math.floor(p3))),
			Size = UDim2.fromOffset(math.floor(p4), (math.floor(p5))),
			BackgroundColor3 = color.selected,
			BorderSizePixel = 0,
			Parent = self.holder
		})
	end
	local v6 = self:q(6, 5)
	local v7 = data.smallTop + data.small / 2 + (slot - 1) * data.step
	local v8 = math.clamp(v7, data.cy - data.slot * 0.28, data.cy + data.slot * 0.28)
	local v9 = data.sx - self:q(22, 22)
	line(data.cx, v8 - v6 / 2, v9 - data.cx + v6, v6)

	if math.abs(v7 - v8) >= 1 then
		line(v9, math.min(v8, v7) - v6 / 2, v6, math.abs(v7 - v8) + v6)
	end

	line(v9, v7 - v6 / 2, data.sx + data.small / 2 - v9, v6)
	self.smalls = {}

	for i = 1, Reforge.slots do
		local udim = UDim2.fromOffset(data.sx + data.small / 2, data.smallTop + data.small / 2 + (i - 1) * data.step)
		local v10 = class.new(self.holder, udim, data.small, data.smallRaw)
		v10.flat = true
		local item = list[i]
		local v11 = item and Reforge.byId[item.id]

		if p < i then
			v10:lockAt(Reforge.slotLevels[i])
		elseif v11 then
			v10:full(v11)
			v10:stars(item.tier, self:q(18, 22))
		else
			v10:empty()
		end

		v10:number(i, i == slot, self:q(30, 26))

		if i == slot then
			v10:ring()
		end

		v10.button = Create("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = udim,
			Size = UDim2.fromOffset(data.small + 30, data.step),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 10,
			Parent = self.holder
		})

		v10.button.Activated:Connect(function()
			self:select(i)
		end)
		self.smalls[i] = v10
	end

	self.socket = class.new(self.holder, data.center, data.slot, data.raw)
	self.socket:number(slot, true, self:q(34, 30))
end

function ReforgePanel:buildLocked(p, p2: number)
	local layout = self:layout()
	local slot = self.slot
	local slotLevel = Reforge.slotLevels[slot]
	self:buildSockets(layout, p, p2)
	self.socket:lock()
	self:texts(
		layout,
		`Slot {slot} locked`,
		color.accent,
		`Reach +{slotLevel} to open slot {slot}`,
		layout.nameY + self:q(40, 46)
	)
	local pipWidth = math.floor((layout.lw - 16) / Reforge.gunMax()) - 6
	ShopParts.levelPips({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0, layout.cx, 1, -(layout.buttonH + layout.noteH + 2)),
		PipWidth = pipWidth,
		PipHeight = self:q(18, 16),
		Parent = self.holder
	}).set(self.level)
	self.textLabel.Size -= UDim2.fromOffset(0, self:q(24, 20))
	self.button = self:mainButton(layout, "secondary", `Upgrade to +{slotLevel}`)
	self.button.setEnabled(false)
end

function ReforgePanel:mainButton(p, kind: string, text: string, onClick)
	return Kit.button({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.new(1, -24, 0, p.buttonH),
		Kind = kind,
		Text = text,
		TextSize = self:q(28, 22),
		OnClick = onClick,
		Parent = self.holder
	})
end

function ReforgePanel:buildElsewhere(p)
	label(
		self.holder,
		UDim2.new(0, 16, 0.5, self:q(-90, -100)),
		UDim2.new(1, -32, 0, self:q(90, 80)),
		`Choose for {p.name} first`,
		font.bold,
		self:q(28, 22),
		{ TextWrapped = true, Fit = 16 }
	)

	Kit.button({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.5, self:q(10, 0)),
		Size = UDim2.new(1, -40, 0, self:q(62, 56)),
		Kind = "primary",
		Text = "Choose now",
		TextSize = self:q(28, 22),
		OnClick = function()
			self.options.onOpenGun(p.id)
		end,
		Parent = self.holder
	})
end

function ReforgePanel:buildUnknown(p, p2: number)
	local layout = self:layout()
	self:buildSockets(layout, p, p2)
	self.socket:empty()
	self:texts(layout, "New power!", color.accent, "Rejoin to see it", layout.starY)
	self.button = self:mainButton(layout, "secondary", `Reforge slot {self.slot}`)
	self.button.setEnabled(false)
end

function ReforgePanel:buildSlot(p, items, p2: number)
	local layout = self:layout()
	self:buildSockets(layout, items, p2)

	if p then
		local v6 = Reforge.byId[p.id]
		self.socket:full(v6)
		self:texts(layout, v6.name, colorOf(v6), "", layout.textY) -- inferred equivalent call
		self.starView = starRow(self.holder, UDim2.fromOffset(layout.cx, layout.starY), self:q(28, 30))
		self.starView.light(p.tier)
		self.view.stars = self.starView
		self:band(self.view, v6)
		self:fillText(self.view, p, self:addsUp(p) or v6.note)
	else
		self.socket:empty()
		local elementElsewhere = self:elementElsewhere()
		local v6 = (not (p2 >= 2) or next(items) ~= nil) and "Give this gun a power!"
			or `{p2} slots open!\nGive this gun {p2} powers`

		if elementElsewhere then
			v6 ..= `\n<font color="#{colorOf(elementElsewhere):ToHex()}">This gun already has an element.</font>` -- inferred equivalent call
		end

		self:texts(layout, "Empty slot", color2, v6, layout.starY)
		self.textLabel.RichText = true
	end

	self:buildButton(layout)
end

function ReforgePanel:today()
	local reforge = self.profile.reforge
	self.shownDay = Daily.today()

	if self.options.profileDay() >= self.shownDay then
		return reforge
	end

	return {
		first = reforge.first,
		retired = reforge.retired,
		blocked = reforge.blocked,
		freeLeft = Reforge.freePerDay,
		paid = 0
	}
end

function ReforgePanel:buildButton(data)
	local today = self:today()
	local gun = self.gun
	local slot = self.slot
	local v6 = today.first and today.first[gun.id]
	local v7

	if typeof(v6) == "table" then
		v7 = v6[tostring(slot)] == true
	else
		v7 = false
	end

	local v8 = today.retired and today.retired[gun.id]
	local v9 = not v7

	if v9 then
		if typeof(v8) == "table" then
			v9 = v8[tostring(slot)] == true
		else
			v9 = false
		end
	end

	local v10 = v7 or v9 or today.freeLeft > 0
	local price

	if not (v10 or today.blocked) then
		price = Reforge.price(gun)
	end

	local v11 = not price and 0 or price - self.profile.money
	local v12 = ""
	local textColor = color.textDim

	if v10 then
		self.button = self:mainButton(data, "primary", `Reforge slot {slot} FREE`, function()
			self:roll("Free")
		end)
		self.freeRoot = self.button.root

		if v7 then
			v12 = "First one is free!"
		elseif v9 then
			v12 = "Punchy is weak here: free roll!"
		else
			v12 = "1 free every day"
		end
	elseif price then
		self.button = ShopParts.moneyButton({
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -8),
			Size = UDim2.new(1, -24, 0, data.buttonH),
			TextSize = self:q(28, 22),
			Price = price,
			Suffix = `  Reforge slot {slot}`,
			OnClick = function()
				self:roll("Money")
			end,
			Parent = self.holder
		})

		v12 = `Next: {ShopParts.withCommas(price)}`

		if v11 > 0 then
			v12 = `You need {ShopParts.withCommas(v11)} more money`
			textColor = color.deny
			self.button.setEnabled(false)
		end
	else
		self.button = self:mainButton(data, "secondary", "Come back tomorrow")
		self.button.setEnabled(false)
	end

	self.noteLabel = label(
		self.holder,
		UDim2.new(0, 8, 1, -(data.buttonH + 10 + data.noteH)),
		UDim2.fromOffset(data.lw, data.noteH),
		v12,
		font.bold,
		self:q(21, 16),
		{ Fit = self:q(17, 12), TextColor3 = textColor }
	)
end

function ReforgePanel:buildDuo(old, items, p: number)
	local height = self.options.height
	local buttonH = self:q(62, 58)
	local v6 = false

	for k in items do
		v6 = v6 or k ~= self.slot
	end

	local v7 = not v6 and 0 or self:q(28, 24)
	local fitSlot, v8 = self:fitSlot((math.max(56, (math.min(self:q(157, 122), height - v7 - self:q(284, 340))))))
	local v9 = self:q(43, 62)
	local v10 = v9 + self:q(26, 30)

	local nameY = v10 + fitSlot + self:q(10, 14)
	local v11 = nameY + self:q(88, 40)
	local v12

	if self.touch then
		v12 = nameY + 44
	else
		v12 = v11 + 34
	end

	local duo = { old = old, buttonH = buttonH }
	self.duo = duo
	self.titleLabel.Text = `SLOT {self.slot}`

	if self.oddsButton then
		self.oddsButton:Destroy()
		self.oddsButton = nil
	end

	self:buildMinis(items, p)
	local function side(p2: number, text: string, textColor: Color3)
		local v13 = {}
		v13.tag = label(
			self.holder,
			UDim2.new(p2, 4, 0, v9),
			UDim2.new(0.5, -8, 0, self:q(30, 26)),
			text,
			font.heavy,
			self:q(24, 18),
			{ TextColor3 = textColor }
		)

		v13.socket = class.new(self.holder, UDim2.new(p2 + 0.25, 0, 0, v10 + fitSlot / 2), fitSlot, v8)
		v13.name = label(
			self.holder,
			UDim2.new(p2, 4, 0, nameY),
			UDim2.new(0.5, -8, 0, self:q(44, 38)),
			"",
			font.display,
			self:q(36, 28),
			{ Fit = 18, Outline = 2 }
		)

		v13.stars = starRow(self.holder, UDim2.new(p2 + 0.25, 0, 0, v11), self:q(24, 26))

		local holder = self.holder
		local udim = UDim2.new(p2, 6, 0, v12)
		local udim2 = UDim2.new(0.5, -12, 0, self.touch and 44 or math.max(24, height - v12 - buttonH - v7 - 13))

		local v14 = if self.touch then font.heavy else font.bold
		v13.text = label(holder, udim, udim2, "", v14, self:q(20, 17), {
			Fit = self:q(18, 12),
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			Outline = self.touch and 1.5 or nil
		})

		local udim3 = UDim.new(p2, 6)
		local udim4 = UDim.new(0.5, -12)
		v13.x = udim3
		v13.w = udim4
		v13.width = self.options.width / 2 - 12
		local nameStep = v11 - nameY
		local starStep = v12 - v11
		v13.nameY = nameY
		v13.nameStep = nameStep
		v13.starStep = starStep
		v13.bottom = height - buttonH - v7 - 13
		v13.textH = 44
		v13.plain = self.touch
		return v13
	end

	duo.left = side(0, "Now", color.textDim)
	duo.right = side(0.5, "New", color.accent)
	self:fillSide(duo.left, old)
	duo.left.stars.light(old.tier)
	duo.right.tag.Visible = false
	label(
		self.holder,
		UDim2.new(0.5, -20, 0, v10 + fitSlot / 2 - 26),
		UDim2.fromOffset(40, 48),
		"›",
		font.display,
		self:q(42, 40),
		{ Outline = 2 }
	)

	if v6 then
		label(
			self.holder,
			UDim2.new(0, 12, 1, -(buttonH + 12 + v7)),
			UDim2.new(1, -24, 0, v7),
			"Your other powers stay!",
			font.heavy,
			self:q(22, 16),
			{ Fit = self:q(17, 12), TextColor3 = color.clear }
		)
	end

	local socket = duo.right.socket
	local stars = duo.right.stars
	local name = duo.right.name
	local text = duo.right.text
	self.socket = socket
	self.starView = stars
	self.nameLabel = name
	self.textLabel = text

	self.view = duo.right
end

function ReforgePanel:buildMinis(list, p: number)
	local v6 = self:q(40, 34)
	local v7 = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 8),
		Size = UDim2.fromOffset(Reforge.slots * (v6 + 6) - 6, v6),
		BackgroundTransparency = 1,
		Parent = self.holder
	})

	self.duo.minis = v7

	for i = 1, Reforge.slots do
		local v8 = i == self.slot
		local v9 = {
			Position = UDim2.fromOffset((i - 1) * (v6 + 6), 0),
			Size = UDim2.fromOffset(v6, v6),
			BackgroundColor3 = Color3.fromRGB(20, 18, 29),
			BorderSizePixel = 0,
			Parent = v7
		}

		local v10 = {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Thickness = v8 and 3 or 2,
			Color = 0
		}
		local color7

		if v8 then
			color7 = color.selected
		else
			color7 = Color3.fromRGB(70, 78, 100)
		end

		v10.Color = color7
		local parent = Create("Frame", v9, { Create("UIStroke", v10) })

		local item = list[i]
		local v11 = item and Reforge.byId[item.id]
		local v12

		if p < i then
			v12 = "lock"
		elseif v11 then
			v12 = iconOf(v11, true)
		end

		local v13 = v6 - 10

		if v12 then
			Kit.snapIcon(Kit.icon(v12, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(v13, v13),
				ImageTransparency = v8 and 0 or 0.45,
				Parent = parent
			}))
		else
			label(parent, UDim2.new(), UDim2.fromScale(1, 1), "?", font.display, self:q(22, 18), {
				TextColor3 = color4,
				TextTransparency = v8 and 0 or 0.45
			})
		end
	end
end

function ReforgePanel:fillSide(data, p)
	local v6 = Reforge.byId[p.id]
	data.socket:full(v6)
	local name = data.name
	local name2 = data.name
	local name3 = v6.name
	local textColor = colorOf(v6) -- inferred equivalent call
	name.Text = name3
	name2.TextColor3 = textColor
	data.text.TextColor3 = color.text
	self:band(data, v6)
	local v7

	if v5[p.id] and not self.touch then
		v7 = v6.note
	end

	self:fillText(data, p, v7)
end

function ReforgePanel:bottomButton(p: string, kind: string, text: string, onClick)
	local button = Kit.button
	local v6 = {
		AnchorPoint = Vector2.new(0, 1),
		Position = 0,
		Size = 0,
		Kind = 0,
		Text = 0,
		TextSize = 0,
		OnClick = 0,
		Parent = 0
	}
	local position

	if p == "right" then
		position = UDim2.new(0.5, 6, 1, -8)
	else
		position = UDim2.new(0, 12, 1, -8)
	end

	v6.Position = position
	local size

	if p == "full" then
		size = UDim2.new(1, -24, 0, self:q(62, 58))
	else
		size = UDim2.new(0.5, -18, 0, self:q(62, 58))
	end

	v6.Size = size
	v6.Kind = kind
	v6.Text = text
	v6.TextSize = self:q(30, 24)
	v6.OnClick = onClick
	v6.Parent = self.holder
	return button(v6)
end

function ReforgePanel:finishDuo(p)
	local duo = self.duo
	self.mode = "choice"
	self:fillSide(duo.right, p)
	local addsUp = self:addsUp(p)

	if addsUp and not (v5[p.id] or self.touch and #duo.right.text.Text > 28) then
		duo.right.text.Text ..= `\n<font color="#{color.textDim:ToHex()}">{addsUp}</font>`
	end

	duo.right.stars.light(p.tier)
	duo.right.tag.Visible = true
	local old = duo.old

	if Reforge.isElement(old.id) and Reforge.isElement(p.id) then
		self.titleLabel.Text = "Change your element?"
	end

	local v6 = nil
	local v7 = nil
	local v8 = false
	local function pick(keep: boolean)
		if self.sent or self.guarded then
			return
		end

		if keep or not (old.tier >= Reforge.tiers) or not (p.tier < old.tier) or v8 then
			self.sent = self.time
			self.choiceButtons = { v6, v7 }
			v6.setEnabled(false)
			v7.setEnabled(false)
			self.picked = not keep
			self.request:FireServer("ReforgePick", { keep = keep })
		else
			v8 = true
			v7.setKind("danger")
			v7.setText("Sure?")
			duo.minis.Visible = false
			self.titleLabel.Size = UDim2.new(1, -32, 0, self:q(40, 36))
			local titleLabel = self.titleLabel
			local titleLabel2 = self.titleLabel
			local deny = color.deny
			titleLabel.Text = "Swap your 3-star power?"
			titleLabel2.TextColor3 = deny
			self:guard({ v7 })
		end
	end
	v6 = self:bottomButton("left", "secondary", "Keep", function()
		if not self.sent then
			if self.guarded then
				return
			end

			self.sent = self.time
			self.choiceButtons = { v6, v7 }
			v6.setEnabled(false)
			v7.setEnabled(false)
			self.picked = false
			self.request:FireServer("ReforgePick", { keep = true })
		end
	end)
	v7 = self:bottomButton("right", "primary", "Swap", function()
		pick(false)
	end)
	self:dropSkip(v6.face)
	self:guard({ v6, v7 }, p.tier)
end

function ReforgePanel:elementHint(p: string)
	if self.noteLabel and self.noteLabel.Parent then
		local noteLabel = self.noteLabel
		local noteLabel2 = self.noteLabel
		local textColor = colorOf(Reforge.byId[p]) -- inferred equivalent call
		noteLabel.Text = "Elements: one per gun!"
		noteLabel2.TextColor3 = textColor
	end

	if self.options.onFirstElement then
		self.options.onFirstElement()
	end
end

function ReforgePanel:showOk(p, text: string?, text2: string?)
	self.mode = "ok"

	if self.noteLabel and self.noteLabel.Parent then
		self.noteLabel.Text = ""
	end

	if text then
		self.titleLabel.Text = text
	end

	if text2 then
		self.textLabel.Text = text2
	else
		local view = self.view
		local v6

		if v5[p.id] then
			v6 = Reforge.byId[p.id].note
		end

		self:fillText(view, p, v6)
	end

	self.textLabel.Size += UDim2.fromOffset(0, self:q(26, 0))
	local textLabel = self.textLabel
	local textColor = if text2 then color.accent else color.text
	textLabel.TextColor3 = textColor
	local bottomButton = self:bottomButton("full", "primary", "OK", function()
		self:rebuild()
	end)
	self:dropSkip(bottomButton.face)
	self:guard({ bottomButton }, p.tier)
end

function ReforgePanel:startUnlock()
	local time = self.time
	self.mode = "unlock"
	self.modeStart = time
	self.opened = false
	self.socket:lock()
	self.socket:ask(false)
	self.nameLabel.Text = self.slot == 1 and "Power slot open!" or `Slot {self.slot} open!`
	self.nameLabel.TextColor3 = color4
	self.textLabel.Text = self.slot == 1 and "Press Reforge for a free power!" or "Your first one is free!"
	self.button.root.Visible = false
	self.noteLabel.Visible = false

	if self.oddsButton then
		self.oddsButton.Visible = false
	end
end

function ReforgePanel:updateUnlock(p: number)
	local socket = self.socket

	if p < 0.45 then
		local v6 = math.floor(p / 0.06) % 2
		socket.iconHolder.Position = UDim2.new(0.5, v6 == 0 and -4 or 4, 0.5, 0)
	else
		if not self.opened then
			self.opened = true
			Sounds.play("LevelUp", 0.9, 1.1)
			socket:dim(false)
			socket:frame(3)
			socket:glow(color4, 0.6)
			socket:burst(color4)
		end

		socket:burstAt(p - 0.45)
		local v6 = (p - 0.45) / 0.25

		if v6 < 1 then
			socket.iconHolder.Position = UDim2.new(
				0.5,
				math.round(socket.size * 0.5 * v6),
				0.5,
				(math.round(-socket.size * 0.55 * v6))
			)
			socket.iconHolder.Rotation = v6 * 30
			socket.icon.ImageTransparency = v6 < 0.6 and 0 or 0.5
		elseif p < 1.8 then
			socket.icon.Visible = false
			socket:ask(true)
		else
			self:rebuild()
		end
	end
end

function ReforgePanel:startSlam(slamEntry, slamDone)
	local v6 = Reforge.byId[slamEntry.id]
	local time = self.time
	self.mode = "slam"
	self.modeStart = time
	self.slamEntry = slamEntry
	self.slamDone = slamDone
	self.options.onShown()
	self.skip = self.skipAll == true
	self:coverSkip()

	if self.button then
		self.button.root.Visible = false
	end

	if self.noteLabel then
		self.noteLabel.Text = ""
	end

	if self.oddsButton then
		self.oddsButton.Visible = false
	end

	self.socket:slam(v6)

	if self.smalls then
		self.smalls[self.slot]:full(v6)
		self.smalls[self.slot]:stars(nil)
	end

	local nameLabel = self.nameLabel
	local nameLabel2 = self.nameLabel
	local name = v6.name
	local textColor = colorOf(v6) -- inferred equivalent call
	nameLabel.Text = name
	nameLabel2.TextColor3 = textColor
	self.textLabel.Text = ""

	if not self.starView then
		local layout = self:layout()

		self.starView = starRow(self.holder, UDim2.fromOffset(layout.cx, layout.starY), self:q(28, 30))
		self.view.stars = self.starView
	end

	self:band(self.view, v6)
	self.starView.light(0)
	Sounds.play("AbomSmash", 0.5, 1.5)
end

function ReforgePanel:updateSlam(p: number)
	if self.skip then
		if self.slamEntry.tier >= Reforge.tiers then
			p *= 2.5
		else
			self.starView.light(self.slamEntry.tier)
			p = 1e999
		end
	end

	self.socket:slamAt(p)
	local slamEntry = self.slamEntry
	local v6 = math.clamp(math.floor((p - 0.3) / 0.2) + 1, 0, slamEntry.tier)

	if self.starView.lit < v6 then
		self.starView.light(v6)
		Sounds.play("ComboTier", 0.8, v6 * 0.15 + 0.9)
	end

	if 0.3 + 0.2 * slamEntry.tier + 0.35 <= p then
		local slamDone = self.slamDone
		self.slamEntry = nil
		self.slamDone = nil
		self.mode = nil
		slamDone()
	end
end

function ReforgePanel:padInside()
	local selectedObject = GuiService.SelectedObject

	if self.padMoving == true then
		return true
	elseif selectedObject == nil then
		return false
	else
		return (selectedObject:IsDescendantOf(self.holder))
	end
end

function ReforgePanel:padTo(selectedObject, flag: boolean)
	self.padMoving = nil

	if flag and selectedObject and GuiService.SelectedObject ~= selectedObject then
		GuiService.SelectedObject = selectedObject
	end
end

function ReforgePanel:coverSkip()
	local padInside = self:padInside()

	if not (self.skipButton and self.skipButton.Parent) then
		self.skipButton = Create("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 20,
			Parent = self.holder
		})

		self.skipButton.Activated:Connect(function()
			self.skip = true
		end)
	end

	if not (self.skipAct and self.skipAct.root.Parent) then
		self.skipAct = self:bottomButton("full", "secondary", "Skip", function()
			self.skip = true
			self.skipAll = true

			if self.skipAct then
				self.skipAct.setEnabled(false)
			end
		end)
		self.skipAct.setIcon("skip")
		self.skipAct.root.ZIndex = 21
	end

	self:padTo(self.skipAct.face, padInside)
end

function ReforgePanel:dropSkip(p)
	self:padTo(p, (self:padInside()))

	if self.skipButton then
		self.skipButton:Destroy()
		self.skipButton = nil
	end

	if self.skipAct then
		self.skipAct.root:Destroy()
		self.skipAct = nil
	end
end

function ReforgePanel:roll(how: string)
	if self.mode or self.overlay or not self.gun then
		return
	end

	local gun = self.gun
	local slot = self.slot
	local entry = self:entryOf(gun)
	self.before = self.profile.reforge.guns[gun.id]

	if entry then
		self:clear()
		self:head(false)
		self:buildDuo(entry, self:entriesOf(gun), self:openCount())
	else
		self.button.root.Visible = false
		self.noteLabel.Text = ""

		if self.oddsButton then
			self.oddsButton.Visible = false
		end
	end

	local time = self.time
	self.mode = "roll"
	self.modeStart = time
	self.rollGun = gun.id
	self.rollSlot = slot
	self.skip = false
	self.skipAll = false
	self.result = nil
	self.spinPool = {}
	local idSet = {}

	for _, v6 in Reforge.odds(gun, self:others()) do
		if idSet[v6.id] then
			continue
		end

		idSet[v6.id] = true
		table.insert(self.spinPool, Reforge.byId[v6.id])
	end

	if #self.spinPool == 0 then
		self.spinPool = Reforge.pool(gun)
	end

	self.socket:ask(false)
	self.socket:dim(false)
	self.socket:frame(1)
	self.socket:hammerOn()
	self.nameLabel.Text = entry and "" or `Reforging slot {slot}...`
	self.nameLabel.TextColor3 = color.accent
	self.textLabel.Text = ""
	self.textLabel.TextColor3 = color.textDim
	self:coverSkip()
	self.request:FireServer("ReforgeRoll", { gun = gun.id, slot = slot, how = how })
end

function ReforgePanel:onResult(data): boolean
	local extra = data.extra or data

	if data.kind == "ReforgeRoll" then
		if self.mode == "roll" then
			if
				data.ok
				and typeof(extra) == "table"
				and Reforge.byId[extra.id]
				and extra.gun == self.rollGun
				and extra.slot == self.rollSlot
			then
				self.result = extra
			else
				self:rebuild()
			end
		end
	else
		if data.kind ~= "ReforgePick" then
			return false
		end

		if self.mode == "choice" and not data.ok then
			self:rebuild()
		end
	end

	return true
end

function ReforgePanel:showResult(data)
	local justGot = { gun = data.gun, slot = data.slot, id = data.id, tier = data.tier }
	local duo = self.duo
	local result = data.result
	self.result = nil

	if (result == "New") == (duo ~= nil) then
		self:rebuild()
	elseif duo then
		local old = duo.old

		if result == "Choose" then
			self:startSlam(justGot, function()
				self:finishDuo(justGot)
			end)
			return
		end

		local v6 = result == "Upgrade"
		local v7 = data.old and {
				gun = justGot.gun,
				slot = justGot.slot,
				id = data.old.id,
				tier = data.old.tier
			}
			or old
		local v8

		if v6 then
			v8 = justGot
		else
			v8 = v7
		end

		if v6 then
			self.justGot = justGot
		end

		self:clear()
		self:head(false)
		self:buildSlot(v8, self:entriesOf(self.gun), self:openCount())
		self:startSlam(v8, function()
			if v6 then
				self:showOk(v8, "More stars!")
			else
				self:showOk(
					v8,
					nil,
					justGot.tier < v7.tier and "Yours is better. Nothing changes." or "Already yours. Nothing changes."
				)
			end
		end)
	else
		self.justGot = justGot
		local firstElement = self:isFirstElement(justGot.id)
		self:startSlam(justGot, function()
			self:showOk(justGot, "New power!")

			if firstElement then
				self:elementHint(justGot.id)
			end
		end)
	end
end

function ReforgePanel:guard(buttons, p: number?)
	for _, item in buttons do
		item.setEnabled(false)
	end

	local v6 = p and Reforge.tiers <= p and 1 or self.skipAll and 0.8 or 0.5
	self.guarded = {
		buttons = buttons,
		untilTime = self.time + v6
	}
end

function ReforgePanel:openOverlay(back)
	self:closeOverlay()
	local overlay = Create("TextButton", {
		Name = "ReforgeOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color3,
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Active = true,
		Selectable = false,
		ZIndex = 60,
		Parent = self.options.overlay
	})

	self.overlay = overlay
	self.unregisterPad = Gamepad.register(overlay, { priority = 15, back = back })
	return overlay
end

function ReforgePanel:closeOverlay()
	if self.unregisterPad then
		self.unregisterPad()
		self.unregisterPad = nil
	end

	if self.overlay then
		self.overlay:Destroy()
		self.overlay = nil
	end
end

local function percent(p: number) -- 1 equivalent call inferred from this helper
	local v6 = math.round(p * 1000) / 10

	if v6 % 1 == 0 then
		return `{math.floor(v6)}%`
	end

	return `{v6}%`
end

local v6 = {
	Heavy = "+%s damage",
	Rapid = "Shoots %s faster",
	Longshot = "Flies %s farther and faster",
	Steady = "Spreads %s less",
	Punchy = "Pushes %s harder",
	Lucky = "%s chance for 2x damage",
	Burning = "%s chance to burn",
	Piercing = "Goes through %s more zombies",
	Slayer = "+%s damage to bosses",
	Shock = "15%% chance to zap %s more",
	Frost = "Freezes after %s health lost"
}

local function oddsText(data, gun)
	local v7 = v6[data.id]
	local detail = Reforge.detail(data.id, gun)

	if not v7 or data.sprayDetail and detail == data.sprayDetail then
		return detail
	end

	local v8 = {}

	for i = 1, Reforge.tiers do
		local v9 = Reforge.shown(gun, data.id, data.values[i])

		if data.percent then
			v9 = math.round(v9 * 100)
		end

		table.insert(v8, (tostring(v9)))
	end

	return string.format(v7, table.concat(v8, "/") .. (data.percent and "%" or ""))
end

function ReforgePanel:openOdds()
	local gun = self.gun

	if not gun or self.overlay or self.mode then
		return
	end

	local overlay = self:openOverlay(function()
		self:closeOverlay()
	end)
	local pool = Reforge.pool(gun)
	local v7 = {}

	local function fn(p, p2) -- 29 equivalent calls inferred from this helper
		return self:q(p, p2)
	end

	for _, v8 in Reforge.odds(gun, self:others()) do
		v7[v8.id] = v7[v8.id] or {}
		v7[v8.id][v8.tier] = v8.share
	end

	local elementElsewhere = self:elementElsewhere()
	local v8 = {}

	for k, v9 in self:entriesOf(gun) do
		if k ~= self.slot then
			v8[v9.id] = k
		end
	end

	local v9 = #pool > 3
	local v10

	if v9 then
		v10 = math.ceil(#pool / 2)
	else
		v10 = #pool
	end

	local v11 = v9 and 12 or 0
	local v12 = fn(58, 46) -- inferred equivalent call
	local v13 = v12 + fn(34, 32) -- inferred equivalent call
	local v14 = fn(40, 34) -- inferred equivalent call
	local v15

	if v9 then
		v15 = math.min(fn(1240, 1300), self.options.overlayWidth - fn(40, 24)) -- inferred equivalent call
	else
		v15 = fn(1160, 820) -- inferred equivalent call
	end

	local v16

	if v9 then
		v16 = fn(72, 66) -- inferred equivalent call
	else
		v16 = fn(62, 58) -- inferred equivalent call
	end

	local v17 = math.min(v16, (math.floor((self.options.overlayHeight - 20 - v13 - v14) / v10)))
	local v18 = v13 + v10 * v17 + v14
	local panel = Kit.panel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(v15, v18),
		BackgroundTransparency = 0,
		Active = true,
		Parent = overlay
	})

	label(
		panel,
		UDim2.fromOffset(20, 6),
		UDim2.fromOffset(fn(240, 196), fn(46, 38)), -- inferred equivalent call
		"Odds for this slot",
		font.heavy,
		fn(27, 22), -- inferred equivalent call
		{ Fit = 18, TextXAlignment = Left, TextColor3 = color.accent }
	)
	label(
		panel,
		UDim2.fromOffset(fn(268, 222), 6), -- inferred equivalent call
		UDim2.new(1, -(fn(268, 222) + fn(160, 144)), 0, fn(46, 38)), -- inferred equivalent call
		"Every power that works on this gun can show up. All are equally likely.",
		font.bold,
		fn(21, 21), -- inferred equivalent call
		{ Fit = fn(16, 18), TextXAlignment = Left, TextColor3 = color.textDim } -- inferred equivalent call
	)

	Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, fn(8, 6)),
		Size = UDim2.fromOffset(fn(130, 120), fn(48, 40)), -- inferred equivalent call
		Kind = "secondary",
		Text = "Close",
		TextSize = fn(25, 20), -- inferred equivalent call
		OnClick = function()
			self:closeOverlay()
		end,
		Parent = panel
	})
	local v19 = fn(12, 10) -- inferred equivalent call
	local v20 = math.floor((v15 - v19 * 2 - v11) / (v9 and 2 or 1))
	local v21

	if v9 then
		v21 = fn(62, 60) -- inferred equivalent call
	else
		v21 = math.floor(v20 * 0.12)
	end

	local v22 = v20 - v21 * Reforge.tiers - 4

	local udim = UDim2.fromOffset(20, v12)
	local udim2 = UDim2.fromOffset(v19 + v22 - 28, fn(30, 28))

	local bold = font.bold
	local textSize = fn(21, 21) -- inferred equivalent call
	local v23 = { Fit = fn(17, 18), TextXAlignment = Left, TextColor3 = 0 } -- inferred equivalent call
	local textColor

	if elementElsewhere then
		textColor = colorOf(elementElsewhere) -- inferred equivalent call
	else
		textColor = color.textDim
	end

	v23.TextColor3 = textColor
	label(
		panel,
		udim,
		udim2,
		elementElsewhere and "This gun already has an element." or v9 and "One element per gun" or "One element (Fire, Shock or Frost) per gun",
		bold,
		textSize,
		v23
	)

	for i = 0, v9 and 1 or 0 do
		for j = 1, Reforge.tiers do
			local v24 = v19 + i * (v20 + v11) + v22 + (j - 0.5) * v21
			ReforgePanel.stars(panel, j, 17, UDim2.fromOffset(v24, v12 + 4))
		end
	end

	for k, v24 in pool do
		local v25 = (k - 1) // v10
		local v26 = (k - 1) % v10
		local v27 = v7[v24.id] == nil
		local parent = Create("Frame", {
			Position = UDim2.fromOffset(v19 + v25 * (v20 + v11), v13 + v26 * v17),
			Size = UDim2.fromOffset(v20, v17 - 4),
			BackgroundColor3 = Color3.fromRGB(29, 34, 48),
			BackgroundTransparency = v26 % 2 == 0 and 0.1 or 0.55,
			BorderSizePixel = 0,
			Parent = panel
		})

		local v28 = iconOf(v24, true)
		local v29 = math.min(v17 - 14, fn(44, 48))

		if v28 then
			Kit.snapIcon(Kit.icon(v28, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0, v29 / 2 + 8, 0.5, 0),
				Size = UDim2.fromOffset(v29, v29),
				ImageTransparency = v27 and 0.65 or 0,
				Parent = parent
			}))
		end

		local v30 = v29 + 8 + 12
		local v31

		if v9 then
			v31 = oddsText(v24, gun)
		else
			v31 = Reforge.detail(v24.id, gun)
		end

		if v27 then
			v31 = not v8[v24.id] and (v9 and "One element per gun" or "Not for this slot: one element per gun")
				or `Already in slot {v8[v24.id]}`
		end

		local udim3 = UDim2.fromOffset(v30, 1)
		local udim4 = UDim2.fromOffset(v22 - v30 - 4, (math.floor(v17 * 0.46)))
		local name = v24.name
		local heavy = font.heavy
		local textSize2 = fn(25, 25) -- inferred equivalent call
		local v32 = { Fit = 16, TextXAlignment = Left, TextColor3 = 0 }
		local textColor2

		if v27 then
			textColor2 = color.textDim
		else
			textColor2 = colorOf(v24) -- inferred equivalent call
		end

		v32.TextColor3 = textColor2
		label(parent, udim3, udim4, name, heavy, textSize2, v32)

		local udim5 = UDim2.fromOffset(v30, (math.floor(v17 * 0.46)))
		local udim6 = UDim2.fromOffset(v22 - v30 - 4, math.floor(v17 * 0.54) - 4)

		local bold2 = font.bold
		local textSize3 = fn(21, 21) -- inferred equivalent call
		label(parent, udim5, udim6, v31 or "", bold2, textSize3, {
			Fit = fn(16, v9 and 20 or 15), -- inferred equivalent call
			TextXAlignment = Left,
			TextWrapped = not v9,
			TextColor3 = color.textDim
		})

		for i = 1, Reforge.tiers do
			local udim7 = UDim2.fromOffset(v22 + (i - 1) * v21, 0)
			local udim8 = UDim2.new(0, v21, 1, 0)
			local v41

			if v27 then
				v41 = "–"
			else
				v41 = percent(v7[v24.id][i] or 0) -- inferred equivalent call
			end

			local display = font.display
			local v42

			if v9 then
				v42 = fn(21, 21) -- inferred equivalent call
			else
				v42 = fn(26, 22) -- inferred equivalent call
			end

			label(parent, udim7, udim8, v41, display, v42, { Fit = fn(16, 20) }) -- inferred equivalent call
		end
	end

	label(
		panel,
		UDim2.new(0, 16, 1, -v14),
		UDim2.new(1, -32, 0, v14 - 4),
		"Every reforge uses these odds, free or paid. Powers can repeat and add up. One element per gun.",
		font.bold,
		fn(21, 21), -- inferred equivalent call
		{ Fit = fn(17, 18), TextColor3 = color.textDim } -- inferred equivalent call
	)
end

function ReforgePanel:update(p: number)
	self.time += p
	self.padMoving = nil

	if self.guarded and self.time >= self.guarded.untilTime then
		for _, button in self.guarded.buttons do
			button.setEnabled(true)
		end

		self.guarded = nil
	end

	local mode = self.mode

	if mode == "choice" then
		if self.sent and self.time - self.sent > 5 then
			self.sent = nil

			for _, choiceButton in self.choiceButtons do
				choiceButton.setEnabled(true)
			end
		end
	elseif mode == nil then
		if self.socket and self.socket.question then
			self.socket:breathe(self.time)
		end

		if self.button and not self.overlay and self.shownDay and Daily.today() > self.shownDay then
			self:rebuild()
		end
	else
		local v7 = self.time - self.modeStart

		if mode == "unlock" then
			self:updateUnlock(v7)
		elseif mode == "slam" then
			self:updateSlam(v7)
		elseif mode == "roll" then
			if self.result and (self.skip or v7 >= 1.2) then
				self:showResult(self.result)
			elseif v7 > 8 then
				self:rebuild()
			else
				self.socket:spin(v7, self.spinPool)
			end
		end
	end
end

function ReforgePanel:close()
	self:closeOverlay()
	self.mode = nil
	self.picked = nil
	self.shownOpen = nil
	self.slot = nil
	self.gun = nil
	self.justGot = nil
end

return ReforgePanel