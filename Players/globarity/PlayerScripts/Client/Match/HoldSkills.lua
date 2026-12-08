local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local Shop = require(ReplicatedStorage.Shared.Defs.Shop)
local Gamepad = require(script.Parent.Parent.Gamepad)
local InputMode = require(script.Parent.Parent.InputMode)
local TouchTap = require(script.Parent.Parent.UI.TouchTap)

local HoldSkills = {}
HoldSkills.__index = HoldSkills

local color = Color3.fromRGB(0, 255, 110)

local v = false

local v2 = { Leap = true, Mech = true, Decoy = true, Cuts = true }
local v3 = { Buff = true, Overclock = true, SkyMech = true }
local v4 = {
	Drone = true,
	Spark = true,
	Abomination = true,
	Raise = true,
	Whirl = true
}

local function repeats(p): boolean -- 1 equivalent call inferred from this helper
	return not v2[p.kind]
end

local function waitsForServer(p)
	return v3[p.kind] or v4[p.kind] or p.kind == "Defib" or p.cooldown ~= nil
end

function HoldSkills.new(matchView, keys, pads)
	local object = setmetatable({}, HoldSkills)
	object.matchView = matchView
	object.keys = keys
	object.pads = pads
	object.held = {}
	object.sessions = {}
	object.swallowUntil = {}
	object.pendingUntil = {}
	object.touchLock = {}
	object.presses = {}
	object.swallowLift = {}
	object.mineAt = {}
	object.gridAt = {}
	object.gridSent = {}
	object.still = { x = 0, y = 0, since = os.clock() }
	object.connections = {}
	table.insert(object.connections, UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
		local key = keys[input.KeyCode]

		if key and not gameProcessed then
			object:begin(key, { keyCode = input.KeyCode })
		end
	end))

	table.insert(object.connections, UserInputService.InputEnded:Connect(function(input)
		local key = keys[input.KeyCode]
		local v5 = key and object.held[key]

		if v5 and v5.keyCode == input.KeyCode and not v5.pad then
			object:stop(key)
		end
	end))

	local disconnect = InputMode.onPress(function(keyCode, flag: boolean, flag2: boolean)
		local pad = pads[keyCode]

		if not pad then
			return
		end

		if flag then
			if not (flag2 or Gamepad.isFocused()) then
				object:begin(pad, { keyCode = keyCode, pad = true })
			end
		else
			local v5 = object.held[pad]

			if v5 and v5.pad and v5.keyCode == keyCode then
				object:stop(pad)
			end
		end
	end)
	table.insert(object.connections, { Disconnect = disconnect })
	local function stopAll()
		for k in object.held do
			object:stop(k)
		end

		for k in matchView.hud and matchView.hud.gearTiles or {} do
			object.touchLock[k] = true
		end
	end
	table.insert(object.connections, GuiService.MenuOpened:Connect(stopAll))
	table.insert(object.connections, UserInputService.WindowFocusReleased:Connect(stopAll))
	table.insert(object.connections, UserInputService.GamepadDisconnected:Connect(stopAll))
	return object
end

function HoldSkills.destroy(p)
	for _, connection in p.connections do
		connection:Disconnect()
	end

	table.clear(p.connections)
end

function HoldSkills:begin(p: number, state)
	local now = os.clock()
	state.since = state.since or now
	self.held[p] = state
	local v5 = {}
	self.sessions[p] = v5
	local class = Classes[self.matchView.class]
	local v6 = class and class.gears[p]
	local v7 = v6 and Gear[v6]

	if not v7 then
		return
	end

	local mineUnderFeet = self:mineUnderFeet(v6)

	if mineUnderFeet then
		v5.removeId = mineUnderFeet
		v5.removeFrom = state.since
		v5.removing = true
	end

	if Shop.onGrid(v7) then
		local gridAt = self.gridAt
		local v8

		if not state.touch then
			v8 = self:footKey()
		end

		gridAt[p] = v8
	end

	if not state.touch and (v7.kind == "Mine" or v7.kind == "Trap") then
		local localPlayer = self.matchView.localPlayer
		self.mineAt[p] = { x = localPlayer.x, y = localPlayer.y }
	end
end

function HoldSkills:stop(p: number)
	self.held[p] = nil
	self.sessions[p] = nil
	local hud = self.matchView.hud

	if hud and hud.setTileHold then
		hud:setTileHold(p, nil)
	end
end

function HoldSkills.swallowTap(data, p: number): boolean
	local v5 = data.held[p]

	if v5 and v5.touch and v5.active or data.swallowLift[p] then
		return true
	end

	return os.clock() < (data.swallowUntil[p] or 0)
end

function HoldSkills:defOf(p: number)
	local class = Classes[self.matchView.class]
	local v5 = class and class.gears[p]
	return v5 and Gear[v5]
end

function HoldSkills:noteSent(p: number)
	local def = self:defOf(p)

	if def and (v3[def.kind] or v4[def.kind] or def.kind == "Defib" or def.cooldown ~= nil) then
		self.pendingUntil[p] = os.clock() + 1
	end
end

function HoldSkills:notePress(p: number)
	local def = self:defOf(p)

	if not def or v2[def.kind] or v then
		return
	end

	local now = os.clock()
	local nows = self.presses[p] or {}
	self.presses[p] = nows
	table.insert(nows, now)

	while #nows > 0 and now - nows[1] > 1 do
		table.remove(nows, 1)
	end

	if #nows >= 5 then
		v = true
		local hud = self.matchView.hud

		if hud then
			hud:toast("Tip: hold the button to keep using it!", color, 4)
		end
	end
end

function HoldSkills.onUsed(p, p2: number)
	p.pendingUntil[p2] = nil
end

function HoldSkills.muted(data, value, toldReason): boolean
	if typeof(value) ~= "number" then
		return false
	end

	data.pendingUntil[value] = nil

	if typeof(toldReason) == "string" and string.find(toldReason, "already something", 1, true) then
		data.gridAt[value] = nil

		if os.clock() - (data.gridSent[value] or -1e999) < 1 then
			return true
		end
	end

	local v5 = data.held[value] and data.sessions[value]

	if not v5 then
		return false
	end

	if v5.toldReason == toldReason then
		return true
	end

	v5.toldReason = toldReason
	return false
end

function HoldSkills:mineUnderFeet(p: string)
	local matchView = self.matchView
	local v5 = Gear[p]

	if not v5 or not Shop.onGrid(v5) or matchView.me.sheltered then
		return nil
	end

	local localPlayer = matchView.localPlayer
	local viewAt = matchView.structures:viewAt(Shop.placeCellOf(localPlayer.x, localPlayer.y))

	if not viewAt or viewAt.owner ~= matchView.slot or viewAt.gearId ~= p then
		return nil
	end

	if v5.kind ~= "Bunker" then
		local placeCenter, v6 = Shop.placeCenterOf(v5, localPlayer.x, localPlayer.y)

		if math.abs(viewAt.x - placeCenter) >= 1 or math.abs(viewAt.y - v6) >= 1 then
			return nil
		end
	end

	return viewAt.id
end

function HoldSkills:footKey()
	local localPlayer = self.matchView.localPlayer
	local placeCell, v5 = Shop.placeCellOf(localPlayer.x, localPlayer.y)
	return `{placeCell}:{v5}`
end

function HoldSkills:gridOpen(p): boolean
	local matchView = self.matchView
	local localPlayer = matchView.localPlayer

	for _, v5 in Shop.placeCentersOf(p, localPlayer.x, localPlayer.y) do
		local flag = true

		for _, v6 in Shop.coveredCells(p, v5.X, v5.Y) do
			if matchView.structures:viewAt(v6.X, v6.Y) then
				flag = false
				break
			end
		end

		if flag then
			return true
		end
	end

	return false
end

function HoldSkills:defibTarget(p): boolean
	local matchView = self.matchView
	local localPlayer = matchView.localPlayer
	local range = p.range or 300

	for _, view in matchView.players.views do
		if not view.ready then
			continue
		end

		local v5 = view.x - localPlayer.x
		local v6 = view.y - localPlayer.y

		if v5 * v5 + v6 * v6 <= range * range and (view.downed or (view.hp or 0) < (view.maxHp or 1)) then
			return true
		end
	end

	return false
end

function HoldSkills:wants(p: number, p2: string, p3, data, p4: number): boolean
	local matchView = self.matchView
	local kind = p3.kind

	if v2[p3.kind] or data.blocked or ((data.cooldown or 0) > 0 or p4 < (self.pendingUntil[p] or 0)) then
		return false
	end

	if v3[kind] and (data.active or 0) > 1 then
		return false
	end

	if v4[kind] then
		local maxCount = data.maxCount or data.cap or data.holdCap

		if maxCount and maxCount <= (data.count or 0) then
			return false
		end
	end

	if kind == "Defib" and not self:defibTarget(p3) then
		return false
	end

	if kind == "Mine" or kind == "Trap" then
		local v5 = self.mineAt[p]
		local localPlayer = matchView.localPlayer

		if v5 then
			local v6 = localPlayer.x - v5.x
			local v7 = localPlayer.y - v5.y

			if v6 * v6 + v7 * v7 < 1600 then
				return false
			end
		end
	end

	if Shop.onGrid(p3) then
		if
			matchView.me.sheltered
			or data.maxCount and (data.count or 0) >= data.maxCount
			or (self.gridAt[p] == self:footKey() or not self:gridOpen(p3))
		then
			return false
		end
	end

	if
		(matchView:gearDefFor(matchView.slot, p2) or p3).useInterval
		and matchView.time < (matchView.useReady[p2] or 0)
	then
		return false
	end

	return true
end

local function stillDown(p) -- 1 equivalent call inferred from this helper
	if p.pad then
		return InputMode.isHeld(p.keyCode)
	end

	return UserInputService:IsKeyDown(p.keyCode)
end

function HoldSkills:update()
	local matchView = self.matchView
	local hud = matchView.hud
	local class = Classes[matchView.class]

	if not (class and hud) then
		return
	end

	local now = os.clock()
	local over = matchView.over or matchView.paused or matchView.dressing or matchView.me.downed

	local gearTiles = hud.gearTiles

	if gearTiles then
		for k, gearTile in gearTiles do
			local v5 = self.held[k]
			local v6, v7

			if gearTile.button then
				v6, v7 = TouchTap.heldOn(gearTile.button)
			else
				v7 = false
			end

			if v6 == nil and self.swallowLift[k] then
				self.swallowLift[k] = nil
				self.swallowUntil[k] = now + 0.5
			end

			if self.touchLock[k] then
				if v6 == nil then
					self.touchLock[k] = nil
				end
			elseif v6 and v7 then
				if not (v5 or self.swallowLift[k]) then
					self:begin(k, {
						since = now - v6,
						touch = true
					})
				end
			elseif v5 and v5.touch then
				if v5.active then
					if v6 then
						self.swallowLift[k] = true
					else
						self.swallowUntil[k] = now + 0.5
					end
				end

				self:stop(k)
			end
		end
	end

	for k, v5 in self.held do
		if v5.touch or not v5.keyCode or stillDown(v5) then -- inferred equivalent call
			continue
		end

		self:stop(k)
	end

	local localPlayer = matchView.localPlayer
	local still = self.still

	if math.abs(localPlayer.x - still.x) > 6 or math.abs(localPlayer.y - still.y) > 6 then
		local x = localPlayer.x
		local y = localPlayer.y
		still.x = x
		still.y = y
		still.since = now
	end

	local v5 = now - still.since >= 1

	local v6 = next(self.held) ~= nil
	local v7 = nil

	for k, gear in class.gears do
		local v8 = Gear[gear]

		if not v8 then
			continue
		end

		local v9 = self.held[k]
		local v10

		if Shop.onGrid(v8) and (v9 or v5 and not v6) then
			v10 = self:mineUnderFeet(gear)
		end

		local v11 = nil
		local v12 = nil
		local v13 = v9 and v9.pad and Gamepad.isFocused()

		if v9 and not (over or v13) then
			local v14 = now - v9.since
			local v15 = v9.touch and 0.35 or 0.3
			local v16 = self.sessions[k] or {}

			if v16.removing then
				if v16.removeId and v10 == v16.removeId then
					v16.removeFrom = v16.removeFrom or now
				else
					v16.removeFrom = nil
				end

				if v16.removeFrom and v15 * 0.5 <= v14 then
					v12 = math.clamp((now - v16.removeFrom) / 0.8, 0, 1)
					v11 = "remove"

					if v12 >= 1 then
						matchView:sendRequest("RemoveStructure", { index = k, id = v16.removeId }, `Remove:{k}`)

						v16.removeId = nil
						v16.removeFrom = nil
						v9.active = v9.touch or nil

						if v9.touch then
							self.swallowUntil[k] = now + 0.5
						end
					end
				end
			elseif v15 <= v14 and repeats(v8) then -- inferred equivalent call
				v7 = v7 or matchView:gearStatus()
				local v17 = v7[k] or {}
				v11 = "repeat"
				v12 = math.sin(now * 6) * 0.5 + 0.5

				if self:wants(k, gear, v8, v17, now) then
					local price = v17.price or v8.price

					if price and matchView.me.diamonds < price and not matchView:mayBeFree(gear) then
						if not v16.short then
							v16.short = true

							if v16.toldReason ~= "Not enough diamonds" then
								v16.toldReason = "Not enough diamonds"
								matchView:denyShort(k)
								v9.active = v9.touch or v9.active
							end
						end
					elseif matchView:useGear(k, true, true) then
						v16.short = nil
						v9.active = true

						if v8.kind == "Mine" or v8.kind == "Trap" then
							self.mineAt[k] = { x = localPlayer.x, y = localPlayer.y }
						elseif Shop.onGrid(v8) then
							self.gridAt[k] = self:footKey()
							self.gridSent[k] = now
						end
					end
				end
			end
		elseif v10 and v5 and not over then
			v11 = "bin"
		end

		hud:setTileHold(k, v11, v12)
	end
end

return HoldSkills