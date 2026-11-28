local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Mastery = require(ReplicatedStorage.Shared.Defs.Mastery)
local Net = require(ReplicatedStorage.Shared.Net)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Season = require(ReplicatedStorage.Shared.Defs.Season)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local Style = require(script.Parent.Style)
local Weekend

if ReplicatedStorage.Shared.Defs:FindFirstChild("Weekend") then
	Weekend = require(ReplicatedStorage.Shared.Defs.Weekend)
else
	Weekend = nil
end

local font = Style.font
local color = Color3.fromRGB(255, 226, 122)
local color2 = Color3.fromRGB(201, 196, 222)
local color3 = Color3.fromRGB(20, 16, 28)
local v = { SeasonXp = "seasonPass", MasteryXp = "star", RaidMedals = "krakenMedal" }
local v2 = {
	SeasonXp = { "Every match gives double Season XP.", "Climb your Season Pass faster" },
	MasteryXp = { "Every match gives double Mastery XP.", "Level up your class faster" },
	RaidMedals = { "Kraken and Overseer raids give double Medals.", "More Medals from every raid" }
}

local v3 = {
	SeasonXp = {
		Color3.fromRGB(142, 60, 224),
		Color3.fromRGB(255, 200, 60),
		Color3.fromRGB(60, 30, 110),
		Color3.fromRGB(30, 20, 60)
	},
	MasteryXp = {
		Color3.fromRGB(255, 154, 46),
		Color3.fromRGB(255, 216, 74),
		Color3.fromRGB(110, 60, 20),
		Color3.fromRGB(50, 26, 12)
	},
	RaidMedals = {
		Color3.fromRGB(46, 124, 224),
		Color3.fromRGB(60, 224, 208),
		Color3.fromRGB(16, 60, 90),
		Color3.fromRGB(10, 26, 48)
	}
}

local v4 = {
	W = 1060,
	H = 500,
	bigH = 260,
	smallY = 276,
	smallH = 172,
	footY = 462,
	title = 46,
	text = 22,
	textLines = 2,
	tag = 22,
	mine = 24,
	small = 26,
	sub = 18,
	clockSmall = 28,
	clockBig = 76,
	col = 330,
	playW = 270,
	playH = 84,
	playText = 40,
	smallIcon = 56
}

local v5 = {
	W = 1020,
	H = 420,
	bigH = 230,
	smallY = 246,
	smallH = 168,
	footY = nil,
	title = 48,
	text = 28,
	textLines = 1,
	tag = 30,
	mine = 30,
	small = 32,
	sub = 30,
	clockSmall = 32,
	clockBig = 76,
	col = 380,
	playW = 300,
	playH = 92,
	playText = 44,
	smallIcon = 48,
	stack = true
}

local WeekendTab = {}

local v6 = nil

local function nowServer() -- 3 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function kindOf(kind: string) -- 2 equivalent calls inferred from this helper
	return Weekend and Weekend.kinds[kind] or {}
end

local function clock(p: number) -- 2 equivalent calls inferred from this helper
	local v7 = math.max(0, (math.floor(p)))
	local v8 = v7 // 86400
	local v9 = v7 % 86400 // 3600
	local v10 = v7 % 3600 // 60

	if v8 >= 1 then
		return `{v8}d {v9}h`
	end

	if v9 >= 1 then
		return `{v9}h {v10}m`
	end

	return `{math.max(1, v10)}m`
end

local function studioShift()
	local RunService = game:GetService("RunService")

	if not RunService:IsStudio() then
		return 0
	end

	local questTimeShift = workspace:GetAttribute("QuestTimeShift")

	if typeof(questTimeShift) == "number" and questTimeShift == questTimeShift then
		return (math.floor(questTimeShift * 86400))
	end

	return 0
end

local function localTime(p: number, p2: string) -- 3 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return DateTime.fromUnixTimestamp((math.floor(p + studioShift()))):FormatLocalTime(p2, "en-us")
	end)
	return if success then result else ""
end

function WeekendTab.events(p: number?)
	if not (Weekend and Weekend.on()) then
		return {}
	end

	local result = {}

	for _, v7 in Weekend.schedule(p or nowServer(), 4) do -- inferred equivalent call
		table.insert(result, {
			id = v7.id,
			kind = v7.kind,
			from = v7.from,
			to = v7.to,
			title = v7.title,
			live = v7.active and true or nil
		})
	end

	return result
end

function WeekendTab.shown(): boolean
	return #WeekendTab.events() > 0
end

function WeekendTab.notice(p)
	local v7 = nowServer() -- inferred equivalent call
	local v8 = WeekendTab.events(v7)[1]

	if not v8 then
		return nil
	end

	local preview = Weekend.PREVIEW or 86400

	if not v8.live and preview < v8.from - v7 or (v6 == v8.id or p and p.weekendSeen == v8.id) then
		return nil
	end

	return v8.id
end

function WeekendTab.markSeen(p)
	local notice = WeekendTab.notice(p)

	if notice then
		v6 = notice
		Net.get("Request"):FireServer("WeekendSeen", notice)
	end
end

local function label(state, textSize: number)
	state.FontFace = state.FontFace or font.display
	state.TextSize = textSize
	state.TextColor3 = state.TextColor3 or Color3.new(1, 1, 1)

	if state.Outline == 0 then
		state.Outline = nil
	else
		state.Outline = state.Outline or 2
	end

	state.Fit = state.Fit or math.floor(textSize * 0.6)
	return Kit.label(state)
end

local function iconOf(kind: string) -- 1 equivalent call inferred from this helper
	local v7 = v[kind]
	return if v7 and Kit.hasIcon(v7) then v7 else "events"
end

local function fitVariant(mine, list, mine2: number, p: number)
	local v7 = mine.AbsoluteSize.X > 0

	for _, item in list do
		if v7 then
			mine.Text = item

			if mine.TextBounds.X <= mine.AbsoluteSize.X * 0.94 then
				return item
			end
		elseif (utf8.len(item) or #item) * mine2 * 0.6 <= p then
			return item
		end
	end

	return list[#list]
end

function WeekendTab.build(p, flag: boolean, p2: number, p3: number, options)
	local v7 = options or {}
	local v8 = flag or Kit.isTouch()
	local v9

	if v8 then
		v9 = v5
	else
		v9 = v4
	end

	local v10 = {
		page = p,
		L = v9,
		clockAt = 0,
		time = 0,
		streakAt = 2
	}
	local parent = Create("Frame", {
		Name = "Weekend",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(v9.W, v9.H),
		BackgroundTransparency = 1,
		Parent = p
	}, { Create("UIScale", {
			Scale = math.min(1, (p2 - 24) / v9.W, (p3 - 8) / v9.H)
		}) })

	local glow = Create("Frame", {
		Name = "Glow",
		Position = UDim2.fromOffset(-6, -6),
		Size = UDim2.fromOffset(v9.W + 12, v9.bigH + 12),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = parent
	}, { Create("UIStroke", {
			Color = Color3.fromRGB(255, 208, 84),
			Thickness = 8,
			Transparency = 0.5
		}) })

	v10.glow = glow
	v10.glowStroke = glow:FindFirstChildWhichIsA("UIStroke")
	local v11 = Create("Frame", {
		Name = "This",
		Size = UDim2.fromOffset(v9.W, v9.bigH),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = parent
	}, { Create("UIStroke", { Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })

	v10.big = v11
	v10.bigGradient = Create("UIGradient", { Parent = v11 })
	v10.bigStroke = v11:FindFirstChildWhichIsA("UIStroke")
	v10.bigArt = Create("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		ResampleMode = Enum.ResamplerMode.Pixelated,
		Visible = false,
		Parent = v11
	})

	Create(
		"Frame",
		{
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(10, 8, 20),
			BorderSizePixel = 0,
			Parent = v11
		},
		{ Create("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.85),
					NumberSequenceKeypoint.new(0.24, 0.7),
					NumberSequenceKeypoint.new(0.32, 0.4),
					NumberSequenceKeypoint.new(0.66, 0.45),
					NumberSequenceKeypoint.new(1, 0.6)
				})
			}) }
	)

	v10.streak = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(-0.3, 0.5),
		Size = UDim2.new(0, 120, 2, 0),
		Rotation = 20,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Visible = false,
		Parent = v11
	}, { Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.78),
				NumberSequenceKeypoint.new(1, 1)
			})
		}) })

	v10.sparkles = {}

	for _, v12 in {
		{ 0.03, 0.14 },
		{ 0.975, 0.12 },
		{ 0.025, 0.86 },
		{ 0.42, 0.95 },
		{ 0.6, 0.93 }
	} do
		local icon = Kit.icon("star", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(v12[1], v12[2]),
			Size = UDim2.fromOffset(22, 22),
			ImageColor3 = Color3.fromRGB(255, 246, 200),
			Visible = false,
			Parent = v11
		})

		table.insert(v10.sparkles, icon)
	end

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v8 and 168 or 196, v9.bigH - (v8 and 52 or 58)),
		Size = UDim2.fromOffset(v8 and 132 or 128, v8 and 78 or 74),
		Rotation = -8,
		BackgroundColor3 = Color3.fromRGB(226, 60, 90),
		BorderSizePixel = 0,
		Parent = v11
	}, {
		Create("UIStroke", {
			Color = color3,
			Thickness = 5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}),
		Create("Frame", {
			Position = UDim2.fromOffset(6, 6),
			Size = UDim2.new(1, -12, 0, 6),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.65,
			BorderSizePixel = 0
		})
	})

	label({
		Size = UDim2.fromScale(1, 1),
		Text = "2X",
		TextColor3 = color,
		Outline = 4,
		Fit = 40,
		Parent = parent2
	}, v8 and 64 or 60)
	local v12 = v8 and 236 or 290
	local v13 = v9.W - v9.col - 16
	local textW = v13 - v12 - 20
	v10.textW = textW

	v10.bigTag = label({
		Position = UDim2.fromOffset(v12, v8 and 12 or 18),
		Size = UDim2.fromOffset(textW, v9.tag + 8),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = color,
		Outline = 2,
		Fit = v9.tag,
		Parent = v11
	}, v9.tag)
	local v14 = (v8 and 12 or 18) + v9.tag + 10
	v10.bigTitle = label({
		Position = UDim2.fromOffset(v12, v14),
		Size = UDim2.fromOffset(textW, v9.title + 8),
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = 3,
		Parent = v11
	}, v9.title)
	local v15 = v14 + v9.title + 12

	if not v8 then
		v10.bigLine = label({
			Position = UDim2.fromOffset(v12, v15),
			Size = UDim2.fromOffset(textW, v9.text * v9.textLines + 8),
			FontFace = font.bold,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			TextColor3 = Color3.fromRGB(242, 236, 255),
			Fit = v9.text - 4,
			Parent = v11
		}, v9.text)
		v15 += v9.text * v9.textLines + 14
	end

	v10.mine = label({
		Position = UDim2.fromOffset(v12, v15),
		Size = UDim2.fromOffset(textW, v9.mine + 8),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = color,
		Fit = v9.mine,
		Parent = v11
	}, v9.mine)
	local v16 = false
	v10.mine:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if v16 or not v10.mineVariants then
			return
		end

		v16 = true
		task.delay(0.1, function()
			v16 = false

			if v10.mineVariants and v10.mine.Visible then
				v10.mine.Text = fitVariant(v10.mine, v10.mineVariants, v9.mine, textW)
			end
		end)
	end)

	v10.bar = Create("Frame", {
		Position = UDim2.fromOffset(v12, v15 + v9.mine + 12),
		Size = UDim2.fromOffset(textW, v8 and 18 or 14),
		BackgroundColor3 = color3,
		BorderSizePixel = 0,
		Parent = v11
	}, { Create("UIStroke", { Color = Color3.fromRGB(58, 49, 80), Thickness = 2 }) })

	v10.barFill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = v10.bar
	})

	v10.barGradient = Create("UIGradient", { Parent = v10.barFill })
	v10.medalRow = Create("Frame", {
		Position = UDim2.fromOffset(v12, v15 - 2),
		Size = UDim2.fromOffset(textW, v9.mine + 16),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = v11
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local v17 = v9.mine + 12
	local function medalCell(layoutOrder: number, p4: string)
		return
			Kit.icon(not Kit.hasIcon(p4) and "trophy" or p4, {
				Size = UDim2.fromOffset(v17, v17),
				LayoutOrder = layoutOrder,
				Parent = v10.medalRow
			}),
			(label({
				Size = UDim2.fromOffset(0, v17),
				AutomaticSize = Enum.AutomaticSize.X,
				TextColor3 = color,
				LayoutOrder = layoutOrder + 1,
				Parent = v10.medalRow
			}, v9.mine))
	end

	local krakenIcon, krakenCount = medalCell(1, "krakenMedal")
	v10.krakenIcon = krakenIcon
	v10.krakenCount = krakenCount
	v10.medalSep = label({
		Size = UDim2.fromOffset(0, v17),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "·",
		TextColor3 = color2,
		LayoutOrder = 3,
		Parent = v10.medalRow
	}, v9.mine)
	local labIcon, labCount2 = medalCell(4, "labMedal")
	v10.labIcon = labIcon
	v10.labCount = labCount2
	v10.labLock = Kit.icon("lock", {
		Size = UDim2.fromOffset(v17 - 8, v17 - 8),
		LayoutOrder = 6,
		Visible = false,
		Parent = v10.medalRow
	})

	local v18 = v13 + v9.col / 2
	v10.colHead = label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(v18, v8 and 14 or 22),
		Size = UDim2.fromOffset(v9.col, v9.clockSmall + 8),
		TextColor3 = color,
		Fit = v9.clockSmall - 6,
		Parent = v11
	}, v9.clockSmall)
	v10.bigClock = label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v18, v9.bigH / 2 + 4),
		Size = UDim2.fromOffset(v9.col, v9.clockBig + 8),
		TextColor3 = color,
		Outline = 5,
		Fit = v9.clockBig - 20,
		Parent = v11
	}, v9.clockBig)
	v10.playButton = Kit.button({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v18, v9.bigH / 2 + 2),
		Size = UDim2.fromOffset(v9.playW, v9.playH),
		Kind = "primary",
		Text = "Play",
		Icon = "play",
		TextSize = v9.playText,
		OnClick = function()
			if v7.play then
				v7.play()
			end
		end,
		Parent = v11
	})

	v10.bigTime = label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(v18, v9.bigH - (v8 and 12 or 16)),
		Size = UDim2.fromOffset(v9.col + 20, v9.text + 8),
		FontFace = font.bold,
		TextColor3 = Color3.fromRGB(255, 232, 246),
		Fit = v9.text - 4,
		Parent = v11
	}, v9.text)

	v10.small = {}

	local v19 = math.floor((v9.W - 40) / 3)

	for i = 1, 3 do
		local v20 = Create("Frame", {
			Name = "Next" .. i,
			Position = UDim2.fromOffset((i - 1) * (v19 + 20), v9.smallY),
			Size = UDim2.fromOffset(v19, v9.smallH),
			BackgroundColor3 = Color3.fromRGB(37, 44, 72),
			BorderSizePixel = 0,
			Parent = parent
		}, { Create("UIStroke", {
				Color = color3,
				Thickness = 3,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}) })

		local v21 = { root = v20 }
		v21.tint = Create(
			"Frame",
			{
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				Parent = v20
			},
			{ Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.72, 1) }) }
		)

		v21.band = Create("Frame", {
			Size = UDim2.new(1, 0, 0, v8 and 16 or 14),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			Parent = v20
		})

		v21.bandGradient = Create("UIGradient", { Parent = v21.band })
		local v22 = {
			Position = UDim2.fromOffset(16, v8 and 24 or 26),
			Size = 0,
			TextXAlignment = 0,
			TextColor3 = 0,
			Outline = 0,
			Parent = 0
		}
		local v23

		if v9.stack then
			v23 = v19 - 32
		else
			v23 = v19 * 0.6
		end

		v22.Size = UDim2.fromOffset(v23, v9.tag + 6)
		v22.TextXAlignment = Enum.TextXAlignment.Left
		v22.TextColor3 = color2

		v22.Parent = v20
		v21.tag = label(v22, v9.tag)

		if not v9.stack then
			local v24 = Create("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -12, 0, 24),
				Size = UDim2.fromOffset(0, v9.tag + 12),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = color3,
				BackgroundTransparency = 0.25,
				BorderSizePixel = 0,
				Parent = v20
			}, { Create("UIPadding", {
					PaddingLeft = UDim.new(0, 10),
					PaddingRight = UDim.new(0, 10)
				}) })

			v21.badge = v24
			v21.date = label({
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				TextColor3 = color,
				Outline = 0,
				Parent = v24
			}, v9.tag)
		end

		local v24

		if v9.stack then
			v24 = v9.tag + 30 + v9.smallIcon / 2
		else
			v24 = v9.smallH / 2 + 22
		end

		v21.icon = Kit.icon("seasonPass", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(16 + v9.smallIcon / 2, v24),
			Size = UDim2.fromOffset(v9.smallIcon, v9.smallIcon),
			Parent = v20
		})

		Kit.snapIcon(v21.icon)
		local v25 = 16 + v9.smallIcon + 14
		local v26

		if v9.stack then
			v26 = v24 - v9.small / 2 - 4
		else
			v26 = v9.smallH / 2 - v9.small / 2 + 4
		end

		v21.name = label({
			Position = UDim2.fromOffset(v25, v26),
			Size = UDim2.fromOffset(v19 - v25 - 12, v9.small + 8),
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = v20
		}, v9.small)
		local v27 = v9.stack and 16 or v25
		local v28 = {
			Position = UDim2.fromOffset(v27, v26 + v9.small + (v9.stack and 22 or 10)),
			Size = UDim2.fromOffset(v19 - v27 - 12, v9.sub * (v9.stack and 1 or 2) + 6),
			FontFace = 0,
			TextXAlignment = 0,
			TextYAlignment = 0,
			TextWrapped = 0,
			TextColor3 = 0,
			Outline = 0,
			Parent = 0
		}
		local fontFace = if v9.stack then font.display else font.bold
		v28.FontFace = fontFace
		v28.TextXAlignment = Enum.TextXAlignment.Left
		v28.TextYAlignment = Enum.TextYAlignment.Top
		v28.TextWrapped = not v9.stack
		local textColor = if v9.stack then color else color2
		v28.TextColor3 = textColor
		v28.Outline = v9.stack and 2 or 0
		v28.Parent = v20
		v21.sub = label(v28, v9.sub)
		v10.small[i] = v21
	end

	if v9.footY then
		label({
			Position = UDim2.fromOffset(0, v9.footY),
			Size = UDim2.fromOffset(v9.W, v9.sub + 12),
			FontFace = font.bold,
			Text = "Every weekend has a new bonus: Season XP → Mastery XP → Raid Medals → …",
			TextColor3 = color2,
			Parent = parent
		}, v9.sub + 2)
	end

	local function paintMine(kind: string)
		local v20 = v7.profile and v7.profile() or {}
		local v21 = v3[kind] or v3.SeasonXp
		local visible = kind == "RaidMedals"
		v10.mine.Visible = not visible
		v10.bar.Visible = not visible
		v10.medalRow.Visible = visible

		if visible then
			v10.krakenCount.Text = tostring(Raid and Raid.medalsOf(v20, "Kraken") or 0)
			local v22 = Raid and Raid.bossOf("Overseer") and Raid.overseerOn and Raid.overseerOn()
			local v23 = v22 and Raid.bossUnlocked("Overseer", v20)
			v10.labIcon.Visible = v22 == true
			v10.medalSep.Visible = v22 == true
			local labLock = v10.labLock
			labLock.Visible = v22 == true and not v23
			v10.labCount.Visible = v22 == true
			local labCount = v10.labCount
			local text

			if v23 then
				text = tostring(Raid.medalsOf(v20, "Overseer"))
			else
				text = `W{Raid and Raid.bossUnlockWave("Overseer") or 45}`
			end

			labCount.Text = text
		else
			local _ = { "" }
			local v22, mineVariants

			if kind == "SeasonXp" then
				local xp = typeof(v20.season) == "table" and tonumber(v20.season.xp) or 0
				local tier = Season.tierOf(xp)
				local progress, v23 = Season.progressOf(xp)
				v22 = not (v23 and v23 > 0) and 1 or progress / v23
				mineVariants = { `Tier {tier} · 2x faster this weekend`, `Tier {tier} · 2x faster`, `Tier {tier}` }
			else
				local class = v20.class or "Survivor"
				local v23 = Classes[class] or Classes.Survivor
				local v24

				if typeof(v20.mastery) == "table" and typeof(v20.mastery.classes) == "table" then
					v24 = v20.mastery.classes[class]
				else
					v24 = false
				end

				local xp = typeof(v24) == "table" and tonumber(v24.xp) or 0
				local progress, v25, v26 = Mastery.progress(xp)
				v22 = not (v26 > 0) and 1 or v25 / v26
				local name = v23 and v23.name or "Survivor"

				mineVariants = {
					`{name} Lv {progress} · 2x faster this weekend`,
					`{name} Lv {progress} · 2x faster`,
					`{name} Lv {progress}`
				}
			end

			v10.mineVariants = mineVariants
			v10.mine.Text = fitVariant(v10.mine, mineVariants, v9.mine, textW)
			v10.barFill.Size = UDim2.fromScale(math.clamp(v22, 0, 1), 1)
			v10.barGradient.Color = ColorSequence.new(v21[1], v21[2])
		end
	end

	function v10.refresh()
		local v20 = nowServer() -- inferred equivalent call
		local events = WeekendTab.events(v20)
		local event = events[1]
		v10.big.Visible = event ~= nil
		v10.live = event ~= nil and event.live == true
		v10.glow.Visible = v10.live and not LowEnd.low()

		if event then
			local v21 = kindOf(event.kind) -- inferred equivalent call
			local v22 = v3[event.kind] or v3.SeasonXp

			v10.bigTag.Text = (event.live or not (event.from - v20 <= (Weekend.PREVIEW or 86400))) and "THIS WEEKEND"
				or "STARTS SOON"

			v10.bigTitle.Text = (v21.name or "Weekend Event"):gsub("^2x ", "")

			if v10.bigLine then
				local text = (v2[event.kind] or { "" })[1]
				local bigLine = v10.bigLine

				if event.title then
					text = `{event.title}! {text}`
				end

				bigLine.Text = text
			end

			paintMine(event.kind)

			local formatted = `weekend_bg_{event.kind}`
			local visible = PixelUi.sprite(formatted) ~= nil
			v10.bigArt.Visible = visible

			if visible and v10.artName ~= formatted then
				v10.artName = formatted
				PixelUi.paint(v10.bigArt, formatted)
			end

			v10.bigGradient.Color = ColorSequence.new(v22[3], v22[4])
			local bigStroke = v10.bigStroke
			local color4

			if event.live then
				color4 = Color3.fromRGB(255, 208, 84)
			else
				color4 = v22[2]
			end

			bigStroke.Color = color4
			v10.bigStroke.Thickness = event.live and 4 or 3

			if event.live then
				local colHead = v10.colHead
				colHead.Text = `Ends in {clock(event.to - v20)}` -- inferred equivalent call
				v10.bigClock.Visible = false
				v10.playButton.root.Visible = v7.play ~= nil
			else
				v10.colHead.Text = "STARTS IN"
				local bigClock = v10.bigClock
				bigClock.Text = clock(event.from - v20) -- inferred equivalent call
				v10.bigClock.Visible = true
				v10.playButton.root.Visible = false
			end

			local colHead = v10.colHead
			local textColor = if event.live then color else color2
			colHead.TextColor3 = textColor
			local bigTime = v10.bigTime
			bigTime.Text = `{localTime(event.from, "ddd h:mm A")} – {localTime(event.to, "ddd h:mm A")}` -- inferred equivalent call
		end

		local visible = v10.live and not LowEnd.low()

		for _, sparkle in v10.sparkles do
			sparkle.Visible = visible
		end

		v10.streak.Visible = false

		local function weeksTag(k: number) -- 1 equivalent call inferred from this helper
			if k <= 1 then
				return "NEXT WEEKEND"
			end

			return `IN {k} WEEKS`
		end

		for k, v21 in v10.small do
			local event2 = events[k + 1]
			v21.tag.Text = weeksTag(k) -- inferred equivalent call

			if event2 then
				local v22 = v3[event2.kind] or v3.SeasonXp
				local text = localTime(event2.from, "MMM D") -- inferred equivalent call

				if v21.date then
					v21.date.Text = text
				end

				local name = kindOf(event2.kind).name or "Weekend Event" -- inferred equivalent call
				local name2 = v21.name

				if v9.stack then
					name = name:gsub("^2x ", "")
				end

				name2.Text = name

				local sub = v21.sub

				if not v9.stack then
					if typeof(event2.title) == "string" and event2.title ~= "" then
						text = event2.title
					else
						text = (v2[event2.kind] or { "", "" })[2]
					end
				end

				sub.Text = text

				Kit.setIcon(v21.icon, iconOf(event2.kind)) -- inferred equivalent call
				v21.bandGradient.Color = ColorSequence.new(v22[1], v22[2])
				v21.tint.BackgroundColor3 = v22[1]
			else
				if v21.date then
					v21.date.Text = "Soon"
				end

				v21.name.Text = "Coming soon"
				v21.sub.Text = v9.stack and "Soon" or "A new bonus is on the way!"
				Kit.setIcon(v21.icon, "events")
				v21.bandGradient.Color = ColorSequence.new(Color3.fromRGB(96, 102, 130), Color3.fromRGB(140, 146, 176))
				v21.tint.BackgroundColor3 = Color3.fromRGB(96, 102, 130)
			end
		end
	end

	function v10.update(p4: number)
		v10.clockAt += p4
		v10.time += p4

		if v10.clockAt >= 30 then
			v10.clockAt = 0
			v10.refresh()
		end

		if not v10.live or LowEnd.low() then
			return
		end

		local v20 = math.sin(v10.time * 3.141592653589793 / 0.8) * 0.5 + 0.5
		v10.glowStroke.Transparency = (1 - v20) * 0.45 + 0.35
		v10.bigTag.TextColor3 = color:Lerp(Color3.new(1, 1, 1), v20 * 0.35)

		for k, sparkle in v10.sparkles do
			sparkle.ImageTransparency = (1 - (math.sin(v10.time * 2.4 + k * 1.7) * 0.5 + 0.5)) ^ 2 * 0.85 + 0.15
		end

		v10.streakAt -= p4

		if v10.streakAt <= 0 then
			v10.streakAt = 5
			v10.streakStart = v10.time
		end

		if v10.streakStart then
			local v21 = (v10.time - v10.streakStart) / 0.9

			if v21 >= 1 then
				v10.streakStart = nil
				v10.streak.Visible = false
			else
				v10.streak.Visible = true
				v10.streak.Position = UDim2.fromScale(-0.15 + 1.3 * v21, 0.5)
			end
		end
	end
	v10.refresh()
	return v10
end

return WeekendTab