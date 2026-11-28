local ContentProvider = game:GetService("ContentProvider")

local Create = require(script.Parent.UI.Create)
local Pool = require(script.Parent.Util.Pool)
local Figures = require(script.Parent.Figures)
local ZombieSprites = require(script.Parent.ZombieSprites)

local Figure = {}
Figure.__index = Figure

local v = nil
local lastTime = nil
local v2 = nil

function Figure.setHost(p)
	v2 = p
end

function Figure.warm()
	local parent = v2

	if lastTime or not parent then
		return
	end

	lastTime = os.clock()

	for _, image in ZombieSprites.images do
		Create("ImageLabel", {
			Name = "ZombieArt",
			Size = UDim2.fromOffset(2, 2),
			BackgroundTransparency = 1,
			Image = image,
			ImageRectOffset = Vector2.new(ZombieSprites.warm[1], ZombieSprites.warm[2]),
			ImageRectSize = Vector2.new(2, 2),
			Parent = parent
		})
	end
end

function Figure.spritesReady()
	if v ~= nil then
		return v
	end

	if #ZombieSprites.images == 0 or not lastTime then
		return false
	end

	local flag = true

	for _, image in ZombieSprites.images do
		local assetFetchStatus = ContentProvider:GetAssetFetchStatus(image)

		if assetFetchStatus == Enum.AssetFetchStatus.Failure or assetFetchStatus == Enum.AssetFetchStatus.TimedOut then
			v = false
			warn(`[Figure] zombie art failed to load ({image}), drawing zombies with shapes`)
			return false
		elseif assetFetchStatus ~= Enum.AssetFetchStatus.Success then
			flag = false
		end
	end

	if flag then
		v = true
		return flag
	end

	if os.clock() - lastTime > 30 then
		v = false
		warn("[Figure] zombie art took too long to load, drawing zombies with shapes")
	end

	return flag
end

local v3 = {}
local v4 = { normal = Figures.get, blood = Figures.blood, ghoul = Figures.ghoul }
local function cellsFor(id: string)
	local v5 = v3[id]

	if v5 == nil then
		local cell = ZombieSprites.cells[id]

		if cell == nil or cell.silhouette == nil then
			v5 = false
		else
			v5 = cell.normal ~= nil
		end

		if v5 then
			for k, v6 in v4 do
				local v7 = cell[k]

				if not (v7 and v7.sig ~= Figures.signature(v6(id))) then
					continue
				end

				warn(`[Figure] zombie art for {id} ({k}) is out of date, drawing it with shapes (tools/art/zombies/make.js)`)
				v5 = false
			end
		end

		v3[id] = v5
	end

	if v5 then
		return ZombieSprites.cells[id]
	end

	return nil
end

local function spriteCells(data) -- 1 equivalent call inferred from this helper
	local selected = data.id and cellsFor(data.id)

	if selected and selected[data.palette or "normal"] and Figure.spritesReady() then
		return selected
	end

	return nil
end

function Figure.new(parent, data)
	local self = setmetatable({}, Figure)
	self.recipe = data
	self.palette = data
	self.facing = 1
	self.tint = nil
	self.depth = nil
	self.walkPhase = 0

	self.root = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = parent
	})

	local shadow = data.shadow
	Create("Frame", {
		Name = "Shadow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(0, shadow.y),
		Size = UDim2.fromOffset(shadow.w, shadow.h),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = self.root
	}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })

	self.body = Create("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(0, data.pivotY),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = self.root
	})
	self.cells = spriteCells(data) -- inferred equivalent call

	if self.cells then
		self.image = Create("ImageLabel", {
			Name = "Art",
			BackgroundTransparency = 1,
			ZIndex = 1,
			Parent = self.body
		})

		self.overlay = Create("ImageLabel", {
			Name = "Tint",
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 2,
			Parent = self.body
		})

		self:placeSprite()
	else
		self.parts = {}

		for k, part in data.parts do
			local v5 = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(part.w, part.h),
				BackgroundColor3 = part.color,
				BorderSizePixel = 0,
				ZIndex = k,
				Parent = self.body
			})

			if part.round then
				Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = v5 })
			elseif part.corner then
				Create("UICorner", { CornerRadius = UDim.new(0, part.corner), Parent = v5 })
			end

			table.insert(self.parts, { frame = v5, spec = part, base = part.color })
		end

		self:layoutParts()
	end

	return self
end

local function applyCell(p, list)
	local res = ZombieSprites.res
	p.Image = ZombieSprites.images[list[1]]
	p.ImageRectOffset = Vector2.new(list[2], list[3])
	p.ImageRectSize = Vector2.new(list[4], list[5])
	p.Size = UDim2.fromOffset(list[4] / res, list[5] / res)
	p.Position = UDim2.fromOffset(-list[6] / res, -list[7] / res)
end

function Figure:placeSprite()
	local cells = self.cells
	local v5 = self.facing < 0 and "l" or "r"
	local v6 = cells[self.palette.palette or "normal"] or cells.normal
	applyCell(self.image, v6[v5])
	applyCell(self.overlay, cells.silhouette[v5])
end

function Figure:layoutParts()
	if self.cells then
		return
	end

	local pivotY = self.recipe.pivotY
	local v5 = math.sin(self.walkPhase) * 1.8

	for _, part in self.parts do
		local spec = part.spec
		local v6 = not spec.mirror and 1 or self.facing
		local v7 = spec.y - pivotY

		if spec.walk then
			v7 -= v5 * spec.walk
		end

		part.frame.Position = UDim2.fromOffset(spec.x * v6, v7)
		part.frame.Rotation = (spec.rotation or 0) * v6
	end
end

function Figure.setPosition(p, p2: number, p3: number)
	if not p.hidden then
		p.root.Position = UDim2.fromScale(p2, p3)
	end
end

function Figure:setFacing(facing: number)
	if facing ~= self.facing then
		self.facing = facing

		if self.cells then
			self:placeSprite()
		else
			self:layoutParts()
		end
	end
end

function Figure.setTilt(p, rotation: number)
	p.body.Rotation = rotation
end

function Figure:setWalkPhase(walkPhase: number)
	if walkPhase == self.walkPhase then
		return
	end

	self.walkPhase = walkPhase
	self.body.Position = UDim2.fromOffset(0, self.recipe.pivotY - math.abs((math.sin(walkPhase))) * 1.2)
	self:layoutParts()
end

function Figure:setTint(tint: Color3?, tintMix: number?)
	if tint == self.tint and tintMix == self.tintMix then
		return
	end

	self.tint = tint
	self.tintMix = tintMix
	self:paint()
end

function Figure:setPalette(palette)
	palette = palette or self.recipe

	if palette == self.palette then
		return
	end

	self.palette = palette

	if self.cells then
		self:placeSprite()
		return
	end

	for k, part in self.parts do
		part.base = palette.parts[k].color
	end

	self:paint()
end

function Figure:paint()
	local tint = self.tint
	local tintMix = self.tintMix

	if self.cells then
		local overlay = self.overlay

		if not tint then
			overlay.Visible = false
			return
		end

		overlay.ImageColor3 = tint
		overlay.ImageTransparency = not tintMix and 0 or 1 - tintMix
		overlay.Visible = true
	else
		for _, part in self.parts do
			local backgroundColor = part.base
			local frame = part.frame

			if tint then
				if tintMix then
					backgroundColor = backgroundColor:Lerp(tint, tintMix)
				else
					backgroundColor = tint
				end
			end

			frame.BackgroundColor3 = backgroundColor
		end
	end
end

function Figure:setScale(scale: number)
	if scale == (self.scale or 1) then
		return
	end

	self.scale = scale

	if not self.uiScale then
		self.uiScale = Create("UIScale", { Parent = self.root })
	end

	self.uiScale.Scale = scale
end

function Figure:setDepth(p: number)
	if p ~= self.depth then
		self.depth = p
		self.root.ZIndex = p
	end
end

function Figure:setVisible(flag: boolean)
	if flag == not self.hidden then
		return
	end

	self.hidden = not flag

	if flag then
		Pool.show(self.root)
	else
		Pool.hide(self.root)
	end
end

return Figure