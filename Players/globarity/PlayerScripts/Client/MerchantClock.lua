local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Merchant = require(ReplicatedStorage.Shared.Defs.Merchant)

local MerchantClock = {}

function MerchantClock.now()
	return workspace:GetServerTimeNow()
end

function MerchantClock.dev(): (boolean, boolean)
	local merchantDev = Players.LocalPlayer:GetAttribute("MerchantDev")
	return merchantDev == "here" or merchantDev == "box", merchantDev == "box"
end

function MerchantClock.on()
	return Merchant.on() or MerchantClock.dev()
end

function MerchantClock.visit()
	local dev = MerchantClock.dev()
	return Merchant.visit(MerchantClock.now(), dev)
end

function MerchantClock.state()
	if not MerchantClock.on() then
		return nil, 0
	end

	local now = MerchantClock.now()
	local _, v, v2, v3 = MerchantClock.visit()

	if v then
		return "here", (math.max(0, v2 - now))
	end

	return nil, v3 - now
end

function MerchantClock.stock(data)
	local v, v2 = MerchantClock.visit()

	if not v2 then
		return {}
	end

	local _, box = MerchantClock.dev()
	local store = data and data.store
	local v3 = Merchant.stock(Players.LocalPlayer.UserId, v, MerchantClock.now(), {
		box = box,
		costumes = data and data.costumes,
		merchant = data and data.merchant,
		blocked = typeof(store) == "table" and store.petEggsBlocked == true
	})
	local merchantPreview

	if RunService:IsStudio() then
		merchantPreview = workspace:GetAttribute("MerchantPreview")
	end

	if merchantPreview ~= "box" and merchantPreview ~= "nobox" then
		return v3
	end

	local result = {
		{
			id = "hat_travelerhat",
			kind = "costume",
			name = "Traveler's Hat",
			price = 30000,
			max = 1,
			pieces = { "hat_travelerhat" }
		},
		{
			id = "dress_maid",
			kind = "costume",
			name = "Maid Dress",
			price = 80000,
			max = 1,
			pieces = { "dress_maid" }
		},
		Merchant.byId.revive,
		{
			id = "egg:Camp",
			kind = "egg",
			egg = "Camp",
			name = "Camp Egg",
			price = 5000,
			was = 6000,
			max = 3,
			random = true
		}
	}

	if merchantPreview == "box" then
		for _, v4 in v3 do
			if v4.box then
				table.insert(result, v4)
			end
		end
	end

	return result
end

function MerchantClock.bought(p, p2: string)
	local merchant = p and p.merchant

	if typeof(merchant) ~= "table" or typeof(merchant.got) ~= "table" then
		return 0
	end

	local v = MerchantClock.visit()

	if merchant.n ~= v then
		return 0
	end

	local v2 = merchant.got[p2]
	return if typeof(v2) == "number" then v2 else 0
end

function MerchantClock.boxAllowed(p): boolean
	local store = p and p.store
	return typeof(store) ~= "table" or store.petEggsBlocked ~= true
end

MerchantClock.timeText = Merchant.timeText

return MerchantClock