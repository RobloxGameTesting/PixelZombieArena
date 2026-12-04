local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Plaza = require(ReplicatedStorage.Shared.Defs.Plaza)
local Reforge = require(ReplicatedStorage.Shared.Defs.Reforge)
local Character = require(script.Parent.Parent.Pixel.Character)
local Look = require(script.Parent.Parent.Look)
local PixelArt = require(script.Parent.Parent.PixelArt)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local Style = require(script.Parent.Style)

local color = Style.color

local font = Style.font

local color2 = Color3.fromRGB(22, 26, 36)

local v = { "Walker", "Runner" }

local isStudio = RunService:IsStudio()

local v2 = {
	"Seal an entrance with barricades: zombies walk around or break through",
	"Downed players get back up when the next wave starts",
	"Diamonds vanish when the match ends. Spend them!",
	"Buy your next gun slot with diamonds. It is a big power jump",
	"Bought your last gun? Keep pressing the same button to make it stronger",
	"Lay landmines where the horde comes in",
	"When everyone turns on Skip, waves keep coming nonstop",
	"A boss shows up every 10 waves",
	"Surrounded? Dash right through the zombies!",
	"Playing solo? Tap the pause button to take a break"
}

if Reforge.on() then
	table.insert(v2, "Reforge a +3 gun in Upgrades to give it a special power")
end

local v3 = { Teleporting = true, ["Returning to camp"] = true }

local LoadingScreen = {}
LoadingScreen.__index = LoadingScreen

local color3 = Color3.fromRGB(12, 14, 20)

function LoadingScreen.new(parent)
	local object = setmetatable({}, LoadingScreen)
	object.time = 0
	object.shownAt = os.clock()
	object.tipIndex = math.random(#v2)
	object.gui = Create("ScreenGui", {
		Name = "Loading",
		IgnoreGuiInset = true,
		ClipToDeviceSafeArea = false,
		SafeAreaCompatibility = Enum.SafeAreaCompatibility.None,
		ResetOnSpawn = false,
		DisplayOrder = 20,
		Parent = parent
	})

	object.bleed = Create("Frame", {
		Name = "Bleed",
		Position = UDim2.fromOffset(-400, 0),
		Size = UDim2.new(1, 800, 1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = object.gui
	}, { Create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(Color3.fromRGB(36, 44, 60), Color3.fromRGB(12, 14, 20))
		}) })

	object.bleedBottom = Create("Frame", {
		Name = "BleedBottom",
		Position = UDim2.new(0, -400, 1, 0),
		Size = UDim2.new(1, 800, 0, 400),
		BackgroundColor3 = color3,
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = object.gui
	})

	object.group = Create(
		"CanvasGroup",
		{
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			Parent = object.gui
		},
		{ Create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(Color3.fromRGB(36, 44, 60), Color3.fromRGB(12, 14, 20))
			}) }
	)

	object.gradient = object.group:FindFirstChildOfClass("UIGradient")
	object.themeCheck = 1
	object.pixel = nil
	local v4 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.46),
		Size = UDim2.fromOffset(640, 340),
		BackgroundTransparency = 1,
		Parent = object.group
	})

	object.center = v4
	object.refit = Kit.fit(Create("UIScale", { Parent = v4 }), object.gui, function()
		return object:fitSize()
	end, 16, 1.4, {})

	object.zombie = Kit.icon("zombie", {
		Name = "Zombie",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, 130),
		Size = UDim2.fromOffset(120, 120),
		Parent = v4
	})

	object.shadow = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 136),
		Size = UDim2.fromOffset(84, 14),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		Parent = v4
	}, { Create("UICorner", { CornerRadius = Style.radius.round }) })

	object.titleTop = Kit.label({
		Position = UDim2.fromOffset(0, 146),
		Size = UDim2.new(1, 0, 0, 34),
		FontFace = font.display,
		Text = "PIXEL",
		TextSize = 30,
		Outline = 3,
		Parent = v4
	})

	object.titleMain = Kit.label({
		Position = UDim2.fromOffset(0, 176),
		Size = UDim2.new(1, 0, 0, 64),
		FontFace = font.display,
		Text = "ZOMBIE ARENA",
		TextSize = 56,
		TextColor3 = color.wave,
		Outline = 3,
		Parent = v4
	})

	object.status = Kit.label({
		Position = UDim2.fromOffset(0, 252),
		Size = UDim2.new(1, 0, 0, 32),
		FontFace = font.heavy,
		Text = "Loading",
		TextSize = 22,
		Parent = v4
	})

	object.warms = {}
	object:applyTheme()

	object.tip = Kit.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -48),
		Size = UDim2.new(1, -48, 0, 26),
		FontFace = font.medium,
		TextSize = 21,
		TextColor3 = color.textDim,
		Text = "",
		Parent = object.group
	})

	object:showTip()
	object.refit()

	object.connection = RunService.RenderStepped:Connect(function(dt)
		object:update(dt)
	end)

	if isStudio then
		workspace:GetAttributeChangedSignal("LoadingPreview"):Connect(function()
			if typeof((workspace:GetAttribute("LoadingPreview"))) ~= "string" then
				object:hide()

				return
			end

			object:show("Loading")
			object:pickActor()
		end)
	end

	return object
end

function LoadingScreen:applyTheme()
	PixelArt.expecting(function()
		self:applyThemeNow()
	end)
end

function LoadingScreen:applyThemeNow()
	local pixel = PixelUi.on()

	if pixel == self.pixel then
		return
	end

	self.pixel = pixel

	self.gradient.Enabled = not pixel
	local uiGradient = self.bleed:FindFirstChildOfClass("UIGradient")
	uiGradient.Enabled = not pixel

	local v4 = pixel and not Kit.smoothText()
	local fontFace

	if pixel then
		fontFace = Style.PIXEL_FONT
	else
		fontFace = Style.normalFont.display
	end

	self.titleTop.FontFace = fontFace
	self.titleMain.FontFace = fontFace
	local status = self.status
	local fontFace2

	if v4 then
		fontFace2 = Style.PIXEL_FONT
	else
		fontFace2 = Style.normalFont.heavy
	end

	status.FontFace = fontFace2

	if self.tip then
		local tip = self.tip
		local fontFace3

		if v4 then
			fontFace3 = Style.BODY_FONT
		else
			fontFace3 = Style.normalFont.medium
		end

		tip.FontFace = fontFace3
	end

	self.zombie.Visible = not pixel
	self.shadow.Visible = not pixel
	Kit.setIcon(self.zombie, "zombie")

	if pixel and not self.logo and PixelUi.size("logo") > 0 then
		self.logo = PixelUi.image("logo", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 142),
			Parent = self.center
		})
	end

	local logo = pixel and self.logo

	if self.logo then
		local logo2 = self.logo
		logo2.Visible = logo ~= nil and logo ~= false
	end

	self.titleTop.Visible = not logo
	self.titleMain.Visible = not logo
	local v5 = not logo and 252 or 142 + logo.Size.Y.Offset + 12
	self.status.Position = UDim2.fromOffset(0, v5)
	self.barY = v5 + 42

	self.center.Size = UDim2.fromOffset(640, self.barY + 46)
	self.refit()
	local group = self.group
	local backgroundColor

	if pixel then
		backgroundColor = color2
	else
		backgroundColor = Color3.new(1, 1, 1)
	end

	group.BackgroundColor3 = backgroundColor
	self.bleed.BackgroundColor3 = self.group.BackgroundColor3
	local bleedBottom = self.bleedBottom
	local backgroundColor2 = if pixel then color2 else color3
	bleedBottom.BackgroundColor3 = backgroundColor2

	if pixel then
		self:pickActor()
	else
		self:clearActor()
	end

	if self.bar then
		self.bar:Destroy()
	end

	if pixel then
		local bar = Kit.bar({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, self.barY),
			Size = UDim2.fromOffset(360, 18),
			Color = color.primary,
			Trail = false,
			Parent = self.center
		})

		self.bar = bar.root
		self.segment = bar.fill
		self.segment.Size = UDim2.fromScale(0.3, 1)
	else
		self.bar = Kit.inset({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, self.barY),
			Size = UDim2.fromOffset(360, 14),
			Radius = Style.radius.bar,
			ClipsDescendants = true,
			Parent = self.center
		})

		self.segment = Create(
			"Frame",
			{
				Size = UDim2.fromScale(0.3, 1),
				BackgroundColor3 = color.primary,
				BorderSizePixel = 0,
				Parent = self.bar
			},
			{ Create("UICorner", { CornerRadius = Style.radius.bar }) }
		)
	end
end

function LoadingScreen:fitSize()
	local offset = self.center.Size.Y.Offset
	local y = self.gui.AbsoluteSize.Y
	local v4 = not (self.rejoin == nil) and self.rejoin.root.Visible
	local v5 = y < 500 and 10 or 48

	if self.tip then
		self.tip.Position = UDim2.new(0.5, 0, 1, -v5)
		self.tip.Visible = not v4
	end

	local v6 = not (v4 and self.status) and 0 or math.max(0, self.status.Position.Y.Offset + 116 + 52 - offset)

	local v7 = v4 and 16 or v5 + 26 + 6
	local v8 = 0.54 * y - v7
	local v9 = not (v8 > 0) and 1 or v8 / (offset / 2 + v6)
	return Vector2.new(640, (math.max(offset + v6, (y - 32) / v9)))
end

function LoadingScreen:showTip()
	self.tip.Text = `Tip: {v2[self.tipIndex]}`
end

function LoadingScreen:update(p: number)
	if not self.gui.Enabled then
		return
	end

	self.time += p
	local time = self.time
	self.themeCheck -= p

	if self.themeCheck <= 0 then
		self.themeCheck = 1
		self:applyTheme()
	end

	if self.actor then
		self:updateActor(p)
	end

	if not self.pixel then
		local v4 = math.abs((math.sin(time * 4)))
		self.zombie.Position = UDim2.new(0.5, 0, 0, 130 - v4 * 22)
		self.zombie.Rotation = math.sin(time * 4) * 6
	end

	local midpoint = (math.sin(time * 2.4) + 1) / 2
	self.segment.Position = UDim2.fromScale(midpoint * 0.7, 0)
	self.status.Text = (self.statusText or "Loading") .. string.rep(".", math.floor(time * 3) % 4)

	if time % 4 < p then
		self.tipIndex = self.tipIndex % #v2 + 1
		self:showTip()
	end
end

function LoadingScreen:show(p: string?)
	local v4 = self.gui.Enabled and not self.fading

	if self.fading then
		self.fading:Cancel()
	end

	self.fading = nil
	self.group.GroupTransparency = 0
	self.bleed.BackgroundTransparency = 0
	self.bleedBottom.BackgroundTransparency = 0
	self.gui.Enabled = true

	if not v4 then
		self.shownAt = os.clock()
		self:hideRejoin()
	end

	self:applyTheme()

	if self.pixel and not v4 then
		self:pickActor()
	end

	self:setStatus(p)
end

function LoadingScreen:sheetReady(p, p2: string)
	local sheet = p.data.sheets[p2]

	if not sheet then
		return false
	end

	if sheet.editable then
		return true
	end

	local v4 = self.warms[p2]

	if not v4 then
		local size = sheet.size or { 1, 1 }
		v4 = Create("ImageLabel", {
			Name = "ActorArt",
			Size = UDim2.fromOffset(2, 2),
			BackgroundTransparency = 1,
			Image = sheet.image,
			ImageRectOffset = Vector2.new(size[1] - 1, size[2] - 1),
			ImageRectSize = Vector2.new(1, 1),
			Parent = self.group
		})

		self.warms[p2] = v4
	end

	return v4.IsLoaded
end

function LoadingScreen:clearActor()
	local actor = self.actor

	if not actor then
		return
	end

	if actor.character then
		actor.character:destroy()
	end

	actor.stand:Destroy()
	self.actor = nil
end

function LoadingScreen:pickActor()
	self:clearActor()
	local Shared = Sprites.shared()
	local v4 = {}

	for _, zombie in v do
		if Shared:get(`zombie_{zombie}`) then
			table.insert(v4, { zombie = zombie })
		end
	end

	if Shared.data.charPoses then
		for _, npc in Plaza.npcs do
			table.insert(v4, { look = npc.look })
		end

		if Look.isLoaded() then
			for _ = 1, 3 do
				table.insert(v4, { look = Look.get() })
			end
		end
	end

	local loadingPreview = isStudio and workspace:GetAttribute("LoadingPreview")

	if loadingPreview == "zombie" or loadingPreview == "npc" or loadingPreview == "me" then
		local v5 = {}

		for k, v6 in v4 do
			local v7

			if v6.look == nil then
				v7 = false
			else
				v7 = #v4 - (Look.isLoaded() and 3 or 0) < k
			end

			if (v6.zombie and "zombie" or v7 and "me" or "npc") == loadingPreview then
				table.insert(v5, v6)
			end
		end

		if #v5 > 0 then
			v4 = v5
		end
	end

	if #v4 == 0 then
		return
	end

	local v5 = v4[math.random(#v4)]
	local v6 = Create("Frame", {
		Name = "Actor",
		Position = UDim2.new(0.5, 0, 0, 130),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = self.center
	})

	local actor = {
		stand = v6,
		sheets = {},
		shown = false,
		phase = math.random() * 3.141592653589793 * 2,
		time = 0
	}

	if v5.zombie then
		local sprite = Shared:get(`zombie_{v5.zombie}`)
		actor.sprite = sprite
		actor.sheets[sprite.sheet] = true
		local shadowSprite = Shared:get(`zombie_{v5.zombie}_shadow`)

		if shadowSprite then
			actor.shadowSprite = shadowSprite
			actor.shadow = Create("ImageLabel", {
				BackgroundTransparency = 1,
				ResampleMode = Enum.ResamplerMode.Pixelated,
				ImageTransparency = 0.6,
				Parent = v6
			})

			actor.sheets[shadowSprite.sheet] = true
		end

		actor.label = Create("ImageLabel", {
			BackgroundTransparency = 1,
			ResampleMode = Enum.ResamplerMode.Pixelated,
			ZIndex = 2,
			Parent = v6
		})

		actor.px = 3
		actor.frame = 0
		PixelUi.follow(v6, function(p: number)
			actor.px = math.max(1, (math.round(p * 3))) / p
			actor.frame = 0
		end)
	else
		actor.character = Character.bind(Shared).newUi(v6, v5.look, 132)
		actor.character:setFacing(1)
		actor.walking = math.random() < 0.5

		for _, layer in actor.character.layers do
			if layer.sprite then
				actor.sheets[layer.sprite.sheet] = true
			end
		end
	end

	self.actor = actor
	self:updateActor(0)
end

local function placeZombie(p, sheets, data, p2: number, px: number)
	local frame = data.frames[(p2 - 1) % #data.frames + 1]
	local v4 = sheets[data.sheet]

	if v4.content then
		p.ImageContent = v4.content
	else
		p.Image = v4.image
	end

	p.ImageRectOffset = Vector2.new(frame[1], frame[2])
	p.ImageRectSize = Vector2.new(frame[3], frame[4])
	p.Size = UDim2.fromOffset(frame[3] * px, frame[4] * px)
	p.Position = UDim2.fromOffset(-math.round(data.anchor[1]) * px, -math.round(data.anchor[2]) * px)
end

function LoadingScreen:updateActor(p: number)
	local actor = self.actor
	local Shared = Sprites.shared()

	if not actor.shown then
		local v4 = true

		for k in actor.sheets do
			if not self:sheetReady(Shared, k) then
				v4 = false
			end
		end

		if not v4 then
			return
		end

		actor.shown = true
		actor.stand.Visible = true
	end

	actor.time += p

	if actor.character then
		if not actor.walking then
			actor.character:setPose(Character.idlePose(actor.time))

			return
		end

		actor.phase = (actor.phase + p * 12) % 6.283185307179586
		actor.character:setPose(Character.walkPose(actor.phase))
	else
		local sprite = actor.sprite
		local frame = math.floor(actor.time * (sprite.fps or 6)) % #sprite.frames + 1

		if frame ~= actor.frame then
			actor.frame = frame
			placeZombie(actor.label, Shared.data.sheets, sprite, frame, actor.px)

			if actor.shadow then
				placeZombie(actor.shadow, Shared.data.sheets, actor.shadowSprite, 1, actor.px)
			end
		end
	end
end

function LoadingScreen:setStatus(statusText: string?)
	self.statusText = statusText
	self.status.Text = statusText or "Loading"
end

function LoadingScreen.isUp(p)
	return p.gui.Enabled and not p.fading
end

function LoadingScreen.isTeleporting(p): boolean
	return v3[p.statusText or ""] == true
end

function LoadingScreen:showRejoin(onClick)
	local offset = self.status.Position.Y.Offset

	if self.rejoin then
		self.rejoin.root.Visible = true
		self.rejoinNote.Visible = true
	else
		self.rejoinNote = Kit.label({
			Position = UDim2.fromOffset(0, offset + 84),
			Size = UDim2.new(1, 0, 0, 26),
			FontFace = font.medium,
			TextSize = 19,
			TextColor3 = color.textDim,
			Text = "Taking too long? Try joining again.",
			Fit = 12,
			Parent = self.center
		})

		self.rejoin = Kit.button({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, offset + 116),
			Size = UDim2.fromOffset(200, 52),
			Kind = "primary",
			Text = "Rejoin",
			TextSize = 24,
			OnClick = onClick,
			Parent = self.center
		})
	end

	self.refit()
end

function LoadingScreen:hideRejoin()
	if self.rejoin and self.rejoin.root.Visible then
		self.rejoin.root.Visible = false
		self.rejoinNote.Visible = false
		self.refit()
	end
end

function LoadingScreen:hide()
	if not self.gui.Enabled or self.fading then
		return
	end

	self:hideRejoin()
	local tween = Kit.tween(self.group, 0.35, { GroupTransparency = 1 })
	Kit.tween(self.bleed, 0.35, { BackgroundTransparency = 1 })
	Kit.tween(self.bleedBottom, 0.35, { BackgroundTransparency = 1 })
	self.fading = tween
	tween.Completed:Connect(function()
		if self.fading == tween then
			self.fading = nil
			self.gui.Enabled = false
		end
	end)
end

return LoadingScreen