local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enemies = require(ReplicatedStorage.Shared.Defs.Enemies)
local LowEnd = require(script.Parent.LowEnd)
local Character = require(script.Character)
local Figure = require(script.Figure)
local Fx = require(script.Fx)
local Juice = require(script.Juice)
local Render = require(script.Render)
local Sprites = require(script.Sprites)

local Pixel = {}
Pixel.__index = Pixel

function Pixel.new(matchView)
	local object = setmetatable({}, Pixel)
	object.matchView = matchView
	object.sprites = Sprites.shared()
	object.unit = object.sprites.unit
	object.stepConnection = Render.attach(matchView.view, object.unit, object.sprites.data.zoom)
	object.Character = Character.bind(object.sprites)
	print(`[Pixel] preview on: art px = {object.unit} world units`)
	return object
end

function Pixel.figureNames(p: string)
	return {
		normal = `zombie_{p}`,
		blood = `zombie_{p}_blood`,
		ghoul = `zombie_{p}_ghoul`,
		flash = `zombie_{p}_flash`,
		shadow = `zombie_{p}_shadow`,
		attack = `zombie_{p}_attack`,
		attackBlood = `zombie_{p}_attack_blood`,
		attackGhoul = `zombie_{p}_attack_ghoul`,
		attackFlash = `zombie_{p}_attack_flash`
	}
end

local v = {
	Leaper = Color3.fromRGB(255, 205, 160),
	SandPharaoh = Color3.fromRGB(255, 225, 150),
	Wrecker = Color3.fromRGB(150, 235, 220),
	Splitter = Color3.fromRGB(255, 200, 120),
	Splitling = Color3.fromRGB(255, 215, 150),
	Crawler = Color3.fromRGB(200, 170, 230)
}

local color = Color3.fromRGB(150, 235, 220)

function Pixel:isArt(p: string): boolean
	local v2 = self.sprites:get(p)
	local v3 = v2 and self.sprites.data.sheets[v2.sheet]
	return v3 ~= nil and not v3.editable
end

function Pixel:figureFactory(p: string)
	local v2 = Pixel.figureNames(p)
	local v3 = 1
	local enemy = Enemies[p]

	if
		(enemy and enemy.artFirst or not self:isArt(v2.normal))
		and enemy
		and enemy.art
		and self:isArt(`zombie_{enemy.art}`)
	then
		v2 = Pixel.figureNames(enemy.art)
	end

	if not self:isArt(v2.normal) then
		local enemy2 = Enemies[p]
		local look = enemy2 and enemy2.look

		if look and self:isArt(`zombie_{look}`) then
			v2 = Pixel.figureNames(look)
			local tint = v[p]

			if not tint then
				tint = if enemy2.set == 2 then color else nil
			end

			v2.tint = tint
			local enemy3 = Enemies[look]

			if enemy2.lookScale then
				v3 = enemy2.lookScale
			elseif enemy3 and enemy3.radius > 0 then
				v3 = enemy2.radius / enemy3.radius
			end
		elseif not self.sprites:get(v2.normal) then
			return nil
		end
	end

	local enemy2 = Enemies[p]

	if LowEnd.reduced() or enemy2 and enemy2.noShadow then
		v2.shadow = nil
	end

	local sprites = self.sprites
	return function(p2, p3)
		local v4 = Figure.new(sprites, p2, p3, v2)

		if math.abs(v3 - 1) > 0.01 then
			v4:setBaseScale(v3)
		end

		return v4
	end
end

function Pixel:climbLook(p: string, flag: boolean?, p2: string?, color2: Color3?)
	local v2 = Pixel.figureNames(p)
	local v3 = nil

	if not self:isArt(v2.normal) then
		local enemy = Enemies[p]
		local look = enemy and enemy.look

		if look and self:isArt(`zombie_{look}`) then
			v2 = Pixel.figureNames(look)
			v3 = v[p]

			if not v3 then
				v3 = if enemy.set == 2 then color else nil
			end
		end
	end

	local sprites = self.sprites
	local v4 = v2.normal

	local map = self.matchView and self.matchView.map
	local raidSkin = map and map.raid and (map.raidSkin or "pirate")

	if raidSkin and sprites:get(`{v4}_{raidSkin}`) then
		local v5 = `{v4}_{raidSkin}_flash`
		local formatted = `{v4}_{raidSkin}`

		if not sprites:get(v5) then
			v5 = v2.flash
		end

		return formatted, v5, nil
	end

	if flag and sprites:get(v2.blood) then
		v4 = v2.blood
	elseif p2 and sprites:get(`{v2.normal}_{p2}`) then
		v4 = `{v2.normal}_{p2}`
	elseif p2 and color2 then
		if v3 then
			v3 = Color3.new(v3.R * color2.R, v3.G * color2.G, v3.B * color2.B)
		else
			v3 = color2
		end
	end

	return v4, v2.flash, v3
end

local v2 = { Ships = true, Subway = true, Lab = true }
function Pixel.mapView(p)
	local map = p.matchView.map

	if not map.tiles then
		return nil
	end

	local v3

	if map.view == nil then
		v3 = p.sprites:get(`map_{map.id}_floor`) or p.sprites:get("tile_roof1_floor")
	else
		v3 = false
	end

	if v3 or v2[map.view] then
		local Map = require(script.Map)
		return Map.new(p.matchView, p.sprites)
	end

	return nil
end

function Pixel:structureDrawer(p)
	if not self.structures then
		local Structures = require(script.Structures)
		self.structures = Structures.new(self.sprites)
	end

	return self.structures:drawer(p)
end

function Pixel:install()
	local matchView = self.matchView
	self.fx = Fx.new(self.sprites, matchView)
	self.fx:install(matchView.effects, matchView.bullets)

	self.juice = Juice.new(self.fx, matchView)
	self.fx.juice = self.juice

	local Status = require(script.Status)
	self.status = Status.new(self.sprites, matchView)
	local Icons = require(script.Icons)
	self.restoreIcons = Icons.install(self.sprites, { matchView.hud.root })
end

function Pixel:update(p: number)
	if self.fx then
		self.fx:update(p)
	end

	if self.status then
		self.status:update(p)
	end

	if self.juice then
		self.juice:update()
	end

	local pixelShowcase = workspace:GetAttribute("PixelShowcase")
	local v3 = pixelShowcase == true or typeof(pixelShowcase) == "number"

	if v3 and not self.showcase then
		local Showcase = require(script.Showcase)
		local new = Showcase.new
		local sprites = self.sprites
		local matchView = self.matchView

		if typeof(pixelShowcase) ~= "number" then
			pixelShowcase = nil
		end

		self.showcase = new(sprites, matchView, pixelShowcase)
	elseif not v3 and self.showcase then
		self.showcase:destroy()
		self.showcase = nil
	end

	if self.showcase then
		self.showcase:update(p)
	end
end

function Pixel:destroy()
	self.stepConnection:Disconnect()

	if self.restoreIcons then
		self.restoreIcons()
	end

	if self.status then
		self.status:destroy()
	end

	if self.juice then
		self.juice:destroy()
	end

	if self.showcase then
		self.showcase:destroy()
	end

	local Map = require(script.Map)
	Map.release()
end

return Pixel