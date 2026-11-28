local GuiService = game:GetService("GuiService")

local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local Style = require(script.Parent.Style)

local color = Style.color
local vector2 = Vector2.new(48, 96)

local color2 = Color3.fromRGB(246, 247, 251)
local color3 = Color3.fromRGB(88, 96, 118)

local Pager = {}
Pager.__index = Pager

function Pager.new(parent, data)
	local object = setmetatable({}, Pager)
	object.count = data.count
	object.onShow = data.onShow
	object.autoTime = data.autoTime
	object.at = 1
	object.timer = 0
	object.manual = false
	object.hover = false
	object.dots = {}
	object.connections = {}

	if object.count > 1 then
		local touch = Kit.isTouch()
		local v

		if touch then
			v = Vector2.new(112, 180)
		else
			v = vector2
		end

		local v2 = touch and 72 or 34
		local position = data.position
		local size = data.size
		local zIndex = data.zIndex or 30
		local v3 = not data.inside and 1 or v2 / 2 + 4
		local v4 = Create("Frame", {
			Name = "Pager",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = zIndex,
			Parent = parent
		})

		object.root = v4
		local v5 = touch and 16 or 9

		for _, v6 in { -1, 1 } do
			local parent2 = Create("ImageButton", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(position.X + size.X / 2 + v6 * (size.X / 2 - v3), position.Y + size.Y / 2),
				Size = UDim2.fromOffset(v.X, v.Y),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Image = "",
				ZIndex = zIndex,
				Parent = v4
			})

			local icon = Kit.icon("play", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(v2, v2),
				ZIndex = zIndex,
				Parent = parent2
			})

			if v6 < 0 then
				Kit.flipIcon(icon)
			end

			local create = Create("UIScale", { Parent = icon })
			local function hover(flag: boolean) -- 4 equivalent calls inferred from this helper
				Kit.tween(create, 0.12, {
					Scale = flag and 1.12 or 1
				})
			end
			parent2.MouseEnter:Connect(function()
				hover(true) -- inferred equivalent call
			end)
			parent2.MouseLeave:Connect(function()
				hover(false) -- inferred equivalent call
			end)
			parent2.SelectionGained:Connect(function()
				hover(true) -- inferred equivalent call
			end)
			parent2.SelectionLost:Connect(function()
				hover(false) -- inferred equivalent call
			end)
			parent2.Activated:Connect(function()
				Sounds.play("UIClick")
				create.Scale = 0.88
				Kit.tween(create, 0.2, { Scale = 1.12 }, Enum.EasingStyle.Back)
				object.manual = true
				object:show(object.at + v6, v6)
			end)
		end

		local v6 = touch and 3 or 2
		local count = object.count
		local parent2 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(position.X + size.X / 2, position.Y + 1),
			Size = UDim2.fromOffset(count * v5 + (count - 1) * 6 + v6 * 2, v5 + v6 * 2),
			BackgroundColor3 = color.panelEdge,
			BorderSizePixel = 0,
			ZIndex = zIndex,
			Parent = v4
		})

		for i = 1, count do
			object.dots[i] = Create("Frame", {
				Position = UDim2.fromOffset(v6 + (i - 1) * (v5 + 6), v6),
				Size = UDim2.fromOffset(v5, v5),
				BackgroundColor3 = color3,
				BorderSizePixel = 0,
				ZIndex = zIndex + 1,
				Parent = parent2
			})
		end

		for _, v7 in data.hoverTargets or {} do
			table.insert(object.connections, v7.MouseEnter:Connect(function()
				object.hover = true
			end))

			table.insert(object.connections, v7.MouseLeave:Connect(function()
				object.hover = false
			end))
		end

		object.hoverTargets = data.hoverTargets
	end

	object:show(1, 0)
	return object
end

function Pager:show(p: number, value: number?)
	local v = math.max(self.count, 1)
	local at = (p - 1) % v + 1
	self.at = at
	self.timer = 0

	for k, dot in self.dots do
		local backgroundColor = if k == at then color2 else color3
		dot.BackgroundColor3 = backgroundColor
	end

	if self.onShow then
		self.onShow(at, value or 0)
	end
end

function Pager:update(p: number)
	if not self.autoTime or self.count <= 1 or self.manual or self.hover then
		return
	end

	local selectedObject = GuiService.SelectedObject

	if selectedObject and self.hoverTargets then
		for _, ancestor in self.hoverTargets do
			if selectedObject:IsDescendantOf(ancestor) then
				return
			end
		end
	end

	self.timer += p

	if self.timer >= self.autoTime then
		self:show(self.at + 1, 1)
	end
end

function Pager.destroy(p)
	for _, connection in p.connections do
		connection:Disconnect()
	end

	if p.root then
		p.root:Destroy()
	end
end

return Pager