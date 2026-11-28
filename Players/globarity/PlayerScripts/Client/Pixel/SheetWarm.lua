local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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

	task.delay(30, function()
		for k, v5 in v3 do
			if v5.IsLoaded then
				continue
			end

			local success2, assetFetchStatus = pcall(ContentProvider.GetAssetFetchStatus, ContentProvider, v5.Image)
			warn(`[Pixel] {k} sheet not loaded after {30}s ({not success2 and "?" or tostring(assetFetchStatus)})`)
		end
	end)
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

local v5 = {}
function SheetWarm.keep(p: string)
	if v5[p] or not parent2 then
		return
	end

	local success, result = pcall(Sprites.shared)

	if success and result then
		v5[p] = warmLabel(result, parent2, p) or false
	end
end

local v6 = nil
local v7 = {}
local count = 0

local function classJobs()
	local result = {}
	local success, result2 = pcall(Sprites.shared)

	if not (success and result2) then
		return result
	end

	local v8 = {}

	for k in Classes do
		table.insert(v8, k)
	end

	table.sort(v8, function(a, b): boolean
		return (Classes[a].order or 99) < (Classes[b].order or 99)
	end)
	local v9 = false

	for _, v10 in v8 do
		if not ClassBackgrounds.of(v10) then
			v9 = true
		end
	end

	for k in result2.data.sheets do
		local v10 = string.sub(k, 1, 7)

		if v10 == "classar" or v9 and v10 == "classbg" then
			table.insert(result, function()
				return warmLabel(result2, parent2, k)
			end)
		end
	end

	for _, v10 in v8 do
		local v11 = ClassBackgrounds.of(v10)

		if v11 then
			table.insert(result, function()
				local classWarm = Instance.new("ImageLabel")
				classWarm.Name = "ClassWarm"
				classWarm.Size = UDim2.fromOffset(2, 2)
				classWarm.BackgroundTransparency = 1
				classWarm.Image = "rbxassetid://" .. v11.image
				classWarm.ImageRectOffset = Vector2.new(math.max(0, v11.w - 1), (math.max(0, v11.h - 1)))
				classWarm.ImageRectSize = Vector2.new(1, 1)
				classWarm.Parent = parent2
				return classWarm
			end)
		end
	end

	return result
end

local function drawClassJob(): boolean -- 2 equivalent calls inferred from this helper
	local v8 = table.remove(v7, 1)

	if not (v8 and v6) then
		return false
	end

	local v9 = v8()

	if v9 then
		table.insert(v6, v9)
	end

	return true
end

function SheetWarm.warmClass(flag: boolean, callback)
	count += 1

	if flag then
		if v6 or not parent2 then
			return
		end

		v6 = {}
		v7 = classJobs()
		local v8 = count
		task.spawn(function()
			local lastTime = os.clock()

			while callback and not callback() and os.clock() - lastTime < 15 do
				task.wait(0.2)

				if count ~= v8 then
					return
				end
			end

			task.wait(3)

			while count == v8 do
				if not drawClassJob() then -- inferred equivalent call
					break
				end

				task.wait(0.25)
			end
		end)
	else
		for _, v8 in v6 or {} do
			v8:Destroy()
		end

		v6 = nil
		table.clear(v7)
	end
end

function SheetWarm.warmClassNow()
	if not v6 then
		SheetWarm.warmClass(true)
	end

	local v8 = true

	while v8 do
		v8 = drawClassJob() -- inferred equivalent call
	end
end

function SheetWarm.ready(): boolean
	for _, v8 in v3 do
		if not v8.IsLoaded then
			return false
		end
	end

	for _, v8 in v4 or {} do
		if not v8.IsLoaded then
			return false
		end
	end

	return true
end

return SheetWarm