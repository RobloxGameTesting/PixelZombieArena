local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Kit = require(script.Parent.UI.Kit)
local Platform = require(script.Parent.Platform)

local LowEnd = {}
LowEnd.PHONE_HEIGHT = 600
LowEnd.LOW = 1
LowEnd.MEDIUM = 2
LowEnd.HIGH = 3
LowEnd.NAMES = { "Low", "Medium", "High" }
LowEnd.CHOICES = { "Auto", "Low", "Medium", "High" }
LowEnd.version = 0
local bindableEvent = Instance.new("BindableEvent")
LowEnd.changed = bindableEvent.Event

local isStudio = RunService:IsStudio()
local v = "Auto"
local v2 = nil
local v3 = nil
local v4 = false
local v5 = nil

function LowEnd.isPhone(): boolean
	if not Kit.isTouch() then
		return false
	end

	local currentCamera = Workspace.CurrentCamera
	return currentCamera ~= nil and currentCamera.ViewportSize.Y < LowEnd.PHONE_HEIGHT
end

local function deviceTier()
	local v6 = if LowEnd.isPhone() then LowEnd.MEDIUM else LowEnd.HIGH
	local success, result = pcall(function()
		local UserGameSettings = UserSettings():GetService("UserGameSettings")
		return UserGameSettings.SavedQualityLevel
	end)

	if not success or typeof(result) ~= "EnumItem" or result == Enum.SavedQualitySetting.Automatic then
		return v6
	end

	local value = result.Value

	if value <= 3 then
		return LowEnd.LOW
	end

	if value <= 6 then
		return (math.min(v6, LowEnd.MEDIUM))
	end

	return v6
end

local function studioTier()
	if not isStudio then
		return nil
	end

	local qualityTier = Workspace:GetAttribute("QualityTier")
	local index

	if typeof(qualityTier) == "string" then
		index = table.find(LowEnd.NAMES, qualityTier)
	end

	if index then
		return index
	end

	if Workspace:GetAttribute("LowEndOff") == true then
		return LowEnd.HIGH
	end

	return nil
end

function LowEnd.tier()
	local v6 = studioTier()

	if v6 then
		return v6
	end

	local index = table.find(LowEnd.NAMES, v)

	if index then
		return index
	end

	if Platform.psSafe("fixedMedium") then
		return LowEnd.MEDIUM
	end

	if not v2 then
		v2 = deviceTier()
		v3 = v2
	end

	return v2
end

function LowEnd.reduced(): boolean
	return LowEnd.tier() <= LowEnd.MEDIUM
end

function LowEnd.low(): boolean
	return LowEnd.tier() == LowEnd.LOW
end

function LowEnd.deep(): boolean
	return LowEnd.tier() == LowEnd.LOW and (not isStudio or Workspace:GetAttribute("LowDeepOff") ~= true)
end

function LowEnd.pick(p, p2, p3)
	local tier = LowEnd.tier()

	if tier == LowEnd.HIGH then
		return p
	end

	return if tier == LowEnd.MEDIUM or p3 == nil then p2 else p3
end

local function changed() -- 3 equivalent calls inferred from this helper
	local tier = LowEnd.tier()

	if tier == v5 then
		return
	end

	v5 = tier
	LowEnd.version += 1

	if isStudio then
		script:SetAttribute("Tier", LowEnd.NAMES[tier])
	end

	bindableEvent:Fire(tier)
end

function LowEnd.setChoice(p: string)
	v = not table.find(LowEnd.CHOICES, p) and "Auto" or p
	changed() -- inferred equivalent call
end

function LowEnd.choice()
	return v
end

function LowEnd.choiceOf(p: number)
	return LowEnd.CHOICES[math.clamp(math.round(p * 3), 0, 3) + 1]
end

function LowEnd.valueOf(p: string)
	return ((table.find(LowEnd.CHOICES, p) or 1) - 1) / 3
end

local v6 = 0
local v7 = {}
local v8 = { frames = 0, seconds = 0 }
function LowEnd.hold(value: number?)
	v6 = os.clock() + (value or 6)
	table.clear(v7)
	local v9 = v8
	v8.frames = 0
	v9.seconds = 0
end

local function average(p: number)
	if #v7 < p then
		return nil
	end

	local total = 0
	local total2 = 0

	for i = #v7 - p + 1, #v7 do
		total += v7[i].frames
		total2 += v7[i].seconds
	end

	if total2 > 0 then
		return total / total2
	end

	return nil
end

local lastTime = -1e999
local function evaluate()
	if
		v ~= "Auto"
		or studioTier()
		or isStudio and Workspace:GetAttribute("QualityAuto") ~= true
		or Platform.psSafe("fixedMedium")
	then
		return
	end

	local tier = LowEnd.tier()
	local v9 = average(5)

	if v9 and v9 < 40 and LowEnd.LOW < tier then
		v2 = tier - 1

		if os.clock() - lastTime < 60 then
			v4 = true
		end

		changed() -- inferred equivalent call
		LowEnd.hold()
	else
		local v10 = average(30)

		if v10 and v10 >= 55 and not v4 and tier < (v3 or LowEnd.HIGH) then
			v2 = tier + 1
			lastTime = os.clock()
			changed() -- inferred equivalent call
			LowEnd.hold()
		end
	end
end

local scene = nil
local count = 0
local total = 0
local v9 = 0
local function frameBuildsNow() -- 2 equivalent calls inferred from this helper
	if LowEnd.frameBuilds then
		return (LowEnd.frameBuilds())
	end

	return 0
end

local function flushScene()
	if scene and total >= 5 then
		local v10 = count / total
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		local request = remotes and remotes:FindFirstChild("Request")

		if request then
			request:FireServer("PerfLog", {
				scene = scene,
				fps = math.round(v10 * 10) / 10,
				tier = LowEnd.tier(),
				baked = frameBuildsNow() == v9 -- inferred equivalent call
			})
		end
	end

	count = 0
	total = 0
	v9 = frameBuildsNow() -- inferred equivalent call
end

function LowEnd.setScene(p: string?)
	if p == scene then
		return
	end

	flushScene()
	scene = p
end

function LowEnd.waveScene(p: number): string
	if p >= 100 then
		return "W100+"
	end

	if p >= 21 then
		return "W21+"
	end

	if p == 20 then
		return "W20Boss"
	end

	if p >= 11 then
		return "W11-19"
	end

	return if p == 10 then "W10Boss" else "W1-9"
end

local v10 = {}
local v11 = false
function LowEnd.setPaused(flag: boolean, value: string?)
	v10[value or "solo"] = flag and true or nil
	local v12 = v11
	v11 = next(v10) ~= nil

	if v12 and not v11 then
		LowEnd.hold(1)
	end
end

local flag = false
function LowEnd.startAuto()
	if flag then
		return
	end

	flag = true
	LowEnd.setChoice(v)

	if isStudio then
		for _, v12 in { "QualityTier", "LowEndOff" } do
			Workspace:GetAttributeChangedSignal(v12):Connect(changed)
		end
	end

	local v12 = true
	UserInputService.WindowFocused:Connect(function()
		v12 = true
		LowEnd.hold(2)
	end)
	UserInputService.WindowFocusReleased:Connect(function()
		v12 = false
	end)
	RunService.Heartbeat:Connect(function(dt: number)
		if dt > 0.5 or not v12 or v11 then
			return
		end

		local qualityFakeFps

		if isStudio then
			qualityFakeFps = Workspace:GetAttribute("QualityFakeFps")
		end

		if typeof(qualityFakeFps) == "number" and qualityFakeFps > 0 then
			dt = 1 / qualityFakeFps
		end

		if scene then
			count += 1
			total += dt
		end

		if os.clock() < v6 then
			return
		end

		v8.frames += 1
		v8.seconds += dt

		if v8.seconds >= 1 then
			table.insert(v7, { frames = v8.frames, seconds = v8.seconds })

			if #v7 > 30 then
				table.remove(v7, 1)
			end

			v8 = { frames = 0, seconds = 0 }

			if isStudio then
				script:SetAttribute("Fps", math.round((average(math.min(#v7, 5)) or 0) * 10) / 10)
			end

			evaluate()
		end
	end)
end

return LowEnd