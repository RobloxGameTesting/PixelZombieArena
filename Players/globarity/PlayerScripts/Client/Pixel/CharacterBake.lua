local AssetService = game:GetService("AssetService")
local RunService = game:GetService("RunService")

local PixelArt = require(script.Parent.Parent.PixelArt)
local Platform = require(script.Parent.Parent.Platform)
local Pool = require(script.Parent.Parent.Util.Pool)

local vector2 = Vector2.new(76, 62)

local CharacterBake = {}
CharacterBake.__index = CharacterBake

local v = {}
local object = setmetatable({}, { __mode = "k" })
local total = 0
local renderSteppedConnection = nil
local v2 = false

local isStudio = RunService:IsStudio()
local total2 = 0
local count = 0
local total3 = 0
local count2 = 0
local count3 = 0
local lastTime = 0
local total4 = 0
local count4 = 0
local function countLive(p: number) -- 7 equivalent calls inferred from this helper
	total2 += p

	if isStudio then
		script:SetAttribute("Live", total2)
	end
end

local function fail(p: string, p2: string) -- 2 equivalent calls inferred from this helper
	if not v2 then
		v2 = true
		PixelArt.reportFailure("Bake", `characters: {p2}`, false, p)
	end
end

function CharacterBake.enabled(): boolean
	return not v2
		and (not RunService:IsStudio() or workspace:GetAttribute("PixelBakeCharacters") ~= false)
		and not Platform.psSafe("characterBake")
end

local function sheetImage(p, sheet: string)
	local v3 = v[sheet]

	if v3 then
		local v4
		return if v3.state == "ready" then v3.image else v4
	else
		local sheet2 = p.data.sheets[sheet]

		if not sheet2 then
			return nil
		end

		if sheet2.editable then
			v[sheet] = { image = sheet2.editable, state = "ready" }
			return sheet2.editable
		end

		local v4 = { state = "loading" }
		v[sheet] = v4
		task.spawn(function()
			local success = false
			local result = "simulated by the PixelEditableFail attribute"

			if
				not RunService:IsStudio()
				or workspace:GetAttribute("PixelEditableFail") ~= true
				and workspace:GetAttribute("PixelEditableFail") ~= "Bake"
			then
				for i = 1, 4 do
					success, result = pcall(function()
						return AssetService:CreateEditableImageAsync(Content.fromUri(sheet2.image))
					end)

					local v5 = string.lower((tostring(result)))

					local v6 = not success
						and (string.find(v5, "http", 1, true) ~= nil or string.find(v5, "failed to load", 1, true) ~= nil or string.find(v5, "timeout", 1, true) ~= nil or string.find(v5, "timed out", 1, true) ~= nil)

					if success and result or not v6 or i == 4 then
						break
					end

					task.wait(2 ^ (i - 1) * 4)
				end
			end

			if success and result then
				v4.image = result
				v4.state = "ready"

				if isStudio then
					count += 1
					total3 += result.Size.X * result.Size.Y * 4 / 1048576
					script:SetAttribute("Sheets", count)
					script:SetAttribute("SheetMb", math.round(total3 * 10) / 10)
				end
			else
				v4.state = "failed"
				fail("CharSheet", `{sheet} sheet: {tostring(result)}`) -- inferred equivalent call
			end
		end)
		return nil
	end
end

CharacterBake.sheetImage = sheetImage

function CharacterBake.ready(p, items)
	if not CharacterBake.enabled() then
		return false
	end

	local v3 = true

	for _, item in items do
		if not item or sheetImage(p, item.sheet) then
			continue
		end

		v3 = false
	end

	return v3
end

local function pixels(p, p2)
	local v3 = object[p2]

	if not v3 then
		local frame = p2.frames[1]
		v3 = sheetImage(p, p2.sheet):ReadPixelsBuffer(Vector2.new(frame[1], frame[2]), Vector2.new(frame[3], frame[4]))

		object[p2] = v3
	end

	return v3
end

local object2 = setmetatable({}, { __mode = "k" })

local total5 = 0
local count5 = 0

function CharacterBake.stampStats()
	return total5, count5
end

local function stampOf(p, p2, flag: boolean, color: Color3?, value: number?)
	if total5 > 12582912 then
		table.clear(object2)
		total5 = 0
		count5 += 1
	end

	local v3 = object2[p2]

	if not v3 then
		v3 = {}
		object2[p2] = v3
	end

	local v4

	if color then
		v4 = string.format("%s%.6f,%.6f,%.6f|%.4f", flag and "F" or "R", color.R, color.G, color.B, value or 0)
	else
		v4 = string.format("%s|%.4f", flag and "F" or "R", value or 0)
	end

	local v5 = v3[v4]

	if v5 then
		return v5
	end

	local v6 = 1 - math.clamp(value or 0, 0, 1)
	local v7 = pixels(p, p2)
	local frame = p2.frames[1]
	local v8 = frame[3]
	local v9 = frame[4]
	local v10, v11, v12

	if color then
		v10 = color.R
		v11 = color.G
		v12 = color.B
	else
		v10 = 1
		v11 = 1
		v12 = 1
	end

	local v13 = color ~= nil
	local buf = buffer.create(v8 * v9 * 4)
	local runs = {}
	local partial = {}

	for i = 0, v9 - 1 do
		local v14 = nil

		for j = 0, v8 do
			local v15 = false

			if j < v8 then
				local v16

				if flag then
					v16 = v8 - 1 - j
				else
					v16 = j
				end

				local v17 = (i * v8 + v16) * 4
				local v18 = buffer.readu8(v7, v17 + 3)

				if v6 < 1 then
					v18 = math.round(v18 * v6)
				end

				if v18 > 0 then
					local v19 = buffer.readu8(v7, v17)
					local v20 = buffer.readu8(v7, v17 + 1)
					local v21 = buffer.readu8(v7, v17 + 2)

					if v13 then
						v19 = math.round(v19 * v10)
						v20 = math.round(v20 * v11)
						v21 = math.round(v21 * v12)
					end

					if v18 == 255 then
						local v22 = (i * v8 + j) * 4
						buffer.writeu8(buf, v22, v19)
						buffer.writeu8(buf, v22 + 1, v20)
						buffer.writeu8(buf, v22 + 2, v21)
						buffer.writeu8(buf, v22 + 3, 255)
						v15 = true
					else
						table.insert(partial, j)
						table.insert(partial, i)
						table.insert(partial, v19)
						table.insert(partial, v20)
						table.insert(partial, v21)
						table.insert(partial, v18)
					end
				end
			end

			if v15 and not v14 then
				v14 = j
			elseif not v15 and v14 then
				table.insert(runs, i)
				table.insert(runs, v14)
				table.insert(runs, j - v14)
				v14 = nil
			end
		end
	end

	local v14 = {
		buf = buf,
		w = v8,
		h = v9,
		runs = runs,
		partial = partial
	}
	v3[v4] = v14
	total5 += v8 * v9 * 4 + (#runs + #partial) * 8
	return v14
end

local function blend(buf, offset: number, p: number, p2: number, p3: number, p4: number)
	local v3 = p4 / 255
	local v4 = buffer.readu8(buf, offset + 3) / 255
	local v5 = v3 + v4 * (1 - v3)
	local v6 = v4 * (1 - v3)
	buffer.writeu8(buf, offset, (math.round((p * v3 + buffer.readu8(buf, offset) * v6) / v5)))
	buffer.writeu8(buf, offset + 1, (math.round((p2 * v3 + buffer.readu8(buf, offset + 1) * v6) / v5)))
	buffer.writeu8(buf, offset + 2, (math.round((p3 * v3 + buffer.readu8(buf, offset + 2) * v6) / v5)))
	buffer.writeu8(buf, offset + 3, (math.round(v5 * 255)))
end

local function blit(p, target, p2, p3: number, p4: number, flag: boolean, color: Color3?, p5: number?)
	local v3 = stampOf(p, p2, flag, color, p5)
	local w = v3.w
	local v4 = math.round(p2.anchor[1])
	local v5 = math.round(p2.anchor[2])
	local v6 = p3 + 38

	if flag then
		v4 = w - v4
	end

	local v7 = v6 - v4
	local v8 = p4 + 52 - v5
	local buf = v3.buf
	local runs = v3.runs

	for i = 1, #runs, 3 do
		local run = runs[i]
		local v9 = v8 + run

		if v9 < 0 or v9 >= 62 then
			continue
		end

		local run2 = runs[i + 1]
		local v10 = runs[i + 2]
		local v11 = v7 + run2

		if v11 < 0 then
			v10 += v11
			run2 -= v11
			v11 = 0
		end

		if v11 + v10 > 76 then
			v10 = 76 - v11
		end

		if v10 > 0 then
			buffer.copy(target, (v9 * 76 + v11) * 4, buf, (run * w + run2) * 4, v10 * 4)
		end
	end

	local partial = v3.partial

	for i = 1, #partial, 6 do
		local v9 = v7 + partial[i]
		local v10 = v8 + partial[i + 1]

		if not (v9 < 0 or v9 >= 76 or v10 < 0 or v10 >= 62) then
			blend(target, (v10 * 76 + v9) * 4, partial[i + 2], partial[i + 3], partial[i + 4], partial[i + 5])
		end
	end
end

local function blitSlow(p, buf, p2, p3: number, p4: number, flag: boolean, color: Color3?, value: number?)
	local v3 = 1 - math.clamp(value or 0, 0, 1)
	local v4 = pixels(p, p2)
	local frame = p2.frames[1]
	local v5 = frame[3]
	local v6 = frame[4]
	local v7 = math.round(p2.anchor[1])
	local v8 = math.round(p2.anchor[2])
	local v9 = p3 + 38

	if flag then
		v7 = v5 - v7
	end

	local v10 = v9 - v7
	local v11 = p4 + 52 - v8
	local v12, v13, v14

	if color then
		v12 = color.R
		v13 = color.G
		v14 = color.B
	else
		v12 = 1
		v13 = 1
		v14 = 1
	end

	local v15 = color ~= nil

	for i = 0, v6 - 1 do
		local v16 = v11 + i

		if v16 < 0 or v16 >= 62 then
			continue
		end

		local v17 = i * v5

		for j = 0, v5 - 1 do
			local v18

			if flag then
				v18 = v5 - 1 - j
			else
				v18 = j
			end

			local v19 = (v17 + v18) * 4
			local v20 = buffer.readu8(v4, v19 + 3)

			if v3 < 1 then
				v20 = math.round(v20 * v3)
			end

			if v20 == 0 then
				continue
			end

			local v21 = v10 + j

			if v21 < 0 or v21 >= 76 then
				continue
			end

			local v22 = (v16 * 76 + v21) * 4

			local v23 = buffer.readu8(v4, v19)
			local v24 = buffer.readu8(v4, v19 + 1)
			local v25 = buffer.readu8(v4, v19 + 2)

			if v15 then
				v23 = math.round(v23 * v12)
				v24 = math.round(v24 * v13)
				v25 = math.round(v25 * v14)
			end

			if v20 == 255 then
				buffer.writeu8(buf, v22, v23)
				buffer.writeu8(buf, v22 + 1, v24)
				buffer.writeu8(buf, v22 + 2, v25)
				buffer.writeu8(buf, v22 + 3, 255)
			else
				blend(buf, v22, v23, v24, v25, v20)
			end
		end
	end
end

local function canSpend(): boolean -- 2 equivalent calls inferred from this helper
	if not renderSteppedConnection then
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			total = 0

			if isStudio and os.clock() - lastTime >= 1 then
				lastTime = os.clock()
				script:SetAttribute("BakesPerSec", count2)
				script:SetAttribute("WritesPerSec", count3)
				script:SetAttribute("BakeMsPerSec", math.round(total4 * 100000) / 100)
				script:SetAttribute("StampMb", math.round(total5 / 1048576 * 100) / 100)
				script:SetAttribute("StampClears", count5)
				count2 = 0
				count3 = 0
				total4 = 0
			end
		end)
	end

	return total < 0.002
end

function CharacterBake.new(parent, zIndex: number)
	local editable, v3 = PixelArt.newEditable(vector2, "Bake")

	if editable then
		local baked = Instance.new("ImageLabel")
		baked.Name = "Baked"
		baked.BackgroundTransparency = 1
		baked.ResampleMode = Enum.ResamplerMode.Pixelated
		baked.ImageContent = Content.fromObject(editable)
		baked.Size = UDim2.fromOffset(76, 62)
		baked.Position = UDim2.fromOffset(-38, -52)
		baked.ZIndex = zIndex
		baked.Visible = false
		baked.Parent = parent
		countLive(1) -- inferred equivalent call
		return (setmetatable({
			label = baked,
			image = editable,
			cache = {},
			usedAt = {},
			cached = 0,
			key = nil
		}, CharacterBake))
	end

	fail("CharCanvas", `canvas: {v3 or "?"}`) -- inferred equivalent call
	return nil
end

local udim = UDim2.fromOffset(-100000, -100000)
function CharacterBake:setShown(shown: boolean)
	if shown == self.shown then
		return
	end

	self.shown = shown

	if shown then
		Pool.show(self.label, UDim2.fromOffset(-38, -52))
	else
		Pool.hide(self.label, udim)
	end
end

function CharacterBake:show(p, p2: string, items): boolean
	if p2 == self.key then
		return true
	end

	local v3 = self.cache[p2]

	if not v3 then
		if not canSpend() then -- inferred equivalent call
			return self.key ~= nil
		end

		local lastTime2 = os.clock()
		v3 = buffer.create(18848)
		local v4

		if isStudio and workspace:GetAttribute("BakeSlowBlit") == true then
			v4 = blitSlow
		else
			v4 = blit
		end

		for _, item in items do
			v4(p, v3, item[1], item[2], item[3], item[4], item[5], item[6])
		end

		local v5 = os.clock() - lastTime2
		total += v5
		count2 += 1
		total4 += v5

		if self.cached >= 16 then
			local v6 = 1e999
			local v7 = nil

			for k, v8 in self.usedAt do
				if not (v8 < v6) then
					continue
				end

				v7 = k
				v6 = v8
			end

			if v7 then
				self.cache[v7] = nil
				self.usedAt[v7] = nil

				if self.derived then
					self.derived[v7] = nil
				end

				self.cached -= 1
			end
		end

		self.cache[p2] = v3
		self.cached += 1
	end

	count4 += 1
	self.usedAt[p2] = count4
	self.image:WritePixelsBuffer(Vector2.zero, vector2, v3)
	count3 += 1
	self.key = p2
	return true
end

local function derivedOf(p, p2: string)
	p.derived = p.derived or {}
	local v3 = p.derived[p2]

	if not v3 then
		v3 = {}
		p.derived[p2] = v3
	end

	return v3
end

local function whiteOf(buf: buffer)
	local buf2 = buffer.create(18848)

	for i = 0, 4711 do
		local v3 = buffer.readu8(buf, i * 4 + 3)

		if v3 > 0 then
			buffer.writeu32(buf2, i * 4, v3 * 16777216 + 16777215)
		end
	end

	return buf2
end

local function ringOf(buf: buffer, p: number)
	local buf2 = buffer.create(18848)

	for i = 0, 61 do
		local v3 = i * 76

		for j = 0, 75 do
			if not (buffer.readu8(buf, (v3 + j) * 4 + 3) > 0) then
				continue
			end

			for k = -p, p do
				local v4 = i + k

				if not (v4 >= 0 and v4 < 62) then
					continue
				end

				local v5 = p - math.abs(k)

				for i2 = -v5, v5 do
					local v6 = j + i2

					if not (v6 >= 0 and v6 < 76) then
						continue
					end

					local v7 = (v4 * 76 + v6) * 4

					if buffer.readu8(buf, v7 + 3) == 0 then
						buffer.writeu32(buf2, v7, 4294967295)
					end
				end
			end
		end
	end

	return buf2
end

local function derivedBuffer(state, key: string, buf: buffer, p)
	local v3 = derivedOf(state, key)
	local v4 = v3[p]

	if v4 then
		return v4
	end

	if not canSpend() then -- inferred equivalent call
		return nil
	end

	local lastTime2 = os.clock()
	local selected

	if p == "flash" then
		selected = whiteOf(buf)
	else
		selected = ringOf(buf, p)
	end

	local v5 = os.clock() - lastTime2
	total += v5
	total4 += v5
	v3[p] = selected
	return selected
end

function CharacterBake:setFlash(imageTransparency: number)
	local flash2 = self.flash

	if imageTransparency >= 1 then
		if flash2 then
			flash2.label.ImageTransparency = 1
		end
	else
		if not flash2 then
			local editable = PixelArt.newEditable(vector2, "Bake")

			if not editable then
				return
			end

			local flash = Instance.new("ImageLabel")
			flash.Name = "Flash"
			flash.BackgroundTransparency = 1
			flash.ResampleMode = Enum.ResamplerMode.Pixelated
			flash.ImageContent = Content.fromObject(editable)
			flash.Size = UDim2.fromOffset(76, 62)
			flash.Position = UDim2.fromOffset(-38, -52)
			flash.ZIndex = self.label.ZIndex + 1
			flash.Visible = false
			flash.Parent = self.label.Parent
			flash2 = { label = flash, image = editable, key = nil }
			self.flash = flash2
			countLive(1) -- inferred equivalent call
		end

		local v3 = self.key and self.cache[self.key]
		local v4 = v3 and flash2.key ~= self.key and derivedBuffer(self, self.key, v3, "flash")

		if v4 then
			flash2.image:WritePixelsBuffer(Vector2.zero, vector2, v4)
			flash2.key = self.key
		end

		local visible

		if v3 == nil then
			visible = false
		else
			visible = self.shown == true
		end

		if flash2.label.Visible ~= visible then
			flash2.label.Visible = visible
		end

		flash2.label.ImageTransparency = imageTransparency
	end
end

function CharacterBake:setOutline(imageColor: Color3?, value: number?, value2: number?)
	local width = math.clamp(math.floor(value2 or 1), 1, 3)
	local outline2 = self.outline

	if imageColor then
		if not outline2 then
			local editable = PixelArt.newEditable(vector2, "Bake")

			if not editable then
				return
			end

			local outline = Instance.new("ImageLabel")
			outline.Name = "Outline"
			outline.BackgroundTransparency = 1
			outline.ResampleMode = Enum.ResamplerMode.Pixelated
			outline.ImageContent = Content.fromObject(editable)
			outline.Size = UDim2.fromOffset(76, 62)
			outline.Position = UDim2.fromOffset(-38, -52)
			outline.ZIndex = -50
			outline.Parent = self.label.Parent
			outline2 = { label = outline, image = editable, key = nil, width = nil }
			self.outline = outline2
			countLive(1) -- inferred equivalent call
		end

		local v3 = self.key and self.cache[self.key]
		local v4 = v3
			and (outline2.key ~= self.key or outline2.width ~= width)
			and derivedBuffer(self, self.key, v3, width)

		if v4 then
			outline2.image:WritePixelsBuffer(Vector2.zero, vector2, v4)
			outline2.key = self.key
			outline2.width = width
		end

		local v5

		if v3 == nil then
			v5 = false
		else
			v5 = self.shown == true
		end

		outline2.label.ImageColor3 = imageColor
		outline2.label.ImageTransparency = v5 and (value or 0) or 1
	elseif outline2 then
		outline2.label.ImageTransparency = 1
	end
end

local object3 = setmetatable({}, { __mode = "k" })
function CharacterBake.spriteOutline(p, p2, value: number?)
	if not (CharacterBake.enabled() and p2) then
		return nil
	end

	local pad = math.clamp(math.floor(value or 1), 1, 3)
	local v3 = object3[p2]
	local v4 = v3 and v3[pad]

	if v4 ~= nil then
		return v4 or nil
	end

	if not sheetImage(p, p2.sheet) then
		return nil
	end

	local frame = p2.frames[1]
	local v5 = frame[3]
	local v6 = frame[4]
	local v7 = pixels(p, p2)
	local v8 = v5 + pad * 2
	local v9 = v6 + pad * 2
	local editable = PixelArt.newEditable(Vector2.new(v8, v9), "Bake")

	if editable then
		local function solid(p3: number, p4: number): boolean -- 2 equivalent calls inferred from this helper
			return not (p3 < 0 or p4 < 0 or v5 <= p3 or v6 <= p4) and buffer.readu8(v7, (p4 * v5 + p3) * 4 + 3) > 0
		end

		local buf = buffer.create(v8 * v9 * 4)

		for i = 0, v9 - 1 do
			for j = 0, v8 - 1 do
				local v10 = j - pad
				local v11 = i - pad

				if solid(v10, v11) then -- inferred equivalent call
					continue
				end

				local flag = false

				for k = -pad, pad do
					local v12 = pad - math.abs(k)

					for i2 = -v12, v12 do
						if solid(v10 + i2, v11 + k) then -- inferred equivalent call
							flag = true
							break
						end
					end

					if flag then
						break
					end
				end

				if flag then
					buffer.writeu32(buf, (i * v8 + j) * 4, 4294967295)
				end
			end
		end

		editable:WritePixelsBuffer(Vector2.zero, Vector2.new(v8, v9), buf)
		countLive(1) -- inferred equivalent call
		local v10 = {
			content = Content.fromObject(editable),
			w = v8,
			h = v9,
			pad = pad,
			image = editable
		}
		local v11 = v3 or {}
		v11[pad] = v10
		object3[p2] = v11
		return v10
	else
		local v10 = v3 or {}
		v10[pad] = false
		object3[p2] = v10
		return nil
	end
end

function CharacterBake.destroy(data)
	data.image:Destroy()
	data.label:Destroy()
	countLive(-1) -- inferred equivalent call

	if data.outline then
		data.outline.image:Destroy()
		data.outline.label:Destroy()
		countLive(-1) -- inferred equivalent call
	end

	if data.flash then
		data.flash.image:Destroy()
		data.flash.label:Destroy()
		countLive(-1) -- inferred equivalent call
	end

	table.clear(data.cache)
	table.clear(data.usedAt)
end

return CharacterBake