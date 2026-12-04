local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local Style = require(script.Parent.Style)

local ResultThumb = {}

local color = Color3.new(1, 1, 1)
local color2 = Color3.fromRGB(18, 20, 30)
local color3 = Color3.fromRGB(15, 17, 25)
local color4 = Color3.fromRGB(74, 84, 104)
local color5 = Color3.fromRGB(120, 131, 154)
local color6 = Color3.fromRGB(47, 55, 72)

local v = {
	"..........dd....",
	".........dHYd...",
	".........dYYd...",
	"........dYYYd...",
	"........dYYYdddd",
	"..dddd.dYYYYYYYd",
	".dBBBddYYYYYYaad",
	".dBBBdYYYYYYYYYd",
	".dBBndYYYYYYYaad",
	".dBnndYYYYYYYYd.",
	".dnnndaYYYYYaad.",
	"..ddddaaaaYYYd..",
	".......dddddd..."
}

local v2 = {
	Y = Color3.fromRGB(255, 216, 74),
	H = Color3.fromRGB(255, 240, 160),
	a = Color3.fromRGB(240, 168, 58),
	B = Color3.fromRGB(0, 153, 219),
	n = Color3.fromRGB(18, 78, 137)
}

local function drawThumb(parent, zIndex: number)
	local result = {}

	for k, v3 in v do
		local v4 = 1

		while v4 <= 16 do
			local kind = v3:sub(v4, v4)
			local v5 = v4

			while v5 < 16 and v3:sub(v5 + 1, v5 + 1) == kind do
				v5 += 1
			end

			if kind ~= "." then
				local v6 = {
					Position = UDim2.fromScale((v4 - 1) / 16, (k - 1) / 13),
					Size = UDim2.fromScale((v5 - v4 + 1) / 16, 1 / 13),
					BackgroundColor3 = 0,
					BorderSizePixel = 0,
					ZIndex = 0,
					Parent = 0
				}
				local backgroundColor

				if kind == "d" then
					backgroundColor = color2
				else
					backgroundColor = color
				end

				v6.BackgroundColor3 = backgroundColor

				v6.ZIndex = zIndex
				v6.Parent = parent
				local v7 = { kind = kind, frame = Create("Frame", v6) }
				table.insert(result, v7)
			end

			v4 = v5 + 1
		end
	end

	return result
end

function ResultThumb.gold(parent, zIndex: number)
	local sprite = PixelUi.sprite("fx_thumb_pop")
	local v3 = sprite and sprite.frames[3]

	if not v3 then
		return Kit.icon("thumbUp", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = zIndex,
			Parent = parent
		})
	end

	local image = PixelUi.image("fx_thumb_pop", { ZIndex = zIndex, Parent = parent })
	image.Size = UDim2.fromScale(1, 1)
	image.ImageRectOffset = Vector2.new(v3[1] + 3, v3[2] + 3)
	image.ImageRectSize = Vector2.new(16, 13)
	return image
end

function ResultThumb.fitArt(instance, p, p2: number, p3: number)
	local function fit() -- 1 equivalent call inferred from this helper
		local x = instance.AbsoluteSize.X

		if x <= 0 then
			return
		end

		local v3 = math.max(1, (math.floor(x * p3 / 16))) * p2 / x
		p.Size = UDim2.fromOffset(16 * v3, 13 * v3)
	end
	instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit() -- inferred equivalent call
end

function ResultThumb.create(parent, p: number, p2: number, callback)
	local touch = Kit.isTouch()
	local v3 = Create("Frame", {
		Name = "Thumb",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(p, p2 - 26),
		Size = UDim2.fromOffset(52, 52),
		BackgroundColor3 = color3,
		BorderSizePixel = 0,
		ZIndex = 44,
		Parent = parent
	})

	local create = Create("UIScale", { Parent = v3 })
	local function block(p3: number, p4: number, zIndex: number, color7: Color3)
		return Create("Frame", {
			Position = UDim2.fromOffset(3, p3),
			Size = UDim2.new(1, -6, 0, p4),
			BackgroundColor3 = color7,
			BorderSizePixel = 0,
			ZIndex = zIndex,
			Parent = v3
		})
	end

	local v4 = block(3, 46, 45, color4)
	local v5 = block(3, 3, 46, color5)
	local v6 = block(43, 6, 46, color6)
	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -2),
		BackgroundTransparency = 1,
		ZIndex = 47,
		Parent = v3
	})
	local v7 = 0.78
	local v8 = 52
	local function fit()
		local x = v3.AbsoluteSize.X

		if x <= 0 then
			return
		end

		local v9 = math.max(1, (math.floor(x * v7 / 16))) * v8 / x
		parent2.Size = UDim2.fromOffset(16 * v9, 13 * v9)
	end
	v3:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	local x = v3.AbsoluteSize.X

	if not (x <= 0) then
		local v9 = math.max(1, (math.floor(x * 0.78 / 16))) * 52 / x
		parent2.Size = UDim2.fromOffset(16 * v9, 13 * v9)
	end

	local v9 = drawThumb(parent2, 47)
	local label = Kit.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(84, 28),
		FontFace = Style.font.heavy,
		Text = "Left",
		TextSize = 22,
		TextColor3 = Style.color.textDim,
		Outline = 2,
		Visible = false,
		ZIndex = 49,
		Parent = v3
	})

	local label2 = Kit.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -6),
		Size = UDim2.fromOffset(176, 28),
		FontFace = Style.font.heavy,
		Text = "Give a thumbs up",
		TextSize = 18,
		Fit = 12,
		Visible = false,
		ZIndex = 60,
		Parent = v3
	})

	label2.BackgroundColor3 = Color3.fromRGB(14, 17, 28)
	label2.BackgroundTransparency = 0.1
	Create("UIStroke", {
		Color = Style.color.panelEdge,
		Thickness = 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = label2
	})

	local v10 = {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, touch and 0 or 4),
		Size = 0,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 52,
		Parent = 0
	}
	local size

	if touch then
		size = UDim2.fromOffset(94, 94)
	else
		size = UDim2.fromOffset(60, 60)
	end

	v10.Size = size

	v10.Parent = v3
	local hit = Create("TextButton", v10)

	local v11 = { root = v3, hit = hit, state = "" }
	function v11.set(state: string)
		if v11.state == state then
			return
		end

		v11.state = state
		local v12 = state == "gave"
		local backgroundTransparency = not v12 and state ~= "can" and 0.55 or 0

		for _, v13 in { v3, v4, v5, v6 } do
			v13.BackgroundTransparency = backgroundTransparency
		end

		for _, v13 in v9 do
			if v13.kind ~= "d" then
				local frame = v13.frame
				local backgroundColor

				if v12 then
					backgroundColor = v2[v13.kind]
				else
					backgroundColor = color
				end

				frame.BackgroundColor3 = backgroundColor
			end

			v13.frame.BackgroundTransparency = backgroundTransparency
		end

		label.Visible = state == "left"

		if state ~= "can" then
			label2.Visible = false
		end
	end

	function v11.pop()
		create.Scale = 1.35
		Kit.tween(create, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	local function hover(visible: boolean)
		if visible then
			if v11.state == "can" then
				visible = not touch
			else
				visible = false
			end
		end

		label2.Visible = visible
	end
	hit.MouseEnter:Connect(function()
		label2.Visible = v11.state == "can" and not touch
	end)
	hit.MouseLeave:Connect(function()
		label2.Visible = false
	end)
	hit.SelectionGained:Connect(function()
		label2.Visible = v11.state == "can" and not touch
	end)
	hit.SelectionLost:Connect(function()
		label2.Visible = false
	end)
	hit.Activated:Connect(function()
		Sounds.play("UIClick")
		callback()
	end)
	return v11
end

function ResultThumb.plus(parent, p: number, p2: number, p3: number)
	local parent2 = Create("Frame", {
		Name = "ThumbPlus",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(p + 8, p2),
		Size = UDim2.fromOffset(104, 44),
		BackgroundTransparency = 1,
		ZIndex = 43,
		Parent = parent
	})

	local create = Create("UIScale", { Scale = 0.4, Parent = parent2 })
	local parent3 = Create("Frame", {
		Size = UDim2.fromOffset(44, 44),
		BackgroundTransparency = 1,
		ZIndex = 43,
		Parent = parent2
	})

	local create2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		ZIndex = 43,
		Parent = parent3
	})
	local v3 = 1
	local v4 = 44
	local function fit()
		local x = parent3.AbsoluteSize.X

		if x <= 0 then
			return
		end

		local v5 = math.max(1, (math.floor(x * v3 / 16))) * v4 / x
		create2.Size = UDim2.fromOffset(16 * v5, 13 * v5)
	end
	parent3:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	local x = parent3.AbsoluteSize.X

	if not (x <= 0) then
		local v5 = math.max(1, (math.floor(x * 1 / 16))) * 44 / x
		create2.Size = UDim2.fromOffset(16 * v5, 13 * v5)
	end

	local gold = ResultThumb.gold(create2, 43)
	local label = Kit.label({
		Position = UDim2.fromOffset(48, 0),
		Size = UDim2.fromOffset(56, 44),
		FontFace = Style.font.display,
		Text = `+{p3}`,
		TextSize = 32,
		TextColor3 = Color3.fromRGB(255, 216, 74),
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = 2.5,
		ZIndex = 43,
		Parent = parent2
	})

	Kit.tween(create, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
	Kit.tween(parent2, 1.5, {
		Position = UDim2.fromOffset(p + 8, p2 - 10)
	})
	task.delay(1.2, function()
		if parent2.Parent then
			Kit.tween(gold, 0.3, { ImageTransparency = 1 })
			Kit.tween(label, 0.3, { TextTransparency = 1 })
			local uiStroke = label:FindFirstChildOfClass("UIStroke")

			if uiStroke then
				Kit.tween(uiStroke, 0.3, { Transparency = 1 })
			end
		end
	end)
	task.delay(1.5, function()
		parent2:Destroy()
	end)
	return parent2
end

return ResultThumb