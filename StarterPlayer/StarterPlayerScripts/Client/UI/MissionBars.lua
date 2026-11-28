local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Missions = require(ReplicatedStorage.Shared.Defs.Missions)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local Style = require(script.Parent.Style)

local font = Style.font
local color = Color3.fromRGB(96, 170, 255)
local color2 = Color3.fromRGB(255, 196, 64)
local color3 = Color3.fromRGB(80, 230, 110)

local MissionBars = {}
MissionBars.__index = MissionBars

function MissionBars.new(instance)
	local object = setmetatable({}, MissionBars)
	object.compact = instance.Compact == true
	local size = instance.Size
	local gap = instance.Gap or 8
	local v = math.floor((size.Y - gap) / 2)
	local zIndex = instance.ZIndex or 1
	local textSize = instance.TextSize or 18
	object.root = Create("Frame", {
		Name = "MissionBars",
		AnchorPoint = instance.AnchorPoint,
		Position = instance.Position,
		Size = UDim2.fromOffset(size.X, size.Y),
		BackgroundTransparency = 1,
		Visible = instance.Visible ~= false,
		ZIndex = zIndex,
		Parent = instance.Parent
	})

	object.rows = {}

	for k, v2 in { "zombie", "trophy" } do
		local v3 = (k - 1) * (v + gap)
		local icon = Kit.icon(v2, {
			Position = UDim2.fromOffset(0, v3),
			Size = UDim2.fromOffset(v, v),
			ZIndex = zIndex + 1,
			Parent = object.root
		})

		local v4 = v + 8
		local bar = Kit.bar
		local v5 = {
			Position = UDim2.fromOffset(v4, v3),
			Size = UDim2.fromOffset(size.X - v4, v),
			Color = 0,
			ZIndex = 0,
			Parent = 0
		}
		local color4 = if k == 1 then color else color2
		v5.Color = color4
		v5.ZIndex = zIndex + 1
		v5.Parent = object.root
		local bar2 = bar(v5)

		local v6 = math.max(8, (math.floor(v * 0.3)))
		local label = Kit.label({
			Position = UDim2.fromOffset(v6, 0),
			Size = UDim2.new(0.68, -v6, 1, 0),
			FontFace = font.heavy,
			Text = "",
			TextSize = textSize,
			Fit = math.max(10, (math.floor(textSize * 0.7))),
			Outline = 1.6,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = zIndex + 4,
			Parent = bar2.root
		})

		local label2 = Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -v6, 0, 0),
			Size = UDim2.new(0.32, -v6, 1, 0),
			FontFace = font.display,
			Text = "",
			TextSize = textSize,
			Fit = math.max(10, (math.floor(textSize * 0.7))),
			Outline = 1.6,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = zIndex + 4,
			Parent = bar2.root
		})

		object.rows[k] = { icon = icon, bar = bar2, goal = label, now = label2 }
	end

	return object
end

function MissionBars.set(p, options, p2)
	local progress = Missions.progress(options or {}, p2)
	local row = p.rows[1]
	local row2 = p.rows[2]
	row.goal.Text = `Defeat {withCommas(progress.killsNeed)} zombies`
	row.now.Text = progress.killsDone and "✓ Done" or withCommas(progress.kills)
	local set = row.bar.set
	local v = not (progress.killsNeed > 0) and 1 or progress.kills / progress.killsNeed
	local v2 = if progress.killsDone then color3 else color
	set(v, v2)

	if progress.hardNeed then
		local goal = row2.goal
		local text

		if p.compact then
			text = `Wave {progress.waveNeed} or Hard {progress.hardNeed}`
		else
			text = `Reach wave {progress.waveNeed} · or Hard {progress.hardNeed}`
		end

		goal.Text = text
	else
		row2.goal.Text = `Reach wave {progress.waveNeed}`
	end

	if progress.waveDone then
		row2.now.Text = "✓ Done"
	elseif progress.hardNeed and progress.hard > 0 then
		row2.now.Text = `{progress.wave} · Hard {progress.hard}`
	else
		row2.now.Text = tostring(progress.wave)
	end

	local v3 = not (progress.waveNeed > 0) and 1 or progress.wave / progress.waveNeed

	if progress.hardNeed and progress.hardNeed > 0 then
		v3 = math.max(v3, progress.hard / progress.hardNeed)
	end

	local set2 = row2.bar.set
	local v4 = if progress.waveDone then color3 else color2
	set2(v3, v4)
	return progress
end

function MissionBars.setVisible(p, visible: boolean)
	p.root.Visible = visible
end

return MissionBars