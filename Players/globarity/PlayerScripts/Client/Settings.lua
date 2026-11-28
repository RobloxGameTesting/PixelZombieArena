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
	"autoFire"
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
	autoFire = 0
}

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

		if typeof(v3) == "number" then
			v4 = math.clamp(v3, 0, 1)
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

function Settings.set(p: string, value: number)
	if clone[p] == nil then
		return
	end

	clone[p] = math.clamp(value, 0, 1)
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