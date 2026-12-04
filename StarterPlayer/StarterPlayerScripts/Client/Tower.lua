local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")

local Looks = require(ReplicatedStorage.Shared.Looks)
local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local Net = require(ReplicatedStorage.Shared.Net)
local Platformer = require(ReplicatedStorage.Shared.Platformer)
local TowerChunks = require(ReplicatedStorage.Shared.Defs.TowerChunks)
local TowerMap = require(ReplicatedStorage.Shared.TowerMap)
local Towers = require(ReplicatedStorage.Shared.Defs.Towers)
local CharacterArt = require(script.Parent.CharacterArt)
local Controls = require(script.Parent.Match.Controls)
local Create = require(script.Parent.UI.Create)
local Gamepad = require(script.Parent.Gamepad)
local Haptics = require(script.Parent.Haptics)
local InputMode = require(script.Parent.InputMode)
local Kit = require(script.Parent.UI.Kit)
local Look = require(script.Parent.Look)
local LowEnd = require(script.Parent.LowEnd)
local Glow = require(script.Parent.Pixel.Glow)
local PetFollow = require(script.Parent.PetFollow)
local Render = require(script.Parent.Pixel.Render)
local Sounds = require(script.Parent.Sounds)
local Sprites = require(script.Parent.Pixel.Sprites)
local TowerHud = require(script.Parent.UI.TowerHud)
local TowerSky = require(script.Parent.TowerSky)

local isStudio = RunService:IsStudio()
local tile = Platformer.TILE

local color = Color3.fromRGB(255, 205, 90)

local v = { 0.5, 1.2 }

local v2 = {
	{ "TowerJumpHeight", "jumpHeight", "jump" },
	{ "TowerAirControl", "airControl", "air" },
	{ "TowerCoyote", "coyote", "coyote" },
	{ "TowerJumpBuffer", "buffer", "buffer" },
	{ "TowerFallSpeed", "maxFall", "fall" },
	{ "TowerRunSpeed", "run", "run" },
	{ "TowerGravity", "gravity", "gravity" },
	{ "TowerIceAccel", "iceAccel", "ice" },
	{ "TowerJumpCut", "jumpCut", "cut" },
	{ "TowerGroundAccel", "groundAccel", "accel" },
	{ "TowerAirAccel", "airAccel", "airAccel" },
	{ "TowerAirStop", "airStop", "airStop" }
}

local set = { [Enum.KeyCode.Space] = true, [Enum.KeyCode.W] = true, [Enum.KeyCode.Up] = true }
local v3 = { Enum.KeyCode.S, Enum.KeyCode.Down }
local v4 = { Enum.KeyCode.A, Enum.KeyCode.Left }
local v5 = { Enum.KeyCode.D, Enum.KeyCode.Right }

local v6 = { 260, 520 }

local v7 = {
	Color3.fromRGB(226, 72, 72),
	Color3.fromRGB(255, 214, 74),
	Color3.fromRGB(120, 210, 110),
	Color3.fromRGB(248, 250, 255),
	Color3.fromRGB(140, 206, 236)
}

local v8 = { Color3.fromRGB(255, 220, 90), Color3.fromRGB(248, 250, 255), Color3.fromRGB(120, 210, 110) }

local v9 = { 6, 10 }
local v10 = {
	small = 5 * tile,
	big = 3.5 * tile
}
local _ = { small = 7, big = 12 }
local v11 = { small = 456, big = 590 }
local v12 = { small = 0.15, big = 0.2 }

local v13 = 12 * tile

local v14 = {
	sky = {
		Color3.fromRGB(34, 46, 84),
		Color3.fromRGB(46, 38, 82),
		Color3.fromRGB(52, 64, 96),
		Color3.fromRGB(16, 20, 52),
		Color3.fromRGB(10, 30, 42)
	},
	wall = Color3.fromRGB(86, 92, 112),
	wallTop = Color3.fromRGB(132, 138, 160),
	plank = Color3.fromRGB(236, 242, 255),
	plankTop = Color3.fromRGB(255, 255, 255),
	plankBase = Color3.fromRGB(196, 214, 236),
	ice = Color3.fromRGB(140, 206, 236),
	iceTop = Color3.fromRGB(226, 248, 255),
	crumble = Color3.fromRGB(120, 180, 220),
	bounce = Color3.fromRGB(226, 72, 72),
	bounceTop = Color3.fromRGB(255, 220, 90),
	block = Color3.fromRGB(200, 70, 70),
	blockTop = Color3.fromRGB(120, 200, 96),
	cannon = Color3.fromRGB(70, 74, 90),
	mover = Color3.fromRGB(196, 58, 64),
	moverTop = Color3.fromRGB(246, 236, 236),
	pole = Color3.fromRGB(230, 230, 236),
	flag = Color3.fromRGB(70, 200, 110),
	goal = Color3.fromRGB(255, 214, 74),
	gift = Color3.fromRGB(226, 72, 72),
	ribbon = Color3.fromRGB(255, 214, 74),
	elf = Color3.fromRGB(120, 190, 96),
	elfHat = Color3.fromRGB(220, 50, 60),
	snow = Color3.fromRGB(248, 250, 255),
	wind = Color3.fromRGB(220, 236, 255)
}

local Tower = {}
Tower.__index = Tower

local function screenGui(name: string, displayOrder: number, ignoreGuiInset: boolean, parent)
	local screenInsets

	if ignoreGuiInset then
		screenInsets = Enum.ScreenInsets.None
	end

	return Create("ScreenGui", {
		Name = name,
		DisplayOrder = displayOrder,
		IgnoreGuiInset = ignoreGuiInset,
		ScreenInsets = screenInsets,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = parent
	})
end

local function isTyping()
	if UserInputService:GetFocusedTextBox() ~= nil then
		return true
	end

	local success, result = pcall(function()
		local chatInputBarConfiguration = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
		return chatInputBarConfiguration ~= nil and chatInputBarConfiguration.IsFocused
	end)

	return success and result == true
end

local function anyDown(items): boolean
	for _, item in items do
		if UserInputService:IsKeyDown(item) then
			return true
		end
	end

	return false
end

local function block(parent, p: number, p2: number, p3: number, p4: number, backgroundColor: Color3, backgroundColor2: Color3?, value: number?) -- 3 equivalent calls inferred from this helper
	local parent2 = Create("Frame", {
		Position = UDim2.fromScale(p, p2),
		Size = UDim2.fromScale(p3, p4),
		BackgroundColor3 = backgroundColor,
		BorderSizePixel = 0,
		ZIndex = value or 1,
		Parent = parent
	})

	if backgroundColor2 then
		Create("Frame", {
			Name = "Top",
			Size = UDim2.fromScale(1, 0.25),
			BackgroundColor3 = backgroundColor2,
			BorderSizePixel = 0,
			ZIndex = value or 1,
			Parent = parent2
		})
	end

	return parent2
end

function Tower.new(lobby, p: string, onExit, data)
	local object = setmetatable({}, Tower)
	local def = Towers.byId[p] or Towers.list[1]
	object.lobby = lobby
	object.def = def
	object.milestoneSteps = {}

	for _, v15 in def.milestones or {} do
		object.milestoneSteps[v15.step] = true
	end

	object.onExit = onExit
	object.params = Platformer.towerParams()
	object.stacked = def.rows == nil

	if object.stacked then
		object.map = TowerMap.build(def, TowerChunks, Platformer.towerParams())

		if data and data.step then
			TowerMap.ensureStep(object.map, data.step + 20)
		end
	else
		object.map = Platformer.compile(def)
	end

	object.connections = {}
	object.sprites = Sprites.shared()
	local unit = object.sprites.unit

	local view = lobby.view
	object.hidden = {}

	for _, v15 in { view.groundGui, view.gameGui, view.underGui, view.hudGui } do
		if not (v15 and v15.Enabled) then
			continue
		end

		v15.Enabled = false
		table.insert(object.hidden, v15)
	end

	local parent = view.gameGui.Parent
	object.groundGui = screenGui("TowerGround", -1, true, parent)
	object.gameGui = screenGui("TowerView", 0, true, parent)
	object.hudGui = Create("ScreenGui", {
		Name = "TowerHud",
		DisplayOrder = 1,
		IgnoreGuiInset = false,
		ScreenInsets = nil,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = parent
	})

	if not object.stacked then
		object.sky = Create("Frame", {
			Name = "Sky",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = v14.sky[1],
			BorderSizePixel = 0,
			Parent = object.groundGui
		})
	end

	local v15 = Create("Frame", {
		Name = "World",
		Size = UDim2.fromOffset(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = object.groundGui
	})

	local v16 = Create("Frame", {
		Name = "World",
		Size = UDim2.fromOffset(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = object.gameGui
	})

	object.groundWorld = v15
	object.world = v16

	local gameGui = object.gameGui
	local view2 = {
		world = v16,
		groundWorld = v15,
		uiScale = Create("UIScale", { Parent = v16 }),
		groundScale = Create("UIScale", { Parent = v15 }),
		cameraX = object.map.width / 2,
		cameraY = object.map.startY,
		scale = 1,
		screenSize = Vector2.new(1, 1)
	}

	function view2.readScreenSize(_)
		local screenSize = gameGui.AbsoluteSize

		if screenSize.X <= 0 or screenSize.Y <= 0 then
			screenSize = workspace.CurrentCamera.ViewportSize
		end

		return screenSize
	end

	object.view = view2
	table.insert(object.connections, Render.attach(view2, unit, object.sprites.data.zoom, 1.3))

	if object.stacked then
		local updateScale = view2.updateScale

		function view2:updateScale()
			updateScale(self)
			object:fitScale(self)
		end
		view2:updateScale()
		view2.cameraPosition = nil
		view2:setCamera(view2.cameraX, view2.cameraY)
	end

	table.insert(object.connections, gameGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		view2:updateScale()
		view2.cameraPosition = nil
		view2:setCamera(view2.cameraX, view2.cameraY)
	end))

	object.chunkViews = {}
	object.moverViews = {}
	object.markerViews = {}
	object.elfViews = {}
	object.giftSlots = setmetatable({}, { __mode = "k" })
	object.cannonViews = {}
	object.snowballs = {}
	object.gifts = data and data.gifts or 0

	if object.stacked then
		object.skyView = TowerSky.new(parent, object)
		object:drawGround(v15)
		object:createBoard(v15)
	else
		object:drawTiles(v15)

		for _, marker in object.map.markers do
			object:drawMarker(v16, marker, unit)
		end
	end

	object.characterLayer = Create("Frame", {
		Name = "Players",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = v16
	})

	object.character = CharacterArt.class(true).new(object.characterLayer, Look.get(), 76)
	object.character:setGunHidden(true)

	if object.character.shadow and object.character.shadow.label then
		object.character.shadow.label.Visible = false
	end

	object.character:setDepth(10)
	object.facing = 1
	object.walkPhase = 0
	object.pose = { idle = 0, emote = {} }
	object.peers = {}
	object.pet = object:newPet(9)

	object.body = Platformer.newBody(object.map, workspace:GetServerTimeNow())

	if data then
		local body = object.body
		local body2 = object.body
		local x = data.x
		local y = data.y
		body.x = x
		body2.y = y
	end

	local x = object.body.x
	local y = object.body.y
	object.prevX = x
	object.prevY = y
	object.accumulator = 0
	object.jumpQueued = false
	object.touchJumpHeld = false
	object.padJumpHeld = false
	object.reached = {}
	object.runStart = nil
	object.bestHeight = 0
	object.topRows = 0
	object.step = data and data.step or 0
	object.best = data and data.best or 0
	object.sendTimer = 0
	object.clientState = Net.get("ClientState")

	for _, v17 in object.map.markers or {} do
		if v17.kind == "G" then
			object.topRows = math.floor((object.map.startY - v17.y) / tile + 0.5)
		end
	end

	object.cameraY = object.body.y - 38

	object:createHud(data)
	object:bindInput()
	object:readTunables()
	object:draw(0)
	return object
end

function Tower:drawTiles(p)
	local map = self.map
	local unit = self.sprites.unit

	for i = 1, map.rows do
		local v15 = 1

		while v15 <= map.cols do
			local v16 = map.cells[i][v15]

			if v16 ~= "." then
				local v17 = v15

				while v15 + 1 <= map.cols and map.cells[i][v15 + 1] == v16 do
					v15 += 1
				end

				self:drawRun(p, v16, v17, v15, i, unit, i == 1 or map.cells[i - 1][v17] ~= "#")
			end

			v15 += 1
		end
	end
end

local v15 = { "log", "gift", "candy", "ice", "crystal" }
local v16 = { ["="] = "", ["~"] = "_slick", x = "_crumble", ["^"] = "_bounce" }

function Tower:artRun(parent, p: string, p2: number, p3: number, p4: number)
	local sprites = self.sprites
	local map = self.map
	local v17 = map.rowChunk and map.rowChunk[p4]
	local v18 = v17 and map.chunks[v17]
	local v19 = {}
	local v20 = p3 - p2 + 1

	if p == TowerMap.PERCH then
		if not sprites:get("tower_perch") then
			return nil
		end

		for _ = 1, v20 do
			table.insert(v19, "tower_perch")
		end
	elseif
		p == "="
		and v20 == 4
		and map.rowStep
		and self.milestoneSteps[map.rowStep[p4] or -1]
		and sprites:get("tower_rest")
	then
		v19 = { "tower_rest" }
	elseif
		p == "="
		and v20 == 8
		and map.rowStep
		and map.rowStep[p4] == map.starAt * TowerMap.STEPS
		and sprites:get("tower_bigstar")
	then
		v19 = { "tower_bigstar" }
	elseif p == "#" and self.stacked and sprites:get("tower_block") then
		for _ = 1, v20 do
			table.insert(v19, "tower_block")
		end
	else
		local v21

		if p == "_" then
			v21 = "tower_base"
		elseif v16[p] and v18 then
			v21 = `tower_{v15[math.clamp(v18.section or 1, 1, #v15)]}{v16[p]}`
		else
			return nil
		end

		if v20 == 1 and p ~= "_" then
			table.insert(v19, `{v21}_one`)
		else
			for i = 1, v20 do
				local v22

				if i == 1 then
					v22 = `{v21}_l`
				elseif i == v20 then
					v22 = `{v21}_r`
				else
					v22 = `{v21}_m`
				end

				table.insert(v19, v22)
			end
		end

		for _, v22 in v19 do
			if not sprites:get(v22) then
				return nil
			end
		end
	end

	local create = Create("Frame", {
		Position = UDim2.fromScale((p2 - 1) * tile, (p4 - 1) * tile),
		Size = UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = parent
	})

	local holder = sprites:holder(create, 2)
	local result = {}

	for k, name in v19 do
		local slot = Sprites.slot(holder, 1)
		local flipped

		if p == TowerMap.PERCH then
			flipped = map.cols - 1 <= p2
		else
			flipped = false
		end

		sprites:apply(slot, sprites:get(name), 1, flipped, 1, (k - 1) * 15 + (flipped and 15 or 0), 0)

		table.insert(result, {
			slot = slot,
			name = name,
			flipped = flipped,
			ox = (k - 1) * 15
		})
	end

	return create, result
end

function Tower:drawRun(p, p2: string, p3: number, p4: number, p5: number, p6: number, flag: boolean)
	local artRun, v17 = self:artRun(p, p2, p3, p4, p5)

	if artRun then
		return artRun, v17
	end

	local v18 = (p3 - 1) * tile
	local v19 = (p5 - 1) * tile
	local v20 = (p4 - p3 + 1) * tile
	local v21 = p6 * 7
	local v22 = v14.wall
	local v23 = v14.wallTop
	local v24 = tile

	if p2 == "=" then
		v22 = v14.plank
		v23 = v14.plankTop
		v24 = v21
	elseif p2 == "_" then
		v22 = v14.plankBase
		v23 = v14.plankTop
		v24 = v21 * 1.5
	elseif p2 == "~" then
		v22 = v14.ice
		v23 = v14.iceTop
		v24 = v21
	elseif p2 == "x" then
		v22 = v14.crumble
		v23 = v14.iceTop
		v24 = v21
	elseif p2 == "^" then
		v22 = v14.bounce
		v23 = v14.bounceTop
		v24 = v21 * 2
	elseif p2 == "<" or p2 == ">" then
		v22 = v14.cannon
		v23 = v14.wallTop
	elseif p2 == TowerMap.PERCH then
		v22 = v14.cannon
		v23 = v14.bounceTop
		v24 = v21 * 0.6
	elseif p2 == "#" and self.stacked then
		v22 = v14.block
		v23 = v14.blockTop
	end

	if not flag then
		v23 = nil
	end

	return block(p, v18, v19, v20, v24, v22, v23)
end

local color2 = Color3.fromRGB(84, 60, 48)

function Tower:drawGround(parent)
	local map = self.map

	local cols = map.cols
	local sprites = self.sprites
	local towerBaseM = sprites:get("tower_base_m")

	if towerBaseM then
		local v17 = -20 * tile
		local v18 = tile * 12 / 15
		local v19 = (cols + 40) * tile
		local v20 = tile * 8
		Create("Frame", {
			Position = UDim2.fromScale(v17, v18),
			Size = UDim2.fromScale(v19, v20),
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			ZIndex = 1,
			Parent = parent
		})

		local towerFloor = sprites:holder(parent, 1)
		towerFloor.Name = "TowerFloor"

		for i = -19, cols + 20 do
			sprites:apply(Sprites.slot(towerFloor, 1), towerBaseM, 1, false, 1, (i - 1) * 15, 0)
		end
	else
		block(parent, 0, 0, cols * tile, tile * 6, v14.wall, v14.plankTop)
	end

	local towerGround = self.sprites:get("tower_ground")

	if towerGround then
		local towerGroundArt = self.sprites:holder(parent, 0)
		towerGroundArt.Name = "TowerGroundArt"
		towerGroundArt.Position = UDim2.fromScale(map.cols * tile / 2, 0)
		self.sprites:apply(Sprites.slot(towerGroundArt, 1), towerGround, 1)
	end
end

function Tower:createBoard(parent)
	local success, towerBoard = pcall(require, script.Parent.UI.TowerBoard)

	if not success then
		return
	end

	local size = towerBoard.SIZE
	local v17 = size.Y / size.X

	local map = self.map
	local function roomOver(p: number, p2: number)
		for i = 0, -12, -1 do
			for j = (math.floor)(p) + 1, math.ceil(p2) do
				if map.lookup(j, i) ~= "." then
					return -i - 0.3
				end
			end
		end

		return 1e999
	end

	local v18 = math.clamp(towerBoard.PODIUM_X or size.X, 0, size.X) / size.X
	local v19 = math.clamp(towerBoard.PODIUM_TOP or 0, 0, size.Y) / size.Y
	local v20 = 6.4
	local v21 = 2.6

	while v20 >= 2.6 do
		local v22 = v20 * v17
		local v23 = 1.4 + v20 * v18

		if v22 <= roomOver(1.4, v23) then
			if v18 >= 1 then
				v21 = v20
				break
			end

			local v24 = roomOver(v23, v20 + 1.4)

			if v22 * (1 - v19) <= v24 then
				v21 = v20
				break
			end
		end

		v20 -= 0.1
	end

	local v22 = v21 * tile
	local v23 = v22 * v17
	local parent2 = Create("Frame", {
		Name = "TowerBoardHolder",
		Position = UDim2.fromScale(1.4 * tile, -v23),
		Size = UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 1,
		Parent = parent
	})

	Create("UIScale", {
		Scale = v22 / towerBoard.SIZE.X,
		Parent = parent2
	})
	self.boardCenter = 1.4 * tile + v22 / 2
	self.board = towerBoard.new(parent2, {
		onViewAll = function()
			self:openBoard()
		end
	})

	self.board:setData(self.lobby:leaderboardData("tower"))
	self.boardAskedAt = -1e999
end

function Tower:openBoard()
	self.lobby:openMenu("Leaderboard", "tower")
end

function Tower.setBoardData(p, p2)
	if p.board then
		p.board:setData(p2)
	end
end

function Tower:updateBoard(p: number)
	if not self.board then
		return
	end

	if p - self.boardAskedAt >= 60 then
		self.boardAskedAt = p
		self.lobby:requestLeaderboard("tower")
	end

	if p - (self.boardTickAt or -1e999) >= 1 then
		self.boardTickAt = p
		self.board:update()
	end

	local boardNear

	if math.abs(self.body.x - self.boardCenter) < 4 * tile then
		boardNear = self.body.y > -tile * 2
	else
		boardNear = false
	end

	if boardNear ~= self.boardNear then
		self.boardNear = boardNear

		if self.hud and self.hud.setBoardPrompt then
			self.hud:setBoardPrompt(boardNear)
		end
	end
end

function Tower:drawChunk(p: number)
	local map = self.map
	local chunk = map.chunks[p]
	local unit = self.sprites.unit
	local ground = Create("Frame", {
		Name = `Chunk{p}`,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = self.groundWorld
	})

	local v17 = Create("Frame", {
		Name = `Chunk{p}`,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = self.world
	})

	local v18 = {
		ground = ground,
		live = v17,
		crumbles = {},
		gifts = {},
		bounces = {}
	}

	for k, row in chunk.rows do
		local row2 = chunk.top + k - 1
		local c2 = 2

		while c2 <= map.cols - 1 do
			local v19 = string.sub(row, c2, c2)

			if v19 ~= "." and v19 ~= "E" and v19 ~= "B" then
				local c1 = c2

				while c2 + 1 <= map.cols - 1 and string.sub(row, c2 + 1, c2 + 1) == v19 do
					c2 += 1
				end

				local v20 = not (k > 1) and "." or string.sub(chunk.rows[k - 1], c1, c1)

				if v19 == "x" then
					local frame, slots = self:drawRun(v17, "x", c1, c2, row2, unit, true)
					table.insert(v18.crumbles, {
						key = TowerMap.runKey(map, c1, row2),
						frame = frame,
						x = (c1 - 1) * tile,
						slots = slots,
						art = 1
					})
				else
					local _, slots = self:drawRun(
						ground,
						v19,
						c1,
						c2,
						row2,
						unit,
						v19 ~= "#" or not TowerMap.SOLID[v20]
					)

					if v19 == "^" and slots then
						table.insert(v18.bounces, {
							row = row2,
							c1 = c1,
							c2 = c2,
							slots = slots,
							art = 1
						})
					end
				end
			end

			c2 += 1
		end
	end

	for k, v19 in self.def.milestones or {} do
		local step = v19.step

		if not ((p - 1) * TowerMap.STEPS < step and step <= p * TowerMap.STEPS and self.gifts // 2 ^ (k - 1) % 2 == 0) then
			continue
		end

		if not (step ~= self.def.topStep or not (step <= (self.best or 0))) then
			continue
		end

		local v20, v21 = TowerMap.stepSpot(map, step)

		if not (step ~= self.def.topStep or not (v20 and v21 and self:drawRewardGift(v18, v17, step))) then
			continue
		end

		local towerGift = self.sprites:get("tower_gift")

		if v20 and v21 and towerGift then
			local v22 = towerGift.frames[1][3]
			local v23 = towerGift.frames[1][4]
			local create = Create("Frame", {
				Name = "TowerGiftBox",
				Position = UDim2.fromScale(v20 - math.floor(v22 / 2) * unit, v21 - v23 * unit),
				Size = UDim2.fromScale(v22 * unit, v23 * unit),
				BackgroundTransparency = 1,
				ZIndex = 4,
				Parent = v17
			})

			local slot = Sprites.slot(self.sprites:holder(create, 4), 1)
			self.sprites:apply(slot, towerGift, 1)
			self.giftSlots[create] = { slot = slot, art = towerGift }
			v18.gifts[step] = create
		elseif v20 and v21 then
			local v22 = tile * 0.9
			local parent = block(v17, v20 - v22 / 2, v21 - v22, v22, v22, v14.gift, nil, 4) -- inferred equivalent call
			Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromScale(0.2, 1),
				BackgroundColor3 = v14.ribbon,
				BorderSizePixel = 0,
				ZIndex = 5,
				Parent = parent
			})

			v18.gifts[step] = parent
		end
	end

	local topStep = self.def.topStep

	if topStep and (p - 1) * TowerMap.STEPS < topStep and topStep <= p * TowerMap.STEPS then
		self:drawRewardFloor(ground, v17, topStep)
	end

	self.chunkViews[p] = v18
end

function Tower:rewardRun(p: number)
	local map = self.map
	local v17, v18 = TowerMap.stepSpot(map, p)

	if not (v17 and v18) then
		return nil, nil, nil
	end

	local v19 = math.floor(v18 / tile + 0.5) + 1
	local v20 = math.floor(v17 / tile) + 1
	local cell = Platformer.cell(map, v20, v19)
	local v21 = v20

	while v20 > 2 and Platformer.cell(map, v20 - 1, v19) == cell do
		v20 -= 1
	end

	while v21 < map.cols - 1 and Platformer.cell(map, v21 + 1, v19) == cell do
		v21 += 1
	end

	return (v20 - 1) * tile, v21 * tile, v18
end

function Tower:drawRewardFloor(p, _, p2: number)
	local sprites = self.sprites
	local rewardRun, v17, v18 = self:rewardRun(p2)
	local campEventGifts = sprites:get("camp_EventGifts")

	if not rewardRun or not v17 or not v18 or not campEventGifts or v17 - rewardRun < 6 * tile then
		return
	end

	local unit = sprites.unit
	local v19 = campEventGifts.anchor[1]

	for _, v20 in { -1, 1 } do
		local rewardDecor = sprites:holder(p, 2)
		rewardDecor.Name = "RewardDecor"
		local v21

		if v20 < 0 then
			v21 = rewardRun + (v19 + 1) * unit
		else
			v21 = v17 - (v19 + 1) * unit
		end

		rewardDecor.Position = UDim2.fromScale(sprites:snap(v21), sprites:snap(v18))
		sprites:apply(Sprites.slot(rewardDecor, 1), campEventGifts, 1, v20 > 0)
	end
end

function Tower:drawRewardGift(p, p2, p3: number): boolean
	local sprites = self.sprites
	local art = sprites:get("tower_reward_gift")
	local scale

	if art then
		scale = 1
	else
		art = sprites:get("tower_gift")
		scale = 2
	end

	local rewardRun, v17, v18 = self:rewardRun(p3)

	if not (art and rewardRun and v17 and v18) then
		return false
	end

	local unit = sprites.unit
	local v19 = art.frames[1][3] * scale
	local v20 = art.frames[1][4] * scale
	local snapped = sprites:snap((rewardRun + v17) / 2 - v19 / 2 * unit)
	local snapped2 = sprites:snap(v18 - 1.25 * tile - v20 * unit)
	local box = Create("Frame", {
		Name = "TowerRewardGift",
		Position = UDim2.fromScale(snapped, snapped2),
		Size = UDim2.fromScale(v19 * unit, v20 * unit),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = p2
	})

	local holder = sprites:holder(box, 4)
	local slot = Sprites.slot(holder, 1)

	local anchor = art.anchor or { 0, 0 }
	sprites:apply(slot, art, 1, false, scale, anchor[1] * scale, anchor[2] * scale)
	self.giftSlots[box] = {
		slot = slot,
		art = art,
		scale = scale,
		ox = anchor[1] * scale,
		oy = anchor[2] * scale
	}
	p.gifts[p3] = box
	self.reward = {
		box = box,
		live = p2,
		glow = Glow.attach(holder, "towerReward", 46, color, v19 / 2, v20 / 2),
		x = snapped,
		y = snapped2,
		bob = 0,
		width = v19 * unit,
		height = v20 * unit,
		sparkleAt = 0,
		sparkles = {}
	}

	return true
end

function Tower:clearReward()
	local reward = self.reward

	if reward then
		self.reward = nil

		for _, sparkle in reward.sparkles do
			sparkle.holder:Destroy()
		end
	end
end

function Tower:updateReward(at: number)
	local reward = self.reward

	if not reward then
		return
	end

	if not reward.box.Parent then
		self:clearReward()
		return
	end

	local unit = self.sprites.unit
	local bob = math.floor(math.sin(at * 1.8) * 1.5 + 0.5) * unit

	if bob ~= reward.bob then
		reward.bob = bob
		reward.box.Position = UDim2.fromScale(reward.x, reward.y + bob)
	end

	local glow = reward.glow

	if glow and glow.Parent then
		glow.ImageTransparency = (LowEnd.low() or not Glow.enabled()) and 1
			or (0.5 - math.sin(at * 2.6) * 0.5) * 0.15 + 0.55
	end

	local fxPetGoldSparkle = self.sprites:get("fx_pet_gold_sparkle")
	local sparkles = reward.sparkles

	if fxPetGoldSparkle and reward.sparkleAt <= at and #sparkles < 3 and not LowEnd.low() then
		reward.sparkleAt = at + v[1] + math.random() * (v[2] - v[1])
		local rewardSparkle = self.sprites:holder(reward.live, 5)
		rewardSparkle.Name = "RewardSparkle"
		local v17 = reward.x + (math.random() * 1.2 - 0.1) * reward.width
		local v18 = reward.y + reward.bob + (math.random() * 1.2 - 0.1) * reward.height
		rewardSparkle.Position = UDim2.fromScale(self.sprites:snap(v17), self.sprites:snap(v18))
		local slot = Sprites.slot(rewardSparkle, 1)
		self.sprites:apply(slot, fxPetGoldSparkle, 1)
		table.insert(sparkles, { holder = rewardSparkle, slot = slot, at = at, frame = 1 })
	end

	for i = #sparkles, 1, -1 do
		local sparkle = sparkles[i]
		local frame = math.floor((at - sparkle.at) * 14) + 1

		if fxPetGoldSparkle and not (#fxPetGoldSparkle.frames < frame) and sparkle.holder.Parent then
			if frame ~= sparkle.frame then
				sparkle.frame = frame
				self.sprites:apply(sparkle.slot, fxPetGoldSparkle, frame)
			end
		else
			sparkle.holder:Destroy()
			table.remove(sparkles, i)
		end
	end
end

function Tower:dropChunk(p: number)
	local chunkView = self.chunkViews[p]

	if chunkView then
		chunkView.ground:Destroy()
		chunkView.live:Destroy()
		self.chunkViews[p] = nil
	end
end

function Tower:updateChunks()
	local map = self.map
	local view = self.view
	local v17 = view.screenSize.Y / 2 / view.scale
	local cameraY = self.cameraY
	local v18 = cameraY - v17 * 3.4
	local v19 = cameraY + v17 * 3.4
	TowerMap.ensure(map, (math.floor(v18 / tile)))

	for k, chunk in map.chunks do
		local v20 = (chunk.top - 1) * tile
		local v21 = chunk.bottom * tile
		local v22

		if v18 <= v21 then
			v22 = v20 <= v19
		else
			v22 = false
		end

		if v22 and not self.chunkViews[k] then
			self:drawChunk(k)
		elseif not v22 and self.chunkViews[k] then
			local v23 = math.min(math.abs(v20 - cameraY), (math.abs(v21 - cameraY)))

			if v17 * 2 * 3 < v23 then
				self:dropChunk(k)
			end
		end
	end

	if self.skyView then
		self.skyView:update()
	end
end

function Tower:bounceBurst(data)
	local surfaceRow = data.surfaceRow
	local v17 = math.floor(data.x / tile) + 1

	for _, chunkView in self.chunkViews do
		for _, bounce in chunkView.bounces do
			if bounce.row == surfaceRow and bounce.c1 - 1 <= v17 and v17 <= bounce.c2 + 1 then
				bounce.hitAt = os.clock()
			end
		end
	end

	self.pops = self.pops or {}
	local world = self.world
	local unit = self.sprites.unit
	local x = data.x
	local v18 = surfaceRow and (surfaceRow - 1) * tile or data.y

	for i = 1, 10 do
		local v19 = -1.5707963267948966 + (math.random() - 0.5) * 0.9
		local v20 = 280 + math.random() * 220
		local v21 = (i % 2 + 1) * unit
		local frame = Create("Frame", {
			Name = "BounceBit",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(x, v18),
			Size = UDim2.fromScale(v21, v21),
			BackgroundColor3 = v8[(i - 1) % #v8 + 1],
			BorderSizePixel = 0,
			ZIndex = 8,
			Parent = world
		})

		table.insert(self.pops, {
			frame = frame,
			x = x + (math.random() - 0.5) * tile,
			y = v18,
			vx = math.cos(v19) * v20,
			vy = math.sin(v19) * v20,
			age = 0,
			life = 0.45 + math.random() * 0.2
		})
	end
end

function Tower:updateBounces(p: number)
	for _, chunkView in self.chunkViews do
		for _, bounce in chunkView.bounces do
			local art = ((p + bounce.c1 * 0.17 + bounce.row * 0.29) % 1.1 < 0.14 or bounce.hitAt and p - bounce.hitAt < 0.2)
				and 2
				or 1

			if art == bounce.art then
				continue
			end

			bounce.art = art

			for _, slot in bounce.slots do
				local v17 = self.sprites:get(slot.name)

				if v17 then
					self.sprites:apply(
						slot.slot,
						v17,
						math.min(art, #v17.frames),
						slot.flipped,
						1,
						slot.ox + (slot.flipped and 15 or 0),
						0
					)
				end
			end
		end
	end
end

function Tower:updateCrumbles(p: number)
	local map = self.map

	for k, chunkView in self.chunkViews do
		local crumbleTime = map.chunks[k].crumbleTime or 0.8

		for _, crumble in chunkView.crumbles do
			local v17 = map.crumble[crumble.key]
			local visible = true
			local v18 = 0

			if v17 then
				local v19 = p - v17

				if crumbleTime <= v19 and v19 < crumbleTime + 3 then
					visible = false
				elseif v19 < crumbleTime then
					v18 = math.sin(v19 * 60) * 1.5
				end
			end

			local frame = crumble.frame

			if crumble.slots then
				local art = v17 and p - v17 < crumbleTime and (p - v17 < crumbleTime / 2 and 2 or 3) or 1

				if art ~= crumble.art then
					crumble.art = art

					for _, slot in crumble.slots do
						local v19 = self.sprites:get(slot.name)

						if v19 then
							self.sprites:apply(slot.slot, v19, math.min(art, #v19.frames), false, 1, slot.ox, 0)
						end
					end
				end
			end

			if frame.Visible ~= visible then
				frame.Visible = visible
			end

			local udim = UDim2.fromScale(crumble.x + v18, frame.Position.Y.Scale)

			if frame.Position ~= udim then
				frame.Position = udim
			end
		end
	end
end

function Tower:drawMarker(parent, data, p: number)
	local x = data.x
	local y = data.y

	if data.kind ~= "C" then
		Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(x, y - tile * 0.4),
			Size = UDim2.fromScale(tile * 0.9, tile * 0.9),
			Rotation = 45,
			BackgroundColor3 = v14.goal,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = parent
		})

		return
	end

	local v17 = x - p
	local v18 = y - tile * 1.6
	local v19 = p * 2
	local v20 = tile * 1.6
	local pole = v14.pole
	Create("Frame", {
		Position = UDim2.fromScale(v17, v18),
		Size = UDim2.fromScale(v19, v20),
		BackgroundColor3 = pole,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = parent
	})

	local v21 = x + p
	local v22 = y - tile * 1.6
	local v23 = tile * 0.8
	local v24 = tile * 0.5
	local flag = v14.flag
	Create("Frame", {
		Position = UDim2.fromScale(v21, v22),
		Size = UDim2.fromScale(v23, v24),
		BackgroundColor3 = flag,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = parent
	})
end

function Tower:createHud(p)
	local screenRoot = Kit.screenRoot(self.hudGui, self.connections, "TowerHudRoot")
	self.hudRoot = screenRoot
	self.hud = TowerHud.new(screenRoot, {
		compact = Kit.compact(),
		onLeave = function()
			self:requestLeave()
		end,
		onJump = function(flag: boolean)
			self:jump(flag)
		end,
		onBoard = function()
			self:openBoard()
		end,
		onCheer = function(_: number, p2: string)
			local v17 = p2 == "top" and 1.8 or p2 == "hundred" and 1 or 0.6
			self.cheerUntil = math.max(self.cheerUntil or 0, os.clock() + v17)
		end
	})

	if self.stacked then
		self.hud:setSteps(self.step, self.best)
		local runTime = p and p.runTime or 0
		self.hud:setRunStart(workspace:GetServerTimeNow() - runTime)

		if p and p.resumed then
			self.hud:welcomeBack(self.step)
		end

		self:refreshNextGift()
	else
		self.hud:setSteps(0, 0)
	end

	if isStudio then
		self.tuneLabel = Kit.label({
			Name = "Tunables",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 16, 1, -12),
			Size = UDim2.fromOffset(820, 26),
			Text = "",
			TextSize = 18,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTransparency = 0.25,
			Parent = screenRoot
		})
	end

	self.controls = Controls.new(self.hudGui, self.connections, { moveOnly = true })
end

function Tower:jump(touchJumpHeld: boolean)
	self.touchJumpHeld = touchJumpHeld

	if touchJumpHeld then
		self.jumpQueued = true
	end
end

function Tower:requestLeave()
	if not self.stacked then
		self.onExit()
		return
	end

	if self.leaving then
		return
	end

	self.leaving = true
	Net.get("Request"):FireServer("TowerLeave")
	task.delay(2, function()
		if self.leaving and self.hudGui.Parent then
			self.onExit()
		end
	end)
end

function Tower:bindInput()
	table.insert(self.connections, UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
		if gameProcessed or not set[input.KeyCode] then
			if not gameProcessed and input.KeyCode == Enum.KeyCode.E and self.boardNear then
				self:openBoard()
			end
		else
			self.jumpQueued = true
		end
	end))

	local disconnect = InputMode.onPress(function(p, padJumpHeld: boolean, flag: boolean)
		if p == Enum.KeyCode.ButtonA then
			self.padJumpHeld = padJumpHeld

			if padJumpHeld and not (flag or Gamepad.isFocused()) then
				self.jumpQueued = true
			end
		elseif p == Enum.KeyCode.ButtonB and padJumpHeld and not (flag or Gamepad.isFocused()) then
			self.hud:confirmLeave()
		elseif p == Enum.KeyCode.ButtonY and padJumpHeld and not flag and self.boardNear then
			self:openBoard()
		end
	end)
	table.insert(self.connections, { Disconnect = disconnect })
end

function Tower:readTunables()
	if not isStudio then
		return
	end

	local v17 = {}

	for _, v18 in v2 do
		local v19 = workspace:GetAttribute(v18[1])
		local v20 = v18[2]
		local params = self.params

		if typeof(v19) ~= "number" or v19 ~= v19 or not (v19 >= 0) then
			v19 = Platformer.defaults[v20]
		end

		params[v20] = v19

		table.insert(v17, string.format("%s %s", v18[3], (tostring(math.round(self.params[v20] * 100) / 100))))
	end

	local text = table.concat(v17, " · ") .. "  (workspace Tower*)"

	if self.tuneLabel and self.tuneLabel.Text ~= text then
		self.tuneLabel.Text = text
	end
end

function Tower:readInput()
	if isStudio and typeof(workspace:GetAttribute("TowerFakeX")) == "number" then
		local towerFakeJump = workspace:GetAttribute("TowerFakeJump")
		local v17 = towerFakeJump ~= self.fakeJump
		self.fakeJump = towerFakeJump
		return {
			x = workspace:GetAttribute("TowerFakeX"),
			down = workspace:GetAttribute("TowerFakeDown") == true,
			jumpHeld = workspace:GetAttribute("TowerFakeHold") == true,
			jumpPressed = v17 or self.jumpQueued
		}
	else
		local v17 = 0
		local down = false
		local v18 = self.lobby:getOpenMenu() ~= nil or self.hud:isConfirming()
		local v19

		if UserInputService:GetFocusedTextBox() == nil then
			local success, result = pcall(function()
				local chatInputBarConfiguration = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
				return chatInputBarConfiguration ~= nil and chatInputBarConfiguration.IsFocused
			end)
			v19 = success and result == true
		else
			v19 = true
		end

		if not v18 then
			local v20, v21

			if v19 then
				v20 = false
				v21 = false
			else
				local flag = true

				for _, v22 in v4 do
					if UserInputService:IsKeyDown(v22) then
						v20 = true
						flag = false
						break
					end
				end

				if flag then
					v20 = false
				end

				local flag2 = true

				for _, v22 in v5 do
					if UserInputService:IsKeyDown(v22) then
						v21 = true
						flag2 = false
						break
					end
				end

				if flag2 then
					v21 = false
				end
			end

			if v20 or v21 then
				v17 = (v21 and 1 or 0) - (v20 and 1 or 0)
			else
				local move, v22 = self.controls:getMove()

				if math.abs(move) > 0.25 then
					v17 = math.clamp(move / 0.85, -1, 1)
				end

				down = v22 > 0.6
			end

			if not down then
				down = not v19

				if down then
					local flag = true

					for _, v22 in v3 do
						if UserInputService:IsKeyDown(v22) then
							down = true
							flag = false
							break
						end
					end

					if flag then
						down = false
					end
				end
			end
		end

		local v20 = false

		for k in set do
			if v19 or not UserInputService:IsKeyDown(k) then
				continue
			end

			v20 = true
		end

		local v21 = v20 or self.touchJumpHeld or self.padJumpHeld
		local jumpPressed = self.jumpQueued and not v18

		if v18 then
			self.jumpQueued = false
		end

		return {
			x = v17,
			down = down,
			jumpHeld = v21 and not v18,
			jumpPressed = jumpPressed
		}
	end
end

local function snowballView(world, flag: boolean, sprites)
	local v17 = sprites and sprites:get(flag and "tower_snowball_b" or "tower_snowball_s")

	if v17 then
		local towerSnowball = sprites:holder(world, 8)
		towerSnowball.Name = "TowerSnowball"
		local v18 = v17.frames[1][3]
		local v19 = v17.frames[1][4]
		sprites:apply(Sprites.slot(towerSnowball, 1), v17, 1, false, 1, -math.floor(v18 / 2), -math.floor(v19 / 2))
		return towerSnowball
	else
		local v18 = flag and 12 or 7
		local parent = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(v18 * 2, v18 * 2),
			BackgroundColor3 = v14.snow,
			BorderSizePixel = 0,
			ZIndex = 8,
			Parent = world
		})

		Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent })
		Create("UIStroke", { Color = Color3.fromRGB(40, 50, 80), Thickness = 1.5, Parent = parent })
		return parent
	end
end

function Tower:throwSnowball(p: number, p2: number, p3: number, p4: number, big: boolean)
	if #self.snowballs >= 24 then
		return
	end

	local v17 = if big then v10.big else v10.small
	table.insert(self.snowballs, {
		x = p,
		y = p2,
		vx = p3 * v17,
		vy = p4 * v17,
		big = big,
		age = 0,
		view = snowballView(self.world, big, self.sprites)
	})

	Sounds.play("Throw", 0.6, big and 0.8 or 1.1)
end

function Tower:updateElves(thrownAt: number)
	local map = self.map
	local view = self.view
	local v17 = view.screenSize.Y / 2 / view.scale

	local v18 = self.hud and self.hud.setEdgeWarnings and {} or nil

	for k, elve in map.elves do
		local v19 = math.abs(elve.y - self.cameraY) < v17 * 1.5
		local v20 = self.elfViews[k]

		if v19 and not v20 then
			local dir = elve.x < map.width / 2 and 1 or -1
			local towerElf = self.sprites:get("tower_elf")

			if towerElf then
				local towerElf2 = self.sprites:holder(self.world, 6)
				towerElf2.Name = "TowerElf"
				towerElf2.Position = UDim2.fromScale(elve.x - tile / 2, elve.y)
				local v21 = towerElf.frames[1][3]
				local v22 = towerElf.frames[1][4]
				local flipped = dir < 0
				local v23 = v9[flipped and 2 or 1]
				v20 = {
					holder = towerElf2,
					slot = Sprites.slot(towerElf2, 1),
					art = towerElf,
					flipped = flipped,
					ox = v23 - math.floor(v21 / 2) + (not flipped and 0 or v21),
					oy = -v22,
					dir = dir,
					warned = false,
					thrownAt = -1e999
				}

				self.sprites:apply(v20.slot, towerElf, 1, flipped, 1, v20.ox, v20.oy)
			else
				local root = block( -- inferred equivalent call
					self.world,
					elve.x - tile * 0.35,
					elve.y - tile * 1.2,
					tile * 0.7,
					tile * 1.2,
					v14.elf,
					nil,
					6
				)
				local v21 = block(root, 0.1, -0.35, 0.8, 0.4, v14.elfHat, nil, 7) -- inferred equivalent call
				v21.Size = UDim2.fromScale(0.8, 0.4)
				v21.Position = UDim2.fromScale(0.1, -0.3)
				v20 = { root = root, dir = dir, warned = false }
			end

			self.elfViews[k] = v20
		elseif not v19 and v20 then
			(v20.root or v20.holder):Destroy()

			if v20.arrow then
				v20.arrow:Destroy()
			end

			self.elfViews[k] = nil
			v20 = nil
		end

		if not v20 then
			continue
		end

		local v21 = (thrownAt + k * 0.53) % 3
		local v22 = v21 >= 2.5

		if v22 then
			v20.warned = true
			local v23 = math.floor(v21 * 16) % 2 == 0

			if v20.art then
				self.sprites:apply(v20.slot, v20.art, v23 and 3 or 4, v20.flipped, 1, v20.ox, v20.oy)
			else
				local backgroundColor

				if v23 then
					backgroundColor = v14.snow
				else
					backgroundColor = v14.elf
				end

				if v20.root.BackgroundColor3 ~= backgroundColor then
					v20.root.BackgroundColor3 = backgroundColor
				end
			end

			local elfOffscreen, v24 = self:elfOffscreen(elve)

			if v18 then
				if elfOffscreen then
					table.insert(v18, {
						side = elfOffscreen < 0 and "left" or "right",
						y = math.clamp(v24 / math.max(1, view.screenSize.Y), 0, 1),
						urgent = v21 >= 2.8
					})
				end
			else
				self:elfArrow(v20, elfOffscreen, v24, v23)
			end
		elseif v20.warned then
			v20.warned = false

			if v20.root then
				v20.root.BackgroundColor3 = v14.elf
			end

			v20.thrownAt = thrownAt
			self:elfArrow(v20, nil, 0, false)
			self:throwSnowball(elve.x + v20.dir * tile * 0.5, elve.y - tile * 0.9, v20.dir, 0, elve.big)
		end

		if not v20.art or v22 then
			continue
		end

		local v23 = thrownAt - v20.thrownAt
		local v24

		if v23 >= 0 and v23 < 0.18 then
			v24 = 5
		elseif v23 >= 0 and v23 < 0.8799999999999999 then
			v24 = math.floor((v23 - 0.18) / 0.17) % 2 + 6
		else
			v24 = math.floor((thrownAt + k * 0.37) * 2) % 2 + 1
		end

		self.sprites:apply(v20.slot, v20.art, v24, v20.flipped, 1, v20.ox, v20.oy)
	end

	if v18 then
		local edgeWarned = #v18 > 0

		if edgeWarned or self.edgeWarned then
			self.edgeWarned = edgeWarned
			self.hud:setEdgeWarnings(v18)
		end
	end
end

function Tower:updateCannons(p: number)
	local map = self.map
	local body = self.body

	for k, cannon in map.cannons do
		local v17 = math.abs(cannon.y - body.y) < v13
		local v18 = self.cannonViews[k]

		if v17 then
			local v19 = (p + k * 0.71) % 3
			local v20 = v19 >= 2.5

			if v18 == nil then
				v18 = { fired = false }
				self.cannonViews[k] = v18
			end

			if v20 and not v18.fired then
				v18.warned = true
			end

			if v19 < 0.1 and v18.warned then
				v18.warned = false
				self:throwSnowball(cannon.x + cannon.dir * tile * 0.6, cannon.y, cannon.dir, 0, true)
			end
		elseif v18 then
			self.cannonViews[k] = nil
		end
	end
end

function Tower:updateSnowballs(p: number)
	local body = self.body
	local params = self.params
	local halfWidth = params.width / 2

	for i = #self.snowballs, 1, -1 do
		local snowball = self.snowballs[i]
		snowball.age += p
		snowball.x += snowball.vx * p
		snowball.y += snowball.vy * p
		local v17 = snowball.big and 12 or 7
		local v18 = snowball.age > 4
		local v19 = math.floor(snowball.x / tile) + 1
		local v20 = math.floor(snowball.y / tile) + 1
		local v21 = TowerMap.SOLID[Platformer.cell(self.map, v19, v20)] and true or v18

		if
			not v21
			and (not isStudio or workspace:GetAttribute("TowerCalm") ~= true)
			and snowball.x + v17 > body.x - halfWidth
			and snowball.x - v17 < body.x + halfWidth
			and snowball.y + v17 > body.y - params.height
			and snowball.y - v17 < body.y
		then
			local v22 = snowball.big and "big" or "small"
			local v23

			if snowball.vx == 0 then
				v23 = body.x >= snowball.x and 1 or -1
			else
				v23 = math.sign(snowball.vx)
			end

			Platformer.push(body, v23 * v11[v22], v12[v22])
			Sounds.play("Hit", 0.7)
			v21 = true
		end

		if v21 then
			snowball.view:Destroy()
			table.remove(self.snowballs, i)
		else
			snowball.view.Position = UDim2.fromScale(self.sprites:snap(snowball.x), self.sprites:snap(snowball.y))
		end
	end
end

function Tower:updateWind(p: number)
	local body = self.body
	local v17 = math.floor(body.y / tile) + 1
	local windX = 0

	for _, v18 in isStudio and workspace:GetAttribute("TowerCalm") == true and {} or self.map.wind do
		if v18.top <= v17 and v17 <= v18.bottom and p % v18.every < 1.2 then
			windX = v18.dir * v18.push * tile
			break
		end
	end

	body.windX = windX
end

function Tower:setPeers(items)
	local slotSet = {}

	for _, item in items do
		slotSet[item.slot] = true
		local v17 = self.peers[item.slot]

		if not v17 then
			local v18 = self.lobby.lookOfSlot and self.lobby:lookOfSlot(item.slot) or Looks.DEFAULT
			local character = CharacterArt.class(true).new(self.characterLayer, v18, 76)
			character:setGunHidden(true)

			if character.shadow and character.shadow.label then
				character.shadow.label.Visible = false
			end

			character:setDepth(5)
			local v19 = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				Size = UDim2.fromScale(160, 20),
				BackgroundTransparency = 1,
				ZIndex = 9,
				Parent = self.characterLayer
			})

			local text = self.lobby.nameOfSlot and self.lobby:nameOfSlot(item.slot) or ""
			Kit.label({
				Size = UDim2.fromScale(1, 1),
				Text = text,
				TextSize = 14,
				Outline = true,
				Parent = v19
			})
			v17 = {
				slot = item.slot,
				character = character,
				plate = v19,
				tag = TowerHud.headTag(v19, 14),
				x = item.x,
				y = item.y,
				step = item.step,
				walk = 0,
				pose = { idle = 0, emote = {} }
			}

			self.peers[item.slot] = v17
		end

		if item.step > (v17.best or 0) and v17.best then
			v17.tag.newBest(item.step)
		end

		v17.best = math.max(v17.best or item.step, item.step)
		local x = item.x
		local y = item.y
		v17.tx = x
		v17.ty = y
		v17.facing = item.facing
		v17.grounded = item.grounded
		v17.step = item.step
		v17.tag.setStep(item.step)
	end

	for k, peer in self.peers do
		if slotSet[k] then
			continue
		end

		if peer.pet then
			peer.pet.follow:destroy()
		end

		peer.character:destroy()
		peer.plate:Destroy()
		self.peers[k] = nil
	end
end

function Tower:newPet(depth: number)
	local sprites = self.character and self.character.sprites

	if sprites and Pets.on() then
		return {
			follow = PetFollow.new(self.characterLayer, sprites),
			depth = depth,
			path = {},
			length = 0,
			id = nil,
			x = nil,
			y = nil,
			stillSince = os.clock()
		}
	end

	return nil
end

function Tower:drawPet(state, p: number, p2: number, p3: number, ground2: boolean, value: number, data)
	if not state then
		return
	end

	local follow = state.follow

	if
		state.id ~= (data and data.pet)
		or state.grade ~= (data and data.petGrade)
		or state.plain ~= (data and data.petPlain)
	then
		local pet = data and data.pet
		local petGrade = data and data.petGrade
		local petPlain = data and data.petPlain
		state.id = pet
		state.grade = petGrade
		state.plain = petPlain
		follow:setPet(state.id, state.grade, state.plain)
		state.x = nil
	end

	if not state.id then
		return
	end

	local path = state.path
	local v17 = path[#path]

	if v17 and not (math.abs(p2 - v17.x) + math.abs(p3 - v17.y) > 140) then
		if math.abs(p2 - v17.x) + math.abs(p3 - v17.y) >= 2 then
			state.length += math.sqrt((p2 - v17.x) ^ 2 + (p3 - v17.y) ^ 2)
			table.insert(path, { x = p2, y = p3, ground = ground2, len = state.length })
		elseif ground2 and not v17.ground then
			v17.ground = true
		end
	else
		table.clear(path)
		state.length = 0
		table.insert(path, { x = p2, y = p3, ground = ground2, len = 0 })
		state.x = p2
		state.y = p3
		state.cursor = 0
		state.rest = 0
	end

	local function at(p4: number)
		for i = #path, 2, -1 do
			local v18 = path[i - 1]
			local v19 = path[i]

			if v18.len <= p4 then
				local v20 = not (v19.len > v18.len) and 1 or math.min(1, (p4 - v18.len) / (v19.len - v18.len))
				local ground

				if v20 >= 0.999 then
					ground = v19.ground
				elseif v20 <= 0.001 then
					ground = v18.ground
				else
					ground = v18.ground and v19.ground
				end

				return v18.x + (v19.x - v18.x) * v20, v18.y + (v19.y - v18.y) * v20, ground
			end
		end

		return path[1].x, path[1].y, path[1].ground
	end

	local cursor = math.max(state.cursor or 0, state.length - 40)
	local v18, v19, v20 = at(cursor)

	if not v20 and cursor < state.length then
		cursor = math.min(state.length, cursor + p * 320)
		v18, v19, v20 = at(cursor)
	end

	state.cursor = cursor

	while #path > 2 and path[2].len <= cursor do
		table.remove(path, 1)
	end

	local v21 = 0

	if v20 and ground2 and math.abs(v19 - p3) < 2 and math.abs(v18 - p2) < 24 then
		local v22 = v18 - p2 > 0.5 and 1 or v18 - p2 < -0.5 and -1 or -(value or 1)
		local v23 = math.floor(v19 / tile + 0.5) + 1

		for _, v24 in { 24, 16, 8 } do
			local v25 = p2 + v22 * v24 - v18
			local cell = Platformer.cell(self.map, math.floor((v18 + v25) / tile) + 1, v23)

			if Platformer.SOLID[cell] or Platformer.THIN[cell] then
				v21 = v25
				break
			end
		end
	end

	local rest = state.rest or 0
	state.rest = rest + math.clamp(v21 - rest, p * -110, p * 110)
	local v22 = v18 + state.rest
	local v23 = (not state.x and 0 or math.sqrt((v22 - state.x) ^ 2 + (v19 - state.y) ^ 2)) / math.max(p, 0.001)

	if state.x and math.abs(v22 - state.x) > 0.5 then
		state.facing = state.x < v22 and 1 or -1
	end

	state.x = v22
	state.y = v19
	local now = os.clock()

	if v23 > 8 then
		state.stillSince = now
	end

	local v24

	if v20 then
		if v23 > 150 then
			v24 = "run"
		elseif v23 > 8 then
			v24 = "walk"
		elseif now - state.stillSince > 1.4 then
			v24 = "sit"
		else
			v24 = "idle"
		end
	else
		v24 = follow.flier and "run" or follow:hasAnim("hop") and "hop" or "run"
	end

	if v23 <= 8 and v20 and math.abs(p2 - v22) > 2 then
		state.facing = v22 <= p2 and 1 or -1
	end

	follow.shadowOff = not v20
	follow:setDepth(state.depth)
	follow:preview(p, now, v22, v19, v24, state.facing or 1, true)
end

function Tower:drawPeers(p: number)
	for _, peer in self.peers do
		local v17 = 1 - math.exp(p * -14)
		local x = peer.x
		peer.x += ((peer.tx or peer.x) - peer.x) * v17
		peer.y += ((peer.ty or peer.y) - peer.y) * v17
		local pose = peer.pose
		table.clear(pose.emote)
		pose.walk = nil
		pose.idle = os.clock()

		if peer.grounded then
			if math.abs(peer.x - x) > 0.3 then
				peer.walk += math.abs(peer.x - x) / 64 * 3.141592653589793 * 2
				pose.walk = peer.walk
			end
		else
			local emote = pose.emote
			local emote2 = pose.emote
			emote.near = -30
			emote2.far = 205
		end

		local facing = peer.facing or 1
		peer.character:setFacing(facing)
		peer.character:setPoseAim(pose, facing == 1 and 0 or 3.141592653589793, 0)
		peer.character:setPosition(UDim2.fromScale(peer.x, peer.y))
		peer.plate.Position = UDim2.fromScale(peer.x, peer.y - 76 - 4)

		if peer.pet == nil then
			peer.pet = self:newPet(4) or false
		end

		if not peer.pet then
			continue
		end

		local v18 = self.lobby.petOfSlot and self.lobby:petOfSlot(peer.slot)
		self:drawPet(peer.pet, p, peer.x, peer.y, peer.grounded == true, peer.facing or 1, v18)
	end
end

function Tower:refreshNextGift()
	if not (self.stacked and self.hud) then
		return
	end

	if self.hud.setLadder then
		local v17 = {}

		for k, v18 in self.def.milestones or {} do
			table.insert(v17, {
				step = v18.step,
				text = Towers.nextText(v18),
				name = v18.name,
				kind = v18.costume and "costume" or v18.egg and "egg" or v18.crate and "crate" or "tokens",
				item = v18.costume or v18.crate or v18.egg,
				icon = v18.icon,
				tokens = v18.tokens,
				got = self.gifts // 2 ^ (k - 1) % 2 == 1
			})
		end

		self.hud:setLadder(v17)
	end

	if not self.hud.setNextGift then
		return
	end

	for k, v17 in self.def.milestones or {} do
		if self.gifts // 2 ^ (k - 1) % 2 == 0 then
			self.hud:setNextGift(v17.step, Towers.nextText(v17))
			return
		end
	end

	self.hud:setNextGift(nil)
end

function Tower:giftPop(instance)
	local position = instance.Position
	local size = instance.Size
	local v17 = position.X.Scale + size.X.Scale / 2
	local v18 = position.Y.Scale + size.Y.Scale / 2
	local scale = size.X.Scale
	local scale2 = size.Y.Scale

	local giftSlot = self.giftSlots[instance]

	if giftSlot then
		local art = giftSlot.art
		self.sprites:apply(
			giftSlot.slot,
			art,
			math.min(2, #art.frames),
			false,
			giftSlot.scale,
			giftSlot.ox,
			giftSlot.oy
		)
	end

	if self.reward and self.reward.box == instance then
		self:clearReward()
	end

	Kit.tween(instance, 0.22, {
		Position = UDim2.fromScale(v17 - scale * 1.6 / 2, v18 - scale2 * 1.6 / 2),
		Size = UDim2.fromScale(scale * 1.6, scale2 * 1.6),
		BackgroundTransparency = 1
	})

	for _, frame in instance:GetChildren() do
		if frame:IsA("Frame") then
			Kit.tween(frame, 0.22, { BackgroundTransparency = 1 })
		end
	end

	task.delay(0.27, function()
		instance:Destroy()
	end)
	self.pops = self.pops or {}
	local unit = self.sprites.unit
	local parent = instance.Parent

	for i = 1, 18 do
		local v19 = -1.5707963267948966 + (math.random() - 0.5) * 3.141592653589793 * 1.6
		local v20 = v6[1] + math.random() * (v6[2] - v6[1])
		local v21 = (i % 3 + 1) * unit
		local frame = Create("Frame", {
			Name = "GiftBit",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(v17, v18),
			Size = UDim2.fromScale(v21, v21),
			BackgroundColor3 = v7[(i - 1) % #v7 + 1],
			BorderSizePixel = 0,
			ZIndex = 8,
			Parent = parent
		})

		table.insert(self.pops, {
			frame = frame,
			x = v17,
			y = v18,
			vx = math.cos(v19) * v20,
			vy = math.sin(v19) * v20,
			age = 0,
			life = 0.9 * (0.7 + math.random() * 0.5)
		})
	end

	local fxTowerGiftPop = self.sprites:get("fx_tower_gift_pop")

	if fxTowerGiftPop then
		local giftPopArt = self.sprites:holder(parent, 9)
		giftPopArt.Name = "GiftPopArt"
		giftPopArt.Position = UDim2.fromScale(self.sprites:snap(v17), position.Y.Scale + scale2)
		local slot = Sprites.slot(giftPopArt, 1)
		self.sprites:apply(slot, fxTowerGiftPop, 1)
		table.insert(self.pops, {
			art = fxTowerGiftPop,
			holder = giftPopArt,
			slot = slot,
			age = 0,
			life = #fxTowerGiftPop.frames / 18
		})
	end

	Sounds.play("Buy", 0.9, 1.15)
	Sounds.play("SmallExplosion", 0.35, 1.5)
	Haptics.play("notify", 0.8)
end

function Tower:updatePops(p: number)
	local pops = self.pops

	if not pops or #pops == 0 then
		return
	end

	for i = #pops, 1, -1 do
		local pop = pops[i]
		pop.age += p

		if pop.age >= pop.life then
			if pop.frame then
				pop.frame:Destroy()
			else
				pop.holder:Destroy()
			end

			table.remove(pops, i)
		elseif pop.frame then
			pop.vy += p * 900
			pop.x += pop.vx * p
			pop.y += pop.vy * p
			pop.frame.Position = UDim2.fromScale(self.sprites:snap(pop.x), self.sprites:snap(pop.y))
			local v17 = pop.age / pop.life

			if v17 > 0.6 then
				pop.frame.BackgroundTransparency = v17 > 0.85 and 0.6 or 0.3
			end
		else
			local v17 = math.min(#pop.art.frames, math.floor(pop.age * 18) + 1)
			self.sprites:apply(pop.slot, pop.art, v17)
		end
	end
end

function Tower:onEvent(p: string, data)
	if p == "TowerPeers" then
		self:setPeers(data.list or {})
	elseif p == "TowerBest" then
		self.best = math.max(self.best, data.best or 0)
		self.hud:setSteps(self.step, self.best)
	elseif p == "TowerGift" then
		local step = data.step
		local def = self.def

		for k, v17 in def.milestones or {} do
			if v17.step == step then
				self.gifts = bit32.bor(self.gifts, 2 ^ (k - 1))
			end
		end

		for _, chunkView in self.chunkViews do
			local gift = chunkView.gifts[step]

			if not gift then
				continue
			end

			chunkView.gifts[step] = nil
			self:giftPop(gift)
		end

		local reward = data.reward or {}
		self.hud:gift(step, Towers.rewardText(reward), reward.icon, step == def.topStep)
		self:refreshNextGift()
	end
end

function Tower:hudMargins()
	local towerHudMargins = isStudio and workspace:GetAttribute("TowerHudMargins")

	if type(towerHudMargins) == "string" then
		local v17, v18 = string.match(towerHudMargins, "^%s*(%d+)%s*,%s*(%d+)%s*$")

		if v17 then
			return tonumber(v17), (tonumber(v18))
		end
	end

	local hud = self.hud

	if hud and hud.sideMargins then
		local sideMargins, v17 = hud:sideMargins()
		return math.max(0, tonumber(sideMargins) or 0), (math.max(0, tonumber(v17) or 0))
	end

	return 0, 0
end

function Tower:phoneMode(): nil | string
	if not self.view.pixelPhoneZoom then
		return nil
	end

	if isStudio and workspace:GetAttribute("TowerPhoneMode") == "B" then
		return "B"
	end

	return "A"
end

function Tower:elfArrow(state, arrowSide: number?, p: number, flag: boolean)
	local arrow = state.arrow

	if arrowSide then
		if not arrow or state.arrowSide ~= arrowSide then
			if arrow then
				arrow:Destroy()
			end

			arrow = Kit.icon("play", {
				Name = "ElfArrow",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(30, 30),
				ImageTransparency = 1,
				ZIndex = 20,
				Parent = self.gameGui
			})

			if arrowSide < 0 then
				Kit.flipIcon(arrow)
			end

			state.arrow = arrow
			state.arrowSide = arrowSide
		end

		local x = self.view.screenSize.X
		local v17

		if arrowSide < 0 then
			v17 = (self.fitLeft or 0) + 6 + 15
		else
			v17 = x - (self.fitRight or 0) - 6 - 15
		end

		local udim = UDim2.fromOffset(math.round(v17), (math.round(p)))

		if arrow.Position ~= udim then
			arrow.Position = udim
		end

		local imageColor

		if flag then
			imageColor = v14.snow
		else
			imageColor = Color3.fromRGB(255, 70, 70)
		end

		if arrow.ImageColor3 ~= imageColor then
			arrow.ImageColor3 = imageColor
		end

		if arrow.ImageTransparency ~= 0 then
			arrow.ImageTransparency = 0
		end
	elseif arrow and arrow.ImageTransparency ~= 1 then
		arrow.ImageTransparency = 1
	end
end

function Tower:elfOffscreen(p)
	local view = self.view
	local scale = view.scale
	local screenSize = view.screenSize
	local fitLeft = self.fitLeft or 0
	local fitRight = self.fitRight or 0
	local v17 = (screenSize.X - fitLeft - fitRight) / 2 / scale
	local v18 = view.cameraX + (fitLeft - fitRight) / 2 / scale
	local v19 = screenSize.Y / 2 + (p.y - tile * 0.6 - view.cameraY) * scale

	if v19 < 0 or screenSize.Y < v19 then
		return nil, v19
	end

	if p.x < v18 - v17 then
		return -1, v19
	end

	local x = p.x

	if v18 + v17 < x then
		return 1, v19
	end

	return nil, v19
end

function Tower:zoom()
	local towerZoom = isStudio and workspace:GetAttribute("TowerZoom")

	if typeof(towerZoom) == "number" and towerZoom == towerZoom and towerZoom > 0 then
		return towerZoom
	end

	return 1.25
end

function Tower:fitScale(state)
	local hudMargins, fitRight = self:hudMargins()
	self.fitLeft = hudMargins
	self.fitRight = fitRight
	self.fitZoom = self:zoom()

	if isStudio and workspace:GetAttribute("TowerFitWhole") == true then
		local v17 = state.screenSize.X - hudMargins - fitRight
		local v18 = (self.map.width + 20) / state.pixelUnit
		self.fitFollow = false

		if self:phoneMode() == "B" then
			self.fitFollow = true

			if state.pixelStep <= 1.25 then
				return
			end

			print(`[Tower] phone B {state.screenSize.X}×{state.screenSize.Y}: {state.pixelStep} → {1.25} screen px per art px`)

			state.pixelStep = 1.25
			state.scale = 1.25 / state.pixelUnit
			state.uiScale.Scale = state.scale
			state.groundScale.Scale = state.scale
		else
			if v18 * state.pixelStep <= v17 then
				return
			end

			local v19 = state.pixelPhoneZoom and 0.25 or Kit.isTouch() and 0.5 or 1
			local pixelStep = math.max(1, math.floor(v17 / v18 / v19 + 1e-6) * v19)

			if state.pixelStep <= pixelStep then
				return
			end

			print(`[Tower] fit {state.screenSize.X}×{state.screenSize.Y} (HUD {hudMargins} · {fitRight}): {state.pixelStep} → {pixelStep} screen px per art px`)

			state.pixelStep = pixelStep
			state.scale = pixelStep / state.pixelUnit
			state.uiScale.Scale = state.scale
			state.groundScale.Scale = state.scale
		end
	else
		self.fitFollow = true
		local v17 = state.pixelPhoneZoom and 0.25 or Kit.isTouch() and 0.5 or 1
		local pixelStep = math.max(v17, math.floor(state.pixelStep * self.fitZoom / v17 + 0.5) * v17)

		if pixelStep ~= state.pixelStep then
			print(`[Tower] zoom {state.screenSize.X}×{state.screenSize.Y}: {state.pixelStep} × {self.fitZoom} → {pixelStep} screen px per art px`)

			state.pixelStep = pixelStep
			state.scale = pixelStep / state.pixelUnit
			state.uiScale.Scale = state.scale
			state.groundScale.Scale = state.scale
		end
	end
end

function Tower:fitCameraX(value: number)
	local view = self.view
	local scale = view.scale
	local x = view.screenSize.X
	local fitLeft = self.fitLeft or 0
	local fitRight = self.fitRight or 0
	local v17 = (x - fitLeft - fitRight) / 2 / scale
	local v18 = (fitLeft + (x - fitLeft - fitRight) / 2 - x / 2) / scale

	local unit = self.sprites.unit
	local v19 = math.round(v18 / unit) * unit
	local map = self.map
	local v20 = map.width + 20

	if v20 <= v17 * 2 then
		return map.width / 2 - v19
	end

	if self.fitFollow then
		return math.clamp(value, v17 - 10, map.width + 10 - v17) - v19
	end

	local v21 = x / 2 / scale

	if v20 <= v21 * 2 then
		local v22 = v21 - v20 / 2
		return map.width / 2 - math.clamp(v19, -v22, v22)
	end

	return (math.clamp(value, v21 - 10, map.width + 10 - v21))
end

function Tower:update(p: number)
	local v17 = math.min(p, 0.1)
	self:readTunables()
	local input = self:readInput()
	local body = self.body
	local map = self.map
	local params = self.params
	local step = Platformer.STEP
	self.accumulator += v17
	local flag = true

	if self.stacked then
		self:updateWind(body.time)
		local now = os.clock()

		if now - (self.fitCheckAt or -1e999) >= 0.5 then
			self.fitCheckAt = now
			local hudMargins, v18 = self:hudMargins()

			if hudMargins ~= self.fitLeft or v18 ~= self.fitRight or self:zoom() ~= self.fitZoom then
				self.view:updateScale()
				self.view.cameraPosition = nil
			end
		end
	end

	while step <= self.accumulator do
		local x = body.x
		local y = body.y
		self.prevX = x
		self.prevY = y
		Platformer.step(body, input, map, params, step)

		if body.grounded then
			local surfaceRow = body.surfaceRow or math.floor(body.y / tile + 0.5) + 1

			if surfaceRow ~= self.landRow then
				self.landRow = surfaceRow
				self.pendingLand = { x = body.x, y = body.y, row = surfaceRow }
			end
		else
			self.landRow = nil
		end

		if flag then
			input.jumpPressed = false
			self.jumpQueued = false
			flag = false
		end

		self.accumulator -= step
	end

	if input.x > 0.1 then
		self.facing = 1
	elseif input.x < -0.1 then
		self.facing = -1
	end

	if self.stacked then
		self:updateStacked(v17)
	else
		self:updatePlayground()
	end

	self:draw(v17)
	self.hud:update(v17)

	if isStudio and workspace:GetAttribute("TowerDebug") == true then
		local Players = game:GetService("Players")
		Players.LocalPlayer:SetAttribute(
			"TowerState",
			string.format("%.2f,%.2f,%d,%.1f,%d", body.x, body.y, body.grounded and 1 or 0, body.vy, self.step)
		)
	end
end

function Tower:updateStacked(p: number)
	local body = self.body
	local map = self.map

	if body.grounded then
		local surfaceRow = body.surfaceRow or math.floor(body.y / tile + 0.5) + 1
		local step = map.rowStep[surfaceRow]

		if step and step ~= self.step then
			if self.best < step then
				local v17 = math.max(self.best, self.dingPeak or 0)
				local v18 = step // 10 * 10

				if v17 < v18 and v18 >= 10 and v18 % 100 ~= 0 and not self.milestoneSteps[v18] then
					Sounds.play("ComboTier", 0.35, math.min(0.3, v18 // 10 % 10 * 0.03) + 1)
				end

				self.dingPeak = math.max(v17, step)
			end

			self.step = step
			self.hud:setSteps(step, (math.max(self.best, step)))
		end
	end

	if body.bouncedAt == body.time then
		Sounds.play("JetJump", 0.8, 1.3)
		self:bounceBurst(body)
	end

	if body.x < -tile * 0.5 or body.x > map.width + tile * 0.5 then
		self.darkAt = self.darkAt or os.clock()

		if os.clock() - self.darkAt > 0.8 then
			self.darkAt = nil
			body = Platformer.newBody(map, body.time)
			self.body = body

			local x = body.x
			local y = body.y
			self.prevX = x
			self.prevY = y
			self.cameraY = body.y - 38
			self.step = 0
			self.hud:setSteps(0, self.best)
			self.hud:showBanner("Back to the bottom!", "The shortcut was too risky this time.")
			Sounds.play("Denied", 0.6)
		end
	end

	local time = body.time
	self:updateElves(time)
	self:updateCannons(time)
	self:updateSnowballs(p)
	self:updateCrumbles(time)
	self:updateBounces(os.clock())
	self:updateBoard(time)
	self.sendTimer += p
	local pendingLand = self.pendingLand
	local v17 = isStudio and workspace:GetAttribute("TowerMuteState") == true

	if pendingLand and (v17 or not self.leaving) then
		self.pendingLand = nil
	end

	if pendingLand and not (v17 or self.leaving) then
		self.pendingLand = nil
		self.clientState:FireServer(
			pendingLand.x,
			pendingLand.y,
			self.facing == 1 and 0 or 3.141592653589793,
			true,
			pendingLand.row
		)
	end

	if self.sendTimer >= 0.1 and not (self.leaving or v17) then
		self.sendTimer = 0
		local v18

		if body.grounded then
			v18 = body.surfaceRow or math.floor(body.y / tile + 0.5) + 1
		end

		self.clientState:FireServer(body.x, body.y, self.facing == 1 and 0 or 3.141592653589793, body.grounded, v18)
	end
end

function Tower:updatePlayground()
	local body = self.body
	local map = self.map

	if not self.runStart and body.y < map.startY - 1 then
		self.runStart = os.clock()
		self.hud:setRunStart(workspace:GetServerTimeNow())
	end

	if body.grounded then
		local bestHeight = math.floor((map.startY - body.y) / tile + 0.5)

		if self.bestHeight < bestHeight then
			self.bestHeight = bestHeight
		end

		for k, marker in map.markers do
			if self.reached[k] or not (math.abs(body.y - marker.y) < 1) then
				continue
			end

			if not (math.abs(body.x - marker.x) < tile * 1.5) then
				continue
			end

			self.reached[k] = true

			if marker.kind == "G" then
				self.hud:showBanner("TOP REACHED!", "You made it!")
				Sounds.play("WaveClear")
			else
				self.hud:showBanner("CHECKPOINT!")
				Sounds.play("ComboTier")
			end
		end
	end

	local v17 = math.max(0, (math.floor((map.startY - body.y) / tile + 0.5)))
	self.hud:setSteps(v17, self.bestHeight)
end

function Tower:draw(p: number)
	local body = self.body
	local map = self.map
	local v17 = self.accumulator / Platformer.STEP
	local v18 = self.prevX + (body.x - self.prevX) * v17
	local v19 = self.prevY + (body.y - self.prevY) * v17

	local v20 = body.time - (1 - v17) * Platformer.STEP
	local unit = self.sprites.unit

	for k, mover in map.movers do
		local v21 = self.moverViews[k]
		local v22 = math.abs((mover.row - 1) * tile - self.cameraY) < 900

		if v22 and not v21 then
			v21 = block(self.world, 0, 0, 1, 1, v14.mover, v14.moverTop, 3)
			self.moverViews[k] = v21
		elseif not v22 and v21 then
			v21:Destroy()
			self.moverViews[k] = nil
			v21 = nil
		end

		if not v21 then
			continue
		end

		local moverAt, v23, v24 = Platformer.moverAt(mover, v20)
		local udim = UDim2.fromScale(self.sprites:snap(moverAt), v23)

		if v21.Position ~= udim then
			v21.Position = udim
		end

		local udim2 = UDim2.fromScale(v24, 4 * unit)

		if v21.Size ~= udim2 then
			v21.Size = udim2
		end
	end

	local character = self.character
	local pose = self.pose
	local emote = pose.emote
	table.clear(emote)
	pose.walk = nil
	pose.idle = os.clock()
	pose.feetOverride = nil

	if body.grounded then
		if math.abs(body.vx) > 15 then
			self.walkPhase += math.abs(body.vx) * p / 64 * 3.141592653589793 * 2
			pose.walk = self.walkPhase
		end
	elseif body.vy < 0 then
		emote.near = -30
		emote.far = 205
		pose.feetOverride = {
			{ -1, -2 },
			{ 1, -3 }
		}
	else
		local v21 = math.sin(os.clock() * 18) * 12
		local near = v21 + -55
		local far = 225 - v21
		emote.near = near
		emote.far = far
		pose.feetOverride = {
			{ -2, 0 },
			{ 2, -1 }
		}
	end

	if body.grounded and body.time - body.landedAt < 0.09 and body.landSpeed > 320 then
		emote.body = 2
	end

	if body.grounded and os.clock() < (self.cheerUntil or 0) then
		local v21 = math.sin(os.clock() * 14) * 16
		local near = v21 + -45
		local far = 220 - v21
		emote.near = near
		emote.far = far
	end

	character:setFacing(self.facing)
	character:setPoseAim(pose, self.facing == 1 and 0 or 3.141592653589793, 0)
	character:setPosition(UDim2.fromScale(v18, v19))
	self:drawPet(
		self.pet,
		p,
		v18,
		v19,
		body.grounded,
		self.facing,
		self.lobby.petOfSlot and self.lobby:petOfSlot(self.lobby.slot)
	)

	self:drawPeers(p)

	local view = self.view
	local scale = view.scale
	local v21 = view.screenSize.X / 2 / scale
	local v22 = view.screenSize.Y / 2 / scale
	local v23 = v19 - 38 - v22 * 2 * 0.1
	local v24 = self.cameraY

	if v23 < v24 - 40 then
		v24 = v23 + 40
	elseif v24 + 50 < v23 then
		v24 = v23 - 50
	end

	local v25 = body.vy > 400 and 14 or 7

	if body.vy > 400 then
		if not self.bannersCleared and self.hud.clearBanners then
			self.bannersCleared = true
			self.hud:clearBanners()
		end
	elseif body.grounded then
		self.bannersCleared = false
	end

	if p > 0 then
		v24 = self.cameraY + (v24 - self.cameraY) * (1 - math.exp(-v25 * p))
	end

	local cameraY

	if self.stacked then
		cameraY = math.min(v24, map.startY + tile * 3 - v22)
	elseif map.height <= v22 * 2 then
		cameraY = map.height / 2
	else
		cameraY = math.clamp(v24, v22, map.height - v22)
	end

	self.cameraY = cameraY
	local v26

	if self.stacked then
		v26 = self:fitCameraX(v18)
	elseif map.width <= v21 * 2 then
		v26 = map.width / 2
	else
		v26 = math.clamp(v18, v21, map.width - v21)
	end

	view:setCamera(v26, cameraY)

	if self.stacked then
		self:updateChunks()
	end

	self:updatePops(p)
	self:updateReward(os.clock())
end

function Tower:destroy()
	for _, connection in self.connections do
		connection:Disconnect()
	end

	table.clear(self.connections)

	if self.hud then
		self.hud:destroy()
	end

	if self.board then
		self.board:destroy()
		self.board = nil
	end

	if self.character then
		self.character:destroy()
		self.character = nil
	end

	for _, peer in self.peers do
		if peer.pet then
			peer.pet.follow:destroy()
		end

		peer.character:destroy()
	end

	table.clear(self.peers)

	if self.pet then
		self.pet.follow:destroy()
		self.pet = nil
	end

	if self.skyView then
		self.skyView:destroy()
		self.skyView = nil
	end

	for _, v17 in { self.groundGui, self.gameGui, self.hudGui } do
		v17:Destroy()
	end

	for _, v17 in self.hidden do
		if v17.Parent then
			v17.Enabled = true
		end
	end

	table.clear(self.hidden)
end

return Tower