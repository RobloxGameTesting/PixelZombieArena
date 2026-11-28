local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local Net = require(ReplicatedStorage.Shared.Net)
local Purchases = require(script.Parent.Parent.Purchases)
local CrateOpening = require(script.Parent.CrateOpening)
local Create = require(script.Parent.Create)
local EggPanel = require(script.Parent.EggPanel)
local PetArt = require(script.Parent.PetArt)
local ShopParts = require(script.Parent.ShopParts)
local Style = require(script.Parent.Style)

local color = Style.color
local vector2 = Vector2.new(1200, 600)

local PetEggs = {}
PetEggs.__index = PetEggs

local function eggKeysOf(profile)
	local result = {}
	local starEggKeys = Pets.starEggKeys

	if typeof(starEggKeys) == "function" then
		for _, v in starEggKeys(workspace:GetServerTimeNow()) do
			table.insert(result, v)
		end
	end

	local v = {}

	for k, v2 in profile.pets and profile.pets.eggs or {} do
		if not (v2 > 0 and string.sub(k, 1, 5) == "Star:" and Pets.eggOf(k)) then
			continue
		end

		if table.find(result, k) then
			continue
		end

		table.insert(v, k)
	end

	table.sort(v, function(a, b): boolean
		return (tonumber((string.sub(a, 6))) or 0) > (tonumber((string.sub(b, 6))) or 0)
	end)

	for _, v2 in v do
		table.insert(result, v2)
	end

	local moonOn = Pets.moonOn

	if typeof(moonOn) == "function" and moonOn() and Pets.eggOf("Moon") then
		table.insert(result, "Moon")
	end

	table.insert(result, "Camp")
	return result
end

function PetEggs.new(p, lobbyView)
	local object = setmetatable({}, PetEggs)
	object.lobbyView = lobbyView
	object.profile = lobbyView.profile
	object.request = Net.get("Request")
	object.time = 0
	object.waiting = false
	object.panels = {}
	object.order = {}
	object.starKeys = {}
	object.rows = {}
	object.shop = ShopParts.window(p, {
		Name = "Eggs",
		Title = "Hatch Eggs",
		Icon = "emoteLove",
		Size = vector2,
		OnClose = function()
			object:close()
		end,
		Connections = lobbyView.connections
	})

	if object.shop.window.icon then
		PetArt.paintEgg(object.shop.window.icon, "Camp", false)
	end

	local v = vector2.Y - 56
	object.scroll = Create("ScrollingFrame", {
		Name = "EggList",
		Position = UDim2.fromOffset(20, 12),
		Size = UDim2.fromOffset(vector2.X - 40 + 8 + 6, v - 24),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = color.textDim,
		VerticalScrollBarInset = Enum.ScrollBarInset.Always,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = object.shop.body
	}, { Create("UIListLayout", {
			Padding = UDim.new(0, 16),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	object.opening = CrateOpening.new(p, lobbyView.connections)
	table.insert(lobbyView.connections, Purchases.onPolicy(function()
		object:refresh()
	end))

	return object
end

function PetEggs:buildPanels()
	local order = eggKeysOf(self.profile)
	local joined = table.concat(order, ",")

	if joined == self.layout then
		return
	end

	self.layout = joined

	for k, panel in self.panels do
		if table.find(order, k) then
			continue
		end

		panel:destroy()
		self.panels[k] = nil
	end

	local starKeys = {}
	local rows = {}

	for _, v in order do
		if string.sub(v, 1, 5) == "Star:" then
			table.insert(starKeys, v)
		end
	end

	for k, v in order do
		table.insert(rows, v)
		local v2 = self.panels[v]

		if not v2 then
			v2 = EggPanel.new(self.scroll, v, {
				Width = vector2.X - 40,
				Mode = "window",
				TipParent = self.shop.window.root,
				OnOpen = function(p: number)
					self:hatchOwned(v, p)
				end,
				OnBuyCamp = function(p: number)
					self:buyCamp(p)
				end,
				OnBuyMoney = function(p: string, p2: number)
					self:buyMoney(p, p2)
				end,
				OnBuyStar = function(p: string)
					self:buyStar(p, v)
				end
			})

			self.panels[v] = v2
		end

		v2.frame.Parent = self.scroll
		v2.frame.Visible = true
		v2.frame.LayoutOrder = k + 1
	end

	self.order = order
	self.rows = rows
	self.starKeys = starKeys
end

function PetEggs:buyBlocked(): boolean
	local store = self.profile.store
	return store ~= nil and store.petEggsBlocked == true
end

function PetEggs:refresh()
	self.shop.setMoney(self.profile.money or 0)
	self:buildPanels()

	for _, panel in self.panels do
		panel:refresh(self.profile)
	end
end

function PetEggs:hatchOwned(egg: string, count: number)
	local eggs = self.profile.pets and self.profile.pets.eggs or {}

	if self.waiting or (eggs[egg] or 0) < count then
		return
	end

	self:startHatch(egg, count, true)
	self.request:FireServer("PetHatch", { egg = egg, count = count })
end

function PetEggs:startHatch(hatchKey: string, p: number, hatchOwnedEggs: boolean)
	self.waiting = true
	self.hatchKey = hatchKey
	self.hatchOwnedEggs = hatchOwnedEggs
	self:hideTips()
	self.opening:begin(PetArt.series(hatchKey), p, {
		OnAgain = function(p2: number)
			self:hatchOwned(hatchKey, p2)
		end,
		OnClosed = function()
			self.waiting = false
			self:refresh()
		end
	})

	self.opening:setCanAgain(false)
end

local v = {
	Camp = "Hatch it right away! Basic pets, from Common to Epic.",
	Moon = "Hatch it right away! Night pets with powers and skills, from Rare to Legendary."
}

function PetEggs:buyCamp(p: number)
	self:buyMoney("Camp", p)
end

function PetEggs:buyMoney(egg2: string, count: number)
	if self.waiting or self:buyBlocked() then
		return
	end

	local egg = Pets.eggOf(egg2)

	if not (egg and egg.price) then
		return
	end

	local price = egg.price * count
	local confirm = ShopParts.confirm
	local root = self.shop.window.root
	local name

	if count == 1 then
		name = egg.name
	else
		name = `{count} {egg.name}s`
	end

	confirm(root, {
		Name = name,
		Description = v[egg2] or "Hatch it right away! Basic pets, from Common to Epic.",
		Price = price,
		Money = self.profile.money or 0,
		Preview = function(parent)
			PetArt.egg(egg2, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(110, 110),
				Parent = parent
			})
		end,
		OnConfirm = function()
			if self.waiting then
				return
			end

			self:startHatch(egg2, count, false)
			self.request:FireServer("PetBuyEgg", { egg = egg2, count = count, hatch = true })
		end
	})
end

function PetEggs:buyStar(p: string, p2: string)
	if self:buyBlocked() then
		return
	end

	Purchases.prompt(p, "PetsTab", p2)
end

function PetEggs:onPetResult(data)
	if data.kind ~= "PetHatch" and data.kind ~= "PetBuyEgg" or not self.opening:isOpen() then
		return
	end

	if data.ok then
		if data.kind == "PetHatch" and typeof(data.results) == "table" then
			self.waiting = false
			local v2 = {}

			for _, result in data.results do
				table.insert(v2, {
					id = result.id,
					new = result.isNew == true,
					gift = result.gift
				})
			end

			self.opening:setResults(v2)
			self:refreshAgain()
		end
	else
		self.waiting = false
		self.opening:close()
	end
end

function PetEggs:refreshAgain()
	local hatchKey = self.hatchKey
	local eggs = self.profile.pets and self.profile.pets.eggs or {}
	local v2 = hatchKey and eggs[hatchKey] or 0
	self.opening:setCanAgain(self.hatchOwnedEggs == true and (self.opening.count or 1) <= v2)
end

function PetEggs:setProfile(profile)
	self.profile = profile

	if self.opening:isOpen() then
		if not self.waiting then
			self:refreshAgain()
		end
	elseif self.shop.isOpen() then
		self:refresh()
	end
end

function PetEggs:hideTips()
	for _, panel in self.panels do
		panel:hideTip()
	end
end

function PetEggs:offsetOf(p: string?)
	local index

	if p then
		index = table.find(self.rows, p)
	end

	if index then
		return (index - 1) * (EggPanel.HEIGHT + 16)
	end

	return 0
end

function PetEggs:open(value: string?, p: number?)
	self:hideTips()

	for _, panel in self.panels do
		panel:setRibbon(nil)
	end

	self:refresh()
	self.shop.open()
	local jumpKey = "Camp"

	if value == "Moon" and self.panels.Moon then
		jumpKey = "Moon"
	elseif value and string.sub(value, 1, 5) == "Star:" and self.panels[value] then
		jumpKey = value
	elseif value == "Star" and self.starKeys[1] then
		jumpKey = self.starKeys[1]
	end

	for k, panel in self.panels do
		panel:setFocus(k == jumpKey)
	end

	local panel = self.panels[jumpKey]

	if panel and p and p > 0 then
		panel:setRibbon(`+{p} NEW!`)
	end

	self.jumpKey = jumpKey
	self.jumpUntil = os.clock() + 0.5
	self:applyJump()
end

function PetEggs:applyJump()
	local scroll = self.scroll
	local offset = scroll.Size.Y.Offset
	local v2 = not (offset > 0) and 1 or scroll.AbsoluteSize.Y / offset
	local v3 = #self.rows * (EggPanel.HEIGHT + 16) - 16
	local v4 = math.min(self:offsetOf(self.jumpKey), (math.max(0, v3 - offset)))
	scroll.CanvasPosition = Vector2.new(0, v4 * v2)
end

function PetEggs:close()
	self.shop.close()
	self:hideTips()

	if self.opening:isOpen() then
		self.opening:close()
	end
end

function PetEggs.isOpen(p)
	return p.shop.isOpen() or p.opening:isOpen()
end

function PetEggs:update(p: number)
	self.time += p

	if self.shop.isOpen() then
		for _, panel in self.panels do
			panel:update(self.time)
		end

		if self.jumpUntil then
			self:applyJump()

			if os.clock() >= self.jumpUntil then
				self.jumpUntil = nil
			end
		end
	end

	self.opening:update(p)
end

return PetEggs