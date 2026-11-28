local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local ClassBackgrounds = require(script.Parent.ClassBackgrounds)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Create = require(script.Parent.Create)
local PixelUi = require(script.Parent.PixelUi)

local FullScreen = {}

local color = Color3.fromRGB(150, 150, 165)

local object = setmetatable({}, { __mode = "k" })

local function fitBack(instance)
	local v = object[instance]
	local size = v and v.size
	local parent = instance.Parent
	local layerCollector = instance:FindFirstAncestorWhichIsA("LayerCollector")

	if not (size and parent and parent:IsA("GuiBase2d") and layerCollector) then
		return
	end

	local absoluteSize = layerCollector.AbsoluteSize

	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return
	end

	local v2 = math.max(1, (math.ceil(math.max(absoluteSize.X / size.X, absoluteSize.Y / size.Y) - 1e-6)))
	local v3 = size.X * v2
	local v4 = size.Y * v2
	local v5 = layerCollector.AbsolutePosition + absoluteSize / 2 - Vector2.new(v3, v4) / 2 - parent.AbsolutePosition
	instance.AnchorPoint = Vector2.zero
	instance.Position = UDim2.fromOffset(math.round(v5.X), (math.round(v5.Y)))
	instance.Size = UDim2.fromOffset(v3, v4)
end

local function hookBack(instance)
	if object[instance] then
		return object[instance]
	end

	local v = {
		size = nil,
		home = { instance.Position, instance.Size }
	}
	object[instance] = v
	local function refit()
		if v.size then
			fitBack(instance)
		end
	end
	local layerCollector = instance:FindFirstAncestorWhichIsA("LayerCollector")

	if layerCollector then
		layerCollector:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
		layerCollector:GetPropertyChangedSignal("AbsolutePosition"):Connect(refit)
	end

	local parent = instance.Parent

	if parent and parent:IsA("GuiBase2d") then
		parent:GetPropertyChangedSignal("AbsolutePosition"):Connect(refit)
	end

	return v
end

local object2 = setmetatable({}, { __mode = "k" })

local heartbeatConnection = nil

local function imageReady(p) -- 2 equivalent calls inferred from this helper
	if p.IsLoaded then
		return true
	end

	local success, assetFetchStatus = pcall(ContentProvider.GetAssetFetchStatus, ContentProvider, p.Image)
	return success and assetFetchStatus == Enum.AssetFetchStatus.Success
end

local function pollFades()
	local now = os.clock()
	local v = false

	for instance, v2 in object2 do
		if not v2.waiting then
			continue
		end

		if instance.Parent then
			if imageReady(instance) or now - v2.since > 10 then -- inferred equivalent call
				v2.waiting = false
				v2.tween = TweenService:Create(
					instance,
					TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ ImageTransparency = v2.target }
				)

				v2.tween:Play()
			else
				v = true
			end
		else
			v2.waiting = false
		end
	end

	if not v and heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
end

function FullScreen:fadeIn(p: number): boolean
	local v = object2[self]

	if not v then
		v = {
			target = p,
			image = self.Image,
			waiting = false,
			since = 0,
			tween = nil
		}
		object2[self] = v
	end

	v.target = p
	v.image = self.Image

	if self.Image ~= "" and not imageReady(self) then -- inferred equivalent call
		if v.tween then
			v.tween:Cancel()
			v.tween = nil
		end

		v.waiting = true
		v.since = os.clock()
		self.ImageTransparency = math.max(p, 0.99)

		if not heartbeatConnection then
			heartbeatConnection = RunService.Heartbeat:Connect(pollFades)
		end

		return true
	end

	if v.waiting then
		self.ImageTransparency = p
	end

	v.waiting = false
	return false
end

function FullScreen:paintBack(p: string)
	local v = hookBack(self)
	local v2 = ClassBackgrounds.of(p)

	if v2 then
		self.Image = `rbxassetid://{v2.image}`
		self.ImageRectOffset = Vector2.zero
		self.ImageRectSize = Vector2.zero
		self.ResampleMode = Enum.ResamplerMode.Pixelated
		self.ImageColor3 = color
		FullScreen.fadeIn(self, 0)

		if v2.w and v2.h then
			self.ScaleType = Enum.ScaleType.Stretch
			v.size = Vector2.new(v2.w, v2.h)
			fitBack(self)
		else
			v.size = nil
			local position = v.home[1]
			local size = v.home[2]
			self.Position = position
			self.Size = size
			self.ScaleType = Enum.ScaleType.Crop
		end

		return true
	else
		v.size = nil
		local position = v.home[1]
		local size = v.home[2]
		self.Position = position
		self.Size = size
		self.ImageColor3 = Color3.new(1, 1, 1)
		local art = PixelUi.art(self, `class_{p}_bg`, Enum.ScaleType.Crop)
		FullScreen.fadeIn(self, 0)
		return art
	end
end

function FullScreen.layer(name: string, instance, connections)
	local parent = Create("ScreenGui", {
		Name = name,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ScreenInsets = Enum.ScreenInsets.None,
		ClipToDeviceSafeArea = false,
		DisplayOrder = (instance.DisplayOrder or 12) - 1,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	})

	local create = Create("Frame", {
		Name = "Safe",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = parent
	})

	local function place()
		local v = instance.AbsolutePosition - parent.AbsolutePosition
		local absoluteSize = instance.AbsoluteSize

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		create.Position = UDim2.fromOffset(math.round(v.X), (math.round(v.Y)))
		create.Size = UDim2.fromOffset(math.round(absoluteSize.X), (math.round(absoluteSize.Y)))
	end

	for _, v in {
		instance:GetPropertyChangedSignal("AbsoluteSize"),
		instance:GetPropertyChangedSignal("AbsolutePosition"),
		parent:GetPropertyChangedSignal("AbsoluteSize"),
		parent:GetPropertyChangedSignal("AbsolutePosition")
	} do
		table.insert(connections, v:Connect(place))
	end

	instance.Destroying:Connect(function()
		parent:Destroy()
	end)
	place()
	return create, parent
end

function FullScreen.backdrop(parent, zIndex: number)
	local parent2 = Create("Frame", {
		Name = "Backdrop",
		Position = UDim2.fromOffset(-400, -400),
		Size = UDim2.new(1, 800, 1, 800),
		BackgroundColor3 = Color3.fromRGB(14, 12, 22),
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Parent = parent
	})

	local create = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		BackgroundTransparency = 0,
		ZIndex = zIndex,
		Parent = parent2
	}, { Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.78),
				NumberSequenceKeypoint.new(1, 1)
			})
		}) })

	local create2 = Create("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		Visible = false,
		ZIndex = zIndex,
		Parent = parent2
	})

	Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0.4),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Parent = parent2
	}, { Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.35) }) })

	return {
		setClass = function(p: string)
			local class = Classes[p]
			local v = class and Guns.rarities[class.rarity]
			local color2 = class and class.color or v and v.color or Color3.fromRGB(120, 120, 140)
			local visible = FullScreen.paintBack(create2, p)
			create2.Visible = visible
			create.Visible = not visible
			create.BackgroundColor3 = color2
			parent2.BackgroundColor3 = Color3.fromRGB(10, 9, 16):Lerp(color2, 0.12)
		end
	}
end

return FullScreen