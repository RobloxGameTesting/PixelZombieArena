local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Store = require(ReplicatedStorage.Shared.Defs.Store)
local Net = require(ReplicatedStorage.Shared.Net)
local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local Season = require(ReplicatedStorage.Shared.Defs.Season)

local Purchases = {}

local priceInRobuxes = {}
local flag = false
local v = {}

local v2 = true
local v3 = false
local v4 = {}

Purchases.ROBUX_ICON = "rbxasset://textures/ui/common/robux@3x.png"

function Purchases:paintRobux()
	self.ScaleType = Enum.ScaleType.Fit
	self.Image = Purchases.ROBUX_ICON
	self.ImageRectOffset = Vector2.zero
	self.ImageRectSize = Vector2.zero
	self.ResampleMode = Enum.ResamplerMode.Default
end

function Purchases.price(p: string)
	return priceInRobuxes[p] or Store.get(p).price
end

function Purchases.loadPrices()
	if flag then
		return
	end

	flag = true
	local v5 = {}

	for _, pass in Store.passes do
		table.insert(v5, pass)
	end

	for _, product in Store.products do
		if product.id then
			table.insert(v5, product)
		end
	end

	for _, v6 in v5 do
		task.spawn(function()
			local v7

			if v6.kind == "pass" then
				v7 = Enum.InfoType.GamePass
			else
				v7 = Enum.InfoType.Product
			end

			local success, productInfo = pcall(MarketplaceService.GetProductInfo, MarketplaceService, v6.id, v7)

			if success and typeof(productInfo) == "table" and typeof(productInfo.PriceInRobux) == "number" then
				priceInRobuxes[v6.key] = productInfo.PriceInRobux

				for callback in v do
					task.spawn(callback, v6.key, productInfo.PriceInRobux)
				end
			end
		end)
	end
end

function Purchases.onPrice(callback)
	v[callback] = true
	return {
		Disconnect = function()
			v[callback] = nil
		end
	}
end

function Purchases.randomItemsRestricted()
	if RunService:IsStudio() and Players.LocalPlayer:GetAttribute("DevRestricted") == true then
		return true
	end

	if not v3 then
		v3 = true
		task.spawn(function()
			for i = 1, 3 do
				local success, policyInfoForPlayerAsync = pcall(
					PolicyService.GetPolicyInfoForPlayerAsync,
					PolicyService,
					Players.LocalPlayer
				)

				if success and typeof(policyInfoForPlayerAsync) == "table" then
					v2 = policyInfoForPlayerAsync.ArePaidRandomItemsRestricted == true

					for callback in v4 do
						task.spawn(callback, v2)
					end

					break
				end

				task.wait(i * 2)
			end
		end)
	end

	return v2
end

function Purchases.onPolicy(callback)
	v4[callback] = true
	return {
		Disconnect = function()
			v4[callback] = nil
		end
	}
end

function Purchases.log(step: string, where: string, p: string?)
	Net.get("Request"):FireServer("ShopLog", { step = step, where = where, key = p })
end

function Purchases.prompt(p: string, p2: string, p3: string?)
	local v5 = Store.get(p)

	if not (v5 and v5.id) then
		return
	end

	Purchases.log("Prompt", p2, p)
	local localPlayer = Players.LocalPlayer

	if v5.season then
		Net.get("Request"):FireServer("SeasonIntent", Season.current(workspace:GetServerTimeNow()).id)
	end

	local v6 = v5.petEggs and (p3 or Pets.starEggKey(workspace:GetServerTimeNow()))

	if v6 then
		Net.get("Request"):FireServer("EggIntent", v6)
	end

	if v5.kind == "pass" then
		MarketplaceService:PromptGamePassPurchase(localPlayer, v5.id)
	else
		MarketplaceService:PromptProductPurchase(localPlayer, v5.id)
	end
end

return Purchases