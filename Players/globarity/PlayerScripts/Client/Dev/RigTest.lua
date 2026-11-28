local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Create = require(script.Parent.Parent.UI.Create)

local color = Color3.fromRGB(150, 150, 165)
local v = {
	Color3.fromRGB(139, 90, 60),
	Color3.fromRGB(60, 42, 34),
	Color3.fromRGB(235, 200, 120),
	Color3.fromRGB(230, 120, 160),
	Color3.fromRGB(90, 120, 220)
}

return {
	start = function()
		local v2 = nil
		local parent = nil
		local v3 = {}
		local v4 = {
			walking = false,
			weapon = false,
			hurt = false,
			outfit = true,
			hat = false,
			hairColor = 1,
			lying = false,
			facing = 1,
			time = 0
		}

		local v5 = {}

		local function firstItem(CharacterParts, p, p2)
			local v6 = {}

			for k, item in CharacterParts.items do
				if item.category == p and (item.reaction == true) == p2 then
					table.insert(v6, k)
				end
			end

			table.sort(v6)
			return v6[1]
		end

		local function look()
			local v6 = {
				face = v5.face,
				hair = v5.hair,
				hairColor = v[v4.hairColor],
				outfit = 0,
				boots = 0,
				hat = 0
			}
			local outfit

			if v4.outfit then
				outfit = v5.outfit
			end

			v6.outfit = outfit
			local boots

			if v4.outfit then
				boots = v5.boots
			end

			v6.boots = boots
			local hat

			if v4.hat then
				hat = v5.hat
			end

			v6.hat = hat
			return v6
		end

		local function build()
			v2 = v2 or require(script.Parent.Parent.PartsCharacter)
			local CharacterParts = require(ReplicatedStorage.Shared.Defs.CharacterParts)

			for _, v6 in { "face", "hair", "outfit", "boots", "hat" } do
				v5[v6] = firstItem(CharacterParts, v6, false)
			end

			v5.hurt = firstItem(CharacterParts, "face", true)
			v5.weapon = next(CharacterParts.weapons)
			parent = Create("ScreenGui", {
				Name = "RigTest",
				IgnoreGuiInset = true,
				ResetOnSpawn = false,
				DisplayOrder = 50,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
			})

			Create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.fromRGB(214, 220, 228),
				BorderSizePixel = 0,
				Active = true,
				Parent = parent
			})

			Create("TextLabel", {
				Position = UDim2.fromOffset(16, 70),
				Size = UDim2.new(1, -32, 0, 24),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = "Rig test (T to close)   1 Walk   2 Gun + mouse aim   3 Face   4 Outfit   5 Hat   6 Hair color   7 Down   F Flip",
				TextSize = 18,
				TextColor3 = Color3.fromRGB(40, 44, 56),
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = parent
			})

			for _, v6 in {
				{ 0.36, 0.9, 560 },
				{ 0.78, 0.7, 96 }
			} do
				local stand = Create("Frame", {
					Position = UDim2.fromScale(v6[1], v6[2]),
					Size = UDim2.fromOffset(0, 0),
					BackgroundTransparency = 1,
					Parent = parent
				})

				local character = v2.new(stand, look(), v6[3])
				table.insert(v3, { character = character, stand = stand, height = v6[3] })
			end
		end

		local function apply()
			for _, v6 in v3 do
				v6.character:setLook(look())
				local character = v6.character
				local v7

				if v4.hurt then
					v7 = v5.hurt
				end

				character:setFace(v7)
				local character2 = v6.character
				local v8

				if v4.weapon then
					v8 = v5.weapon
				end

				character2:setWeapon(v8)
				v6.character:setLying(v4.lying)
				local character3 = v6.character
				local v9

				if v4.lying then
					v9 = color
				end

				character3:setTint(v9)
			end
		end

		local v6 = {
			[Enum.KeyCode.One] = function()
				v4.walking = not v4.walking
			end,
			[Enum.KeyCode.Two] = function()
				v4.weapon = not v4.weapon
			end,
			[Enum.KeyCode.Three] = function()
				v4.hurt = not v4.hurt
			end,
			[Enum.KeyCode.Four] = function()
				v4.outfit = not v4.outfit
			end,
			[Enum.KeyCode.Five] = function()
				v4.hat = not v4.hat
			end,
			[Enum.KeyCode.Six] = function()
				v4.hairColor = v4.hairColor % #v + 1
			end,
			[Enum.KeyCode.Seven] = function()
				v4.lying = not v4.lying
			end,
			[Enum.KeyCode.F] = function()
				v4.facing = -v4.facing
			end
		}

		UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then
				return
			end

			if input.KeyCode == Enum.KeyCode.T then
				if parent then
					parent.Enabled = not parent.Enabled
				else
					build()
				end
			else
				local v7 = v6[input.KeyCode]

				if v7 and parent and parent.Enabled then
					v7()
					apply()
				end
			end
		end)

		RunService.RenderStepped:Connect(function(dt)
			if not (parent and parent.Enabled) then
				return
			end

			v4.time += dt
			local v7

			if v4.walking then
				v7 = v2.walkPose(v4.time * 10)
			else
				v7 = v2.idlePose(v4.time)
			end

			local v8 = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
			local v9 = v3[1]
			local v10 = v9.stand.AbsolutePosition - Vector2.new(0, v9.height * (32 / 65))
			local v11 = math.atan2(v8.Y - v10.Y, v8.X - v10.X)
			local v12

			if v4.weapon then
				v12 = math.cos(v11) >= 0 and 1 or -1
			else
				v12 = v4.facing
			end

			for _, v13 in v3 do
				v13.character:setFacing(v12)
				v13.character:setAim(v11)
				v13.character:setPose(v7)
			end
		end)
	end
}