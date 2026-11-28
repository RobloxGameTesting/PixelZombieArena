local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local PetFollow = require(script.Parent.Parent.PetFollow)
local GuiShown = require(script.Parent.Parent.Util.GuiShown)
local PixelArt = require(script.Parent.Parent.PixelArt)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local Style = require(script.Parent.Style)

local PetArt = {}

local color = Color3.fromRGB(18, 15, 28)
local color2 = Color3.fromRGB(34, 30, 50)
local color3 = Color3.fromRGB(70, 64, 96)

local v = { Kitsune = "fx_pet_foxfire" }
local v2 = {
	{ 0.3, 0.2 },
	{ 0.86, 0.3 }
}

local v3 = {
	Shadow = { color = Color3.fromRGB(176, 92, 255), size = 1.05, y = 0.56 }
}

local v4 = {}
local v5 = {}
local v6 = {}

local function flowSequence(p: number, p2: number)
	local colorSequenceKeypoints = {}

	for i = 0, 7 do
		local v7 = i / 7
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(v7, Color3.fromHSV((p + v7 * 0.8) % 1, p2, 1)))
	end

	return ColorSequence.new(colorSequenceKeypoints)
end

local heartbeatConnection = nil
local v7 = -1

local check = GuiShown.check
local function startFires() -- 3 equivalent calls inferred from this helper
	if heartbeatConnection then
		return
	end

	local total = 0
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		total += dt
		GuiShown.newFrame()

		for i = #v4, 1, -1 do
			local v8 = v4[i]
			local label = v8.label

			if label.Parent then
				if check(label) then
					local frame = math.floor(total * 7 + v8.phase) % v8.frames + 1

					if frame ~= v8.frame then
						v8.frame = frame
						PixelUi.paint(label, v8.sprite, frame)
					end
				end
			else
				table.remove(v4, i)
			end
		end

		local imageTransparency = math.sin(total * 1.6) * 0.1 + 0.42

		for i = #v5, 1, -1 do
			local v8 = v5[i]

			if v8.Parent then
				if check(v8) then
					v8.ImageTransparency = imageTransparency
				end
			else
				table.remove(v5, i)
			end
		end

		local v8 = math.floor(total * 12)

		if v8 ~= v7 then
			v7 = v8
			local v9 = v8 / 12 / 3 % 1

			for i = #v6, 1, -1 do
				local v10 = v6[i]

				if v10.gradient.Parent then
					if check(v10.gradient.Parent) then
						v10.gradient.Color = flowSequence(v9, v10.saturation)
					end
				else
					table.remove(v6, i)
				end
			end
		end

		if #v4 == 0 and #v5 == 0 and #v6 == 0 and heartbeatConnection then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end
	end)
end

local v8 = {
	Camp = { shell = Color3.fromRGB(242, 230, 200), spots = Color3.fromRGB(143, 207, 106) },
	Moon = {
		shell = Color3.fromRGB(40, 52, 120),
		spots = Color3.fromRGB(255, 236, 150),
		spots2 = Color3.fromRGB(200, 214, 255)
	},
	Star = {
		shell = Color3.fromRGB(59, 42, 106),
		spots = Color3.fromRGB(255, 79, 216),
		spots2 = Color3.fromRGB(62, 240, 255)
	}
}

local v9 = {
	{ -0.22, -0.12, 0.2 },
	{ 0.2, 0.22, 0.24 },
	{ 0.06, -0.42, 0.13 }
}

local color4 = Color3.fromRGB(255, 213, 74)
local color5 = Color3.new(1, 1, 1)

PetArt.RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 96, 96)),
	ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 172, 64)),
	ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 232, 84)),
	ColorSequenceKeypoint.new(0.6, Color3.fromRGB(112, 222, 112)),
	ColorSequenceKeypoint.new(0.8, Color3.fromRGB(96, 182, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(184, 124, 255))
})

function PetArt:paintGrade(p: number, color6: Color3?)
	local v10

	if p == 1 then
		v10 = color4
	elseif p >= 2 then
		v10 = color5
	else
		v10 = color6 or color5
	end

	if self:IsA("TextLabel") or self:IsA("TextButton") then
		self.TextColor3 = v10
	elseif self:IsA("ImageLabel") then
		self.ImageColor3 = v10
	elseif self:IsA("UIStroke") then
		self.Color = v10
	end

	local gradeFlow = self:FindFirstChild("GradeFlow")

	if p >= 2 then
		if not (gradeFlow and gradeFlow:IsA("UIGradient")) then
			local saturation = (self:IsA("TextLabel") or self:IsA("TextButton")) and 0.5 or 0.75
			local gradient = Create("UIGradient", {
				Name = "GradeFlow",
				Color = flowSequence(0, saturation),
				Parent = self
			})
			table.insert(v6, { gradient = gradient, saturation = saturation })
			startFires() -- inferred equivalent call
		end
	elseif gradeFlow then
		gradeFlow:Destroy()
	end
end

local v10 = nil
function PetArt.sprites()
	if not PixelArt.enabled() then
		return nil
	end

	if not v10 then
		local Sprites = require(script.Parent.Parent.Pixel.Sprites)
		v10 = Sprites.shared()
	end

	return v10
end

local function pxPerWorld(size: number) -- 1 equivalent call inferred from this helper
	local v11 = size / 48
	local sprites = PetArt.sprites()
	local unit = sprites and sprites.unit or 0

	if not (unit > 0) then
		return v11
	end

	local v12 = math.floor(v11 * unit)

	if v12 < 2 then
		return v11
	end

	return v12 / unit
end

function PetArt.figure(instance)
	local size = instance.Size or 96
	local v11 = Create("Frame", {
		AnchorPoint = instance.AnchorPoint or Vector2.zero,
		Position = instance.Position or UDim2.new(),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		ZIndex = instance.ZIndex or 1,
		Parent = instance.Parent
	})
	local v12 = pxPerWorld(size) -- inferred equivalent call
	local previewLayer = PetFollow.previewLayer(v11, v12)

	local v13 = size / v12 / 2
	local v14 = size / v12 * (11 / 12)
	local uiScale = previewLayer:FindFirstChildOfClass("UIScale")
	local pet = PetFollow.new(previewLayer, PetArt.sprites())
	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 11 / 12),
		Size = UDim2.fromScale(0.66, 0.54),
		BackgroundColor3 = color2,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = (instance.ZIndex or 1) + 1,
		Parent = v11
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0.45, 0) }),
		Create("UIStroke", { Color = color3, Thickness = 2 })
	})

	for i = -1, 1, 2 do
		Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(i * 0.28 + 0.5, 0.14),
			Size = UDim2.fromScale(0.22, 0.32),
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			ZIndex = parent.ZIndex,
			Parent = parent
		}, { Create("UIStroke", { Color = color3, Thickness = 2 }) })
	end

	Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = Style.font.display,
		Text = "?",
		TextSize = math.max(12, (math.floor(size * 0.3))),
		TextColor3 = color3,
		ZIndex = parent.ZIndex + 1,
		Parent = parent
	})

	local v15 = { holder = v11, pet = pet, time = 0 }

	local v16 = false
	local grounded = instance.Grounded == true
	local v17 = v13
	local v18 = 0
	local v19 = false
	local function place() -- 4 equivalent calls inferred from this helper
		local v20 = v16 and 48 or size / v12
		local v21, v22

		if not (v16 or grounded) then
			v21, v22 = pet:paintedCenter(v19)
		end

		v17 = v20 / 2

		if v21 and v22 then
			v18 = v21
			v14 = v20 / 2 - v22
		else
			v18 = 0
			v14 = v20 * (11 / 12)
		end

		v13 = v17 - v18
	end
	local v20 = nil

	local function setGlow(data)
		if data and not v20 then
			v20 = Create("ImageLabel", {
				Name = "PetGlow",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://118262863980014",
				ImageTransparency = 0.42,
				ZIndex = 0,
				Parent = v11
			})

			table.insert(v5, v20)
			startFires() -- inferred equivalent call
		end

		if v20 then
			v20.Visible = data ~= nil

			if data then
				v20.ImageColor3 = data.color
				v20.Size = UDim2.fromScale(data.size, data.size)
				v20.Position = UDim2.fromScale(0.5, data.y)
			end
		end
	end
	local v21 = {}
	local v22 = nil

	local function setFires(sprite: string?)
		if sprite and sprite ~= v22 and PixelUi.on() then
			for _, v23 in v21 do
				v23.label:Destroy()
			end

			table.clear(v21)
			v22 = sprite
			local frames = PixelUi.frames(sprite)

			for k, v23 in v2 do
				local label = Create("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(v23[1], v23[2]),
					Size = UDim2.fromScale(7 / 24, 0.375),
					BackgroundTransparency = 1,
					ZIndex = (instance.ZIndex or 1) + 1,
					Parent = v11
				})

				if PixelUi.art(label, sprite) then
					local v24 = {
						label = label,
						phase = k * 1.5,
						frames = math.max(frames, 1),
						sprite = sprite
					}
					table.insert(v21, v24)
					table.insert(v4, v24)
				else
					label:Destroy()
				end
			end

			if #v21 > 0 then
				startFires() -- inferred equivalent call
			end
		end

		for _, v23 in v21 do
			v23.label.Visible = sprite ~= nil
		end
	end
	function v15.set(p: string?, p2, flag: boolean?, flag2: boolean?)
		local grade = Pets.gradeOf(p2)
		parent.Visible = flag == true
		local v23

		if not flag then
			v23 = p
		end

		pet:setPet(v23, grade, flag2)
		local v24

		if p and not flag then
			v24 = v[p]
		end

		setFires(v24)
		local v25

		if p and not flag then
			v25 = v3[p]
		end

		setGlow(v25)
		pet:setDepth(v11.ZIndex)
		place() -- inferred equivalent call
		v15.drawn = false
	end

	function v15.fit(p: number)
		local sprites = PetArt.sprites()
		local unit = sprites and sprites.unit or 0

		if unit <= 0 or p <= 0 or not uiScale then
			return
		end

		local scale = p / unit
		uiScale.Scale = scale
		v11.Size = UDim2.fromOffset(48 * scale, 48 * scale)
		v16 = true
		place() -- inferred equivalent call
		v15.drawn = false
	end
	function v15.draw(p: number, p2: number, value: string?, value2: number?)
		if v19 and value ~= "icon" then
			v19 = false
			place() -- inferred equivalent call
		end

		local v23

		if (value2 or 1) < 0 then
			v23 = v17 + v18
		else
			v23 = v13
		end

		pet:preview(p, p2, v23, v14, value or "idle", value2)
		v15.drawn = true
	end

	function v15.still()
		if not v15.drawn then
			if not v19 then
				v19 = true
				place() -- inferred equivalent call
			end

			v15.draw(0, 0, "icon", 1)
		end
	end
	function v15.hop()
		pet:hop()
	end
	function v15.destroy()
		pet:destroy()
		v11:Destroy()
	end
	return v15
end

local function placeholderEgg(instance, p: string, clipsDescendants: boolean)
	local v11 = v8[p] or v8.Camp
	local zIndex = instance.ZIndex
	local parent = Create("Frame", {
		Name = "EggArt",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.96),
		Size = UDim2.fromScale(0.8, clipsDescendants and 0.5 or 0.92),
		BackgroundTransparency = 1,
		ClipsDescendants = clipsDescendants,
		ZIndex = zIndex,
		Parent = instance
	})

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromScale(0.86, clipsDescendants and 1.84 or 1),
		BackgroundColor3 = v11.shell,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Parent = parent
	}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }), Create("UIStroke", {
			Color = color,
			Thickness = 3
		}) })

	if clipsDescendants then
		Create("Frame", {
			Size = UDim2.new(1, 0, 0, 6),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = zIndex + 1,
			Parent = parent
		})
	end

	for k, v12 in v9 do
		local v13 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(
				0.5 + v12[1],
				0.5 + v12[2] * (clipsDescendants and 0.55 or 1) + (clipsDescendants and 0.22 or 0)
			),
			Size = UDim2.fromScale(v12[3], v12[3] * 0.8 * (clipsDescendants and 0.55 or 1)),
			BackgroundColor3 = 0,
			BorderSizePixel = 0,
			ZIndex = 0,
			Parent = 0
		}
		local backgroundColor

		if k == 2 and v11.spots2 then
			backgroundColor = v11.spots2
		else
			backgroundColor = v11.spots
		end

		v13.BackgroundColor3 = backgroundColor

		v13.ZIndex = zIndex + 1
		v13.Parent = parent2
		Create("Frame", v13, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
	end
end

function PetArt:paintEgg(value: string, flag: boolean?): boolean
	local eggArt = self:FindFirstChild("EggArt")

	if eggArt then
		eggArt:Destroy()
	end

	local egg = Pets.eggOf(value)
	local v11 = string.sub(value, 1, 5) == "Star:"
	local v12 = not egg and (v11 and "egg_Star" or "egg_Camp") or egg.icon
	local v13

	if flag then
		v13 = `{v12}_open`
	else
		v13 = v12
	end

	if PixelUi.art(self, v13) then
		return true
	end

	if not flag and Kit.hasIcon(v12) then
		Kit.setIcon(self, v12)
		return false
	end

	self.Image = ""

	if flag then
		return false
	end

	placeholderEgg(self, not egg and (v11 and "Star" or "Camp") or egg.kind, flag == true)
	return false
end

function PetArt.egg(p: string, instance)
	local create = Create("ImageLabel", {
		AnchorPoint = instance.AnchorPoint or Vector2.zero,
		Position = instance.Position or UDim2.new(),
		Size = instance.Size,
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = instance.ZIndex or 1,
		LayoutOrder = instance.LayoutOrder or 0,
		Parent = instance.Parent
	})

	PetArt.paintEgg(create, p, false)
	return create
end

function PetArt:drawPet(p: string)
	self.Image = ""
	local petFigure = self:FindFirstChild("PetFigure")

	if petFigure then
		petFigure:Destroy()
	end

	local size = math.min(self.Size.X.Offset, self.Size.Y.Offset)
	local figure = PetArt.figure({ Size = size, ZIndex = self.ZIndex, Parent = self })

	figure.holder.Name = "PetFigure"
	figure.set(p, false, false)
	figure.still()
end

function PetArt.series(id: string)
	local egg = Pets.eggOf(id)
	local color6

	if egg and egg.kind == "Star" then
		color6 = Color3.fromRGB(190, 120, 255)
	elseif egg and egg.kind == "Moon" then
		color6 = Color3.fromRGB(170, 196, 255)
	else
		color6 = Color3.fromRGB(150, 220, 120)
	end

	local v11 = {
		id = id,
		name = not egg and "Egg" or egg.name,
		tint = color6,
		openScale = 1,
		openOffset = Vector2.zero,
		soundPitch = 1.15,
		againVerb = "Hatch",
		byItem = {}
	}

	function v11.paint(p, flag: boolean)
		return PetArt.paintEgg(p, id, flag)
	end

	function v11.artName()
		return if egg then egg.icon else "egg_Camp"
	end

	function v11.infoOf(p)
		local v12 = Pets.byId[p.id]
		local v13 = { kind = "pet", id = p.id }
		local name = if v12 then v12.name else p.id
		return v13, { name = name }, Pets.rarityOf(p.id)
	end

	function v11.drawItem(p, p2)
		PetArt.drawPet(p, p2.id)
	end
	function v11.dupeText(): string
		return "+1"
	end

	function v11.extraText(p: number)
		return `+{p} extra {p == 1 and "pet" or "pets"} (merge {Pets.mergeCount} for Gold)`
	end

	return v11
end

return PetArt