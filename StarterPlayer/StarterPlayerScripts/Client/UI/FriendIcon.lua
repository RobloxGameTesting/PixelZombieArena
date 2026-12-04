local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local Friends = require(script.Parent.Parent.Friends)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)

local FriendIcon = {}

function FriendIcon.size()
	if Kit.isTouch() then
		return (Vector2.new(60, 40))
	end

	return (Vector2.new(48, 30))
end

function FriendIcon.create(parent, p, p2: string, options)
	local v = options or {}
	local localPlayer = Players.LocalPlayer
	local at = v.at
	local v2 = p2 == "sent"
	local touch = Kit.isTouch()
	local size = FriendIcon.size()

	local parent2 = nil
	local v3 = {
		Size = UDim2.fromOffset(size.X, size.Y),
		AnchorPoint = 0,
		Position = 0,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		ZIndex = 45,
		Parent = 0
	}
	local anchorPoint

	if at then
		anchorPoint = Vector2.new(0.5, 0.5)
	end

	v3.AnchorPoint = anchorPoint
	v3.Position = at

	v3.Parent = parent
	local v4 = Create("Frame", v3)

	local create = Create("UIScale", { Parent = v4 })
	local v5 = touch and 30 or 24

	local function glyph(p3: string, p4: number, color3: Color3, zIndex: number, p5: number)
		return Kit.icon(p3, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, p4 + p5, 0.5, p5),
			Size = UDim2.fromOffset(v5, v5),
			ImageColor3 = color3,
			ZIndex = zIndex,
			Parent = v4
		})
	end

	local v6 = touch and 26 or 22

	local function plus(color3: Color3, zIndex: number, p3: number)
		return Kit.label({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, v5 / 2 + 2 + p3, 0.5, p3),
			Size = UDim2.fromOffset(v6, v6),
			FontFace = font.display,
			Text = "+",
			TextSize = v6 + 4,
			TextColor3 = color3,
			ZIndex = zIndex,
			Parent = v4
		})
	end

	local color3 = Color3.fromRGB(10, 12, 20)
	local v7 = glyph("uiProfile", -5, color3, 46, 2)
	local v8 = glyph("uiProfile", -5, color2, 47, 0)
	local v9 = plus(color3, 46, 2)
	local v10 = plus(color2, 47, 0)

	if v.snap then
		Kit.snapIcon(v7)
		Kit.snapIcon(v8)
	end

	local v11 = { root = v4, enabled = true }
	local function showSent()
		v11.enabled = false
		Kit.setIcon(v8, "check")
		Kit.setIcon(v7, "check")
		v8.Position = UDim2.fromScale(0.5, 0.5)
		v7.Position = UDim2.new(0.5, 2, 0.5, 2)
		v8.ImageTransparency = 0.45
		v10.Visible = false
		v9.Visible = false
	end
	local function sendRequest()
		if not v11.enabled or not p or p == localPlayer then
			return
		end

		if pcall(StarterGui.SetCore, StarterGui, "PromptSendFriendRequest", p) then
			Friends.markSent(p.UserId)
			showSent()
			parent2.Text = "Request sent"

			if v.onSent then
				v.onSent()
			end
		end
	end

	local v12 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = v.hitAt or UDim2.fromScale(0.5, 0.5),
		Size = 0,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		SelectionImageObject = nil,
		ZIndex = 50,
		Parent = 0
	}
	local size2 = v.hit

	if not size2 then
		if touch then
			size2 = UDim2.new(1, 44, 1, 36)
		else
			size2 = UDim2.new(1, 8, 1, 8)
		end
	end

	v12.Size = size2

	v12.Parent = v4
	local face = Create("TextButton", v12)

	v11.face = face
	face.Activated:Connect(function()
		if v11.enabled then
			Sounds.play("UIClick")
		end

		sendRequest()
	end)

	if v2 then
		showSent()
	end

	local label = Kit.label
	local anchorPoint2

	if v.tipBelow then
		anchorPoint2 = Vector2.new(0.5, 0)
	else
		anchorPoint2 = Vector2.new(0.5, 1)
	end

	local position

	if v.tipBelow then
		position = UDim2.new(0.5, 0, 1, 4)
	else
		position = UDim2.new(0.5, 0, 0, -4)
	end

	parent2 = label({
		AnchorPoint = anchorPoint2,
		Position = position,
		Size = UDim2.fromOffset(130, 28),
		FontFace = font.heavy,
		Text = v2 and "Request sent" or "Add Friend",
		TextSize = 18,
		Fit = 12,
		Visible = false,
		ZIndex = 60,
		Parent = v4
	})

	parent2.BackgroundColor3 = Color3.fromRGB(14, 17, 28)
	parent2.BackgroundTransparency = 0.1
	Create("UIStroke", {
		Color = color.panelEdge,
		Thickness = 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent2
	})

	local function hover(visible: boolean) -- 1 equivalent call inferred from this helper
		parent2.Visible = visible
		Kit.tween(create, 0.12, {
			Scale = visible and v11.enabled and 1.18 or 1
		})
	end

	for k, v13 in {
		[face.MouseEnter] = true,
		[face.MouseLeave] = false,
		[face.SelectionGained] = true,
		[face.SelectionLost] = false
	} do
		k:Connect(function()
			hover(v13) -- inferred equivalent call
		end)
	end

	if p and p ~= localPlayer then
		local v13 = Friends.onChanged(function()
			if Friends.status(p.UserId) == "friend" then
				v4.Visible = false
			end
		end)
		v4.Destroying:Once(v13.Disconnect)
	end

	return v11
end

return FriendIcon