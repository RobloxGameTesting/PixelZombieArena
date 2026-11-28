local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Create = require(script.Parent.Parent.UI.Create)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Pool = require(script.Parent.Parent.Util.Pool)

local udim = UDim2.fromOffset(-100000, -100000)
local udim2 = UDim2.fromOffset(0, 0)

local color = Color3.new(1, 1, 1)
local color2 = Color3.fromRGB(20, 16, 28)

local color3 = Color3.fromRGB(255, 64, 64)

local Crosshair = {}
Crosshair.__index = Crosshair

local function piece(root, p: number, p2: number, pixel: boolean)
	local v = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(p, p2),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Parent = root
	}
	local v2

	if pixel then
		v2 = { Create("UIStroke", { Color = color2, Thickness = 2 }) }
	else
		v2 = {
			Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Create("UIStroke", { Color = color2, Thickness = 2 })
		}
	end

	return Create("Frame", v, v2)
end

function Crosshair.new()
	local self = setmetatable({}, Crosshair)
	self.gui = Create("ScreenGui", {
		Name = "Crosshair",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 5,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	})

	self.root = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = self.gui
	})

	self.pixel = PixelUi.on()
	self.armLength = self.pixel and 16 or 15
	local v = self.pixel and 6 or 5
	self.arms = {}

	for _, v2 in {
		{ 1, 0 },
		{ -1, 0 },
		{ 0, 1 },
		{ 0, -1 }
	} do
		local v3 = v2[2] == 0

		local root = self.root
		local v4 = if v3 then self.armLength else v
		local v5 = if v3 then v else self.armLength
		local frame = piece(root, v4, v5, self.pixel)

		table.insert(self.arms, { frame = frame, dx = v2[1], dy = v2[2] })
	end

	piece(self.root, 6, 6, self.pixel)
	self.spread = 0
	self.shown = false
	self:placeArms()

	self.hitRoot = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = self.root
	})

	self.hitCells = {}

	for _, v2 in {
		{ 1, 1 },
		{ 1, -1 },
		{ -1, 1 },
		{ -1, -1 }
	} do
		for i = 1, 2 do
			local v3 = (i - 1) * 4 + 15
			local udim3 = UDim2.fromOffset(v2[1] * v3, v2[2] * v3)
			local edge = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = udim3,
				Size = UDim2.fromOffset(10, 10),
				BackgroundColor3 = color2,
				BorderSizePixel = 0,
				ZIndex = 1,
				Parent = self.hitRoot
			})

			local fill = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = udim3,
				Size = UDim2.fromOffset(6, 6),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = self.hitRoot
			})

			table.insert(self.hitCells, { edge = edge, fill = fill, step = i })
		end
	end

	self.hitUntil = 0
	self.hitKill = nil
	self.hitFrames = 0
	return self
end

function Crosshair:hit(flag: boolean)
	if not self.shown then
		return
	end

	local now = os.clock()
	local v = now < self.hitUntil

	if not v and not flag and now < self.hitUntil + 0.06 then
		return
	end

	local v2 = v and self.hitKill == true
	local hitKill = flag or v2
	local hitUntil = self.hitUntil
	self.hitUntil = math.max(hitUntil, now + 0.025)

	if hitKill ~= self.hitKill then
		self.hitKill = hitKill
		local v3 = 2

		for _, hitCell in self.hitCells do
			local v4 = hitCell.step <= v3
			hitCell.edge.BackgroundTransparency = v4 and 0 or 1
			hitCell.fill.BackgroundTransparency = v4 and 0 or 1
			local fill = hitCell.fill
			local backgroundColor = if hitKill then color3 else color
			fill.BackgroundColor3 = backgroundColor
		end
	end

	if not v then
		self.hitFrames = 0
	end

	self.hitShown = true
	Pool.show(self.hitRoot, udim2)
end

function Crosshair:kick(p: number)
	self.spread = math.min(14, self.spread + p * 0.45)
end

function Crosshair:placeArms()
	local v = 8 + self.armLength / 2 + self.spread

	if self.pixel then
		v = math.round(v)
	end

	for _, arm in self.arms do
		arm.frame.Position = UDim2.fromOffset(arm.dx * v, arm.dy * v)
	end
end

function Crosshair:update(p: number, shown: boolean, vector2: Vector2?)
	if shown ~= self.shown then
		self.shown = shown

		if shown then
			Pool.show(self.root)
		else
			Pool.hide(self.root)
		end

		UserInputService.MouseIconEnabled = not shown
	end

	if not shown then
		return
	end

	local v = vector2 or UserInputService:GetMouseLocation()
	self.root.Position = UDim2.fromOffset(v.X, v.Y)

	if self.hitShown then
		self.hitFrames += 1

		if os.clock() >= self.hitUntil and self.hitFrames > 1 then
			self.hitShown = false
			Pool.hide(self.hitRoot, udim)
		end
	end

	if self.spread > 0.05 then
		self.spread *= math.exp(p * -12)

		if self.spread <= 0.05 then
			self.spread = 0
		end

		self:placeArms()
	end
end

function Crosshair.destroy(p)
	UserInputService.MouseIconEnabled = true
	p.gui:Destroy()
end

return Crosshair