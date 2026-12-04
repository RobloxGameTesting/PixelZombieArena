local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local SoundSprite = require(script.Parent.SoundSprite)
local Sounds = require(script.Parent.Sounds)

local clone = table.clone(SoundSprite.music)

for _, childName in {
	"SoundSprite2",
	"SoundSprite3",
	"SoundSprite4",
	"SoundSprite5",
	"SoundSprite6",
	"SoundSprite12",
	"SoundSprite20"
} do
	local child = script.Parent:FindFirstChild(childName)
	local module

	if child then
		module = require(child)
	end

	for k, v in module and module.music or {} do
		if clone[k] == nil then
			clone[k] = v
		end
	end
end

local v = {
	RaidTentacleMusic = 1.6,
	RaidHeadMusic = 2.08,
	LabCellMusic = 2.4,
	LabBossMusic = 2.1,
	LabEscapeMusic = 2.9
}

local v2 = {}
local v3 = nil

local v4 = nil
local v5 = {}
local v6 = 1
local v7 = 1

local function getTrack(name: string)
	local soundId = clone[name]

	if not soundId then
		return nil
	end

	local v8 = v2[name]

	if v8 then
		return v8
	end

	v8 = Instance.new("Sound")
	v8.Name = name
	v8.SoundId = soundId
	v8.Looped = true
	v8.Volume = 0
	v8.Parent = SoundService
	v2[name] = v8

	return v8
end

local function fullVolume() -- 2 equivalent calls inferred from this helper
	return 0.3 * Sounds.volumeOf("music")
end

local function targetVolume() -- 5 equivalent calls inferred from this helper
	return fullVolume() * v7 * (v3 and v[v3] or 1) -- inferred equivalent call
end

local Music = {}

function Music.has(p: string?): boolean
	return p ~= nil and clone[p] ~= nil
end

function Music.current()
	return v3
end

function Music.preload(items)
	local v8 = {}

	for _, item in items do
		local soundId = clone[item]

		if not soundId then
			continue
		end

		local sound = Instance.new("Sound")
		sound.SoundId = soundId
		table.insert(v8, sound)
	end

	if #v8 > 0 then
		task.spawn(function()
			local ContentProvider = game:GetService("ContentProvider")
			local preloadAsync = ContentProvider.PreloadAsync
			local ContentProvider2 = game:GetService("ContentProvider")
			pcall(preloadAsync, ContentProvider2, v8)

			for _, v9 in v8 do
				v9:Destroy()
			end
		end)
	end
end

function Music.sting(name: string)
	local soundId = clone[name]

	if not soundId then
		return
	end

	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = soundId
	sound.Looped = false
	sound.Volume = fullVolume() * 1 -- inferred equivalent call
	sound.Parent = SoundService
	sound:Play()
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	local v8 = v3
	local v9 = v8 and v2[v8]

	if not v9 then
		return
	end

	TweenService:Create(v9, TweenInfo.new(0.25), {
		Volume = targetVolume() * 0.3 -- inferred equivalent call
	}):Play()
	local v10 = not (sound.TimeLength > 0) and 4 or sound.TimeLength
	task.delay(v10, function()
		if v3 == v8 and v9.Parent then
			TweenService:Create(v9, TweenInfo.new(1), { Volume = targetVolume() }):Play() -- inferred equivalent call
		end
	end)
	task.delay(v10 + 10, function()
		if sound.Parent then
			sound:Destroy()
		end
	end)
end

function Music.warm(items)
	for _, item in items do
		if not item then
			continue
		end

		local soundId = clone[item]

		if not soundId or v2[item] then
			continue
		end

		local sound = Instance.new("Sound")
		sound.Name = item
		sound.SoundId = soundId
		sound.Looped = true
		sound.Volume = 0
		sound.Parent = SoundService
		v2[item] = sound
	end
end

local fn

function Music.play(name: string)
	v4 = name

	if v3 == name then
		return
	end

	local soundId = clone[name]
	local v8

	if soundId then
		v8 = v2[name]

		if not v8 then
			v8 = Instance.new("Sound")
			v8.Name = name
			v8.SoundId = soundId
			v8.Looped = true
			v8.Volume = 0
			v8.Parent = SoundService
			v2[name] = v8
		end
	end

	if not v8 then
		return
	end

	if v8.IsLoaded or v3 == nil then
		fn(name)
	elseif not v5[name] then
		v5[name] = v8.Loaded:Once(function()
			v5[name] = nil

			if v4 == name and v3 ~= name then
				fn(name)
			end
		end)
	end
end

fn = function(name: string)
	local v8 = v3 and v2[v3]
	v3 = name

	if v8 then
		local tween = TweenService:Create(v8, TweenInfo.new(1.6), { Volume = 0 })
		tween.Completed:Connect(function()
			if v2[v3] ~= v8 then
				v8:Stop()
			end
		end)
		tween:Play()
	end

	local soundId = clone[name]
	local v9

	if soundId then
		v9 = v2[name]

		if not v9 then
			v9 = Instance.new("Sound")
			v9.Name = name
			v9.SoundId = soundId
			v9.Looped = true
			v9.Volume = 0
			v9.Parent = SoundService
			v2[name] = v9
		end
	end

	if not v9 then
		return
	end

	v6 = 1
	v9.PlaybackSpeed = 1

	if not v9.IsPlaying then
		v9.Volume = 0
		v9:Play()
	end

	TweenService:Create(v9, TweenInfo.new(1.6), { Volume = targetVolume() }):Play() -- inferred equivalent call
end

function Music.setSpeed(playbackSpeed: number, value: number?)
	if playbackSpeed == v6 then
		return
	end

	v6 = playbackSpeed
	local v8 = v3 and v2[v3]

	if v8 then
		TweenService:Create(v8, TweenInfo.new(value or 0.4), { PlaybackSpeed = playbackSpeed }):Play()
	end
end

function Music.duckScale()
	return v7
end

function Music.setDuck(p: number, value: number?)
	if p == v7 then
		return
	end

	v7 = p
	local v8 = v3 and v2[v3]

	if v8 then
		TweenService:Create(v8, TweenInfo.new(value or 0.3), { Volume = targetVolume() }):Play() -- inferred equivalent call
	end
end

function Music.refresh()
	local v8 = v3 and v2[v3]

	if v8 then
		v8.Volume = targetVolume() -- inferred equivalent call
	end
end

return Music