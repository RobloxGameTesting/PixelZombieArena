local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Leaderboards = require(ReplicatedStorage.Shared.Defs.Leaderboards)
local Maps = require(ReplicatedStorage.Shared.Defs.Maps)
local Looks = require(ReplicatedStorage.Shared.Looks)
local Plaza = require(ReplicatedStorage.Shared.Defs.Plaza)
local Create = require(script.Parent.Parent.UI.Create)
local Fx = require(script.Parent.Parent.Fx)
local Kit = require(script.Parent.Parent.UI.Kit)
local Gamepad = require(script.Parent.Parent.Gamepad)
local InputMode = require(script.Parent.Parent.InputMode)
local Sounds = require(script.Parent.Parent.Sounds)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local PetFollow = require(script.Parent.Parent.PetFollow)
local Shapes = require(script.Parent.Parent.Shapes)
local Style = require(script.Parent.Parent.UI.Style)

local font = Style.font

local v = {
	Board = {
		x = 0,
		y = 0,
		w = 313,
		h = 480,
		base = Vector2.new(156.5, 479),
		width = 166
	},
	Plinth = {
		x = 321,
		y = 0,
		w = 185,
		h = 96,
		base = Vector2.new(92.5, 95),
		height = 30
	},
	Gate = {
		x = 514,
		y = 0,
		w = 356,
		h = 280,
		base = Vector2.new(178, 277.7),
		width = 237
	}
}

local v2 = { Vector2.new(38, 93), Vector2.new(275, 384) }
local v3 = { Vector2.new(34, 36), Vector2.new(282, 84) }
local v4 = { 38.5, 273.5 }
local vector2 = Vector2.new(92.5, 20)

local v5 = { Vector2.new(93.2, 109), Vector2.new(262.8, 147.2) }

local v6 = {
	Color3.fromRGB(222, 70, 62),
	Color3.fromRGB(58, 112, 218),
	Color3.fromRGB(246, 198, 58),
	Color3.fromRGB(64, 164, 86)
}

local v7 = {
	sign = Color3.fromRGB(255, 228, 150),
	gold = Color3.fromRGB(255, 214, 96),
	row = Color3.fromRGB(40, 58, 108),
	dim = Color3.fromRGB(150, 164, 200),
	mine = Style.color.selected,
	string = Color3.fromRGB(64, 46, 34),
	silhouette = Color3.fromRGB(34, 36, 46)
}

local vector2_2 = Vector2.new(30, 34)

local ButtonL1 = Enum.KeyCode.ButtonL1
local ButtonR1 = Enum.KeyCode.ButtonR1

local v8 = {
	Rooftops = Color3.fromRGB(255, 160, 86),
	CargoShip = Color3.fromRGB(120, 200, 255),
	Subway = Color3.fromRGB(110, 238, 196)
}

local function squadsOn()
	local success, result = pcall(function(): boolean
		local squadsOn2 = Leaderboards.squadsOn
		return squadsOn2 ~= nil and squadsOn2() == true
	end)

	return success and result == true
end

local function hasMaps(id: string): boolean -- 1 equivalent call inferred from this helper
	return id == "wave" or id == "hard"
end

local function allMapsIn(value: number?): boolean -- 1 equivalent call inferred from this helper
	local allMapsIn2 = Leaderboards.allMapsIn

	if type(allMapsIn2) ~= "function" or type(value) ~= "number" then
		return true
	end

	local success, result = pcall(allMapsIn2, value)
	return not success or result == true
end

local function viewKeys(viewSeason: number?)
	local result = {}

	if allMapsIn(viewSeason) then -- inferred equivalent call
		table.insert(result, { map = nil, name = "ALL MAPS" })
	end

	for _, map in Maps do
		if typeof(map) ~= "table" or not map.id or map.hidden then
			continue
		end

		table.insert(result, {
			map = map.id,
			name = string.upper(map.name or map.id)
		})
	end

	return result
end

local function membersOf(p) -- 3 equivalent calls inferred from this helper
	if p.members then
		return p.members
	end

	return { p }
end

local HallOfFame = {}
HallOfFame.__index = HallOfFame

local function scaleOf(data) -- 4 equivalent calls inferred from this helper
	if data.width then
		return data.width / data.w
	end

	return data.height / data.h
end

local function at(data, p: number, y: number) -- 7 equivalent calls inferred from this helper
	local v9 = scaleOf(data) -- inferred equivalent call
	return (p - data.base.X) * v9, (y - data.base.Y) * v9
end

local function sprite(parent, data, zIndex: number)
	local v9 = scaleOf(data) -- inferred equivalent call
	return Create("ImageLabel", {
		AnchorPoint = Vector2.new(data.base.X / data.w, data.base.Y / data.h),
		Size = UDim2.fromOffset(data.w * v9, data.h * v9),
		BackgroundTransparency = 1,
		Image = "rbxassetid://87336912609726",
		ImageRectOffset = Vector2.new(data.x, data.y),
		ImageRectSize = Vector2.new(data.w, data.h),
		ZIndex = zIndex,
		Parent = parent
	})
end

local function halo(parent, p: number, p2: number, p3: number, p4: number, gold: Color3, p5: number, zIndex: number)
	return Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(p, p2),
		Size = UDim2.fromOffset(p3, p4),
		BackgroundTransparency = 1,
		Image = Fx.GLOW,
		ImageColor3 = gold,
		ImageTransparency = 1 - p5,
		ZIndex = zIndex,
		Parent = parent
	})
end

local function shadow(layers, p: number, p2: number, p3: number, p4: number) -- 3 equivalent calls inferred from this helper
	Fx.shadow(layers.Structures, p, p2, p3, p4, { dx = 4, dy = 2, alpha = 0.28, z = 1 })
end

local function label(parent, p: number, p2: number, p3: number, p4: number, p5)
	p5.AnchorPoint = p5.AnchorPoint or Vector2.new(0.5, 0.5)
	p5.Position = UDim2.fromOffset(p, p2)
	p5.Size = UDim2.fromOffset(p3, p4)
	p5.Parent = parent
	return Kit.label(p5)
end

local function object(layers, x: number, y: number) -- 3 equivalent calls inferred from this helper
	return Shapes.group(layers.Players, x, y, Shapes.depth(y))
end

local v9 = {
	"face",
	"hair",
	"hairColor",
	"skinColor",
	"eyeColor",
	"outfit",
	"top",
	"bottom",
	"boots",
	"hat",
	"hatColor",
	"topColor",
	"bottomColor",
	"bootsColor",
	"extra"
}

local function lookKey(p)
	local v10 = {}

	for k, v11 in v9 do
		v10[k] = tostring(p[v11])
	end

	return table.concat(v10, "|")
end

local function displayName(p)
	return p.display or p.name or "Survivor"
end

function HallOfFame.new(lobbyView, actions)
	local object2 = setmetatable({}, HallOfFame)
	object2.lobbyView = lobbyView
	object2.actions = actions
	object2.layers = lobbyView.view.layers
	object2.pixel = lobbyView.plaza and lobbyView.plaza.pixel
	object2.Character = CharacterArt.class()
	object2.myId = Players.LocalPlayer.UserId
	object2.sparkleTimer = 0

	local squadsLayout = Plaza.squadsLayout
	local squads

	if squadsLayout == nil then
		local success, result = pcall(function(): boolean
			local squadsOn2 = Leaderboards.squadsOn
			return squadsOn2 ~= nil and squadsOn2() == true
		end)
		squads = success and result == true
	else
		squads = squadsLayout == true
	end

	object2.squads = squads
	object2.viewSeason = Leaderboards.seasonOf(Workspace:GetServerTimeNow())
	object2.viewKeys = viewKeys(object2.viewSeason)
	object2.viewIndex = 1

	object2.stopPad = InputMode.onPress(function(p, flag: boolean)
		if not flag or not object2.nearBoard or Gamepad.isFocused() then
			return
		end

		if p == ButtonL1 then
			object2:step(object2.nearBoard, -1)
		elseif p == ButtonR1 then
			object2:step(object2.nearBoard, 1)
		end
	end)
	object2.data = nil
	object2.boards = {}
	object2:drawGate()

	if not (object2.pixel and object2.pixel.layoutFloor) then
		object2:drawBunting()
	end

	for _, board in Plaza.hall.boards do
		local v10 = { id = board.id, spec = Leaderboards[board.id], spot = board }
		local rotates = object2.squads

		if rotates then
			rotates = hasMaps(board.id) -- inferred equivalent call

			if rotates then
				local locked = v10.spec and v10.spec.locked
				rotates = not locked
			end
		end

		v10.rotates = rotates
		object2:drawBoard(v10)

		v10.champs = {}

		if v10.rotates and Plaza.hallSpots then
			object2:setChampCount(v10, 1)
		else
			table.insert(v10.champs, object2:drawChampion(v10, board.champion, 1))
		end

		table.insert(object2.boards, v10)
	end

	object2.viewIndex = object2:currentView()

	object2.sparkles = {}

	for _ = 1, 6 do
		table.insert(object2.sparkles, {
			icon = Kit.icon("star", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				ZIndex = 999999,
				Visible = false,
				Parent = object2.layers.Text
			})
		})
	end

	object2:setData(nil)
	object2.seasonTimer = 30
	object2:refreshSeason()
	return object2
end

function HallOfFame:refreshSeason()
	local serverTimeNow = Workspace:GetServerTimeNow()
	local season = Leaderboards.seasonOf(serverTimeNow)
	local timeLeft = Leaderboards.timeLeft(Leaderboards.secondsLeft(season, serverTimeNow))
	local formatted = `<font color="#{v7.gold:ToHex()}">SEASON {season}</font>  ·  {timeLeft} left`

	local mapBoardsSince = Leaderboards.mapBoardsSince
	local v10

	if season == 2 and mapBoardsSince then
		v10 = `<font color="#{v7.gold:ToHex()}">Started {mapBoardsSince}.</font>`
	end

	for _, board in self.boards do
		local v11 = board.rotates and self.viewKeys and self.viewKeys[board.shownIndex or self.viewIndex or 1]
		local text

		if v11 and v11.map and v10 then
			text = v10 .. (board.empty and "  Be the first!" or "")
		else
			text = formatted
		end

		if board.seasonLine and board.seasonLine.Text ~= text then
			board.seasonLine.Text = text
		end
	end
end

function HallOfFame:drawGate()
	local gate = Plaza.hall.gate
	local gate2 = v.Gate
	local pixel = self.pixel
	local v10, v11, v12, v13, v14

	if pixel then
		v10 = pixel:object(self.layers.Players, gate.x, gate.y, Shapes.depth(gate.y))
		pixel:sprite(v10, "hall_gate", 1)
		v11, v12, v13, v14 = pixel:rect("hall_gate", pixel:get("hall_gate").points.sign)
	else
		for _, v15 in { -1, 1 } do
			shadow(self.layers, gate.x + v15 * 92, gate.y - 8, 46, 14) -- inferred equivalent call
		end

		v10 = object(self.layers, gate.x, gate.y) -- inferred equivalent call
		sprite(v10, gate2, 1)
		v11, v12 = at(gate2, v5[1].X, v5[1].Y) -- inferred equivalent call
		v13, v14 = at(gate2, v5[2].X, v5[2].Y) -- inferred equivalent call
	end

	label(v10, (v11 + v13) / 2, (v12 + v14) / 2 + 1, v13 - v11 - 4, v14 - v12, {
		FontFace = font.display,
		Text = "TOP SURVIVORS",
		TextSize = 14,
		TextColor3 = v7.sign,
		Outline = 1.2,
		Fit = pixel and 10 or nil,
		ZIndex = 2
	})
end

function HallOfFame:drawBunting()
	local bunting = Plaza.hall.bunting
	local v10 = Plaza.plazaBottom + 18
	local group = Shapes.group(self.layers.Players, 0, bunting.y, Shapes.depth(v10) + 1)
	local v11 = 0

	for _, v12 in { -1, 1 } do
		local v13

		if v12 < 0 then
			v13 = -bunting.left
		else
			v13 = bunting.right
		end

		local v14 = (v13 - bunting.from) / 4

		for i = 0, 3 do
			local v15 = v12 * (bunting.from + i * v14)
			local v16 = v12 * (bunting.from + (i + 1) * v14)
			local function point(p: number) -- 3 equivalent calls inferred from this helper
				return v15 + (v16 - v15) * p, p * 44 * (1 - p)
			end

			local v17, v18 = point(0) -- inferred equivalent call

			for j = 1, 6 do
				local v19, v20 = point(j / 6) -- inferred equivalent call
				Shapes.line(group, v17, v18, v19, v20, 1.5, v7.string, { z = 1 })
				v18 = v20
				v17 = v19
			end

			local v19 = math.max(1, (math.floor(v14 / 22)))

			for j = 1, v19 do
				local v20, v21 = point((j - 0.5) / v19) -- inferred equivalent call
				v11 = v11 % #v6 + 1
				Shapes.isosceles(group, v20, v21 - 1, 15, -18, Shapes.OUTLINE, { z = 2 })
				Shapes.isosceles(group, v20, v21, 12, -15, v6[v11], { z = 3 })
			end
		end
	end
end

function HallOfFame:drawMapSign(state, parent)
	local pixel = self.pixel
	local hallBoard = pixel:get("hall_board")
	local unit = pixel.unit
	local v10 = math.round(hallBoard.anchor[1])
	local v11 = math.round(hallBoard.anchor[2])
	local v12 = hallBoard.frames[1][3] * unit
	local v13 = (-v10 + hallBoard.frames[1][3] / 2) * unit
	local v14 = -v11 * unit - 3
	state.signText = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(v13, v14 - 4 - 1),
		Size = UDim2.fromOffset(v12 + 40, 26),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = parent
	})

	state.signPop = Create("UIScale", { Parent = state.signText })
	state.viewName = Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		TextSize = 22,
		TextColor3 = v7.gold,
		Outline = 2.2,
		Fit = 14,
		ZIndex = 3,
		Parent = state.signText
	})

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(v13, v14),
		Size = UDim2.fromOffset(60, 4),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = parent
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })
	local v15

	if Kit.isTouch() then
		v15 = vector2_2 + Vector2.new(22, 22)
	else
		v15 = vector2_2
	end

	state.padBadges = {}

	for _, v16 in { -1, 1 } do
		local parent3 = Create("ImageButton", {
			Name = v16 < 0 and "HallPrev" or "HallNext",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(v13 + v16 * (v12 / 2 - 9), v14 - 4 - 1 - 13),
			Size = UDim2.fromOffset(v15.X, v15.Y),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Selectable = false,
			Image = "",
			ZIndex = 7,
			Parent = parent
		})

		local icon = Kit.icon("play", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(18, 18),
			ZIndex = 7,
			Parent = parent3
		})

		if v16 < 0 then
			Kit.flipIcon(icon)
		end

		local create = Create("UIScale", { Parent = icon })
		parent3.MouseEnter:Connect(function()
			create.Scale = 1.15
		end)
		parent3.MouseLeave:Connect(function()
			create.Scale = 1
		end)
		parent3.Activated:Connect(function()
			self:step(state, v16)
		end)

		local parent4 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0.5, 11),
			Size = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 7,
			Parent = parent3
		})

		local keyBadge = Kit.keyBadge
		local v17 = { Size = UDim2.fromScale(1, 1), ZIndex = 7, Parent = parent4 }

		local v18 = if v16 < 0 then ButtonL1 else ButtonR1
		keyBadge(nil, v17, v18, true)

		table.insert(state.padBadges, parent4)
	end

	state.signParts = { state.signText, parent2 }
	state.signBase = { state.signText.Position, parent2.Position }
	state.signHop = 4
	state.dots = {}

	for i = 1, #self.viewKeys do
		state.dots[i] = Create("Frame", {
			Size = UDim2.fromOffset(4, 4),
			BackgroundColor3 = v7.dim,
			BorderSizePixel = 0,
			LayoutOrder = i,
			ZIndex = 3,
			Parent = parent2
		}, { Create("UIStroke", { Color = Shapes.OUTLINE, Thickness = 1 }) })
	end
end

function HallOfFame:drawBoard(state)
	local spot = state.spot
	local board = v.Board
	local pixel = self.pixel
	local parent, anchorPoint, size, v10, v11, v12, v13

	if pixel then
		local hallBoard = pixel:get("hall_board")
		parent = pixel:object(self.layers.Players, spot.x, spot.y, Shapes.depth(spot.y))
		pixel:sprite(parent, "hall_board", 1)
		local v14 = hallBoard.frames[1][3]
		local v15 = hallBoard.frames[1][4]
		anchorPoint = Vector2.new(math.round(hallBoard.anchor[1]) / v14, math.round(hallBoard.anchor[2]) / v15)
		size = UDim2.fromOffset(v14 * pixel.unit, v15 * pixel.unit)
		v10, v11, v12, v13 = pixel:rect("hall_board", hallBoard.points.header)
	else
		for _, v14 in v4 do
			local v15 = at(board, v14, 0) -- inferred equivalent call
			shadow(self.layers, spot.x + v15, spot.y - 5, 22, 10) -- inferred equivalent call
		end

		parent = object(self.layers, spot.x, spot.y) -- inferred equivalent call
		local v14 = sprite(parent, board, 1)
		anchorPoint = v14.AnchorPoint
		size = v14.Size

		v10, v11 = at(board, v3[1].X, v3[1].Y) -- inferred equivalent call
		v12, v13 = at(board, v3[2].X, v3[2].Y) -- inferred equivalent call
	end

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset((v10 + v12) / 2, (v11 + v13) / 2 + 1),
		Size = UDim2.fromOffset(v12 - v10 - 6, v13 - v11),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = parent
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	Kit.icon(state.spec.icon, {
		Size = UDim2.fromOffset(16, 16),
		LayoutOrder = 1,
		ZIndex = 2,
		Parent = parent2
	})
	Kit.label({
		Size = UDim2.fromOffset(0, v13 - v11),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		Text = state.spec.sign,
		TextSize = 13,
		TextColor3 = v7.sign,
		Outline = 1.2,
		LayoutOrder = 2,
		ZIndex = 2,
		Parent = parent2
	})
	local v14, v15, v16, v17

	if pixel then
		v14, v15, v16, v17 = pixel:rect("hall_board", pixel:get("hall_board").points.screen)
	else
		v14, v15 = at(board, v2[1].X, v2[1].Y) -- inferred equivalent call
		v16, v17 = at(board, v2[2].X, v2[2].Y) -- inferred equivalent call
	end

	local midpoint = (v14 + v16) / 2
	local slideWidth = v16 - v14

	if state.spec.locked then
		Kit.icon("lock", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(midpoint, v15 + (v17 - v15) * 0.4),
			Size = UDim2.fromOffset(40, 40),
			ZIndex = 3,
			Parent = parent
		})

		label(parent, midpoint, v15 + (v17 - v15) * 0.66, slideWidth - 8, 18, {
			FontFace = font.display,
			Text = "COMING SOON",
			TextSize = 14,
			TextColor3 = v7.sign,
			Outline = 1.2,
			ZIndex = 3
		})
	else
		local v18 = 18
		local v19 = v15 + 5
		local v20 = v14 + 5
		local v21 = v15 + 5
		local parent3

		if state.rotates and pixel then
			self:drawMapSign(state, parent)
			parent3 = parent
		elseif state.rotates then
			local parent4 = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromOffset(midpoint, v15 + 2),
				Size = UDim2.fromOffset(slideWidth - 8, 12),
				BackgroundTransparency = 1,
				ZIndex = 3,
				Parent = parent
			}, { Create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 3),
					SortOrder = Enum.SortOrder.LayoutOrder
				}) })

			state.viewName = Kit.label({
				Size = UDim2.fromOffset(0, 12),
				AutomaticSize = Enum.AutomaticSize.X,
				FontFace = font.display,
				TextSize = 10.5,
				TextColor3 = v7.gold,
				Outline = 1,
				LayoutOrder = 0,
				ZIndex = 3,
				Parent = parent4
			})

			Create("Frame", {
				Size = UDim2.fromOffset(2, 1),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Parent = parent4
			})
			state.dots = {}
			parent3 = parent

			for i = 1, #self.viewKeys do
				state.dots[i] = Create("Frame", {
					Size = UDim2.fromOffset(4, 4),
					BackgroundColor3 = v7.dim,
					BorderSizePixel = 0,
					LayoutOrder = i + 1,
					ZIndex = 3,
					Parent = parent4
				}, { Create("UIStroke", { Color = Shapes.OUTLINE, Thickness = 1 }) })
			end

			v19 = v15 + 2 + 12 + 2
			v18 = 16
		else
			parent3 = parent
		end

		if state.rotates then
			local parent4 = Create("Frame", {
				Position = UDim2.fromOffset(v14, v19),
				Size = UDim2.fromOffset(slideWidth, (v18 + 2) * 5),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				ZIndex = 2,
				Parent = parent
			})

			state.slide = Create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 2,
				Parent = parent4
			})

			state.slideWidth = slideWidth
			parent3 = state.slide
			v20 = 5
			v21 = 0
		end

		local valueW = state.rotates and 26 or 40
		state.valueW = valueW
		state.rows = {}

		for i = 1, 5 do
			local v22 = Create("Frame", {
				Position = UDim2.fromOffset(v20, v21 + (i - 1) * (v18 + 2)),
				Size = UDim2.fromOffset(slideWidth - 10, v18),
				BackgroundColor3 = v7.row,
				BackgroundTransparency = 0.25,
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = parent3
			})

			Kit.label({
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 3, 0.5, 0),
				Size = UDim2.fromOffset(15, 15),
				FontFace = font.display,
				Text = tostring(i),
				TextSize = 11,
				TextColor3 = v7.dim,
				ZIndex = 4,
				Parent = v22
			})

			local label2 = Kit.label({
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -4, 0.5, 0),
				Size = UDim2.fromOffset(valueW, v18),
				FontFace = font.display,
				TextSize = 12,
				TextColor3 = v7.sign,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 3,
				Parent = v22
			})

			local label3 = Kit.label({
				AutoLocalize = false,
				Position = UDim2.fromOffset(22, 0),
				Size = UDim2.new(1, -22 - valueW - 6, 1, 0),
				FontFace = font.heavy,
				TextSize = 10.5,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 3,
				Parent = v22
			})

			local label4 = Kit.label({
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -valueW - 6, 0.5, 0),
				Size = UDim2.fromOffset(16, v18),
				FontFace = font.display,
				TextSize = 10.5,
				TextColor3 = v7.gold,
				TextXAlignment = Enum.TextXAlignment.Right,
				Visible = false,
				ZIndex = 3,
				Parent = v22
			})

			state.rows[i] = { frame = v22, name = label3, value = label2, more = label4 }
		end

		if state.rotates then
			state.status = label(state.slide, slideWidth / 2, (v18 + 2) * 5 / 2, slideWidth - 10, 40, {
				FontFace = font.heavy,
				TextSize = 11,
				TextColor3 = v7.dim,
				TextWrapped = true,
				ZIndex = 3
			})
		else
			state.status = label(parent, midpoint, v15 + 5 + 50, slideWidth - 10, 40, {
				FontFace = font.heavy,
				TextSize = 11,
				TextColor3 = v7.dim,
				TextWrapped = true,
				ZIndex = 3
			})
		end

		local v22 = v19 + (v18 + 2) * 5 - 2
		local v23 = v17 - 6 - 22 - 2
		state.seasonLine = label(parent, midpoint, (v22 + v23) / 2, slideWidth - 8, v23 - v22, {
			FontFace = font.display,
			TextSize = 10.5,
			TextColor3 = v7.dim,
			RichText = true,
			Fit = 8,
			ZIndex = 3
		})

		local parent4 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(midpoint, v17 - 6 - 11 - 2),
			Size = UDim2.fromOffset(86, 22),
			BackgroundTransparency = 1,
			ZIndex = 3,
			Parent = parent
		})

		state.buttonScale = Create("UIScale", { Parent = parent4 })
		local parent5

		if self.pixel then
			local v24 = PixelUi.lip("ui_button_primary") * PixelUi.ART_SCALE
			PixelUi.image("ui_button_primary", {
				Size = UDim2.new(1, 0, 1, v24),
				ZIndex = 4,
				Parent = parent4
			})
			parent5 = parent4
		else
			Create("Frame", {
				Position = UDim2.fromOffset(0, 3),
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Style.color.primaryLip,
				BorderSizePixel = 0,
				ZIndex = 3,
				Parent = parent4
			}, { Create("UIStroke", { Color = Shapes.OUTLINE, Thickness = 1.6 }) })

			parent5 = Create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Style.color.primary,
				BorderSizePixel = 0,
				ZIndex = 4,
				Parent = parent4
			}, { Create("UIStroke", { Color = Shapes.OUTLINE, Thickness = 1.6 }) })
		end

		Kit.label({
			Size = UDim2.fromScale(1, 1),
			FontFace = font.display,
			Text = "VIEW ALL",
			TextSize = 13,
			TextColor3 = Color3.new(1, 1, 1),
			Outline = 1.2,
			ZIndex = 5,
			Parent = parent5
		})

		if Kit.isTouch() then
			Create("TextButton", {
				Name = "ViewAllTap",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = parent4.Position,
				Size = UDim2.fromOffset(138, 74),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				Selectable = false,
				ZIndex = 6,
				Parent = parent
			}).Activated:Connect(function()
				self.actions.open("Leaderboard", state.id, self:viewMap(state.id), "hall")
			end)
		else
			Create("TextButton", {
				AnchorPoint = anchorPoint,
				Size = size,
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				Selectable = false,
				ZIndex = 6,
				Parent = parent
			}).Activated:Connect(function()
				self.actions.open("Leaderboard", state.id, self:viewMap(state.id), "hall")
			end)
		end
	end
end

function HallOfFame:drawChampion(p, data, p2: number)
	local result = { index = p2 }
	local plinth = v.Plinth
	local pixel = self.pixel

	local feetX = data.x
	local v10 = data.y
	local statueHeight = 80
	local v11 = Plaza.hall.plinthWidth
	local textSize = 12
	local v12, v13, v14

	if pixel then
		local hallPlinth = pixel:get("hall_plinth")
		local top = hallPlinth.points.top
		local v15, v16 = pixel:at("hall_plinth", top[1], top[2])
		feetX = pixel:gridX(data.x) + v15
		v10 = pixel:gridY(data.y) + v16
		v12 = Shapes.group(self.layers.Players, feetX, v10, Shapes.depth(data.y))
		pixel:sprite(
			v12,
			"hall_plinth",
			1,
			false,
			math.round(hallPlinth.anchor[1]) - top[1],
			math.round(hallPlinth.anchor[2]) - top[2]
		)

		local _, v17, _, v18 = pixel:rect("hall_plinth", hallPlinth.points.plate)
		v13 = (v17 + v18) / 2 - v16
		textSize = math.clamp(math.floor(v18 - v17 + 2), 9, 12)
		v11 = hallPlinth.frames[1][3] * pixel.unit
		statueHeight = self.Character.height or 80
		v14 = 0
	else
		shadow(self.layers, data.x, data.y - 5, Plaza.hall.plinthWidth - 4, 11) -- inferred equivalent call
		v12 = object(self.layers, data.x, data.y) -- inferred equivalent call
		sprite(v12, plinth, 1)
		local x = vector2.X
		local y = vector2.Y
		local v15 = scaleOf(plinth) -- inferred equivalent call
		local _ = (x - plinth.base.X) * v15
		v14 = (y - plinth.base.Y) * v15

		local x2 = vector2.X
		local v16 = scaleOf(plinth) -- inferred equivalent call
		local _ = (x2 - plinth.base.X) * v16
		v13 = (70.5 - plinth.base.Y) * v16
	end

	result.group = v12
	local v15

	if data.kind == "front" then
		v15 = math.abs(data.x - p.spot.x) > 1
	else
		v15 = false
	end

	local v16 = {
		AutoLocalize = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(0, v13),
		Size = UDim2.fromOffset(v15 and 68 or 240, 14),
		TextTruncate = 0,
		BackgroundTransparency = 1,
		FontFace = 0,
		TextSize = 0,
		TextColor3 = 0,
		Visible = false,
		ZIndex = 2,
		Parent = 0
	}
	local textTruncate

	if v15 then
		textTruncate = Enum.TextTruncate.AtEnd
	else
		textTruncate = Enum.TextTruncate.None
	end

	v16.TextTruncate = textTruncate

	v16.FontFace = font.heavy
	v16.TextSize = textSize
	v16.TextColor3 = Color3.new(1, 1, 1)

	v16.Parent = v12
	result.plateName = Create("TextLabel", v16, { Create("UIStroke", {
			Color = Shapes.OUTLINE,
			Thickness = 1.6
		}) })

	result.glow = halo(v12, 0, v14 - statueHeight * 0.5, 96, 116, v7.gold, 0.26, 0)

	if self.pixel or p2 > 1 then
		result.glow.Image = ""
	end

	local petFacing = data.x <= p.spot.x and 1 or -1
	result.character = self.Character.new(v12, Looks.DEFAULT, 80)
	result.character:setFacing(petFacing)
	result.character:setPosition(UDim2.fromOffset(0, v14))
	result.character:setDepth(5)
	result.lookKey = ""
	result.breath = data.x / 97
	local feetY = v10 + v14
	result.feetX = feetX
	result.feetY = feetY
	result.statueHeight = statueHeight

	local character = result.character
	local new = PetFollow.new
	local players = self.layers.Players
	local v17

	if CharacterArt.pixel() then
		v17 = character.sprites
	end

	result.pet = new(players, v17)
	local v18 = -petFacing
	result.petX = data.x + v18 * (v11 / 2 + 17)
	result.petY = data.y
	result.petFacing = petFacing

	if data.kind == "front" then
		result.petX = data.x + v18 * 14
		result.petY = data.y + 32
	end

	for _, v19 in Plaza.decor do
		if
			data.kind ~= "front"
			and v19.kind == "Lamp"
			and math.abs(v19.x - result.petX) < 70
			and v19.y >= result.petY
			and v19.y - result.petY < 120
		then
			result.petY -= 40
			break
		end
	end

	result.petHopAt = result.breath % 7

	local rankY = result.feetY - statueHeight - 2
	result.rankY = rankY

	if p2 == 1 then
		result.rankText = Create("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(data.x, rankY),
			Size = UDim2.fromOffset(40, 18),
			BackgroundTransparency = 1,
			FontFace = font.display,
			Text = "#1",
			TextSize = 17,
			TextColor3 = v7.gold,
			ZIndex = 1000000,
			Parent = self.layers.Text
		}, { Create("UIStroke", { Color = Shapes.OUTLINE, Thickness = 1.6 }) })

		result.crownY = rankY - 18
	else
		result.crownY = rankY + 2
	end

	local v19 = p2 == 1 and 28 or 16
	result.crown = Kit.icon("crown", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(data.x, result.crownY),
		Size = UDim2.fromOffset(v19, v19),
		ZIndex = 1000000,
		Parent = self.layers.Text
	})

	return result
end

function HallOfFame:setRows(data, p)
	local v10

	if p == nil then
		v10 = false
	else
		v10 = p.status == "ok"
	end

	local v11 = (not v10 or type(p.list) ~= "table") and {} or p.list

	for k, row in data.rows do
		local v12 = v11[k]
		row.frame.Visible = v12 ~= nil

		if not v12 then
			continue
		end

		local v13 = membersOf(v12) -- inferred equivalent call
		local v14 = v13[1] or v12
		local flag = false

		for _, v15 in v13 do
			if v15.id == self.myId then
				v14 = v15
				flag = true
				break
			end
		end

		local v15 = #v13 - 1
		row.name.Text = v14.display or v14.name or "Survivor"
		local name = row.name
		local textColor

		if flag then
			textColor = v7.mine
		else
			textColor = Color3.new(1, 1, 1)
		end

		name.TextColor3 = textColor
		row.more.Visible = v15 >= 1
		row.more.Text = not (v15 >= 1) and "" or `+{v15}`
		row.name.Size = UDim2.new(1, -22 - data.valueW - 6 - (v15 >= 1 and 18 or 0), 1, 0)
		row.value.Text = Leaderboards.format(data.id, v12.value or 0, true)
	end

	local v12

	if not p then
		v12 = "Loading..."
	elseif not v10 then
		v12 = "Can't load right now"
	elseif #v11 == 0 then
		v12 = "No one yet!\nBe the first."
	else
		v12 = nil
	end

	data.status.Text = v12 or ""
	data.status.Visible = v12 ~= nil
end

function HallOfFame:setChamp(state, data, flag: boolean?)
	local v10 = if data and data.look then data.look else Looks.DEFAULT

	if v10.effect then
		v10 = table.clone(v10)
		v10.effect = nil
	end

	local lookKey2 = lookKey(v10)

	if lookKey2 ~= state.lookKey then
		state.lookKey = lookKey2
		state.character:setLook(v10)
	end

	local character = state.character
	local v11

	if not data then
		v11 = v7.silhouette
	end

	character:setTint(v11)
	local root = state.character.root

	if root then
		root.Visible = not flag
	end

	state.filled = data ~= nil
	state.crown.Visible = data ~= nil

	if state.rankText then
		state.rankText.Visible = data ~= nil
	end

	state.glow.Visible = data ~= nil
	state.plateName.Visible = data ~= nil
	state.pet:setPet(data and data.pet, data and data.petGrade, data and data.petPlain)
	state.pet:setDepth(Shapes.depth(state.petY))

	if data then
		state.plateName.Text = data.display or data.name or "Survivor"
		local plateName = state.plateName
		local textColor

		if data.id == self.myId then
			textColor = v7.mine
		else
			textColor = Color3.new(1, 1, 1)
		end

		plateName.TextColor3 = textColor
	end
end

function HallOfFame:setChampCount(state, champCount: number)
	champCount = math.clamp(champCount, 1, 4)

	if state.champCount == champCount then
		return
	end

	state.champCount = champCount

	for _, champ in state.champs do
		champ.character:destroy()
		champ.pet:destroy()
		champ.crown:Destroy()

		if champ.rankText then
			champ.rankText:Destroy()
		end

		champ.group:Destroy()
	end

	table.clear(state.champs)

	for k, v10 in Plaza.hallSpots(state.id, champCount) do
		table.insert(state.champs, self:drawChampion(state, v10, k))
	end

	local lobbyView = self.lobbyView

	if lobbyView.setHallPlinths and lobbyView.geometry then
		lobbyView:setHallPlinths(state.id, champCount)
	end
end

function HallOfFame:setChampions(p, p2)
	local v10 = not p2 and {} or membersOf(p2) -- inferred equivalent call

	for k, champ in p.champs do
		local v11 = v10[k]
		self:setChamp(champ, v11, v11 == nil and (p2 ~= nil or k > 1))
	end
end

function HallOfFame:currentView()
	local hallView = Players.LocalPlayer:GetAttribute("HallView")

	if type(hallView) == "number" and hallView >= 0 and hallView < #self.viewKeys then
		return math.floor(hallView) + 1
	end

	return math.floor(Workspace:GetServerTimeNow() / 15) % #self.viewKeys + 1
end

local function viewData(p, map: string?)
	if not p then
		return nil
	end

	if type(p.views) == "table" then
		for _, view in p.views do
			if type(view) == "table" and view.map == map then
				return view
			end
		end

		return nil
	else
		return if map == nil then p else nil
	end
end

function HallOfFame:indexOf(p)
	if p.manualUntil and os.clock() < p.manualUntil then
		return p.manualIndex
	end

	return self.viewIndex
end

function HallOfFame:refreshViews(p: number?, p2, value: number?, flag: boolean?)
	for _, board in self.boards do
		if not (board.rotates and (not p2 or board == p2)) then
			continue
		end

		local index = self:indexOf(board)

		if not (not flag or board.shownIndex ~= index) then
			continue
		end

		board.shownIndex = index
		local v10 = self.viewKeys[index] or self.viewKeys[1]
		board.viewName.Text = v10.name

		if board.signParts then
			board.viewName.TextColor3 = v10.map and v8[v10.map] or v7.gold

			if p then
				board.signAt = p
			end
		end

		for k, dot in board.dots do
			local backgroundColor

			if k == index then
				backgroundColor = v7.gold
			else
				backgroundColor = v7.dim
			end

			dot.BackgroundColor3 = backgroundColor
			dot.BackgroundTransparency = k == index and 0 or 0.4
		end

		local v11 = viewData(self.data and self.data.boards and self.data.boards[board.id], v10.map)
		board.empty = v11 ~= nil and v11.status == "ok" and (type(v11.list) ~= "table" or #v11.list == 0)
		self:setRows(board, v11)
		local v12

		if v11 and v11.status == "ok" and type(v11.list) == "table" then
			v12 = v11.list[1]
		end

		if Plaza.hallSpots then
			self:setChampCount(board, v12 and #membersOf(v12) or 1) -- inferred equivalent call
		end

		self:setChampions(board, v12)

		if not p then
			continue
		end

		board.slideAt = p
		board.slideDir = value or 1
		board.slide.Position = UDim2.fromOffset(board.slideWidth * board.slideDir, 0)
	end

	self:refreshSeason()
end

function HallOfFame:step(p, p2: number)
	if not p.rotates or #self.viewKeys < 2 then
		return
	end

	local v10 = #self.viewKeys
	p.manualIndex = (self:indexOf(p) - 1 + p2) % v10 + 1
	p.manualUntil = os.clock() + 30
	Sounds.play("UIClick")
	self:refreshViews(self.time or 0, p, p2)
end

function HallOfFame:setNear(p: string?)
	self.nearBoard = nil

	for _, board in self.boards do
		local v10 = board.rotates and p == "HallBoard_" .. board.id

		if v10 then
			self.nearBoard = board
		end

		for _, v11 in board.padBadges or {} do
			v11.Visible = v10 == true
		end
	end
end

function HallOfFame:viewMap(p: string)
	if not self.squads or p ~= "wave" and p ~= "hard" then
		return nil
	end

	for _, board in self.boards do
		if board.id == p and board.rotates then
			local viewKey = self.viewKeys[self:indexOf(board)]
			return viewKey and viewKey.map
		end
	end

	local viewKey = self.viewKeys[self:currentView()]
	return viewKey and viewKey.map
end

function HallOfFame.owns(p, p2): boolean
	for _, board in p.boards do
		if board.id == p2 then
			return true
		end
	end

	return false
end

function HallOfFame:setData(p)
	self.data = p

	if p and type(p.season) == "number" and p.season ~= self.viewSeason then
		self:setViewSeason(p.season)
	end

	for _, board in self.boards do
		if board.spec.locked then
			self:setChampions(board, nil)
		elseif not board.rotates then
			local v10 = p and p.boards and p.boards[board.id]
			self:setRows(board, v10)
			local v11

			if v10 and v10.status == "ok" then
				v11 = v10.list[1] or nil
			end

			self:setChampions(board, v11)
		end
	end

	if self.squads then
		self:refreshViews(nil)
	end
end

function HallOfFame:setViewSeason(viewSeason: number)
	self.viewSeason = viewSeason
	local viewKeys2 = viewKeys(viewSeason)
	local v10 = #viewKeys2 == #self.viewKeys

	if v10 then
		for k, v11 in viewKeys2 do
			if v11.map ~= self.viewKeys[k].map then
				v10 = false
				break
			end
		end
	end

	self.viewKeys = viewKeys2

	if v10 then
		return
	end

	self.viewIndex = 1

	for _, board in self.boards do
		local dots = board.dots

		if not (type(dots) == "table" and dots[1]) then
			continue
		end

		local dot = dots[1]
		local parent = dot.Parent
		local layoutOrder = dot.LayoutOrder
		local clones = {}

		for i = 1, #viewKeys2 do
			local clone = dot:Clone()
			clone.LayoutOrder = layoutOrder + i - 1
			clone.Parent = parent
			clones[i] = clone
		end

		for _, dot2 in dots do
			dot2:Destroy()
		end

		board.dots = clones
		board.shownIndex = nil
	end
end

function HallOfFame:sparkle(startedAt: number)
	local champs = {}

	for _, board in self.boards do
		for _, champ in board.champs do
			if champ.filled then
				table.insert(champs, champ)
			end
		end
	end

	if #champs == 0 then
		return
	end

	local v10 = champs[math.random(#champs)]

	for _, sparkle in self.sparkles do
		if not sparkle.icon.Visible then
			sparkle.icon.Visible = true
			sparkle.startedAt = startedAt
			sparkle.icon.Position = UDim2.fromScale(
				v10.feetX + (math.random() * 2 - 1) * 28,
				v10.feetY - 80 * (0.2 + math.random() * 0.75)
			)

			sparkle.size = 10 + math.random() * 6
			break
		end
	end
end

function HallOfFame:update(p: number, p2: number)
	self.seasonTimer -= p

	if self.seasonTimer <= 0 then
		self.seasonTimer = 30
		self:refreshSeason()
	end

	local view = self.lobbyView.view
	local _, v10 = view:getVisibleSize()

	if view.cameraY + v10 / 2 < Plaza.hall.top - 260 then
		return
	end

	self.time = p2

	if self.squads then
		local currentView = self:currentView()

		if currentView ~= self.viewIndex then
			self.viewIndex = currentView
			self:refreshViews(p2, nil, 1, true)
		end

		for _, board in self.boards do
			if not (board.manualUntil and os.clock() >= board.manualUntil) then
				continue
			end

			board.manualUntil = nil

			if board.shownIndex ~= self.viewIndex then
				self:refreshViews(p2, board, 1)
			end
		end
	end

	local v11 = math.sin(p2 * 4.2)

	for _, board in self.boards do
		if board.buttonScale then
			board.buttonScale.Scale = v11 * 0.05 + 1
		end

		if board.signAt then
			local v12 = math.clamp((p2 - board.signAt) / 0.35, 0, 1)
			local v13 = math.sin(v12 * 3.141592653589793)
			local udim = UDim2.fromOffset(0, v12 >= 1 and 0 or -math.round(board.signHop * v13))

			for k, signPart in board.signParts do
				signPart.Position = board.signBase[k] + udim
			end

			board.signPop.Scale = v12 >= 1 and 1 or v13 * 0.25 + 1

			if v12 >= 1 then
				board.signAt = nil
			end
		end

		if board.slideAt then
			local v12 = math.clamp((p2 - board.slideAt) / 0.3, 0, 1)
			local v13 = 1 - (1 - v12) ^ 3
			board.slide.Position = UDim2.fromOffset(math.round(board.slideWidth * (board.slideDir or 1) * (1 - v13)), 0)

			if v12 >= 1 then
				board.slideAt = nil
			end
		end

		for _, champ in board.champs do
			if p2 - (champ.poseAt or -1e999) >= 1 / 15 then
				champ.poseAt = p2
				champ.character:setPose(self.Character.idlePose(p2 + champ.breath))
			end

			if champ.filled then
				local v12 = math.sin(p2 * 2.4 + champ.breath) * 3

				if champ.rankText then
					champ.rankText.Position = UDim2.fromScale(champ.feetX, champ.rankY - 3 - v12)
				end

				champ.crown.Position = UDim2.fromScale(champ.feetX, champ.crownY - v12)
				champ.glow.ImageTransparency = 1 - (math.sin(p2 * 2 + champ.breath) * 0.1 + 0.24)
			end

			if not champ.pet.id then
				continue
			end

			if champ.petHopAt <= p2 then
				champ.petHopAt = p2 + 7 + math.random() * 3
				champ.pet:hop()
			end

			champ.pet:preview(p, p2, champ.petX, champ.petY, "sit", champ.petFacing, true)
		end
	end

	self.sparkleTimer -= p

	if self.sparkleTimer <= 0 then
		self.sparkleTimer = 0.35
		self:sparkle(p2)
	end

	for _, sparkle in self.sparkles do
		if not sparkle.icon.Visible then
			continue
		end

		local v12 = (p2 - sparkle.startedAt) / 0.9

		if v12 >= 1 then
			sparkle.icon.Visible = false
		else
			local v13 = sparkle.size * math.sin(v12 * 3.141592653589793)
			sparkle.icon.Size = UDim2.fromOffset(v13, v13)
			sparkle.icon.ImageTransparency = v12 * 0.4
		end
	end
end

return HallOfFame