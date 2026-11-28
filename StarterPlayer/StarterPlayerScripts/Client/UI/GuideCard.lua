local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local Shapes = require(script.Parent.Parent.Shapes)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font

local vector2 = Vector2.new(30, 24)

local GuideCard = {}
GuideCard.__index = GuideCard

function GuideCard.new(parent, options)
	local v = options or {}
	local self = setmetatable({}, GuideCard)
	local phone = v.Phone == true
	local width = v.Width or 640
	local zIndex = v.ZIndex or 20
	self.time = 0
	self.root = Kit.panel({
		Name = "GuideCard",
		AnchorPoint = v.AnchorPoint or Vector2.new(0.5, 0),
		Position = v.Position or UDim2.new(0.5, 0, 0, 80),
		Size = UDim2.fromOffset(width, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = zIndex,
		Visible = false,
		Parent = parent
	})

	self.scale = Create("UIScale", { Parent = self.root })

	local v2 = PixelUi.on()
	local v3 = not v2 and 0 or 2 * PixelUi.ART_SCALE
	local v4 = not v2 and 8 or 3 * PixelUi.ART_SCALE
	local v5 = v3 + v4
	self.stripe = Create("Frame", {
		Position = UDim2.fromOffset(v3, v3),
		Size = UDim2.new(0, v4, 1, -v3 * 2),
		BackgroundColor3 = color.guide,
		BorderSizePixel = 0,
		ZIndex = zIndex + 1,
		Parent = self.root
	})

	local parent2 = Create("Frame", {
		Position = UDim2.fromOffset(v5, 0),
		Size = UDim2.new(1, -v5, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = zIndex + 1,
		Parent = self.root
	}, {
		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 16),
			PaddingRight = UDim.new(0, 16),
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 14)
		}),
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 16),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	self.keys = Create("Frame", {
		Size = UDim2.fromOffset(0, 51),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = zIndex + 1,
		Parent = parent2
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	self.icon = Kit.icon("diamond", {
		Size = UDim2.fromOffset(64, 64),
		LayoutOrder = 2,
		ZIndex = zIndex + 1,
		Visible = false,
		Parent = parent2
	})

	local parent3 = Create("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		ZIndex = zIndex + 1,
		Parent = parent2
	}, {
		Create("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
		Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder })
	})

	self.title = Kit.label({
		Size = UDim2.new(1, 0, 0, phone and 44 or 34),
		FontFace = font.display,
		TextSize = phone and 40 or 30,
		Fit = phone and 40 or 22,
		TextColor3 = color.wave,
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = 2,
		LayoutOrder = 1,
		ZIndex = zIndex + 1,
		Parent = parent3
	})

	self.text = Kit.label({
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		FontFace = font.bold,
		TextSize = phone and 40 or 20,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 2,
		ZIndex = zIndex + 1,
		Parent = parent3
	})

	self.zIndex = zIndex
	self.badges = {}
	return self
end

function GuideCard.show(data, data2)
	for _, badge in data.badges do
		badge:Destroy()
	end

	table.clear(data.badges)

	for k, v in data2.keys or {} do
		local v2

		if typeof(v) == "string" then
			v2 = v
		end

		local keyBadge = Kit.keyBadge
		local v3 = {
			Size = UDim2.fromOffset(v2 and #v2 > 3 and 98 or v2 and #v2 > 1 and 72 or 46, 46),
			TextSize = 26,
			LayoutOrder = k,
			ZIndex = data.zIndex + 2,
			Parent = data.keys
		}

		if v2 then
			v = nil
		end

		local v4 = keyBadge(v2, v3, v)

		table.insert(data.badges, v4)
	end

	data.keys.Visible = #data.badges > 0
	local icon = data.icon
	icon.Visible = data2.icon ~= nil and #data.badges == 0

	if data2.icon then
		Kit.setIcon(data.icon, data2.icon)
	end

	local color2 = data2.color or color.wave
	data.title.Text = data2.title or ""
	data.title.TextColor3 = color2
	local stripe = data.stripe
	local backgroundColor

	if data2.color then
		backgroundColor = data2.color
	else
		backgroundColor = color.guide
	end

	stripe.BackgroundColor3 = backgroundColor
	data.text.Text = data2.text or ""
	data.text.Visible = data.text.Text ~= ""
	data.root.Visible = true
	data.scale.Scale = 0.6
	Kit.tween(data.scale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
end

function GuideCard.bump(p)
	if not p.root.Visible then
		return
	end

	p.scale.Scale = 1.08
	Kit.tween(p.scale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
end

function GuideCard.hide(p)
	p.root.Visible = false
end

function GuideCard.isVisible(p)
	return p.root.Visible
end

function GuideCard:update(p: number)
	if not self.root.Visible then
		return
	end

	self.time += p

	for k, badge in self.badges do
		local v = math.max(0, (math.sin(self.time * 6 - k * 0.6))) * 5
		badge.Position = UDim2.fromOffset(0, -v)
	end
end

local function uiScaleOf(p)
	local parent = p.Parent
	local v = 1

	while parent and not parent:IsA("LayerCollector") do
		local uiScale = parent:FindFirstChildOfClass("UIScale")

		if uiScale then
			v *= uiScale.Scale
		end

		parent = parent.Parent
	end

	return v
end

local function setBars(state, scale: number)
	if scale <= 0 or math.abs(scale - state.scale) < 0.01 then
		return
	end

	state.scale = scale
	local v = math.ceil((math.max(6, 4 / scale)))
	local v2 = math.ceil((math.max(3, 2 / scale)))
	local green = state.green
	local dark = state.dark

	local v3 = green[1]
	local v4 = green[1]
	local udim = UDim2.new(1, 0, 0, v)
	local udim2 = UDim2.fromOffset(0, 0)
	v3.Size = udim
	v4.Position = udim2
	local v5 = green[2]
	local v6 = green[2]
	local v7 = green[2]
	local vector2_2 = Vector2.new(0, 1)
	local udim3 = UDim2.new(1, 0, 0, v)
	local udim4 = UDim2.fromScale(0, 1)
	v5.AnchorPoint = vector2_2
	v6.Size = udim3
	v7.Position = udim4

	local v8 = green[3]
	local v9 = green[3]
	local udim5 = UDim2.new(0, v, 1, 0)
	local udim6 = UDim2.fromOffset(0, 0)
	v8.Size = udim5
	v9.Position = udim6
	local v10 = green[4]
	local v11 = green[4]
	local v12 = green[4]
	local vector2_3 = Vector2.new(1, 0)
	local udim7 = UDim2.new(0, v, 1, 0)
	local udim8 = UDim2.fromScale(1, 0)
	v10.AnchorPoint = vector2_3
	v11.Size = udim7
	v12.Position = udim8

	local v13 = dark[1]
	local v14 = dark[1]
	local udim9 = UDim2.new(1, v2 * 2, 0, v2)
	local udim10 = UDim2.fromOffset(-v2, -v2)
	v13.Size = udim9
	v14.Position = udim10
	local v15 = dark[2]
	local v16 = dark[2]
	local udim11 = UDim2.new(1, v2 * 2, 0, v2)
	local udim12 = UDim2.new(0, -v2, 1, 0)
	v15.Size = udim11
	v16.Position = udim12
	local v17 = dark[3]
	local v18 = dark[3]
	local udim13 = UDim2.new(0, v2, 1, 0)
	local udim14 = UDim2.fromOffset(-v2, 0)
	v17.Size = udim13
	v18.Position = udim14
	local v19 = dark[4]
	local v20 = dark[4]
	local udim15 = UDim2.new(0, v2, 1, 0)
	local udim16 = UDim2.fromScale(1, 0)
	v19.Size = udim15
	v20.Position = udim16
end
function GuideCard.highlight(parent, color2: Color3?, value: string?, value2: number?, value3: number?, flag: boolean?, flag2: boolean?)
	local backgroundColor = color2 or color.guide
	local v = value2 or 0
	local v2 = flag and 2 or 1
	local v3 = vector2 * v2

	local v4 = (value3 or 10) + 10
	local parent2 = Create("Frame", {
		Name = "Highlight",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, v4, 1, v4),
		BackgroundTransparency = 1,
		ZIndex = 30,
		Parent = parent
	})

	local v5 = nil
	local v6 = nil
	local v7 = PixelUi.on()

	if v7 and flag2 then
		local v8 = PixelUi.ART_SCALE * v2
		local v9 = math.round((parent.Size.X.Offset + v4) / v8)
		local v10 = v9 / 2 - 1
		v6 = PixelUi.shape(parent2, v9, v9, function(p, p2): boolean
			local v11 = math.sqrt((p + 0.5 - v9 / 2) ^ 2 + (p2 + 0.5 - v9 / 2) ^ 2)
			return v11 <= v10 and v10 - 2 < v11
		end, backgroundColor, color.panelEdge, v8, 30)
		v6.AnchorPoint = Vector2.new(0.5, 0.5)
		v6.Position = UDim2.fromScale(0.5, 0.5)
	else
		v5 = { green = {}, dark = {}, scale = -1 }

		for i = 1, 4 do
			v5.dark[i] = Create("Frame", {
				BackgroundColor3 = color.panelEdge,
				BorderSizePixel = 0,
				Parent = parent2
			})
			v5.green[i] = Create("Frame", {
				BackgroundColor3 = backgroundColor,
				BorderSizePixel = 0,
				Parent = parent2
			})
		end

		setBars(v5, uiScaleOf(parent2))
	end

	local v8 = value or "top"
	local v9

	if v8 == "none" then
		v9 = nil
	else
		v9 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 0, -6),
			Size = UDim2.fromOffset(v3.X + v2 * 8, v3.Y + v2 * 8),
			BackgroundTransparency = 1,
			ZIndex = 31,
			Parent = parent2
		})

		if v7 then
			local arrowDown = PixelUi.arrowDown(v9, backgroundColor, color.panelEdge, PixelUi.ART_SCALE * v2, 31)
			arrowDown.AnchorPoint = Vector2.new(0.5, 1)
			arrowDown.Position = UDim2.fromScale(0.5, 1)
		else
			local midpoint = (v3.X + v2 * 8) / 2
			Shapes.isosceles(v9, midpoint, 0, v3.X + v2 * 8, -(v3.Y + v2 * 8), color.panelEdge, {
				z = 31
			})
			Shapes.isosceles(v9, midpoint, v2 * 3, v3.X, -v3.Y, backgroundColor, { z = 32 })
		end

		if v8 ~= "top" then
			v9.AnchorPoint = Vector2.new(0.5, 0.5)
			v9.Rotation = v8 == "right" and 90 or -90
		end
	end

	local v10 = -1
	local v11 = 0
	return {
		update = function(p: number)
			if not parent2.Visible then
				return
			end

			if v5 and v11 <= p then
				v11 = p + 0.25
				setBars(v5, uiScaleOf(parent2))
			end

			local v12 = math.sin(p * 5) * 0.5 + 0.5

			if v6 then
				local backgroundTransparency = math.round((1 - v12) * 0.6 / 0.1) * 0.1

				if backgroundTransparency ~= v10 then
					v10 = backgroundTransparency

					for _, frame in v6:GetChildren() do
						if frame:IsA("Frame") and frame.Name == "Fill" then
							frame.BackgroundTransparency = backgroundTransparency
						end
					end
				end
			else
				local v13 = v12 * 14
				parent2.Size = UDim2.new(1, v4 + v13, 1, v4 + v13)
			end

			if not v9 then
				return
			end

			local v13 = math.abs((math.sin(p * 6))) * 8 * v2 + v

			if v8 == "right" then
				v9.Position = UDim2.new(1, v3.Y + v2 * 4 + v13, 0.5, 0)
			elseif v8 == "left" then
				v9.Position = UDim2.new(0, -(v3.Y + v2 * 4 + v13), 0.5, 0)
			else
				v9.Position = UDim2.new(0.5, 0, 0, -6 - v13)
			end
		end,
		setVisible = function(visible: boolean)
			parent2.Visible = visible
		end,
		destroy = function()
			parent2:Destroy()
		end
	}
end

function GuideCard.spotlight(instance, items)
	local parent = Create("Frame", {
		Name = "Spotlight",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 1000,
		Parent = instance
	})

	local v = {}
	local v2 = false
	local function rebuild()
		for _, v3 in v do
			v3:Destroy()
		end

		table.clear(v)
		local absolutePosition = instance.AbsolutePosition
		local vector2_2 = Vector2.new(math.ceil(instance.AbsoluteSize.X), (math.ceil(instance.AbsoluteSize.Y)))

		local v3 = { 0, vector2_2.X }
		local v4 = { 0, vector2_2.Y }
		local v5 = {}

		for _, item in items do
			local target = item.target

			if not (target.Parent and target.Visible) then
				continue
			end

			local pad = item.pad or { 10, 10, 10, 10 }
			local v6 = target.AbsolutePosition - absolutePosition

			local v7 = {
				math.clamp(math.round(v6.X - pad[1]), 0, vector2_2.X),
				math.clamp(math.round(v6.Y - pad[2]), 0, vector2_2.Y),
				math.clamp(math.round(v6.X + target.AbsoluteSize.X + pad[3]), 0, vector2_2.X),
				(math.clamp(math.round(v6.Y + target.AbsoluteSize.Y + pad[4]), 0, vector2_2.Y))
			}

			table.insert(v5, v7)
			table.insert(v3, v7[1])
			table.insert(v3, v7[3])
			table.insert(v4, v7[2])
			table.insert(v4, v7[4])
		end

		table.sort(v3)
		table.sort(v4)

		for i = 1, #v3 - 1 do
			for j = 1, #v4 - 1 do
				local v6 = v3[i]
				local v7 = v3[i + 1]
				local v8 = v4[j]
				local v9 = v4[j + 1]

				if not (v6 < v7 and v8 < v9) then
					continue
				end

				local midpoint = (v6 + v7) / 2
				local midpoint2 = (v8 + v9) / 2
				local v10 = false

				for _, v11 in v5 do
					if v11[1] < midpoint and midpoint < v11[3] and v11[2] < midpoint2 and midpoint2 < v11[4] then
						v10 = true
						break
					end
				end

				if v10 then
					continue
				end

				local create = Create("Frame", {
					Position = UDim2.fromOffset(v6, v8),
					Size = UDim2.fromOffset(v7 - v6, v9 - v8),
					BackgroundColor3 = Color3.new(0, 0, 0),
					BackgroundTransparency = v2 and 0.45 or 1,
					BorderSizePixel = 0,
					Active = false,
					Selectable = false,
					ZIndex = 1000,
					Parent = parent
				})

				table.insert(v, create)

				if not v2 then
					Kit.tween(create, 0.25, { BackgroundTransparency = 0.45 })
				end
			end
		end

		v2 = true
	end
	local connections = {}
	local flag = false
	local function schedule()
		if flag then
			return
		end

		flag = true
		task.defer(function()
			flag = false

			if parent.Parent then
				rebuild()
			end
		end)
	end
	table.insert(connections, instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(schedule))

	for _, item in items do
		for _, propertyName in { "AbsolutePosition", "AbsoluteSize", "Visible" } do
			table.insert(connections, item.target:GetPropertyChangedSignal(propertyName):Connect(schedule))
		end
	end

	rebuild()
	return {
		destroy = function()
			for _, connection in connections do
				connection:Disconnect()
			end

			parent:Destroy()
		end
	}
end

return GuideCard