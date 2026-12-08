local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local Music = require(script.Parent.Music)
local Sounds = require(script.Parent.Sounds)

local Settings = {}

Settings.KEYS = {
	"master",
	"effects",
	"ui",
	"music",
	"vibration",
	"shake",
	"goals",
	"goalsFolded",
	"graphics",
	"autoFire",
	"crossStyle",
	"crossColor",
	"crossSize",
	"crossThick",
	"crossGap",
	"crossOutline",
	"markColor",
	"markSize",
	"teamFx"
}

local v = { "master", "effects", "ui", "music" }

Settings.DEFAULTS = {
	master = 1,
	effects = 1,
	ui = 1,
	music = 0.6,
	vibration = 1,
	shake = 0,
	goals = 1,
	goalsFolded = 0,
	graphics = 0,
	autoFire = 0,
	crossStyle = 1,
	crossColor = 0,
	crossSize = 2,
	crossThick = 2,
	crossGap = 2,
	crossOutline = 1,
	markColor = 0,
	markSize = 0,
	teamFx = 1
}

Settings.MAX = {
	crossStyle = 7,
	crossColor = 8,
	crossSize = 4,
	crossThick = 3,
	crossGap = 4,
	crossOutline = 1,
	markColor = 8,
	markSize = 2
}

Settings.CROSS_COLORS = {
	[0] = { name = "Auto" },
	[1] = { name = "White", color = Color3.new(1, 1, 1) },
	[2] = { name = "Yellow", color = Color3.fromRGB(255, 226, 60) },
	[3] = { name = "Orange", color = Color3.fromRGB(255, 150, 40) },
	[4] = { name = "Red", color = Color3.fromRGB(255, 80, 70) },
	[5] = { name = "Pink", color = Color3.fromRGB(255, 110, 200) },
	[6] = { name = "Purple", color = Color3.fromRGB(180, 120, 255) },
	[7] = { name = "Sky", color = Color3.fromRGB(90, 200, 255) },
	[8] = { name = "Green", color = Color3.fromRGB(0, 255, 110) }
}

local color = Color3.new(1, 1, 1)
local color2 = Color3.fromRGB(255, 80, 70)
Settings.CROSS_STYLES = {
	[0] = "Cross",
	[1] = "Cross + dot",
	[2] = "Dot",
	[3] = "Circle",
	[4] = "Cross + circle",
	[5] = "Brackets",
	[6] = "Diamond",
	[7] = "Circle + ticks"
}

Settings.CROSS_SIZES = {
	[0] = 0.6,
	[1] = 0.8,
	[2] = 1,
	[3] = 1.25,
	[4] = 1.5
}
Settings.CROSS_THICKS = {
	[0] = 1 / 3,
	[1] = 2 / 3,
	[2] = 1,
	[3] = 4 / 3
}
Settings.CROSS_GAPS = {
	[0] = 0,
	[1] = 0.5,
	[2] = 1,
	[3] = 1.5,
	[4] = 2
}
Settings.MARK_SIZES = { [0] = 1, [1] = 1.25, [2] = 1.5 }

local function fit(p: string, value: number) -- 2 equivalent calls inferred from this helper
	local v2 = Settings.MAX[p]

	if v2 then
		return (math.clamp(math.round(value), 0, v2))
	end

	return (math.clamp(value, 0, 1))
end

local clone = table.clone(Settings.DEFAULTS)
local count = 0
local flag = false

local bindableEvent = Instance.new("BindableEvent")
Settings.changed = bindableEvent.Event

local function apply()
	for _, v2 in v do
		Sounds.setVolume(v2, clone[v2])
	end

	Music.refresh()
	local LowEnd = require(script.Parent.LowEnd)
	LowEnd.setChoice(LowEnd.choiceOf(clone.graphics))
end

function Settings.load(p)
	if flag then
		return
	end

	flag = true

	for _, v2 in Settings.KEYS do
		local v3 = p and p[v2]
		local v4

		if typeof(v3) == "number" and v3 == v3 then
			v4 = fit(v2, v3) -- inferred equivalent call
		else
			v4 = Settings.DEFAULTS[v2]
		end

		clone[v2] = v4
	end

	apply()
	bindableEvent:Fire(nil)
end

function Settings.get(p: string)
	return clone[p] or Settings.DEFAULTS[p] or 1
end

function Settings.cross()
	local crossColor = Settings.get("crossColor")
	return {
		style = Settings.get("crossStyle"),
		colorIndex = crossColor,
		color = (Settings.CROSS_COLORS[crossColor] or Settings.CROSS_COLORS[0]).color or color,
		size = Settings.CROSS_SIZES[Settings.get("crossSize")] or 1,
		thick = Settings.CROSS_THICKS[Settings.get("crossThick")] or 1,
		gap = Settings.CROSS_GAPS[Settings.get("crossGap")] or 1,
		outline = Settings.get("crossOutline") >= 1
	}
end

function Settings.mark()
	local markColor = Settings.get("markColor")
	return {
		colorIndex = markColor,
		color = (Settings.CROSS_COLORS[markColor] or Settings.CROSS_COLORS[0]).color or color2,
		white = markColor == 1,
		scale = Settings.MARK_SIZES[Settings.get("markSize")] or 1
	}
end

function Settings.set(p: string, value: number)
	if clone[p] == nil then
		return
	end

	clone[p] = fit(p, value) -- inferred equivalent call
	apply()
	bindableEvent:Fire(p)
	count += 1
	local v2 = count
	task.delay(1, function()
		if v2 == count then
			Net.get("Request"):FireServer("Settings", table.clone(clone))
		end
	end)
end

return Settings