local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Reforge = require(ReplicatedStorage.Shared.Defs.Reforge)
local CharacterBake = require(script.Parent.CharacterBake)
local PixelArt = require(script.Parent.Parent.PixelArt)
local Platform = require(script.Parent.Parent.Platform)
local Pool = require(script.Parent.Parent.Util.Pool)
local Sprites = require(script.Parent.Sprites)

local isStudio = RunService:IsStudio()

local v = {
	"fx_bullet_pistol",
	"fx_bullet_rifle",
	"fx_bullet_minigun",
	"fx_bullet_pellet",
	"fx_bullet_pistol_tint",
	"fx_bullet_rifle_tint",
	"fx_bullet_minigun_tint",
	"fx_bullet_pellet_tint"
}

local v2 = {
	fx_bullet_pistol = true,
	fx_bullet_rifle = true,
	fx_bullet_minigun = true,
	fx_bullet_pellet = true
}

local v3 = { "fx_flash_s", "fx_flash_m", "fx_flash_l", "fx_flash_xl" }

local v4 = {
	fx_bullet_pellet = 7,
	fx_bullet_pistol = 12,
	fx_bullet_rifle = 16,
	fx_bullet_minigun = 16
}

local v5 = { 230, 200, 170, 130, 100, 70, 45 }

local v6 = { -20, 50 }

local function toGray(color: Color3, p: number) -- 3 equivalent calls inferred from this helper
	local v7 = 0.299 * color.R + 0.587 * color.G + 0.114 * color.B
	return color:Lerp(Color3.new(v7, v7, v7), p)
end

local gray = toGray(Color3.fromRGB(255, 214, 36), 0.2) -- inferred equivalent call
local gray2 = toGray(Color3.fromRGB(255, 238, 120), 0.2) -- inferred equivalent call
local color = Color3.fromRGB(205, 205, 205)
local color2 = Color3.fromRGB(235, 235, 235)

local v7 = {
	{ 1, 0.175 },
	{ 0.7, 0.3 },
	{ 0.38, 0.425 }
}

local color3 = Color3.fromRGB(255, 242, 196)

local v8 = { 260, 520 }
local v9 = { 0.1, 0.2 }
local v10 = { Color3.fromRGB(255, 253, 236), Color3.fromRGB(255, 238, 112) }

local color4 = Color3.fromRGB(196, 186, 166)

local Juice = {}
Juice.__index = Juice
Juice.LEMON_FLASH = Color3.fromRGB(255, 244, 150)
Juice.LEMON_HIT = Color3.fromRGB(255, 240, 120)

local v11 = false
local v12 = -1e999
function Juice.on(): boolean
	if not isStudio then
		return not Platform.psSafe("juice")
	end

	local now = os.clock()

	if now - v12 > 0.25 then
		v12 = now
		v11 = workspace:GetAttribute("JuiceOff") == true
	end

	return not (v11 or Platform.psSafe("juice"))
end

local v13 = nil
local function sheetFor(sprites)
	if v13 and v13.sprites == sprites then
		return v13
	end

	local editable = PixelArt.newEditable(Vector2.new(1024, 512), "Juice")

	if not editable then
		v13 = { sprites = sprites, image = nil }
		return v13
	end

	sprites.data.sheets.juice = {
		editable = editable,
		content = Content.fromObject(editable),
		size = { 1024, 512 },
		unit = sprites.unit
	}

	v13 = {
		sprites = sprites,
		image = editable,
		cursorX = 54,
		cursorY = 0,
		rowH = 24
	}

	local buf = buffer.create(4576)

	for i = 0, 21 do
		for j = 0, 51 do
			local v14 = (j - 25.5) / 26
			local v15 = (i - 10.5) / 11
			local v16 = math.sqrt(v14 * v14 + v15 * v15)
			local v17 = 0

			for _, v18 in v7 do
				if v16 <= v18[1] then
					v17 = v18[2]
				end
			end

			if not (v17 > 0) then
				continue
			end

			local v18 = (i * 52 + j) * 4
			buffer.writeu8(buf, v18, 255)
			buffer.writeu8(buf, v18 + 1, 255)
			buffer.writeu8(buf, v18 + 2, 255)
			buffer.writeu8(buf, v18 + 3, (math.round(v17 * 255)))
		end
	end

	editable:WritePixelsBuffer(Vector2.zero, Vector2.new(52, 22), buf)
	sprites.data.sprites.fx_juice_light = {
		sheet = "juice",
		frames = {
			{ 0, 0, 52, 22 }
		},
		anchor = { 26, 11 }
	}

	return v13
end

local function recolor(source: buffer, p: number, p2: number, flag: boolean?)
	local buf = buffer.create(p * p2 * 4)
	buffer.copy(buf, 0, source, 0, p * p2 * 4)

	for i = 0, p * p2 - 1 do
		local v14 = i * 4

		if buffer.readu8(buf, v14 + 3) == 0 then
			continue
		end

		local hsv, v15, v16 = Color3.fromRGB(
			buffer.readu8(buf, v14),
			buffer.readu8(buf, v14 + 1),
			(buffer.readu8(buf, v14 + 2))
		):ToHSV()
		local v17 = hsv * 360

		if v17 > 180 then
			v17 -= 360
		end

		if not (v15 > 0.2 and v16 >= 0.45 and v6[1] <= v17 and v17 <= v6[2]) then
			continue
		end

		local v18 = not flag and 54 or math.min(56, 54 + (v17 - 44) * 1.17) % 360

		local gray3 = toGray(Color3.fromHSV(v18 / 360, v15 * 0.92, (math.min(1, v16 * 1.04))), 0.2) -- inferred equivalent call
		buffer.writeu8(buf, v14, (math.round(gray3.R * 255)))
		buffer.writeu8(buf, v14 + 1, (math.round(gray3.G * 255)))
		buffer.writeu8(buf, v14 + 2, (math.round(gray3.B * 255)))
	end

	return buf
end

local function brighten(buf: buffer, p: number, p2: number, p3: number, flag: boolean, mul: Color3?, p4: number)
	local v14 = math.rad(p3 * 22.5)
	local v15 = -math.cos(v14)
	local v16 = -math.sin(v14)

	local v17 = p - 1
	local v18 = p2 - 1
	local v19 = {}
	local minValue = 0
	local minValue2 = 0

	for i = 1, p4 do
		local v20 = math.round(v15 * i)
		local v21 = math.round(v16 * i)
		v19[i] = { v20, v21 }
		minValue = math.min(minValue, v20)
		minValue2 = math.min(minValue2, v21)
		v17 = math.max(v17, p - 1 + v20)
		v18 = math.max(v18, p2 - 1 + v21)
	end

	local v20 = minValue - 1
	local v21 = minValue2 - 1
	local v22 = v17 + 1
	local v23 = v18 + 1
	local v24 = v22 - v20 + 1
	local v25 = v23 - v21 + 1
	local buf2 = buffer.create(v24 * v25 * 4)
	local function solid(p5: number, p6: number): boolean -- 6 equivalent calls inferred from this helper
		return p5 >= 0 and p6 >= 0 and p5 < p and p6 < p2 and buffer.readu8(buf, (p6 * p + p5) * 4 + 3) >= 128
	end

	local function put(p5: number, p6: number, color5: Color3, value: number, flag2: boolean?) -- 3 equivalent calls inferred from this helper
		local v26 = ((p6 - v21) * v24 + (p5 - v20)) * 4

		if flag2 and value <= buffer.readu8(buf2, v26 + 3) then
			return
		end

		buffer.writeu8(buf2, v26, (math.round(color5.R * 255)))
		buffer.writeu8(buf2, v26 + 1, (math.round(color5.G * 255)))
		buffer.writeu8(buf2, v26 + 2, (math.round(color5.B * 255)))
		buffer.writeu8(buf2, v26 + 3, value)
	end

	local v26, v27, v28

	if mul then
		v26 = mul.R
		v27 = mul.G
		v28 = mul.B
	else
		v26 = 1
		v27 = 1
		v28 = 1
	end

	local function times(color5: Color3) -- 3 equivalent calls inferred from this helper
		return Color3.new(color5.R * v26, color5.G * v27, color5.B * v28)
	end

	local v29 = if flag then color2 else gray2
	local v30 = times(v29) -- inferred equivalent call
	local v31 = if flag then color else gray
	local v32 = times(v31) -- inferred equivalent call

	for i = p4, 1, -1 do
		local v35 = v19[i]
		local v36

		if p4 == #v5 then
			v36 = v5[i]
		else
			v36 = math.round(230 - (i - 1) * 190 / math.max(1, p4 - 1))
		end

		for j = 0, p2 - 1 do
			for k = 0, p - 1 do
				if solid(k, j) then -- inferred equivalent call
					put(k + v35[1], j + v35[2], v30, v36, true)
				end
			end
		end
	end

	for i = -1, p2 do
		for j = -1, p do
			if solid(j, i) then -- inferred equivalent call
				continue
			end

			if not solid(j - 1, i) and not solid(j + 1, i) and not solid(j, i - 1) and not solid(j, i + 1) then -- inferred equivalent call
				continue
			end

			put(j, i, v32, 255, false) -- inferred equivalent call
		end
	end

	local color5 = Color3.new(1, 1, 1)

	for i = 0, p2 - 1 do
		for j = 0, p - 1 do
			local v35 = (i * p + j) * 4
			local v36 = buffer.readu8(buf, v35 + 3)

			if not (v36 > 0) then
				continue
			end

			local v37 = buffer.readu8(buf, v35)
			local v38 = buffer.readu8(buf, v35 + 1)
			local v39 = buffer.readu8(buf, v35 + 2)

			if math.max(v37, v38, v39) < 128 then
				put(j, i, v32, 255, false) -- inferred equivalent call
			else
				put( -- inferred equivalent call
					j,
					i,
					times(Color3.fromRGB(v37, v38, v39)):Lerp(color5, mul and 0.8 or 0.6), -- inferred equivalent call
					v36 >= 128 and 255 or v36,
					false
				)
			end
		end
	end

	return buf2, v24, v25, v20, v21
end

local function bakedName(p: string, color5: Color3) -- 4 equivalent calls inferred from this helper
	return `{p}_mine_{color5:ToHex()}`
end

local function jobsFor(fx)
	local result = {}

	for _, name in v do
		table.insert(result, {
			name = name,
			key = name .. "_mine",
			plain = v2[name] == true
		})
	end

	local function addFlashes()
		for _, name in v3 do
			table.insert(result, {
				name = name,
				key = name .. "_lemon",
				flash = true
			})
		end

		return result
	end

	local shots = fx.shots

	if not shots then
		return addFlashes()
	end

	local v14 = {}
	local set = {}

	for _, v15 in v do
		if v2[v15] then
			continue
		end

		local v16 = fx.sprites:get(v15)

		if v16 then
			v14[v16] = v15
		end
	end

	for _, item in Guns.list do
		if not item.bulletTint then
			continue
		end

		local name = v14[shots:shotStyle(item, nil)]
		local color5 = shots.shot.color

		if not (name and color5) then
			continue
		end

		local v15 = bakedName(name, color5) -- inferred equivalent call

		if set[v15] then
			continue
		end

		set[v15] = true
		table.insert(result, { name = name, key = v15, mul = color5 })
	end

	local GOLD_TINT = shots.GOLD_TINT

	for _, name in v do
		if v2[name] or not GOLD_TINT or not fx.sprites:get(name) then
			continue
		end

		local v15 = bakedName(name, GOLD_TINT) -- inferred equivalent call

		if set[v15] then
			continue
		end

		set[v15] = true
		table.insert(result, { name = name, key = v15, mul = GOLD_TINT })
	end

	local v15 = {}

	if Reforge.on() then
		for _, item in Reforge.list do
			if not item.color then
				continue
			end

			shots:shotStyle({
				slot = 3,
				pellets = 1,
				bulletTint = true,
				color = item.color,
				bulletColor = item.color
			}, nil)

			local color5 = shots.shot.color

			for _, name in v do
				local v16 = color5 and bakedName(name, color5) -- inferred equivalent call

				if not v16 or v2[name] or not fx.sprites:get(name) or set[v16] then
					continue
				end

				set[v16] = true
				table.insert(v15, { name = name, key = v16, mul = color5, optional = true })
			end
		end
	end

	table.clear(shots.shot)
	addFlashes()

	for _, v16 in v15 do
		table.insert(result, v16)
	end

	return result
end

local function build(sheet) -- 1 equivalent call inferred from this helper
	local sprites = sheet.sprites
	local image = sheet.image

	if image and not (sheet.building or sheet.built) then
		sheet.building = true
		task.spawn(function()
			for _, job in sheet.jobs do
				local name = job.name
				local v14 = sprites:get(name)

				if not v14 or ((v14.directions or #v14.frames) < 16 or sprites:get(job.key)) then
					continue
				end

				local lastTime = os.clock()
				local v15 = CharacterBake.sheetImage(sprites, v14.sheet)

				while not v15 and os.clock() - lastTime < 20 do
					task.wait(0.2)
					v15 = CharacterBake.sheetImage(sprites, v14.sheet)
				end

				if not v15 then
					break
				end

				local function place(buf: buffer, p: number, p2: number, p3: number, p4: number)
					if sheet.cursorX + p > 1024 then
						sheet.cursorX = 0
						sheet.cursorY += sheet.rowH + 1
						sheet.rowH = 0
					end

					if sheet.cursorY + p2 > 512 then
						error("juice sheet full")
					end

					image:WritePixelsBuffer(Vector2.new(sheet.cursorX, sheet.cursorY), Vector2.new(p, p2), buf)
					local v16 = { sheet.cursorX, sheet.cursorY, p, p2, p3, p4 }
					sheet.cursorX += p + 1
					sheet.rowH = math.max(sheet.rowH, p2)
					return v16
				end

				local success, result = pcall(function()
					if job.flash then
						local frames = {}

						for k, frame in v14.frames do
							frames[k] = place(
								recolor(
									v15:ReadPixelsBuffer(
										Vector2.new(frame[1], frame[2]),
										Vector2.new(frame[3], frame[4])
									),
									frame[3],
									frame[4],
									true
								),
								frame[3],
								frame[4],
								frame[5] or 0,
								frame[6] or 0
							)
						end

						local clone = table.clone(v14)
						clone.sheet = "juice"
						clone.frames = frames
						sprites.data.sprites[job.key] = clone
					else
						local plain = job.plain == true
						local v16 = v4[string.gsub(name, "_tint$", "")] or 7
						local frames = {}
						local frames2 = {}

						for k, frame in v14.frames do
							local pixelsBuffer = v15:ReadPixelsBuffer(
								Vector2.new(frame[1], frame[2]),
								Vector2.new(frame[3], frame[4])
							)
							local v17 = frame[5] or 0
							local v18 = frame[6] or 0

							if plain then
								pixelsBuffer = recolor(pixelsBuffer, frame[3], frame[4])
								frames[k] = place(pixelsBuffer, frame[3], frame[4], v17, v18)
							end

							local v19, v20, v21, v22, v23 = brighten(
								pixelsBuffer,
								frame[3],
								frame[4],
								(k - 1) % 16,
								not plain,
								job.mul,
								v16
							)
							frames2[k] = place(v19, v20, v21, v17 + v22, v18 + v23)
						end

						if plain then
							sprites.data.sprites[name .. "_lemon"] = {
								sheet = "juice",
								frames = frames,
								anchor = v14.anchor,
								directions = 16,
								tail = v14.tail
							}
						end

						sprites.data.sprites[job.key] = {
							sheet = "juice",
							frames = frames2,
							anchor = v14.anchor,
							directions = 16,
							tail = (typeof(v14.tail) ~= "number" and 0 or v14.tail) + v16
						}
					end
				end)

				if success then
					task.wait()
				else
					if job.optional then
						break
					end

					warn(`[Juice] bright bullets: {result}`)
					break
				end
			end

			local flashReady = true

			for _, v14 in v3 do
				if not sprites:get(v14) or sprites:get(v14 .. "_lemon") then
					continue
				end

				flashReady = false
			end

			sheet.flashReady = flashReady
			sheet.building = false
			sheet.built = true
		end)
	end
end

function Juice.new(fx, matchView)
	local object = setmetatable({}, Juice)
	object.fx = fx
	object.sprites = fx.sprites
	object.matchView = matchView
	object.sheet = sheetFor(fx.sprites)

	if not object.sheet.jobs then
		object.sheet.jobs = jobsFor(fx)
	end

	build(object.sheet) -- inferred equivalent call
	object.lights = {}
	object.sparkSpent = 0
	object.sparkWindow = 0
	object.wallSpent = 0
	object.wallWindow = 0
	return object
end

function Juice.lemonFlash(p): nil | string
	return if p.sheet.flashReady then "_lemon" else nil
end

function Juice.bulletSprite(p, p2, flag: boolean, color5: Color3?)
	if not p2 then
		return nil, false
	end

	for _, v14 in v do
		if p.sprites:get(v14) == p2 then
			local v15 = flag and color5 and not v2[v14] and p.sprites:get(bakedName(v14, color5)) -- inferred equivalent call

			if v15 then
				return v15, true
			end

			return p.sprites:get(v14 .. (flag and "_mine" or "_lemon")), false
		end
	end

	return nil, false
end

local function spend(p, p2: string, p3: string, p4: number, p5: number): boolean
	local now = os.clock()

	if now - p[p3] >= 1 then
		p[p3] = now
		p[p2] = 0
	end

	if p4 < p[p2] + p5 then
		return false
	end

	p[p2] += p5
	return true
end

function Juice:hitSparks(p: number, p2: number, p3: number, color5: Color3?, flag: boolean?)
	local now = os.clock()

	if now - self.sparkWindow >= 1 then
		self.sparkWindow = now
		self.sparkSpent = 0
	end

	local v14

	if self.sparkSpent + 5 > 40 then
		v14 = false
	else
		self.sparkSpent += 5
		v14 = true
	end

	if not v14 then
		return
	end

	local effects = self.matchView.effects
	local v15 = self.sprites.unit * (flag and 2 or 1)

	for i = 1, 5 do
		local v16 = p3 + (math.random() * 2 - 1) * 0.55
		local v17 = v8[1] + math.random() * (v8[2] - v8[1])
		local v18 = i <= 2
		local v19 = math.abs((math.cos(v16))) >= math.abs((math.sin(v16)))
		local v20 = {
			x = p,
			y = p2,
			vx = math.cos(v16) * v17,
			vy = math.sin(v16) * v17,
			w = v15 * (v18 and v19 and 2 or 1),
			h = v15 * (v18 and not v19 and 2 or 1),
			color = 0,
			drag = 7,
			life = 0
		}
		local color6

		if color5 and (flag or i % 2 == 0) then
			color6 = color5
		else
			color6 = v10[i % #v10 + 1]
		end

		v20.color = color6

		v20.life = v9[1] + math.random() * (v9[2] - v9[1])
		effects:particle(v20)
	end
end

function Juice:wallHit(p: number, p2: number, p3: number, flag: boolean?)
	local now = os.clock()

	if now - self.wallWindow >= 1 then
		self.wallWindow = now
		self.wallSpent = 0
	end

	local v14

	if self.wallSpent + 1 > 16 then
		v14 = false
	else
		self.wallSpent += 1
		v14 = true
	end

	if not v14 then
		return
	end

	self.fx:smoke(p, p2, flag and 13 or 9, color4, 0.32)

	if not flag then
		return
	end

	local effects = self.matchView.effects
	local unit = self.sprites.unit

	for _ = 1, 3 do
		local v15 = p3 + 3.141592653589793 + (math.random() * 2 - 1) * 0.8
		local v16 = 160 + math.random() * 180
		effects:particle({
			x = p,
			y = p2,
			vx = math.cos(v15) * v16,
			vy = math.sin(v15) * v16,
			w = unit,
			h = unit,
			color = v10[math.random(#v10)],
			drag = 6,
			life = 0.12 + math.random() * 0.08
		})
	end
end

function Juice:lightFor(p: number)
	local v14 = self.lights[p]

	if v14 then
		return v14
	end

	local night = self.matchView.view.layers.Night
	local holder = self.sprites:holder(night, 5)
	v14 = { holder = holder, slot = Sprites.slot(holder), alpha = -1 }
	v14.slot.label.ImageTransparency = 1
	self.lights[p] = v14

	return v14
end

function Juice:light(p: number, _: number, _: boolean, p2: number?, color5: Color3?)
	local fxJuiceLight = self.sprites:get("fx_juice_light")

	if not fxJuiceLight then
		return
	end

	local lightFor = self:lightFor(p)
	lightFor.at = os.clock()
	lightFor.frame = self.frame
	lightFor.angle = p2 or lightFor.angle or 0
	local v14 = color5 or color3

	if v14 ~= lightFor.color then
		lightFor.color = v14
		lightFor.slot.label.ImageColor3 = v14
	end

	if not lightFor.shown then
		lightFor.shown = true
		self.sprites:apply(lightFor.slot, fxJuiceLight, 1, false, 1)
		Pool.show(lightFor.holder)
	end
end

function Juice:lightFlash(p: number, flash)
	local lightFor = self:lightFor(p)
	lightFor.flash = flash
	lightFor.flashSerial = flash.serial
	lightFor.flashFrame = self.frame
end

function Juice:fallbackLife()
	if not self.fallback then
		local fxFlashM = self.sprites:get("fx_flash_m")
		self.fallback = (fxFlashM and (fxFlashM.framesPerDirection or #fxFlashM.frames or 2) or 2) / (not fxFlashM and 12 or Sprites.fps(fxFlashM, nil, 12))
	end

	return self.fallback
end

function Juice:update()
	self.frame = (self.frame or 0) + 1
	local now = os.clock()
	local players = self.matchView.players
	local sprites = self.sprites

	for k, light in self.lights do
		if not light.shown then
			continue
		end

		local view = players:getView(k)
		local v14 = 0
		local flash = light.flash
		local alpha

		if flash and light.flashFrame == light.frame then
			alpha = flash.serial == light.flashSerial and not flash.released and 1 or 0
		else
			alpha = now - light.at < self:fallbackLife() and 1 or v14
		end

		if alpha <= 0 or not view or view.downed or not Juice.on() then
			light.shown = false
			light.alpha = -1
			Pool.hide(light.holder)
		else
			if alpha ~= light.alpha then
				light.alpha = alpha
				light.slot.label.ImageTransparency = 1 - alpha
			end

			local v15 = view.x + math.cos(light.angle) * 30
			local v16 = view.y + 6 + math.sin(light.angle) * 30 * 0.5
			light.holder.Position = UDim2.fromScale(sprites:snap(v15), sprites:snap(v16))
		end
	end
end

function Juice.destroy(p)
	for _, light in p.lights do
		light.holder:Destroy()
	end

	table.clear(p.lights)
end

return Juice