local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local MerchantClock = require(script.Parent.Parent.MerchantClock)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local MerchantWindow = require(script.Parent.Parent.UI.MerchantWindow)
local Style = require(script.Parent.Parent.UI.Style)
local TopBar = require(script.Parent.Parent.UI.TopBar)

local color = Color3.fromRGB(255, 205, 70)
local color2 = Color3.fromRGB(196, 200, 214)

local MerchantChip = {}
MerchantChip.__index = MerchantChip

function MerchantChip.new(lobbyView)
	local object = setmetatable({}, MerchantChip)
	object.lobbyView = lobbyView
	object.request = Net.get("Request")
	object.slot = TopBar.addSlot("merchant", -2)

	if not object.slot then
		return object
	end

	local touch = Kit.isTouch()
	local v = Create("TextButton", {
		Name = "MerchantChip",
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
		Create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 16) }),
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	object.stroke = Create("UIStroke", {
		Color = color,
		Thickness = 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = v
	})
	local v2 = touch and 30 or 32
	object.icon = MerchantWindow.icon({
		Size = UDim2.fromOffset(v2, v2),
		LayoutOrder = 1,
		Parent = v
	})

	object.label = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = Style.font.heavy,
		Text = "",
		TextSize = touch and 17 or 18,
		Outline = 1.5,
		LayoutOrder = 2,
		Parent = v
	})

	object.scale = Create("UIScale", { Parent = v })
	v.MouseEnter:Connect(function()
		v.BackgroundTransparency = 0.15
	end)
	v.MouseLeave:Connect(function()
		v.BackgroundTransparency = 0.3
	end)
	v.Activated:Connect(function()
		object:press()
	end)
	object.button = v
	object.state = nil
	local v3 = 0
	table.insert(lobbyView.connections, {
		Disconnect = function()
			object:destroy()
		end
	})

	local connections = lobbyView.connections
	local RunService = game:GetService("RunService")
	table.insert(connections, RunService.Heartbeat:Connect(function(dt: number)
		v3 -= dt

		if v3 <= 0 then
			v3 = 0.5
			object:refresh()
		end
	end))

	object:refresh()
	return object
end

function MerchantChip:refresh()
	if not self.button then
		return
	end

	local state, v = MerchantClock.state()
	local visible = state ~= nil
	local openMenu = self.lobbyView:getOpenMenu()

	if self.card and openMenu then
		self:hideCard()
	end

	if self.pending and openMenu and openMenu == self.lobbyView:builtMenu("Merchant") then
		self.pending = nil
	end

	if self.pending and not openMenu then
		local pending = self.pending
		self.pending = nil

		if state == "here" then
			local timeText = MerchantClock.timeText(v)
			self:announce((string.gsub(pending, "Leaves in .+$", `Leaves in {timeText}`)))
			return
		end
	end

	if self.slot and self.slot.Visible ~= visible then
		self.slot.Visible = visible
	end

	if self.button.Visible ~= visible then
		self.button.Visible = visible

		if visible then
			Kit.popIn(self.scale)
		end
	end

	if not visible then
		self.state = nil
		return
	end

	local enabled = state == "here"
	local text = not enabled and "Mystery Merchant · coming soon" or `Mystery Merchant · {MerchantClock.timeText(v)}`

	if self.label.Text ~= text then
		self.label.Text = text
	end

	if self.state ~= state then
		if self.state == "soon" and enabled then
			Kit.popIn(self.scale)
		end

		self.state = state
		self.stroke.Enabled = enabled
		local label = self.label
		local textColor

		if enabled then
			textColor = Color3.new(1, 1, 1)
		else
			textColor = color2
		end

		label.TextColor3 = textColor
		self.icon.Visible = true

		if self.icon:IsA("ImageLabel") then
			self.icon.ImageTransparency = enabled and 0 or 0.35
		end
	end
end

function MerchantChip:press()
	Sounds.play("UIClick")
	self:hideCard()

	if MerchantClock.state() == "here" then
		self.request:FireServer("GoToMerchant")
	end
end

function MerchantChip:announce(pending: string): boolean
	if not (self.button and self.slot and self.slot.Parent) then
		return false
	end

	local openMenu = self.lobbyView:getOpenMenu()

	if openMenu then
		if openMenu ~= nil and openMenu == self.lobbyView:builtMenu("Merchant") then
			pending = nil
		end

		self.pending = pending
		return true
	else
		self.pending = nil
		self:refresh()
		local screenGui = self.slot:FindFirstAncestorWhichIsA("ScreenGui")

		if not (screenGui and self.button.Visible) then
			return false
		end

		self:hideCard()
		local touch = Kit.isTouch()
		local v = Create("TextButton", {
			Name = "MerchantArrive",
			AnchorPoint = Vector2.new(1, 0),
			Size = UDim2.fromOffset(0, touch and 52 or 48),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(22, 20, 34),
			BackgroundTransparency = 0.05,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 30,
			Parent = screenGui
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
			Create("UIStroke", {
				Color = color,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 14) }),
			Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 10),
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		})

		MerchantWindow.icon({
			Size = UDim2.fromOffset(touch and 36 or 34, touch and 36 or 34),
			LayoutOrder = 1,
			ZIndex = 31,
			Parent = v
		})

		Kit.label({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = Style.font.heavy,
			Text = pending,
			TextSize = touch and 18 or 19,
			TextColor3 = color,
			Outline = 1.5,
			LayoutOrder = 2,
			ZIndex = 31,
			Parent = v
		})

		local guiInset = GuiService:GetGuiInset()
		local button = self.button
		v.Position = UDim2.fromOffset(
			button.AbsolutePosition.X + button.AbsoluteSize.X,
			button.AbsolutePosition.Y + button.AbsoluteSize.Y + guiInset.Y + 8
		)

		local create = Create("UIScale", { Parent = v })
		Kit.popIn(create)
		v.Activated:Connect(function()
			self:press()
		end)
		Sounds.play("Ping")
		self.card = v
		task.delay(5, function()
			if self.card == v then
				self:hideCard()
			end
		end)
		return true
	end
end

function MerchantChip:hideCard()
	if self.card then
		self.card:Destroy()
		self.card = nil
	end
end

function MerchantChip:destroy()
	self:hideCard()

	if self.slot then
		self.slot:Destroy()
		self.slot = nil
	end

	self.button = nil
end

return MerchantChip