local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local v = { PlayerFriendedEvent = true, PlayerUnfriendedEvent = false }

local v2 = {}
local v3 = {}
local v4 = {}
local v5 = {}
local v6 = {}
local flag = false
local flag2 = false
local v7 = {}

local function changed() -- 3 equivalent calls inferred from this helper
	for _, callback in v7 do
		task.spawn(callback)
	end
end

local function run() -- 1 equivalent call inferred from this helper
	if flag then
		return
	end

	flag = true
	task.spawn(function()
		while #v5 > 0 do
			local v8 = table.remove(v5, 1)
			local success, result = pcall(function()
				return Players.LocalPlayer:IsFriendsWithAsync(v8)
			end)

			v6[v8] = nil

			if v2[v8] == nil then
				if success and typeof(result) == "boolean" then
					v2[v8] = result
					v3[v8] = nil
				else
					v3[v8] = os.clock() + 60
				end
			end

			changed() -- inferred equivalent call
			task.wait(0.15)
		end

		flag = false
	end)
end

local function watch()
	if flag2 then
		return
	end

	flag2 = true
	task.spawn(function()
		local set = {}

		for _ = 1, 5 do
			local v8 = false

			for k, v9 in v do
				if set[k] then
					continue
				end

				local success, core = pcall(StarterGui.GetCore, StarterGui, k)

				if success and typeof(core) == "Instance" and core:IsA("BindableEvent") then
					set[k] = true
					local v10 = v9
					core.Event:Connect(function(player)
						if typeof(player) == "Instance" and player:IsA("Player") then
							v2[player.UserId] = v10
							v3[player.UserId] = nil
							v4[player.UserId] = nil
						else
							table.clear(v2)
							table.clear(v3)
						end

						changed() -- inferred equivalent call
					end)
				else
					v8 = true
				end
			end

			if not v8 then
				break
			end

			task.wait(2)
		end
	end)
end

local Friends = {}

function Friends.status(p: number): string
	if not flag2 then
		flag2 = true
		task.spawn(function()
			local set = {}

			for _ = 1, 5 do
				local v8 = false

				for k, v9 in v do
					if set[k] then
						continue
					end

					local success, core = pcall(StarterGui.GetCore, StarterGui, k)

					if success and typeof(core) == "Instance" and core:IsA("BindableEvent") then
						set[k] = true
						local v10 = v9
						core.Event:Connect(function(player)
							if typeof(player) == "Instance" and player:IsA("Player") then
								v2[player.UserId] = v10
								v3[player.UserId] = nil
								v4[player.UserId] = nil
							else
								table.clear(v2)
								table.clear(v3)
							end

							changed() -- inferred equivalent call
						end)
					else
						v8 = true
					end
				end

				if not v8 then
					break
				end

				task.wait(2)
			end
		end)
	end

	local v8 = v2[p]

	if v8 then
		return "friend"
	end

	local v9 = v4[p]

	if v9 and os.clock() - v9 < 120 then
		return "sent"
	end

	if v8 == false or p <= 0 then
		return "none"
	end

	local v10 = v3[p]

	if not v6[p] and (not v10 or v10 <= os.clock()) then
		v6[p] = true
		table.insert(v5, p)
		run() -- inferred equivalent call
	end

	return if v10 then "none" else "wait"
end

function Friends.markSent(p: number)
	v4[p] = os.clock()
end

function Friends.onChanged(callback)
	local v8 = {}
	v7[v8] = callback
	return {
		Disconnect = function()
			v7[v8] = nil
		end
	}
end

return Friends