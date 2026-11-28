local Kit = require(script.Parent.Parent.UI.Kit)
local LowEnd = require(script.Parent.Parent.LowEnd)

local PHONE_HEIGHT = LowEnd.PHONE_HEIGHT

local Render = {}

function Render.step(vector2: Vector2, p: number, value: number?, p2: number?)
	local pixelStep = workspace:GetAttribute("PixelStep")

	if typeof(pixelStep) == "number" and pixelStep > 0 then
		return pixelStep, false
	end

	local pixelZoom = workspace:GetAttribute("PixelZoom")
	local v = (typeof(pixelZoom) ~= "number" or not (pixelZoom > 0)) and (value or 1) or pixelZoom
	local v2 = math.sqrt(vector2.X * vector2.Y / 921600) * v * p

	local touch = Kit.isTouch()
	local v3 = touch and 0.5 or 1
	local v4

	if p2 == nil then
		v4 = false
	else
		v4 = touch and vector2.Y < PHONE_HEIGHT
	end

	if p2 and v4 then
		v2 *= p2
		v3 = 0.25
	end

	local v5 = math.max(v3, math.floor(v2 / v3) * v3)
	local v6 = v5 + v3

	if math.abs((math.log(v6 / v2))) < math.abs((math.log(v5 / v2))) then
		v5 = v6
	end

	return v5, v4
end

function Render:attach(pixelUnit: number, p: number?, p2: number?)
	self.pixelUnit = pixelUnit
	function self:updateScale()
		local screenSize = self:readScreenSize()
		self.screenSize = screenSize
		local pixelStep, pixelPhoneZoom = Render.step(screenSize, pixelUnit, p, p2)
		self.pixelPhoneZoom = pixelPhoneZoom

		if pixelStep ~= self.pixelStep then
			print(`[Pixel] {screenSize.X}×{screenSize.Y}: {pixelStep} screen px per art px`)
		end

		self.pixelStep = pixelStep
		self.scale = self.pixelStep / pixelUnit
		self.uiScale.Scale = self.scale
		self.groundScale.Scale = self.scale

		if self.underScale then
			self.underScale.Scale = self.scale
		end
	end
	function self:setCamera(cameraX: number, cameraY: number)
		self.cameraX = cameraX
		self.cameraY = cameraY
		local screenSize = self.screenSize
		local udim

		if workspace:GetAttribute("PixelCameraSnap") == "screen" then
			udim = UDim2.fromOffset(
				math.round(screenSize.X / 2 - cameraX * self.scale),
				(math.round(screenSize.Y / 2 - cameraY * self.scale))
			)
		else
			local pixelStep = self.pixelStep
			local v = math.round(screenSize.X / 2) - math.round(cameraX / pixelUnit) * pixelStep
			local v2 = math.round(screenSize.Y / 2) - math.round(cameraY / pixelUnit) * pixelStep
			local v3 = math.floor(v)
			local v4 = math.floor(v2)
			udim = UDim2.new((v - v3) / screenSize.X, v3, (v2 - v4) / screenSize.Y, v4)
		end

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
	self:updateScale()
	self:setCamera(self.cameraX, self.cameraY)

	return workspace:GetAttributeChangedSignal("PixelStep"):Connect(function()
		self:updateScale()
		self.cameraPosition = nil
		self:setCamera(self.cameraX, self.cameraY)
	end)
end

return Render