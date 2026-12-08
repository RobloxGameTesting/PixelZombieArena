local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local HolidayDeco = require(script.Parent.HolidayDeco)
local HolidayTab = require(script.Parent.HolidayTab)
local Purchases = require(script.Parent.Parent.Purchases)
local Create = require(script.Parent.Create)
local CrateOpening = require(script.Parent.CrateOpening)
local Kit = require(script.Parent.Kit)
local ShopParts = require(script.Parent.ShopParts)
local Style = require(script.Parent.Style)

local color = Style.color

local vector2 = Vector2.new(1040, 640)
local vector2_2 = Vector2.new(1040, 670)
local vector2_3 = Vector2.new(190, 40)

local HolidayShop = {}
HolidayShop.__index = HolidayShop

function HolidayShop.new(p, lobbyView)
	local object = setmetatable({}, HolidayShop)
	object.lobbyView = lobbyView
	object.compact = Kit.compact()
	object.profile = lobbyView.profile
	local window = ShopParts.window
	local holidayShop = {
		Name = "HolidayShop",
		Title = "HOLIDAY SHOP",
		Icon = not Kit.hasIcon(HolidayDeco.TOKEN_ICON) and "shopBasket" or HolidayDeco.TOKEN_ICON,
		Size = 0,
		Money = false,
		Compact = 0,
		Connections = 0,
		OnClose = 0
	}
	local size = if Kit.isTouch() then vector2_2 else vector2
	holidayShop.Size = size

	holidayShop.Compact = object.compact
	holidayShop.Connections = lobbyView.connections
	function holidayShop.OnClose()
		object:close()
	end

	object.shop = window(p, holidayShop)

	local window2 = object.shop.window

	object.chip = Kit.counter({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -68, 0, 28),
		Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y),
		Icon = "star",
		IconSize = math.floor(vector2_3.Y * 0.8),
		TextSize = Kit.isTouch() and 32 or 26,
		Color = HolidayDeco.TOKEN_COLOR,
		ZIndex = 4,
		Parent = window2.header
	})

	HolidayDeco.tokenIcon(object.chip.icon)
	Kit.label({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -(68 + vector2_3.X + 10), 0, 28),
		Size = UDim2.fromOffset(150, vector2_3.Y),
		FontFace = Style.font.heavy,
		TextSize = 18,
		Fit = 12,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "Gingerbread",
		Visible = not Kit.isTouch(),
		ZIndex = 4,
		Parent = window2.header
	})

	object.ends = Kit.label({
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(330, 28),
		Size = UDim2.fromOffset(Kit.isTouch() and 340 or 260, vector2_3.Y),
		FontFace = Style.font.heavy,
		TextSize = Kit.isTouch() and 30 or 20,
		Fit = 12,
		TextColor3 = Color3.fromRGB(255, 120, 120),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		ZIndex = 4,
		Parent = window2.header
	})

	Create("Frame", {
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 4),
		BackgroundColor3 = HolidayDeco.RED,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = window2.header
	})

	local create = Create("Frame", {
		Name = "Page",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = object.shop.body
	})

	object.opening = CrateOpening.new(p, lobbyView.connections)
	object.tab = HolidayTab.new(create, lobbyView, Kit.isTouch(), {
		tokenLabel = object.chip.label,
		endsLabel = object.ends,
		onOpenCrate = function()
			object:openCrate()
		end,
		onClimb = function(flag: boolean?)
			if lobbyView.climbTower then
				lobbyView:climbTower(flag)
			end
		end
	})

	object.tab:build(vector2.X + object.shop.body.Size.X.Offset)
	object:refresh()
	return object
end

function HolidayShop:refresh()
	local data = HolidayTab.dataOf(self.profile)
	self.chip.label.Text = withCommas(data and data.tokens or 0)
	self.tab:setProfile(self.profile)
end

function HolidayShop:setProfile(profile)
	self.profile = profile

	if self:isOpen() then
		self:refresh()
	end
end

function HolidayShop:openCrate()
	if self.waiting then
		return
	end

	local holiday = Crates.series.Holiday

	if not holiday then
		return
	end

	self.waiting = true
	self.tab.request:FireServer("HolidayCrate")
	self:beginOpening(holiday)
end

function HolidayShop:beginOpening(p)
	self.opening:begin(p, 1, {
		OnAgain = function()
			self:openCrate()
		end,
		OnClosed = function()
			self.waiting = false
			self:refresh()
		end
	})

	self.opening:setCanAgain(false)
end

function HolidayShop:onFailed(p): boolean
	if not p or p.series ~= "Holiday" or not self.waiting then
		return false
	end

	if self.waiting and self.opening:isOpen() then
		self.opening:close()
	end

	self.waiting = false
	return true
end

function HolidayShop:onResults(p): boolean
	if not p or p.series ~= "Holiday" then
		return false
	end

	local holiday = Crates.series.Holiday

	if not holiday then
		return false
	end

	if not (self.waiting or self.opening:isOpen()) then
		local crates = self.lobbyView.menus and self.lobbyView.menus.Crates

		local series = crates and crates.opening and crates.opening:isOpen() and crates.opening.series

		if series and series.id == p.series then
			return false
		end
	end

	if not self.opening:isOpen() then
		self:beginOpening(holiday)
	end

	self.waiting = false
	self.opening:setResults(p.results)
	local data = HolidayTab.dataOf(self.profile)
	self.opening:setCanAgain(self.shop.isOpen() and (data and data.tokens or 0) >= self.tab:cratePrice())
	return true
end

function HolidayShop:open()
	self.profile = self.lobbyView.profile or self.profile
	self:refresh()
	self.shop.open()

	local holiday = self.profile and self.profile.holiday

	if typeof(holiday) == "table" and holiday.shopSeen ~= true then
		self.tab.request:FireServer("HolidayShopSeen")
	end

	Purchases.log("Open", "HolidayShop")
end

function HolidayShop:update(p: number)
	if self.shop.isOpen() then
		self.tab:update(p)
	end

	self.opening:update(p)
end

function HolidayShop.close(p)
	if p.opening:isOpen() then
		p.opening:close()
	end

	p.shop.close()
end

function HolidayShop.isOpen(p)
	return p.shop.isOpen() or p.opening:isOpen()
end

return HolidayShop