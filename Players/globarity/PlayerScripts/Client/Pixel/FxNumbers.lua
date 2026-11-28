local LowEnd = require(script.Parent.Parent.LowEnd)
local Pool = require(script.Parent.Parent.Util.Pool)
local Sprites = require(script.Parent.Sprites)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shortNumber = require(ReplicatedStorage.Shared.Util.shortNumber)

local RunService = game:GetService("RunService")
local isStudio = RunService:IsStudio()

local color = Color3.fromRGB(255, 74, 62)
local color2 = Color3.fromRGB(255, 132, 96)

local FxNumbers = {}
FxNumbers.__index = FxNumbers

local function framesOf(p)
	local result = {}

	for k, v in p.keys or {} do
		result[v] = k
	end

	return result
end

function FxNumbers.canWrite(p, value: string): boolean
	if not (p and p.keys) then
		return false
	end

	local v = framesOf(p)

	for i = 1, #value do
		if not v[string.sub(value, i, i)] then
			return false
		end
	end

	return true
end

function FxNumbers.write(object, p, list, p2, value: string, p3: number, p4: number, p5: number, color3: Color3?, value2: number?)
	local v = framesOf(p)
	local v2 = (p.advance or p.frames[1][3]) * p5

	for i = 1, math.max(#value, #list) do
		local v3 = list[i]

		if not v3 then
			v3 = Sprites.slot(p2, 2)
			v3.label.ImageColor3 = color3 or Color3.new(1, 1, 1)
			v3.label.ImageTransparency = value2 or 0
			list[i] = v3
		end

		local v4 = v[string.sub(value, i, i)]

		if v4 and i <= #value then
			object:apply(v3, p, v4, false, p5, p3 + (i - 1) * v2, p4)
		else
			object:apply(v3, nil, 1)
		end
	end

	return #value * v2
end

function FxNumbers.new(data)
	local object = setmetatable({}, FxNumbers)
	local sprites = data.sprites
	object.sprites = sprites
	object.view = data.matchView.view
	object.font = sprites:get("font_digits")
	object.numbers = {}
	object.tierVersion = LowEnd.version
	object.maxNumbers = LowEnd.pick(60, 30, 12)
	local text = data.layers.Text
	object.pool = Pool.new(function()
		return { holder = sprites:holder(text, 2), glyphs = {} }
	end, function(p, visible: boolean)
		p.holder.Visible = visible
	end, function(p)
		p.holder.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
	end)
	return object
end

function FxNumbers:scaleFor(p: number)
	local v = self.sprites.unit * self.view.scale
	return (math.max(1, (math.ceil(p / math.max((not self.font and 7 or self.font.frames[1][4]) * v, 0.01) - 0.001))))
end

function FxNumbers:number(p: number, p2: number, p3: number, color3: Color3?, value: string?, flag: boolean?): boolean
	local v = math.max(1, (math.round(p3)))
	local v2

	if v >= 1000000 then
		v2 = shortNumber(v)
	else
		v2 = tostring(v)
	end

	local text = (value or "") .. v2

	if not FxNumbers.canWrite(self.font, text) then
		return false
	end

	if #self.numbers >= self.maxNumbers then
		return true
	end

	if isStudio then
		local devDamageNumbers = workspace:GetAttribute("DevDamageNumbers")

		if typeof(devDamageNumbers) == "number" and devDamageNumbers <= #self.numbers then
			return true
		end
	end

	local v3

	if flag == true then
		v3 = true
	elseif color3 == nil then
		v3 = p3 >= 15
	else
		v3 = false
	end

	local scaleFor = self:scaleFor(v3 and 15 or 10)
	local v4 = self.pool:acquire()
	v4.text = text

	if not color3 then
		color3 = if v3 then color2 else color
	end

	v4.color = color3
	v4.scale = scaleFor
	v4.x = p + (math.random() - 0.5) * 20
	v4.y = p2
	v4.age = 0
	v4.popped = false
	v4.alpha = 0

	for _, glyph in v4.glyphs do
		glyph.label.ImageColor3 = v4.color
		glyph.label.ImageTransparency = 0
	end

	self:layout(v4, scaleFor + (v3 and 2 or 1))
	v4.holder.Position = UDim2.fromScale(self.sprites:snap(v4.x), self.sprites:snap(v4.y))
	table.insert(self.numbers, v4)
	return true
end

function FxNumbers:layout(data, p: number)
	local font = self.font
	local v = #data.text * (font.advance or font.frames[1][3]) * p
	local v2 = font.frames[1][4] * p
	FxNumbers.write(
		self.sprites,
		font,
		data.glyphs,
		data.holder,
		data.text,
		-math.floor(v / 2),
		-math.floor(v2 / 2),
		p,
		data.color,
		data.alpha
	)
end

function FxNumbers:update(p: number)
	if self.tierVersion ~= LowEnd.version then
		self.tierVersion = LowEnd.version
		self.maxNumbers = LowEnd.pick(60, 30, 12)
	end

	local numbers = self.numbers
	local sprites = self.sprites

	for i = #numbers, 1, -1 do
		local number = numbers[i]
		number.age += p

		if number.age >= 0.6 then
			self.pool:release(number)
			numbers[i] = numbers[#numbers]
			numbers[#numbers] = nil
		else
			if number.age >= 0.1 then
				if not number.popped then
					number.popped = true
					self:layout(number, number.scale)
				end

				number.y -= p * 40
				local udim = UDim2.fromScale(sprites:snap(number.x), sprites:snap(number.y))

				if udim ~= number.holder.Position then
					number.holder.Position = udim
				end
			end

			local v = math.round(math.clamp((number.age / 0.6 - 0.5) * 2, 0, 1) * 4) / 4

			if v ~= number.alpha then
				number.alpha = v

				for _, glyph in number.glyphs do
					glyph.label.ImageTransparency = v
				end
			end
		end
	end
end

return FxNumbers