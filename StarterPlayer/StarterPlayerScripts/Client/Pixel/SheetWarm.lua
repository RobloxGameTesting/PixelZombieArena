local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local ClassBackgrounds = require(script.Parent.Parent.UI.ClassBackgrounds)
local Sprites = require(script.Parent.Sprites)

local v = {
	"char",
	"char2",
	"char3",
	"charfix",
	"charArms",
	"wear",
	"s2wear",
	"extra",
	"gun"
}

local v2 = {
	"krakendeck",
	"krakendeckL",
	"krakendeckR",
	"krakendeckLR",
	"krakendecklights",
	"krakenfx",
	"krakenfx2",
	"kraken",
	"krakenx",
	"krakenhead",
	"krakenhead2",
	"krakenheadx",
	"krakenheadx2"
}

local SheetWarm = {}

local v3 = {}
local v4 = nil
local parent2 = nil

local function warmLabel(result, parent, p: string)
	local sheet = result.data.sheets[p]

	if not sheet or not sheet.image or sheet.image == "" or sheet.editable then
		return nil
	end

	local size = sheet.size or { 1, 1 }
	local sheetWarm = Instance.new("ImageLabel")
	sheetWarm.Name = "SheetWarm"
	sheetWarm.Size = UDim2.fromOffset(2, 2)
	sheetWarm.BackgroundTransparency = 1
	sheetWarm.Image = sheet.image
	sheetWarm.ImageRectOffset = Vector2.new(size[1] - 1, size[2] - 1)
	sheetWarm.ImageRectSize = Vector2.new(1, 1)
	sheetWarm.Parent = parent
	return sheetWarm
end

function SheetWarm.start(parent)
	parent2 = parent
	local success, result = pcall(Sprites.shared)

	if not (success and result) then
		return
	end

	for _, v5 in v do
		v3[v5] = warmLabel(result, parent, v5)
	end

	local set = {}
	local function check(flag: boolean)
		local v5 = false

		for k, v6 in v3 do
			if v6.IsLoaded or set[k] then
				continue
			end

			local success2, assetFetchStatus = pcall(ContentProvider.GetAssetFetchStatus, ContentProvider, v6.Image)

			local v7 = success2
				and (assetFetchStatus == Enum.AssetFetchStatus.Failure or assetFetchStatus == Enum.AssetFetchStatus.TimedOut)
			local v8 = not success2

			if not v8 then
				if assetFetchStatus == Enum.AssetFetchStatus.Success then
					v8 = false
				else
					v8 = not v7
				end
			end

			if v7 or flag and v8 then
				set[k] = true
				warn(`[Pixel] {k} sheet not loaded after {flag and 60 or 30}s ({not success2 and "?" or tostring(assetFetchStatus)})`)
			elseif v8 then
				v5 = true
			end
		end

		if v5 and not flag then
			task.delay(30, check, true)
		end
	end
	task.delay(30, check, false)
end

function SheetWarm.warmRaid(flag: boolean)
	if flag == (v4 ~= nil) then
		return
	end

	if flag then
		local success, result = pcall(Sprites.shared)

		if not (success and result and parent2) then
			return
		end

		v4 = {}

		for _, v5 in v2 do
			v4[v5] = warmLabel(result, parent2, v5)
		end
	else
		for _, v5 in v4 do
			v5:Destroy()
		end

		v4 = nil
	end
end

local v5 = {
	winter = { "campwinter", "campfloor11sw", "campfloor11swe" }
}
local v6 = nil
function SheetWarm.warmTheme(p: string?)
	if p == nil then
		for _, v7 in v6 or {} do
			v7:Destroy()
		end

		v6 = nil
	else
		local v7 = v5[p]

		if v6 or not (v7 and parent2) then
			return
		end

		local success, result = pcall(Sprites.shared)

		if not (success and result) then
			return
		end

		v6 = {}

		for _, v8 in v7 do
			local v9 = warmLabel(result, parent2, v8)

			if v9 then
				table.insert(v6, v9)
			end
		end
	end
end

local v7 = {}
function SheetWarm.keep(p: string)
	if v7[p] or not parent2 then
		return
	end

	local success, result = pcall(Sprites.shared)

	if success and result then
		v7[p] = warmLabel(result, parent2, p) or false
	end
end

local v8 = nil
local v9 = {}
local count = 0
local v10 = false

local function classJobs(p: string?)
	local result = {}
	local success, result2 = pcall(Sprites.shared)

	if not (success and result2) then
		return result
	end

	local v11 = {}

	for k in Classes do
		table.insert(v11, k)
	end

	table.sort(v11, function(a, b): boolean
		return (Classes[a].order or 99) < (Classes[b].order or 99)
	end)
	local v12 = false

	for _, v13 in v11 do
		if not ClassBackgrounds.of(v13) then
			v12 = true
		end
	end

	for k in result2.data.sheets do
		local v13 = string.sub(k, 1, 7)

		if v13 == "classar" or v12 and v13 == "classbg" then
			table.insert(result, function()
				return warmLabel(result2, parent2, k)
			end)
		end
	end

	for _, v13 in v11 do
		local v14 = ClassBackgrounds.of(v13)

		if v14 and (p == nil or v13 == p) then
			table.insert(result, function()
				local classWarm = Instance.new("ImageLabel")
				classWarm.Name = "ClassWarm"
				classWarm.Size = UDim2.fromOffset(2, 2)
				classWarm.BackgroundTransparency = 1
				classWarm.Image = "rbxassetid://" .. v14.image
				classWarm.ImageRectOffset = Vector2.new(math.max(0, v14.w - 1), (math.max(0, v14.h - 1)))
				classWarm.ImageRectSize = Vector2.new(1, 1)
				classWarm.Parent = parent2
				return classWarm
			end)
		end
	end

	return result
end

local function drawClassJob(): boolean -- 2 equivalent calls inferred from this helper
	local v11 = table.remove(v9, 1)

	if not (v11 and v8) then
		return false
	end

	local v12 = v11()

	if v12 then
		table.insert(v8, v12)
	end

	return true
end

function SheetWarm.warmClass(flag: boolean, callback, value: string?)
	count += 1

	if flag then
		if v8 or not parent2 then
			return
		end

		v8 = {}
		v9 = classJobs((not RunService:IsStudio() or workspace:GetAttribute("EagerLoadOld") ~= true) and (value or "Survivor") or nil)
		local v11 = count
		task.spawn(function()
			local lastTime = os.clock()

			while callback and not callback() and os.clock() - lastTime < 15 do
				task.wait(0.2)

				if count ~= v11 then
					return
				end
			end

			task.wait(3)

			while count == v11 do
				if not drawClassJob() then -- inferred equivalent call
					break
				end

				task.wait(0.25)
			end
		end)
	else
		for _, v11 in v8 or {} do
			v11:Destroy()
		end

		v8 = nil
		v10 = false
		table.clear(v9)
	end
end

function SheetWarm.warmClassNow()
	if not v8 then
		SheetWarm.warmClass(true)
	end

	if not v10 then
		v10 = true

		for _, v11 in classJobs() do
			table.insert(v9, v11)
		end
	end

	local v11 = true

	while v11 do
		v11 = drawClassJob() -- inferred equivalent call
	end
end

function SheetWarm.ready(): boolean
	for _, v11 in v3 do
		if not v11.IsLoaded then
			return false
		end
	end

	for _, v11 in v4 or {} do
		if not v11.IsLoaded then
			return false
		end
	end

	return true
end

return SheetWarm