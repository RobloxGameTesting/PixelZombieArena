local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Leaderboards = require(ReplicatedStorage.Shared.Defs.Leaderboards)
local Mastery = require(ReplicatedStorage.Shared.Defs.Mastery)
local Look = require(script.Parent.Parent.Look)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)
local vector2 = Vector2.new(820, 548)

local v = Mastery.isEnabled() and 232 or 270

local v2 = Mastery.isEnabled() and 190 or 220
local color3 = Color3.fromRGB(255, 208, 84)

local v3 = vector2.X - 290 - 20

local v4 = math.floor((v3 - 24) / 3)

local vector2_2 = Vector2.new(220, 50)

local v5 = {
	WINDOW = Vector2.new(1200, 440),
	PAD = 12,
	STAGE = Vector2.new(300, 220),
	PREVIEW = 180,
	EMBLEM = 56,
	TILE_H = 100,
	TEXT = 30,
	BIG = 40,
	RANK_H = 76,
	MEDALS_H = 64,
	MEDALS_LIST_X = 300,
	MEDAL_CHIP = Vector2.new(250, 56)
}

v5.RIGHT_X = v5.PAD + v5.STAGE.X + v5.PAD
v5.RIGHT_W = v5.WINDOW.X - v5.RIGHT_X - v5.PAD
v5.TILE_W = math.floor((v5.RIGHT_W - 24) / 3)
v5.RANK_TOP = 8 + v5.TILE_H * 2 + 12 + 8
v5.MEDALS_TOP = v5.RANK_TOP + v5.RANK_H + 8
local v6 = false

local hex = color.deny:ToHex()
local v7 = {
	{
		icon = "trophy",
		name = "Best wave",
		value = function(p)
			local bestWaveHard = tonumber(p.bestWaveHard) or 0

			if bestWaveHard > 0 then
				return `{ShopParts.withCommas(p.bestWave)} <font color="#{hex}">· {ShopParts.withCommas(bestWaveHard)}</font>`
			end

			return ShopParts.withCommas(p.bestWave)
		end,
		label = function(p)
			if (tonumber(p.bestWaveHard) or 0) > 0 then
				return `Best wave · <font color="#{hex}">Hard</font>`
			end

			return "Best wave"
		end
	},
	{
		icon = "skull",
		name = "Total kills",
		value = function(p)
			return ShopParts.withCommas(p.totalKills)
		end
	},
	{
		icon = "play",
		name = "Matches",
		value = function(p)
			return ShopParts.withCommas(p.matches)
		end
	},
	{
		icon = "pistol",
		name = "Guns owned",
		value = function(p)
			local count = 0
			local count2 = 0

			for _, item in Guns.list do
				if Crates.hides(item, Players.LocalPlayer) then
					continue
				end

				count += 1

				if p.weapons[item.id] then
					count2 += 1
				end
			end

			return `{count2} / {count}`
		end
	},
	{
		icon = "crown",
		name = "Classes owned",
		value = function(p)
			local count = 0
			local count2 = 0

			for k, class in Classes do
				if class.comingSoon or not (class.enabled == nil or not Crates.hides(class, Players.LocalPlayer)) then
					continue
				end

				count += 1

				if p.classes[k] then
					count2 += 1
				end
			end

			return `{count2} / {count}`
		end
	},
	{
		icon = "upgrade",
		name = "Gun upgrades",
		value = function(p)
			local count = 0
			local total = 0

			for k in p.weapons do
				count += 1
				total += p.levels[k] or 0
			end

			return `{total} / {count * Guns.maxLevel}`
		end
	}
}

local Profile = {}
Profile.__index = Profile

function Profile.new(p, lobbyView)
	local object = setmetatable({}, Profile)
	object.lobbyView = lobbyView
	object.profile = lobbyView.profile
	object.board = nil
	object.time = 0
	local compact = Kit.compact()
	object.compact = compact
	v6 = compact
	local v8

	if compact then
		v8 = v5.STAGE
	else
		v8 = Vector2.new(250, v)
	end

	local udim

	if compact then
		udim = UDim2.fromOffset(v5.PAD, 8)
	else
		udim = UDim2.fromOffset(20, 16)
	end

	local v9 = not compact and 20 or v5.PAD
	local v10 = not compact and 290 or v5.RIGHT_X
	local v11 = if compact then v5.RIGHT_W else v3
	local window = ShopParts.window

	local size = if compact then v5.WINDOW else vector2
	object.shop = window(p, {
		Name = "Profile",
		Title = "Profile",
		Icon = "classSurvivor",
		Size = size,
		Compact = compact,
		Money = false,
		OnClose = function()
			object:close()
		end,
		Connections = lobbyView.connections
	})

	local body = object.shop.body
	local localPlayer = Players.LocalPlayer
	local parent

	if PixelUi.on() then
		parent = PixelUi.image("ui_card", {
			Position = udim,
			Size = UDim2.fromOffset(v8.X, v8.Y),
			ClipsDescendants = true,
			Parent = body
		})
	else
		parent = Create("Frame", {
			Position = UDim2.fromOffset(20, 16),
			Size = UDim2.fromOffset(250, v),
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = body
		}, {
			Create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(Color3.fromRGB(96, 88, 60), Color3.fromRGB(36, 34, 30))
			}),
			Create("UIStroke", {
				Color = color.panelEdge,
				Thickness = 2,
				Transparency = 0.2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			})
		})
	end

	Kit.stand(parent, UDim.new(0.5, 0), UDim.new(1, -30), 180, Color3.fromRGB(255, 220, 140))
	local create = Create("Frame", {
		Position = UDim2.new(0.5, 0, 1, -30),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = parent
	})

	local ui = CharacterArt.ui
	local v12 = Look.get()
	local v13 = if compact then v5.PREVIEW else v2
	object.character = ui(create, v12, v13)
	object.character:setWeapon("pistol")
	object.character:setAim(0.35)
	local snapIcon = Kit.snapIcon
	local icon = Kit.icon
	local v14 = { Position = UDim2.fromOffset(8, 8), Size = 0, Parent = 0 }
	local size2

	if compact then
		size2 = UDim2.fromOffset(v5.EMBLEM, v5.EMBLEM)
	else
		size2 = UDim2.fromOffset(64, 64)
	end

	v14.Size = size2
	v14.Parent = parent
	object.emblem = snapIcon(icon("classSurvivor", v14))

	local v15 = udim.Y.Offset + v8.Y + (compact and 4 or 8)
	Kit.label({
		AutoLocalize = false,
		Position = UDim2.fromOffset(v9, v15),
		Size = UDim2.fromOffset(v8.X, compact and 38 or 30),
		FontFace = font.heavy,
		Text = localPlayer.DisplayName,
		TextSize = not compact and 24 or v5.TEXT,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = body
	})

	Kit.label({
		AutoLocalize = false,
		Visible = not compact,
		Position = UDim2.fromOffset(20, v15 + 30),
		Size = UDim2.fromOffset(250, 20),
		FontFace = font.medium,
		Text = `@{localPlayer.Name}`,
		TextSize = Kit.touchSize(15, 18),
		TextColor3 = color.textDim,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = body
	})

	local v16 = {
		Position = UDim2.fromOffset(v9, v15 + (compact and 40 or 58)),
		Size = UDim2.fromOffset(v8.X, compact and 84 or 24),
		BackgroundTransparency = 1,
		Parent = body
	}
	local fillDirection

	if compact then
		fillDirection = Enum.FillDirection.Vertical
	else
		fillDirection = Enum.FillDirection.Horizontal
	end

	object.classRow = Create("Frame", v16, { Create("UIListLayout", {
			FillDirection = fillDirection,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local v17 = v15 + 88

	object.camp = Create("TextButton", {
		Visible = false,
		Position = UDim2.fromOffset(v9, v17),
		Size = UDim2.fromOffset(v8.X, 60),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = body
	})

	Kit.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(120, 24),
		TextXAlignment = Enum.TextXAlignment.Right,
		FontFace = font.bold,
		TextSize = Kit.isTouch() and 20 or 15,
		TextColor3 = color.textDim,
		Text = "Bonuses ▲",
		Parent = object.camp
	})

	object.campPerks = object:createCampPerks(body, v9, v17)
	object.camp.Activated:Connect(function()
		if object.campPerks.hovered then
			object.campPerks.hovered = false
		else
			object:toggleCampPerks(not object.campPerks.root.Visible, false)
		end
	end)
	object.camp.MouseEnter:Connect(function()
		if not (Kit.isTouch() or object.campPerks.root.Visible) then
			object:toggleCampPerks(true, true)
		end
	end)
	object.camp.MouseLeave:Connect(function()
		if object.campPerks.hovered then
			object:toggleCampPerks(false, false)
		end
	end)

	table.insert(lobbyView.connections, UserInputService.InputBegan:Connect(function(input)
		if
			not object.campPerks.root.Visible
			or input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end

		local vector2_3 = Vector2.new(input.Position.X, input.Position.Y)
		local function inside(p2): boolean -- 2 equivalent calls inferred from this helper
			local absolutePosition = p2.AbsolutePosition
			local absoluteSize = p2.AbsoluteSize
			return vector2_3.X >= absolutePosition.X
				and vector2_3.X <= absolutePosition.X + absoluteSize.X
				and vector2_3.Y >= absolutePosition.Y
				and vector2_3.Y <= absolutePosition.Y + absoluteSize.Y
		end

		if not inside(object.campPerks.root) and not inside(object.camp) then -- inferred equivalent call
			object:toggleCampPerks(false, false)
		end
	end))

	local touch = Kit.isTouch()
	object.campLevel = Kit.label({
		Size = UDim2.new(1, 0, 0, 22),
		FontFace = font.heavy,
		TextSize = touch and 23 or 19,
		Fit = 13,
		TextColor3 = color3,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = object.camp
	})

	local parent2 = Create("Frame", {
		Position = UDim2.fromOffset(0, 26),
		Size = UDim2.new(1, 0, 0, 12),
		BackgroundColor3 = color.inset,
		BorderSizePixel = 0,
		Parent = object.camp
	}, { Create("UIStroke", { Color = Color3.fromRGB(10, 12, 18), Thickness = 2 }) })

	object.campFill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = color3,
		BorderSizePixel = 0,
		Parent = parent2
	})

	object.campNext = Kit.label({
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 20),
		FontFace = font.bold,
		TextSize = touch and 20 or 15,
		Fit = 11,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = object.camp
	})

	local v18 = not compact and 140 or v5.TILE_H
	local v19 = {
		Position = UDim2.fromOffset(v10, compact and 8 or 16),
		Size = UDim2.fromOffset(v11, v18 * 2 + 12),
		BackgroundTransparency = 1,
		Parent = body
	}

	local v20 = if compact then v5.TILE_W else v4
	local parent3 = Create("Frame", v19, {
		Create("UIGridLayout", {
			CellSize = UDim2.fromOffset(v20, v18),
			CellPadding = UDim2.fromOffset(12, 12),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	object.values = {}
	object.names = {}

	for k, v21 in v7 do
		local inset = Kit.inset({ LayoutOrder = k, Parent = parent3 })

		if compact then
			Kit.icon(v21.icon, {
				Position = UDim2.fromOffset(10, 8),
				Size = UDim2.fromOffset(42, 42),
				Parent = inset
			})

			object.values[k] = Kit.label({
				Position = UDim2.fromOffset(60, 4),
				Size = UDim2.new(1, -68, 0, 48),
				FontFace = font.display,
				TextSize = v5.BIG,
				Fit = v5.TEXT,
				RichText = v21.label ~= nil,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = inset
			})

			object.names[k] = Kit.label({
				Position = UDim2.fromOffset(10, 54),
				Size = UDim2.new(1, -20, 0, 40),
				FontFace = font.bold,
				Text = v21.name,
				TextSize = v5.TEXT,
				Fit = v5.TEXT - 6,
				RichText = v21.label ~= nil,
				TextColor3 = color.textDim,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = inset
			})
		else
			Kit.icon(v21.icon, {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 12),
				Size = UDim2.fromOffset(48, 48),
				Parent = inset
			})

			object.values[k] = Kit.label({
				Position = UDim2.fromOffset(0, 64),
				Size = UDim2.new(1, 0, 0, 38),
				FontFace = font.display,
				TextSize = 30,
				Fit = 20,
				RichText = v21.label ~= nil,
				Parent = inset
			})

			object.names[k] = Kit.label({
				Position = UDim2.fromOffset(0, 104),
				Size = UDim2.new(1, 0, 0, 22),
				FontFace = font.bold,
				Text = v21.name,
				TextSize = Kit.touchSize(16, 19),
				Fit = 13,
				RichText = v21.label ~= nil,
				TextColor3 = color.textDim,
				Parent = inset
			})
		end
	end

	local inset = Kit.inset({
		Position = UDim2.fromOffset(v10, not compact and 322 or v5.RANK_TOP),
		Size = UDim2.fromOffset(v11, not compact and 76 or v5.RANK_H),
		Parent = body
	})
	local v21 = compact and 290 or 176
	Kit.icon("trophy", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(46, 46),
		Parent = inset
	})

	object.rankTitle = Kit.label({
		Position = UDim2.fromOffset(72, compact and 2 or 12),
		Size = UDim2.new(1, -72 - v21 - 20, 0, compact and 36 or 30),
		FontFace = font.display,
		TextSize = not compact and 24 or v5.TEXT,
		TextColor3 = color.selected,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = inset
	})

	object.rankSub = Kit.label({
		Position = UDim2.fromOffset(72, compact and 38 or 44),
		Size = UDim2.new(1, -72 - v21 - 20, 0, compact and 36 or 20),
		FontFace = font.medium,
		TextSize = not compact and 15 or v5.TEXT,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = inset
	})

	Kit.button({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, -2),
		Size = UDim2.fromOffset(v21, compact and 60 or 50),
		Kind = "info",
		Icon = "trophy",
		IconSize = compact and 36 or 28,
		Text = "Leaderboard",
		TextSize = not compact and 20 or v5.TEXT,
		OnClick = function()
			lobbyView:openMenu("Leaderboard", "wave")
		end,
		Parent = inset
	})

	local inset2 = Kit.inset
	local position

	if compact then
		position = UDim2.fromOffset(v10, v5.MEDALS_TOP)
	else
		position = UDim2.fromOffset(20, 412)
	end

	local size3

	if compact then
		size3 = UDim2.fromOffset(v11, v5.MEDALS_H)
	else
		size3 = UDim2.new(1, -40, 0, 64)
	end

	local parent4 = inset2({ Position = position, Size = size3, Parent = body })

	local v22 = not compact and 236 or v5.MEDALS_LIST_X
	object.medalsIcon = Kit.icon("medalGold", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(46, 46),
		Parent = parent4
	})

	Kit.label({
		Position = UDim2.fromOffset(70, compact and 12 or 8),
		Size = UDim2.fromOffset(v22 - 70 - 8, compact and 40 or 28),
		FontFace = font.display,
		Text = compact and "Medals" or "Season Medals",
		TextSize = not compact and 20 or v5.TEXT,
		TextColor3 = color.selected,
		TextXAlignment = Enum.TextXAlignment.Left,
		Fit = 14,
		Parent = parent4
	})

	Kit.label({
		Visible = not compact,
		Position = UDim2.fromOffset(70, 36),
		Size = UDim2.fromOffset(158, 18),
		FontFace = font.medium,
		Text = PixelUi.on() and "Top 100 only" or "Top 100 of each season",
		TextSize = Kit.touchSize(13, 16),
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Fit = 10,
		Parent = parent4
	})

	object.medalList = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(v22, 0),
		Size = UDim2.new(1, -v22 - 8, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = color.textDim,
		ScrollingDirection = Enum.ScrollingDirection.X,
		Selectable = false,
		Parent = parent4
	}, {
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Create("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2) })
	})

	object.medalEmpty = Kit.label({
		Position = UDim2.fromOffset(v22, 0),
		Size = UDim2.new(1, -v22 - 14, 1, 0),
		FontFace = font.bold,
		Text = compact and "No medals yet. Get Top 100 in a season!" or "No medals yet. Finish a season in the Top 100 to earn one!",
		TextSize = not compact and 16 or v5.TEXT,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		Fit = 12,
		Parent = parent4
	})

	object.medalKey = nil
	object:refresh()
	return object
end

local function medalChip(medalList, season: number?, result, k: number, tower)
	local v8 = Leaderboards.medalById[Leaderboards.medalOf(result.rank) or "bronze"]
	local v9 = Leaderboards.spec(result.board or "wave") or Leaderboards.wave
	local v10

	if v9.raid and typeof(result.value) == "number" then
		v10 = `{v9.title} {Leaderboards.raidTime(result.value)}`
	else
		v10 = v9.title
	end

	local v11

	if typeof(result.map) == "string" then
		v11 = Leaderboards.mapName and Leaderboards.mapName(result.map)
	else
		v11 = false
	end

	if v11 then
		if v9.id == "hard" then
			v10 = `{v11} (Hard)`
		else
			v10 = v11
		end
	end

	local v12

	if tower then
		v12 = tower.title
	else
		v12 = `Season {season}`
	end

	if tower then
		v10 = tower.name
	end

	local v13 = PixelUi.on()
	local v14

	if typeof(result.squad) == "number" then
		v14 = result.squad >= 2
	else
		v14 = false
	end

	local v15 = if v6 then v5.MEDAL_CHIP else vector2_2
	local parent

	if v13 then
		parent = PixelUi.image("ui_card", {
			Size = UDim2.fromOffset(v15.X, v15.Y),
			Selectable = true,
			LayoutOrder = k,
			Parent = medalList
		})
	else
		parent = Create("Frame", {
			Size = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
			BackgroundColor3 = color.panelTop,
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			Selectable = true,
			LayoutOrder = k,
			Parent = medalList
		}, { Create("UIStroke", {
				Color = color.panelEdge,
				Thickness = 2,
				Transparency = 0.3,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}) })
	end

	local v16 = v13 and 54 or 50
	local v17 = v13 and 9 or 6
	Kit.icon(v8.icon, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, v13 and 7 or 4, 0.5, 0),
		Size = UDim2.fromOffset(42, 42),
		Parent = parent
	})

	if v6 then
		local label = Kit.label
		local v18 = {
			Position = UDim2.fromOffset(v16, 0),
			Size = UDim2.new(1, -(v16 + v17), 1, 0),
			FontFace = font.display,
			Text = 0,
			TextSize = 0,
			TextXAlignment = 0,
			Fit = 16,
			Parent = 0
		}
		local text

		if tower then
			text = `#{result.rank} · {tower.title}`
		elseif v14 then
			text = `#{result.rank} · S{season} · Squad`
		else
			text = `#{result.rank} · S{season}`
		end

		v18.Text = text

		v18.TextSize = v5.TEXT
		v18.TextXAlignment = Enum.TextXAlignment.Left

		v18.Parent = parent
		label(v18)
	else
		if v14 then
			Kit.label({
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -v17, 0, 6),
				Size = UDim2.fromOffset(54, 18),
				FontFace = font.heavy,
				Text = "Squad",
				TextSize = Kit.touchSize(13, 16),
				TextColor3 = Color3.fromRGB(120, 186, 255),
				TextXAlignment = Enum.TextXAlignment.Right,
				Outline = 1.2,
				Fit = 10,
				Parent = parent
			})
		end

		Kit.label({
			Position = UDim2.fromOffset(v16, 3),
			Size = UDim2.new(1, -(v16 + v17), 0, 24),
			FontFace = font.display,
			Text = `#{result.rank}`,
			TextSize = 22,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = parent
		})

		Kit.label({
			Position = UDim2.fromOffset(v16, 27),
			Size = UDim2.new(1, -(v16 + v17), 0, 18),
			FontFace = font.bold,
			Text = `{v12} · {v10}`,
			TextSize = Kit.touchSize(13, 16),
			TextColor3 = color.textDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Fit = 10,
			Parent = parent
		})
	end
end

function Profile:createCampPerks(parent, p: number, p2: number)
	local touch = Kit.isTouch()
	local v8 = touch and 44 or 34
	local v9 = #Mastery.campPerks

	local v10 = Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromOffset(p, p2 - 6),
		Size = UDim2.fromOffset(touch and 420 or 320, v9 * v8 + 40 + 10),
		BackgroundColor3 = color.panelEdge,
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		ZIndex = 40,
		Visible = false,
		Parent = parent
	}, { Create("UIStroke", { Color = color3, Thickness = 2, Transparency = 0.3 }) })

	Kit.label({
		Position = UDim2.fromOffset(14, 8),
		Size = UDim2.new(1, -28, 0, 26),
		FontFace = font.heavy,
		TextSize = touch and 24 or 18,
		TextColor3 = color3,
		Text = "CAMP BONUSES",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 41,
		Parent = v10
	})

	local rows = {}

	for k, campPerk in Mastery.campPerks do
		local v11 = 40 + (k - 1) * v8
		rows[k] = {
			perk = campPerk,
			icon = Kit.icon("check", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromOffset(14, v11 + v8 / 2),
				Size = UDim2.fromOffset(touch and 28 or 22, touch and 28 or 22),
				ZIndex = 41,
				Parent = v10
			}),
			text = Kit.label({
				Position = UDim2.fromOffset(touch and 52 or 44, v11),
				Size = UDim2.new(1, touch and -66 or -58, 0, v8),
				FontFace = font.bold,
				TextSize = touch and 23 or 17,
				Fit = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 41,
				Parent = v10
			})
		}
	end

	return { root = v10, rows = rows, hovered = false }
end

function Profile:refreshCampPerks(p: number)
	for _, row in self.campPerks.rows do
		local v8 = row.perk.level <= p
		Kit.setIcon(row.icon, v8 and "check" or "lock")
		row.icon.ImageTransparency = v8 and 0 or 0.35
		local text = row.text
		local text3

		if v8 then
			text3 = row.perk.label
		else
			text3 = `Lv {row.perk.level} · {row.perk.label}`
		end

		text.Text = text3
		local text2 = row.text
		local textColor = if v8 then color2 else color.textDim
		text2.TextColor3 = textColor
	end
end

function Profile:toggleCampPerks(flag: boolean, flag2: boolean)
	local campPerks = self.campPerks
	campPerks.root.Visible = flag and self.camp.Visible
	campPerks.hovered = flag and flag2
end

function Profile:refreshCamp()
	local mastery = self.profile.mastery
	local camp

	if typeof(mastery) == "table" then
		camp = mastery.camp
	end

	local camp2 = self.camp
	camp2.Visible = typeof(camp) == "table" and not self.compact

	if not self.camp.Visible then
		return
	end

	local progress, v8, v9 = Mastery.progress(camp.xp or 0, Mastery.campMaxLevel)
	self.campLevel.Text = `Camp Lv {progress}`
	self.campFill.Size = UDim2.fromScale(not (v9 > 0) and 1 or math.clamp(v8 / v9, 0, 1), 1)
	local v10 = nil

	for _, campPerk in Mastery.campPerks do
		if progress < campPerk.level then
			v10 = campPerk
			break
		end
	end

	self.campNext.Text = not v10 and "All camp bonuses unlocked!" or `Lv {v10.level}: {v10.label}`
	self:refreshCampPerks(progress)
end

function Profile:refreshMedals()
	local v8 = {}

	for k, v9 in self.profile.seasonResults or {} do
		local season = tonumber(k)

		if season and v9.rank and v9.rank >= 1 then
			table.insert(v8, { season = season, result = v9 })
		end
	end

	table.sort(v8, function(a, b): boolean
		return a.season > b.season
	end)

	for k, tower in self.profile.towerMedals or {} do
		if not (typeof(tower) == "table" and typeof(tower.rank) == "number" and tower.rank >= 1) then
			continue
		end

		table.insert(v8, k, {
			tower = tower,
			result = { rank = tower.rank }
		})
	end

	local v9 = {}

	for _, v10 in v8 do
		local v11

		if v10.tower then
			v11 = `T:{v10.tower.id}:{v10.tower.rank}`
		else
			v11 = `{v10.season}:{v10.result.rank}:{v10.result.board}:{v10.result.squad or 1}:{v10.result.map or ""}`
		end

		table.insert(v9, v11)
	end

	local joined = table.concat(v9, "|")

	if joined == self.medalKey then
		return
	end

	self.medalKey = joined

	for _, guiObject in self.medalList:GetChildren() do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	for k, v10 in v8 do
		medalChip(self.medalList, v10.season, v10.result, k, v10.tower)
	end

	self.medalEmpty.Visible = #v8 == 0
	self.medalsIcon.ImageTransparency = #v8 == 0 and 0.55 or 0
	self.medalList.CanvasPosition = Vector2.zero
end

function Profile:refreshRank()
	local board = self.board
	local bestWave = self.profile.bestWave
	local text, text2

	if board then
		if board.status == "ok" then
			if board.me.dev then
				text = "Developer account"

				if PixelUi.on() then
					text2 = "Dev runs don't count"
				else
					text2 = "Dev runs don't count on the board"
				end
			elseif board.me.rank then
				local season = board.season or Leaderboards.seasonOf(Workspace:GetServerTimeNow())
				local timeLeft = Leaderboards.timeLeft(Leaderboards.secondsLeft(season, Workspace:GetServerTimeNow()))
				text = `#{board.me.rank} on the leaderboard`
				text2 = `Season {season} · ends in {timeLeft}`
			elseif bestWave > 0 then
				text = `Not in the Top {board.size} yet`

				if board.cutoff then
					text2 = `Reach wave {board.cutoff + 1} to get on the board`
				else
					text2 = "Keep playing to get on the board"
				end
			else
				text = "Not ranked yet"
				text2 = "Finish a match to get on the board"
			end
		else
			text = "Leaderboard"
			text2 = "Rank unavailable right now"
		end
	else
		text = "Leaderboard"
		text2 = "Checking your rank..."
	end

	self.rankTitle.Text = text
	self.rankSub.Text = text2
end

function Profile:refresh()
	local profile = self.profile

	for k, v8 in v7 do
		self.values[k].Text = v8.value(profile)

		if v8.label then
			self.names[k].Text = v8.label(profile)
		end
	end

	local class = Classes[not Classes[profile.class] and "Survivor" or profile.class]
	Kit.setIcon(self.emblem, class.emblem)

	if self.shop.window.icon then
		Kit.setIcon(self.shop.window.icon, class.emblem)
	end

	for _, guiObject in self.classRow:GetChildren() do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	Kit.label({
		LayoutOrder = 1,
		Size = UDim2.fromOffset(0, self.compact and 38 or 24),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		Text = class.name,
		TextSize = not self.compact and 18 or v5.TEXT,
		Parent = self.classRow
	})

	local rarityChip = ShopParts.rarityChip
	local rarity = class.rarity
	local textSize

	if self.compact then
		textSize = v5.TEXT
	end

	local size

	if self.compact then
		size = UDim2.fromOffset(0, 40)
	end

	rarityChip(rarity, { LayoutOrder = 2, TextSize = textSize, Size = size, Parent = self.classRow })

	self:refreshRank()
	self:refreshMedals()
	self:refreshCamp()
end

function Profile:setProfile(profile)
	self.profile = profile

	if self:isOpen() then
		self:refresh()
	end
end

function Profile:setBoard(board)
	self.board = board

	if self:isOpen() then
		self:refreshRank()
	end
end

function Profile:update(p: number)
	self.time += p
	self.character:setPose(CharacterArt.class().idlePose(self.time))
end

function Profile:open()
	self.board = self.lobbyView:leaderboardData("wave")
	self.character:setLook(Look.get())
	self:refresh()
	self.shop.open()
	self.lobbyView:requestLeaderboard("wave")
end

function Profile:close()
	self:toggleCampPerks(false, false)
	self.shop.close()
end

function Profile.isOpen(p)
	return p.shop.isOpen()
end

return Profile