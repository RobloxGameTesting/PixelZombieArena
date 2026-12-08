local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Maps = require(ReplicatedStorage.Shared.Defs.Maps)
local Net = require(ReplicatedStorage.Shared.Net)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local Style = require(script.Parent.Parent.UI.Style)

local color = Color3.fromRGB(255, 210, 58)
local color2 = Color3.fromRGB(150, 146, 176)
local color3 = Color3.fromRGB(255, 140, 120)
local color4 = Color3.fromRGB(222, 218, 242)
local color5 = Color3.fromRGB(255, 107, 107)
local color6 = Color3.fromRGB(54, 212, 87)
local color7 = Color3.fromRGB(255, 207, 58)
local color8 = Color3.fromRGB(255, 75, 75)
local color9 = Color3.fromRGB(11, 10, 18)
local color10 = Color3.fromRGB(44, 42, 62)

local RejoinCard = {}
RejoinCard.__index = RejoinCard

function RejoinCard.new()
	local self = setmetatable({}, RejoinCard)
	self.request = Net.get("Request")
	self.connections = {}
	self.gui = nil
	self.open = false
	return self
end

local function mapName(map) -- 1 equivalent call inferred from this helper
	for _, map2 in Maps do
		if map2.id == map then
			return map2.name
		end
	end

	return "the map"
end

function RejoinCard.isOpen(p)
	return p.open
end

function RejoinCard:show(data)
	self:destroyGui()

	if typeof(data) ~= "table" or typeof(data.endsAt) ~= "number" then
		return
	end

	local v = math.max(1, tonumber(data.total) or 300)

	if data.endsAt - workspace:GetServerTimeNow() <= 1 then
		return
	end

	self.open = true
	local gui = Create("ScreenGui", {
		Name = "RejoinCard",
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
	local panel = Kit.panel({
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, Kit.topBarBottom() / v2 + 10),
		Size = UDim2.fromOffset(620, 330),
		Active = true,
		Parent = screenRoot
	})

	if Kit.isTouch() then
		Create("UIScale", { Scale = 1.3, Parent = panel })
	end

	Kit.label({
		Text = "YOUR SQUAD IS STILL FIGHTING!",
		FontFace = Style.font.display,
		TextSize = 36,
		TextColor3 = color,
		Outline = 2,
		Position = UDim2.fromOffset(20, 16),
		Size = UDim2.new(1, -40, 0, 42),
		Fit = 22,
		Parent = panel
	})

	local parent = Create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(24, 68),
		Size = UDim2.new(1, -48, 0, 76),
		Parent = panel
	})

	local v3 = typeof(data.heads) ~= "table" and {} or data.heads
	local v4 = math.min(#v3, 3)
	local function cell(p: number, p2, flag: boolean)
		local inset = Kit.inset({
			Position = UDim2.fromOffset((p - 1) * 84, 0),
			Size = UDim2.fromOffset(76, 76),
			Parent = parent
		})

		if p2 then
			local create = Create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				ZIndex = 2,
				Parent = inset
			})

			pcall(CharacterArt.pixelCard, create, p2, "head", Vector2.new(76, 76), 1, 3)
		end

		if flag then
			Kit.label({
				Text = "YOU",
				FontFace = Style.font.heavy,
				TextSize = 18,
				TextColor3 = color2,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 4,
				Parent = inset
			})
		end
	end

	for i = 1, v4 do
		local v5 = v3[i]
		local v6

		if typeof(v5) == "table" then
			v6 = v5.look
		end

		cell(i, v6, false)
	end

	cell(v4 + 1, nil, true)
	local v5 = (v4 + 1) * 84 + 6
	local formatted = `Wave {math.max(1, (math.floor(tonumber(data.wave) or 1)))}  ·  {mapName(data.map)}{data.hard and "  ·  Hard" or ""}` -- inferred equivalent call
	local down = data.down == true

	Kit.label({
		Text = formatted,
		FontFace = Style.font.heavy,
		TextSize = 24,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(v5, down and 8 or 23),
		Size = UDim2.new(1, -v5, 0, 30),
		Fit = 15,
		Parent = parent
	})

	if down then
		Kit.label({
			Text = "You were down when the game closed.",
			FontFace = Style.font.heavy,
			TextSize = 20,
			TextColor3 = color3,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			Position = UDim2.fromOffset(v5, 40),
			Size = UDim2.new(1, -v5, 0, 34),
			Fit = 12,
			Parent = parent
		})
	end

	local label = Kit.label({
		Text = "",
		FontFace = Style.font.heavy,
		TextSize = 22,
		TextColor3 = color4,
		Position = UDim2.fromOffset(0, 156),
		Size = UDim2.new(1, 0, 0, 28),
		Parent = panel
	})

	local parent2 = Create("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 190),
		Size = UDim2.fromOffset(476, 18),
		Parent = panel
	})

	local v6 = {}

	for i = 1, 15 do
		local parent3 = Create("Frame", {
			BackgroundColor3 = color9,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset((i - 1) * 32, 0),
			Size = UDim2.fromOffset(28, 18),
			Parent = parent2
		})

		local v7 = Create("Frame", {
			BackgroundColor3 = color10,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(3, 3),
			Size = UDim2.new(1, -6, 1, -6),
			Parent = parent3
		})

		v6[i] = {
			fill = v7,
			shine = Create("Frame", {
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0.9,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 3),
				Parent = v7
			})
		}
	end

	local button = Kit.button({
		Text = "Rejoin",
		Kind = "primary",
		TextSize = 32,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(0.5, -8, 0, 232),
		Size = UDim2.fromOffset(240, 76),
		OnClick = function()
			self:close("accept")
		end,
		Parent = panel
	})

	button.face.SelectionOrder = -1
	Kit.button({
		Text = "No thanks",
		Kind = "secondary",
		TextSize = 24,
		Position = UDim2.new(0.5, 8, 0, 240),
		Size = UDim2.fromOffset(190, 64),
		OnClick = function()
			self:close("decline")
		end,
		Parent = panel
	})

	self.unregister = Gamepad.register(panel, {
		priority = 9,
		back = function()
			self:close("decline")
		end
	})

	local v7 = -1
	local function tick()
		local v8 = math.max(0, (math.ceil(data.endsAt - workspace:GetServerTimeNow())))

		if v8 == v7 then
			return
		end

		v7 = v8

		if v8 <= 0 then
			self:close("expired")
			return
		end

		local v9 = v8 / v
		label.Text = string.format("Rejoin within %d:%02d", v8 // 60, v8 % 60)
		local textColor = if v9 > 0.1 then color4 else color5
		label.TextColor3 = textColor
		local v10

		if v9 > 0.2 then
			v10 = color6
		else
			v10 = if v9 > 0.1 then color7 else color8
		end

		local v11 = math.ceil(v9 * 15)

		for k, v12 in v6 do
			local v13 = k <= v11
			local fill = v12.fill
			local backgroundColor = if v13 then v10 else color10
			fill.BackgroundColor3 = backgroundColor
			v12.shine.BackgroundTransparency = v13 and 0.55 or 0.9
		end
	end
	tick()
	table.insert(self.connections, RunService.Heartbeat:Connect(tick))
end

function RejoinCard:close(p: string?)
	if not self.open then
		return
	end

	self.open = false

	if p == "accept" then
		self.request:FireServer("RejoinAccept")
	elseif p == "decline" or p == "expired" then
		self.request:FireServer("RejoinDecline", p == "expired" and "expired" or nil)
	end

	self:destroyGui()
end

function RejoinCard:destroyGui()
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

function RejoinCard:destroy()
	self.open = false
	self:destroyGui()
end

return RejoinCard