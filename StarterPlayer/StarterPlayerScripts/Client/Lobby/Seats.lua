local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Net = require(ReplicatedStorage.Shared.Net)
local Plaza = require(ReplicatedStorage.Shared.Defs.Plaza)
local Kit = require(script.Parent.Parent.UI.Kit)
local Sounds = require(script.Parent.Parent.Sounds)
local Npcs = require(script.Parent.Npcs)

local Seats = {}
Seats.__index = Seats

function Seats.new(lobbyView, actions)
	local object = setmetatable({}, Seats)
	object.lobbyView = lobbyView
	object.actions = actions
	object.request = Net.get("Request")
	object.taken = {}
	object.target = nil
	object.sentAt = -1e999
	object.standSentAt = -1e999
	local prompt, promptScale, promptLabel = Npcs.createPrompt(lobbyView.view.layers.Text, "Sit")
	prompt.Activated:Connect(function()
		object:interact()
	end)
	object.prompt = prompt
	object.promptScale = promptScale
	object.promptLabel = promptLabel

	table.insert(lobbyView.connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not gameProcessed and input.KeyCode == Enum.KeyCode.Space and object.target == "stand" then
			object:interact()
		end
	end))

	return object
end

function Seats.setTaken(p, items)
	table.clear(p.taken)

	for _, item in items do
		p.taken[item] = true
	end
end

function Seats:onSeated()
	self.sentAt = -1e999
end

function Seats:onUnseated()
	self.standSentAt = -1e999
end

function Seats:stand()
	local now = os.clock()

	if now - self.standSentAt < 1 then
		return
	end

	self.standSentAt = now
	Sounds.play("UIClick", 0.6)
	self.request:FireServer("BenchStand")
end

function Seats:interact()
	if self.actions.isBusy() then
		return
	end

	local target = self.target

	if target == "stand" then
		self:stand()
	elseif typeof(target) == "number" and os.clock() - self.sentAt > 1 then
		self.sentAt = os.clock()
		Sounds.play("UIClick")
		self.request:FireServer("BenchSit", target)
	end
end

function Seats:show(target)
	self.target = target
	local prompt = self.prompt
	prompt.Visible = target ~= nil and target ~= "stand"
	local npcs = self.lobbyView.npcs

	if target == nil then
		npcs:setFallback(nil)
		return
	end

	local v = target == "stand"
	local v2 = v and "Stand up" or "Sit"

	if not v then
		local benchSeat = Plaza.benchSeats[target]
		self.promptLabel.Text = v2
		prompt.Position = UDim2.fromScale(benchSeat.x, benchSeat.y + -16)
		self.promptScale.Scale = 0.6
		Kit.tween(self.promptScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
	end

	npcs:setFallback({
		icon = "tent",
		label = v2,
		run = function()
			self:interact()
		end
	})
end

function Seats:update(data)
	local v = nil

	if data.bench then
		v = "stand"
	elseif not (data.seated or self.actions.isBusy() or self.lobbyView.npcs.active) then
		local v2 = 60

		for k, benchSeat in Plaza.benchSeats do
			if self.taken[k] then
				continue
			end

			local v3 = data.x - benchSeat.x
			local v4 = data.y - benchSeat.y
			local v5 = math.sqrt(v3 * v3 + v4 * v4)

			if not (v5 < v2) then
				continue
			end

			v = k
			v2 = v5
		end
	end

	if v ~= self.target then
		self:show(v)
	end
end

return Seats