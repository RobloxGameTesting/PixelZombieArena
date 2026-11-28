local Create = require(script.Parent.Parent.UI.Create)

local v = { color = Color3.fromRGB(10, 16, 40), transparency = 0.65 }
local color = Color3.fromRGB(110, 6, 16)

local Night = {}
Night.__index = Night

function Night.new(p, p2)
	local object = setmetatable({}, Night)
	local v2 = p2 or v
	object.settings = {
		color = v2.color or v.color,
		transparency = v2.transparency or v.transparency
	}

	object.cover = Create("Frame", {
		Name = "NightCover",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromOffset(16000, 16000),
		BackgroundColor3 = object.settings.color,
		BackgroundTransparency = object.settings.transparency,
		BorderSizePixel = 0,
		Parent = p.view.layers.Night
	})

	object.blend = 0
	object.target = 0
	object.time = 0
	return object
end

function Night:setBloodMoon(flag: boolean)
	self.target = flag and 1 or 0
end

function Night.isBloodMoon(p): boolean
	return p.target > 0
end

function Night:update(p: number)
	self.time += p

	if self.blend == self.target and self.target == 0 then
		return
	end

	if self.blend < self.target then
		self.blend = math.min(self.target, self.blend + p / 2.2)
	elseif self.blend > self.target then
		self.blend = math.max(self.target, self.blend - p / 2.2)
	end

	local blend = self.blend
	local settings = self.settings
	self.cover.BackgroundColor3 = settings.color:Lerp(color, blend)
	self.cover.BackgroundTransparency = settings.transparency + (0.58 - settings.transparency) * blend + math.sin(self.time * 1.7) * 0.06 * blend
end

return Night