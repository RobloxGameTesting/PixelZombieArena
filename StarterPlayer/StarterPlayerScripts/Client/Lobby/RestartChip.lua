local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = require(ReplicatedStorage.Shared.Net)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local Style = require(script.Parent.Parent.UI.Style)
local TopBar = require(script.Parent.Parent.UI.TopBar)

local color = Color3.fromRGB(110, 230, 120)

local v = nil
local flag = false

local RestartChip = {}
RestartChip.__index = RestartChip

function RestartChip.set(value, p)
	if typeof(value) == "number" and value == value then
		v = value
	end

	if p == true then
		flag = false
	end
end

local function clock(p: number)
	local v2 = math.max(0, (math.floor(p)))
	return string.format("%d:%02d", v2 // 60, v2 % 60)
end

function RestartChip.new(p)
	local object = setmetatable({}, RestartChip)
	object.request = Net.get("Request")
	object.slot = TopBar.addSlot("restart", -3)

	if not object.slot then
		return object
	end

	local touch = Kit.isTouch()
	local v2 = Create("TextButton", {
		Name = "RestartChip",
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Visible = false,
		Parent = object.slot
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Create("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }),
		Create("UIStroke", {
			Color = color,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		})
	})

	object.label = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = Style.font.heavy,
		Text = "",
		TextSize = touch and 17 or 18,
		Outline = 1.5,
		Parent = v2
	})

	object.scale = Create("UIScale", { Parent = v2 })
	v2.MouseEnter:Connect(function()
		v2.BackgroundTransparency = 0.15
	end)
	v2.MouseLeave:Connect(function()
		v2.BackgroundTransparency = 0.3
	end)
	v2.Activated:Connect(function()
		if flag or not v then
			return
		end

		flag = true
		Sounds.play("UIClick")
		object.request:FireServer("RestartGo")
		object:refresh()
	end)
	object.button = v2
	object.slot.Visible = false
	local v3 = 0
	table.insert(p.connections, {
		Disconnect = function()
			object:destroy()
		end
	})

	table.insert(p.connections, RunService.Heartbeat:Connect(function(dt: number)
		v3 -= dt

		if v3 <= 0 then
			v3 = 0.25
			object:refresh()
		end
	end))

	object:refresh()
	return object
end

function RestartChip:refresh()
	if not self.button then
		return
	end

	local visible = v ~= nil

	if self.slot.Visible ~= visible then
		self.slot.Visible = visible
	end

	if self.button.Visible ~= visible then
		self.button.Visible = visible

		if visible then
			Kit.popIn(self.scale)
			Sounds.play("Ping")
		end
	end

	if not visible then
		return
	end

	local v2 = v - workspace:GetServerTimeNow()
	local text

	if flag then
		text = "Moving to the new server..."
	else
		local v3 = math.max(0, (math.floor(v2)))
		text = `Update in {string.format("%d:%02d", v3 // 60, v3 % 60)} · Go now`
	end

	if self.label.Text ~= text then
		self.label.Text = text
	end
end

function RestartChip:destroy()
	if self.slot then
		self.slot:Destroy()
		self.slot = nil
	end

	self.button = nil
end

return RestartChip