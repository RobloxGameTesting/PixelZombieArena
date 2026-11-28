local Players = game:GetService("Players")

local Create = require(script.Parent.UI.Create)
local Fx = require(script.Parent.Fx)

local v = {
	"Ground",
	"Decals",
	"Shade",
	"Marks",
	"Aura",
	"Structures",
	"Night",
	"Enemies",
	"Players",
	"Projectiles",
	"Effects",
	"Text"
}

local v2 = { Ground = true, Decals = true, Shade = true }

local View = {}
View.__index = View

local function createScreenGui(name: string, displayOrder: number, ignoreGuiInset: boolean, playerGui, flag: boolean?)
	local screenInsets

	if flag then
		screenInsets = Enum.ScreenInsets.None
	end

	local safeAreaCompatibility

	if flag then
		safeAreaCompatibility = Enum.SafeAreaCompatibility.None
	end

	return Create("ScreenGui", {
		Name = name,
		DisplayOrder = displayOrder,
		IgnoreGuiInset = ignoreGuiInset,
		ScreenInsets = screenInsets,
		SafeAreaCompatibility = safeAreaCompatibility,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = playerGui
	})
end

function View.new(p)
	local object = setmetatable({}, View)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	object.groundGui = createScreenGui("GameGround", -1, true, playerGui, true)
	object.gameGui = createScreenGui("GameView", 0, true, playerGui, true)
	object.hudGui = Create("ScreenGui", {
		Name = "Hud",
		DisplayOrder = 1,
		IgnoreGuiInset = false,
		ScreenInsets = nil,
		SafeAreaCompatibility = nil,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = playerGui
	})
	object.menuGui = Create("ScreenGui", {
		Name = "Menus",
		DisplayOrder = 2,
		IgnoreGuiInset = true,
		ScreenInsets = nil,
		SafeAreaCompatibility = nil,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = playerGui
	})

	object.background = Create("Frame", {
		Name = "Background",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(38, 46, 38),
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = object.groundGui
	})

	object.groundWorld = Create("Frame", {
		Name = "World",
		Size = UDim2.fromOffset(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = object.groundGui
	})

	object.groundScale = Create("UIScale", { Parent = object.groundWorld })
	object.world = Create("Frame", {
		Name = "World",
		Size = UDim2.fromOffset(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = object.gameGui
	})

	object.uiScale = Create("UIScale", { Parent = object.world })
	local v3 = not (p and p.vignette) and 0.4 or p.vignette

	if v3 < 1 then
		Fx.vignette(object.gameGui, v3, 3)
	end

	object.layers = {}

	for k, name in v do
		local layers = object.layers
		local v4 = {
			Name = name,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = k,
			Parent = 0
		}
		local parent

		if v2[name] then
			parent = object.groundWorld
		else
			parent = object.world
		end

		v4.Parent = parent
		layers[name] = Create("Frame", v4)
	end

	object.scale = 1
	object.cameraX = 0
	object.cameraY = 0
	object:updateScale()
	object.resizeConnection = object.gameGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		object:updateScale()
		object:setCamera(object.cameraX, object.cameraY)
	end)

	return object
end

function View.setBackgroundColor(p, backgroundColor: Color3)
	p.background.BackgroundColor3 = backgroundColor
end

function View:readScreenSize()
	local screenSize = self.gameGui.AbsoluteSize

	if screenSize.X <= 0 or screenSize.Y <= 0 then
		screenSize = workspace.CurrentCamera.ViewportSize
	end

	return screenSize
end

function View:getScreenSize()
	return self.screenSize
end

function View:updateScale()
	local screenSize = self:readScreenSize()
	self.screenSize = screenSize
	self.scale = math.sqrt(screenSize.X * screenSize.Y / 921600)
	self.uiScale.Scale = self.scale
	self.groundScale.Scale = self.scale

	if self.underScale then
		self.underScale.Scale = self.scale
	end
end

function View:underWorld()
	if self.underFrame then
		return self.underFrame
	end

	local parent = self.groundGui.Parent
	self.underGui = Create("ScreenGui", {
		Name = "GameUnder",
		DisplayOrder = -2,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		SafeAreaCompatibility = Enum.SafeAreaCompatibility.None,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = parent
	})
	self.background.Parent = self.underGui
	self.underFrame = Create("Frame", {
		Name = "World",
		Size = UDim2.fromOffset(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Position = self.groundWorld.Position,
		Parent = self.underGui
	})

	self.underScale = Create("UIScale", { Scale = self.groundScale.Scale, Parent = self.underFrame })
	return self.underFrame
end

function View:getVisibleSize()
	local screenSize = self:getScreenSize()
	return screenSize.X / self.scale, screenSize.Y / self.scale
end

function View:setCamera(cameraX: number, cameraY: number)
	local udim = UDim2.new(0.5, -cameraX * self.scale, 0.5, -cameraY * self.scale)
	self.cameraX = cameraX
	self.cameraY = cameraY

	if udim == self.cameraPosition then
		return
	end

	self.cameraPosition = udim
	self.world.Position = udim
	self.groundWorld.Position = udim

	if self.underFrame then
		self.underFrame.Position = udim
	end
end

function View:worldToScreen(p: number, p2: number)
	local screenSize = self:getScreenSize()
	return Vector2.new(
		screenSize.X / 2 + (p - self.cameraX) * self.scale,
		screenSize.Y / 2 + (p2 - self.cameraY) * self.scale
	)
end

function View:screenToWorld(p: number, p2: number)
	local screenSize = self:getScreenSize()
	return (p - screenSize.X / 2) / self.scale + self.cameraX, (p2 - screenSize.Y / 2) / self.scale + self.cameraY
end

function View.destroy(data)
	data.resizeConnection:Disconnect()

	if data.underGui then
		data.underGui:Destroy()
	end

	data.groundGui:Destroy()
	data.gameGui:Destroy()
	data.hudGui:Destroy()
	data.menuGui:Destroy()
end

return View