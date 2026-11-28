local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Leaderboards = require(ReplicatedStorage.Shared.Defs.Leaderboards)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local RaidTeam = require(script.Parent.RaidTeam)
local Shapes = require(script.Parent.Parent.Shapes)
local Style = require(script.Parent.Parent.UI.Style)

local font = Style.font

local v = {
	header = { -66, -222, 66, -200 },
	screen = { -70, -190, 70, -66 },
	arrowY = -128,
	arrowX = 92
}

local v2 = {
	sign = Color3.fromRGB(255, 228, 150),
	gold = Color3.fromRGB(255, 214, 96),
	row = Color3.fromRGB(40, 58, 108),
	dim = Color3.fromRGB(150, 164, 200),
	mine = Style.color.selected
}

local RaidRanks = {}
RaidRanks.__index = RaidRanks

local function bossBoards()
	local result = {}

	for _, boss in Raid.bosses do
		if not boss.locked then
			table.insert(result, Leaderboards.raidBoard(boss.id))
		end
	end

	return result
end

local function hasMe(p, myId: number): boolean -- 1 equivalent call inferred from this helper
	for _, v3 in p.members or {} do
		if v3.id == myId then
			return true
		end
	end

	return false
end

local function names(p, myId: number)
	local v3 = {}

	for _, v4 in p.members or {} do
		local display = v4.display or v4.name or "Survivor"

		if v4.id == myId then
			table.insert(v3, 1, display)
		else
			table.insert(v3, display)
		end
	end

	if #v3 > 0 then
		return (table.concat(v3, ", "))
	end

	return "Survivors"
end

local function textRoot(parent, unit: number)
	return Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = parent
	}, {
		Create("UIScale", {
			Scale = 1 / unit
		})
	})
end

function RaidRanks.new(data, actions)
	local raidRanks = data.raidRanks

	if not (raidRanks and Raid.on()) then
		return nil
	end

	local object = setmetatable({}, RaidRanks)
	object.actions = actions
	object.myId = Players.LocalPlayer.UserId
	object.boards = bossBoards()
	object.index = 1
	object.cycleTimer = 6
	object.seasonTimer = 0
	object.data = nil
	local pixel = data.pixel
	local slot = raidRanks.slot
	local v3 = nil
	local root, header, screen

	if slot and pixel then
		root = textRoot(slot.label.Parent, pixel.unit)
		local points = pixel:get("camp_RaidRanks").points or {}
		local function rect(p: string, p2) -- 2 equivalent calls inferred from this helper
			if not points[p] then
				return p2
			end

			local rect2, v4, v5, v6 = pixel:rect("camp_RaidRanks", points[p])
			return { rect2, v4, v5, v6 }
		end

		header = v.header
		header = rect("header", header) -- inferred equivalent call
		screen = v.screen
		screen = rect("screen", screen) -- inferred equivalent call

		if points.arrowL and points.arrowR then
			local v4, v5 = pixel:at("camp_RaidRanks", points.arrowL[1] + 0.5, points.arrowL[2] + 0.5)
			local v6, v7 = pixel:at("camp_RaidRanks", points.arrowR[1] + 0.5, points.arrowR[2] + 0.5)
			v3 = {
				{ v4, v5 },
				{ v6, v7 }
			}
		end
	else
		local v4 = raidRanks.prop.y + raidRanks.prop.h / 2

		if pixel then
			root = pixel:object(data.layers.Players, raidRanks.prop.x, v4, Shapes.depth(v4))
		else
			root = Shapes.group(data.layers.Players, raidRanks.prop.x, v4, Shapes.depth(v4))
		end

		header = v.header
		screen = v.screen
	end

	local v4 = v3 or {
		{ -v.arrowX, v.arrowY },
		{ v.arrowX, v.arrowY }
	}
	object.root = root
	object.team = RaidTeam.new(data)
	object:draw(header, screen, v4)
	object:setData(nil)
	return object
end

function RaidRanks:draw(list, list2, items)
	local root = self.root

	self.bossName = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset((list[1] + list[3]) / 2, (list[2] + list[4]) / 2 + 0.5),
		Size = UDim2.fromOffset(list[3] - list[1] - 4, list[4] - list[2]),
		FontFace = font.display,
		TextSize = math.max(11, (list[4] - list[2]) * 0.72),
		TextColor3 = v2.sign,
		Outline = 1.2,
		Fit = 7,
		ZIndex = 3,
		Parent = root
	})

	local v3 = list2[3] - list2[1]
	local v4 = list2[4] - list2[2]
	local scale = math.max(1, v3 / 84)
	local parent = Create("Frame", {
		Position = UDim2.fromOffset(list2[1], list2[2]),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = root
	}, { Create("UIScale", { Scale = scale }) })

	local v5 = v3 / scale
	local v6 = v4 / scale
	local v7 = v5 - 0
	local midpoint = (0 + v5) / 2
	local v8 = v6 - 3 - 14 - 1

	if self.team then
		self.team:setClearance(list2[2] + v8 + 14 + 3)
	end

	local v9 = v8 - 10 - 1
	local v10 = (v9 - 0 - 3 - 6) / 3
	self.rows = {}

	for i = 1, 3 do
		local v11 = Create("Frame", {
			Position = UDim2.fromOffset(3, 3 + (i - 1) * (v10 + 2)),
			Size = UDim2.fromOffset(v7 - 6, v10),
			BackgroundColor3 = v2.row,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = parent
		})

		local v12 = v10 * 0.52
		Kit.label({
			Position = UDim2.fromOffset(2, 0),
			Size = UDim2.fromOffset(10, v12),
			FontFace = font.display,
			Text = tostring(i),
			TextSize = 9,
			TextColor3 = v2.dim,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
			Parent = v11
		})

		local label = Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -2, 0, 0),
			Size = UDim2.new(1, -14, 0, v12),
			FontFace = font.display,
			TextSize = 10,
			TextColor3 = v2.sign,
			TextXAlignment = Enum.TextXAlignment.Right,
			Fit = 7,
			ZIndex = 4,
			Parent = v11
		})

		local label2 = Kit.label({
			AutoLocalize = false,
			Position = UDim2.fromOffset(2, v12 - 1),
			Size = UDim2.new(1, -4, 0, v10 - v12 + 1),
			FontFace = font.heavy,
			TextSize = 7.5,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 4,
			Parent = v11
		})

		self.rows[i] = { frame = v11, time = label, team = label2 }
	end

	self.status = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(midpoint, (0 + v9) / 2),
		Size = UDim2.fromOffset(v7 - 6, v9 - 0 - 6),
		FontFace = font.heavy,
		TextSize = 9,
		TextColor3 = v2.dim,
		TextWrapped = true,
		ZIndex = 4,
		Parent = parent
	})

	self.seasonLine = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(midpoint, v9),
		Size = UDim2.fromOffset(v7 - 6, 10),
		FontFace = font.display,
		TextSize = 8,
		TextColor3 = v2.dim,
		RichText = true,
		Fit = 6,
		ZIndex = 4,
		Parent = parent
	})

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(midpoint, v8),
		Size = UDim2.fromOffset(math.min(58, v7 - 6), 14),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = parent
	})

	self.buttonScale = Create("UIScale", { Parent = parent2 })

	if PixelUi.on() then
		local v11 = PixelUi.lip("ui_button_primary") * PixelUi.ART_SCALE
		PixelUi.image("ui_button_primary", {
			Size = UDim2.new(1, 0, 1, v11),
			ZIndex = 4,
			Parent = parent2
		})
	else
		parent2 = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Style.color.primary,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = parent2
		}, { Create("UIStroke", { Color = Shapes.OUTLINE, Thickness = 1.4 }) })
	end

	Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		Text = "VIEW ALL",
		TextSize = 9,
		TextColor3 = Color3.new(1, 1, 1),
		Outline = 1,
		Fit = 6,
		ZIndex = 5,
		Parent = parent2
	})

	self.keyBadge = Kit.keyBadge("E", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromOffset(midpoint - math.min(58, v7 - 6) / 2 - 2, v8 + 7),
		Size = UDim2.fromOffset(13, 13),
		TextSize = 9,
		Visible = false,
		ZIndex = 6,
		Parent = parent
	}, Enum.KeyCode.ButtonA)
	local function open()
		self.actions.open("Leaderboard", self:boardId())
	end

	if Kit.isTouch() then
		Create("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(midpoint, v8 + 7),
			Size = UDim2.fromOffset(110, 66),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Selectable = false,
			ZIndex = 6,
			Parent = parent
		}).Activated:Connect(open)
	else
		Create("TextButton", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromOffset((list2[1] + list2[3]) / 2, 0),
			Size = UDim2.fromOffset(v3 + 16, -list[2] + 4),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Selectable = false,
			ZIndex = 6,
			Parent = root
		}).Activated:Connect(open)
	end

	self.arrows = {}

	if #self.boards > 1 then
		for k, item in items do
			local v11 = k == 1 and -1 or 1
			local parent3 = Create("TextButton", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(item[1], item[2]),
				Size = UDim2.fromOffset(24, 24),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				Selectable = false,
				ZIndex = 6,
				Parent = root
			})

			local icon = Kit.icon("play", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(14, 14),
				ZIndex = 6,
				Parent = parent3
			})

			if v11 < 0 then
				Kit.flipIcon(icon)
			end

			parent3.Activated:Connect(function()
				self:step(v11)
			end)
			self.arrows[k] = parent3
		end
	end
end

function RaidRanks.setNear(p, flag: boolean)
	if p.keyBadge then
		p.keyBadge.Visible = flag and not Kit.isTouch()
	end
end

function RaidRanks:boardId()
	return self.boards[self.index] or Leaderboards.raidBoard(Raid.defaultBoss)
end

function RaidRanks:step(p: number)
	local count = #self.boards

	if count < 2 then
		return
	end

	self.index = (self.index - 1 + p) % count + 1
	self.cycleTimer = 6
	self:render()
end

function RaidRanks:setData(p)
	self.data = p
	self:render()
end

function RaidRanks:render()
	local boardId = self:boardId()
	local spec = Leaderboards.spec(boardId)
	self.bossName.Text = not spec and "RAID" or spec.sign
	local v3 = self.data and self.data.boards and self.data.boards[boardId]
	local v4

	if v3 == nil then
		v4 = false
	else
		v4 = v3.status == "ok"
	end

	local v5 = not v4 and {} or v3.list

	for k, row in self.rows do
		local v6 = v5[k]
		row.frame.Visible = v6 ~= nil

		if not v6 then
			continue
		end

		local me = hasMe(v6, self.myId) -- inferred equivalent call
		row.time.Text = Leaderboards.raidTime(v6.ms or v6.value)
		local time = row.time
		local textColor = if me then v2.mine else v2.sign
		time.TextColor3 = textColor
		row.team.Text = names(v6, self.myId)
		local team = row.team
		local textColor2

		if me then
			textColor2 = v2.mine
		else
			textColor2 = Color3.new(1, 1, 1)
		end

		team.TextColor3 = textColor2
	end

	local v6

	if not v3 then
		v6 = "Loading..."
	elseif not v4 then
		v6 = "Can't load right now"
	else
		v6 = if #v5 == 0 then "No team yet!\nBe the first." else nil
	end

	self.status.Text = v6 or ""
	self.status.Visible = v6 ~= nil

	if self.team then
		self.team:setEntry(v5[1], v3 and v3.status)
	end

	if self.actions and self.actions.teamSize then
		local members = v5[1] and v5[1].members
		self.actions.teamSize(not (members and #members > 0) and 4 or math.clamp(#members, 1, 4))
	end

	self:refreshSeason()
end

function RaidRanks:refreshSeason()
	local serverTimeNow = Workspace:GetServerTimeNow()
	local season = Leaderboards.seasonOf(serverTimeNow)
	local timeLeft = Leaderboards.timeLeft(Leaderboards.secondsLeft(season, serverTimeNow))
	local formatted = `<font color="#{v2.gold:ToHex()}">SEASON {season}</font>  ·  {timeLeft} left`
	local seasonLine = self.seasonLine

	if seasonLine.Text ~= formatted then
		seasonLine.Text = formatted
	end

	task.defer(function()
		while
			seasonLine.Parent
			and seasonLine.AbsoluteSize.X > 0
			and not seasonLine.TextFits
			and seasonLine.TextSize > 6
		do
			seasonLine.TextSize -= 1
		end
	end)
end

function RaidRanks:update(p: number, p2: number)
	self.seasonTimer -= p

	if self.seasonTimer <= 0 then
		self.seasonTimer = 30
		self:refreshSeason()
	end

	self.buttonScale.Scale = math.sin(p2 * 4.2) * 0.05 + 1

	if self.team then
		self.team:update(p, p2)
	end

	if #self.boards > 1 then
		self.cycleTimer -= p

		if self.cycleTimer <= 0 then
			self:step(1)
		end
	end
end

return RaidRanks