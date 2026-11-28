local PixelArt = require(script.Parent.Parent.PixelArt)

local v = {
	top = "rbxassetid://127203458607869",
	mid = "rbxassetid://105007958959182",
	bottom = "rbxassetid://89008825950268"
}

local function paintPixelScroll(p)
	p.TopImage = "rbxassetid://127203458607869"
	p.MidImage = "rbxassetid://105007958959182"
	p.BottomImage = "rbxassetid://89008825950268"
	p.ScrollBarImageColor3 = Color3.new(1, 1, 1)
	p.ScrollBarImageTransparency = 0

	if p.ScrollBarThickness > 0 then
		p.ScrollBarThickness = p.ScrollBarThickness <= 4 and 6 or 12
	end
end

local function isRounded(uiCorner): boolean -- 1 equivalent call inferred from this helper
	local cornerRadius = uiCorner.CornerRadius
	return cornerRadius.Scale > 0 or cornerRadius.Offset > 0
end

local function matchStroke(instance)
	local uiStroke = instance:FindFirstChildOfClass("UIStroke")

	if not uiStroke or uiStroke.LineJoinMode ~= Enum.LineJoinMode.Miter then
		return
	end

	local uiCorner = instance:FindFirstChildOfClass("UICorner")
	local v2 = instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox")

	if uiCorner then
		if isRounded(uiCorner) then -- inferred equivalent call
			uiStroke.LineJoinMode = Enum.LineJoinMode.Round
		elseif v2 and uiStroke.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual then
			uiStroke.LineJoinMode = Enum.LineJoinMode.Round
		end
	elseif v2 and uiStroke.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual then
		uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	end
end

return function(className: string, items, items2)
	local instance = Instance.new(className)

	if className == "UIStroke" then
		instance.LineJoinMode = Enum.LineJoinMode.Miter
	end

	local parent = nil

	if items then
		for k, item in items do
			if k == "Parent" then
				parent = item
			else
				instance[k] = item
			end
		end
	end

	if className == "ScrollingFrame" and PixelArt.enabled() then
		instance.TopImage = v.top
		instance.MidImage = v.mid
		instance.BottomImage = v.bottom
		instance.ScrollBarImageColor3 = Color3.new(1, 1, 1)
		instance.ScrollBarImageTransparency = 0

		if instance.ScrollBarThickness > 0 then
			instance.ScrollBarThickness = instance.ScrollBarThickness <= 4 and 6 or 12
		end
	end

	if items2 then
		for _, item in items2 do
			item.Parent = instance
		end

		matchStroke(instance)
	end

	if parent then
		instance.Parent = parent

		if className == "UIStroke" or className == "UICorner" then
			matchStroke(parent)
		end
	end

	return instance
end