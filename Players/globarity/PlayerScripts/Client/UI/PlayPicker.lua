local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Style)

local font = Style.font

local touch = Kit.isTouch()
local v = touch and 14 or 24
local v2 = touch and 20 or 28
local v3 = touch and 88 or 154
local v4 = Vector2.new(168, 130).Y * 3
local textSize = touch and 62 or 72
local vector2 = Vector2.new(v * 2 + 1024 + v2, v * 2 + 56 + v4 + v3)
local color = Color3.fromRGB(12, 10, 18)
local color2 = Color3.fromRGB(255, 228, 90)
local color3 = Color3.fromRGB(26, 30, 44)

local v5 = {
	{
		id = "Survival",
		name = "SURVIVE",
		scene = "play_Survive",
		tint = Color3.fromRGB(72, 244, 98)
	},
	{ id = "Raid", name = "RAID", scene = "play_Raid", tint = Color3.fromRGB(255, 72, 72) }
}

local PlayPicker = {}
PlayPicker.__index = PlayPicker

function PlayPicker.new(p, lobbyView)
	local object = setmetatable({}, PlayPicker)
	object.lobbyView = lobbyView
	object.shop = ShopParts.window(p, {
		Name = "PlayPicker",
		Title = "CHOOSE A MODE",
		Icon = "play",
		Size = vector2,
		Money = false,
		Compact = Kit.compact(),
		Connections = lobbyView.connections,
		OnClose = function()
			object:close()
		end
	})

	if object.shop.window.title then
		object.shop.window.title.TextSize = 32
	end

	local body = object.shop.body

	local v6 = v4 + v3

	for k, v7 in v5 do
		object:createCard(body, v7, k, 512, v6)
	end

	return object
end

function PlayPicker:createCard(parent, data, p: number, p2: number, p3: number)
	local parent2 = Create("TextButton", {
		Name = data.id .. "Card",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v + (p - 1) * (p2 + v2) + p2 / 2, v + p3 / 2),
		Size = UDim2.fromOffset(p2, p3),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		SelectionOrder = p - 2,
		Parent = parent
	})

	local create = Create("UIStroke", {
		Color = color,
		Thickness = 4,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent2
	})

	local v6 = {}

	for i = 1, 2 do
		local parent3 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, i * 10 + 8, 1, i * 10 + 8),
			BackgroundTransparency = 1,
			ZIndex = 0,
			Parent = parent2
		})

		v6[i] = Create("UIStroke", {
			Color = color2,
			Thickness = 5,
			Transparency = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = parent3
		})
	end

	local create2 = Create("UIScale", { Parent = parent2 })

	self:drawScene(Create("Frame", {
		Size = UDim2.new(1, 0, 0, v4),
		BackgroundColor3 = color3,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
		Parent = parent2
	}), data, p2)

	local parent3 = Create("Frame", {
		Position = UDim2.fromOffset(0, v4),
		Size = UDim2.new(1, 0, 1, -v4),
		BackgroundColor3 = data.tint,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
		Parent = parent2
	})

	self:drawBand(parent3, data)
	Create("Frame", {
		Size = UDim2.new(1, 0, 0, 4),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = parent3
	})

	Kit.label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.new(1, -32, 0, (math.floor(textSize * 1.25))),
		FontFace = font.display,
		TextSize = textSize,
		Fit = 40,
		Text = data.name,
		Outline = 4,
		ZIndex = 4,
		Parent = parent3
	})

	local function hover(flag: boolean)
		Kit.tween(create2, 0.12, {
			Scale = flag and 1.04 or 1
		})
		local color4 = if flag then color2 else color
		create.Color = color4
		create.Thickness = flag and 5 or 4

		for k, v7 in v6 do
			v7.Transparency = not flag and 1 or 0.35 + k * 0.2
		end
	end
	parent2.MouseEnter:Connect(function()
		hover(true)
	end)
	parent2.MouseLeave:Connect(function()
		Kit.tween(create2, 0.12, { Scale = 1 })
		create.Color = color
		create.Thickness = 4

		for _, v7 in v6 do
			v7.Transparency = 1
		end
	end)
	parent2.SelectionGained:Connect(function()
		Kit.tween(create2, 0.12, { Scale = 1.04 })
		create.Color = color2
		create.Thickness = 5

		for k, v7 in v6 do
			v7.Transparency = 0.35 + k * 0.2
		end
	end)
	parent2.SelectionLost:Connect(function()
		Kit.tween(create2, 0.12, { Scale = 1 })
		create.Color = color
		create.Thickness = 4

		for _, v7 in v6 do
			v7.Transparency = 1
		end
	end)
	parent2.MouseButton1Down:Connect(function()
		Kit.tween(create2, 0.12, { Scale = 1.04 })
		create.Color = color2
		create.Thickness = 5

		for k, v7 in v6 do
			v7.Transparency = 0.35 + k * 0.2
		end
	end)
	parent2.Activated:Connect(function()
		Sounds.play("UIClick")
		self:pick(data.id)
	end)
end

function PlayPicker:drawScene(instance, p, p2: number)
	local parent = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(200, 200),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		ResampleMode = Enum.ResamplerMode.Pixelated,
		ZIndex = 2,
		Parent = instance
	})

	if PixelUi.sprite(p.scene) then
		local size, v6 = PixelUi.size(p.scene)
		PixelUi.paint(parent, p.scene)
		parent.Size = UDim2.fromOffset(size * 3, v6 * 3)

		local create = Create("UIScale", { Parent = parent })
		local function snap() -- 1 equivalent call inferred from this helper
			local v7 = instance.AbsoluteSize.X / p2

			if v7 > 0 then
				local v8 = 3 * v7
				create.Scale = not (v8 >= 2.5) and 1 or math.floor(v8 + 0.5) / v8
			end
		end
		instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(snap)
		snap() -- inferred equivalent call
	elseif p.id == "Raid" and PixelUi.sprite("ui_boss_Kraken") then
		local size, v6 = PixelUi.size("ui_boss_Kraken")
		PixelUi.paint(parent, "ui_boss_Kraken")
		parent.Size = UDim2.fromOffset(size * 4, v6 * 4)
	else
		Kit.setIcon(parent, "zombie")
		parent.ResampleMode = Enum.ResamplerMode.Default
	end
end

local v6 = { 0.86, 0.68, 0.5 }
local function shade(tint: Color3, p: number) -- 2 equivalent calls inferred from this helper
	return Color3.new(tint.R * p, tint.G * p, tint.B * p)
end

function PlayPicker:drawBand(parent, p)
	if PixelUi.sprite("ui_play_band") then
		local create = Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ImageColor3 = p.tint,
			ResampleMode = Enum.ResamplerMode.Pixelated,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(v3 * 170 / 51, v3),
			ZIndex = 2,
			Parent = parent
		})

		PixelUi.paint(create, "ui_play_band")
	else
		for k, v7 in v6 do
			Create("Frame", {
				Position = UDim2.fromScale(0, (k - 1) / #v6),
				Size = UDim2.new(1, 0, 1 / #v6, 1),
				BackgroundColor3 = shade(p.tint, v7), -- inferred equivalent call
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = parent
			})
		end

		Create("Frame", {
			Size = UDim2.new(1, 0, 0, 6),
			BackgroundColor3 = p.tint,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = parent
		})

		Create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 6),
			BackgroundColor3 = shade(p.tint, 0.34), -- inferred equivalent call
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = parent
		})
	end
end

function PlayPicker:pick(p: string)
	local lobbyView = self.lobbyView
	self:close()

	if p == "Raid" then
		if lobbyView.playRaid then
			lobbyView:playRaid()
		else
			lobbyView:goToRaid()
		end
	elseif lobbyView.playSurvival then
		lobbyView:playSurvival()
	else
		Net.get("Request"):FireServer("GoToPads")
	end
end

function PlayPicker.open(p)
	p.shop.open()
end

function PlayPicker.close(p)
	p.shop.close()
end

function PlayPicker.isOpen(p)
	return p.shop.isOpen()
end

return PlayPicker