local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Pause = require(ReplicatedStorage.Shared.Defs.Pause)
local AfkPing = require(script.Parent.Parent.AfkPing)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Music = require(script.Parent.Parent.Music)
local PauseScreen = require(script.Parent.Parent.UI.PauseScreen)
local PetArt = require(script.Parent.Parent.UI.PetArt)
local RainbowBody = require(script.Parent.Parent.Pixel.RainbowBody)
local SnapLerp = require(script.Parent.Parent.Util.SnapLerp)
local Sounds = require(script.Parent.Parent.Sounds)
local TopBar = require(script.Parent.Parent.UI.TopBar)

local color = Color3.fromRGB(255, 140, 120)

local SoloPause = {}
SoloPause.__index = SoloPause

function SoloPause:new(data)
	local allowed = Pause.enabled

	if allowed then
		if typeof(data) == "table" then
			allowed = data.allowed == true
		else
			allowed = false
		end
	end

	local away

	if typeof(data) == "table" and typeof(data.away) == "number" then
		away = data.away
	else
		away = Pause.away
	end

	local v = {
		view = self,
		allowed = allowed,
		away = away,
		frozen = false,
		counting = false,
		shown = false,
		readyAt = 0,
		waitShown = nil,
		askedAt = -1e999,
		beatAt = 0,
		awayAt = 0,
		inputAt = -1e999,
		screen = nil,
		lateAt = nil
	}
	local object = setmetatable(v, SoloPause)

	if typeof(data) ~= "table" or not data.active and typeof(data.count) ~= "number" then
		return object
	end

	self.paused = true
	object.waitSnapshot = true
	object.late = { count = data.count }
	object.lateAt = os.clock() + 0.4

	return object
end

function SoloPause:usable()
	local view = self.view
	return self.allowed
		and not (view.over or view.lastStand)
		and not (view.leaving or view.dressing or view.cardWindow or view.me.downed)
end

local function ask(state, p: string) -- 2 equivalent calls inferred from this helper
	local now = os.clock()

	if now - state.askedAt < Pause.requestGap then
		return
	end

	state.askedAt = now
	state.view.request:FireServer(p)
end

function SoloPause:toggle()
	if self.frozen then
		self:resume()
	elseif self:usable() then
		ask(self, "Pause") -- inferred equivalent call
	end
end

function SoloPause:resume()
	if self.frozen and not self.counting then
		ask(self, "Resume") -- inferred equivalent call
	end
end

local function screenOf(object)
	if not object.screen then
		object.screen = PauseScreen.new({
			onResume = function()
				object:resume()
			end
		})
	end

	return object.screen
end

function SoloPause:freeze()
	local view = self.view

	if self.frozen or view.over or view.gone then
		return
	end

	self.frozen = true
	self.counting = false
	self.lateAt = nil
	local frozenAt

	if (view.serverTime or 0) > 0 then
		frozenAt = view.serverTime
	end

	self.frozenAt = frozenAt
	self.frozenClock = os.clock()
	view.paused = true
	table.clear(view.queuedUses)
	view.controls:release()
	SnapLerp.hold()
	view.gunLoops:stopAll(0.2)
	Sounds.setPaused(true, 0.2)
	self.duck = Music.duckScale()
	Music.setDuck(0.35, 0.3)
	LowEnd.setPaused(true)
	RainbowBody.setPaused(true)
	PetArt.setPaused(true)
	TopBar.setPaused(view, true)
	local menuGui = view.view.menuGui
	self.menuOrder = menuGui.DisplayOrder
	menuGui.DisplayOrder = 12
	view.crosshair:update(0, false, nil)
	view.hud:setPauseCover(true)

	if view.hints then
		view.hints:setPauseCover(true)
	end

	self.beatAt = os.clock() + 1
	self.awayAt = 0
	self.inputAt = -1e999
end

function SoloPause:release()
	self.lateAt = nil
	self.late = nil
	local view = self.view

	if self.frozen then
		self.frozen = false
		self.counting = false
		Sounds.setPaused(false)
		Music.setDuck(self.duck or 1, 0.3)
		LowEnd.setPaused(false)
		RainbowBody.setPaused(false)
		PetArt.setPaused(false)
		TopBar.setPaused(view, false)
		view.view.menuGui.DisplayOrder = self.menuOrder
		view.hud:setPauseCover(false)

		if view.hints then
			view.hints:setPauseCover(false)
		end

		view.burrows:shiftClock(os.clock() - self.frozenClock)
	end

	view.paused = view.cardWindow ~= nil

	if self.screen then
		self.screen:hide()
	end
end

function SoloPause:onPause(p)
	if typeof(p) == "table" and typeof(p.away) == "number" then
		self.away = p.away
	end

	self:freeze()

	if self.frozen then
		local v = screenOf(self)
		v:setAway(self.away - math.min(AfkPing.idleFor(), self.away))
		v:show()
	end
end

function SoloPause:onCount(p)
	if not self.frozen then
		self:freeze()
	end

	if not self.frozen then
		return
	end

	self.counting = true
	local v

	if typeof(p) == "table" and typeof(p.time) == "number" then
		v = p.time
	else
		v = Pause.countdown
	end

	screenOf(self):count(v)

	if typeof(p) == "table" and p.how == "Join" then
		self.view.hud:toast("A squadmate joined! Resuming...", nil, v + 0.5)
	end
end

function SoloPause:onEnd()
	if self.frozen then
		self.readyAt = self.view.time + Pause.gap
	end

	self:release()
end

function SoloPause.onDenied(p, p2)
	local wait

	if typeof(p2) == "table" and p2.reason == "Gap" then
		wait = tonumber(p2.wait)
	end

	Sounds.play("Denied")
	p.view.hud:toast(not wait and "Can't pause right now" or `You can pause again in {wait}s`, color)
end

function SoloPause:onOff()
	self.allowed = false
end

function SoloPause:onSnapshot(frozenAt: number)
	self.waitSnapshot = nil

	if self.frozen and not self.frozenAt then
		self.frozenAt = frozenAt
	elseif self.frozen and self.frozenAt and self.frozenAt + 0.2 < frozenAt then
		self:onEnd()
	end
end

function SoloPause:update()
	local now = os.clock()

	if self.lateAt and self.lateAt <= now and (not self.waitSnapshot or self.lateAt + 3 <= now) then
		local late = self.late
		local lateAt = self.lateAt
		self:freeze()

		if self.frozen then
			if late and typeof(late.count) == "number" then
				self:onCount({
					time = math.max(0.1, late.count - (now - lateAt) - 0.4)
				})
				return
			end

			local v = screenOf(self)
			v:setAway(self.away - math.min(AfkPing.idleFor(), self.away))
			v:show()
		end
	else
		local usable = self:usable()

		if usable ~= self.shown then
			self.shown = usable
			TopBar.setButtonVisible(self.view, "pause", usable)
		end

		if usable then
			local waitShown = math.ceil(self.readyAt - self.view.time)

			if not (waitShown > 0) then
				waitShown = nil
			end

			if waitShown ~= self.waitShown then
				self.waitShown = waitShown
				TopBar.setPauseWait(self.view, waitShown)
			end
		end
	end
end

function SoloPause:frozenUpdate()
	local view = self.view
	local now = os.clock()
	view:updateCamera()
	view.crosshair:update(0, false, nil)

	if self.beatAt <= now then
		self.beatAt = now + 1
		view.localPlayer:sendStill()
	end

	if self.counting then
		view.hud:paintToast()
	elseif self.awayAt <= now and self.screen then
		self.awayAt = now + 0.25
		local idleFor = AfkPing.idleFor()
		local inputAt = now - idleFor

		if self.inputAt + 0.25 < inputAt then
			self.inputAt = inputAt
			self.screen:setAway(self.away - math.min(idleFor, self.away))
		end
	end
end

function SoloPause:destroy()
	self:release()
	TopBar.setPaused(self.view, false)

	if self.screen then
		self.screen:destroy()
		self.screen = nil
	end
end

function SoloPause.keyBlocked()
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local devPanel = playerGui and playerGui:FindFirstChild("DevPanel")
	local panel = devPanel and devPanel:FindFirstChild("Panel", true)
	return panel ~= nil and panel:IsA("GuiObject") and panel.Visible
end

return SoloPause