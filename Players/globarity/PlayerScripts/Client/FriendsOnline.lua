local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage.Shared.Net)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local Places = require(ReplicatedStorage2.Shared.Defs.Places)

local flag = false
local v = nil
local v2 = -1e999
local v3 = false
local v4 = false
local count = 0
local v5 = nil
local nowsById = {}
local v6 = {}
local v7 = {}

local function read()
	if v and os.clock() - v2 < 15 then
		return v
	end

	local success, result = pcall(function()
		return Players.LocalPlayer:GetFriendsOnlineAsync(200)
	end)

	if not success or typeof(result) ~= "table" then
		return nil
	end

	local result2 = {}

	for _, v8 in result do
		if not (typeof(v8) == "table" and typeof(v8.VisitorId) == "number" and Places.ours(v8.PlaceId)) then
			continue
		end

		if not (typeof(v8.GameId) == "string" and v8.GameId ~= "") then
			continue
		end

		local v9 = { id = v8.VisitorId, job = v8.GameId, name = 0, userName = 0 }
		local name

		if typeof(v8.DisplayName) == "string" then
			name = string.sub(v8.DisplayName, 1, 40)
		end

		v9.name = name
		local userName

		if typeof(v8.UserName) == "string" then
			userName = string.sub(v8.UserName, 1, 40)
		end

		v9.userName = userName
		table.insert(result2, v9)

		if #result2 >= 200 then
			break
		end
	end

	local now = os.clock()
	v = result2
	v2 = now
	return result2
end

local function fire(items, ...)
	for _, callback in items do
		task.spawn(callback, ...)
	end
end

local function check(p: number)
	local v8 = read()

	if not v8 or p ~= count or not v4 then
		return
	end

	local now = os.clock()
	local idSet = {}
	local v9 = {}

	for _, v10 in v8 do
		idSet[v10.id] = true

		if not v5 or v5[v10.id] or not (now - (nowsById[v10.id] or -1e999) >= 600) then
			continue
		end

		nowsById[v10.id] = now
		table.insert(v9, v10)
	end

	v5 = idSet
	fire(v7, v8)

	for _, v10 in v9 do
		fire(v6, v10)
	end
end

local function enterCamp() -- 1 equivalent call inferred from this helper
	v4 = true
	count += 1
	v5 = nil
	local v8 = count
	task.spawn(function()
		while v4 and v8 == count do
			check(v8)
			task.wait(30)
		end
	end)
end

local v8 = nil
local FriendsOnline = {}

function FriendsOnline.start(p)
	if flag then
		return
	end

	flag = true
	v8 = p
end

function FriendsOnline.onEvent(p: string, _)
	if not flag then
		return
	end

	if p == "FriendsNeeded" and not v3 then
		v3 = true
		task.spawn(function()
			local v9 = read()
			v3 = false

			if v8 then
				v8:FireServer("FriendList", v9 or { error = true })
			end
		end)
	elseif p == "LobbyEnter" then
		enterCamp() -- inferred equivalent call
	elseif p == "MatchStart" then
		v4 = false
		count += 1
	end
end

function FriendsOnline.onNew(callback)
	table.insert(v6, callback)
	return function()
		local index = table.find(v6, callback)

		if index then
			table.remove(v6, index)
		end
	end
end

function FriendsOnline.onChanged(callback)
	table.insert(v7, callback)
	return function()
		local index = table.find(v7, callback)

		if index then
			table.remove(v7, index)
		end
	end
end

function FriendsOnline.list()
	return v or {}
end

function FriendsOnline.log(p: string)
	Net.get("Request"):FireServer("GuideLog", p)
end

return FriendsOnline