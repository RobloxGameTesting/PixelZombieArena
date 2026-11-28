local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Create = require(script.Parent.Create)
local HolidayDeco = require(script.Parent.HolidayDeco)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font

local v = {
	width = 700,
	pad = 20,
	head = 64,
	big = 46,
	small = 24,
	tile = 140,
	tileGap = 12,
	icon = 84,
	name = 18,
	note = 20,
	button = Vector2.new(240, 60),
	buttonText = 24
}

local v2 = {
	width = 640,
	pad = 20,
	head = 84,
	big = 66,
	small = 38,
	tile = 136,
	tileGap = 14,
	icon = 96,
	name = 30,
	note = 36,
	button = Vector2.new(320, 84),
	buttonText = 38
}

local TowerSummary = {}
TowerSummary.__index = TowerSummary

local function paintGift(p, p2)
	if p2.kind == "tokens" then
		HolidayDeco.tokenIcon(p)
		return
	end

	local v3 = nil

	if p2.kind == "costume" and typeof(p2.item) == "string" then
		v3 = "icon_item_" .. p2.item
	elseif p2.kind == "egg" and typeof(p2.item) == "string" then
		v3 = "icon_egg_" .. string.gsub(p2.item, ":", "")
	end

	if v3 and PixelUi.sprite(v3) and PixelUi.art(p, v3) then
		return
	end

	local v4

	if p2.kind == "crate" then
		v4 = Crates.series[p2.item or ""] and Crates.series[p2.item].icon or "crate"
	else
		v4 = p2.kind == "egg" and "starterPack" or "wardrobe"
	end

	Kit.setIcon(p, not Kit.hasIcon(v4) and "crate" or v4)
	Kit.snapIcon(p)
end

local function tilesOf(gifts)
	local v3 = false
	local result = {}
	local total = 0

	for _, v4 in gifts or {} do
		if typeof(v4) ~= "table" then
			continue
		end

		if v4.kind == "tokens" then
			total += tonumber(v4.amount) or 0
		else
			v3 = v3 or v4.kind == "crate"
			table.insert(result, v4)
		end
	end

	if total > 0 then
		table.insert(result, {
			kind = "tokens",
			name = `+{withCommas(total)} Gingerbread`,
			amount = total
		})
	end

	while #result > 8 do
		table.remove(result, 8)
	end

	return result, v3
end

function TowerSummary.new(parent, lobbyView)
	local self = setmetatable({}, TowerSummary)
	self.parent = parent
	self.lobbyView = lobbyView
	self.shop = nil
	return self
end

function TowerSummary:build(data)
	if self.shop then
		self.shop.root:Destroy()
		self.shop = nil
	end

	local touch = Kit.isTouch()
	local v3 = if touch then v2 else v
	local v4, v5 = tilesOf(data.gifts)
	local v6 = touch and 8 or 4
	local v7 = math.max(1, (math.ceil(#v4 / v6)))
	local v8 = math.clamp(#v4, 1, v6)
	local v9 = math.max(v3.width, v8 * v3.tile + (v8 - 1) * v3.tileGap + v3.pad * 2)
	local v10 = v3.tile + v3.name * 2 + 10
	local v11 = not v5 and 0 or v3.note + 40

	local v12 = 56 + v3.pad + v3.head + 12 + v7 * v10 + (v7 - 1) * v3.tileGap + 14 + v11 + v3.button.Y + v3.pad
	local window = ShopParts.window(self.parent, {
		Name = "TowerSummary",
		Title = "TOWER GIFTS",
		Icon = Kit.hasIcon("giftTower") and "giftTower" or "events",
		Size = Vector2.new(v9, v12),
		Compact = touch,
		Money = false,
		OnClose = function()
			self:close()
		end,
		Connections = self.lobbyView.connections
	})

	self.shop = window
	local body = window.body
	local v13 = v9 - v3.pad * 2

	local pad = v3.pad

	for k, v14 in v4 do
		local v15 = (k - 1) // v6
		local v16 = math.min(v6, #v4 - v15 * v6)
		local v17 = (k - 1) % v6
		local v18 = v16 * v3.tile + (v16 - 1) * v3.tileGap
		local v19 = v3.pad + (v13 - v18) / 2 + v17 * (v3.tile + v3.tileGap)
		local v20 = pad + v15 * (v10 + v3.tileGap)
		local v21 = {
			Position = UDim2.fromOffset(v19, v20),
			Size = UDim2.fromOffset(v3.tile, v3.tile),
			BackgroundColor3 = Color3.fromRGB(22, 24, 52),
			BorderSizePixel = 0,
			Parent = body
		}
		local color2

		if v14.kind == "tokens" then
			color2 = HolidayDeco.TOKEN_COLOR
		else
			color2 = HolidayDeco.GOLD
		end

		local parent = Create("Frame", v21, {
			Create("UIStroke", {
				Color = color2,
				Thickness = 3,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			})
		})

		paintGift(Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(v3.icon, v3.icon),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 2,
			Parent = parent
		}), v14)
		local label = Kit.label
		local v22 = {
			Position = UDim2.fromOffset(v19 - 6, v20 + v3.tile + 4),
			Size = UDim2.fromOffset(v3.tile + 12, v3.name * 2 + 6),
			FontFace = font.heavy,
			Text = tostring(v14.name or ""),
			TextSize = v3.name,
			TextColor3 = 0,
			TextWrapped = true,
			TextYAlignment = 0,
			Outline = 2,
			Fit = 0,
			Parent = 0
		}
		local textColor

		if v14.kind == "tokens" then
			textColor = HolidayDeco.TOKEN_COLOR
		else
			textColor = color.text
		end

		v22.TextColor3 = textColor

		v22.TextYAlignment = Enum.TextYAlignment.Top

		v22.Fit = math.floor(v3.name * 0.65)
		v22.Parent = body
		label(v22)
	end

	local v14 = pad + v7 * v10 + (v7 - 1) * v3.tileGap + 14

	local v15 = withCommas(tonumber(data.top) or 0)
	local label = Kit.label
	local v16 = {
		Position = UDim2.fromOffset(v3.pad, v14),
		Size = UDim2.fromOffset(v13, v3.head),
		FontFace = font.display,
		RichText = true,
		Text = 0,
		TextSize = 0,
		TextColor3 = 0,
		Outline = 2.5,
		Fit = 0,
		Parent = 0
	}
	local text

	if data.newBest then
		text = `Step {v15} · <font color="#6EE678">New best!</font>`
	else
		text = `Step {v15} · <font color="#C8D2F0">Best {withCommas(tonumber(data.best) or 0)}</font>`
	end

	v16.Text = text

	v16.TextSize = v3.small + 8
	v16.TextColor3 = HolidayDeco.GOLD

	v16.Fit = v3.small
	v16.Parent = body
	label(v16)

	local v17 = v14 + (v3.head + 4)

	if v5 then
		Kit.label({
			Position = UDim2.fromOffset(v3.pad, v17),
			Size = UDim2.fromOffset(v13, v3.note + 8),
			FontFace = font.heavy,
			Text = "Open them in My Crates!",
			TextSize = v3.note,
			TextColor3 = color.text,
			Outline = 2,
			Fit = math.floor(v3.note * 0.6),
			Parent = body
		})

		v17 += v11
	end

	local v18 = {}

	if v5 then
		table.insert(v18, {
			text = "Open Crates",
			kind = "primary",
			icon = "crate",
			press = function()
				self:close()
				self.lobbyView:openMenu("Crates")
			end
		})
	end

	table.insert(v18, {
		text = "OK",
		kind = v5 and "secondary" or "primary",
		press = function()
			self:close()
		end
	})

	local v19 = #v18 * v3.button.X + (#v18 - 1) * 16

	for k, v20 in v18 do
		local button = Kit.button
		local v21 = {
			Position = UDim2.fromOffset(v3.pad + (v13 - v19) / 2 + (k - 1) * (v3.button.X + 16), v17),
			Size = UDim2.fromOffset(v3.button.X, v3.button.Y),
			Kind = v20.kind,
			Icon = v20.icon,
			IconSize = 0,
			Text = 0,
			TextSize = 0,
			OnClick = 0,
			Parent = 0
		}
		local iconSize

		if v20.icon then
			iconSize = math.floor(v3.button.Y * 0.55)
		end

		v21.IconSize = iconSize
		v21.Text = v20.text
		v21.TextSize = v3.buttonText
		v21.OnClick = v20.press
		v21.Parent = body
		local v22 = button(v21)

		if k == 1 and v22.face then
			v22.face.SelectionOrder = -1
		end
	end
end

function TowerSummary:open(p)
	if typeof(p) ~= "table" then
		return
	end

	self:build(p)
	self.shop.open()
end

function TowerSummary.close(p)
	if p.shop then
		p.shop.close()
	end
end

function TowerSummary.isOpen(p)
	return p.shop ~= nil and p.shop.isOpen()
end

function TowerSummary.update(_, _: number) end

function TowerSummary.setProfile(_, _) end

return TowerSummary