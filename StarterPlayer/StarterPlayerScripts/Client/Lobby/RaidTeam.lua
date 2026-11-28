local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Leaderboards = require(ReplicatedStorage.Shared.Defs.Leaderboards)
local Looks = require(ReplicatedStorage.Shared.Looks)
local Plaza = require(ReplicatedStorage.Shared.Defs.Plaza)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local PetFollow = require(script.Parent.Parent.PetFollow)
local Shapes = require(script.Parent.Parent.Shapes)
local Style = require(script.Parent.Parent.UI.Style)

local font = Style.font

local v = {
	sideDx = 115,
	sideDy = 8,
	frontDy = 115,
	front = {
		{ 0 },
		{ -75, 75 },
		{ 0 },
		{ -70, 70 }
	}
}

local v2 = {
	gold = Color3.fromRGB(255, 214, 96),
	mine = Style.color.selected,
	dim = Color3.fromRGB(200, 206, 230),
	silhouette = Color3.fromRGB(34, 36, 46),
	plinthTop = Color3.fromRGB(232, 184, 74),
	plinthFront = Color3.fromRGB(37, 48, 94)
}

local RaidTeam = {}
RaidTeam.__index = RaidTeam

local function displayName(p)
	return p.display or p.name or "Survivor"
end

local function spotsFor(p: number, boardX: number, boardFeet: number, layout)
	local v3 = { -1, 1 }
	local v4 = {}
	local v5 = boardFeet + layout.frontDy
	local function front(p2: number, face: number) -- 1 equivalent call inferred from this helper
		table.insert(v4, {
			x = boardX + p2,
			y = v5,
			face = face,
			side = false
		})
	end
	local function sideSpot(p2: number) -- 2 equivalent calls inferred from this helper
		table.insert(v4, {
			x = boardX + p2 * layout.sideDx,
			y = boardFeet + layout.sideDy,
			face = -p2,
			side = true
		})
	end
	local v6 = layout.front[p] or layout.front[4]

	if p >= 3 then
		sideSpot(v3[1]) -- inferred equivalent call
	end

	for k, v7 in v6 do
		front(v7, #v6 == 1 and 1 or k == 1 and 1 or -1) -- inferred equivalent call
	end

	if p >= 3 then
		sideSpot(v3[2]) -- inferred equivalent call
	end

	return v4
end

function RaidTeam.new(p)
	local raid = Plaza.raid

	if not (raid and raid.ranks) then
		return nil
	end

	local object = setmetatable({}, RaidTeam)
	object.layers = p.layers
	object.pixel = p.pixel
	object.myId = Players.LocalPlayer.UserId
	object.Character = CharacterArt.class()
	local ranks = raid.ranks
	object.boardX = ranks.x
	object.boardFeet = ranks.y + ranks.h / 2
	local team = raid.team or {}
	object.layout = {
		sideDx = team.sideDx or v.sideDx,
		sideDy = team.sideDy or v.sideDy,
		frontDy = team.frontDy or v.frontDy,
		front = team.front or v.front
	}

	object.people = {}
	object.count = 0
	object.key = nil
	object:buildRecord()
	return object
end

function RaidTeam:setClearance(p: number)
	self.clearY = self.boardFeet + p
end

function RaidTeam:buildRecord()
	local v3 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 1000000,
		Parent = self.layers.Text
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	Kit.icon("crown", {
		Size = UDim2.fromOffset(26, 26),
		LayoutOrder = 1,
		ZIndex = 1000000,
		Parent = v3
	})

	self.recordText = Create("TextLabel", {
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		FontFace = font.display,
		Text = "#1",
		TextSize = 17,
		TextColor3 = v2.gold,
		LayoutOrder = 2,
		ZIndex = 1000000,
		Parent = v3
	}, { Create("UIStroke", { Color = Shapes.OUTLINE, Thickness = 1.6 }) })

	self.record = v3
end

function RaidTeam:buildPerson(spot)
	local person = { spot = spot }
	local pixel = self.pixel
	local statueHeight = 80
	local textSize = 12
	local plinthW = 52

	local v3 = pixel
		and (pixel:get("camp_RaidPlinth") and "camp_RaidPlinth" or pixel:get("hall_plinth") and "hall_plinth" or nil)
	local v4, v5

	if v3 then
		local v6 = pixel:get(v3)
		local points = v6.points or {}
		local top = points.top or { math.round(v6.anchor[1]), 0 }
		local v7, v8 = pixel:at(v3, top[1], top[2])
		local feetX = pixel:gridX(spot.x) + v7
		local feetY = pixel:gridY(spot.y) + v8
		v4 = Shapes.group(self.layers.Players, feetX, feetY, Shapes.depth(spot.y))
		pixel:sprite(v4, v3, 1, false, math.round(v6.anchor[1]) - top[1], math.round(v6.anchor[2]) - top[2])

		if points.plate then
			local _, v9, _, v10 = pixel:rect(v3, points.plate)
			v5 = (v9 + v10) / 2 - v8

			textSize = math.clamp(math.floor(v10 - v9 + 2), 9, 12)
		else
			v5 = -v8 * 0.5
		end

		local v9 = v6.frames and v6.frames[1]
		plinthW = not v9 and 52 or v9[3] * pixel.unit
		person.groundY = -v8
		person.feetX = feetX
		person.feetY = feetY
		statueHeight = self.Character.height or 80
	else
		v4 = Shapes.group(self.layers.Players, spot.x, spot.y - 22, Shapes.depth(spot.y))
		Shapes.rect(v4, 0, 13, plinthW, 18, v2.plinthFront, {
			stroke = Shapes.OUTLINE,
			strokeThickness = 2,
			z = 1
		})

		Shapes.rect(v4, 0, 2, plinthW + 2, 6, v2.plinthTop, {
			stroke = Shapes.OUTLINE,
			strokeThickness = 2,
			z = 1
		})

		person.groundY = 22
		local x = spot.x
		local feetY = spot.y - 22
		person.feetX = x
		person.feetY = feetY
		v5 = 13
	end

	person.group = v4
	person.plinthW = plinthW
	person.statueHeight = statueHeight
	person.character = self.Character.new(v4, Looks.DEFAULT, 80)
	person.character:setFacing(spot.face)
	person.character:setPosition(UDim2.fromOffset(0, 0))
	person.character:setDepth(5)
	person.lookKey = ""
	person.breath = spot.x / 97

	person.nameLabel = Create("TextLabel", {
		AutoLocalize = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(0, v5),
		Size = UDim2.fromOffset(240, 16),
		BackgroundTransparency = 1,
		FontFace = font.heavy,
		TextSize = textSize,
		TextColor3 = Color3.new(1, 1, 1),
		Visible = false,
		ZIndex = 6,
		Parent = v4
	}, { Create("UIStroke", { Color = Shapes.OUTLINE, Thickness = 1.6 }) })

	local character = person.character
	local new = PetFollow.new
	local players = self.layers.Players
	local v6

	if CharacterArt.pixel() then
		v6 = character.sprites
	end

	person.pet = new(players, v6)

	if spot.side then
		local petX = spot.x - spot.face * (plinthW / 2)
		local petY = spot.y + 44
		local face = spot.face
		person.petX = petX
		person.petY = petY
		person.petFace = face
	else
		person.petX = spot.x - spot.face * (plinthW / 2 + 17)
		local y = spot.y
		local face = spot.face
		person.petY = y
		person.petFace = face
	end

	person.petHopAt = person.breath % 7
	return person
end

function RaidTeam:destroyPeople()
	for _, person in self.people do
		person.character:destroy()
		person.pet:destroy()
		person.group:Destroy()
	end

	table.clear(self.people)
end

function RaidTeam:setEntry(data, _)
	local members = data and data.members or {}
	local visible

	if data == nil then
		visible = false
	else
		visible = #members > 0
	end

	local count2 = not visible and 4 or math.clamp(#members, 1, 4)

	if count2 ~= self.count or #self.people == 0 then
		self:destroyPeople()
		self.count = count2
		local v3

		if Plaza.raidTeamSpots then
			v3 = Plaza.raidTeamSpots(count2)
		end

		if not v3 or #v3 == 0 then
			v3 = spotsFor(count2, self.boardX, self.boardFeet, self.layout)
		end

		for _, v4 in v3 do
			table.insert(self.people, self:buildPerson(v4))
		end
	end

	local members2 = {}

	for _, member in members do
		table.insert(members2, member)
	end

	table.sort(members2, function(a, b)
		local v3 = a.id == self.myId
		return v3 ~= (b.id == self.myId) and v3
	end)

	local v3 = {}
	local v4 = {}

	for k, person in self.people do
		local v5 = if person.spot.side then v3 else v4
		table.insert(v5, k)
	end

	local v5 = {}

	for _, v6 in v4 do
		table.insert(v5, v6)
	end

	for _, v6 in v3 do
		table.insert(v5, v6)
	end

	for k, v6 in v5 do
		local person = self.people[v6]
		local v7

		if visible then
			v7 = members2[k]
		end

		local v8 = if v7 and v7.look then v7.look else Looks.DEFAULT

		if v8.effect then
			v8 = table.clone(v8)
			v8.effect = nil
		end

		local joined = table.concat({
			tostring(v8.face),
			tostring(v8.hair),
			tostring(v8.hairColor),
			tostring(v8.skinColor),
			tostring(v8.eyeColor),
			tostring(v8.outfit),
			tostring(v8.top),
			tostring(v8.bottom),
			tostring(v8.boots),
			tostring(v8.hat),
			tostring(v8.hatColor),
			tostring(v8.topColor),
			tostring(v8.bottomColor),
			tostring(v8.bootsColor),
			(tostring(v8.extra))
		}, "|")

		if joined ~= person.lookKey then
			person.lookKey = joined
			person.character:setLook(v8)
		end

		local character = person.character
		local v9

		if not v7 then
			v9 = v2.silhouette
		end

		character:setTint(v9)
		person.filled = v7 ~= nil
		person.nameLabel.Visible = v7 ~= nil

		if v7 then
			person.nameLabel.Text = v7.display or v7.name or "Survivor"
			local nameLabel = person.nameLabel
			local textColor

			if v7.id == self.myId then
				textColor = v2.mine
			else
				textColor = Color3.new(1, 1, 1)
			end

			nameLabel.TextColor3 = textColor
		end

		person.pet:setPet(v7 and v7.pet, v7 and v7.petGrade, v7 and v7.petPlain)
		person.pet:setDepth(Shapes.depth(person.petY))
	end

	local total = 0
	local count = 0
	local recordY = 1e999

	for _, person in self.people do
		if person.spot.side then
			continue
		end

		total += person.feetX
		count += 1
		recordY = math.min(recordY, person.feetY - person.statueHeight - 2)
	end

	local recordX

	if count > 0 then
		recordX = total / count
	else
		recordX = self.boardX
	end

	self.recordX = recordX

	if self.clearY then
		recordY = math.max(recordY, self.clearY + 11 + 13 + 3)
	end

	self.recordY = recordY
	self.record.Visible = visible

	if visible then
		self.recordText.Text = `#1  {Leaderboards.raidTime(data.ms or data.value)}`
	end

	self.record.Position = UDim2.fromScale(self.recordX, self.recordY)
end

function RaidTeam:update(p: number, poseAt: number)
	if poseAt - (self.poseAt or -1e999) >= 1 / 15 then
		self.poseAt = poseAt

		for _, person in self.people do
			person.character:setPose(self.Character.idlePose(poseAt + person.breath))
		end
	end

	if self.record.Visible then
		local v3 = (math.sin(poseAt * 2.4) * 0.5 + 0.5) * 3
		self.record.Position = UDim2.fromScale(self.recordX, self.recordY + v3)
	end

	for _, person in self.people do
		if not person.pet.id then
			continue
		end

		if person.petHopAt <= poseAt then
			person.petHopAt = poseAt + 7 + math.random() * 3
			person.pet:hop()
		end

		person.pet:preview(p, poseAt, person.petX, person.petY, "sit", person.petFace, true)
	end
end

return RaidTeam