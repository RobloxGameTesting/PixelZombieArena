local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Store = require(ReplicatedStorage.Shared.Defs.Store)
local AfkPing = require(script.Parent.Parent.AfkPing)

local StarterDeal = {}

local v = nil
local v2 = 0
local total = 0
local v3 = 0
local v4 = false
local v5 = false
local v6 = nil

function StarterDeal.setProfile(p)
	local store = p and p.store
	local starterDeal = store and store.starterDeal

	if starterDeal ~= nil and starterDeal == v6 and not v5 then
		return
	end

	v6 = starterDeal
	local v7 = v5

	if not v7 then
		if typeof(starterDeal) == "table" then
			v7 = starterDeal.bought == true
		else
			v7 = false
		end
	end

	v4 = v7
	local left

	if typeof(starterDeal) == "table" and not v4 then
		left = tonumber(starterDeal.left)
	end

	if not (left and left > 0) then
		left = nil
	end

	v = left
	v2 = os.clock()
	total = 0
	v3 = v2
end

local id = Store.products and Store.products.StarterDeal and Store.products.StarterDeal.id
MarketplaceService.PromptProductPurchaseFinished:Connect(function(p: number, p2: number, flag: boolean)
	if flag and p2 == id and p == Players.LocalPlayer.UserId then
		v5 = true
		v4 = true
		v = nil
	end
end)

function StarterDeal.bought()
	return v4
end

function StarterDeal.left()
	if not v then
		return 0
	end

	local now = os.clock()

	if AfkPing.idleFor() < 120 then
		total += now - v3
	end

	v3 = now
	return (math.max(0, v - total))
end

function StarterDeal.active(): boolean
	return StarterDeal.left() > 0
end

function StarterDeal.text()
	local v7 = math.min(math.ceil((StarterDeal.left())), 3599)
	local v8 = v7 // 3600
	local v9 = v7 % 3600 // 60
	local v10 = v7 % 60

	if v8 >= 1 then
		return string.format("%d:%02d:%02d", v8, v9, v10)
	end

	return string.format("%d:%02d", v9, v10)
end

return StarterDeal