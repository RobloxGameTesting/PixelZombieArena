local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Leaderboards = require(ReplicatedStorage.Shared.Defs.Leaderboards)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Maps = require(ReplicatedStorage.Shared.Defs.Maps)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Create = require(script.Parent.Create)
local HolidayTab = require(script.Parent.HolidayTab)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local vector2 = Vector2.new(620, 740)

local v = 70

local v2 = 140
local v3 = v + 34 + 10
local v4 = v3 + 52

local v5 = 36

local v6 = 52

local v7 = 64
local width = 36
local v8 = 40

local v9 = 56
local v10 = 108
local v11 = 132

local v12 = 32
local v13 = {
	WINDOW = Vector2.new(1200, 440),
	GAP = 12,
	LEFT_W = 360,
	TAB_H = 52,
	BUTTON_H = 48,
	TEXT = 30,
	TAB_TEXT = 24,
	BIG = 40
}

v13.RIGHT_X = v13.GAP + v13.LEFT_W + v13.GAP
local v14 = false
local textSize = 20
local textSize2 = 18
local textSize3 = 26
local textSize4 = 15

local function useLayout(flag: boolean)
	v14 = flag
	v6 = flag and 60 or 52
	v7 = flag and 80 or 64
	width = flag and 60 or 36
	v8 = flag and 46 or 40
	v9 = flag and 78 or 56
	v10 = flag and 138 or 108
	v11 = flag and 190 or 132
	v2 = flag and 240 or 140
	v5 = flag and 52 or 36
	v12 = flag and 48 or 32
	textSize = not flag and 20 or v13.TEXT
	textSize2 = not flag and 18 or v13.TEXT
	textSize3 = not flag and 26 or v13.BIG
	textSize4 = not flag and 15 or v13.TEXT
end

local v15 = {
	gold = "You earned a Gold medal + Gold Crown!",
	silver = "You earned a Silver medal + Silver Crown!",
	bronze = "You earned a Bronze medal!"
}

local v16 = { "krakenArm", "krakenMedal", "skull" }

local function raidBoards()
	local result = {}

	if Raid.on() then
		for _, boss in Raid.bosses do
			if not boss.locked then
				table.insert(result, Leaderboards.raidBoard(boss.id))
			end
		end
	end

	return result
end

local function raidTabIcon() -- 1 equivalent call inferred from this helper
	for _, v17 in v16 do
		if Kit.hasIcon(v17) then
			return v17
		end
	end

	return "trophy"
end

local function valueOf(p)
	local v17

	if not p then
		return 0
	end

	v17 = p.ms or p.value
	return v17 or 0
end

local function hasMe(p, p2: number): boolean -- 2 equivalent calls inferred from this helper
	if not p.members then
		return p.id == p2
	end

	for _, member in p.members do
		if member.id == p2 then
			return true
		end
	end

	return false
end

local function myFirst(members, myId: number)
	for k, item in members do
		if item.id == myId then
			if k == 1 then
				return members
			end

			local result = { item }

			for k2, item2 in members do
				if k2 ~= k then
					table.insert(result, item2)
				end
			end

			return result
		end
	end

	return members
end

local function memberName(p)
	return p.display or p.name or "Survivor"
end

local function teamNames(list, oneLine: boolean, me: boolean?)
	if oneLine and me and #list > 1 then
		local item = list[1]
		return `{item.display or item.name or "Survivor"} +{#list - 1}`, nil
	end

	local displays = {}

	for k, item in list do
		displays[k] = item.display or item.name or "Survivor"
	end

	if #displays == 0 then
		return "Survivors", nil
	end

	if #displays <= 2 and (not oneLine or #displays ~= 2 or not (#displays[1] + #displays[2] > 22)) then
		return table.concat(displays, ", "), nil
	end

	if not oneLine then
		return `{displays[1]}, {displays[2]}`, table.concat(displays, ", ", 3)
	end

	if #displays[1] + #displays[2] > 22 then
		return `{displays[1]} +{#displays - 1}`, nil
	end

	return `{displays[1]}, {displays[2]} +{#displays - 2}`, nil
end

local function squadsOn()
	local success, result = pcall(function(): boolean
		local squadsOn2 = Leaderboards.squadsOn
		return squadsOn2 ~= nil and squadsOn2() == true
	end)

	return success and result == true
end

local function squadsIn(p: number) -- 2 equivalent calls inferred from this helper
	local success, result = pcall(function()
		local squadsIn2 = Leaderboards.squadsIn

		if squadsIn2 ~= nil then
			return squadsIn2(p) == true
		end

		local success, result = pcall(function(): boolean
			local squadsOn2 = Leaderboards.squadsOn
			return squadsOn2 ~= nil and squadsOn2() == true
		end)

		return success and result == true
	end)

	return success and result == true
end

local function allMapsIn(value: number?): boolean -- 2 equivalent calls inferred from this helper
	local allMapsIn2 = Leaderboards.allMapsIn

	if type(allMapsIn2) ~= "function" or type(value) ~= "number" then
		return true
	end

	local success, result = pcall(allMapsIn2, value)
	return not success or result == true
end

local function hasMaps(boardId: string): boolean -- 1 equivalent call inferred from this helper
	return boardId == "wave" or boardId == "hard"
end

local function mapTabs()
	local result = {}

	for _, map in Maps do
		if typeof(map) ~= "table" or not map.id or map.hidden then
			continue
		end

		table.insert(result, {
			id = map.id,
			name = map.name or map.id
		})
	end

	return result
end

local function mapName(map: string?)
	if not map then
		return nil
	end

	for _, map2 in Maps do
		if typeof(map2) == "table" and map2.id == map then
			return map2.name or map
		end
	end

	return map
end

local v17 = 34
local v18 = 0
local v19 = Vector2.new(58, 20)
local color2 = Color3.fromRGB(46, 112, 196)

local function useMapRow(squads: boolean, flag: boolean)
	v17 = flag and 48 or 34
	v18 = not squads and 0 or v17 + 8
	local v20

	if flag then
		v20 = Vector2.new(96, 32)
	else
		v20 = Vector2.new(58, 20)
	end

	v19 = v20
	local v21 = flag and 0 or v18
	v = v21 + 70
	v3 = v + 34 + 10
	v4 = v3 + 52
	vector2 = Vector2.new(620, v21 + 740)
end

local function squadCount(p) -- 2 equivalent calls inferred from this helper
	if p.squad then
		return p.squad
	end

	if p.members then
		return #p.members
	end

	return 1
end

local Leaderboard = {}
Leaderboard.__index = Leaderboard

local function seasonNow() -- 10 equivalent calls inferred from this helper
	return Leaderboards.seasonOf(Workspace:GetServerTimeNow())
end

local function makeRank(parent, p: number)
	return Kit.label({
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, p, 0.5, 0),
		Size = UDim2.fromOffset(width, width),
		FontFace = font.display,
		TextSize = textSize,
		TextColor3 = color.textDim,
		Parent = parent
	})
end

local function setRank(p, p2: number?) -- 6 equivalent calls inferred from this helper
	p.Text = not p2 and "-" or tostring(p2)
	local textSize5

	if v14 then
		textSize5 = textSize
	else
		textSize5 = p2 and p2 >= 100 and 17 or 20
	end

	p.TextSize = textSize5
end

local function makeFace(parent, p: number)
	if not PixelUi.on() then
		return Create("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, p, 0.5, 0),
			Size = UDim2.fromOffset(v8, v8),
			BackgroundColor3 = color.panelTop,
			BorderSizePixel = 0,
			Parent = parent
		}, { Create("UIStroke", {
				Color = color.panelEdge,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}) })
	end

	local image = PixelUi.image("ui_card", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, p - 3, 0.5, 0),
		Size = UDim2.fromOffset(v8 + 6, v8 + 6),
		Parent = parent
	})

	return Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(v8, v8),
		BackgroundColor3 = color.panelTop,
		BorderSizePixel = 0,
		Parent = image
	})
end

local function makeNames(parent, p: number)
	return Kit.label({
		AutoLocalize = false,
		Position = UDim2.fromOffset(p, 6),
		Size = UDim2.new(1, -p - v11, 0, v14 and 34 or 22),
		FontFace = font.heavy,
		TextSize = textSize2,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = parent
	}), (Kit.label({
		AutoLocalize = false,
		Position = UDim2.fromOffset(p, v14 and 42 or 28),
		Size = UDim2.new(1, -p - v11, 0, v14 and 34 or 16),
		FontFace = font.medium,
		TextSize = not v14 and 13 or v13.TEXT,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = parent
	}))
end

local function setNames(p, p2, text: string, value: string?, p3: number)
	if v14 and p3 < v7 then
		value = nil
	end

	local v20 = v14 and 34 or 22
	p.Text = text
	p2.Text = value or ""
	p2.Visible = value ~= nil
	p.Position = UDim2.new(p.Position.X, UDim.new(0, value and 6 or (p3 - v20) / 2))
end

local function makeValue(parent)
	return Kit.label({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -18, 0.5, 0),
		Size = UDim2.fromOffset(v11 - 24, v14 and 44 or 32),
		FontFace = font.display,
		TextSize = textSize3,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = parent
	})
end

local function setValue(p, text: string) -- 6 equivalent calls inferred from this helper
	p.Text = text
	local textSize5

	if v14 then
		textSize5 = if #text >= 7 then v13.TEXT else v13.BIG
	else
		textSize5 = #text >= 9 and 19 or #text >= 7 and 22 or 26
	end

	p.TextSize = textSize5
end

function Leaderboard.new(p, lobbyView)
	local object = setmetatable({}, Leaderboard)
	object.lobbyView = lobbyView
	object.myId = Players.LocalPlayer.UserId
	object.boardId = "wave"
	object.raidBoards = raidBoards()
	object.raidIndex = 1
	object.oneLine = Kit.isTouch()
	object.past = nil

	object.squads = squadsIn(seasonNow()) -- inferred equivalent call
	object.map = nil
	object.data = nil
	object.openToken = 0
	object.pixel = PixelUi.on()
	object.rows = {}
	object.scrollToMe = false

	local v20 = Kit.compact() or Kit.isTouch()
	object.compact = v20
	useLayout(v20)
	useMapRow(object.squads, v20)
	local size = if v20 then v13.WINDOW else vector2
	object.shop = ShopParts.window(p, {
		Name = "Leaderboard",
		Title = "Leaderboard",
		Icon = "trophy",
		Size = size,
		Compact = v20,
		Money = false,
		OnClose = function()
			object:close()
		end,
		Connections = lobbyView.connections
	})

	local body = object.shop.body
	local bodyHeight = size.Y - 56

	object.listLeft = not v20 and 16 or v13.RIGHT_X
	local listTop

	if v20 then
		listTop = v13.GAP + v18
	else
		listTop = v4
	end

	object.listTop = listTop
	local v21 = not v20 and 16 or v13.GAP

	object.tabs = {}
	local clone = table.clone(Leaderboards.order)

	if #object.raidBoards > 0 then
		table.insert(clone, "raid")
	end

	object.towerOn = Leaderboards.spec("tower") ~= nil and HolidayTab.dataOf(lobbyView.profile) ~= nil
	object.towerHardOn = object.towerOn and Leaderboards.spec("towerHard") ~= nil
	local count = #clone
	local v22 = (vector2.X - 32 - (count - 1) * 10) / count
	local v23 = v20 and count >= 4 and 2 or 1
	local v24 = (v13.LEFT_W - (v23 - 1) * 6) / v23

	for k, v25 in clone do
		local v26

		if v25 == "raid" then
			v26 = { title = "Raid", icon = 0 }
			v26.icon = raidTabIcon() -- inferred equivalent call
		else
			v26 = Leaderboards[v25]
		end

		local tabs = object.tabs
		local button = Kit.button
		local position

		if v20 then
			position = UDim2.fromOffset(v13.GAP + (k - 1) % v23 * (v24 + 6), v13.GAP + (k - 1) // v23 * (v13.TAB_H + 6))
		else
			position = UDim2.fromOffset(16 + (k - 1) * (v22 + 10), 14)
		end

		local size2

		if v20 then
			size2 = UDim2.fromOffset(v24, v13.TAB_H)
		else
			size2 = UDim2.fromOffset(v22, 46)
		end

		local v27 = {
			Position = position,
			Size = size2,
			Text = v26.title,
			Icon = v26.locked and "lock" or v26.icon,
			Kind = "secondary",
			TextSize = 0,
			OnClick = 0,
			Parent = 0
		}
		local textSize5

		if v20 then
			textSize5 = if v23 > 1 then v13.TAB_TEXT else v13.TEXT
		else
			textSize5 = count >= 4 and 16 or 18
		end

		v27.TextSize = textSize5
		function v27.OnClick()
			object:selectTab(v25)
		end
		v27.Parent = body
		tabs[v25] = button(v27)
	end

	object.mapTabs = {}

	if object.squads then
		local v25 = mapTabs()
		local mapKeys = {
			{ key = "", name = "All maps" }
		}

		for _, v26 in v25 do
			table.insert(mapKeys, { key = v26.id, name = v26.name })
		end

		local v26 = not v20 and 16 or v13.RIGHT_X + 2
		local mapRowW

		if v20 then
			mapRowW = size.X - v13.RIGHT_X - v13.GAP - 2
		else
			mapRowW = vector2.X - 32
		end

		local v27 = (mapRowW - (#mapKeys - 1) * 8) / #mapKeys
		object.mapRow = Create("Frame", {
			Position = UDim2.fromOffset(v26, not v20 and 68 or v13.GAP),
			Size = UDim2.fromOffset(mapRowW, v17),
			BackgroundTransparency = 1,
			Parent = body
		})

		object.mapKeys = mapKeys
		object.mapRowW = mapRowW
		object.firstMap = v25[1] and v25[1].id

		for k, v28 in mapKeys do
			object.mapTabs[v28.key] = Kit.button({
				Position = UDim2.fromOffset((k - 1) * (v27 + 8), 0),
				Size = UDim2.fromOffset(v27, v17),
				Text = v28.name,
				Kind = "secondary",
				TextSize = not v20 and 15 or v13.TAB_TEXT,
				OnClick = function()
					local v29

					if v28.key ~= "" then
						v29 = v28.key
					end

					object:selectMap(v29)
				end,
				Parent = object.mapRow
			})
		end
	end

	local position

	if v20 then
		position = UDim2.fromOffset(v13.GAP, v13.GAP)
	else
		position = UDim2.fromOffset(16, 14)
	end

	local size2

	if v20 then
		size2 = UDim2.fromOffset(v13.LEFT_W, math.ceil(count / v23) * (v13.TAB_H + 6) - 6)
	else
		size2 = UDim2.fromOffset(vector2.X - 32, 46)
	end

	object.towerHeader = Create("Frame", {
		Position = position,
		Size = size2,
		BackgroundColor3 = color.panelEdge,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Visible = false,
		Parent = body
	})

	Create("Frame", {
		Size = UDim2.new(0, 6, 1, 0),
		BackgroundColor3 = Color3.fromRGB(206, 40, 52),
		BorderSizePixel = 0,
		Parent = object.towerHeader
	})

	object.towerTitle = Kit.label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -24, 1, 0),
		FontFace = font.display,
		RichText = true,
		Text = v20 and "GIFT TOWER\n<font size=\"20\" color=\"#C8D2F0\">Top 100 at the end win a Holiday 2026 medal!</font>" or "GIFT TOWER  <font size=\"18\" color=\"#C8D2F0\">Top 100 at the end win a Holiday 2026 medal!</font>",
		TextSize = not v20 and 24 or v13.TEXT + 4,
		Fit = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = 2,
		Parent = object.towerHeader
	})

	if object.towerHardOn then
		object:buildTowerTabs(v20)
	end

	for _, label in object.shop.window.header:GetDescendants() do
		if label:IsA("TextLabel") and label.Text == "Leaderboard" then
			object.titleLabel = label
		end
	end

	local v25 = v13.GAP + math.ceil(count / v23) * (v13.TAB_H + 6)
	local position2

	if v20 then
		position2 = UDim2.fromOffset(v13.GAP + 4, v25 + 4)
	else
		position2 = UDim2.fromOffset(20, v)
	end

	local size3

	if v20 then
		size3 = UDim2.fromOffset(v13.LEFT_W - 8, 40)
	else
		size3 = UDim2.new(1, -40 - v2 * 2 - 10 - 8, 0, 34)
	end

	local parent = Create("Frame", {
		Position = position2,
		Size = size3,
		BackgroundTransparency = 1,
		Parent = body
	}, {
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	Kit.icon("clock", {
		Size = UDim2.fromOffset(v20 and 34 or 26, v20 and 34 or 26),
		LayoutOrder = 1,
		Parent = parent
	})

	object.seasonName = Kit.label({
		Size = UDim2.fromOffset(0, v20 and 40 or 34),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		TextSize = not v20 and 20 or v13.TEXT,
		TextColor3 = color.selected,
		Outline = 1.5,
		LayoutOrder = 2,
		Parent = parent
	})

	local label = Kit.label
	local position3

	if v20 then
		position3 = UDim2.fromOffset(v13.GAP + 4, v25 + 44)
	end

	local v26 = {
		Position = position3,
		Size = UDim2.fromOffset(0, v20 and 36 or 34),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		TextSize = not v20 and 16 or v13.TEXT,
		TextColor3 = color.textDim,
		LayoutOrder = 3,
		Parent = 0
	}
	local parent2 = if v20 then body else parent
	v26.Parent = parent2
	object.seasonInfo = label(v26)

	local v27 = v25 + 86

	local label2 = Kit.label
	local anchorPoint

	if v20 then
		anchorPoint = Vector2.zero
	else
		anchorPoint = Vector2.new(1, 0)
	end

	local position4

	if v20 then
		position4 = UDim2.fromOffset(v13.GAP + 4, v27)
	else
		position4 = UDim2.new(1, -20, 0, v)
	end

	local size4

	if v20 then
		size4 = UDim2.fromOffset(v13.LEFT_W - 8, 36)
	else
		size4 = UDim2.fromOffset(v2 * 2 + 10 + 40, 34)
	end

	local v28 = {
		AnchorPoint = anchorPoint,
		Position = position4,
		Size = size4,
		FontFace = font.bold,
		Text = "Times count only for climbs from the bottom.",
		TextSize = not v20 and 16 or v13.TEXT,
		Fit = 12,
		TextWrapped = v20,
		TextColor3 = color.textDim,
		TextXAlignment = 0,
		Visible = false,
		Parent = 0
	}
	local textXAlignment

	if v20 then
		textXAlignment = Enum.TextXAlignment.Left
	else
		textXAlignment = Enum.TextXAlignment.Right
	end

	v28.TextXAlignment = textXAlignment

	v28.Parent = body
	object.towerNote = label2(v28)

	local button = Kit.button
	local anchorPoint2

	if v20 then
		anchorPoint2 = Vector2.zero
	else
		anchorPoint2 = Vector2.new(1, 0)
	end

	local position5

	if v20 then
		position5 = UDim2.fromOffset(v13.GAP, v27)
	else
		position5 = UDim2.new(1, -16 - v2 - 10, 0, v)
	end

	local size5

	if v20 then
		size5 = UDim2.fromOffset(v13.LEFT_W, v13.BUTTON_H)
	else
		size5 = UDim2.fromOffset(v2, 34)
	end

	object.thisButton = button({
		AnchorPoint = anchorPoint2,
		Position = position5,
		Size = size5,
		Text = "This Season",
		Kind = "secondary",
		TextSize = not v20 and 15 or v13.TEXT,
		OnClick = function()
			object:closeSeasonMenu()
			object:selectSeason(nil)
		end,
		Parent = body
	})

	local button2 = Kit.button
	local anchorPoint3

	if v20 then
		anchorPoint3 = Vector2.zero
	else
		anchorPoint3 = Vector2.new(1, 0)
	end

	local position6

	if v20 then
		position6 = UDim2.fromOffset(v13.GAP, v27 + v13.BUTTON_H + 6)
	else
		position6 = UDim2.new(1, -16, 0, v)
	end

	local size6

	if v20 then
		size6 = UDim2.fromOffset(v13.LEFT_W, v13.BUTTON_H)
	else
		size6 = UDim2.fromOffset(v2, 34)
	end

	object.pastButton = button2({
		AnchorPoint = anchorPoint3,
		Position = position6,
		Size = size6,
		Text = "Last Season",
		Kind = "secondary",
		TextSize = not v20 and 15 or v13.TEXT,
		OnClick = function()
			object:pressPast()
		end,
		Parent = body
	})

	local icon = Kit.icon
	local v29 = {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = 0,
		Rotation = 90,
		ZIndex = 3,
		Visible = false,
		Parent = 0
	}
	local size7

	if v20 then
		size7 = UDim2.fromOffset(20, 20)
	else
		size7 = UDim2.fromOffset(13, 13)
	end

	v29.Size = size7

	v29.Parent = object.pastButton.face
	object.pastArrow = icon("play", v29)

	object.about = Kit.label({
		Visible = not v20,
		Position = UDim2.fromOffset(20, v3),
		Size = UDim2.new(1, -32, 0, 22),
		FontFace = font.bold,
		TextSize = 16,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Fit = 12,
		Parent = body
	})

	if v20 and object.squads then
		object.mapNote = Kit.label({
			Position = UDim2.fromOffset(v13.GAP, v25 + 86 + v13.BUTTON_H * 2 + 14),
			Size = UDim2.fromOffset(v13.LEFT_W, 40),
			FontFace = font.bold,
			TextSize = 24,
			TextColor3 = color.textDim,
			TextWrapped = true,
			Fit = 16,
			Visible = false,
			Parent = body
		})

		local v30 = v25 + 86 + v13.BUTTON_H * 2 + 14 + 40

		if bodyHeight - 4 < v30 then
			object.mapNote:Destroy()
			object.mapNote = nil
		end
	end

	object.bossPicker = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, v3 - 4),
		Size = UDim2.fromOffset(210, 30),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = body
	})

	object.bossName = Kit.label({
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -64, 1, 0),
		FontFace = font.display,
		TextSize = 18,
		TextColor3 = color.selected,
		Outline = 1.5,
		Fit = 12,
		Parent = object.bossPicker
	})

	for _, v30 in { -1, 1 } do
		local parent3 = Create("TextButton", {
			AnchorPoint = Vector2.new(v30 < 0 and 0 or 1, 0.5),
			Position = UDim2.fromScale(v30 < 0 and 0 or 1, 0.5),
			Size = UDim2.fromOffset(30, 30),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Parent = object.bossPicker
		})

		local icon2 = Kit.icon("play", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(22, 22),
			Parent = parent3
		})

		if v30 < 0 then
			Kit.flipIcon(icon2)
		end

		parent3.Activated:Connect(function()
			object:stepBoss(v30)
		end)
	end

	object.columns = Create("Frame", {
		Visible = not v20,
		Position = UDim2.fromOffset(18, v3 + 30),
		Size = UDim2.new(1, -36, 0, 18),
		BackgroundTransparency = 1,
		Parent = body
	})

	for _, v30 in {
		{ text = "#", x = 10, width = width, align = Enum.TextXAlignment.Center },
		{ text = "SURVIVOR", x = v9, width = 200, align = Enum.TextXAlignment.Left }
	} do
		local label3 = Kit.label({
			Position = UDim2.fromOffset(v30.x, 0),
			Size = UDim2.fromOffset(v30.width, 18),
			FontFace = font.heavy,
			Text = v30.text,
			TextSize = 13,
			TextColor3 = color.textDim,
			TextXAlignment = v30.align,
			Parent = object.columns
		})

		if v30.text == "SURVIVOR" then
			object.nameColumn = label3
		end
	end

	object.valueColumn = Kit.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 0),
		Size = UDim2.fromOffset(v11, 18),
		FontFace = font.heavy,
		TextSize = 13,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = object.columns
	})
	local v30

	if v20 then
		v30 = bodyHeight - v13.GAP * 3 - v7 - v18
	else
		v30 = bodyHeight - v4 - v7 - 16 - 10
	end

	object.listHeight = v30
	object.list = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(object.listLeft, object.listTop),
		Size = UDim2.new(1, -object.listLeft - v21 + 10, 0, v30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = color.textDim,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		VerticalScrollBarInset = Enum.ScrollBarInset.Always,
		Selectable = false,
		Parent = body
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		Create("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 2),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 6)
		})
	})

	object.status = Kit.label({
		Position = UDim2.fromOffset(object.listLeft, object.listTop),
		Size = UDim2.new(1, -object.listLeft - v21, 0, v30),
		FontFace = font.bold,
		TextSize = not v20 and 18 or v13.TEXT,
		TextColor3 = color.textDim,
		TextWrapped = true,
		Visible = false,
		Parent = body
	})

	local icon2 = Kit.icon
	local v31 = {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = 0,
		Size = 0,
		Visible = false,
		Parent = 0
	}
	local position7

	if v20 then
		position7 = UDim2.new(0.5, (v13.RIGHT_X - v13.GAP) / 2, 0, object.listTop + v30 / 2 - 30)
	else
		position7 = UDim2.new(0.5, 0, 0, v4 + v30 / 2 - 30)
	end

	v31.Position = position7

	v31.Size = UDim2.fromOffset(84, 84)

	v31.Parent = body
	object.lockIcon = icon2("lock", v31)

	if object.pixel then
		local image = PixelUi.image
		local v32 = {
			AnchorPoint = Vector2.new(0, 1),
			Position = 0,
			Size = 0,
			ImageTransparency = 0.1,
			Parent = 0
		}
		local position8

		if v20 then
			position8 = UDim2.new(0, v13.RIGHT_X + 2, 1, -v13.GAP)
		else
			position8 = UDim2.new(0, 18, 1, -16)
		end

		v32.Position = position8
		local size8

		if v20 then
			size8 = UDim2.new(1, -v13.RIGHT_X - v13.GAP - 2, 0, v7)
		else
			size8 = UDim2.new(1, -36, 0, v7)
		end

		v32.Size = size8

		v32.Parent = body
		object.footer = image("ui_card", v32)

		PixelUi.image("ui_card_selected", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0,
			Parent = object.footer
		})
	else
		object.footer = Create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 18, 1, -16),
			Size = UDim2.new(1, -36, 0, v7),
			BackgroundColor3 = color.header,
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			Parent = body
		}, { Create("UIStroke", {
				Color = color.selected,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}) })
	end

	object.footerRank = makeRank(object.footer, 10)
	object.footerFace = makeFace(object.footer, v9)
	object.footerFace.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=60&h=60", object.myId)
	local names, footerSub = makeNames(object.footer, v10)
	object.footerTitle = names
	object.footerSub = footerSub
	Kit.fitText(object.footerSub, 10)
	object.footerTitle.TextColor3 = color.selected
	object.footerValue = makeValue(object.footer)
	object.footerValue.TextColor3 = color.selected
	object.footerMedal = Kit.icon("medalGold", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -v11 - 2, 0.5, 0),
		Size = UDim2.fromOffset(40, 40),
		Visible = false,
		Parent = object.footer
	})

	object:createSeasonMenu(body)
	object.bodyWidth = size.X
	object.bodyHeight = bodyHeight
	object:createTeamTip(body)

	object.baseListHeight = v30
	object.curListTop = object.listTop
	object.shiftables = {}

	if not object.squads then
		return object
	end

	local v32

	if v20 then
		v32 = { object.list, object.status, object.lockIcon }
	else
		v32 = {
			parent,
			object.thisButton.root,
			object.pastButton.root,
			object.about,
			object.bossPicker,
			object.columns,
			object.list,
			object.status,
			object.lockIcon,
			object.seasonMenu
		}
	end

	for _, gui in v32 do
		table.insert(object.shiftables, { gui = gui, position = gui.Position })
	end

	object.listSize = object.list.Size
	object.statusSize = object.status.Size

	return object
end

function Leaderboard:viewedSquads()
	if not self.squads then
		return false
	end

	local v20

	if self.past and self.past >= 1 then
		v20 = self.past
	else
		v20 = seasonNow() -- inferred equivalent call
	end

	return squadsIn(v20) -- inferred equivalent call
end

function Leaderboard:placeMapRow(visible: boolean)
	if not self.mapRow then
		return
	end

	self.mapRow.Visible = visible
	local v20 = visible and 0 or -v18

	for _, shiftable in self.shiftables do
		shiftable.gui.Position = shiftable.position + UDim2.fromOffset(0, v20)
	end

	self.list.Size = self.listSize + UDim2.fromOffset(0, -v20)
	self.status.Size = self.statusSize + UDim2.fromOffset(0, -v20)
	self.listHeight = self.baseListHeight - v20
	self.curListTop = self.listTop + v20
end

function Leaderboard:createSeasonMenu(parent)
	self.menuCatcher = Create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Selectable = false,
		ZIndex = 50,
		Visible = false,
		Parent = parent
	})

	self.menuCatcher.Activated:Connect(function()
		self:closeSeasonMenu()
	end)

	if self.pixel then
		self.menuPad = PixelUi.ART_SCALE * 2
		local image = PixelUi.image
		local anchorPoint

		if self.compact then
			anchorPoint = Vector2.new(0, 1)
		else
			anchorPoint = Vector2.new(1, 0)
		end

		local position

		if self.compact then
			position = UDim2.new(0, v13.RIGHT_X, 1, -v13.GAP)
		else
			position = UDim2.new(1, -16, 0, v + 34 + 6)
		end

		self.seasonMenu = image("ui_panel", {
			AnchorPoint = anchorPoint,
			Position = position,
			Size = UDim2.fromOffset(v2, v5),
			ZIndex = 51,
			Visible = false,
			Parent = parent
		})
	else
		self.menuPad = 4
		self.seasonMenu = Create("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -16, 0, v + 34 + 6),
			Size = UDim2.fromOffset(v2, v5),
			BackgroundColor3 = color.panel,
			BorderSizePixel = 0,
			ZIndex = 51,
			Visible = false,
			Parent = parent
		}, { Create("UIStroke", {
				Color = color.panelEdge,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}) })
	end

	self.seasonMenuList = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(self.menuPad, self.menuPad),
		Size = UDim2.new(1, -self.menuPad * 2, 1, -self.menuPad * 2),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = color.textDim,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Selectable = false,
		Parent = self.seasonMenu
	}, {
		Create("UIListLayout", {
			Padding = UDim.new(0, v5 - v12),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 3),
			PaddingRight = UDim.new(0, 3),
			PaddingTop = UDim.new(0, 3),
			PaddingBottom = UDim.new(0, 3)
		})
	})

	Gamepad.register(self.seasonMenu, {
		priority = 11,
		back = function()
			self:closeSeasonMenu()
		end
	})
end

function Leaderboard:openSeasonMenu()
	local v20 = seasonNow() - 1 -- inferred equivalent call

	for _, guiObject in self.seasonMenuList:GetChildren() do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	local v21 = v20 > 6

	for i = v20, 1, -1 do
		Kit.button({
			Size = UDim2.new(1, v21 and -8 or 0, 0, v12),
			Text = `Season {i}`,
			Kind = i == self.past and "accent" or "secondary",
			TextSize = textSize4,
			LayoutOrder = v20 - i,
			OnClick = function()
				self:closeSeasonMenu()
				self:selectSeason(i)
			end,
			Parent = self.seasonMenuList
		})
	end

	local v22 = math.min(v20, 6)
	self.seasonMenu.Size = UDim2.fromOffset(v2, v22 * v5 + 4 + 6 + (self.menuPad - 4) * 2)
	self.seasonMenuList.CanvasPosition = Vector2.zero
	self.menuCatcher.Visible = true
	self.seasonMenu.Visible = true
end

function Leaderboard:closeSeasonMenu()
	self.seasonMenu.Visible = false
	self.menuCatcher.Visible = false
end

function Leaderboard:pressPast()
	local v20 = seasonNow() - 1 -- inferred equivalent call

	if not (v20 >= 2) then
		self:selectSeason((math.max(v20, 0)))
	elseif self.seasonMenu.Visible then
		self:closeSeasonMenu()
	else
		self:openSeasonMenu()
	end
end

function Leaderboard:row(layoutOrder: number)
	local row = self.rows[layoutOrder]

	if row then
		return row
	end

	local stroke = nil
	local mineEdge = nil
	local v20

	if self.pixel then
		v20 = Create("TextButton", {
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, v6),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			Parent = self.list
		})

		PixelUi.image("ui_inset", {
			Size = UDim2.fromScale(1, 1),
			ImageTransparency = 0.2,
			ZIndex = 0,
			Parent = v20
		})

		mineEdge = PixelUi.image("ui_card_selected", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0,
			Visible = false,
			Parent = v20
		})
	else
		v20 = Create("TextButton", {
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, v6),
			BackgroundColor3 = color.inset,
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			Parent = self.list
		})

		stroke = Create("UIStroke", {
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = v20
		})
	end

	local rank = makeRank(v20, 10)
	local v21 = makeFace(v20, v9)
	local names, handle = makeNames(v20, v10)
	local v22 = {
		button = v20,
		stroke = stroke,
		mineEdge = mineEdge,
		rank = rank,
		face = v21,
		faceRoot = 0,
		team = 0,
		name = 0,
		handle = 0,
		value = 0,
		userId = nil,
		members = nil
	}

	if self.pixel then
		v21 = v21.Parent
	end

	v22.faceRoot = v21
	v22.team = self:makeTeamFaces(v20)
	v22.name = names
	v22.handle = handle
	v22.value = makeValue(v20)

	self.rows[layoutOrder] = v22
	local v23 = Vector2.zero
	v20.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1
		then
			v23 = self.list.CanvasPosition
		end
	end)
	v20.Activated:Connect(function()
		if not self:teamTipFor(v22) or (self.list.CanvasPosition - v23).Magnitude > 6 then
			return
		end

		if self.teamTip.row == v22 and self.teamTip.frame.Visible then
			self:hideTeamTip()
			return
		end

		Sounds.play("UIClick")
		self:showTeamTip(v22, true)
	end)
	v20.SelectionGained:Connect(function()
		if self:teamTipFor(v22) then
			self:showTeamTip(v22, false)
		end
	end)
	v20.SelectionLost:Connect(function()
		if self.teamTip.row == v22 then
			self:hideTeamTip()
		end
	end)
	return v22
end

function Leaderboard:teamTipFor(p)
	local v20 = self.oneLine and p.button.Visible

	if v20 then
		if p.members == nil then
			return false
		end

		return #p.members >= 2
	end

	return v20
end

function Leaderboard:createTeamTip(parent)
	local width2 = self.compact and 380 or 260
	local textSize5 = not self.compact and 18 or v13.TEXT
	local v20

	if self.pixel then
		v20 = PixelUi.image("ui_tooltip", {
			Name = "TeamTip",
			Size = UDim2.fromOffset(width2, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Visible = false,
			ZIndex = 40,
			Parent = parent
		})
	else
		v20 = Create("Frame", {
			Name = "TeamTip",
			Size = UDim2.fromOffset(width2, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = color.panelEdge,
			BackgroundTransparency = 0.04,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 40,
			Parent = parent
		}, { Create("UIStroke", {
				Color = color.selected,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}) })
	end

	Create("UIPadding", {
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 13),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
		Parent = v20
	})

	Create("UIListLayout", {
		Padding = UDim.new(0, 2),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = v20
	})
	Kit.label({
		Size = UDim2.new(1, 0, 0, textSize5 + 4),
		FontFace = font.display,
		Text = "TEAM",
		TextSize = textSize5 * 0.8,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 0,
		ZIndex = 41,
		Parent = v20
	})

	local labels = {}

	for i = 1, 4 do
		labels[i] = Kit.label({
			AutoLocalize = false,
			Size = UDim2.new(1, 0, 0, textSize5 + 6),
			FontFace = font.heavy,
			TextSize = textSize5,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = i,
			ZIndex = 41,
			Parent = v20
		})
	end

	self.teamTip = {
		frame = v20,
		labels = labels,
		row = nil,
		token = 0,
		width = width2,
		touch = false
	}

	self.list:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if self.teamTip.touch and v20.Visible then
			self:hideTeamTip()
		end
	end)
end

function Leaderboard:showTeamTip(row, touch: boolean)
	local teamTip = self.teamTip

	for k, label in teamTip.labels do
		local member = row.members[k]
		label.Visible = member ~= nil

		if not member then
			continue
		end

		label.Text = member.display or member.name or "Survivor"
		local textColor

		if member.id == self.myId then
			textColor = color.selected
		else
			textColor = color.text
		end

		label.TextColor3 = textColor
	end

	local parent = teamTip.frame.Parent
	local v20 = parent.AbsoluteSize.X / self.bodyWidth

	if v20 <= 0 then
		return
	end

	local v21 = (row.button.AbsolutePosition.Y - parent.AbsolutePosition.Y) / v20
	local v22 = (row.button.AbsolutePosition.X - parent.AbsolutePosition.X) / v20
	local v23 = (not self.compact and 18 or v13.TEXT) * (#row.members + 1) + 60
	local v24 = math.clamp(v22 + v10, 8, self.bodyWidth - teamTip.width - 8)
	local v25 = v21 + v6 + 4

	if v25 + v23 > self.bodyHeight - 8 then
		v25 = math.max(8, v21 - v23 - 4)
	end

	teamTip.frame.Position = UDim2.fromOffset(v24, v25)
	teamTip.frame.Visible = true
	teamTip.row = row
	teamTip.touch = touch
	teamTip.token += 1

	if touch then
		local token = teamTip.token
		task.delay(4, function()
			if teamTip.token == token then
				self:hideTeamTip()
			end
		end)
	end
end

function Leaderboard:hideTeamTip()
	local teamTip = self.teamTip

	if not teamTip then
		return
	end

	teamTip.token += 1
	teamTip.frame.Visible = false
	teamTip.row = nil
	teamTip.touch = false
end

function Leaderboard:makeTeamFaces(parent)
	local v20 = Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, v9, 0.5, 0),
		Size = UDim2.fromOffset(v8, v8),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = parent
	})

	local faces = {}

	for i = 1, 4 do
		faces[i] = Create("ImageLabel", {
			BackgroundColor3 = color.panelTop,
			BorderSizePixel = 0,
			Parent = v20
		}, {
			Create("UIStroke", {
				Color = color.panelEdge,
				Thickness = 1,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			})
		})
	end

	return { holder = v20, faces = faces, ids = {} }
end

function Leaderboard:setTeamFaces(p, list)
	local v20 = math.min(#list, 4)
	local v21 = (v8 - 2) / 2

	for k, face in p.faces do
		local item = list[k]
		face.Visible = k <= v20 and item ~= nil

		if not face.Visible then
			continue
		end

		local v22 = (k - 1) % 2
		local v23 = (k - 1) // 2
		local v24 = v22 * (v21 + 2)
		local v25 = v23 * (v21 + 2)

		if v20 == 2 then
			v25 = (v8 - v21) / 2
		elseif v20 == 3 and k == 3 then
			v24 = (v8 - v21) / 2
		end

		face.Position = UDim2.fromOffset(v24, v25)
		face.Size = UDim2.fromOffset(v21, v21)

		if p.ids[k] == item.id then
			continue
		end

		p.ids[k] = item.id
		face.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=60&h=60", item.id)
	end
end

function Leaderboard.squadChip(p, state)
	if state.squadChip then
		return state.squadChip
	end

	state.squadChip = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -v11 + 2, 0.5, 0),
		Size = UDim2.fromOffset(v19.X, v19.Y),
		BackgroundColor3 = color2,
		BorderSizePixel = 0,
		Visible = false,
		Parent = state.button
	}, { Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.heavy,
		Text = "SQUAD",
		TextSize = p.compact and 22 or 12,
		Outline = 1.5,
		Fit = 9,
		Parent = state.squadChip
	})

	return state.squadChip
end

function Leaderboard:setNameRoom(data, flag: boolean)
	local v20 = v11 + (not flag and 0 or v19.X + 6)
	data.name.Size = UDim2.new(1, -v10 - v20, 0, data.name.Size.Y.Offset)
	data.handle.Size = UDim2.new(1, -v10 - v20, 0, data.handle.Size.Y.Offset)

	if data.nameGrid then
		data.nameGrid.holder.Size = UDim2.new(1, -v10 - v20, 1, -8)
	end
end

function Leaderboard:fillTeamRow(state, p: number, data)
	local me = hasMe(data, self.myId) -- inferred equivalent call

	if state.mineEdge then
		state.mineEdge.Visible = me
	else
		local stroke = state.stroke
		local color3 = if me then color.selected else color.panelEdge
		stroke.Color = color3
		state.stroke.Transparency = me and 0 or 0.3
	end

	setRank(state.rank, p) -- inferred equivalent call
	local members = myFirst(data.members, self.myId)
	state.members = members
	local visible = #members <= 1
	state.faceRoot.Visible = visible
	state.team.holder.Visible = not visible

	if visible then
		local id = members[1] and members[1].id

		if id and state.userId ~= id then
			state.userId = id
			state.face.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=60&h=60", id)
		end
	else
		self:setTeamFaces(state.team, members)
	end

	local visible2 = not Leaderboards.isRaid(self.boardId) and #members >= 2

	if visible2 or state.squadChip then
		local squadChip = self:squadChip(state)
		squadChip.Visible = visible2
	end

	local v20 = not self.oneLine and #members >= 3
	state.name.Visible = not v20

	if v20 then
		state.handle.Visible = false
		local teamNameGrid = self:teamNameGrid(state)
		teamNameGrid.holder.Visible = true

		for k, label in teamNameGrid.labels do
			local v21 = members[k]
			label.Visible = v21 ~= nil

			if not v21 then
				continue
			end

			label.Text = v21.display or v21.name or "Survivor"
			local textColor = if me then color.selected else color.text
			label.TextColor3 = textColor
		end
	else
		if state.nameGrid then
			state.nameGrid.holder.Visible = false
		end

		local v21, v22

		if visible and members[1] then
			local v23 = members[1]
			v21 = v23.display or v23.name or "Survivor"

			if v23.display and v23.name then
				v22 = `@{v23.name}`
			end
		else
			v21, v22 = teamNames(members, self.oneLine, me)
		end

		setNames(state.name, state.handle, v21, v22, v6)
		local name = state.name
		local textColor = if me then color.selected else color.text
		name.TextColor3 = textColor
	end

	self:setNameRoom(state, visible2)
	setValue(state.value, Leaderboards.valueText(self.boardId, data and (data.ms or data.value or 0) or 0)) -- inferred equivalent call
	local value = state.value
	local textColor = if me then color.selected else color.text
	value.TextColor3 = textColor
	state.button.Visible = true
end

function Leaderboard:teamNameGrid(state)
	if state.nameGrid then
		return state.nameGrid
	end

	local v20 = Create("Frame", {
		Position = UDim2.fromOffset(v10, 4),
		Size = UDim2.new(1, -v10 - v11, 1, -8),
		BackgroundTransparency = 1,
		Parent = state.button
	})

	local labels = {}

	for i = 1, 4 do
		local v21 = (i - 1) % 2
		labels[i] = Kit.label({
			AutoLocalize = false,
			Position = UDim2.new(v21 * 0.5, v21 * 4, (i - 1) // 2 * 0.5, 0),
			Size = UDim2.new(0.5, -4, 0.5, 0),
			FontFace = font.heavy,
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = v20
		})
	end

	state.nameGrid = { holder = v20, labels = labels }
	return state.nameGrid
end

function Leaderboard:fillRow(state, p: number, data)
	if data.members then
		self:fillTeamRow(state, p, data)
		return
	end

	state.faceRoot.Visible = true
	state.team.holder.Visible = false
	state.members = nil
	state.name.Visible = true

	if state.squadChip then
		state.squadChip.Visible = false
		self:setNameRoom(state, false)
	end

	if state.nameGrid then
		state.nameGrid.holder.Visible = false
	end

	local visible = data.id == self.myId

	if state.mineEdge then
		state.mineEdge.Visible = visible
	else
		local stroke = state.stroke
		local color3

		if visible then
			color3 = color.selected
		else
			color3 = color.panelEdge
		end

		stroke.Color = color3
		state.stroke.Transparency = visible and 0 or 0.3
	end

	setRank(state.rank, p) -- inferred equivalent call

	if state.userId ~= data.id then
		state.userId = data.id
		state.face.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=60&h=60", data.id)
	end

	local display = data.display or data.name or "Survivor"
	local v20

	if data.display and data.name then
		v20 = `@{data.name}`
	end

	setNames(state.name, state.handle, display, v20, v6)
	local name = state.name
	local textColor = if visible then color.selected else color.text
	name.TextColor3 = textColor
	setValue(state.value, Leaderboards.valueText(self.boardId, data and (data.ms or data.value or 0) or 0)) -- inferred equivalent call
	local value = state.value
	local textColor2 = if visible then color.selected else color.text
	value.TextColor3 = textColor2
	state.button.Visible = true
end

local function myLine(items, myId: number, rank: number?)
	for k, item in items do
		if hasMe(item, myId) then -- inferred equivalent call
			return k, item
		end
	end

	if rank and items[rank] and not items[rank].members then
		return rank, items[rank]
	end

	return nil, nil
end

local function youAre(rank: number, value: number?) -- 2 equivalent calls inferred from this helper
	local v20 = (value or 1) - 1

	if v20 >= 1 then
		return `You and {v20} squadmate{v20 == 1 and "" or "s"} are #{rank}!`
	end

	return `You're #{rank}!`
end

local function chaseLine(boardId: string, p: number, p2: string) -- 1 equivalent call inferred from this helper
	if boardId == "kills" then
		return `Kill {Leaderboards.format("kills", p)} more zombies to {p2}`
	end

	return `Reach wave {p} to {p2}`
end

function Leaderboard:setFooterMedal(visible: boolean)
	self.footerMedal.Visible = visible
	local udim = UDim.new(1, -v10 - v11 - (visible and 46 or 0))

	for _, v20 in { self.footerTitle, self.footerSub } do
		v20.Size = UDim2.new(udim, v20.Size.Y)
	end
end

function Leaderboard:renderPastFooter()
	local data = self.data
	local v20 = not (data and data.me) and {} or data.me
	local v21 = not (data and data.list) and {} or data.list
	local rank = v20.rank
	local _, v22 = myLine(v21, self.myId, rank)
	local ms

	if v22 then
		ms = v22 and (v22.ms or v22.value or 0) or 0
	else
		ms = v20.ms or v20.value or 0
	end

	local v23

	if self.map == nil then
		v23 = false
	else
		v23 = Leaderboards.mapMedals ~= true
	end

	local v24

	if data and data.status == "ok" and not (v20.dev or v23) then
		v24 = Leaderboards.medalOf(rank)
	end

	setRank(self.footerRank, rank) -- inferred equivalent call
	self:setFooterMedal(v24 ~= nil)

	if v24 then
		Kit.setIcon(self.footerMedal, Leaderboards.medalById[v24].icon)
	end

	local v25, v26

	if data then
		if data.status == "none" then
			v25 = `Season {seasonNow()} is the very first season` -- inferred equivalent call
			v26 = "No past seasons yet"
		elseif data.status == "ok" then
			if v20.dev then
				v26 = "Developer account"

				if self.compact then
					v25 = "Dev runs don't count"
				else
					v25 = "Dev runs don't count on the board"
				end
			elseif rank then
				local v27 = v20.squad

				if not v27 then
					if v22 then
						v27 = squadCount(v22) -- inferred equivalent call
					else
						v27 = 1
					end
				end

				local v28 = v27 - 1

				if v28 >= 1 then
					v26 = `You and {v28} squadmate{v28 == 1 and "" or "s"} finished #{rank}!`
				else
					v26 = `You finished #{rank}!`
				end

				if v23 then
					v25 = "Map boards show ranks only, no medals"
				else
					v25 = v15[v24]
				end
			else
				v26 = `Not in the Top {data.size}`

				if v23 then
					v25 = "Map boards show ranks only, no medals"
				else
					v25 = "Make the Top 100 this season to earn a medal!"
				end
			end
		else
			v26 = "Your result"
			v25 = "Rank unavailable right now"
		end
	else
		v26 = "Your result"
		v25 = "Loading your rank..."
	end

	setNames(self.footerTitle, self.footerSub, v26, v25, v7)
	setValue(self.footerValue, not (ms > 0) and "-" or Leaderboards.valueText(self.boardId, ms)) -- inferred equivalent call
end

function Leaderboard:renderRaidFooter(p)
	local data = self.data
	local v20 = not (data and data.me) and {} or data.me
	local v21 = not (data and data.list) and {} or data.list
	local rank = v20.rank
	local ms

	if rank and v21[rank] then
		local v22 = v21[rank]
		ms = v22 and (v22.ms or v22.value or 0) or 0
	else
		ms = v20.ms or v20.value
	end

	setRank(self.footerRank, rank) -- inferred equivalent call
	local v22, v23

	if data then
		if data.status == "ok" then
			if v20.dev then
				v22 = "Developer account"

				if self.compact then
					v23 = "Dev runs don't count"
				else
					v23 = "Dev runs don't count on the board"
				end
			elseif rank == 1 then
				v22 = "Your best: #1"
				v23 = "Your team is the fastest. Keep it!"
			elseif rank then
				v22 = `Your best: #{rank}`
				local raidTime = Leaderboards.raidTime
				local v24 = v21[rank - 1]
				v23 = `Clear in under {raidTime(v24 and (v24.ms or v24.value or 0) or 0)} to pass #{rank - 1}`
			elseif ms and ms > 0 then
				v22 = `Not in the Top {data.size or 100} yet`

				if data.cutoff then
					v23 = `Clear in under {Leaderboards.raidTime(data.cutoff)} to get on the board`
				else
					v23 = "Keep raiding to get on the board"
				end
			else
				v23 = `Clear the {p.short} to get on the board`
				v22 = "No clear yet"
			end
		else
			v22 = "Your best"
			v23 = "Rank unavailable right now"
		end
	else
		v22 = "Your best"
		v23 = "Loading your rank..."
	end

	setNames(self.footerTitle, self.footerSub, v22, v23, v7)
	setValue(self.footerValue, not (ms and ms > 0) and "-" or Leaderboards.raidTime(ms)) -- inferred equivalent call
end

function Leaderboard:renderTowerFooter()
	local data = self.data
	local v20 = not (data and data.me) and { value = 0 } or data.me
	local v21 = not (data and data.list) and {} or data.list
	local rank = v20.rank
	local v22, v23 = myLine(v21, self.myId, rank)
	local v24

	if v23 then
		v24 = v23 and (v23.ms or v23.value or 0) or 0
	else
		v24 = v20.value or 0
	end

	setRank(self.footerRank, rank) -- inferred equivalent call
	local v25, v26

	if data then
		if data.status == "ok" then
			if v20.dev then
				v25 = "Developer account"

				if self.compact then
					v26 = "Dev runs don't count"
				else
					v26 = "Dev runs don't count on the board"
				end
			elseif v24 > 0 then
				v25 = `Your best: {v24} {v24 == 1 and "step" or "steps"}`

				if rank == 1 then
					v26 = "The highest climber. Keep it!"
				elseif rank then
					local v27

					if v22 then
						v27 = v21[v22 - 1]
					end

					if v27 and v24 < (v27 and (v27.ms or v27.value or 0) or 0) then
						v26 = `Climb {(v27 and (v27.ms or v27.value or 0) or 0) - v24} more {(v27 and (v27.ms or v27.value or 0) or 0) - v24 == 1 and "step" or "steps"} to pass #{v27.rank or rank - 1}`
					else
						v26 = "Keep climbing!"
					end
				elseif data.cutoff then
					v26 = `Not ranked yet · reach {data.cutoff + 1} steps`
				else
					v26 = "Not ranked yet"
				end
			else
				v25 = "Not ranked yet"

				if self.boardId == "towerHard" then
					v26 = "Climb Hard to get on the board"
				else
					v26 = "Climb the Gift Tower to get on the board"
				end
			end
		else
			v25 = "Your best"
			v26 = "Rank unavailable right now"
		end
	else
		v25 = "Your best"
		v26 = "Loading your rank..."
	end

	setNames(self.footerTitle, self.footerSub, v25, v26, v7)
	setValue(self.footerValue, not (v24 > 0) and "-" or Leaderboards.format("tower", v24)) -- inferred equivalent call
end

function Leaderboard:renderFooter()
	if self.past ~= nil then
		self:renderPastFooter()
		return
	end

	self:setFooterMedal(false)
	local spec = Leaderboards.spec(self.boardId)

	if spec and spec.raid then
		self:renderRaidFooter(spec)
		return
	end

	if spec and spec.tower then
		self:renderTowerFooter()
		return
	end

	local data = self.data
	local boardId = self.boardId
	local v20 = not (data and data.me) and { value = 0 } or data.me
	local v21 = not (data and data.list) and {} or data.list
	local rank = v20.rank
	local v22, v23 = myLine(v21, self.myId, rank)
	local v24

	if v23 then
		v24 = v23 and (v23.ms or v23.value or 0) or 0
	else
		v24 = v20.value or 0
	end

	local v25 = v20.squad

	if not v25 then
		if v23 then
			v25 = squadCount(v23) -- inferred equivalent call
		else
			v25 = 1
		end
	end

	setRank(self.footerRank, rank) -- inferred equivalent call
	local v26 = boardId == "kills"
	local v27, v28

	if data then
		if data.status == "ok" then
			if v20.dev then
				v27 = "Developer account"

				if self.compact then
					v28 = "Dev runs don't count"
				else
					v28 = "Dev runs don't count on the board"
				end
			elseif rank == 1 then
				v27 = youAre(1, v25) -- inferred equivalent call

				if v25 > 1 then
					v28 = "Your squad is on top. Keep it!"
				else
					v28 = "You're the top survivor. Keep it!"
				end
			elseif rank then
				local v29

				if v22 then
					v29 = v21[v22 - 1]
				end

				v27 = youAre(rank, v25) -- inferred equivalent call

				if v29 then
					local ms = v29 and (v29.ms or v29.value or 0) or 0
					local v30

					if v26 then
						v30 = ms - v24 + 1
					else
						v30 = ms + 1
					end

					v28 = chaseLine(boardId, v30, `pass #{v29.rank or rank - 1}`) -- inferred equivalent call
				else
					v28 = "Keep playing to climb the board"
				end
			elseif v24 > 0 then
				v27 = `Not in the Top {data.size} yet`

				if data.cutoff then
					local v29

					if v26 then
						v29 = data.cutoff - v24 + 1
					else
						v29 = data.cutoff + 1
					end

					if boardId == "kills" then
						v28 = `Kill {Leaderboards.format("kills", v29)} more zombies to get on the board`
					else
						v28 = `Reach wave {v29} to get on the board`
					end
				else
					v28 = "Keep playing to get on the board"
				end
			else
				v27 = "You're not ranked yet"
				v28 = "Finish a match to get on the board"
			end
		else
			v27 = "Your best"
			v28 = "Rank unavailable right now"
		end
	else
		v27 = "Your best"
		v28 = "Loading your rank..."
	end

	local v29 = self.map
		and seasonNow() == 2 -- inferred equivalent call
		and data
		and data.status == "ok"
		and not v20.dev
		and (rank == nil or rank == 1)
		and "Map boards give medals and crowns too!"
		or v28

	setNames(self.footerTitle, self.footerSub, v27, v29, v7)
	setValue(self.footerValue, not (v24 > 0) and "-" or Leaderboards.format(boardId, v24)) -- inferred equivalent call
end

function Leaderboard:renderSeason()
	local v20 = seasonNow() -- inferred equivalent call
	local past = self.past
	local spec = Leaderboards.spec(self.boardId)
	local visible

	if spec == nil then
		visible = false
	else
		visible = spec.tower == true
	end

	self.thisButton.root.Visible = not visible
	self.pastButton.root.Visible = not visible
	self.towerNote.Visible = visible

	if visible then
		local data = HolidayTab.dataOf(self.lobbyView.profile)
		self.seasonName.Text = "HOLIDAY 2026"
		self.seasonInfo.Text = not (data and data.endsAt) and ""
			or `Ends in {Leaderboards.timeLeft((math.max(0, data.endsAt - Workspace:GetServerTimeNow())))}`
	else
		self.thisButton.setKind(past == nil and "accent" or "secondary")
		self.pastButton.setKind(past == nil and "secondary" or "accent")
		local visible2 = v20 - 1 >= 2
		self.pastButton.setText(visible2 and "Past Seasons" or "Last Season")
		self.pastArrow.Visible = visible2

		local v21 = not self.pixel and 0 or -PixelUi.lip("ui_button_primary") * PixelUi.ART_SCALE
		self.pastButton.label.Parent.Size = UDim2.new(1, visible2 and -20 or 0, 1, v21)

		if past and past >= 1 then
			self.seasonName.Text = `SEASON {past}`
			self.seasonInfo.Text = "Final results"
		else
			local timeLeft = Leaderboards.timeLeft(Leaderboards.secondsLeft(v20, Workspace:GetServerTimeNow()))
			self.seasonName.Text = `SEASON {v20}`
			self.seasonInfo.Text = `Ends in {timeLeft}`
		end
	end
end

function Leaderboard:render()
	local v20 = Leaderboards.spec(self.boardId) or Leaderboards.wave
	local v21 = v20.raid and "raid" or self.boardId

	for k, tab in self.tabs do
		tab.setKind(k == v21 and "accent" or "secondary")
	end

	self:renderSeason()

	local v22 = self:viewedSquads() and hasMaps(self.boardId) -- inferred equivalent call
	self:placeMapRow(v22)
	self:layoutMapTabs(allMapsIn(self:viewedSeason())) -- inferred equivalent call

	for k, mapTab in self.mapTabs do
		mapTab.setKind(k == (self.map or "") and "accent" or "secondary")
	end

	local text = v20.about
	local v23 = nil
	local v24 = nil

	if v22 and self.map then
		local v25 = mapName(self.map) or self.map
		text = string.gsub(v20.about, "survivors by", `survivors on {v25} by`, 1)

		local mapBoardsSince = Leaderboards.mapBoardsSince
		local v26

		if self.past and self.past >= 1 then
			v26 = self.past
		else
			v26 = seasonNow() -- inferred equivalent call
		end

		if mapBoardsSince and v26 == 2 then
			local data = self.data
			local v27 = data ~= nil
				and data.status == "ok"
				and (data.list == nil or #data.list == 0)
				and " Be the first!"
				or ""

			v23 = `New map boards started {mapBoardsSince}.{v27}`
			v24 = `New since {mapBoardsSince}.{v27}`
			text = `Top 100 on {v25} · {v23}`
		end
	end

	self.about.Text = text

	if self.mapNote then
		self.mapNote.Text = v24 or v23 or ""
		self.mapNote.Visible = v23 ~= nil
	end

	self.valueColumn.Text = v20.column

	if self.nameColumn then
		self.nameColumn.Text = v20.raid and "TEAM" or "SURVIVOR"
	end

	local visible

	if v20.raid == true and #self.raidBoards > 1 then
		visible = not self.compact
	else
		visible = false
	end

	self.bossPicker.Visible = visible
	self.bossName.Text = not v20.raid and "" or v20.sign
	self.about.Size = UDim2.new(1, -32 - (visible and 218 or 0), 0, 22)
	self.columns.Visible = not (v20.locked or self.compact)
	self.footer.Visible = not v20.locked
	self.lockIcon.Visible = v20.locked == true
	local data = self.data
	local v25 = (v20.locked or not data or data.status ~= "ok") and {} or data.list

	for k, v26 in v25 do
		self:fillRow(self:row(k), v26.rank or k, v26)
	end

	for i = #v25 + 1, #self.rows do
		self.rows[i].button.Visible = false
	end

	self.list.CanvasSize = UDim2.fromOffset(0, #v25 * (v6 + 6) + 4)
	local v26 = nil

	if v20.locked then
		v26 = `{v20.title} is coming soon!\nIts leaderboard opens with it.`
	elseif data then
		if data.status == "none" then
			v26 = `Season {seasonNow()} is the very first season!\nIts final ranks show up here when it ends.` -- inferred equivalent call
		elseif data.status == "ok" then
			if #v25 == 0 then
				if v20.raid then
					v26 = self.past and "No team cleared it that season."
						or `No team has cleared the {v20.short} yet.\nBe the first!`
				else
					v26 = self.past and "No one made the board that season."
						or v20.tower and "No one is on the board yet.\nClimb the Gift Tower to take the top spot!"
						or "No one is on the board yet.\nFinish a match to take the top spot!"
				end
			end
		else
			v26 = "Couldn't load the leaderboard.\nTry again in a minute."
		end
	else
		v26 = "Loading..."
	end

	self.status.Text = v26 or ""
	self.status.Visible = v26 ~= nil
	local status = self.status
	local listLeft = self.listLeft
	local v27

	if v20.locked then
		v27 = self.curListTop + 30
	else
		v27 = self.curListTop
	end

	status.Position = UDim2.fromOffset(listLeft, v27)

	if v20.locked then
		return
	end

	self:renderFooter()

	local rank = data and data.me and data.me.rank

	if self.scrollToMe and data then
		self.scrollToMe = false
		local v28 = 0
		local v29

		if rank then
			v29 = myLine(v25, self.myId, rank)
		end

		if v29 then
			v28 = (v29 - 1) * (v6 + 6) - (self.listHeight - v6) / 2
		end

		self.list.CanvasPosition = Vector2.new(0, (math.max(0, v28)))
	end
end

function Leaderboard:setBoard(data)
	local v20

	if not data.current then
		v20 = data.season
	end

	if (data.board or "wave") ~= self.boardId or v20 ~= self.past or data.map ~= self.map then
		return
	end

	self.data = data

	if self:isOpen() then
		self:render()
	end
end

function Leaderboard:setProfile()
	local spec = Leaderboards.spec(self.boardId)

	if self:isOpen() and spec and not spec.locked then
		self:renderFooter()
	end
end

function Leaderboard:selectTab(p: string)
	local v20 = p == "raid" and (self.raidBoards[self.raidIndex] or "wave") or p

	if Leaderboards.isRaid(v20) then
		local index = table.find(self.raidBoards, v20)

		if index then
			self.raidIndex = index
		else
			v20 = "wave"
		end
	end

	local v21 = (not Leaderboards.spec(v20) or v20 == "tower" and not self.towerOn or v20 == "towerHard" and not self.towerHardOn)
		and "wave"
		or v20

	if Leaderboards.spec(v21).tower then
		self.past = nil
	end

	self.boardId = v21
	self:refreshTowerHeader()

	if self:viewedSquads() and (v21 == "wave" or v21 == "hard") then
		if self.map == nil and self.keptMap then
			self.map = self.keptMap
		end

		self.keptMap = nil

		if self.map == nil then
			if allMapsIn(self:viewedSeason()) then -- inferred equivalent call
				if self.map and not self.mapTabs[self.map] then
					self.map = self.firstMap
				end
			else
				self.map = self.firstMap
			end
		elseif self.map and not self.mapTabs[self.map] then
			self.map = self.firstMap
		end
	else
		if self.map ~= nil then
			self.keptMap = self.map
		end

		self.map = nil
	end

	self:hideTeamTip()
	self.scrollToMe = true
	self.list.CanvasPosition = Vector2.zero

	if Leaderboards.spec(v21).locked then
		self.data = nil
		self:render()
	elseif self.past == 0 then
		self.data = {
			board = v21,
			season = 0,
			status = "none",
			list = {},
			me = {}
		}
		self:render()
	else
		self.data = self.lobbyView:leaderboardData(v21, self.past, self.map)
		self:render()
		self.lobbyView:requestLeaderboard(v21, self.past, self.map, self.from)
		self.from = nil
	end
end

function Leaderboard:viewedSeason()
	if self.past and self.past >= 1 then
		return self.past
	end

	return (seasonNow()) -- inferred equivalent call
end

function Leaderboard:layoutMapTabs(mapTabsAll: boolean)
	local mapKeys = self.mapKeys

	if not mapKeys or self.mapTabsAll == mapTabsAll then
		return
	end

	self.mapTabsAll = mapTabsAll
	local mapKeys2 = {}

	for _, mapKey in mapKeys do
		if mapKey.key ~= "" or mapTabsAll then
			table.insert(mapKeys2, mapKey)
		end
	end

	local v20 = (self.mapRowW - (#mapKeys2 - 1) * 8) / #mapKeys2

	for _, mapKey in mapKeys do
		self.mapTabs[mapKey.key].root.Visible = table.find(mapKeys2, mapKey) ~= nil
	end

	for k, v21 in mapKeys2 do
		local mapTab = self.mapTabs[v21.key]
		mapTab.root.Position = UDim2.fromOffset((k - 1) * (v20 + 8), 0)
		mapTab.root.Size = UDim2.fromOffset(v20, v17)
	end
end

function Leaderboard:selectMap(map: string?)
	if map == self.map then
		return
	end

	self.map = map
	self:selectTab(self.boardId)
end

function Leaderboard:stepBoss(p: number)
	local count = #self.raidBoards

	if count < 2 then
		return
	end

	self.raidIndex = (self.raidIndex - 1 + p) % count + 1
	self:selectTab(self.raidBoards[self.raidIndex])
end

function Leaderboard:selectSeason(past: number?)
	self.past = past
	self:selectTab(self.boardId)
end

function Leaderboard:buildTowerTabs(flag: boolean)
	local vector2_2

	if flag then
		vector2_2 = Vector2.new(124, 46)
	else
		vector2_2 = Vector2.new(106, 36)
	end

	local textSize5 = flag and 24 or 20
	local image = PixelUi.image
	local anchorPoint

	if flag then
		anchorPoint = Vector2.new(0, 1)
	else
		anchorPoint = Vector2.new(1, 0.5)
	end

	local position

	if flag then
		position = UDim2.new(0, 14, 1, -8)
	else
		position = UDim2.new(1, -4, 0.5, 0)
	end

	local parent = image("ui_toggle", {
		Name = "TowerTabs",
		AnchorPoint = anchorPoint,
		Position = position,
		Size = UDim2.fromOffset(0, vector2_2.Y + 6),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 3,
		Parent = self.towerHeader
	})

	Create("UIPadding", {
		PaddingLeft = UDim.new(0, 3),
		PaddingRight = UDim.new(0, 3),
		PaddingTop = UDim.new(0, 3),
		PaddingBottom = UDim.new(0, 3),
		Parent = parent
	})

	Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = parent
	})

	self.towerTabs = {}

	for k, v20 in { "tower", "towerHard" } do
		local v21 = v20 == "towerHard"
		local button = Kit.button({
			LayoutOrder = k,
			Size = UDim2.fromOffset(vector2_2.X + (not v21 and 0 or math.floor(textSize5 * 1.1)), vector2_2.Y),
			Kind = "secondary",
			Icon = v21 and "skull" or nil,
			IconSize = math.floor(textSize5 * 1.05),
			Text = v21 and "Hard" or "Normal",
			TextSize = textSize5,
			ZIndex = 4,
			OnClick = function()
				if self.boardId ~= v20 then
					self:selectTab(v20)
				end
			end,
			Parent = parent
		})

		local imageLabel = button.face:FindFirstChildOfClass("ImageLabel")

		if imageLabel then
			imageLabel.Visible = false
		end

		button.toggle = PixelUi.image(v21 and "ui_button_danger" or "ui_toggle_on", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1,
			Visible = false,
			Parent = button.face
		})

		self.towerTabs[v20] = button
	end

	if not flag then
		self.towerTitle.Size = UDim2.new(1, -(24 + vector2_2.X * 2 + textSize5 + 30), 1, 0)

		return
	end

	self.towerTitle.Position = UDim2.fromOffset(18, 8)
	self.towerTitle.Size = UDim2.new(1, -24, 1, -(vector2_2.Y + 6 + 22))
	self.towerTitle.TextYAlignment = Enum.TextYAlignment.Top
end

function Leaderboard:refreshTowerHeader()
	if not self.towerTabs then
		return
	end

	local v20 = self.boardId == "towerHard"

	for k, towerTab in self.towerTabs do
		towerTab.toggle.Visible = k == self.boardId
	end

	local text = v20 and "GIFT TOWER <font color=\"#FF6A6A\">HARD</font>" or "GIFT TOWER"
	local towerTitle = self.towerTitle

	if self.compact then
		text ..= "\n" .. string.format(
			"<font size=\"%d\" color=\"#C8D2F0\">Top 100 at the end win a Holiday 2026 medal!</font>",
			20
		)
	end

	towerTitle.Text = text
end

function Leaderboard:setTowerOnly(flag: boolean)
	self.towerOnly = flag

	for _, tab in self.tabs do
		tab.root.Visible = not flag
	end

	self.towerHeader.Visible = flag

	if self.titleLabel then
		self.titleLabel.Text = flag and "GIFT TOWER" or "Leaderboard"
	end
end

function Leaderboard:open(p: string?, map: string?, from: string?)
	self:setTowerOnly((p == "tower" or p == "towerHard") and self.towerOn)
	self.past = nil
	self.map = map
	self.keptMap = nil
	self.from = from
	self:closeSeasonMenu()
	self:selectTab(p or self.boardId)
	self.shop.open()

	self.openToken += 1
	local openToken = self.openToken
	task.spawn(function()
		while true do
			task.wait(30)

			if self.openToken ~= openToken or not (self:isOpen() and self.shop.root.Parent) then
				break
			end

			self:renderSeason()
		end
	end)
end

function Leaderboard:close()
	self:closeSeasonMenu()
	self:hideTeamTip()
	self.shop.close()
end

function Leaderboard.isOpen(p)
	return p.shop.isOpen()
end

return Leaderboard