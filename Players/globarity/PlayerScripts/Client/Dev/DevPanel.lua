local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")

local Admins = require(ReplicatedStorage.Shared.Admins)
local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Missions = require(ReplicatedStorage.Shared.Defs.Missions)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Towers = require(ReplicatedStorage.Shared.Defs.Towers)
local CampEvent = require(ReplicatedStorage.Shared.Defs.CampEvent)
local Mastery = require(ReplicatedStorage.Shared.Defs.Mastery)
local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local Ultimates = require(ReplicatedStorage.Shared.Defs.Ultimates)
local FirstWeek = require(ReplicatedStorage.Shared.Defs.FirstWeek)
local Net = require(ReplicatedStorage.Shared.Net)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local TopBar = require(script.Parent.Parent.UI.TopBar)
local Style = require(script.Parent.Parent.UI.Style)

local color = Style.color
local font = Style.font

local f2 = Enum.KeyCode.F2

local v = {
	{ text = "God mode", command = "God", key = Enum.KeyCode.G },
	{ text = "+1,000 diamonds", command = "Diamonds", key = Enum.KeyCode.J },
	{ text = "Max gun tier", command = "MaxGun", key = Enum.KeyCode.X },
	{ text = "Full heal / revive", command = "Heal", key = Enum.KeyCode.B },
	{ text = "Spawn 40 zombies", command = "Crowd", key = Enum.KeyCode.K },
	{ text = "Next wave now", command = "NextWave", key = Enum.KeyCode.N },
	{ text = "Skip 5 waves", command = "Wave+5", key = Enum.KeyCode.M },
	{ text = "Kill all zombies", command = "KillAll", key = Enum.KeyCode.L },
	{ text = "Go down", command = "Down", key = Enum.KeyCode.H },
	{ text = "Build 100 gear (perf test)", command = "Fortress", key = Enum.KeyCode.U },
	{ text = "Supply drop now", command = "Drop", key = Enum.KeyCode.P },
	{ text = "Drop spore pod (new mob)", command = "Pod" },
	{ text = "Spawn 5 splitters (new mob)", command = "Mob:Splitter:5" },
	{ text = "Podium preview (fake 4 results)", command = "PodiumPreview" },
	{ text = "Wipe preview (fake squad of 4)", command = "WipePreview" }
}

local v2 = {
	{ text = "God mode", command = "God", key = Enum.KeyCode.G },
	{ text = "Full heal / revive", command = "Heal", key = Enum.KeyCode.B },
	{ text = "Go down", command = "Down", key = Enum.KeyCode.H },
	{ text = "+1,000 diamonds", command = "Diamonds", key = Enum.KeyCode.J },
	{ text = "Next phase", command = "NextWave", key = Enum.KeyCode.N },
	{ text = "Next head band (70 / 40 / 20%)", command = "RaidBand" },
	{ text = "Kill a tentacle", command = "RaidKill" },
	{ text = "Kill the head", command = "RaidKillHead" }
}

local commandSet = {}

for _, v3 in v2 do
	commandSet[v3.command] = true
end

local commands = {}
local v3 = {
	{ text = "No passes (this session)", command = "NoPasses" },
	{ text = "Buy 5 Revive Tickets", command = "Buy:Revive5" },
	{ text = "Buy Money Stack", command = "Buy:MoneyStack" },
	{ text = "Buy Diamond Boost", command = "Buy:DiamondCrate" },
	{ text = "Buy 10 Necro Crates", command = "Buy:NecroCrate10" },
	{ text = "Buy Season Premium", command = "Buy:SeasonPremium" },
	{ text = "Buy 10 Season Tiers", command = "Buy:SeasonTier10" }
}

local v4 = {
	{ text = "Season XP +5 tiers", command = "SeasonXP" },
	{ text = "Season premium on/off", command = "SeasonPremium" },
	{ text = "Reset season pass & costumes", command = "SeasonReset" },
	{ text = "Egg patch again (old save)", command = "SeasonEggPatch" }
}

for _, v5 in v do
	if v5.key then
		commands[v5.key] = v5.command
	end
end

local v5 = {}

for k, class in Classes do
	if class.comingSoon or not Missions.on(class) then
		continue
	end

	table.insert(v5, k)
end

table.sort(v5, function(a, b): boolean
	return Classes[a].order < Classes[b].order
end)

local request = nil
local v6 = nil
local v7 = false
local v8 = false
local v9 = nil
local parent = nil
local parent2 = nil
local v10 = nil
local v11 = nil
local v12 = nil
local v13 = nil

local function fitList()
	local uiScale = v12:FindFirstChildOfClass("UIScale")
	local v14 = not uiScale and 1 or uiScale.Scale
	local v15 = v13.AbsoluteContentSize.Y / v14 + 4
	local v16 = math.max(160, v9.AbsoluteSize.Y / v14 - 170)
	parent2.Size = UDim2.new(1, 0, 0, (math.min(v15, v16)))
	parent2.CanvasSize = UDim2.fromOffset(0, v15)
end
local v14 = false

local function send(p: string) -- 12 equivalent calls inferred from this helper
	request:FireServer("Dev", p)
	print(`[DevPanel] {p}`)
end

local function setNote(text: string, color2: Color3?) -- 24 equivalent calls inferred from this helper
	v10.Text = text
	v10.TextColor3 = color2 or color.textDim
end

local v15 = {
	"Survivor",
	"Marksman",
	"Engineer",
	"Medic",
	"Demolitionist",
	"Cryo",
	"Chemist",
	"Brawler",
	"Sentinel",
	"Titan",
	"Necromancer",
	"Ninja",
	"Tidecaller",
	"Mechanist",
	"Frostbreaker"
}

local v16 = 0

local function sectionTitle(text: string, layoutOrder: number)
	Kit.label({
		LayoutOrder = layoutOrder,
		Size = UDim2.new(1, 0, 0, 24),
		FontFace = font.heavy,
		Text = text,
		TextSize = 16,
		TextColor3 = color.selected,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent2
	})
end

local function seasonRulesText(flag: boolean) -- 4 equivalent calls inferred from this helper
	return `Season 3 rules: {flag and "ON" or "OFF"}`
end

local function addButton(layoutOrder: number, text: string, kind: string, fn)
	return Kit.button({
		LayoutOrder = layoutOrder,
		Size = UDim2.new(1, 0, 0, 40),
		Kind = kind,
		Text = text,
		TextSize = 16,
		OnClick = fn,
		Parent = parent2
	})
end

local function rebuild()
	for _, guiObject in parent2:GetChildren() do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	local count = 0
	local function nextOrder() -- 66 equivalent calls inferred from this helper
		count += 1
		return count
	end

	if v6 == "Match" then
		local function cheatButton(data)
			local v17

			if data.key then
				v17 = `{data.text}  [{data.key.Name}]`
			else
				v17 = data.text
			end

			addButton(nextOrder(), v17, "secondary", function() -- inferred equivalent call
				send(data.command) -- inferred equivalent call
				v14 = true
				setNote("Cheats used: only your run is affected. Squadmates still count.", color.alert) -- inferred equivalent call
			end)
		end

		if v7 then
			sectionTitle("RAID", nextOrder()) -- inferred equivalent call

			for _, v17 in v2 do
				cheatButton(v17)
			end

			local v17 = nil
			v17 = addButton(nextOrder(), `Head DPS: {v8 and "ON" or "OFF"}`, "secondary", function() -- inferred equivalent call
				request:FireServer("Dev", "RaidDps:1")
				print("[DevPanel] RaidDps:1")

				v8 = not v8
				v14 = true
				v17.setText(`Head DPS: {v8 and "ON" or "OFF"}`)
				setNote("Cheats used: only your run is affected. Squadmates still count.", color.alert) -- inferred equivalent call
			end)
		end

		if Ultimates.on() and not v7 then
			sectionTitle("ULTIMATES", nextOrder()) -- inferred equivalent call
			addButton(nextOrder(), "Fill ultimate (then press T)", "accent", function() -- inferred equivalent call
				request:FireServer("Dev", "Ult")
				print("[DevPanel] Ult")

				v14 = true
				setNote("Ultimate ready: press T or the round button.", color.info) -- inferred equivalent call
			end)
			local function ultLabel() -- 2 equivalent calls inferred from this helper
				local v17 = v15[v16 % #v15 + 1]
				local v18 = Ultimates.of(v17)

				if v18 then
					v17 = v18.name
				end

				return `Next ultimate: {v17} ({v16 % #v15 + 1}/{#v15})`
			end

			local v17 = nil
			v17 = addButton(nextOrder(), ultLabel(), "secondary", function() -- inferred equivalent call
				v16 = v16 % #v15 + 1
				local v18 = v15[v16]
				send(`UltTest:{v18}`) -- inferred equivalent call
				v14 = true
				local v19 = Ultimates.of(v18)

				if v19 then
					v18 = v19.name
				end

				setNote(`{v18} ready ({v16}/{#v15}): press T.`, color.info) -- inferred equivalent call
				v17.setText(ultLabel()) -- inferred equivalent call
			end)
			addButton(nextOrder(), "Whole squad: legendaries at once", "secondary", function() -- inferred equivalent call
				request:FireServer("Dev", "UltAll")
				print("[DevPanel] UltAll")

				v14 = true
				setNote("Cheats used: only your run is affected. Squadmates still count.", color.alert) -- inferred equivalent call
			end)

			addButton(nextOrder(), "Lock my ultimate", "secondary", function() -- inferred equivalent call
				request:FireServer("Dev", "UltLock:Me")
				print("[DevPanel] UltLock:Me")

				v14 = true
				setNote("Ultimate locked for this match. Fill ultimate opens it again.", color.info) -- inferred equivalent call
			end)
		end

		if not v7 then
			sectionTitle("PLAYTEST", nextOrder()) -- inferred equivalent call

			for _, v17 in { 100, 200, 300 } do
				addButton(nextOrder(), `Go to wave {v17}`, "secondary", function() -- inferred equivalent call
					send(`GoWave:{v17}`) -- inferred equivalent call
					v14 = true
					setNote("Cheats used: only your run is affected. Squadmates still count.", color.alert) -- inferred equivalent call
				end)
			end

			addButton(nextOrder(), "Spawn a Burrower (targets you)", "secondary", function() -- inferred equivalent call
				request:FireServer("Dev", "Mob:Burrower")
				print("[DevPanel] Mob:Burrower")

				v14 = true
				setNote("Cheats used: only your run is affected. Squadmates still count.", color.alert) -- inferred equivalent call
			end)

			if RunService:IsStudio() then
				local v17 = nil
				v17 = addButton(
					nextOrder(), -- inferred equivalent call
					seasonRulesText(workspace:GetAttribute("SeasonRulesOn") == true), -- inferred equivalent call
					"accent",
					function()
						local v18 = workspace:GetAttribute("SeasonRulesOn") ~= true
						request:FireServer("Dev", "SeasonRules")
						print("[DevPanel] SeasonRules")

						v17.setText(seasonRulesText(v18)) -- inferred equivalent call

						setNote( -- inferred equivalent call
							"Season 3 rules (W200+ x2, mech jump wait, Burrower): this match and the next ones.",
							color.info
						)
					end
				)
			end
		end

		sectionTitle("MATCH", nextOrder()) -- inferred equivalent call

		for _, v17 in v do
			if not (v7 and commandSet[v17.command]) then
				cheatButton(v17)
			end
		end

		if not v14 then
			if Admins.isFresh(Players.LocalPlayer) then
				setNote("Fresh start: brand-new player each join. Real save untouched.", color.alert) -- inferred equivalent call
			else
				setNote("Matches are saved. Dev accounts never show on the leaderboard.") -- inferred equivalent call
			end
		end
	elseif v6 == "Lobby" then
		if Admins.isFresh(Players.LocalPlayer) then
			setNote("Fresh start: brand-new player each join. Real save untouched.", color.alert) -- inferred equivalent call
		end

		sectionTitle("LOBBY", nextOrder()) -- inferred equivalent call
		addButton(nextOrder(), "+10,000 money", "accent", function() -- inferred equivalent call
			request:FireServer("Dev", "Money")
			print("[DevPanel] Money")

			setNote("Added 10,000 money (saved).", color.info) -- inferred equivalent call
		end)

		addButton(nextOrder(), "Unlock everything", "accent", function() -- inferred equivalent call
			request:FireServer("Dev", "UnlockAll")
			print("[DevPanel] UnlockAll")

			setNote("Unlocking every gun, class and outfit. Wipe my data resets it.", color.info) -- inferred equivalent call
		end)
		addButton(nextOrder(), "Deploy solo now", "primary", function() -- inferred equivalent call
			request:FireServer("QuickStart")
		end)

		addButton(nextOrder(), "Deploy solo: Cargo Ship", "secondary", function() -- inferred equivalent call
			request:FireServer("QuickStart", "CargoShip")
		end)

		addButton(nextOrder(), "Deploy solo: Subway", "secondary", function() -- inferred equivalent call
			request:FireServer("QuickStart", "Subway")
		end)

		addButton(nextOrder(), "Deploy solo: Hard", "danger", function() -- inferred equivalent call
			request:FireServer("QuickStart", { difficulty = "Hard" })
		end)

		if Towers.on() then
			addButton(nextOrder(), "Climb the Gift Tower", "primary", function() -- inferred equivalent call
				request:FireServer("TowerEnter")
			end)
			addButton(nextOrder(), "Jump tower (prototype)", "secondary", function() -- inferred equivalent call
				Players.LocalPlayer:SetAttribute("DevTower", "Playground")
			end)
		end

		if CampEvent.state(workspace:GetServerTimeNow()) == "live" then
			addButton(nextOrder(), "+1,000 Gingerbread", "secondary", function() -- inferred equivalent call
				request:FireServer("Dev", "Ginger:1000")
				print("[DevPanel] Ginger:1000")
			end)
		end

		addButton(nextOrder(), "Preview Top Survivors", "secondary", function() -- inferred equivalent call
			request:FireServer("Dev", "HallPreview")
			print("[DevPanel] HallPreview")
		end)

		if RunService:IsStudio() then
			addButton(nextOrder(), "Preview season rewards", "secondary", function() -- inferred equivalent call
				request:FireServer("Dev", "MedalPreview")
				print("[DevPanel] MedalPreview")
			end)
		end

		if RunService:IsStudio() or FirstWeek.on() then
			sectionTitle("PLAYTEST", nextOrder()) -- inferred equivalent call
		end

		if RunService:IsStudio() then
			local v17 = nil
			v17 = addButton(
				nextOrder(), -- inferred equivalent call
				seasonRulesText(workspace:GetAttribute("SeasonRulesOn") == true), -- inferred equivalent call
				"accent",
				function()
					local v18 = workspace:GetAttribute("SeasonRulesOn") ~= true
					request:FireServer("Dev", "SeasonRules")
					print("[DevPanel] SeasonRules")

					v17.setText(seasonRulesText(v18)) -- inferred equivalent call
					setNote("Season 3 rules (W200+ x2, mech jump wait, Burrower): matches you start now.", color.info) -- inferred equivalent call
				end
			)
		end

		if FirstWeek.on() then
			for _, v17 in {
				{ "7-Day: start as a new account (Day 1)", "FirstWeek:New" },
				{ "7-Day: next day", "FirstWeek:Next" },
				{ "7-Day: open as an old account", "FirstWeek:Old:3:40:25:1" },
				{ "7-Day: fill today's goals", "FirstWeek:Fill" }
			} do
				addButton(nextOrder(), v17[1], "secondary", function() -- inferred equivalent call
					send(v17[2]) -- inferred equivalent call
					setNote("7-Day test: this session is not saved.", color.info) -- inferred equivalent call
				end)
			end
		end

		if Raid.on() then
			sectionTitle("RAID", nextOrder()) -- inferred equivalent call

			addButton(nextOrder(), "Raid solo: Kraken", "danger", function() -- inferred equivalent call
				request:FireServer("RaidStart")
			end)

			if Raid.overseerOn() then
				addButton(nextOrder(), "Raid solo: Overseer", "danger", function() -- inferred equivalent call
					request:FireServer("RaidStart", "Overseer")
				end)
			end

			addButton(nextOrder(), "Raid loot (not saved)", "secondary", function() -- inferred equivalent call
				request:FireServer("Dev", "RaidLoot")
				print("[DevPanel] RaidLoot")
			end)

			addButton(nextOrder(), "Preview raid board", "secondary", function() -- inferred equivalent call
				request:FireServer("Dev", "RaidBoardPreview")
				print("[DevPanel] RaidBoardPreview")
			end)

			local function lockText() -- 2 equivalent calls inferred from this helper
				return `Raid lock preview: {workspace:GetAttribute("RaidLockPreview") == true and "ON" or "OFF"}`
			end

			local v17 = nil
			v17 = addButton(nextOrder(), lockText(), "secondary", function() -- inferred equivalent call
				workspace:SetAttribute("RaidLockPreview", workspace:GetAttribute("RaidLockPreview") ~= true or nil)

				v17.setText(lockText()) -- inferred equivalent call
				setNote("Lock preview: this screen only. Press Play to see it.", color.info) -- inferred equivalent call
			end)
		end

		local v17 = {}

		for _, item in Crates.list do
			if Crates.devOpen(item, workspace:GetServerTimeNow()) then
				table.insert(v17, item)
			end
		end

		if #v17 > 0 then
			sectionTitle("CRATES (saved)", nextOrder()) -- inferred equivalent call

			for _, v18 in v17 do
				for _, v19 in { 10, 100 } do
					local v20 = v19
					addButton(nextOrder(), `+{v19} {v18.short or v18.id} Crates`, "secondary", function() -- inferred equivalent call
						send(`Crate:{v18.id}:{v20}`) -- inferred equivalent call
					end)
				end
			end

			if RunService:IsStudio() then
				addButton(nextOrder(), "Odds check (10,000 pulls)", "secondary", function() -- inferred equivalent call
					request:FireServer("Dev", "CrateOdds")
					print("[DevPanel] CrateOdds")

					setNote("Odds check: see the Output window.", color.info) -- inferred equivalent call
				end)
			end
		end

		sectionTitle("TRY A CLASS (next match)", nextOrder()) -- inferred equivalent call

		for _, v18 in v5 do
			local class = Classes[v18]

			if class.crate and class.opensAt and workspace:GetServerTimeNow() < class.opensAt then
				addButton(nextOrder(), `Preview {class.name} (select + tree)`, "primary", function() -- inferred equivalent call
					send(`PreviewClass:{v18}`) -- inferred equivalent call
					setNote(`{class.name} selected. Open Classes for its mastery tree (not saved).`, color.info) -- inferred equivalent call
				end)
			end
		end

		for _, v18 in v5 do
			addButton(nextOrder(), Classes[v18].name, "secondary", function() -- inferred equivalent call
				send(`Class:{v18}`) -- inferred equivalent call
				setNote(`Next matches use {Classes[v18].name} (not saved).`, color.info) -- inferred equivalent call
			end)
		end

		sectionTitle("ONBOARDING", nextOrder()) -- inferred equivalent call
		addButton(nextOrder(), "Reset onboarding (not saved)", "secondary", function() -- inferred equivalent call
			request:FireServer("Dev", "OnboardingReset")
			print("[DevPanel] OnboardingReset")
		end)

		addButton(nextOrder(), "Start first-join match", "primary", function() -- inferred equivalent call
			request:FireServer("Dev", "BootCamp")
			print("[DevPanel] BootCamp")
		end)
		addButton(nextOrder(), "Mark onboarding done", "secondary", function() -- inferred equivalent call
			request:FireServer("Dev", "OnboardingDone")
			print("[DevPanel] OnboardingDone")
		end)

		addButton(nextOrder(), "Mark news unread", "secondary", function() -- inferred equivalent call
			request:FireServer("Dev", "NewsUnread")
			print("[DevPanel] NewsUnread")
		end)

		if Mastery.isEnabled() then
			sectionTitle("MASTERY (not saved)", nextOrder()) -- inferred equivalent call

			for _, v18 in {
				{ "Mastery +1 level", "Level+1" },
				{ "Mastery +10 levels", "Level+10" },
				{ "Mastery Max (50)", "Max" },
				{ "Max all classes", "MaxAll" },
				{ "Reset mastery", "Reset" },
				{ "Reveal all", "Reveal" }
			} do
				addButton(nextOrder(), v18[1], "secondary", function() -- inferred equivalent call
					send(`Mastery:{v18[2]}`) -- inferred equivalent call
				end)
			end

			local function keystoneText() -- 2 equivalent calls inferred from this helper
				return `Allow all keystones: {Players.LocalPlayer:GetAttribute(Mastery.devAttribute) == true and "ON" or "OFF"}`
			end

			local v18 = addButton(nextOrder(), keystoneText(), "secondary", function() -- inferred equivalent call
				request:FireServer("Dev", "Mastery:AllKeystones")
				print("[DevPanel] Mastery:AllKeystones")
			end)
			local connection = Players.LocalPlayer:GetAttributeChangedSignal(Mastery.devAttribute):Connect(function()
				v18.setText(keystoneText()) -- inferred equivalent call
			end)
			v18.root.Destroying:Connect(function()
				connection:Disconnect()
			end)
		end

		if Pets.on() then
			sectionTitle("PETS", nextOrder()) -- inferred equivalent call

			for _, v18 in {
				{ "3 of every pet", "Pet:All" },
				{ "9 of every pet", "Pet:All:9" },
				{ "+1 Gold Baby Dragon", "Pet:BabyDragon:Gold" },
				{ "+1 Rainbow Baby Dragon", "Pet:BabyDragon:Rainbow" },
				{ "+5 Camp Eggs", "PetEgg:Camp:5" },
				{ "Take Night Owl", "Pet:NightOwl:Equip" },
				{ "Take Moon Wolf", "Pet:MoonWolf:Equip" },
				{ "Take Moon Bat", "Pet:MoonBat:Equip" },
				{ "Take Comet Turtle", "Pet:CometTurtle:Equip" },
				{ "Take Star Hedgehog", "Pet:StarHedgehog:Equip" },
				{ "+1 Play Gifts egg", "PetEgg:Gift" },
				{ "Reset pets", "PetReset" }
			} do
				addButton(nextOrder(), v18[1], "secondary", function() -- inferred equivalent call
					send(v18[2]) -- inferred equivalent call
				end)
			end
		end

		sectionTitle("ACHIEVEMENTS (not saved)", nextOrder()) -- inferred equivalent call
		addButton(nextOrder(), "Brand-new account", "secondary", function() -- inferred equivalent call
			request:FireServer("Dev", "AchFresh")
			print("[DevPanel] AchFresh")
		end)
		addButton(nextOrder(), "Rebuild as old save", "secondary", function() -- inferred equivalent call
			request:FireServer("Dev", "AchOldSave")
			print("[DevPanel] AchOldSave")
		end)
		addButton(nextOrder(), "+5 stars", "secondary", function() -- inferred equivalent call
			request:FireServer("Dev", "AchStars")
			print("[DevPanel] AchStars")
		end)

		addButton(nextOrder(), "Complete next GOAL", "secondary", function() -- inferred equivalent call
			request:FireServer("Dev", "AchGoal")
			print("[DevPanel] AchGoal")
		end)

		sectionTitle("QUESTS (not saved)", nextOrder()) -- inferred equivalent call
		addButton(nextOrder(), "Finish all quests", "secondary", function() -- inferred equivalent call
			request:FireServer("Dev", "QuestFinish")
			print("[DevPanel] QuestFinish")
		end)
		addButton(nextOrder(), "+25 quest stars", "secondary", function() -- inferred equivalent call
			request:FireServer("Dev", "QuestStars")
			print("[DevPanel] QuestStars")
		end)

		if RunService:IsStudio() then
			sectionTitle("STORE TEST (Studio, not saved)", nextOrder()) -- inferred equivalent call

			for _, v18 in v3 do
				addButton(nextOrder(), v18.text, "secondary", function() -- inferred equivalent call
					send(v18.command) -- inferred equivalent call
				end)
			end
		end

		sectionTitle("SEASON PASS (not saved)", nextOrder()) -- inferred equivalent call

		for _, v18 in v4 do
			addButton(nextOrder(), v18.text, "secondary", function() -- inferred equivalent call
				send(v18.command) -- inferred equivalent call
			end)
		end

		sectionTitle("PLAY GIFTS (not saved)", nextOrder()) -- inferred equivalent call
		addButton(nextOrder(), "Play Gifts +5 min", "secondary", function() -- inferred equivalent call
			request:FireServer("Dev", "PlayGifts+5")
			print("[DevPanel] PlayGifts+5")
		end)

		sectionTitle("MY DATA", nextOrder()) -- inferred equivalent call
		local v18 = nil
		local v19 = nil
		v19 = addButton(nextOrder(), "Wipe my data", "danger", function() -- inferred equivalent call
			local now = os.clock()

			if v18 and now - v18 < 4 then
				v18 = nil
				request:FireServer("Dev", "WipeData")
				print("[DevPanel] WipeData")

				v19.setText("Wiping...")
				setNote("Wiping your save. You'll be kicked; rejoin to start fresh.", color.alert) -- inferred equivalent call
			else
				v18 = now
				v19.setText("Press again to wipe")
				setNote("Deletes your save and leaderboard entry for good. Press again to confirm.", color.alert) -- inferred equivalent call
				task.delay(4, function()
					if v18 == now then
						v18 = nil
						v19.setText("Wipe my data")
					end
				end)
			end
		end)
	else
		setNote("Loading...") -- inferred equivalent call
	end
end

local v17 = -1e999
local function refreshMemory()
	local now = os.clock()

	if now - v17 < 1 then
		return
	end

	v17 = now
	local count = 0

	for _, sound in SoundService:GetDescendants() do
		if sound:IsA("Sound") then
			count += 1
		end
	end

	local success, result = pcall(function()
		return string.format(
			"Memory %d MB · sounds %d MB (%d) · textures %d MB",
			Stats:GetTotalMemoryUsageMb(),
			Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.Sounds),
			count,
			Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture)
		)
	end)

	v11.Text = not success and "Memory: unavailable" or result
end

local function setOpen(visible: boolean) -- 2 equivalent calls inferred from this helper
	parent.Visible = visible

	if visible then
		rebuild()
		v17 = -1e999
		refreshMemory()
	end
end

local DevPanel = {}

function DevPanel.setMode(p: string?, p2)
	if p ~= v6 then
		v14 = false
	end

	v6 = p
	local v18

	if p == "Match" and p2 ~= nil then
		v18 = p2.raid == true
	else
		v18 = false
	end

	if v18 ~= v7 or p ~= "Match" then
		v8 = false
	end

	v7 = v18

	if parent and parent.Visible then
		rebuild()
	end
end

function DevPanel.start()
	if not Admins.canCheat(Players.LocalPlayer) or v9 then
		return
	end

	request = Net.get("Request")
	v9 = Create("ScreenGui", {
		Name = "DevPanel",
		IgnoreGuiInset = false,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 60,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	})

	local screenRoot = Kit.screenRoot(v9, {}, "DevRoot")

	TopBar.addDevButton(function()
		setOpen(not parent.Visible) -- inferred equivalent call
	end)

	parent = Kit.panel({
		Name = "Panel",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 12),
		Size = UDim2.fromOffset(286, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Active = true,
		Visible = false,
		Parent = screenRoot
	})

	Create("UIPadding", {
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
		Parent = parent
	})

	Create("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = parent
	})
	Kit.label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 26),
		FontFace = font.display,
		Text = "DEV PANEL  ·  F2",
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent
	})

	v11 = Kit.label({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 18),
		FontFace = font.medium,
		Text = "",
		TextSize = 14,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Fit = 10,
		Parent = parent
	})

	RunService.Heartbeat:Connect(function()
		if parent.Visible then
			refreshMemory()
		end
	end)
	v10 = Kit.label({
		LayoutOrder = 3,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		FontFace = font.medium,
		Text = "",
		TextSize = 14,
		TextColor3 = color.textDim,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent
	})

	v13 = Create("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder
	})
	parent2 = Create("ScrollingFrame", {
		LayoutOrder = 4,
		Size = UDim2.fromScale(1, 0),
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = color.textDim,
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Selectable = false,
		Parent = parent
	}, { v13 })

	v12 = screenRoot
	v13:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitList)
	v9:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitList)

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end

		if input.KeyCode == f2 then
			setOpen(not parent.Visible) -- inferred equivalent call
		else
			local v18 = commands[input.KeyCode]

			if v18 and v6 == "Match" and parent.Visible then
				send(v18) -- inferred equivalent call
				v14 = true
				setNote("Cheats used: only your run is affected. Squadmates still count.", color.alert) -- inferred equivalent call
			end
		end
	end)
end

return DevPanel