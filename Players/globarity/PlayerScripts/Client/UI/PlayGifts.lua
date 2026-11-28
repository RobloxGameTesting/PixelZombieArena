local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Achievements = require(ReplicatedStorage.Shared.Defs.Achievements)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Daily = require(ReplicatedStorage.Shared.Defs.Daily)
local Difficulty = require(ReplicatedStorage.Shared.Defs.Difficulty)
local Net = require(ReplicatedStorage.Shared.Net)
local Season = require(ReplicatedStorage.Shared.Defs.Season)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local Style = require(script.Parent.Style)
local Gamepad = require(script.Parent.Parent.Gamepad)
local InputMode = require(script.Parent.Parent.InputMode)
local Sounds = require(script.Parent.Parent.Sounds)
local PetArt = require(script.Parent.PetArt)
local Pets = require(ReplicatedStorage.Shared.Defs.Pets)

local color = Style.color
local font = Style.font
local color2 = Color3.fromRGB(255, 208, 84)

local unlockWave = Difficulty.list.Hard.unlockWave

local vector2 = Vector2.new(124, 192)

local v = math.max(6, #Daily.playGifts)
local v2 = vector2.X * v + (v - 1) * 8 + 28
local v3 = 84 + vector2.Y + 64

local PlayGifts = {}
PlayGifts.TAB_SIZE = Vector2.new(v2, v3)

local playGifts = Daily.playGifts
local v4 = nil
local v5 = nil
local v6 = false
local v7 = {}

local v8 = nil
local parent = nil
local parent2 = nil
local v9 = {}
local v10 = nil
local v11 = nil
local v12 = nil
local v13 = false
local v14 = nil
local v15 = 0
local v16 = nil
local v17 = -1e999
local v18 = {}

local function mmss(p: number) -- 1 equivalent call inferred from this helper
	local v19 = math.max(0, (math.ceil(p)))
	return string.format("%d:%02d", v19 // 60, v19 % 60)
end

local function seconds() -- 3 equivalent calls inferred from this helper
	if v4 then
		return v4.seconds + (not v4.active and 0 or os.clock() - v4.at)
	end

	return 0
end

local function got(k: number) -- 3 equivalent calls inferred from this helper
	return v4 ~= nil and bit32.btest(v4.got, (bit32.lshift(1, k - 1)))
end

local function filled(k: number): boolean -- 3 equivalent calls inferred from this helper
	return seconds() >= playGifts[k].minutes * 60 -- inferred equivalent call
end

local function readyList()
	local result = {}

	if not (v4 and playGifts) then
		return result
	end

	for k in playGifts do
		if not filled(k) or got(k) then -- inferred equivalent call
			continue
		end

		table.insert(result, k)
	end

	return result
end

local function fillingIndex()
	if not playGifts then
		return nil
	end

	for k in playGifts do
		if not filled(k) and not got(k) then -- inferred equivalent call
			return k
		end
	end

	return nil
end

local function crateSeries(series: string?) -- 2 equivalent calls inferred from this helper
	return series and Crates.series[series] or Crates.currentSeries(workspace:GetServerTimeNow())
end

local freeCrateSwapMoney = Season.freeCrateSwapMoney or Season.crateSwapMoney

local function actual(data)
	local star = data.eggs and data.eggs.Star or 0
	local v19

	if star > 0 then
		v19 = Pets.starEggKey(workspace:GetServerTimeNow()) == nil
	else
		v19 = false
	end

	if not (v4 and v4.swapCrates and (data.crates or 0) > 0 or v19) then
		return data
	end

	local v20 = not (v4 and v4.swapCrates) and 0 or freeCrateSwapMoney * (data.crates or 0)

	local result = {
		money = (data.money or 0) + v20 + (not v19 and 0 or Season.crateSwapMoney * star)
	}

	if not (v4 and v4.swapCrates) and (data.crates or 0) > 0 then
		result.crates = data.crates
		result.series = data.series
	end

	if not data.eggs then
		return result
	end

	for k, egg in data.eggs do
		if not (k ~= "Star" or not v19) then
			continue
		end

		result.eggs = result.eggs or {}
		result.eggs[k] = egg
	end

	return result
end

local function eggKeyOf(p: string?) -- 1 equivalent call inferred from this helper
	if p == "Star" then
		return Pets.starEggKey(workspace:GetServerTimeNow())
	end

	return p
end

local function eggCount(p)
	local total = 0
	local v19 = nil

	for k, v20 in p.eggs or {} do
		if not (typeof(v20) == "number" and v20 > 0) then
			continue
		end

		total += v20
		v19 = v19 or k
	end

	return total, v19
end

local function eggName(p: string?, p2: number) -- 2 equivalent calls inferred from this helper
	local egg = Pets.eggOf(eggKeyOf(p))
	local v19

	if p == "Camp" or p == nil then
		v19 = "Camp Egg"
	elseif p == "Star" then
		v19 = "Star Egg"
	else
		v19 = if not (egg and egg.name) then "Egg" else egg.name
	end

	if p2 == 1 then
		return v19
	end

	return `{p2} {v19}s`
end

local function setRewardIcon(icon, p) -- 2 equivalent calls inferred from this helper
	local v19, v20 = eggCount(p)

	if v19 > 0 then
		local paintEgg = PetArt.paintEgg
		v20 = eggKeyOf(v20) -- inferred equivalent call
		paintEgg(icon, v20 or "Camp", false)
	end
end

local function rewardIcon(data) -- 2 equivalent calls inferred from this helper
	if eggCount(data) > 0 then
		return "playGift"
	end

	if data.crates then
		local v19 = crateSeries(data.series) -- inferred equivalent call
		return if v19 then v19.icon else "crate"
	end

	if data.money then
		return "money"
	end

	return if data.boosts then "diamondBoost" else "reviveTicket"
end

local function crateName(data) -- 2 equivalent calls inferred from this helper
	local v19 = crateSeries(data.series) -- inferred equivalent call
	local selected = not v19 and "Crate" or v19.name

	if data.crates == 1 then
		return selected
	end

	return `{data.crates} {selected}s`
end

local function shortText(data)
	local v19, v20 = eggCount(data)

	if v19 > 0 then
		return eggName(v20, v19) -- inferred equivalent call
	elseif data.crates then
		return crateName(data) -- inferred equivalent call
	elseif data.money and (data.boosts or data.revives) then
		local boosts = data.boosts or data.revives or 1
		local v21 = data.boosts and "Boost" or "Ticket"

		if boosts > 1 then
			return `{withCommas(data.money)} + {boosts} {v21}s`
		end

		return `{withCommas(data.money)} + {v21}`
	else
		if data.money then
			return `{withCommas(data.money)} Money`
		end

		if data.boosts then
			if data.boosts == 1 then
				return "1 Boost"
			end

			return `{data.boosts} Boosts`
		elseif data.revives == 1 then
			return "Revive Ticket"
		else
			return `{data.revives} Tickets`
		end
	end
end

local function plusText(data)
	local v19 = {}

	if (data.money or 0) > 0 then
		table.insert(v19, `+{withCommas(data.money)} Money`)
	end

	if (data.boosts or 0) > 0 then
		table.insert(v19, data.boosts == 1 and "+1 Diamond Boost" or `+{data.boosts} Diamond Boosts`)
	end

	if (data.revives or 0) > 0 then
		table.insert(v19, data.revives == 1 and "+1 Revive Ticket" or `+{data.revives} Revive Tickets`)
	end

	if (data.crates or 0) > 0 then
		local v20 = data.crates == 1 and "1 " or ""
		table.insert(v19, `+{v20}{crateName(data)}`) -- inferred equivalent call
	end

	local v20, v21 = eggCount(data)

	if v20 > 0 then
		local v22 = v20 == 1 and "1 " or ""
		table.insert(v19, `+{v22}{eggName(v21, v20)}`) -- inferred equivalent call
	end

	return table.concat(v19, " · ")
end

local function untilReset() -- 1 equivalent call inferred from this helper
	local v19 = math.max(0, 86400 - workspace:GetServerTimeNow() % 86400)
	local v20 = v19 // 3600
	local v21 = v19 % 3600 // 60

	if v20 > 0 then
		return `{v20}h {v21}m`
	end

	return `{v21}m`
end

local function changed() -- 5 equivalent calls inferred from this helper
	for _, callback in v7 do
		task.spawn(callback)
	end
end

local function refreshButton() -- 5 equivalent calls inferred from this helper
	local count = #readyList()

	if count ~= v15 then
		v15 = count
		changed() -- inferred equivalent call
	end
end

local function toRoot(vector2_2: Vector2) -- 1 equivalent call inferred from this helper
	local guiInset = GuiService:GetGuiInset()
	local scale = parent.UIScale.Scale
	return UDim2.fromOffset((vector2_2.X + guiInset.X) / scale, (vector2_2.Y + guiInset.Y) / scale)
end

local function belowButton() -- 1 equivalent call inferred from this helper
	local absoluteSize = v8.AbsoluteSize
	return Vector2.new(absoluteSize.X / 2, 84)
end

local function notify(text: string)
	if not v16 then
		return
	end

	v16.Text = text
	v16.Position = toRoot(belowButton()) -- inferred equivalent call
	v16.TextTransparency = 0
	v16.Visible = true
	local uiStroke = v16:FindFirstChildOfClass("UIStroke")

	if uiStroke then
		uiStroke.Transparency = 0.25
	end

	v16:SetAttribute("Token", (tostring({})))
	local token = v16:GetAttribute("Token")
	task.delay(2.6, function()
		if v16:GetAttribute("Token") ~= token then
			return
		end

		Kit.tween(v16, 0.4, { TextTransparency = 1 })

		if uiStroke then
			Kit.tween(uiStroke, 0.4, { Transparency = 1 })
		end
	end)
end

local function claim(p) -- 1 equivalent call inferred from this helper
	local now = os.clock()

	if now - v17 < 0.5 then
		return
	end

	v17 = now
	Net.get("Request"):FireServer("PlayGiftClaim", p)
end

local function buildTile(parent3, k: number)
	local playGift = playGifts[k]
	local inset = Kit.inset({
		LayoutOrder = k,
		Size = UDim2.fromOffset(vector2.X, vector2.Y),
		Parent = parent3
	})
	local tile = { root = inset }

	tile.edge = PixelUi.image("ui_card_edge", {
		Size = UDim2.fromScale(1, 1),
		ImageColor3 = color.guide,
		ZIndex = 0,
		Visible = false,
		Parent = inset
	})

	tile.minutes = Kit.label({
		Position = UDim2.fromOffset(0, 6),
		Size = UDim2.new(1, 0, 0, 24),
		FontFace = font.heavy,
		Text = `{playGift.minutes} MIN`,
		TextSize = 21,
		Parent = inset
	})

	tile.icon = Kit.icon(rewardIcon(playGift), { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 32),
		Size = UDim2.fromOffset(56, 56),
		Parent = inset
	})

	setRewardIcon(tile.icon, playGift) -- inferred equivalent call
	tile.amount = Kit.label({
		Position = UDim2.fromOffset(4, 88),
		Size = UDim2.new(1, -8, 0, 46),
		FontFace = font.bold,
		Text = shortText(playGift),
		TextSize = 21,
		TextWrapped = true,
		LineHeight = 0.95,
		Fit = 17,
		Parent = inset
	})

	tile.check = Kit.icon("check", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(vector2.X / 2, 60),
		Size = UDim2.fromOffset(44, 44),
		ZIndex = 3,
		Visible = false,
		Parent = inset
	})

	tile.claimed = Kit.label({
		Position = UDim2.fromOffset(0, 142),
		Size = UDim2.new(1, 0, 0, 30),
		FontFace = font.bold,
		Text = "Claimed",
		TextSize = 21,
		TextColor3 = color.textDim,
		Visible = false,
		Parent = inset
	})

	tile.button = Kit.button({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 138),
		Size = UDim2.fromOffset(vector2.X - 14, 46),
		Kind = "primary",
		Text = "Claim",
		TextSize = 22,
		Visible = false,
		OnClick = function()
			claim(k) -- inferred equivalent call
		end,
		Parent = inset
	})

	tile.bar = Kit.bar({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 140),
		Size = UDim2.fromOffset(vector2.X - 20, 14),
		Color = color.guide,
		Trail = false,
		Visible = false,
		Parent = inset
	})

	tile.left = Kit.label({
		Position = UDim2.fromOffset(0, 158),
		Size = UDim2.new(1, 0, 0, 26),
		FontFace = font.display,
		TextSize = 22,
		Visible = false,
		Parent = inset
	})

	return tile
end

local function buildPopup(parent3)
	if parent2 then
		parent2:Destroy()
		table.clear(v9)
	end

	parent2 = Create("Frame", {
		Name = "PlayGifts",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(v2, v3),
		BackgroundTransparency = 1,
		Parent = parent3
	})

	Kit.icon("playGift", {
		Position = UDim2.fromOffset(14, 10),
		Size = UDim2.fromOffset(48, 48),
		Parent = parent2
	})
	local label = Kit.label({
		Position = UDim2.fromOffset(70, 12),
		Size = UDim2.fromOffset(240, 44),
		FontFace = font.display,
		Text = "PLAY GIFTS",
		TextSize = 32,
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = 2.5,
		Parent = parent2
	})

	Create("UIGradient", {
		Rotation = 90,
		Color = PixelUi.gradient(Color3.fromRGB(255, 240, 150), Color3.fromRGB(255, 176, 40)),
		Parent = label
	})

	v11 = Kit.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 22),
		Size = UDim2.fromOffset(300, 28),
		FontFace = font.bold,
		TextSize = 21,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = parent2
	})

	local parent4 = Create("Frame", {
		Position = UDim2.fromOffset(14, 84),
		Size = UDim2.fromOffset(v2 - 28, vector2.Y),
		BackgroundTransparency = 1,
		Parent = parent2
	}, { Create("UIGridLayout", {
			CellSize = UDim2.fromOffset(vector2.X, vector2.Y),
			CellPadding = UDim2.fromOffset(8, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	for k in playGifts do
		v9[k] = buildTile(parent4, k)
	end

	v12 = Kit.label({
		Position = UDim2.fromOffset(14, v3 - 64 + 12),
		Size = UDim2.fromOffset(360, 50),
		FontFace = font.bold,
		TextSize = 21,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		Parent = parent2
	})

	v10 = Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, v3 - 64 + 12),
		Size = UDim2.fromOffset(190, 52),
		Kind = "primary",
		Text = "Claim All",
		TextSize = 22,
		Visible = false,
		OnClick = function()
			local now = os.clock()

			if now - v17 < 0.5 then
				return
			end

			v17 = now
			Net.get("Request"):FireServer("PlayGiftClaim", "all")
		end,
		Parent = parent2
	})
end

local function refreshPopup()
	if not v13 then
		return
	end

	local v19 = seconds() -- inferred equivalent call
	v11.Text = `Played today: {math.min(math.floor(v19 / 60), playGifts[#playGifts].minutes)}m`
	local v20 = fillingIndex()
	local v21 = readyList()
	local v22 = v21[1]

	for k, v23 in v9 do
		local playGift = playGifts[k]
		local v24 = actual(playGift)
		local visible = got(k) -- inferred equivalent call
		local visible2 = filled(k) and not visible -- inferred equivalent call
		local visible3 = k == v20
		local v25 = not (visible2 or visible3)
		local v26 = playGift.crates ~= nil and not visible
		v23.edge.Visible = visible2 or v26
		local edge = v23.edge
		local imageColor = if visible2 then color.guide else color2
		edge.ImageColor3 = imageColor

		if eggCount(v24) > 0 then
			setRewardIcon(v23.icon, v24) -- inferred equivalent call
		else
			Kit.setIcon(v23.icon, rewardIcon(v24)) -- inferred equivalent call
		end

		v23.amount.Text = shortText(v24)
		Kit.redDot(v23.root, visible2)
		local minutes = v23.minutes
		local textColor = if v25 then color.textDim else color.text
		minutes.TextColor3 = textColor
		local amount = v23.amount
		local textColor2 = if v25 then color.textDim else color.text
		amount.TextColor3 = textColor2
		v23.icon.ImageTransparency = visible and 0.6 or v25 and 0.45 or 0
		v23.check.Visible = visible
		v23.claimed.Visible = visible
		v23.button.root.Visible = visible2
		v23.button.face.SelectionOrder = k == v22 and -1 or 0
		v23.bar.root.Visible = visible3
		v23.left.Visible = visible3

		if not visible3 then
			continue
		end

		local v27 = not (k > 1) and 0 or playGifts[k - 1].minutes * 60
		local v28 = playGift.minutes * 60
		v23.bar.set((math.clamp((v19 - v27) / (v28 - v27), 0, 1)))
		local left = v23.left
		left.Text = mmss(v28 - v19) -- inferred equivalent call
	end

	v10.root.Visible = #v21 >= 2
	v10.setText(`Claim All ({#v21})`)
	Kit.redDot(v10.root, #v21 >= 2)
	v12.Text = `New gifts in {untilReset()}` -- inferred equivalent call
end

function PlayGifts.buildTab(parent3, value: number?)
	if not playGifts then
		return
	end

	buildPopup(parent3)
	Create("UIScale", {
		Scale = value or 1,
		Parent = parent2
	})
	refreshPopup()
end

function PlayGifts.setTabOpen(flag: boolean)
	v13 = flag and parent2 ~= nil

	if v13 then
		refreshPopup()
	end
end

function PlayGifts.setOpener(callback)
	v14 = callback
end

function PlayGifts.open()
	if v4 and not v6 and v14 then
		v14()
	end
end

function PlayGifts.close() end

function PlayGifts.toggle()
	PlayGifts.open()
end

local function flyFrom(p: number, p2)
	local v19 = v9[p]

	if not (p2 and v13 and v19) then
		return
	end

	local create = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ZIndex = 10,
		Parent = v19.root
	})

	Kit.tween(create, 0.35, { BackgroundTransparency = 1 })
	task.delay(0.4, function()
		create:Destroy()
	end)
	local pop = v19.icon:FindFirstChild("Pop") or Create("UIScale", {
		Name = "Pop",
		Parent = v19.icon
	})
	pop.Scale = 1.35
	Kit.tween(pop, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
end

local function onClaimed(data)
	local v19 = {
		money = 0,
		boosts = 0,
		revives = 0,
		crates = 0,
		series = nil
	}

	for k, v20 in data.list or {} do
		task.delay((k - 1) * 0.12, flyFrom, v20.index, v20)
		v19.money += v20.money or 0
		v19.boosts += v20.boosts or 0
		v19.revives += v20.revives or 0
		v19.crates += v20.crates or 0
		v19.series = v19.series or v20.series

		for k2, v21 in v20.eggs or {} do
			v19.eggs = v19.eggs or {}
			v19.eggs[k2] = (v19.eggs[k2] or 0) + v21
		end
	end

	local v20 = plusText(v19)

	if v20 == "" then
		return
	end

	notify(`Play Gift: {v20}`)
	Sounds.play("RewardPop")
end

local function onAdded(data) -- 1 equivalent call inferred from this helper
	local v19 = plusText(data)

	if v19 ~= "" then
		notify(`Yesterday's Play Gifts were added: {v19}`)
	end
end

local function setState(data)
	if typeof(data) ~= "table" or typeof(data.seconds) ~= "number" then
		return
	end

	v4 = {
		seconds = data.seconds,
		got = data.got or 0,
		active = data.active == true,
		swapCrates = data.swapCrates == true,
		at = os.clock()
	}
	refreshButton() -- inferred equivalent call
	refreshPopup()
	changed() -- inferred equivalent call
end

local function setProfile(p) -- 2 equivalent calls inferred from this helper
	if typeof(p) ~= "table" then
		return
	end

	if p.achievements then
		v5 = p
		changed() -- inferred equivalent call
	end

	if p.playtime then
		setState(p.playtime)
	end
end

local flag = false

local function onEvent(p: string, data)
	if p == "PlayGifts" then
		setState(data)
	elseif p == "PlayGiftClaimed" then
		onClaimed(data)
	elseif p == "PlayGiftsAdded" then
		onAdded(data) -- inferred equivalent call
	elseif p == "Profile" then
		setProfile(data) -- inferred equivalent call
	elseif p == "LobbyEnter" then
		v6 = false
		PlayGifts.close()
		setProfile(data.profile) -- inferred equivalent call
		refreshButton() -- inferred equivalent call
	elseif p == "MatchStart" then
		v6 = true
		PlayGifts.close()
		refreshButton() -- inferred equivalent call
	elseif p == "AchievementState" and typeof(data) == "table" and data.achievements then
		v5 = data
		changed() -- inferred equivalent call
	elseif
		p == "Goal"
		and typeof(data) == "table"
		and typeof(data.id) == "string"
		and v5
		and typeof(v5.achievements) == "table"
	then
		local clone = table.clone(v5.achievements)
		clone.goals = typeof(clone.goals) ~= "table" and {} or table.clone(clone.goals)
		clone.goals[data.id] = true
		v5 = table.clone(v5)
		v5.achievements = clone
		changed() -- inferred equivalent call
	elseif p == "Deploying" or p == "ToLobby" then
		PlayGifts.close()
	end
end

function PlayGifts.onEvent(p: string, p2)
	if flag then
		onEvent(p, p2)
	end
end

function PlayGifts.nextGoal()
	if not v5 then
		return nil
	end

	for _, goal in Achievements.goals do
		if not Achievements.goalDone(v5, goal.id) and Achievements.goalAvailable(v5, goal) then
			local text

			if goal.camp then
				text = goal.resultText
			else
				text = goal.text
			end

			return {
				text = text,
				reward = goal.reward,
				chip = goal.chip,
				camp = goal.camp,
				guide = goal.guide
			}
		end
	end

	if not Achievements.unlocked(v5) then
		return nil
	end

	local bestWave = v5.bestWave or 0
	local v19 = unlockWave <= bestWave
	local nearest = Achievements.nearest(v5, v19)

	if not nearest then
		return nil
	end

	local v20 = Achievements.byId[nearest.id]
	local v21 = v20 and v20.tiers[nearest.tier]
	local stars

	if nearest.stars then
		stars = nearest.stars
	else
		stars = (not v21 or typeof(v21.stars) ~= "number") and 1 or v21.stars
	end

	return { text = nearest.text, count = nearest.count, goal = nearest.goal, stars = stars }
end

function PlayGifts.nextSoon(p: number)
	local v19 = fillingIndex()

	if not (v19 and v4) then
		return nil, nil
	end

	local v20 = playGifts[v19].minutes * 60 - seconds() -- inferred equivalent call

	if v20 <= 0 or p < v20 then
		return nil, nil
	end

	return shortText(actual(playGifts[v19])), (math.max(1, (math.ceil(v20 / 60))))
end

function PlayGifts.hasReady(): boolean
	return #readyList() > 0
end

function PlayGifts.onChanged(callback)
	table.insert(v7, callback)
	return function()
		local index = table.find(v7, callback)

		if index then
			table.remove(v7, index)
		end
	end
end

function PlayGifts.start()
	if v8 or not playGifts then
		return
	end

	v8 = Create("ScreenGui", {
		Name = "PlayGifts",
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 15,
		ResetOnSpawn = false,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	})

	parent = Kit.screenRoot(v8, v18, "Root")

	v16 = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(760, 30),
		AutomaticSize = Enum.AutomaticSize.Y,
		FontFace = font.heavy,
		TextSize = 22,
		TextWrapped = true,
		Outline = 2.5,
		Visible = false,
		ZIndex = 30,
		Parent = parent
	})
	refreshButton() -- inferred equivalent call
	flag = true

	InputMode.onPress(function(p, flag2: boolean)
		if flag2 and p == InputMode.PAD.gifts and not (v6 or Gamepad.isFocused()) then
			PlayGifts.open()
		end
	end)

	if RunService:IsStudio() then
		local localPlayer = Players.LocalPlayer
		localPlayer:GetAttributeChangedSignal("DevPlayGifts"):Connect(function()
			local devPlayGifts = localPlayer:GetAttribute("DevPlayGifts")
			local v19 = typeof(devPlayGifts) ~= "string" and {} or devPlayGifts:split(",")
			local seconds2 = tonumber(v19[1])

			if seconds2 then
				setState({
					seconds = seconds2,
					got = tonumber(v19[2]) or 0,
					active = v19[3] == "1",
					swapCrates = v19[4] == "1"
				})
			end
		end)
	end

	local v19 = 0
	RunService.Heartbeat:Connect(function()
		local now = os.clock()

		if now - v19 < 1 then
			return
		end

		v19 = now
		refreshButton() -- inferred equivalent call
		refreshPopup()
	end)
end

return PlayGifts