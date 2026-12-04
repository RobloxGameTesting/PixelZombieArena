local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Pool = require(script.Parent.Parent.Util.Pool)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local Style = require(script.Parent.Style)

local _ = { camp = 24, match = 20 }

local color = Color3.fromRGB(22, 18, 36)
local color2 = Color3.fromRGB(14, 12, 20)
local v = {
	event = { label = "EVENT", color = Color3.fromRGB(160, 96, 235), text = Color3.new(1, 1, 1) },
	notice = {
		label = "NOTICE",
		color = Color3.fromRGB(240, 186, 52),
		text = Color3.fromRGB(30, 22, 6)
	},
	update = { label = "UPDATE", color = Color3.fromRGB(70, 200, 105), text = Color3.new(1, 1, 1) }
}

local v2 = { "WaveCard", "BossBar", "BossSoon", "NextCard", "RaidTop", "RaidText" }

local v3 = nil
local v4 = nil
local v5 = nil
local v6 = nil
local v7 = nil
local v8 = nil
local v9 = nil
local v10 = nil
local v11 = nil
local v12 = nil
local v13 = nil

local function build()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local create = Create("ScreenGui", {
		Name = "Notice",
		DisplayOrder = 14,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = playerGui
	})

	local screenRoot = Kit.screenRoot(create, {}, "NoticeRoot")
	local parent = Create("Frame", {
		Name = "NoticeBox",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(860, 80),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		Visible = false,
		Parent = screenRoot
	}, { Create("UIStroke", {
			Color = color2,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	v6 = Create("Frame", {
		Name = "Accent",
		Size = UDim2.new(0, 8, 1, 0),
		BorderSizePixel = 0,
		Parent = parent
	})

	v7 = Create("Frame", {
		Name = "TopLine",
		Size = UDim2.new(1, 0, 0, 2),
		BorderSizePixel = 0,
		BackgroundTransparency = 0.4,
		Parent = parent
	})

	local parent2 = Create("Frame", {
		Name = "Kind",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 22, 0.5, 0),
		Size = UDim2.fromOffset(0, 29),
		AutomaticSize = Enum.AutomaticSize.X,
		BorderSizePixel = 0,
		Parent = parent
	}, {
		Create("UIStroke", {
			Color = color2,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}),
		Create("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) })
	})

	v9 = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = Style.font.heavy,
		TextSize = 17,
		Text = "",
		Parent = parent2
	})

	v10 = Kit.label({
		Name = "Text",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 112, 0.5, 0),
		Size = UDim2.fromOffset(400, 56),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Style.font.heavy,
		TextSize = 24,
		TextColor3 = Color3.new(1, 1, 1),
		Text = "",
		Outline = 2,
		AutoLocalize = true,
		Parent = parent
	})

	v4 = Create("UIScale", { Parent = parent })
	v3 = screenRoot
	v5 = parent
	v8 = parent2
end

local function layout(flag: boolean)
	local v14 = v5
	local v15 = v3
	local uiScale = v15:FindFirstChildOfClass("UIScale")
	local v16 = not (uiScale and uiScale.Scale > 0) and 1 or uiScale.Scale
	local v17 = v15.AbsoluteSize.X / v16
	local v18 = math.floor((math.min(flag and 640 or 860, v17 * 0.62)))
	local v19 = math.ceil(11 / v16)
	local textSize = math.max(flag and 20 or 24, v19)
	local v20 = math.ceil(textSize * 1.2)
	v14.Size = UDim2.fromOffset(v18, v20 * 2 + 18)

	local v21 = 22 + (v9.TextBounds.X / v16 + 18) + 12
	local v22 = v10
	v22.TextSize = textSize
	v22.Position = UDim2.new(0, v21, 0.5, 0)
	local v23 = math.max(40, v18 - v21 - 14)
	v22.Size = UDim2.fromOffset(v23, v20 * 2)

	local _absoluteSize = v22.AbsoluteSize

	while not v22.TextFits and v19 < v22.TextSize do
		v22.TextSize -= 1
	end

	if not v22.TextFits then
		local v24 = math.ceil(v22.TextSize * 1.2) * 3
		v22.Size = UDim2.fromOffset(v23, v24)
		v14.Size = UDim2.fromOffset(v18, v24 + 18)
	end

	local y = GuiService:GetGuiInset().Y
	local v24 = Kit.topBarBottom() + 8

	if flag then
		local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
		local hud = playerGui and playerGui:FindFirstChild("Hud")

		if hud and hud:IsA("ScreenGui") then
			v24 = Kit.topBarBottom() + 6

			for _, childName in v2 do
				local guiObject = hud:FindFirstChild(childName, true)

				if guiObject and guiObject:IsA("GuiObject") and guiObject.Visible and guiObject.AbsoluteSize.Y > 0 then
					v24 = math.max(v24, guiObject.AbsolutePosition.Y + y + guiObject.AbsoluteSize.Y + 6)
				end
			end
		end
	end

	return UDim2.new(0.5, 0, 0, (v24 - (v15.AbsolutePosition.Y + y)) / v16)
end

local function hide(flag: boolean) -- 1 equivalent call inferred from this helper
	local v14 = v5
	v13 = nil

	if not (v14 and v14.Visible) then
		return
	end

	if not flag then
		Pool.hide(v14)

		return
	end

	Kit.tween(v4, 0.4, { Scale = 0.85 })
	task.delay(0.4, function()
		if not v13 then
			Pool.hide(v14)
		end
	end)
end

local function display(data)
	local v14 = v[data.kind] or v.notice
	local match

	if v11 == nil then
		match = false
	else
		match = v11.scene() == "match"
	end

	v8.BackgroundColor3 = v14.color
	local v15 = v9
	v15.Text = v14.label
	v15.TextColor3 = v14.text
	v6.BackgroundColor3 = v14.color
	v7.BackgroundColor3 = v14.color
	v10.Text = data.text
	local v16 = v5
	local v17 = v4
	v17.Scale = 1
	local v18 = layout(match)
	Pool.show(v16, v18)
	v17.Scale = 0.6
	Kit.tween(v17, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	v13 = {
		id = data.id,
		shownAt = os.clock(),
		life = match and 6 or 9,
		match = match
	}
end

local function step()
	local v14 = v11

	if not v14 then
		return
	end

	local now = os.clock()

	if v13 and now - v13.shownAt >= v13.life then
		hide(true)
	elseif v13 and v13.match and v14.overlayUp and v14.overlayUp() then
		hide(false) -- inferred equivalent call
	end

	local v15 = v12

	if not v15 then
		return
	end

	if v15.untilTime and workspace:GetServerTimeNow() >= v15.untilTime then
		v12 = nil
		return
	end

	if v14.isLoading() or v14.scene() == "none" then
		return
	end

	if v14.scene() == "match" and v14.overlayUp and v14.overlayUp() then
		return
	end

	if v14.scene() == "match" and v14.bannerUp() and now - v15.at < 10 then
		return
	end

	v12 = nil
	display(v15)
end

local NoticeBanner = {}

function NoticeBanner.show(data)
	if typeof(data) ~= "table" or typeof(data.id) ~= "string" then
		return
	end

	if data.kind == "clear" then
		if v12 and v12.id == data.id then
			v12 = nil
		end

		if v13 and v13.id == data.id then
			hide(true)
		end
	else
		if typeof(data.text) ~= "string" or typeof(data.kind) ~= "string" then
			return
		end

		if not v5 then
			build()
		end

		local untilTime = data["until"]
		local v14 = {
			id = data.id,
			kind = data.kind,
			text = data.text,
			at = os.clock(),
			untilTime = 0
		}

		if typeof(untilTime) ~= "number" or untilTime ~= untilTime then
			untilTime = nil
		end

		v14.untilTime = untilTime
		v12 = v14

		step()
	end
end

function NoticeBanner.start(p)
	v11 = p
	RunService.Heartbeat:Connect(step)
end

return NoticeBanner