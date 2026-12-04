local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Costumes = require(ReplicatedStorage.Shared.Defs.Costumes)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local FirstWeek = require(ReplicatedStorage.Shared.Defs.FirstWeek)
local Season = require(ReplicatedStorage.Shared.Defs.Season)
local Net = require(ReplicatedStorage.Shared.Net)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Looks = require(ReplicatedStorage.Shared.Looks)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Look = require(script.Parent.Parent.Look)
local Haptics = require(script.Parent.Parent.Haptics)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local Style = require(script.Parent.Style)

local font = Style.font
local color = Style.color
local color2 = Color3.new(1, 1, 1)
local color3 = Color3.fromRGB(255, 210, 60)
local color4 = Color3.fromRGB(140, 146, 168)
local color5 = Color3.fromRGB(75, 227, 106)
local color6 = Color3.fromRGB(31, 35, 54)
local color7 = Color3.fromRGB(36, 48, 78)
local color8 = Color3.fromRGB(26, 29, 43)
local color9 = Color3.fromRGB(58, 46, 18)

local FirstWeekWindow = {}
FirstWeekWindow.__index = FirstWeekWindow

FirstWeekWindow.TITLE = "7-DAY QUEST"
function FirstWeekWindow.titleCase()
	return (string.gsub(string.lower(FirstWeekWindow.TITLE), "(%a)([%w']*)", function(value, p)
		return string.upper(value) .. p
	end))
end

local color10 = Color3.fromRGB(52, 58, 88)
local color11 = Color3.fromRGB(14, 12, 20)

local v = {
	runs = "trophy",
	wave = "trophy",
	squad = "party",
	gunUpgrade = "upgrade",
	skillUpgrade = "upgrade",
	otherClass = "classSurvivor",
	skills = "fire",
	dailyQuests = "missions",
	maps = "pin",
	outfit = "wardrobe",
	ult = "ult_Survivor",
	hardWave = "skull",
	raid = "krakenMedal"
}

local function statIcon(stat: string?, profile)
	if stat == "ult" and typeof(profile) == "table" and typeof(profile.class) == "string" then
		local formatted = `ult_{profile.class}`

		if Kit.hasIcon(formatted) then
			return formatted
		end
	end

	local v2 = v[stat or ""]
	return if v2 and Kit.hasIcon(v2) then v2 else "missions"
end

FirstWeekWindow.statIcon = statIcon

function FirstWeekWindow.lockOf(data)
	if typeof(data) ~= "table" or data.done or data.got then
		return nil
	end

	local lock = data.lock
	return if typeof(lock) == "string" and lock ~= "" then lock else nil
end

local vector2 = Vector2.new(880, 440)

local v2 = false

local v3 = nil

function FirstWeekWindow.useView(p)
	local v4 = typeof(p) == "table"
	v2 = v4 and p.crateSwap == true
	local v5

	if v4 and typeof(p.crateSeries) == "string" then
		v5 = p.crateSeries
	end

	v3 = v5
end

local function costumeIcon(costume: string?) -- 2 equivalent calls inferred from this helper
	local selected

	if typeof(costume) == "string" then
		selected = `item_{costume}`
	end

	if selected and Kit.hasIcon(selected) then
		return selected
	end

	return "mysteryHat"
end

local function costumeShort(costume: string?) -- 1 equivalent call inferred from this helper
	local v4

	if typeof(costume) == "string" then
		v4 = Costumes.itemOf(costume)
	end

	local name = v4 and v4.name

	if typeof(name) == "string" then
		return name:match("(%S+)%s*$") or name
	end

	return "Gift"
end

function FirstWeekWindow.rewardOf(p)
	local reward = p.reward or {}

	if reward.costume then
		local item = Costumes.itemOf(reward.costume)
		return costumeIcon(reward.costume), not (item and item.name) and "Exclusive item" or item.name, false -- inferred equivalent call
	else
		if reward.egg then
			return "egg_Camp", "Camp Egg", true
		end

		if reward.boosts then
			return "diamondBoost", reward.boosts == 1 and "Diamond Boost" or `{reward.boosts} Diamond Boosts`, false
		end

		if reward.revives then
			return "reviveTicket", reward.revives == 1 and "Revive Ticket" or `{reward.revives} Revive Tickets`, false
		end

		if not reward.crate then
			return "money", `+{withCommas(reward.money or 0)}`, false
		end

		if v2 then
			return "money", `+{withCommas(Season.crateSwapMoney * reward.crate + (reward.money or 0))}`, false
		end

		local v4 = v3 and Crates.series[v3]
		local v5 = (not v4 or typeof(v4.name) ~= "string") and "Season Crate" or v4.name

		local v6 = (not v4 or typeof(v4.icon) ~= "string" or not Kit.hasIcon(v4.icon)) and "crate" or v4.icon

		if reward.crate ~= 1 then
			v5 = `{reward.crate} {v5}s`
		end

		return v6, v5, false
	end
end

local function costumeHead(costume: string?, p: number, p2)
	if typeof(costume) ~= "string" or not (Looks.FACE_GEAR and Looks.FACE_GEAR[costume] and CharacterArt.pixel()) then
		return nil
	end

	local success, result = pcall(Look.get)
	local v4 = (not success or typeof(result) ~= "table") and {} or table.clone(result)
	v4.faceGear = costume
	v4.faceGearColor = nil

	v4.extra = nil
	v4.cape = nil
	v4.effect = nil
	v4.trail = nil
	v4.hat = nil
	local result2 = Create("Frame", {
		Size = UDim2.fromOffset(p, p),
		BackgroundTransparency = 1,
		ClipsDescendants = true
	})

	for k, v5 in p2 do
		if k ~= "ImageTransparency" then
			result2[k] = v5
		end
	end

	if pcall(CharacterArt.pixelCard, result2, v4, "head", Vector2.new(p, p), 1, (p2.ZIndex or 1) + 1) then
		return result2
	end

	result2:Destroy()
	return nil
end

function FirstWeekWindow.rewardIcon(p, p2: number, items)
	local reward = p.reward or {}
	local v4 = reward.costume and costumeHead(reward.costume, p2, items)

	if v4 then
		return v4
	end

	local reward2, _, v5 = FirstWeekWindow.rewardOf(p)

	if not v5 then
		items.Size = UDim2.fromOffset(p2, p2)
		return Kit.icon(reward2, items)
	end

	local result = Create("ImageLabel", {
		Size = UDim2.fromOffset(p2, p2),
		BackgroundTransparency = 1
	})

	for k, item in items do
		result[k] = item
	end

	if not PixelUi.art(result, reward2) then
		Kit.setIcon(result, "health")
	end

	return result
end

local v4 = {
	costume = 6,
	egg = 5,
	crate = 4,
	boosts = 3,
	revives = 2,
	money = 1
}
function FirstWeekWindow.mainGoal(items)
	local v5 = -1
	local v6 = nil

	for _, item in items do
		local maxValue = 0

		for k in item.reward or {} do
			maxValue = math.max(maxValue, v4[k] or 0)
		end

		if not (v5 < maxValue) then
			continue
		end

		v6 = item
		v5 = maxValue
	end

	return v6
end

function FirstWeekWindow.nextGoal(p)
	if typeof(p) ~= "table" or typeof(p.goals) ~= "table" then
		return nil
	end

	for _, goal in p.goals do
		if goal.open and goal.done and not goal.got then
			return goal
		end
	end

	for i = 1, 2 do
		for _, goal in p.goals do
			if goal.open and not goal.got and goal.day == p.day and (i == 2 or not FirstWeekWindow.lockOf(goal)) then
				return goal
			end
		end

		for _, goal in p.goals do
			if goal.open and not goal.got and (i == 2 or not FirstWeekWindow.lockOf(goal)) then
				return goal
			end
		end
	end

	return nil
end

function FirstWeekWindow.dayCount(p, p2: number?)
	local v5 = p2 or p.day
	local count = 0
	local count2 = 0

	for _, v6 in p.goals or {} do
		if v6.day ~= v5 then
			continue
		end

		count += 1

		if v6.got then
			count2 += 1
		end
	end

	return count2, count
end

function FirstWeekWindow.hasReward(p): boolean
	local firstWeek = p and p.firstWeek

	if typeof(firstWeek) ~= "table" then
		return false
	end

	for _, v5 in firstWeek.goals or {} do
		if v5.open and v5.done and not v5.got then
			return true
		end
	end

	return false
end

function FirstWeekWindow.timeText(p: number)
	local v5 = math.max(0, (math.floor(p)))
	local v6 = v5 // 3600
	local v7 = v5 % 3600 // 60

	if v6 > 0 then
		return `{v6}h {v7}m`
	end

	if v7 > 0 then
		return `{v7}m`
	end

	return "<1m"
end

function FirstWeekWindow.opensText(p: number)
	if p <= 0 then
		return "Opening..."
	end

	return `Opens in {FirstWeekWindow.timeText(p)}`
end

function FirstWeekWindow.new(parent, lobbyView)
	local self = setmetatable({}, FirstWeekWindow)
	self.lobbyView = lobbyView
	self.parent = parent
	self.profile = lobbyView.profile
	local useView = FirstWeekWindow.useView
	local v5

	if typeof(self.profile) == "table" then
		v5 = self.profile.firstWeek or nil
	end

	useView(v5)
	self.request = Net.get("Request")
	self.pending = {}
	self.clockAt = os.clock()
	return self
end

function FirstWeekWindow:view()
	local profile = self.profile
	return profile and profile.firstWeek
end

function FirstWeekWindow:leftNow(p)
	return (math.max(0, (p.left or 0) - (os.clock() - self.clockAt)))
end

local function goTo(lobbyView, stat: string?)
	if stat == "gunUpgrade" or stat == "skillUpgrade" then
		return function()
			lobbyView:openMenu("UpgradeShop", stat)
		end
	end

	if stat == "otherClass" then
		return function()
			lobbyView:openMenu("ClassShop")
		end
	elseif stat == "dailyQuests" then
		return function()
			lobbyView:openMenu("Quests", "Daily")
		end
	elseif stat == "raid" then
		return function()
			local openMenu = lobbyView:getOpenMenu()

			if openMenu then
				openMenu:close()
			end

			lobbyView:goToRaid()
		end
	end

	if stat == "wave" or stat == "hardWave" or stat == "skills" or stat == "squad" or stat == "ult" then
		return function()
			lobbyView:play()
		end
	end

	return nil
end

function FirstWeekWindow:goalRow(parent, data, p: number, p2: number, callback)
	local v5 = data.open and data.done and not data.got
	local text = FirstWeekWindow.lockOf(data)
	local v6 = {
		Name = data.id,
		Position = UDim2.fromOffset(0, p),
		Size = UDim2.fromOffset(p2, 92),
		BackgroundColor3 = 0,
		BorderSizePixel = 0,
		Parent = 0
	}
	local backgroundColor

	if data.got then
		backgroundColor = color8
	else
		backgroundColor = Color3.fromRGB(27, 32, 50)
	end

	v6.BackgroundColor3 = backgroundColor

	v6.Parent = parent
	local color12 = if v5 then color5 else color10
	local parent2 = Create("Frame", v6, { Create("UIStroke", {
			Color = color12,
			Thickness = v5 and 3 or 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	local v7 = FirstWeek.byId and FirstWeek.byId[data.id]
	Kit.icon(statIcon(v7 and v7.stat, self.profile), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 46, 0.5, 0),
		Size = UDim2.fromOffset(52, 52),
		ImageTransparency = (data.got or text) and 0.4 or 0,
		Parent = parent2
	})

	local label = Kit.label
	local v8 = {
		Position = UDim2.fromOffset(90, 8),
		Size = UDim2.new(1, -550, 0, 44),
		FontFace = font.bold,
		Text = data.text,
		TextSize = Kit.touchSize(28, 32),
		Fit = 18,
		TextColor3 = 0,
		TextXAlignment = 0,
		Parent = 0
	}

	local textColor = if data.got or text then color4 else color2
	v8.TextColor3 = textColor
	v8.TextXAlignment = Enum.TextXAlignment.Left
	v8.Parent = parent2
	label(v8)

	if text then
		Kit.icon("lock", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromOffset(90, 68),
			Size = UDim2.fromOffset(24, 24),
			Parent = parent2
		})

		Kit.label({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromOffset(122, 68),
			Size = UDim2.new(1, -582, 0, 32),
			FontFace = font.bold,
			Text = text,
			TextSize = Kit.touchSize(22, 26),
			Fit = 14,
			TextColor3 = Color3.fromRGB(255, 196, 92),
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = parent2
		})
	end

	local v9 = math.min(430, p2 - 90 - 460 - 100)
	local v10 = math.clamp((data.progress or 0) / math.max(1, data.goal or 1), 0, 1)
	local parent3 = Create("Frame", {
		Visible = text == nil,
		Position = UDim2.fromOffset(90, 58),
		Size = UDim2.fromOffset(v9, 20),
		BackgroundColor3 = Color3.fromRGB(13, 16, 28),
		BorderSizePixel = 0,
		Parent = parent2
	}, { Create("UIStroke", {
			Color = color11,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	if v10 > 0 then
		local v11 = {
			Size = UDim2.fromScale(v10, 1),
			BackgroundColor3 = 0,
			BorderSizePixel = 0,
			Parent = 0
		}
		local backgroundColor2 = if data.got then color4 else color5
		v11.BackgroundColor3 = backgroundColor2

		v11.Parent = parent3
		Create("Frame", v11)
	end

	Kit.label({
		Visible = text == nil,
		Position = UDim2.fromOffset(v9 + 90 + 14, 52),
		Size = UDim2.fromOffset(90, 32),
		FontFace = font.display,
		Text = `{math.min(data.progress or 0, data.goal or 1)} / {data.goal or 1}`,
		TextSize = Kit.touchSize(24, 28),
		Fit = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = 2,
		Parent = parent2
	})

	local v11 = p2 - 460
	local rewardIcon = FirstWeekWindow.rewardIcon(data, 40, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, v11 + 24, 0.5, 0),
		ImageTransparency = data.got and 0.4 or 0,
		Parent = parent2
	})

	local _, text2 = FirstWeekWindow.rewardOf(data)
	local label2 = Kit.label
	local v12 = {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, v11 + 52, 0.5, 0),
		Size = UDim2.fromOffset(192, 40),
		FontFace = font.display,
		Text = text2,
		TextSize = Kit.touchSize(26, 30),
		Fit = 14,
		TextColor3 = 0,
		TextXAlignment = 0,
		Outline = 2,
		Parent = 0
	}

	local textColor2 = if data.got then color4 else color5
	v12.TextColor3 = textColor2
	v12.TextXAlignment = Enum.TextXAlignment.Left

	v12.Parent = parent2
	label2(v12)

	if v5 then
		local button = Kit.button({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -16, 0.5, 0),
			Size = UDim2.fromOffset(196, 64),
			Kind = "primary",
			Text = "Claim",
			TextSize = 28,
			OnClick = function()
				if self:claim(data.id, rewardIcon) then
					callback()

					task.delay(4.1, function()
						if self.pending[data.id] and os.clock() - self.pending[data.id] >= 4 then
							callback()
						end
					end)
				end
			end,
			Parent = parent2
		})

		button.face.SelectionOrder = -2
		local v13

		if self.pending[data.id] == nil then
			v13 = false
		else
			v13 = os.clock() - self.pending[data.id] < 4
		end

		Kit.redDot(button.root, not v13)

		if v13 then
			button.setEnabled(false)
		end
	elseif data.got then
		Kit.icon("check", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -170, 0.5, 0),
			Size = UDim2.fromOffset(30, 30),
			Parent = parent2
		})

		Kit.label({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(1, -146, 0.5, 0),
			Size = UDim2.fromOffset(120, 40),
			FontFace = font.display,
			Text = "Done!",
			TextSize = 26,
			Fit = 16,
			TextColor3 = color5,
			TextXAlignment = Enum.TextXAlignment.Left,
			Outline = 2,
			Parent = parent2
		})
	else
		local v13 = data.open and not (data.done or text) and goTo(self.lobbyView, v7 and v7.stat)

		if v13 then
			Kit.button({
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -16, 0.5, 0),
				Size = UDim2.fromOffset(150, 60),
				Kind = "primary",
				Text = "Go",
				TextSize = 28,
				OnClick = function()
					Sounds.play("UIOpen", 0.6)
					v13()
				end,
				Parent = parent2
			})
		end
	end
end

function FirstWeekWindow:drawColumns(parent, p: number, _: number, callback, p2)
	for _, child in parent:GetChildren() do
		child:Destroy()
	end

	if p2 == nil then
		p2 = self:view()
	end

	if typeof(p2) ~= "table" then
		return nil
	end

	FirstWeekWindow.useView(p2)
	local v5 = {}

	for _, v6 in p2.goals or {} do
		v5[v6.day] = v5[v6.day] or {}
		table.insert(v5[v6.day], v6)
	end

	self.selected = self.selected or setmetatable({}, { __mode = "k" })
	local v6 = self.selected[parent]

	if not (v6 and v6 <= p2.day) then
		local goal = FirstWeekWindow.nextGoal(p2)

		if goal and goal.done and not goal.got then
			v6 = goal.day
		else
			v6 = p2.day
		end
	end

	self.selected[parent] = v6
	local count = 0
	local v7 = "an exclusive item"

	for i = 1, 7 do
		local dayCount, v8 = FirstWeekWindow.dayCount(p2, i)

		if v8 > 0 and v8 <= dayCount then
			count += 1
		end

		for _, v9 in v5[i] or {} do
			if not (v9.reward and v9.reward.costume) then
				continue
			end

			local _, v10 = FirstWeekWindow.rewardOf(v9)
			v7 = `the {v10}`
		end
	end

	Kit.label({
		Size = UDim2.new(1, 0, 0, 30),
		FontFace = font.bold,
		Text = `2 goals a day. Reach Day 7 for {v7}!`,
		TextSize = Kit.touchSize(24, 28),
		Fit = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent
	})

	local v8 = math.floor((p - 96) / 7.4)
	local v9 = p - 96 - v8 * 6
	local total = 0
	local v10 = nil

	for i = 1, 7 do
		local v11 = if i == 7 then v9 else v8
		local v12 = v5[i] or {}
		local v13 = i == p2.day
		local v14 = p2.day < i
		local dayCount, v15 = FirstWeekWindow.dayCount(p2, i)
		local flag = false

		for _, v16 in v12 do
			if not v16.open or not v16.done or v16.got then
				continue
			end

			flag = true
		end

		local v16

		if i == v6 then
			v16 = not v13
		else
			v16 = false
		end

		local v17 = {
			Name = `Day{i}`,
			Position = UDim2.fromOffset(total, 34),
			Size = UDim2.fromOffset(v11, 118),
			BackgroundColor3 = 0,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			Active = 0,
			Selectable = 0,
			Parent = 0
		}
		local backgroundColor

		if v13 then
			backgroundColor = color7
		elseif i == 7 then
			backgroundColor = color9
		else
			backgroundColor = if i < p2.day then color8 else color6
		end

		v17.BackgroundColor3 = backgroundColor

		v17.Active = not v14
		v17.Selectable = not v14
		v17.Parent = parent
		local color12

		if v13 then
			color12 = color3
		elseif v16 then
			color12 = color2
		elseif i == 7 then
			color12 = Color3.fromRGB(138, 106, 36)
		else
			color12 = color10
		end

		local parent2 = Create("TextButton", v17, { Create("UIStroke", {
				Color = color12,
				Thickness = (v13 or v16) and 4 or 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}) })

		if not v14 then
			parent2.Activated:Connect(function()
				if self.selected[parent] ~= i then
					Sounds.play("UIClick")
					self.selected[parent] = i
					callback()
				end
			end)
		end

		local label = Kit.label
		local v18 = {
			Position = UDim2.fromOffset(0, 6),
			Size = UDim2.new(1, 0, 0, 30),
			FontFace = font.display,
			Text = `DAY {i}`,
			TextSize = Kit.touchSize(22, 26),
			TextColor3 = 0,
			Outline = 2,
			Parent = 0
		}
		local textColor

		if v13 then
			textColor = color3
		else
			textColor = if i < p2.day then color4 else color2
		end

		v18.TextColor3 = textColor

		v18.Parent = parent2
		label(v18)

		local mainGoal = FirstWeekWindow.mainGoal(v12)

		if mainGoal then
			local v19 = FirstWeekWindow.rewardOf(mainGoal) ~= "money"

			local v20 = i == 7 and 70 or v19 and 58 or 46
			FirstWeekWindow.rewardIcon(mainGoal, v20, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, i == 7 and -14 or 0, 0, 74),
				ImageTransparency = (v14 or v15 <= dayCount) and 0.45 or 0,
				Parent = parent2
			})

			if i == 7 then
				for _, v21 in v12 do
					if v21 ~= mainGoal and FirstWeekWindow.rewardOf(v21) ~= "money" then
						FirstWeekWindow.rewardIcon(v21, 34, {
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 38, 0, 88),
							ImageTransparency = v14 and 0.45 or 0,
							Parent = parent2
						})
					end
				end
			end
		end

		local udim = UDim2.new(1, -20, 1, -20)

		if flag then
			Kit.redDot(parent2, true)
		elseif v14 then
			Kit.icon("lock", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = udim,
				Size = UDim2.fromOffset(24, 24),
				Parent = parent2
			})
		elseif v15 > 0 and v15 <= dayCount then
			Kit.icon("check", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = udim,
				Size = UDim2.fromOffset(26, 26),
				Parent = parent2
			})
		end

		if i == p2.day + 1 then
			v10 = Kit.label({
				Position = UDim2.fromOffset(total - 20, 158),
				Size = UDim2.fromOffset(v11 + 40, 26),
				FontFace = font.bold,
				Text = FirstWeekWindow.opensText(self:leftNow(p2)),
				TextSize = Kit.touchSize(20, 26),
				Fit = 14,
				TextColor3 = Color3.fromRGB(200, 204, 218),
				Parent = parent
			})
		end

		total += v11 + 16
	end

	local label = Kit.label
	local v11 = {
		Position = UDim2.fromOffset(0, 188),
		Size = UDim2.new(0.6, 0, 0, 32),
		FontFace = font.display,
		Text = 0,
		TextSize = 0,
		Fit = 16,
		TextColor3 = 0,
		TextXAlignment = 0,
		Outline = 2,
		Parent = 0
	}
	local text

	if v6 == p2.day then
		text = `TODAY · DAY {v6}`
	else
		text = `DAY {v6}`
	end

	v11.Text = text
	v11.TextSize = Kit.touchSize(26, 30)

	v11.TextColor3 = color3
	v11.TextXAlignment = Enum.TextXAlignment.Left

	v11.Parent = parent
	label(v11)
	local count2 = 0

	for _, v12 in p2.goals or {} do
		if not v12.open or not v12.done or v12.got then
			continue
		end

		count2 += 1
	end

	if count2 >= 2 then
		local v12

		if self.pending.all == nil then
			v12 = false
		else
			v12 = os.clock() - self.pending.all < 4
		end

		local v13 = nil
		v13 = Kit.button({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 184),
			Size = UDim2.fromOffset(250, 40),
			Kind = "primary",
			Text = `Claim All ({count2})`,
			TextSize = Kit.touchSize(24, 28),
			OnClick = function()
				if self:claim("all", v13.root) then
					callback()
					task.delay(4.1, function()
						if self.pending.all and os.clock() - self.pending.all >= 4 then
							callback()
						end
					end)
				end
			end,
			Parent = parent
		})

		v13.face.SelectionOrder = -3
		Kit.redDot(v13.root, not v12)

		if v12 then
			v13.setEnabled(false)
		end
	end

	local total2 = 226

	for _, v12 in v5[v6] or {} do
		self:goalRow(parent, v12, total2, p, callback)
		total2 += 104
	end

	return v10
end

function FirstWeekWindow:tickOpens(p)
	local view = self:view()

	if p and view then
		local opensText = FirstWeekWindow.opensText(self:leftNow(view))

		if p.Text ~= opensText then
			p.Text = opensText
		end
	end
end

function FirstWeekWindow:claim(flyGoal: string, p): boolean
	if self.pending[flyGoal] and os.clock() - self.pending[flyGoal] < 4 then
		return false
	end

	self.pending[flyGoal] = os.clock()
	local flyFrom

	if p then
		flyFrom = p.AbsolutePosition + p.AbsoluteSize / 2
	end

	self.flyFrom = flyFrom
	self.flyGoal = flyGoal
	self.request:FireServer("FirstWeekClaim", flyGoal)
	return true
end

function FirstWeekWindow:claimFrom(flyGoal: string, flyFrom: Vector2?)
	self.pending[flyGoal] = os.clock()
	self.flyFrom = flyFrom
	self.flyGoal = flyGoal
	self.request:FireServer("FirstWeekClaim", flyGoal)
end

function FirstWeekWindow:fly(p, vector2_2: Vector2)
	local quests = self.lobbyView.menus.Quests
	local v5

	if quests and quests:isOpen() and quests.shop.money then
		v5 = quests.shop.money.root
	else
		local root = self.lobbyView.hud and self.lobbyView.hud.root
		v5 = root and root:FindFirstChild("Money", true)
	end

	local parent = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 200,
		Parent = self.parent
	})

	local rewardIcon = FirstWeekWindow.rewardIcon(p, 56, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
		ZIndex = 201,
		Parent = parent
	})

	local create = Create("UIScale", { Scale = 0.6, Parent = rewardIcon })
	Kit.tween(create, 0.22, { Scale = 1.6 }, Enum.EasingStyle.Back)
	local v6

	if v5 and v5.AbsoluteSize.X > 0 then
		v6 = v5.AbsolutePosition + v5.AbsoluteSize / 2
	else
		v6 = vector2_2 + Vector2.new(0, -140)
	end

	task.delay(0.32, function()
		if not parent.Parent then
			return
		end

		local tween = TweenService:Create(
			rewardIcon,
			TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = UDim2.fromOffset(v6.X, v6.Y) }
		)

		Kit.tween(create, 0.55, { Scale = 0.5 })
		tween.Completed:Connect(function()
			parent:Destroy()
			Sounds.play("Buy", 0.7, 1.15)
		end)
		tween:Play()
	end)
end

function FirstWeekWindow:onClaimed(data)
	if typeof(data) ~= "table" then
		return
	end

	Sounds.play("RewardPop")
	Haptics.play("notify", 0.6)

	if typeof(data.text) == "string" and data.text ~= "" and self.lobbyView.toast then
		self.lobbyView.toast:show(data.text, color.clear)
	end

	local v5 = self.flyGoal

	if v5 == "all" and typeof(data.ids) == "table" then
		v5 = data.ids[1]
	end

	local v6 = nil

	for _, v7 in (self:view() or {}).goals or {} do
		if v7.id == v5 then
			v6 = v7
		end
	end

	if self.flyFrom and v6 then
		self:fly(v6, self.flyFrom)
	end

	self.flyFrom = nil
	self.flyGoal = nil

	if data.costume then
		self:showCard("Done", data)
	elseif data.eggs and data.egg then
		self:showCard("Egg", data)
	end
end

function FirstWeekWindow:showCard(p: string, p2, callback)
	if self.card then
		self.card.close()
	end

	local v5 = self:view() or {}
	local overlay = Kit.overlay({ Name = "FirstWeekCard", ZIndex = 80, Parent = self.parent })
	local panel = Kit.panel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(vector2.X, vector2.Y),
		BackgroundTransparency = 0,
		Active = true,
		ZIndex = 81,
		Parent = overlay
	})

	local create = Create("UIScale", { Parent = panel })
	local v6 = {}
	Kit.fit(create, self.parent, vector2, 16, 1.2, v6)
	local flag = false
	local v7 = nil
	local function close()
		if flag then
			return
		end

		flag = true

		if v7 then
			v7()
		end

		for _, connection in v6 do
			if typeof(connection) == "RBXScriptConnection" then
				connection:Disconnect()
			end
		end

		overlay:Destroy()

		if self.card and self.card.overlay == overlay then
			self.card = nil
		end

		if callback then
			callback()
		end
	end
	self.card = { overlay = overlay, close = close }
	local function title(text: string, color12: Color3?)
		Kit.label({
			Position = UDim2.fromOffset(0, 22),
			Size = UDim2.new(1, 0, 0, 56),
			FontFace = font.display,
			Text = text,
			TextSize = 46,
			Fit = 28,
			TextColor3 = color12 or color3,
			Outline = 3,
			ZIndex = 82,
			Parent = panel
		})
	end
	local function line(text: string, p3: number)
		Kit.label({
			Position = UDim2.fromOffset(30, p3),
			Size = UDim2.new(1, -60, 0, 36),
			FontFace = font.bold,
			Text = text,
			TextSize = 26,
			Fit = 16,
			ZIndex = 82,
			Parent = panel
		})
	end
	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -22),
		Size = UDim2.fromOffset(0, 64),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 82,
		Parent = panel
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 16),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local function button(text: string, kind: string, layoutOrder: number, fn)
		local button2 = Kit.button({
			Size = UDim2.fromOffset(260, 64),
			Kind = kind,
			Text = text,
			TextSize = 30,
			LayoutOrder = layoutOrder,
			OnClick = function()
				close()
				fn()
			end,
			Parent = parent
		})

		button2.face.SelectionOrder = layoutOrder == 1 and -5 or 0
		return button2
	end

	local function strip(p3: number)
		local v8 = (vector2.X - 788) / 2
		local v9 = {}

		for _, v10 in v5.goals or {} do
			v9[v10.day] = v9[v10.day] or {}
			table.insert(v9[v10.day], v10)
		end

		for i = 1, 7 do
			local mainGoal = FirstWeekWindow.mainGoal(v9[i] or {})
			local v10 = i == (v5.day or 1)
			local v11 = {
				Position = UDim2.fromOffset(v8 + (i - 1) * 114, p3),
				Size = UDim2.fromOffset(104, 170),
				BackgroundColor3 = 0,
				BorderSizePixel = 0,
				ZIndex = 82,
				Parent = 0
			}
			local backgroundColor

			if i == 7 then
				backgroundColor = color9
			else
				backgroundColor = if v10 then color7 else color6
			end

			v11.BackgroundColor3 = backgroundColor

			v11.Parent = panel
			local color12

			if i == 7 or v10 then
				color12 = color3
			else
				color12 = Color3.fromRGB(58, 64, 96)
			end

			local parent2 = Create("Frame", v11, { Create("UIStroke", {
					Color = color12,
					Thickness = (i == 7 or v10) and 4 or 2,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				}) })

			for _, v12 in v9[i] or {} do
				if v12.open and v12.done and not v12.got then
					Kit.redDot(parent2, true)
					break
				end
			end

			local label = Kit.label
			local v12 = {
				Position = UDim2.fromOffset(0, 6),
				Size = UDim2.new(1, 0, 0, 26),
				FontFace = font.display,
				Text = `DAY {i}`,
				TextSize = 20,
				TextColor3 = 0,
				Outline = 2,
				ZIndex = 83,
				Parent = 0
			}
			local textColor = if v10 then color3 else color2
			v12.TextColor3 = textColor

			v12.Parent = parent2
			label(v12)

			if not mainGoal then
				continue
			end

			local v13 = nil

			if i == 7 then
				for _, v14 in v9[7] or {} do
					if v14 ~= mainGoal and FirstWeekWindow.rewardOf(v14) ~= "money" then
						v13 = v14
					end
				end
			end

			FirstWeekWindow.rewardIcon(mainGoal, 56, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, v13 and -14 or 0, 0, 82),
				ZIndex = 83,
				Parent = parent2
			})

			if v13 then
				FirstWeekWindow.rewardIcon(v13, 34, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 28, 0, 96),
					ZIndex = 84,
					Parent = parent2
				})
			end

			local _, text = FirstWeekWindow.rewardOf(mainGoal)

			if i == 7 then
				local reward = v13 and v13.reward or {}
				local v14

				if v13 then
					if reward.crate and not v2 then
						v14 = "Crate"
					elseif reward.egg then
						v14 = "Egg"
					elseif reward.boosts then
						v14 = "Boost"
					elseif reward.revives then
						v14 = "Tickets"
					else
						v14 = nil
					end
				end

				local costume = mainGoal.reward and mainGoal.reward.costume
				text = costumeShort(costume) -- inferred equivalent call

				if v14 then
					text = `{text} + {v14}`
				end
			end

			local label2 = Kit.label
			local v14 = {
				Position = UDim2.fromOffset(4, 128),
				Size = UDim2.new(1, -8, 0, 34),
				FontFace = font.heavy,
				Text = text,
				TextSize = Kit.touchSize(16, 20),
				Fit = 11,
				TextWrapped = true,
				TextColor3 = 0,
				ZIndex = 83,
				Parent = 0
			}

			local textColor2 = if i == 7 then color3 else color2
			v14.TextColor3 = textColor2

			v14.Parent = parent2
			label2(v14)
		end
	end

	if p == "Start" then
		title(`YOUR {FirstWeekWindow.TITLE}`)
		strip(96)
		local v8 = "an exclusive item"

		for _, v9 in v5.goals or {} do
			if not (v9.reward and v9.reward.costume) then
				continue
			end

			local _, v10 = FirstWeekWindow.rewardOf(v9)
			v8 = `the {v10}`
		end

		local day = v5.day or 1
		local count = 0

		for _, v9 in v5.goals or {} do
			if not v9.open or not v9.done or v9.got then
				continue
			end

			count += 1
		end

		local v9

		if day <= 1 then
			v9 = `2 goals a day. Reach Day 7 for {v8}!`
		elseif count > 0 then
			v9 = `{day} days are open! {count} {count == 1 and "reward is" or "rewards are"} ready to claim.`
		else
			v9 = `{day} days are open! Finish Day 7 for {v8}!`
		end

		line(v9, 284)

		button("Let's go!", "primary", 1, function()
			self:open()
		end)
	elseif p == "Day" then
		local v8 = p2 or v5.day or 1
		title(v5.back and "WELCOME BACK!" or `DAY {v8} IS OPEN!`)
		line(not v5.back and "Today's goals:" or `Day {v8} is open. Here are today's goals:`, 92)
		local count = 0

		for _, v9 in v5.goals or {} do
			if v9.day ~= v8 then
				continue
			end

			local v10 = count * 92 + 140
			local inset = Kit.inset({
				Position = UDim2.fromOffset(60, v10),
				Size = UDim2.fromOffset(vector2.X - 120, 80),
				ZIndex = 82,
				Parent = panel
			})

			FirstWeekWindow.rewardIcon(v9, 52, {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 14, 0.5, 0),
				ZIndex = 83,
				Parent = inset
			})

			Kit.label({
				Position = UDim2.fromOffset(84, 8),
				Size = UDim2.new(1, -100, 0, 34),
				FontFace = font.bold,
				Text = v9.text,
				TextSize = 26,
				Fit = 16,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 83,
				Parent = inset
			})

			local _, text = FirstWeekWindow.rewardOf(v9)
			Kit.label({
				Position = UDim2.fromOffset(84, 42),
				Size = UDim2.new(1, -100, 0, 28),
				FontFace = font.heavy,
				Text = text,
				TextSize = 22,
				Fit = 14,
				TextColor3 = color5,
				TextXAlignment = Enum.TextXAlignment.Left,
				Outline = 1.5,
				ZIndex = 83,
				Parent = inset
			})

			count += 1
		end

		button("Let's go!", "primary", 1, function()
			self:open()
		end)
	elseif p == "Done" then
		local item = Costumes.itemOf(typeof(p2) == "table" and p2.costume or v5.costume)
		title(`{FirstWeekWindow.TITLE} COMPLETE!`)
		local costume = typeof(p2) == "table" and p2.costume or v5.costume
		local v8 = {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 96),
			ZIndex = 82,
			Parent = panel
		}

		if not costumeHead(costume, 150, v8) then
			v8.Size = UDim2.fromOffset(150, 150)
			Kit.icon(costumeIcon(costume), v8) -- inferred equivalent call
		end

		line(`You earned the {not (item and item.name) and "exclusive outfit" or item.name}!`, 260)
		button("Wear it", "primary", 1, function()
			self.lobbyView:openMenu("Wardrobe")
		end)
		button("Later", "secondary", 2, function() end)
		Sounds.play("LevelUp", 0.9)
	elseif p == "Egg" then
		title("CAMP EGG!")
		local create2 = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 96),
			Size = UDim2.fromOffset(150, 150),
			BackgroundTransparency = 1,
			ZIndex = 82,
			Parent = panel
		})

		if not PixelUi.art(create2, "egg_Camp") then
			Kit.setIcon(create2, "health")
		end

		line("Your first pet egg! Hatch it to meet your pet.", 260)
		button("Hatch it!", "primary", 1, function()
			if self.lobbyView.menus.Eggs then
				self.lobbyView:openMenu("Eggs", "Camp")
			end
		end)
		button("Later", "secondary", 2, function() end)
	end

	v7 = Gamepad.register(panel, { priority = 20, back = close })
	Kit.popIn(create)
	Sounds.play("UIOpen", 0.8)
end

function FirstWeekWindow:setProfile(profile)
	self.profile = profile
	local useView = FirstWeekWindow.useView
	local v5

	if profile ~= nil then
		v5 = profile.firstWeek or nil
	end

	useView(v5)
	self.clockAt = os.clock()
	table.clear(self.pending)
end

function FirstWeekWindow:open()
	self.lobbyView:openMenu("Quests", "Week")
end

function FirstWeekWindow.close(_) end

function FirstWeekWindow:isOpen(): boolean
	return false
end

return FirstWeekWindow