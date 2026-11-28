local Create = require(script.Parent.Parent.UI.Create)
local InputMode = require(script.Parent.Parent.InputMode)
local Kit = require(script.Parent.Parent.UI.Kit)
local Style = require(script.Parent.Parent.UI.Style)

local color = Style.color

local vector2 = Vector2.new(0.32, 0.12)

local vector2_2 = Vector2.new(10, -26)

local vector2_3 = Vector2.new(440, 100)

local ShootHint = {}
ShootHint.__index = ShootHint

function ShootHint.new(matchView, value: number?)
	local object = setmetatable({}, ShootHint)
	object.matchView = matchView
	object.wave = 0
	object.upToWave = value or 1
	object.done = false
	object.again = false
	object.seenFor = 0
	object.checkTimer = 0
	object.visible = false
	object.time = 0
	object.root = nil
	object.mode = nil
	object.stopInput = InputMode.onChanged(function()
		if object.visible then
			object:build()
		end
	end)
	return object
end

function ShootHint:onWave(wave: number)
	self.wave = wave

	if not self:inWaves() then
		self:hide()
	end
end

function ShootHint:inWaves(): boolean
	return self.wave >= 1 and self.wave <= self.upToWave
end

function ShootHint:rearm()
	if not self:inWaves() then
		return
	end

	self.done = false
	self.again = true
	self.seenFor = 0
end

function ShootHint:modeNow(): string
	if InputMode.isGamepad() then
		return "pad"
	end

	return if Kit.isTouch() then "touch" else "mouse"
end

function ShootHint:enemyOnScreen(): boolean
	for _, view in self.matchView.enemies.views do
		if view.onScreen then
			return true
		end
	end

	return false
end

function ShootHint:build()
	if self.root then
		self.root:Destroy()
		self.root = nil
	end

	local root = self.matchView.hud.root
	local modeNow = self:modeNow()
	local fire = self.matchView.controls.fire
	self.mode = modeNow
	self.hand = nil
	self.ring = nil
	self.ringScale = nil
	self.mouseButton = nil
	self.glyphScale = nil
	local v = Create("Frame", {
		Name = "ShootHint",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 22,
		Parent = root
	})

	self.root = v

	if modeNow == "touch" and fire then
		local v2 = -(fire.right + fire.size / 2)
		local v3 = -(fire.bottom + fire.size / 2)
		local v4 = Create("Frame", {
			Name = "Ring",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, v2, 1, v3),
			Size = UDim2.fromOffset(fire.size + 16, fire.size + 16),
			BackgroundTransparency = 1,
			ZIndex = 22,
			Parent = v
		}, {
			Create("UICorner", { CornerRadius = Style.radius.round }),
			Create("UIStroke", { Color = color.guide, Thickness = 6 })
		})

		self.ring = v4
		self.ringScale = Create("UIScale", { Parent = v4 })
		self.handAt = Vector2.new(v2 + vector2_2.X, v3 + vector2_2.Y)
		self.hand = Kit.icon("tap", {
			Name = "Hand",
			AnchorPoint = vector2,
			Position = UDim2.new(1, self.handAt.X, 1, self.handAt.Y),
			Size = UDim2.fromOffset(110, 110),
			ZIndex = 23,
			Parent = v
		})

		Kit.label({
			Name = "Text",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(1, v2 + -60, 1, -(fire.bottom + fire.size + 18)),
			Size = UDim2.fromOffset(360, 56),
			FontFace = Style.font.display,
			Text = "HOLD to shoot",
			TextSize = 44,
			TextColor3 = color.guide,
			Outline = 3,
			Fit = 24,
			ZIndex = 23,
			Parent = v
		})
	else
		local inset = Kit.inset({
			Name = "Panel",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0.5, 110),
			Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y),
			BackgroundTransparency = 0.15,
			ZIndex = 22,
			Parent = v
		})

		Create("UIStroke", { Color = color.guide, Thickness = 3, Parent = inset })
		local parent = Create("Frame", {
			Name = "Art",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 22, 0.5, 0),
			Size = UDim2.fromOffset(70, 86),
			BackgroundTransparency = 1,
			ZIndex = 23,
			Parent = inset
		})

		if modeNow == "pad" then
			local image = InputMode.image(InputMode.PAD.fire)
			local parent2

			if image == "" then
				parent2 = Kit.label({
					Name = "Glyph",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(70, 70),
					FontFace = Style.font.display,
					Text = InputMode.shortName(InputMode.PAD.fire),
					TextSize = 40,
					Outline = 2,
					ZIndex = 24,
					Parent = parent
				})
			else
				parent2 = Create("ImageLabel", {
					Name = "Glyph",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(70, 70),
					BackgroundTransparency = 1,
					Image = image,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 24,
					Parent = parent
				})
			end

			self.glyphScale = Create("UIScale", { Parent = parent2 })
		else
			local parent2 = Create("Frame", {
				Name = "Mouse",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(58, 84),
				BackgroundColor3 = Color3.fromRGB(235, 238, 245),
				ZIndex = 24,
				Parent = parent
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 26) }),
				Create("UIStroke", { Color = color.panelEdge, Thickness = 3 })
			})

			self.mouseButton = Create("Frame", {
				Name = "Left",
				Position = UDim2.fromOffset(3, 3),
				Size = UDim2.fromOffset(25, 34),
				BackgroundColor3 = color.guide,
				ZIndex = 25,
				Parent = parent2
			}, { Create("UICorner", { CornerRadius = UDim.new(0, 22) }) })

			Create("Frame", {
				Name = "Split",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 2),
				Size = UDim2.fromOffset(3, 36),
				BackgroundColor3 = color.panelEdge,
				BorderSizePixel = 0,
				ZIndex = 26,
				Parent = parent2
			})

			Create("Frame", {
				Name = "Line",
				Position = UDim2.fromOffset(2, 37),
				Size = UDim2.new(1, -4, 0, 3),
				BackgroundColor3 = color.panelEdge,
				BorderSizePixel = 0,
				ZIndex = 26,
				Parent = parent2
			})
		end

		Kit.label({
			Name = "Text",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 110, 0.5, 0),
			Size = UDim2.new(1, -126, 0, 60),
			FontFace = Style.font.display,
			Text = modeNow == "pad" and "Hold to shoot" or "Hold LEFT CLICK",
			TextSize = 40,
			TextColor3 = color.guide,
			TextXAlignment = Enum.TextXAlignment.Left,
			Outline = 3,
			Fit = 22,
			ZIndex = 24,
			Parent = inset
		})
	end
end

function ShootHint:show()
	if self.visible then
		return
	end

	self.visible = true
	self.time = 0
	self:build()
	self.matchView:sendRequest("GuideLog", "ShootHint")
end

function ShootHint:hide()
	if not self.visible then
		return
	end

	self.visible = false

	if self.root then
		self.root:Destroy()
		self.root = nil
	end
end

function ShootHint:update(p: number)
	if self.done then
		return
	end

	local matchView = self.matchView

	if matchView.localPlayer.firing then
		self.done = true
		self:hide()
	elseif self.visible then
		if matchView.me.downed or not self:inWaves() then
			self:hide()
			return
		end

		self.time += p
		local v = math.max(0, (math.sin(self.time * 2.4 * 3.141592653589793 * 2)))

		if self.hand then
			self.hand.Position = UDim2.new(1, self.handAt.X, 1, self.handAt.Y + v * 12)
			self.ringScale.Scale = (math.sin(self.time * 5) * 0.5 + 0.5) * 0.18 + 1
			self.ring.UIStroke.Transparency = v * 0.5 + 0.15
		end

		if self.mouseButton then
			self.mouseButton.BackgroundTransparency = (math.sin(self.time * 5) * 0.5 + 0.5) * 0.5
		end

		if self.glyphScale then
			self.glyphScale.Scale = 1 - v * 0.12
		end
	else
		if not self:inWaves() or matchView.me.downed then
			return
		end

		if self.again then
			self.again = false
			self:show()
		else
			self.checkTimer -= p

			if self.checkTimer > 0 then
				return
			end

			self.checkTimer = 0.25

			if self:enemyOnScreen() then
				self.seenFor += 0.25

				if self.seenFor >= 3 then
					self:show()
				end
			end
		end
	end
end

function ShootHint:destroy()
	self.stopInput()
	self.done = true
	self:hide()
end

return ShootHint