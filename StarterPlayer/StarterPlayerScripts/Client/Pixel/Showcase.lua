local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterParts = require(ReplicatedStorage.Shared.Defs.CharacterParts)
local Looks = require(ReplicatedStorage.Shared.Looks)
local Character = require(script.Parent.Character)

local v = {
	hair = "hair",
	face = "face",
	outfit = "outfit",
	boots = "boots",
	hat = "hat"
}

local Showcase = {}
Showcase.__index = Showcase

local function itemsWithArt(p)
	local result = {}

	for k, item in CharacterParts.items do
		local v2 = v[item.category]

		if not v2 or item.reaction or not Character.hasItem(p, v2, k) then
			continue
		end

		result[v2] = result[v2] or {}
		table.insert(result[v2], k)
	end

	for _, list in result do
		table.sort(list)
	end

	if result.hat then
		table.insert(result.hat, "none")
	end

	return result
end

local function gunsWithArt(p)
	local result = {}

	for k in p.data.sprites do
		local v2 = string.match(k, "^gun_(%w+)$")

		if v2 then
			table.insert(result, v2)
		end
	end

	table.sort(result)
	return result
end

local function colorsWithArt(p, p2: string, items)
	local v2 = p.data.palettes and p.data.palettes[p2]
	local result = {}

	for _, item in items do
		if not v2 or v2[item.name] then
			table.insert(result, item)
		end
	end

	return if #result > 0 then result else items
end

function Showcase.new(p, matchView, value: number?)
	local self = setmetatable({}, Showcase)
	local v2 = math.clamp(math.floor(value or 8), 1, 200)
	self.radius = math.max(150, v2 * 6)
	self.matchView = matchView
	local localPlayer = matchView.localPlayer
	local x = localPlayer.x
	local y = localPlayer.y
	self.centerX = x
	self.centerY = y
	self.time = 0
	self.characters = {}
	local v3 = itemsWithArt(p)
	local v4 = colorsWithArt(p, "hair", Looks.HAIR_COLORS)
	local v5 = colorsWithArt(p, "skin", Looks.SKIN_TONES)
	local v6 = colorsWithArt(p, "eye", Looks.EYE_COLORS)
	local v7 = gunsWithArt(p)
	local players = matchView.view.layers.Players

	for i = 1, v2 do
		local clone = table.clone(Looks.DEFAULT)
		local count = 0

		for k, v8 in v3 do
			count += 1
			clone[k] = v8[(i - 1 + count) % #v8 + 1]
		end

		clone.hairColor = v4[(i - 1) % #v4 + 1].color
		clone.skinColor = v5[(i * 3 - 1) % #v5 + 1].color
		clone.eyeColor = v6[(i * 2 - 1) % #v6 + 1].color
		local character = Character.create(p, players, clone, true)

		if #v7 > 0 then
			character:setWeapon({
				icon = v7[(i - 1) % #v7 + 1]
			})
		end

		table.insert(self.characters, {
			character = character,
			offset = (i - 1) / v2 * 3.141592653589793 * 2,
			phase = 0
		})
	end

	return self
end

function Showcase:update(p: number)
	self.time += p
	local radius = self.radius
	local v2 = 70 / radius
	local view = self.matchView.view
	local visibleSize, v3 = view:getVisibleSize()
	local v4 = visibleSize / 2 + 160
	local v5 = v3 / 2 + 160

	for _, character in self.characters do
		local v6 = character.offset + self.time * v2
		local v7 = self.centerX + math.cos(v6) * radius
		local v8 = self.centerY + math.sin(v6) * radius * 0.6
		local v9 = v6 + 1.5707963267948966
		character.phase = (character.phase + p * 12) % 6.283185307179586
		local character2 = character.character

		if v4 < math.abs(v7 - view.cameraX) or v5 < math.abs(v8 - view.cameraY) then
			character2:releaseBake()
		else
			character2:setFacing(math.cos(v9) >= 0 and 1 or -1)
			character2:setPoseAim(Character.walkPose(character.phase), v9, 0)
			character2:setPosition(UDim2.fromScale(v7, v8))
			character2:setDepth(math.floor(v8 / 4) + 1000)
		end
	end
end

function Showcase:destroy()
	for _, character in self.characters do
		character.character:destroy()
	end
end

return Showcase