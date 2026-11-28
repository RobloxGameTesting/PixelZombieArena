local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Platform = require(script.Parent.Parent.Platform)

local Pool = {}
Pool.__index = Pool

Pool.PARKED = -1000000
local udim = UDim2.fromScale(Pool.PARKED, Pool.PARKED)

local function setGuiVisible(p, visible: boolean)
	p.Visible = visible
end

local function parkGui(p)
	p.Position = udim
end

local v = {}
local v2 = {}
local count = 0
local flag = false
local v3 = {}
local v4 = {}

local isStudio = RunService:IsStudio()
local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })
local v5 = 0
local object3 = setmetatable({}, { __mode = "k" })

local function stashOf(layerCollector) -- 2 equivalent calls inferred from this helper
	local poolStash = object2[layerCollector]

	if poolStash and poolStash.Parent == layerCollector then
		return poolStash
	end

	poolStash = Instance.new("Folder")
	poolStash.Name = "PoolStash"
	poolStash.Parent = layerCollector
	object2[layerCollector] = poolStash

	return poolStash
end

local function holderOrRoot(p)
	return p.holder or p.root
end

local function rootOf(guiObject)
	if typeof(guiObject) == "Instance" then
		if guiObject:IsA("GuiObject") then
			return guiObject
		end
	elseif type(guiObject) == "table" then
		local success, result = pcall(holderOrRoot, guiObject)

		if not success then
			return nil
		end

		if typeof(result) == "Instance" and result:IsA("GuiObject") then
			return result
		end
	end

	return nil
end

local function stashIdle()
	if isStudio and Workspace:GetAttribute("PoolStashOff") == true or Platform.psSafe("poolStash") then
		return
	end

	local now = os.clock()

	for k in object do
		for k2, v6 in k.hidden do
			if v6 == true or (now - v6 < 1 or k.home[k2]) then
				continue
			end

			local v7 = rootOf(k2)
			local parent = v7 and v7.Parent
			local layerCollector = parent and v7:FindFirstAncestorWhichIsA("LayerCollector")

			if layerCollector then
				k.home[k2] = parent
				v7.Parent = stashOf(layerCollector) -- inferred equivalent call
			end

			k.hidden[k2] = true
		end
	end

	for k, v6 in object3 do
		if v6.home or now - v6.at < 1 or k.Visible then
			continue
		end

		local parent = k.Parent
		local layerCollector = parent and k:FindFirstAncestorWhichIsA("LayerCollector")

		if layerCollector then
			v6.home = parent
			k.Parent = stashOf(layerCollector) -- inferred equivalent call
		else
			object3[k] = nil
		end
	end
end

local function hidePending()
	local count2 = 0

	for i = 1, #v2 do
		local v6 = v[i]
		local v7 = v2[i]
		local v8 = v6.parked[v7]

		if not v8 then
			continue
		end

		if count - v8 >= 2 then
			v6.parked[v7] = nil
			v6.hidden[v7] = os.clock()
			v6.setVisible(v7, false)
		else
			count2 += 1
			v[count2] = v6
			v2[count2] = v7
		end
	end

	for i = #v2, count2 + 1, -1 do
		v[i] = nil
		v2[i] = nil
	end

	for k, v6 in v3 do
		if not (count - v6 >= 2) then
			continue
		end

		if k.Position == v4[k] then
			k.Visible = false
		end

		v3[k] = nil
		v4[k] = nil
	end

	local now = os.clock()

	if v5 <= now then
		v5 = now + 0.5
		stashIdle()
	end
end

local function hook() -- 3 equivalent calls inferred from this helper
	if flag then
		return
	end

	flag = true
	RunService.RenderStepped:Connect(function()
		count += 1
	end)
	RunService.Heartbeat:Connect(hidePending)
end

function Pool.park(p)
	hook() -- inferred equivalent call
	local v6 = object3[p]

	if not v6 then
		object3[p] = { at = os.clock() }
	elseif not v6.home then
		v6.at = os.clock()
	end
end

function Pool:unpark()
	local v6 = object3[self]

	if not v6 then
		return
	end

	object3[self] = nil
	local home = v6.home

	if home and home.Parent then
		pcall(function()
			self.Parent = home
		end)
	end
end

function Pool:hide(udim2: UDim2?)
	local position = udim2 or udim

	if self.Position == position then
		return
	end

	hook() -- inferred equivalent call
	self.Position = position
	v3[self] = count
	v4[self] = position
end

function Pool:show(position: UDim2?)
	v3[self] = nil
	v4[self] = nil

	if position then
		self.Position = position
	end

	if not self.Visible then
		self.Visible = true
	end
end

function Pool.new(create, callback, callback2)
	local self = setmetatable({}, Pool)
	self.create = create
	self.setVisible = callback or setGuiVisible
	self.park = callback2 or parkGui
	self.free = {}
	self.parked = {}
	self.hidden = {}
	self.home = {}
	object[self] = true
	hook() -- inferred equivalent call
	return self
end

function Pool.acquire(data)
	local v6 = table.remove(data.free)

	if not v6 then
		return data.create()
	end

	data.parked[v6] = nil
	local parent = data.home[v6]

	if parent then
		data.home[v6] = nil
		local v7 = rootOf(v6)

		if v7 and parent.Parent then
			pcall(function()
				v7.Parent = parent
			end)
		end
	end

	if data.hidden[v6] then
		data.hidden[v6] = nil
		data.setVisible(v6, true)
	end

	return v6
end

function Pool.release(data, p)
	data.park(p)
	data.parked[p] = count
	table.insert(v, data)
	table.insert(v2, p)
	table.insert(data.free, p)
end

return Pool