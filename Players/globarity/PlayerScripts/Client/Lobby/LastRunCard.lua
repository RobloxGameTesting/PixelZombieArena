local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Maps = require(ReplicatedStorage.Shared.Defs.Maps)
local Net = require(ReplicatedStorage.Shared.Net)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Create = require(script.Parent.Parent.UI.Create)
local HolidayDeco = require(script.Parent.Parent.UI.HolidayDeco)
local Kit = require(script.Parent.Parent.UI.Kit)
local Style = require(script.Parent.Parent.UI.Style)

local color = Color3.fromRGB(255, 210, 58)
local color2 = Color3.fromRGB(222, 218, 242)
local color3 = Color3.fromRGB(220, 60, 60)
local color4 = Color3.fromRGB(140, 255, 150)
local color5 = Color3.fromRGB(170, 166, 196)
local color6 = Color3.fromRGB(110, 230, 220)

local v = {
	Land = "Landing",
	Board = "Boarding",
	T1 = "Tentacles",
	Lull = "Tentacles",
	T2 = "Tentacles",
	T3 = "Tentacles",
	Head = "Head",
	HeadHalf = "Head",
	Cell1 = "Cell Block 1",
	Hall = "The Hall",
	Cell2 = "Cell Block 2",
	Arms = "The Arms",
	Eye = "The Eye",
	EyeHalf = "The Eye",
	Escape = "Escape",
	Clear = "Clear"
}

local LastRunCard = {}
LastRunCard.__index = LastRunCard

function LastRunCard.new()
	local self = setmetatable({}, LastRunCard)
	self.request = Net.get("Request")
	self.connections = {}
	self.gui = nil
	self.open = false
	self.onClosed = nil
	return self
end

function LastRunCard.isOpen(p)
	return p.open
end

local function number(p) -- 10 equivalent calls inferred from this helper
	local v2 = tonumber(p)

	if v2 and v2 == v2 then
		return (math.max(0, (math.floor(v2))))
	end

	return 0
end

local function mapName(map) -- 1 equivalent call inferred from this helper
	for _, map2 in Maps do
		if typeof(map2) == "table" and map2.id == map then
			return map2.name
		end
	end

	return "Rooftops"
end

local function runLine(data)
	if data.kind == "Raid" then
		local v2 = Raid.byBoss[data.boss or Raid.defaultBoss]
		local v3 = not (v2 and v2.name) and "The Kraken" or v2.name
		local v4 = string.gsub(v3, "^The ", "") .. " Raid"
		local v5 = v[data.phase]

		if v5 then
			return `{v4}  ·  {v5}`
		end

		return v4
	elseif data.kind == "Clan" then
		local v2 = number(data.stage) -- inferred equivalent call
		local v3 = (typeof(data.boss) ~= "string" or data.boss == "") and "Cinder Dragon" or data.boss

		if v2 > 0 then
			return `{v3}  ·  Stage {v2}`
		end

		return v3
	else
		return `{mapName(data.map)}  ·  Wave {math.max(1, number(data.wave))}` -- inferred equivalent call
	end
end

local function titleOf(kind): string -- 1 equivalent call inferred from this helper
	if kind == "Raid" then
		return "YOUR RAID WAS SAVED!"
	elseif kind == "Clan" then
		return "YOUR FIGHT WAS SAVED!"
	end

	return "YOUR RUN WAS SAVED!"
end

local function rewardRows(data, touch: boolean)
	local v2 = {}
	local function add(p: number, label: string, paint, value: string?) -- 7 equivalent calls inferred from this helper
		if p > 0 then
			table.insert(v2, {
				label = label,
				value = (value or "+") .. withCommas(p),
				paint = paint
			})
		end
	end
	local function icon(p: string, p2: string, color7: Color3?) -- 6 equivalent calls inferred from this helper
		return function(p3)
			local v3 = if Kit.hasIcon(p) then p else p2
			Kit.setIcon(p3, v3)
			local imageColor

			if v3 == p then
				imageColor = Color3.new(1, 1, 1)
			else
				imageColor = color7 or Color3.new(1, 1, 1)
			end

			p3.ImageColor3 = imageColor
		end
	end

	add(number(data.money), "Money", icon("money", "money"), nil) -- inferred equivalent call
	local v3 = number(data.ginger) -- inferred equivalent call
	local function fn(p)
		HolidayDeco.tokenIcon(p)
	end

	add(v3, "Gingerbread", fn) -- inferred equivalent call
	add(number(data.seasonXp), "Season XP", icon("seasonPass", "star"), nil) -- inferred equivalent call
	local class = Classes[data.class]
	local v4

	if typeof(class) == "table" then
		v4 = class.name ~= nil
	else
		v4 = false
	end

	add( -- inferred equivalent call
		number(data.masteryXp), -- inferred equivalent call
		(not v4 or touch) and "Mastery XP" or `{class.name} Mastery XP`,
		icon(not (v4 and class.emblem) and "star" or class.emblem, "star"), -- inferred equivalent call
		nil
	)

	local v5 = Raid.byBoss[data.boss or Raid.defaultBoss]
	local v6 = number(data.medals) -- inferred equivalent call
	local medalIcon = v5 and v5.medalIcon or "krakenMedal"
	add(v6, "Medals", icon(medalIcon, "medalSilver", color6), nil) -- inferred equivalent call
	local v7 = v5 and v5.crateSeries and Crates.series[v5.crateSeries]
	local v8 = not (v7 and v7.name) and "Crate" or v7.name
	add(number(data.crates), `{v8}  (In My Crates)`, icon("crate", "crate"), nil) -- inferred equivalent call
	add(number(data.damage), "Damage", icon("skull", "trophy"), "") -- inferred equivalent call
	return v2
end

function LastRunCard:show(data, onClosed)
	self:destroyGui()

	if typeof(data) == "table" then
		self.open = true
		self.onClosed = onClosed
		local touch = Kit.isTouch()
		local gui = Create("ScreenGui", {
			Name = "LastRunCard",
			IgnoreGuiInset = true,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = 11,
			Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
		})

		self.gui = gui
		local screenRoot = Kit.screenRoot(gui, self.connections, "Root")
		local uiScale = screenRoot:FindFirstChildWhichIsA("UIScale")
		local v2 = not uiScale and 1 or uiScale.Scale
		local v3 = rewardRows(data, touch)
		local v4 = math.max(1, (math.ceil(#v3 / 2)))

		local v5 = v4 * 46 + 154 + (v4 - 1) * 8 + 8
		local v6 = v5 + 30 + 6
		local v7 = v6 + 72 + 20
		local panel = Kit.panel({
			Name = "Card",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, Kit.topBarBottom() / v2 + 10),
			Size = UDim2.fromOffset(620, v7),
			BackgroundTransparency = 0,
			Active = true,
			Parent = screenRoot
		})

		if touch then
			Create("UIScale", { Scale = 1.3, Parent = panel })
		end

		Kit.label({
			Text = titleOf(data.kind), -- inferred equivalent call
			FontFace = Style.font.display,
			TextSize = 36,
			TextColor3 = color,
			Outline = 2,
			Position = UDim2.fromOffset(20, 16),
			Size = UDim2.new(1, -40, 0, 42),
			Fit = 22,
			Parent = panel
		})

		Kit.label({
			Text = "You kept everything you earned last time:",
			FontFace = Style.font.bold,
			TextSize = 20,
			TextColor3 = color2,
			Position = UDim2.fromOffset(24, 64),
			Size = UDim2.new(1, -48, 0, 30),
			Fit = 13,
			Parent = panel
		})

		local parent = Create("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 104),
			Size = UDim2.new(1, -48, 0, 36),
			Parent = panel
		}, { Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 10),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) })

		if data.hard == true and data.kind ~= "Clan" then
			local parent2 = Create("Frame", {
				Size = UDim2.fromOffset(0, 30),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = color3,
				BorderSizePixel = 0,
				LayoutOrder = 1,
				Parent = parent
			}, {
				Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
				Create("UIStroke", { Color = Color3.fromRGB(14, 12, 20), Thickness = 2 })
			})

			Kit.label({
				Text = "HARD",
				FontFace = Style.font.heavy,
				TextSize = 18,
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				Outline = 2,
				Parent = parent2
			})
		end

		Kit.label({
			Text = runLine(data),
			FontFace = Style.font.heavy,
			TextSize = 26,
			Size = UDim2.new(0, 482, 1, 0),
			AutomaticSize = Enum.AutomaticSize.None,
			Fit = 16,
			LayoutOrder = 2,
			AutoLocalize = false,
			Parent = parent
		})

		for k, v8 in v3 do
			local v9 = (k - 1) % 2
			local v10 = (k - 1) // 2
			local v11

			if #v3 % 2 == 1 then
				v11 = k == #v3
			else
				v11 = false
			end

			local inset = Kit.inset
			local position

			if v11 then
				position = UDim2.fromOffset(169, v10 * 54 + 154)
			else
				position = UDim2.fromOffset(v9 * 290 + 24, v10 * 54 + 154)
			end

			local parent2 = inset({
				Position = position,
				Size = UDim2.fromOffset(282, 46),
				Parent = panel
			})

			local create = Create("ImageLabel", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 8, 0.5, 0),
				Size = UDim2.fromOffset(34, 34),
				ZIndex = 3,
				Parent = parent2
			})

			pcall(v8.paint, create)

			Kit.label({
				Text = v8.label,
				FontFace = Style.font.bold,
				TextSize = 19,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.fromOffset(50, 0),
				Size = UDim2.new(1, -154, 1, 0),
				Fit = 12,
				ZIndex = 3,
				Parent = parent2
			})

			Kit.label({
				Text = v8.value,
				FontFace = Style.font.display,
				TextSize = 22,
				TextColor3 = color4,
				TextXAlignment = Enum.TextXAlignment.Right,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -8, 0, 0),
				Size = UDim2.new(0, 96, 1, 0),
				Fit = 13,
				Outline = 2,
				ZIndex = 3,
				AutoLocalize = false,
				Parent = parent2
			})
		end

		if #v3 == 0 then
			Kit.label({
				Text = "Your progress was saved.",
				FontFace = Style.font.bold,
				TextSize = 20,
				TextColor3 = color5,
				Position = UDim2.fromOffset(24, 154),
				Size = UDim2.new(1, -48, 0, 46),
				Parent = panel
			})
		end

		local v8 = number(data.kills) -- inferred equivalent call

		if v8 > 0 and data.kind ~= "Clan" then
			Kit.label({
				Text = `{withCommas(v8)} zombies defeated`,
				FontFace = Style.font.bold,
				TextSize = 20,
				TextColor3 = color5,
				Position = UDim2.fromOffset(24, v5),
				Size = UDim2.new(1, -48, 0, 26),
				Fit = 12,
				AutoLocalize = false,
				Parent = panel
			})
		end

		local button = Kit.button({
			Text = "Nice!",
			Kind = "primary",
			TextSize = 32,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, v6),
			Size = UDim2.fromOffset(240, 72),
			OnClick = function()
				self:close()
			end,
			Parent = panel
		})

		button.face.SelectionOrder = -1
		self.unregister = Gamepad.register(panel, {
			priority = 9,
			back = function()
				self:close()
			end
		})
	elseif onClosed then
		onClosed()
	end
end

function LastRunCard:close(flag: boolean?)
	if not self.open then
		return
	end

	self.open = false

	if not flag then
		self.request:FireServer("LastRunSeen")
	end

	self:destroyGui()
	local onClosed = self.onClosed
	self.onClosed = nil

	if onClosed then
		onClosed()
	end
end

function LastRunCard:destroyGui()
	if self.unregister then
		self.unregister()
		self.unregister = nil
	end

	for _, connection in self.connections do
		connection:Disconnect()
	end

	table.clear(self.connections)

	if self.gui then
		self.gui:Destroy()
		self.gui = nil
	end
end

function LastRunCard:destroy()
	self.open = false
	self.onClosed = nil
	self:destroyGui()
end

return LastRunCard