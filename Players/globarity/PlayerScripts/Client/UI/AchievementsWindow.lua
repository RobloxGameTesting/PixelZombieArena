local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Achievements = require(ReplicatedStorage.Shared.Defs.Achievements)
local Leaderboards = require(ReplicatedStorage.Shared.Defs.Leaderboards)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Net = require(ReplicatedStorage.Shared.Net)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font

local vector2 = Vector2.new(120, 50)

local vector2_2 = Vector2.new(170, 60)

local v = {
	G1_Gun = "dualPistols",
	G2_Wave5 = "trophy",
	G3_Class = "classMarksman",
	G4_Boss = "skull"
}
local v2 = { Guns = "Armory", Classes = "ClassShop" }

local function lowerBetter(achievement): boolean -- 1 equivalent call inferred from this helper
	return achievement.lowerBetter == true or string.sub(achievement.id, -4) == "Fast"
end

local function setText(p, text: string) -- 7 equivalent calls inferred from this helper
	if p.Text ~= text then
		p.Text = text
	end
end

local function ring(inset)
	if PixelUi.on() then
		return PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color.guide,
			Visible = false,
			ZIndex = 0,
			Parent = inset
		})
	end

	return Create("UIStroke", {
		Color = color.guide,
		Thickness = 3,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Enabled = false,
		Parent = inset
	})
end

local function setRing(uiStroke, flag: boolean, p: number) -- 3 equivalent calls inferred from this helper
	if uiStroke:IsA("UIStroke") then
		uiStroke.Enabled = flag
		uiStroke.Thickness = p * 3 + 2
	else
		uiStroke.Visible = flag
		uiStroke.ImageTransparency = (1 - p) * 0.55
	end
end

local function tierStars(p) -- 2 equivalent calls inferred from this helper
	return if typeof(p.stars) == "number" then p.stars else 1
end

local function readyStars(achievement, row)
	if typeof(row.stars) == "number" then
		return row.stars
	end

	local total = 0

	for i = row.got + 1, math.min(row.got + row.ready, #achievement.tiers) do
		total += tierStars(achievement.tiers[i]) -- inferred equivalent call
	end

	return total
end

local AchievementsWindow = {}
AchievementsWindow.__index = AchievementsWindow

function AchievementsWindow.new(p, lobbyView, host)
	local self = setmetatable({}, AchievementsWindow)
	self.lobbyView = lobbyView
	self.profile = lobbyView.profile
	self.view = Achievements.view(self.profile)
	self.request = Net.get("Request")
	self.time = 0
	self.pending = {}

	self.host = host
	self.shop = {
		body = p,
		setMoney = function() end,
		open = function() end,
		close = function()
			host:close()
		end,
		isOpen = function()
			return host:isOpen() and host.tab == "Achievements"
		end
	}

	self.hintTop = 0
	self.listTop = 38
	self.listBottom = host.achBottom or 0
	Kit.label({
		Position = UDim2.fromOffset(20, self.hintTop),
		Size = UDim2.fromOffset(1040, 30),
		FontFace = font.bold,
		Text = "Finish achievements to earn stars. Stars unlock the rewards above!",
		TextSize = 21,
		Fit = 14,
		TextColor3 = color.textDim,
		Parent = p
	})

	self:buildList(p)
	self:refresh()
	return self
end

function AchievementsWindow:buildList(parent)
	local list = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(20, self.listTop),
		Size = UDim2.new(1, -40, 1, -self.listTop - self.listBottom),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 10,
		ScrollBarImageColor3 = color.textDim,
		Parent = parent
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
		Create("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 4),
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 16)
		})
	})

	self.list = list
	self.goalRow = self:createGoalRow(list)
	self.rows = {}

	for _, item in Achievements.list do
		self.rows[item.id] = self:createRow(list, item)
	end
end

function AchievementsWindow:createGoalRow(parent)
	local inset = Kit.inset({
		Size = UDim2.new(1, 0, 0, 86),
		LayoutOrder = -1,
		Visible = false,
		Parent = parent
	})
	setRing(ring(inset), true, 1) -- inferred equivalent call

	local snapIcon = Kit.snapIcon(Kit.icon("trophy", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(60, 60),
		Parent = inset
	}))

	local v3 = { Position = UDim2.fromOffset(92, 10), Size = UDim2.fromOffset(74, 28) }
	local parent2

	if PixelUi.on() then
		v3.ImageColor3 = color.guide
		v3.Parent = inset
		parent2 = PixelUi.image("ui_chip", v3)
	else
		v3.BackgroundColor3 = color.guide
		v3.BorderSizePixel = 0
		v3.Parent = inset
		parent2 = Create("Frame", v3)
	end

	Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.heavy,
		Text = "GOAL",
		TextSize = 18,
		TextColor3 = Color3.fromRGB(10, 30, 16),
		Parent = parent2
	})

	return {
		root = inset,
		icon = snapIcon,
		text = Kit.label({
			Position = UDim2.fromOffset(176, 6),
			Size = UDim2.fromOffset(500, 36),
			FontFace = font.heavy,
			TextSize = 26,
			Fit = 16,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = inset
		}),
		sub = Kit.label({
			Position = UDim2.fromOffset(92, 46),
			Size = UDim2.fromOffset(584, 32),
			FontFace = font.display,
			TextSize = 22,
			Fit = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			Outline = 1.5,
			Parent = inset
		}),
		button = Kit.button({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, -2),
			Size = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
			Kind = "primary",
			Text = "Go",
			TextSize = 26,
			OnClick = function()
				self:goGoal()
			end,
			Parent = inset
		})
	}
end

function AchievementsWindow:goGoal()
	local goal = self.goal

	if not goal then
		return
	end

	Sounds.play("UIOpen", 0.6)
	local v3 = v2[goal.target]

	if v3 then
		self.lobbyView:openMenu(v3)
		return
	end

	self:close()
	self.request:FireServer("GoToPads")
end

function AchievementsWindow:createRow(parent, achievement)
	local inset = Kit.inset({ Size = UDim2.new(1, 0, 0, 86), Parent = parent })
	local edge = ring(inset)
	local snapIcon = Kit.snapIcon(Kit.icon(achievement.icon, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(60, 60),
		Parent = inset
	}))

	local label = Kit.label({
		Position = UDim2.fromOffset(92, 8),
		Size = UDim2.fromOffset(520, 34),
		FontFace = font.heavy,
		TextSize = 26,
		Fit = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = inset
	})

	local bar = Kit.bar({
		Position = UDim2.fromOffset(92, 52),
		Size = UDim2.fromOffset(360, 18),
		Color = color.wave,
		Trail = false,
		Parent = inset
	})

	local label2 = Kit.label({
		Position = UDim2.fromOffset(462, 44),
		Size = UDim2.fromOffset(160, 34),
		FontFace = font.bold,
		TextSize = 22,
		Fit = 14,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = inset
	})

	local inset2 = Kit.inset({
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 636, 0.5, 0),
		Size = UDim2.fromOffset(vector2.X, vector2.Y),
		Parent = inset
	})

	Kit.snapIcon(Kit.icon("star", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		Parent = inset2
	}))

	local label3 = Kit.label({
		Position = UDim2.fromOffset(46, 0),
		Size = UDim2.new(1, -52, 1, 0),
		FontFace = font.display,
		TextSize = 28,
		Fit = 16,
		Outline = 1.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = inset2
	})

	local icon = Kit.icon("check", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -60, 0.5, 0),
		Size = UDim2.fromOffset(44, 44),
		Visible = false,
		Parent = inset
	})
	local lock

	if achievement.group == "Raid" then
		lock = Kit.snapIcon(Kit.icon("lock", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(0, 80, 0.5, 32),
			Size = UDim2.fromOffset(30, 30),
			Visible = false,
			ZIndex = 3,
			Parent = inset
		}))
	end

	return {
		root = inset,
		edge = edge,
		icon = snapIcon,
		goal = label,
		bar = bar,
		progress = label2,
		reward = inset2,
		stars = label3,
		done = icon,
		lock = lock,
		button = Kit.button({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, -2),
			Size = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
			Kind = "primary",
			Text = "Claim",
			TextSize = 26,
			Visible = false,
			OnClick = function()
				self:claim(achievement.id)
			end,
			Parent = inset
		}),
		achievement = achievement
	}
end

function AchievementsWindow:claim(p: string)
	local row = self.view.rows[p]

	if not row or row.ready <= 0 or self:isPending(p) then
		return
	end

	self.pending[p] = os.clock()
	self.request:FireServer("AchievementClaim", p)
	self:refreshRows()
end

function AchievementsWindow:isPending(p: string): boolean
	local v3 = self.pending[p]
	return v3 ~= nil and os.clock() - v3 < 4
end

function AchievementsWindow:raidLocked()
	local lobbyView = self.lobbyView

	if lobbyView and lobbyView.isRaidLocked then
		return lobbyView:isRaidLocked()
	end

	return (self.profile and self.profile.bestWave or 0) < (Raid.unlockWave or 30)
end

function AchievementsWindow:refresh()
	self.view = Achievements.view(self.profile)
	self.shop.setMoney(self.profile.money or 0)
	self:refreshRows()
end

function AchievementsWindow:refreshRows()
	local view = self.view
	local goal4 = nil

	for _, goal in Achievements.goals do
		if Achievements.goalDone(self.profile, goal.id) then
			continue
		end

		if Achievements.goalAvailable(self.profile, goal) then
			goal4 = goal
			break
		end

		goal4 = goal4 or goal
	end

	self.goal = goal4
	local goalRow = self.goalRow
	goalRow.root.Visible = goal4 ~= nil

	if goal4 then
		Kit.setIcon(goalRow.icon, v[goal4.id] or "trophy")
		setText(goalRow.text, goal4.text) -- inferred equivalent call

		local sub = goalRow.sub
		local v3

		if goal4.sub then
			v3 = goal4.sub
		else
			v3 = not goal4.reward and "" or `+{withCommas(goal4.reward)}`
		end

		setText(sub, v3) -- inferred equivalent call
		local sub2 = goalRow.sub
		local textColor = if goal4.sub then color.guide else color.money
		sub2.TextColor3 = textColor
	end

	local v3 = {}

	for k, row in self.rows do
		local row2 = view.rows[k]

		if not row2 or row2.done or row2.ready ~= 0 then
			continue
		end

		table.insert(v3, {
			id = k,
			ratio = row2.count / row2.goal,
			index = row.achievement.index
		})
	end

	table.sort(v3, function(a, b): boolean
		if a.ratio == b.ratio then
			return a.index < b.index
		end

		return a.ratio > b.ratio
	end)

	local v4 = {}

	for k, v5 in v3 do
		v4[v5.id] = k
	end

	local v5 = Raid.on()
	local v6 = v5 and self:raidLocked()

	for k, row in self.rows do
		local achievement = row.achievement
		local row2 = view.rows[k]
		local visible = achievement.group == "Raid"
		local root = row.root
		root.Visible = row2 ~= nil and (not visible or v5)

		if not (row2 and row.root.Visible) then
			continue
		end

		local pending = self:isPending(k)
		local v7

		if row2.ready > 0 then
			v7 = not pending
		else
			v7 = false
		end

		if visible then
			if v6 then
				if row2.ready == 0 then
					visible = not row2.done
				else
					visible = false
				end
			else
				visible = v6
			end
		end

		local root2 = row.root
		local layoutOrder

		if row2.ready > 0 then
			layoutOrder = achievement.index
		elseif row2.done then
			layoutOrder = 2000 + achievement.index
		elseif visible then
			layoutOrder = 1500 + achievement.index
		else
			layoutOrder = 1000 + (v4[k] or 0)
		end

		root2.LayoutOrder = layoutOrder

		if PixelUi.on() then
			row.root.ImageTransparency = row2.done and 0.55 or 0.2
		else
			row.root.BackgroundTransparency = row2.done and 0.55 or 0.2
		end

		if visible then
			if PixelUi.on() then
				row.root.ImageTransparency = 0.55
			else
				row.root.BackgroundTransparency = 0.55
			end
		end

		row.icon.ImageTransparency = (row2.done or visible) and 0.45 or 0

		if row.lock then
			row.lock.Visible = visible
		end

		local tier = achievement.tiers[row2.got + 1]
		local goal = row.goal
		local v8 = if tier then tier.text else achievement.name
		setText(goal, v8) -- inferred equivalent call
		local goal2 = row.goal
		local textColor

		if row2.done or visible then
			textColor = color.textDim
		else
			textColor = color.text
		end

		goal2.TextColor3 = textColor
		local goal3 = row2.goal
		local v9 = math.min(row2.count, goal3)
		row.bar.root.Visible = not (row2.done or visible)
		row.progress.Visible = not row2.done

		if visible then
			row.progress.Size = UDim2.fromOffset(530, 34)
			row.progress.Position = UDim2.fromOffset(92, 44)
			setText(row.progress, `Unlocks at Normal wave {Raid.unlockWave or 30}`) -- inferred equivalent call
		else
			row.progress.Size = UDim2.fromOffset(160, 34)
			row.progress.Position = UDim2.fromOffset(462, 44)

			if lowerBetter(achievement) then -- inferred equivalent call
				local count = row2.count
				local v10 = not (count > 0) and 0 or math.clamp(goal3 / count, 0, 1)
				local set = row.bar.set
				local v11 = if v7 then color.clear else color.wave
				set(v10, v11)
				setText( -- inferred equivalent call
					row.progress,
					not (count > 0) and "No clear yet" or `Best {Leaderboards.raidTime(count * 1000)}`
				)
			else
				local set = row.bar.set
				local v10 = math.clamp(v9 / goal3, 0, 1)
				local v11 = if v7 then color.clear else color.wave
				set(v10, v11)
				setText(row.progress, `{withCommas(v9)}/{withCommas(goal3)}`) -- inferred equivalent call
			end
		end

		local v10

		if row2.ready > 0 then
			v10 = readyStars(achievement, row2)
		else
			v10 = not tier and 0 or tierStars(tier) -- inferred equivalent call
		end

		row.reward.Visible = not row2.done
		setText(row.stars, `+{v10}`) -- inferred equivalent call
		local stars = row.stars
		local textColor2

		if v7 then
			textColor2 = Color3.new(1, 1, 1)
		else
			textColor2 = color.textDim
		end

		stars.TextColor3 = textColor2
		row.done.Visible = row2.done
		setRing(row.edge, v7, 1) -- inferred equivalent call
		row.button.root.Visible = row2.ready > 0
		row.button.setText(pending and "..." or not (row2.ready > 1) and "Claim" or `Claim x{row2.ready}`)
		row.button.setEnabled(v7)
		Kit.redDot(row.button.root, v7)
	end
end

function AchievementsWindow:setProfile(profile)
	self.profile = profile
	table.clear(self.pending)
	self.view = Achievements.view(profile)

	if self:isOpen() then
		self:refresh()
	end
end

function AchievementsWindow.onClaimed(p, p2)
	local v3

	if p2 and typeof(p2.stars) == "number" then
		v3 = p2.stars
	else
		v3 = p2 and p2.list and #p2.list or 0
	end

	if v3 > 0 then
		p.lobbyView.toast:show(`Achievement: +{v3} {v3 == 1 and "star" or "stars"}`, color.clear)
	end

	Sounds.play("RewardPop")
end

function AchievementsWindow:update(p: number)
	self.time += p
	local v3 = math.sin(self.time * 5) * 0.5 + 0.5
	local view = self.view

	for k, row in self.rows do
		local row2 = view.rows[k]

		if not row2 or not (row2.ready > 0) or self:isPending(k) then
			continue
		end

		setRing(row.edge, true, v3) -- inferred equivalent call
	end
end

function AchievementsWindow:open()
	self:refresh()
	self.list.CanvasPosition = Vector2.zero
	self.shop.open()
end

function AchievementsWindow.close(p)
	p.shop.close()
end

function AchievementsWindow.isOpen(p)
	return p.shop.isOpen()
end

function AchievementsWindow.hasReward(p): boolean
	if p then
		return Achievements.view(p).ready > 0
	end

	return false
end

return AchievementsWindow