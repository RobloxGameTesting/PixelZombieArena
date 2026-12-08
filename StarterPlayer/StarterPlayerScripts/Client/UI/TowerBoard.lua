local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CampEvent = require(ReplicatedStorage.Shared.Defs.CampEvent)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local PixelArt = require(script.Parent.Parent.PixelArt)
local Character = require(script.Parent.Parent.Pixel.Character)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local Create = require(script.Parent.Create)
local HolidayDeco = require(script.Parent.HolidayDeco)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local Style = require(script.Parent.Style)

local font = Style.font

local color = Color3.fromRGB(214, 40, 52)
local color2 = Color3.fromRGB(250, 246, 240)

local v = {
	panel = Color3.fromRGB(14, 20, 46),
	edge = Color3.fromRGB(130, 160, 230),
	title = Color3.fromRGB(255, 228, 150),
	row = Color3.fromRGB(40, 58, 108),
	dim = Color3.fromRGB(160, 174, 210),
	mine = Color3.fromRGB(255, 225, 90),
	gold = Color3.fromRGB(255, 214, 96)
}

local v2 = {
	{ x = 120, tiles = 2 },
	{ x = 40, tiles = 1 },
	{ x = 200, tiles = 1 }
}

local TowerBoard = {}
TowerBoard.__index = TowerBoard
TowerBoard.SIZE = Vector2.new(604, 424)

TowerBoard.PODIUM_X = 364
TowerBoard.PODIUM_TOP = 192

local v3 = nil
local v4 = false
local function candyFrame()
	if v3 or v4 then
		return v3
	end

	local vector2 = Vector2.new(86, 106)
	local editable = PixelArt.newEditable(vector2, "TowerBoard")

	if not editable then
		v4 = true
		return nil
	end

	local buf = buffer.create(36464)
	local function put(i: number, i2: number, color3: Color3) -- 2 equivalent calls inferred from this helper
		local v5 = (i2 * 86 + i) * 4
		buffer.writeu8(buf, v5, (math.round(color3.R * 255)))
		buffer.writeu8(buf, v5 + 1, (math.round(color3.G * 255)))
		buffer.writeu8(buf, v5 + 2, (math.round(color3.B * 255)))
		buffer.writeu8(buf, v5 + 3, 255)
	end

	for i = 0, 105 do
		for j = 0, 85 do
			local v5 = math.min(j, i, 85 - j, 105 - i)

			if v5 == 0 then
				put(j, i, HolidayDeco.OUTLINE) -- inferred equivalent call
			elseif v5 < 3 then
				local v6

				if (j + i) // 3 % 2 == 0 then
					v6 = color
				else
					v6 = color2
				end

				put(j, i, v6) -- inferred equivalent call
			end
		end
	end

	editable:WritePixelsBuffer(Vector2.zero, vector2, buf)
	v3 = editable
	return editable
end

local v5 = nil
local function sprites() -- 1 equivalent call inferred from this helper
	if not v5 then
		v5 = Sprites.shared()
	end

	return v5
end

function TowerBoard.new(parent, options)
	local object = setmetatable({}, TowerBoard)
	object.options = options or {}
	local v6 = Create("Frame", {
		Name = "TowerBoard",
		Size = UDim2.fromOffset(TowerBoard.SIZE.X, TowerBoard.SIZE.Y),
		BackgroundTransparency = 1,
		Parent = parent
	})

	object.root = v6

	local v7 = candyFrame()

	if v7 then
		Create("ImageLabel", {
			Name = "CandyFrame",
			Size = UDim2.fromOffset(344, 424),
			BackgroundTransparency = 1,
			ImageContent = Content.fromObject(v7),
			ResampleMode = Enum.ResamplerMode.Pixelated,
			ZIndex = 2,
			Parent = v6
		})
	end

	local parent2 = Create("Frame", {
		Name = "Board",
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(320, 400),
		BackgroundColor3 = v.panel,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		Parent = v6
	})

	if not v7 then
		Create("UIStroke", {
			Color = color,
			Thickness = 12,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = parent2
		})
	end

	local parent3 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(300, 44),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = parent2
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	Kit.icon(Kit.hasIcon("giftTower") and "giftTower" or "trophy", {
		Size = UDim2.fromOffset(34, 34),
		LayoutOrder = 1,
		ZIndex = 2,
		Parent = parent3
	})

	object.titleLabel = Kit.label({
		Size = UDim2.fromOffset(0, 44),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		RichText = true,
		Text = "GIFT TOWER",
		TextSize = 30,
		TextColor3 = v.title,
		Outline = 2.5,
		LayoutOrder = 2,
		ZIndex = 2,
		Parent = parent3
	})

	Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 56),
		Size = UDim2.fromOffset(280, 2),
		BackgroundColor3 = v.gold,
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = parent2
	})

	object.rows = {}

	for i = 1, 5 do
		local v8 = Create("Frame", {
			Position = UDim2.fromOffset(10, (i - 1) * 40 + 66),
			Size = UDim2.fromOffset(300, 36),
			BackgroundColor3 = v.row,
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 2,
			Parent = parent2
		})

		Kit.label({
			Position = UDim2.fromOffset(4, 0),
			Size = UDim2.fromOffset(30, 36),
			FontFace = font.display,
			Text = tostring(i),
			TextSize = 22,
			TextColor3 = v.dim,
			ZIndex = 3,
			Parent = v8
		})

		local label = Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 0),
			Size = UDim2.fromOffset(80, 36),
			FontFace = font.display,
			TextSize = 24,
			Fit = 16,
			TextColor3 = v.title,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 3,
			Parent = v8
		})

		local label2 = Kit.label({
			AutoLocalize = false,
			Position = UDim2.fromOffset(40, 0),
			Size = UDim2.new(1, -134, 1, 0),
			FontFace = font.heavy,
			TextSize = 21,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 3,
			Parent = v8
		})

		object.rows[i] = { root = v8, name = label2, value = label }
	end

	object.empty = Kit.label({
		Position = UDim2.fromOffset(16, 66),
		Size = UDim2.fromOffset(288, 200),
		FontFace = font.heavy,
		Text = "",
		TextSize = 30,
		TextColor3 = v.dim,
		TextWrapped = true,
		ZIndex = 3,
		Parent = parent2
	})

	object.ends = Kit.label({
		Position = UDim2.fromOffset(10, 268),
		Size = UDim2.fromOffset(300, 28),
		FontFace = font.display,
		Text = "",
		TextSize = 23,
		Fit = 14,
		TextColor3 = v.dim,
		ZIndex = 3,
		Parent = parent2
	})

	Kit.label({
		Position = UDim2.fromOffset(10, 298),
		Size = UDim2.fromOffset(300, 26),
		FontFace = font.display,
		Text = "Top 3 & Top 10 win crowns, Top 100 a medal!",
		TextSize = 21,
		Fit = 14,
		TextColor3 = v.gold,
		ZIndex = 3,
		Parent = parent2
	})

	object.viewAll = Kit.button({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -10),
		Size = UDim2.fromOffset(180, 44),
		Kind = "primary",
		Text = "VIEW ALL",
		TextSize = 24,
		OnClick = function()
			if object.options.onViewAll then
				object.options.onViewAll()
			end
		end,
		Parent = parent2
	})

	object.viewAll.root.ZIndex = 4

	local serverTimeNow = workspace:GetServerTimeNow()
	local _, v8 = CampEvent.state(serverTimeNow)
	local v9 = v8 or CampEvent.lastEnded(serverTimeNow)
	object.endsAt = v9 and v9.endsAt - CampEvent.studioShift()
	object.label = `HOLIDAY {not (v9 and v9.opensAt) and "" or os.date("!%Y", v9.opensAt)}`
	object.ends.Text = object.label
	object:update()

	object:buildPodium()
	object:setData(nil)
	return object
end

function TowerBoard:buildPodium()
	local v6 = PixelUi.sprite("tower_candy_one") and "tower_candy_one"
		or PixelUi.sprite("tower_log_one") and "tower_log_one"
		or nil

	self.spots = {}

	for k, v7 in v2 do
		local cx = 364 + v7.x

		for i = 1, v7.tiles do
			local create = Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromOffset(cx, 424 - (i - 1) * 52),
				Size = UDim2.fromOffset(60, 52),
				BackgroundColor3 = Color3.fromRGB(120, 82, 52),
				BackgroundTransparency = v6 and 1 or 0,
				BorderSizePixel = 0,
				ResampleMode = Enum.ResamplerMode.Pixelated,
				ZIndex = 2,
				Parent = self.root
			})

			if v6 then
				PixelUi.art(create, v6, Enum.ScaleType.Stretch)
			end
		end

		local feetY = 424 - v7.tiles * 52 + 4
		local stand = Create("Frame", {
			Position = UDim2.fromOffset(cx, feetY),
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = k == 1 and 4 or 3,
			Parent = self.root
		})

		local label = Kit.label({
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromOffset(cx, (math.floor(feetY - 95.03999999999999))),
			Size = UDim2.fromOffset(48, 36),
			FontFace = font.display,
			Text = tostring(k),
			TextSize = k == 1 and 34 or 28,
			TextColor3 = Color3.new(1, 1, 1),
			Outline = 3,
			Visible = false,
			ZIndex = 5,
			Parent = self.root
		})

		self.spots[k] = {
			stand = stand,
			number = label,
			feetY = feetY,
			cx = cx,
			character = nil,
			key = nil
		}
	end
end

function TowerBoard:setChampion(p: number, p2)
	local v6 = self.spots and self.spots[p]

	if not v6 then
		return
	end

	local look = p2 and p2.look
	local result

	if typeof(look) == "table" then
		local success
		success, result = pcall(HttpService.JSONEncode, HttpService, look)

		if not success then
			result = tostring(p2.id)
		end
	end

	v6.number.Visible = result ~= nil

	if result == v6.key then
		return
	end

	v6.key = result

	if v6.character then
		v6.character:destroy()
		v6.character = nil
	end

	if not result then
		return
	end

	if look.effect then
		look = table.clone(look)
		look.effect = nil
	end

	local success, result2 = pcall(function()
		return Character.bind(sprites()).newUi(v6.stand, look, 132, true) -- inferred equivalent call
	end)

	if success and result2 then
		result2:setFacing(p == 3 and -1 or 1)
		result2:setPoseAim({ idle = 0, emote = {} }, 0, 0)
		v6.character = result2

		local function placeNumber(scale: number) -- 1 equivalent call inferred from this helper
			v6.number.Position = UDim2.fromOffset(v6.cx, (math.floor(v6.feetY - scale * 44 * 0.72)))
		end
		result2.onFit = placeNumber
		placeNumber(result2.rootScale.Scale) -- inferred equivalent call
	end
end

function TowerBoard:setData(data)
	if self.titleLabel then
		local v6 = data and data.board == "towerHard"
		self.titleLabel.Text = v6 and "GIFT TOWER <font color=\"#FF6A6A\">HARD</font>" or "GIFT TOWER"
		self.titleLabel.TextSize = v6 and 26 or 30
	end

	local list = data and data.status == "ok" and data.list or {}
	local userId = Players.LocalPlayer and Players.LocalPlayer.UserId

	for k, row in self.rows do
		local item = list[k]
		row.root.Visible = item ~= nil

		if not item then
			continue
		end

		local v6 = item.id == userId
		row.name.Text = item.display or item.name or "?"
		local name = row.name
		local textColor

		if v6 then
			textColor = v.mine
		else
			textColor = Color3.new(1, 1, 1)
		end

		name.TextColor3 = textColor
		row.value.Text = withCommas(item.value or 0)
	end

	for i = 1, #v2 do
		self:setChampion(i, list[i])
	end

	self.empty.Visible = #list == 0
	self.empty.Text = data and (data.status == "ok" and "No one yet! Be the first." or "Can't load right now")
		or "Loading..."
end

function TowerBoard:update()
	if not self.endsAt then
		return
	end

	local v6 = math.max(0, self.endsAt - workspace:GetServerTimeNow())
	local v7 = v6 // 86400
	local v8 = v6 % 86400 // 3600
	local v9 = v6 % 3600 // 60
	local v10

	if v7 >= 1 then
		v10 = `{v7}d {v8}h`
	elseif v8 >= 1 then
		v10 = `{v8}h {v9}m`
	else
		v10 = `{math.max(1, v9)}m`
	end

	local ends = self.ends
	local text

	if v6 <= 0 then
		text = `{self.label} · Ended`
	else
		text = `{self.label} · {v10} left`
	end

	ends.Text = text
end

function TowerBoard:destroy()
	for _, v6 in self.spots or {} do
		if v6.character then
			v6.character:destroy()
		end
	end

	self.root:Destroy()
end

return TowerBoard