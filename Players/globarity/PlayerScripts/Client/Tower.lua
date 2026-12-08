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

local count = 0
function Tower:nextSeq()
	count += 1
	return count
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
	object.request = Net.get("Request")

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

function Tower:isRestStep(p: number?): boolean
	if not p or p <= 0 then
		return false
	end

	if self.def.hard then
		return p % TowerMap.HARD_REST == 0
	end

	return self.milestoneSteps[p] == true
end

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
	elseif p == "=" and v20 == 4 and map.rowStep and self:isRestStep(map.rowStep[p4]) and sprites:get("tower_rest") then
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

	if self.def.hard then
		local v21 = map.rowStep and map.rowStep[p4]

		if not v21 then
			if v17 then
				v21 = (v17 - 1) * TowerMap.STEPS + 1
			else
				v21 = nil
			end
		end

		local v22 = not v21 and 0 or math.clamp(v21 // 100, 0, 4)

		for k, v23 in v19 do
			local v24 = v23 .. "_hard"
			local v25

			if v22 > 0 then
				v25 = `{v24}_h{v22}`
			end

			if v25 and sprites:get(v25) then
				v19[k] = v25
			elseif sprites:get(v24) then
				v19[k] = v24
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
	local art = self:art("tower_base_m")

	if art then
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
			sprites:apply(Sprites.slot(towerFloor, 1), art, 1, false, 1, (i - 1) * 15, 0)
		end
	else
		block(parent, 0, 0, cols * tile, tile * 6, v14.wall, v14.plankTop)
	end

	local art2 = self:art("tower_ground")

	if art2 then
		local towerGroundArt = self.sprites:holder(parent, 0)
		towerGroundArt.Name = "TowerGroundArt"
		towerGroundArt.Position = UDim2.fromScale(map.cols * tile / 2, 0)
		self.sprites:apply(Sprites.slot(towerGroundArt, 1), art2, 1)
	end

	local towerHardSign

	if self.def.hard then
		towerHardSign = sprites:get("tower_hard_sign")
	end

	if towerHardSign then
		local towerHardSign2 = sprites:holder(parent, 0)
		towerHardSign2.Name = "TowerHardSign"
		towerHardSign2.Position = UDim2.fromScale(map.cols * tile / 2 - 150 * sprites.unit, 0)
		sprites:apply(Sprites.slot(towerHardSign2, 1), towerHardSign, 1)
	end
end

function Tower:art(p: string)
	local v17 = self.def.hard and self.sprites:get(p .. "_hard")

	if v17 then
		return v17
	end

	return self.sprites:get(p)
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

	self.board:setData(self.lobby:leaderboardData(self:boardId()))
	self.boardAskedAt = -1e999
end

function Tower:boardId(): string
	return if self.def.hard then "towerHard" else "tower"
end

function Tower:openBoard()
	self.lobby:openMenu("Leaderboard", self:boardId())
end

function Tower:setBoardData(p, p2: string?)
	if self.board and (p2 == nil or p2 == self:boardId()) then
		self.board:setData(p)
	end
end

function Tower:updateBoard(p: number)
	if not self.board then
		return
	end

	if p - self.boardAskedAt >= 60 then
		self.boardAskedAt = p
		self.lobby:requestLeaderboard(self:boardId())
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

		if not ((step ~= self.def.topStep or not (step <= (self.best or 0))) and Towers.hasReward(v19)) then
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

	local chunkRange, v20 = TowerMap.chunkRange(map, v18, v19)

	for i = chunkRange, v20 do
		if not self.chunkViews[i] then
			self:drawChunk(i)
		end
	end

	for k in self.chunkViews do
		local chunk = map.chunks[k]

		if not (chunk and (k < chunkRange or v20 < k)) then
			continue
		end

		local v21 = (chunk.top - 1) * tile
		local v22 = chunk.bottom * tile
		local v23 = math.min(math.abs(v21 - cameraY), (math.abs(v22 - cameraY)))

		if v17 * 2 * 3 < v23 then
			self:dropChunk(k)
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

local v17 = { normal = 0, hard = 0.6 }
local v18 = { normal = 0.9, hard = 0.55 }
local v19 = { normal = 0.6, hard = 0.4 }
function Tower:updateCrumbles(crackAt: number)
	local map = self.map
	local unit = self.sprites.unit

	for k, chunkView in self.chunkViews do
		local crumbleTime = map.chunks[k].crumbleTime or 0.8

		for _, crumble in chunkView.crumbles do
			local cracked = map.crumble[crumble.key]
			local visible = true
			local v20 = 0

			if cracked then
				local v21 = crackAt - cracked

				if crumbleTime <= v21 and v21 < crumbleTime + 3 then
					visible = false
				elseif v21 < crumbleTime then
					v20 = (math.floor(v21 * 16) % 2 == 0 and 1 or -1) * 1 * unit
				end

				if crumble.cracked ~= cracked then
					crumble.cracked = cracked
					local v22 = self.def.hard and "hard" or "normal"

					if v21 < 0.25 and crackAt - (self.crackAt or -1e999) >= v17[v22] then
						self.crackAt = crackAt
						Sounds.play("IceShatter", v18[v22], 1.3)
						Haptics.play("crack", v19[v22])
					end
				end
			end

			local frame = crumble.frame

			if crumble.slots then
				local art = cracked
					and crackAt - cracked < crumbleTime
					and (crackAt - cracked < crumbleTime / 2 and 2 or 3)
					or 1

				if art ~= crumble.art then
					crumble.art = art

					for _, slot in crumble.slots do
						local v21 = self.sprites:get(slot.name)

						if v21 then
							self.sprites:apply(slot.slot, v21, math.min(art, #v21.frames), false, 1, slot.ox, 0)
						end
					end
				end
			end

			if frame.Visible ~= visible then
				frame.Visible = visible
			end

			local udim = UDim2.fromScale(crumble.x + v20, frame.Position.Y.Scale)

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

	local v20 = x - p
	local v21 = y - tile * 1.6
	local v22 = p * 2
	local v23 = tile * 1.6
	local pole = v14.pole
	Create("Frame", {
		Position = UDim2.fromScale(v20, v21),
		Size = UDim2.fromScale(v22, v23),
		BackgroundColor3 = pole,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = parent
	})

	local v24 = x + p
	local v25 = y - tile * 1.6
	local v26 = tile * 0.8
	local v27 = tile * 0.5
	local flag = v14.flag
	Create("Frame", {
		Position = UDim2.fromScale(v24, v25),
		Size = UDim2.fromScale(v26, v27),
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
		checkpoints = self.def.checkpoints,
		onCheckpoint = function(p2: number)
			self:goCheckpoint(p2)
		end,
		onBoard = function()
			self:openBoard()
		end,
		onCheer = function(_: number, p2: string)
			local v20 = p2 == "top" and 1.8 or p2 == "hundred" and 1 or 0.6
			self.cheerUntil = math.max(self.cheerUntil or 0, os.clock() + v20)
		end
	})

	if self.def.hard and self.hud.setHard then
		self.hud:setHard(true)
	end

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

function Tower:goCheckpoint(p: number)
	local now = os.clock()

	if self.leaving or now < (self.checkpointAt or 0) + 1 then
		return
	end

	self.checkpointAt = now
	Net.get("Request"):FireServer("TowerCheckpoint", p)
end

function Tower:bindInput()
	table.insert(self.connections, UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
		if not gameProcessed and set[input.KeyCode] then
			self.jumpQueued = true
		elseif not gameProcessed and input.KeyCode == Enum.KeyCode.E and self.boardNear then
			self:openBoard()
		elseif not gameProcessed and input.KeyCode == Enum.KeyCode.C and self.hud.checkpointStep then
			self:goCheckpoint(self.hud.checkpointStep)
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
		elseif
			p == Enum.KeyCode.ButtonY
			and padJumpHeld
			and not flag
			and not Gamepad.isFocused()
			and self.hud.checkpointStep
		then
			self:goCheckpoint(self.hud.checkpointStep)
		end
	end)
	table.insert(self.connections, { Disconnect = disconnect })
end

function Tower:readTunables()
	if not isStudio then
		return
	end

	local v20 = {}

	for _, v21 in v2 do
		local v22 = workspace:GetAttribute(v21[1])
		local v23 = v21[2]
		local params = self.params

		if typeof(v22) ~= "number" or v22 ~= v22 or not (v22 >= 0) then
			v22 = Platformer.defaults[v23]
		end

		params[v23] = v22

		table.insert(v20, string.format("%s %s", v21[3], (tostring(math.round(self.params[v23] * 100) / 100))))
	end

	local text = table.concat(v20, " · ") .. "  (workspace Tower*)"

	if self.tuneLabel and self.tuneLabel.Text ~= text then
		self.tuneLabel.Text = text
	end
end

function Tower:readInput()
	if isStudio and typeof(workspace:GetAttribute("TowerFakeX")) == "number" then
		local towerFakeJump = workspace:GetAttribute("TowerFakeJump")
		local v20 = towerFakeJump ~= self.fakeJump
		self.fakeJump = towerFakeJump
		return {
			x = workspace:GetAttribute("TowerFakeX"),
			down = workspace:GetAttribute("TowerFakeDown") == true,
			jumpHeld = workspace:GetAttribute("TowerFakeHold") == true,
			jumpPressed = v20 or self.jumpQueued
		}
	else
		local v20 = 0
		local down = false
		local v21 = self.lobby:getOpenMenu() ~= nil or self.hud:isConfirming()
		local v22

		if UserInputService:GetFocusedTextBox() == nil then
			local success, result = pcall(function()
				local chatInputBarConfiguration = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
				return chatInputBarConfiguration ~= nil and chatInputBarConfiguration.IsFocused
			end)
			v22 = success and result == true
		else
			v22 = true
		end

		if not v21 then
			local v23, v24

			if v22 then
				v23 = false
				v24 = false
			else
				local flag = true

				for _, v25 in v4 do
					if UserInputService:IsKeyDown(v25) then
						v23 = true
						flag = false
						break
					end
				end

				if flag then
					v23 = false
				end

				local flag2 = true

				for _, v25 in v5 do
					if UserInputService:IsKeyDown(v25) then
						v24 = true
						flag2 = false
						break
					end
				end

				if flag2 then
					v24 = false
				end
			end

			if v23 or v24 then
				v20 = (v24 and 1 or 0) - (v23 and 1 or 0)
			else
				local move, v25 = self.controls:getMove()

				if math.abs(move) > 0.25 then
					v20 = math.clamp(move / 0.85, -1, 1)
				end

				down = v25 > 0.6
			end

			if not down then
				down = not v22

				if down then
					local flag = true

					for _, v25 in v3 do
						if UserInputService:IsKeyDown(v25) then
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

		local v23 = false

		for k in set do
			if v22 or not UserInputService:IsKeyDown(k) then
				continue
			end

			v23 = true
		end

		local v24 = v23 or self.touchJumpHeld or self.padJumpHeld
		local jumpPressed = self.jumpQueued and not v21

		if v21 then
			self.jumpQueued = false
		end

		return {
			x = v20,
			down = down,
			jumpHeld = v24 and not v21,
			jumpPressed = jumpPressed
		}
	end
end

local function snowballView(world, flag: boolean, sprites)
	local v20 = sprites and sprites:get(flag and "tower_snowball_b" or "tower_snowball_s")

	if v20 then
		local towerSnowball = sprites:holder(world, 8)
		towerSnowball.Name = "TowerSnowball"
		local v21 = v20.frames[1][3]
		local v22 = v20.frames[1][4]
		sprites:apply(Sprites.slot(towerSnowball, 1), v20, 1, false, 1, -math.floor(v21 / 2), -math.floor(v22 / 2))
		return towerSnowball
	else
		local v21 = flag and 12 or 7
		local parent = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(v21 * 2, v21 * 2),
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

	local v20 = if big then v10.big else v10.small
	table.insert(self.snowballs, {
		x = p,
		y = p2,
		vx = p3 * v20,
		vy = p4 * v20,
		big = big,
		age = 0,
		view = snowballView(self.world, big, self.sprites)
	})

	Sounds.play("Throw", 0.6, big and 0.8 or 1.1)
end

function Tower:updateElves(p: number)
	local map = self.map
	local view = self.view
	local v20 = view.screenSize.Y / 2 / view.scale
	local v21

	if map.tower and map.tower.hard then
		local body = self.body

		if body.grounded then
			self.elfHold = body.surface == "x"
		end

		local elfLastNow = self.elfLastNow or p
		self.elfLastNow = p
		self.elfClock = self.elfClock or p

		if not self.elfHold then
			self.elfClock += math.max(0, p - elfLastNow)
		end

		v21 = self.elfClock
	else
		v21 = p
	end

	local v22 = self.hud and self.hud.setEdgeWarnings and {} or nil

	local v23 = {}

	for k in self.elfViews do
		table.insert(v23, k)
	end

	local chunkRange, v24 = TowerMap.chunkRange(map, self.cameraY - v20 * 1.5, self.cameraY + v20 * 1.5)

	for i = chunkRange, v24 do
		local chunk = map.chunks[i]

		for j = chunk.elfFrom or 1, chunk.elfTo or 0 do
			if not self.elfViews[j] then
				table.insert(v23, j)
			end
		end
	end

	table.sort(v23)

	for _, v25 in v23 do
		local elve = map.elves[v25]
		local v26 = math.abs(elve.y - self.cameraY) < v20 * 1.5
		local v27 = self.elfViews[v25]

		if v26 and not v27 then
			local dir = elve.x < map.width / 2 and 1 or -1
			local towerElf = self.sprites:get("tower_elf")

			if towerElf then
				local towerElf2 = self.sprites:holder(self.world, 6)
				towerElf2.Name = "TowerElf"
				towerElf2.Position = UDim2.fromScale(elve.x - tile / 2, elve.y)
				local v28 = towerElf.frames[1][3]
				local v29 = towerElf.frames[1][4]
				local flipped = dir < 0
				local v30 = v9[flipped and 2 or 1]
				v27 = {
					holder = towerElf2,
					slot = Sprites.slot(towerElf2, 1),
					art = towerElf,
					flipped = flipped,
					ox = v30 - math.floor(v28 / 2) + (not flipped and 0 or v28),
					oy = -v29,
					dir = dir,
					warned = false,
					thrownAt = -1e999
				}

				self.sprites:apply(v27.slot, towerElf, 1, flipped, 1, v27.ox, v27.oy)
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
				local v28 = block(root, 0.1, -0.35, 0.8, 0.4, v14.elfHat, nil, 7) -- inferred equivalent call
				v28.Size = UDim2.fromScale(0.8, 0.4)
				v28.Position = UDim2.fromScale(0.1, -0.3)
				v27 = { root = root, dir = dir, warned = false }
			end

			self.elfViews[v25] = v27
		elseif not v26 and v27 then
			(v27.root or v27.holder):Destroy()

			if v27.arrow then
				v27.arrow:Destroy()
			end

			self.elfViews[v25] = nil
			v27 = nil
		end

		if not v27 then
			continue
		end

		local every = elve.every or 3
		local v28 = (v21 + v25 * 0.53) % every
		local v29 = every - 0.5 <= v28

		if v29 then
			v27.warned = true
			local v30 = math.floor(p * 16) % 2 == 0

			if v27.art then
				self.sprites:apply(v27.slot, v27.art, v30 and 3 or 4, v27.flipped, 1, v27.ox, v27.oy)
			else
				local backgroundColor

				if v30 then
					backgroundColor = v14.snow
				else
					backgroundColor = v14.elf
				end

				if v27.root.BackgroundColor3 ~= backgroundColor then
					v27.root.BackgroundColor3 = backgroundColor
				end
			end

			local elfOffscreen, v31 = self:elfOffscreen(elve)

			if v22 then
				if elfOffscreen then
					table.insert(v22, {
						side = elfOffscreen < 0 and "left" or "right",
						y = math.clamp(v31 / math.max(1, view.screenSize.Y), 0, 1),
						urgent = every - 0.2 <= v28
					})
				end
			else
				self:elfArrow(v27, elfOffscreen, v31, v30)
			end
		elseif v27.warned then
			v27.warned = false

			if v27.root then
				v27.root.BackgroundColor3 = v14.elf
			end

			v27.thrownAt = p
			self:elfArrow(v27, nil, 0, false)
			self:throwSnowball(elve.x + v27.dir * tile * 0.5, elve.y - tile * 0.9, v27.dir, 0, elve.big)
		end

		if not v27.art or v29 then
			continue
		end

		local v30 = p - v27.thrownAt
		local v31

		if v30 >= 0 and v30 < 0.18 then
			v31 = 5
		elseif v30 >= 0 and v30 < 0.8799999999999999 then
			v31 = math.floor((v30 - 0.18) / 0.17) % 2 + 6
		else
			v31 = math.floor((p + v25 * 0.37) * 2) % 2 + 1
		end

		self.sprites:apply(v27.slot, v27.art, v31, v27.flipped, 1, v27.ox, v27.oy)
	end

	if v22 then
		local edgeWarned = #v22 > 0

		if edgeWarned or self.edgeWarned then
			self.edgeWarned = edgeWarned
			self.hud:setEdgeWarnings(v22)
		end
	end
end

function Tower:updateCannons(p: number)
	local map = self.map
	local body = self.body

	for k, cannon in map.cannons do
		local v20 = math.abs(cannon.y - body.y) < v13
		local v21 = self.cannonViews[k]

		if v20 then
			local v22 = (p + k * 0.71) % 3
			local v23 = v22 >= 2.5

			if v21 == nil then
				v21 = { fired = false }
				self.cannonViews[k] = v21
			end

			if v23 and not v21.fired then
				v21.warned = true
			end

			if v22 < 0.1 and v21.warned then
				v21.warned = false
				self:throwSnowball(cannon.x + cannon.dir * tile * 0.6, cannon.y, cannon.dir, 0, true)
			end
		elseif v21 then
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
		local v20 = snowball.big and 12 or 7
		local v21 = snowball.age > 4
		local v22 = math.floor(snowball.x / tile) + 1
		local v23 = math.floor(snowball.y / tile) + 1
		local v24 = TowerMap.SOLID[Platformer.cell(self.map, v22, v23)] and true or v21

		if
			not v24
			and (not isStudio or workspace:GetAttribute("TowerCalm") ~= true)
			and snowball.x + v20 > body.x - halfWidth
			and snowball.x - v20 < body.x + halfWidth
			and snowball.y + v20 > body.y - params.height
			and snowball.y - v20 < body.y
		then
			local v25 = snowball.big and "big" or "small"
			local v26

			if snowball.vx == 0 then
				v26 = body.x >= snowball.x and 1 or -1
			else
				v26 = math.sign(snowball.vx)
			end

			Platformer.push(body, v26 * v11[v25], v12[v25])
			Sounds.play("Hit", 0.7)
			v24 = true
		end

		if v24 then
			snowball.view:Destroy()
			table.remove(self.snowballs, i)
		else
			snowball.view.Position = UDim2.fromScale(self.sprites:snap(snowball.x), self.sprites:snap(snowball.y))
		end
	end
end

function Tower:updateWind(p: number)
	local body = self.body
	local v20 = math.floor(body.y / tile) + 1
	local windX = 0

	for _, v21 in isStudio and workspace:GetAttribute("TowerCalm") == true and {} or self.map.wind do
		if v21.top <= v20 and v20 <= v21.bottom and p % v21.every < 1.2 then
			windX = v21.dir * v21.push * tile
			break
		end
	end

	body.windX = windX
end

function Tower:setPeers(items)
	local slotSet = {}

	for _, item in items do
		slotSet[item.slot] = true
		local v20 = self.peers[item.slot]

		if not v20 then
			local v21 = self.lobby.lookOfSlot and self.lobby:lookOfSlot(item.slot) or Looks.DEFAULT
			local character = CharacterArt.class(true).new(self.characterLayer, v21, 76)
			character:setGunHidden(true)

			if character.shadow and character.shadow.label then
				character.shadow.label.Visible = false
			end

			character:setDepth(5)
			local v22 = Create("Frame", {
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
				Parent = v22
			})
			v20 = {
				slot = item.slot,
				character = character,
				plate = v22,
				tag = TowerHud.headTag(v22, 14),
				x = item.x,
				y = item.y,
				step = item.step,
				walk = 0,
				pose = { idle = 0, emote = {} }
			}

			self.peers[item.slot] = v20
		end

		if item.step > (v20.best or 0) and v20.best then
			v20.tag.newBest(item.step)
		end

		v20.best = math.max(v20.best or item.step, item.step)
		local x = item.x
		local y = item.y
		v20.tx = x
		v20.ty = y
		v20.facing = item.facing
		v20.grounded = item.grounded
		v20.step = item.step
		v20.tag.setStep(item.step)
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
	local v20 = path[#path]

	if v20 and not (math.abs(p2 - v20.x) + math.abs(p3 - v20.y) > 140) then
		if math.abs(p2 - v20.x) + math.abs(p3 - v20.y) >= 2 then
			state.length += math.sqrt((p2 - v20.x) ^ 2 + (p3 - v20.y) ^ 2)
			table.insert(path, { x = p2, y = p3, ground = ground2, len = state.length })
		elseif ground2 and not v20.ground then
			v20.ground = true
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
			local v21 = path[i - 1]
			local v22 = path[i]

			if v21.len <= p4 then
				local v23 = not (v22.len > v21.len) and 1 or math.min(1, (p4 - v21.len) / (v22.len - v21.len))
				local ground

				if v23 >= 0.999 then
					ground = v22.ground
				elseif v23 <= 0.001 then
					ground = v21.ground
				else
					ground = v21.ground and v22.ground
				end

				return v21.x + (v22.x - v21.x) * v23, v21.y + (v22.y - v21.y) * v23, ground
			end
		end

		return path[1].x, path[1].y, path[1].ground
	end

	local cursor = math.max(state.cursor or 0, state.length - 40)
	local v21, v22, v23 = at(cursor)

	if not v23 and cursor < state.length then
		cursor = math.min(state.length, cursor + p * 320)
		v21, v22, v23 = at(cursor)
	end

	state.cursor = cursor

	while #path > 2 and path[2].len <= cursor do
		table.remove(path, 1)
	end

	local v24 = 0

	if v23 and ground2 and math.abs(v22 - p3) < 2 and math.abs(v21 - p2) < 24 then
		local v25 = v21 - p2 > 0.5 and 1 or v21 - p2 < -0.5 and -1 or -(value or 1)
		local v26 = math.floor(v22 / tile + 0.5) + 1

		for _, v27 in { 24, 16, 8 } do
			local v28 = p2 + v25 * v27 - v21
			local cell = Platformer.cell(self.map, math.floor((v21 + v28) / tile) + 1, v26)

			if Platformer.SOLID[cell] or Platformer.THIN[cell] then
				v24 = v28
				break
			end
		end
	end

	local rest = state.rest or 0
	state.rest = rest + math.clamp(v24 - rest, p * -110, p * 110)
	local v25 = v21 + state.rest
	local v26 = (not state.x and 0 or math.sqrt((v25 - state.x) ^ 2 + (v22 - state.y) ^ 2)) / math.max(p, 0.001)

	if state.x and math.abs(v25 - state.x) > 0.5 then
		state.facing = state.x < v25 and 1 or -1
	end

	state.x = v25
	state.y = v22
	local now = os.clock()

	if v26 > 8 then
		state.stillSince = now
	end

	local v27

	if v23 then
		if v26 > 150 then
			v27 = "run"
		elseif v26 > 8 then
			v27 = "walk"
		elseif now - state.stillSince > 1.4 then
			v27 = "sit"
		else
			v27 = "idle"
		end
	else
		v27 = follow.flier and "run" or follow:hasAnim("hop") and "hop" or "run"
	end

	if v26 <= 8 and v23 and math.abs(p2 - v25) > 2 then
		state.facing = v25 <= p2 and 1 or -1
	end

	follow.shadowOff = not v23
	follow:setDepth(state.depth)
	follow:preview(p, now, v25, v22, v27, state.facing or 1, true)
end

function Tower:drawPeers(p: number)
	for _, peer in self.peers do
		local v20 = 1 - math.exp(p * -14)
		local x = peer.x
		peer.x += ((peer.tx or peer.x) - peer.x) * v20
		peer.y += ((peer.ty or peer.y) - peer.y) * v20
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

		local v21 = self.lobby.petOfSlot and self.lobby:petOfSlot(peer.slot)
		self:drawPet(peer.pet, p, peer.x, peer.y, peer.grounded == true, peer.facing or 1, v21)
	end
end

function Tower:refreshNextGift()
	if not (self.stacked and self.hud) then
		return
	end

	if self.hud.setLadder then
		local v20 = {}

		for k, v21 in self.def.milestones or {} do
			if Towers.hasReward(v21) then
				table.insert(v20, {
					step = v21.step,
					text = Towers.nextText(v21),
					name = v21.name,
					kind = v21.costume and "costume" or v21.egg and "egg" or v21.crate and "crate" or "tokens",
					item = v21.costume or v21.crate or v21.egg,
					icon = v21.icon,
					tokens = v21.tokens,
					got = self.gifts // 2 ^ (k - 1) % 2 == 1
				})
			end
		end

		self.hud:setLadder(v20)
	end

	if not self.hud.setNextGift then
		return
	end

	for k, v20 in self.def.milestones or {} do
		if self.gifts // 2 ^ (k - 1) % 2 == 0 and Towers.hasReward(v20) then
			self.hud:setNextGift(v20.step, Towers.nextText(v20))
			return
		end
	end

	self.hud:setNextGift(nil)
end

function Tower:giftPop(instance)
	local position = instance.Position
	local size = instance.Size
	local v20 = position.X.Scale + size.X.Scale / 2
	local v21 = position.Y.Scale + size.Y.Scale / 2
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
		Position = UDim2.fromScale(v20 - scale * 1.6 / 2, v21 - scale2 * 1.6 / 2),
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
		local v22 = -1.5707963267948966 + (math.random() - 0.5) * 3.141592653589793 * 1.6
		local v23 = v6[1] + math.random() * (v6[2] - v6[1])
		local v24 = (i % 3 + 1) * unit
		local frame = Create("Frame", {
			Name = "GiftBit",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(v20, v21),
			Size = UDim2.fromScale(v24, v24),
			BackgroundColor3 = v7[(i - 1) % #v7 + 1],
			BorderSizePixel = 0,
			ZIndex = 8,
			Parent = parent
		})

		table.insert(self.pops, {
			frame = frame,
			x = v20,
			y = v21,
			vx = math.cos(v22) * v23,
			vy = math.sin(v22) * v23,
			age = 0,
			life = 0.9 * (0.7 + math.random() * 0.5)
		})
	end

	local fxTowerGiftPop = self.sprites:get("fx_tower_gift_pop")

	if fxTowerGiftPop then
		local giftPopArt = self.sprites:holder(parent, 9)
		giftPopArt.Name = "GiftPopArt"
		giftPopArt.Position = UDim2.fromScale(self.sprites:snap(v20), position.Y.Scale + scale2)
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
			local v20 = pop.age / pop.life

			if v20 > 0.6 then
				pop.frame.BackgroundTransparency = v20 > 0.85 and 0.6 or 0.3
			end
		else
			local v20 = math.min(#pop.art.frames, math.floor(pop.age * 18) + 1)
			self.sprites:apply(pop.slot, pop.art, v20)
		end
	end
end

function Tower:onEvent(p: string, data)
	if p == "TowerPeers" then
		self:setPeers(data.list or {})
	elseif p == "TowerWarp" then
		local body = Platformer.newBody(self.map, self.body.time)
		local x = data.x
		local y = data.y
		body.x = x
		body.y = y
		self.body = body
		local x2 = body.x
		local y2 = body.y
		self.prevX = x2
		self.prevY = y2
		self.pendingLand = nil
		TowerMap.ensureStep(self.map, (data.step or 0) + 20)
		self.cameraY = body.y - 38
		self.step = data.step or self.step
		self.hud:setSteps(self.step, self.best)
	elseif p == "TowerBest" then
		self.best = math.max(self.best, data.best or 0)
		self.hud:setSteps(self.step, self.best)
	elseif p == "TowerGift" then
		local step = data.step
		local def = self.def

		for k, v20 in def.milestones or {} do
			if v20.step == step then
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
		local v20, v21 = string.match(towerHudMargins, "^%s*(%d+)%s*,%s*(%d+)%s*$")

		if v20 then
			return tonumber(v20), (tonumber(v21))
		end
	end

	local hud = self.hud

	if hud and hud.sideMargins then
		local sideMargins, v20 = hud:sideMargins()
		return math.max(0, tonumber(sideMargins) or 0), (math.max(0, tonumber(v20) or 0))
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
		local v20

		if arrowSide < 0 then
			v20 = (self.fitLeft or 0) + 6 + 15
		else
			v20 = x - (self.fitRight or 0) - 6 - 15
		end

		local udim = UDim2.fromOffset(math.round(v20), (math.round(p)))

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
	local v20 = (screenSize.X - fitLeft - fitRight) / 2 / scale
	local v21 = view.cameraX + (fitLeft - fitRight) / 2 / scale
	local v22 = screenSize.Y / 2 + (p.y - tile * 0.6 - view.cameraY) * scale

	if v22 < 0 or screenSize.Y < v22 then
		return nil, v22
	end

	if p.x < v21 - v20 then
		return -1, v22
	end

	local x = p.x

	if v21 + v20 < x then
		return 1, v22
	end

	return nil, v22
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
		local v20 = state.screenSize.X - hudMargins - fitRight
		local v21 = (self.map.width + 20) / state.pixelUnit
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
			if v21 * state.pixelStep <= v20 then
				return
			end

			local v22 = state.pixelPhoneZoom and 0.25 or Kit.isTouch() and 0.5 or 1
			local pixelStep = math.max(1, math.floor(v20 / v21 / v22 + 1e-6) * v22)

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
		local v20 = state.pixelPhoneZoom and 0.25 or Kit.isTouch() and 0.5 or 1
		local pixelStep = math.max(v20, math.floor(state.pixelStep * self.fitZoom / v20 + 0.5) * v20)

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
	local v20 = (x - fitLeft - fitRight) / 2 / scale
	local v21 = (fitLeft + (x - fitLeft - fitRight) / 2 - x / 2) / scale

	local unit = self.sprites.unit
	local v22 = math.round(v21 / unit) * unit
	local map = self.map
	local v23 = map.width + 20

	if v23 <= v20 * 2 then
		return map.width / 2 - v22
	end

	if self.fitFollow then
		return math.clamp(value, v20 - 10, map.width + 10 - v20) - v22
	end

	local v24 = x / 2 / scale

	if v23 <= v24 * 2 then
		local v25 = v24 - v23 / 2
		return map.width / 2 - math.clamp(v22, -v25, v25)
	end

	return (math.clamp(value, v24 - 10, map.width + 10 - v24))
end

function Tower:update(p: number)
	local v20 = math.min(p, 0.1)
	self:readTunables()
	local input = self:readInput()
	local body = self.body
	local map = self.map
	local params = self.params
	local step = Platformer.STEP
	self.accumulator += v20
	local flag = true

	if self.stacked then
		self:updateWind(body.time)
		local now = os.clock()

		if now - (self.fitCheckAt or -1e999) >= 0.5 then
			self.fitCheckAt = now
			local hudMargins, v21 = self:hudMargins()

			if hudMargins ~= self.fitLeft or v21 ~= self.fitRight or self:zoom() ~= self.fitZoom then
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
		self:updateStacked(v20)
	else
		self:updatePlayground()
	end

	self:draw(v20)
	self.hud:update(v20)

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
				local v20 = math.max(self.best, self.dingPeak or 0)
				local v21 = step // 10 * 10

				if v20 < v21 and v21 >= 10 and v21 % 100 ~= 0 and not self.milestoneSteps[v21] then
					Sounds.play("ComboTier", 0.35, math.min(0.3, v21 // 10 % 10 * 0.03) + 1)
				end

				self.dingPeak = math.max(v20, step)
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
	local v20 = isStudio and workspace:GetAttribute("TowerMuteState") == true

	if pendingLand and (v20 or not self.leaving) then
		self.pendingLand = nil
	end

	if pendingLand and not (v20 or self.leaving) then
		self.pendingLand = nil
		local aim = self.facing == 1 and 0 or 3.141592653589793
		local towerDropLand

		if isStudio then
			towerDropLand = workspace:GetAttribute("TowerDropLand")
		end

		if typeof(towerDropLand) == "number" and towerDropLand >= 1 then
			workspace:SetAttribute("TowerDropLand", towerDropLand - 1)
		elseif isStudio and workspace:GetAttribute("TowerLandFixOff") == true then
			self.clientState:FireServer(pendingLand.x, pendingLand.y, aim, true, pendingLand.row, self:nextSeq())
		else
			self.request:FireServer("TowerLand", {
				x = pendingLand.x,
				y = pendingLand.y,
				aim = aim,
				row = pendingLand.row,
				seq = self:nextSeq()
			})
		end
	end

	if self.sendTimer >= 0.1 and not (self.leaving or v20) then
		self.sendTimer = 0
		local v21

		if body.grounded then
			v21 = body.surfaceRow or math.floor(body.y / tile + 0.5) + 1
		end

		self.clientState:FireServer(
			body.x,
			body.y,
			self.facing == 1 and 0 or 3.141592653589793,
			body.grounded,
			v21,
			self:nextSeq()
		)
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

	local v20 = math.max(0, (math.floor((map.startY - body.y) / tile + 0.5)))
	self.hud:setSteps(v20, self.bestHeight)
end

function Tower:draw(p: number)
	local body = self.body
	local map = self.map
	local v20 = self.accumulator / Platformer.STEP
	local v21 = self.prevX + (body.x - self.prevX) * v20
	local v22 = self.prevY + (body.y - self.prevY) * v20

	local v23 = body.time - (1 - v20) * Platformer.STEP
	local unit = self.sprites.unit

	for k, mover in map.movers do
		local v24 = self.moverViews[k]
		local v25 = math.abs((mover.row - 1) * tile - self.cameraY) < 900

		if v25 and not v24 then
			v24 = block(self.world, 0, 0, 1, 1, v14.mover, v14.moverTop, 3)
			self.moverViews[k] = v24
		elseif not v25 and v24 then
			v24:Destroy()
			self.moverViews[k] = nil
			v24 = nil
		end

		if not v24 then
			continue
		end

		local moverAt, v26, v27 = Platformer.moverAt(mover, v23)
		local udim = UDim2.fromScale(self.sprites:snap(moverAt), v26)

		if v24.Position ~= udim then
			v24.Position = udim
		end

		local udim2 = UDim2.fromScale(v27, 4 * unit)

		if v24.Size ~= udim2 then
			v24.Size = udim2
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
		local v24 = math.sin(os.clock() * 18) * 12
		local near = v24 + -55
		local far = 225 - v24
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
		local v24 = math.sin(os.clock() * 14) * 16
		local near = v24 + -45
		local far = 220 - v24
		emote.near = near
		emote.far = far
	end

	character:setFacing(self.facing)
	character:setPoseAim(pose, self.facing == 1 and 0 or 3.141592653589793, 0)
	character:setPosition(UDim2.fromScale(v21, v22))
	self:drawPet(
		self.pet,
		p,
		v21,
		v22,
		body.grounded,
		self.facing,
		self.lobby.petOfSlot and self.lobby:petOfSlot(self.lobby.slot)
	)

	self:drawPeers(p)

	local view = self.view
	local scale = view.scale
	local v24 = view.screenSize.X / 2 / scale
	local v25 = view.screenSize.Y / 2 / scale
	local v26 = v22 - 38 - v25 * 2 * 0.1
	local v27 = self.cameraY

	if v26 < v27 - 40 then
		v27 = v26 + 40
	elseif v27 + 50 < v26 then
		v27 = v26 - 50
	end

	local v28 = body.vy > 400 and 14 or 7

	if body.vy > 400 then
		if not self.bannersCleared and self.hud.clearBanners then
			self.bannersCleared = true
			self.hud:clearBanners()
		end
	elseif body.grounded then
		self.bannersCleared = false
	end

	if p > 0 then
		v27 = self.cameraY + (v27 - self.cameraY) * (1 - math.exp(-v28 * p))
	end

	local cameraY

	if self.stacked then
		cameraY = math.min(v27, map.startY + tile * 3 - v25)
	elseif map.height <= v25 * 2 then
		cameraY = map.height / 2
	else
		cameraY = math.clamp(v27, v25, map.height - v25)
	end

	self.cameraY = cameraY
	local v29

	if self.stacked then
		v29 = self:fitCameraX(v21)
	elseif map.width <= v24 * 2 then
		v29 = map.width / 2
	else
		v29 = math.clamp(v21, v24, map.width - v24)
	end

	view:setCamera(v29, cameraY)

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

	for _, v20 in { self.groundGui, self.gameGui, self.hudGui } do
		v20:Destroy()
	end

	for _, v20 in self.hidden do
		if v20.Parent then
			v20.Enabled = true
		end
	end

	table.clear(self.hidden)
end

return Tower