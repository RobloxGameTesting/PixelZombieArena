local RunService = game:GetService("RunService")

local LowEnd = require(script.Parent.Parent.LowEnd)
local GuiShown = require(script.Parent.Parent.Util.GuiShown)

local RainbowBody = {}

RainbowBody.COLORS = {
	Color3.fromRGB(255, 90, 90),
	Color3.fromRGB(255, 170, 70),
	Color3.fromRGB(255, 230, 90),
	Color3.fromRGB(110, 225, 110),
	Color3.fromRGB(90, 180, 255),
	Color3.fromRGB(180, 120, 255)
}

local v = {}
local heartbeatConnection = nil
local v2 = -1

local function heightOf(p) -- 1 equivalent call inferred from this helper
	local parent = p.Parent

	if parent and parent:IsA("ImageLabel") then
		local y = math.abs(parent.ImageRectSize.Y)

		if y > 0 then
			return y
		end
	end

	return 16
end

local function sequence(p: number, phase: number)
	local colors = RainbowBody.COLORS
	local v3 = #colors
	local v4 = math.max(4, (math.ceil(p / 9)))
	local v5 = v3 * v4
	local function colorAt(i: number) -- 1 equivalent call inferred from this helper
		return colors[math.floor((i + phase) % v5 / v4) + 1]
	end
	local colorSequenceKeypoints = { ColorSequenceKeypoint.new(0, colors[math.floor((phase + 0) % v5 / v4) + 1]) }
	local v6 = colors[math.floor((phase + 0) % v5 / v4) + 1]

	for i = 1, p - 1 do
		local v7 = colorAt(i) -- inferred equivalent call

		if v7 == v6 then
			continue
		end

		local v8 = i / p
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(v8 - 0.0001, v6))
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(v8, v7))
		v6 = v7
	end

	table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(1, v6))
	return ColorSequence.new(colorSequenceKeypoints)
end

local function paint(p, state, phase: number) -- 2 equivalent calls inferred from this helper
	local height = math.max(1, (math.round(heightOf(p)))) -- inferred equivalent call

	if height == state.height and phase == state.phase then
		return
	end

	state.height = height
	state.phase = phase
	p.Color = sequence(height, phase)
end

local v3 = false
local function step()
	if v3 then
		return
	end

	local v4 = math.floor(os.clock() / 0.1)

	if v4 == v2 then
		return
	end

	v2 = v4
	local phase = LowEnd.low() and 0 or v4

	GuiShown.newFrame()
	local v5 = false

	for k, v6 in v do
		if k.Parent == nil then
			v[k] = nil
		else
			v5 = true

			if GuiShown.check(k) then
				paint(k, v6, phase) -- inferred equivalent call
			end
		end
	end

	if not v5 and heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
end

function RainbowBody.setPaused(flag: boolean)
	v3 = flag
end

function RainbowBody.tint(parent)
	local rainbowBody = parent:FindFirstChild("RainbowBody")

	if not (rainbowBody and rainbowBody:IsA("UIGradient")) then
		rainbowBody = Instance.new("UIGradient")
		rainbowBody.Name = "RainbowBody"
		rainbowBody.Rotation = 90
		rainbowBody.Parent = parent
	end

	local v4 = { height = -1, phase = -1 }
	v[rainbowBody] = v4
	paint(rainbowBody, v4, LowEnd.low() and 0 or math.floor(os.clock() / 0.1)) -- inferred equivalent call

	if not heartbeatConnection then
		heartbeatConnection = RunService.Heartbeat:Connect(step)
	end

	return rainbowBody
end

function RainbowBody.untint(instance)
	local rainbowBody = instance:FindFirstChild("RainbowBody")

	if rainbowBody and rainbowBody:IsA("UIGradient") then
		v[rainbowBody] = nil
		rainbowBody:Destroy()
	end
end

return RainbowBody