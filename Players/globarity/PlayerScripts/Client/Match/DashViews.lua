local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = require(ReplicatedStorage.Shared.Defs.Player)
local Haptics = require(script.Parent.Parent.Haptics)
local Sounds = require(script.Parent.Parent.Sounds)

local v = { 0.1, 0.45, 0.8 }

local color = Color3.fromRGB(190, 225, 255)

local color2 = Color3.fromRGB(196, 186, 168)

local color3 = Color3.fromRGB(150, 190, 235)

local DashViews = {}
DashViews.__index = DashViews

function DashViews.new(matchView)
	local self = setmetatable({}, DashViews)
	self.matchView = matchView
	self.dashes = {}
	self.ghosts = {}
	return self
end

function DashViews:onScreen(p: number, p2: number, p3: number, p4: number): boolean
	local view = self.matchView.view
	local visibleSize, v2 = view:getVisibleSize()
	local v3 = visibleSize / 2 + 80
	local v4 = v2 / 2 + 80
	local cameraX = view.cameraX
	local cameraY = view.cameraY
	local v5 = math.max(p, p3)

	if cameraX - v3 <= v5 and math.min(p, p3) <= cameraX + v3 then
		local v6 = math.max(p2, p4)

		if cameraY - v4 <= v6 then
			return math.min(p2, p4) <= cameraY + v4
		end

		return false
	end

	return false
end

function DashViews:play(slot: number, p: number, p2: number, toX: number, toY: number, flag: boolean)
	local matchView = self.matchView
	local dash = Player.dash
	local time = matchView.time
	local players = matchView.players

	if not flag then
		players:startDash(slot, toX, toY, dash.time, time)
	end

	local onScreen = self:onScreen(p, p2, toX, toY)

	local titan = matchView.titan
	local mech

	if titan == nil or titan.isPiloting == nil then
		mech = false
	else
		mech = titan:isPiloting(slot)
	end

	if mech then
		titan:dash(slot, p, p2, toX, toY, dash.time, flag, onScreen)
	else
		players:setDashFlash(slot, time + dash.invincible, dash.invincible)

		if players.setDashPose then
			players:setDashPose(slot, time, toX - p)
		end

		if onScreen then
			matchView.effects:dust(p, p2 + 14, 30, color2)
		end
	end

	table.insert(self.dashes, {
		slot = slot,
		start = time,
		finish = time + dash.time,
		toX = toX,
		toY = toY,
		next = 1,
		onScreen = onScreen,
		mech = mech
	})

	Sounds.play("Dash", flag and 1 or matchView:volumeAt(p, p2) * 0.5, mech and 0.7 or nil)

	if flag then
		Haptics.play("dash", 0.35)
	end
end

function DashViews:ghost(p: number, flag: boolean?)
	if #self.ghosts >= 9 then
		return
	end

	local v2, v3

	if flag then
		v2 = self.matchView.titan:ghostSource(p)
		v3 = color3
	else
		local view = self.matchView.players:getView(p)

		if view and view.ready and not (view.hidden or view.downed or view.ninjaHidden) then
			v2 = view.character.root
			v3 = color
		else
			return
		end
	end

	if not v2 then
		return
	end

	local dashGhost = v2:Clone()
	local labels = {}

	for _, guiObject in dashGhost:GetDescendants() do
		if guiObject:IsA("ImageLabel") and guiObject.Visible and guiObject.ImageTransparency < 1 then
			local imageColor3 = guiObject.ImageColor3
			guiObject.ImageColor3 = Color3.new(imageColor3.R * v3.R, imageColor3.G * v3.G, imageColor3.B * v3.B)
			table.insert(labels, { guiObject, guiObject.ImageTransparency })
			guiObject.ImageTransparency = 1 - (1 - guiObject.ImageTransparency) * 0.55
		elseif flag and guiObject:IsA("TextLabel") then
			guiObject.Visible = false
		elseif flag and guiObject:IsA("Frame") then
			guiObject.BackgroundTransparency = 1
		end
	end

	dashGhost.Name = "DashGhost"
	dashGhost.ZIndex = v2.ZIndex - 1
	dashGhost.Parent = v2.Parent
	table.insert(self.ghosts, { root = dashGhost, labels = labels, start = self.matchView.time })
end

function DashViews:update()
	local matchView = self.matchView
	local time = matchView.time
	local dashes = self.dashes

	for i = #dashes, 1, -1 do
		local dash = dashes[i]

		if dash.next <= #v and time - dash.start >= v[dash.next] * (dash.finish - dash.start) then
			if dash.onScreen then
				self:ghost(dash.slot, dash.mech)
			end

			dash.next += 1
		end

		if not (dash.finish <= time) then
			continue
		end

		if dash.onScreen and not dash.mech then
			matchView.effects:puff(dash.toX, dash.toY + 14 - 4, 8, color2, 0.3)
		end

		dashes[i] = dashes[#dashes]
		dashes[#dashes] = nil
	end

	local ghosts = self.ghosts

	for i = #ghosts, 1, -1 do
		local ghost = ghosts[i]
		local v2 = (time - ghost.start) / 0.2

		if v2 >= 1 then
			ghost.root:Destroy()
			ghosts[i] = ghosts[#ghosts]
			ghosts[#ghosts] = nil
		else
			local v3 = 0.55 * (1 - v2)

			for _, label in ghost.labels do
				label[1].ImageTransparency = 1 - (1 - label[2]) * v3
			end
		end
	end
end

return DashViews