local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Mastery = require(ReplicatedStorage.Shared.Defs.Mastery)
local ClassSelect = require(script.Parent.ClassSelect)
local Create = require(script.Parent.Create)
local FullScreen = require(script.Parent.FullScreen)
local Fx = require(script.Parent.Parent.Fx)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local Sounds = require(script.Parent.Parent.Sounds)
local Store = require(ReplicatedStorage.Shared.Defs.Store)
local Purchases = require(script.Parent.Parent.Purchases)
local Gamepad = require(script.Parent.Parent.Gamepad)
local InputMode = require(script.Parent.Parent.InputMode)
local StoreCards = require(script.Parent.StoreCards)
local Style = require(script.Parent.Style)
local TopBar = require(script.Parent.TopBar)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)
local vector2 = Vector2.new(1200, 720)

local ButtonX = Enum.KeyCode.ButtonX

local v = 820
local v2 = 630
local v3 = v + 20 + 16
local v4 = vector2.X - 20 - v3
local v5 = 196
local v6 = 350
local v7 = 52
local v8 = false

local color3 = Color3.fromRGB(6, 5, 12)

local color4 = Color3.fromRGB(44, 46, 58)

local color5 = Color3.fromRGB(172, 176, 192)

local function xpNumbers(bar, textSize: number)
	return Kit.label({
		Name = "XpNumbers",
		Size = UDim2.fromScale(1, 1),
		FontFace = font.heavy,
		TextSize = textSize,
		Fit = math.floor(textSize * 0.65),
		Outline = 2,
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		AutoLocalize = false,
		ZIndex = 6,
		Parent = bar
	})
end

local fn

local function setLayout(flag: boolean) -- 1 equivalent call inferred from this helper
	v8 = flag

	if flag then
		vector2 = Vector2.new(1440, 640)
		v2 = vector2.Y - 56 - 14 - 20
		v4 = 400
		v3 = vector2.X - 20 - v4
		v = v3 - 16 - 20
		v5 = 250
		v7 = 68
		v6 = 455
	end
end

local function T(p: number) -- 3 equivalent calls inferred from this helper
	if v8 then
		return (math.round(p * 1.3))
	end

	return p
end

local function fitTop()
	return (v8 and 73 or 56) + 12 + 10
end

local v9 = {
	root = 112,
	small = 72,
	big = 100,
	synergy = 92,
	keystone = 140
}
local v10 = {
	root = 84,
	small = 52,
	big = 78,
	synergy = 52,
	keystone = 102
}

local color6 = Color3.fromRGB(176, 124, 255)

local color7 = Color3.fromRGB(176, 138, 58)
local color8 = Color3.fromRGB(150, 215, 255)
local color9 = Color3.fromRGB(255, 118, 104)
local color10 = Color3.fromRGB(201, 166, 255)
local color11 = Color3.fromRGB(185, 166, 255)

local v11 = {
	Q = Color3.fromRGB(255, 176, 72),
	E = Color3.fromRGB(255, 92, 74),
	R = Color3.fromRGB(80, 214, 255),
	S = Color3.fromRGB(200, 140, 255),
	C = Color3.fromRGB(255, 214, 90)
}

local color12 = Color3.fromRGB(5, 4, 9)
local color13 = Color3.fromRGB(12, 8, 20)
local color14 = Color3.fromRGB(255, 208, 84)
local guide = color.guide
local color15 = Color3.fromRGB(155, 122, 224)

local v12 = { small = "NODE", big = "BIG NODE", synergy = "SYNERGY", keystone = "KEYSTONE" }
local v13 = {
	small = Color3.fromRGB(96, 104, 130),
	big = Color3.fromRGB(64, 150, 220),
	synergy = Color3.fromRGB(150, 96, 230),
	keystone = Color3.fromRGB(214, 160, 40)
}

local function polar(p: number, p2: number) -- 1 equivalent call inferred from this helper
	return { math.cos((math.rad(p))) * p2, math.sin((math.rad(p))) * p2 }
end

local function spiral(p: number)
	local result = {}

	for i = 0, 8 do
		local v14 = i / 8 * 940
		table.insert(result, polar(p + v14 / 940 * 40, v14)) -- inferred equivalent call
	end

	return result
end

local v14 = {
	Survivor = {
		E = {
			{ 0, 0 },
			{ 0, 250 },
			{ 0, 560 },
			{ 0, 860 },
			{ 0, 1000 }
		},
		Q = {
			{ 0, 0 },
			{ -320, 40 },
			{ -620, 160 },
			{ -700, 420 },
			{ -540, 720 },
			{ -180, 960 }
		},
		R = {
			{ 0, 0 },
			{ 320, 40 },
			{ 620, 160 },
			{ 700, 420 },
			{ 540, 720 },
			{ 180, 960 }
		},
		pair = 78
	},
	Cryo = {
		E = {
			{ 0, 0 },
			{ 2.87791997799628e-14, 470 },
			{ 5.75583995599256e-14, 940 }
		},
		Q = {
			{ 0, 0 },
			{ -407.03193977868614, -235.00000000000006 },
			{ -814.0638795573723, -470.0000000000001 }
		},
		R = {
			{ 0, 0 },
			{ 407.031939778686, -235.0000000000002 },
			{ 814.063879557372, -470.0000000000004 }
		},
		pair = 104,
		twig = 34
	},
	Ninja = { E = spiral(90), Q = spiral(210), R = spiral(330), pair = 92 },
	Marksman = {
		E = {
			{ 0, 0 },
			{ 0, 300 },
			{ 0, 650 },
			{ 0, 1000 }
		},
		Q = {
			{ 0, 0 },
			{ -340, -150 },
			{ -620, -420 },
			{ -720, -760 },
			{ -640, -980 }
		},
		R = {
			{ 0, 0 },
			{ 340, -150 },
			{ 620, -420 },
			{ 720, -760 },
			{ 640, -980 }
		},
		pair = 80
	},
	Engineer = {
		E = {
			{ 0, 0 },
			{ 60, 280 },
			{ -50, 540 },
			{ 60, 800 },
			{ 0, 1040 }
		},
		Q = {
			{ 0, 0 },
			{ -320, -60 },
			{ -560, 40 },
			{ -800, -50 },
			{ -1000, 40 }
		},
		R = {
			{ 0, 0 },
			{ 320, -60 },
			{ 560, 40 },
			{ 800, -50 },
			{ 1000, 40 }
		},
		pair = 92
	},
	Medic = {
		E = {
			{ 0, 0 },
			{ 0, 320 },
			{ 0, 640 },
			{ 0, 960 }
		},
		Q = {
			{ 0, 0 },
			{ -240, -300 },
			{ -600, -300 },
			{ -740, 60 },
			{ -480, 470 },
			{ -170, 800 }
		},
		R = {
			{ 0, 0 },
			{ 240, -300 },
			{ 600, -300 },
			{ 740, 60 },
			{ 480, 470 },
			{ 170, 800 }
		},
		pair = 76
	},
	Demolitionist = {
		E = {
			{ 0, 0 },
			{ -80, 260 },
			{ 80, 500 },
			{ -80, 740 },
			{ 0, 1000 }
		},
		Q = {
			{ 0, 0 },
			{ -300, -20 },
			{ -500, -200 },
			{ -720, -280 },
			{ -880, -500 }
		},
		R = {
			{ 0, 0 },
			{ 300, -20 },
			{ 500, -200 },
			{ 720, -280 },
			{ 880, -500 }
		},
		pair = 82
	},
	Chemist = {
		E = {
			{ 0, 0 },
			{ 0, 320 },
			{ 120, 640 },
			{ -80, 860 },
			{ -260, 780 }
		},
		Q = {
			{ 0, 0 },
			{ -320, -40 },
			{ -640, -200 },
			{ -800, -480 },
			{ -620, -720 }
		},
		R = {
			{ 0, 0 },
			{ 320, -40 },
			{ 640, -200 },
			{ 800, -480 },
			{ 620, -720 }
		},
		pair = 80
	},
	Sentinel = {
		E = {
			{ 0, 0 },
			{ 0, 450 },
			{ 0, 1050 }
		},
		Q = {
			{ 0, 0 },
			{ -360, 0 },
			{ -440, 220 },
			{ -460, 440 },
			{ -700, 520 },
			{ -820, 740 },
			{ -840, 920 }
		},
		R = {
			{ 0, 0 },
			{ 360, 0 },
			{ 440, 220 },
			{ 460, 440 },
			{ 700, 520 },
			{ 820, 740 },
			{ 840, 920 }
		},
		pair = 92
	},
	Titan = {
		E = {
			{ 0, 0 },
			{ 0, 350 },
			{ 0, 700 },
			{ 0, 1000 }
		},
		Q = {
			{ 0, 0 },
			{ -420, -60 },
			{ -760, 20 },
			{ -820, 380 },
			{ -800, 820 }
		},
		R = {
			{ 0, 0 },
			{ 420, -60 },
			{ 760, 20 },
			{ 820, 380 },
			{ 800, 820 }
		},
		pair = 76
	},
	Necromancer = {
		E = {
			{ 0, 0 },
			{ 0, 300 },
			{ 0, 600 },
			{ 0, 900 }
		},
		Q = {
			{ 0, 0 },
			{ -330, -260 },
			{ -700, -330 },
			{ -920, -60 },
			{ -780, 180 }
		},
		R = {
			{ 0, 0 },
			{ 330, -260 },
			{ 700, -330 },
			{ 920, -60 },
			{ 780, 180 }
		},
		pair = 78
	},
	Tidecaller = {
		E = {
			{ 0, 0 },
			{ 60, 320 },
			{ -120, 660 },
			{ -80, 960 },
			{ 100, 1180 }
		},
		Q = {
			{ 0, 0 },
			{ -260, 110 },
			{ -520, 130 },
			{ -740, 10 },
			{ -860, -220 },
			{ -1040, -340 },
			{ -1200, -220 },
			{ -1200, 0 }
		},
		R = {
			{ 0, 0 },
			{ 260, 110 },
			{ 520, 130 },
			{ 740, 10 },
			{ 860, -220 },
			{ 1040, -340 },
			{ 1200, -220 },
			{ 1200, 0 }
		},
		pair = 80
	},
	Brawler = {
		E = {
			{ 0, 0 },
			{ -100, 330 },
			{ -260, 660 },
			{ -420, 980 }
		},
		Q = {
			{ 0, 0 },
			{ -400, -40 },
			{ -560, 250 },
			{ -720, 560 },
			{ -880, 880 }
		},
		R = {
			{ 0, 0 },
			{ 400, 60 },
			{ 320, 340 },
			{ 160, 650 },
			{ 0, 960 }
		},
		pair = 80
	},
	Mechanist = {
		Q = {
			{ 0, 0 },
			{ -280, 110 },
			{ -600, 120 },
			{ -840, -40 },
			{ -860, -320 },
			{ -640, -460 },
			{ -380, -420 }
		},
		E = {
			{ 0, 0 },
			{ -200, 330 },
			{ -400, 660 },
			{ -600, 990 }
		},
		R = {
			{ 0, 0 },
			{ 320, -80 },
			{ 640, -240 },
			{ 920, -180 },
			{ 1060, 100 },
			{ 1020, 420 },
			{ 860, 720 }
		},
		pair = 80
	},
	Frostbreaker = {
		Q = {
			{ 0, 0 },
			{ -300, -140 },
			{ -640, -260 },
			{ -900, -120 },
			{ -940, 160 },
			{ -760, 360 },
			{ -520, 330 },
			{ -430, 140 },
			{ -560, 40 }
		},
		E = {
			{ 0, 0 },
			{ 260, 80 },
			{ 500, -40 },
			{ 740, 80 },
			{ 980, -40 },
			{ 1180, 60 }
		},
		R = {
			{ 0, 0 },
			{ 20, 330 },
			{ -30, 640 },
			{ 0, 980 }
		},
		pair = 80
	}
}

local v15 = {
	Q = {
		{ 0, 0 },
		{ -1000, 0 }
	},
	E = {
		{ 0, 0 },
		{ 0, -1000 }
	},
	R = {
		{ 0, 0 },
		{ 1000, 0 }
	},
	pair = 74
}
local v16 = { 0.17, 0.28, 0.39, 0.5, 0.61, 0.72, 0.84, 1 }

local function spineOf(list)
	local function P(value: number) -- 4 equivalent calls inferred from this helper
		local item = list[math.clamp(value, 1, #list)]
		return Vector2.new(item[1], item[2])
	end

	local dense = {}

	for i = 1, #list - 1 do
		local v17 = P(i - 1) -- inferred equivalent call
		local v18 = P(i) -- inferred equivalent call
		local v19 = P(i + 1) -- inferred equivalent call
		local v20 = P(i + 2) -- inferred equivalent call

		for j = 0, 23 do
			local v21 = j / 24
			table.insert(
				dense,
				(v18 * 2 + (v19 - v17) * v21 + (v17 * 2 - v18 * 5 + v19 * 4 - v20) * (v21 * v21) + (v18 * 3 - v17 - v19 * 3 + v20) * (v21 * v21 * v21)) * 0.5
			)
		end
	end

	table.insert(dense, P(#list))
	local v17 = { 0 }

	for i = 2, #dense do
		v17[i] = v17[i - 1] + (dense[i] - dense[i - 1]).Magnitude
	end

	local total = v17[#v17]
	local v18 = { dense = dense, total = total }
	function v18.at(p: number)
		local v19 = p * total
		local v20 = 2

		while v20 < #v17 and v17[v20] < v19 do
			v20 += 1
		end

		local v21 = dense[v20 - 1]
		local v22 = dense[v20]
		local v23 = (v19 - v17[v20 - 1]) / math.max(1e-6, v17[v20] - v17[v20 - 1])
		local v24 = v22 - v21
		local lerped = v21:Lerp(v22, (math.clamp(v23, 0, 1)))

		if v24.Magnitude > 0 then
			return lerped, v24.Unit
		end

		return lerped, (Vector2.new(1, 0))
	end

	return v18
end

local function labelBox(p, data, p2: number)
	local v17 = T(p.kind == "keystone" and 26 or p.kind == "small" and 20 or 22) -- inferred equivalent call
	local v18 = #p.short * v17 * 0.62 + 14
	local v19 = v17 + 6
	local v20 = Vector2.new(data.nx, data.ny)

	if data.side == 0 and v20.Y < 0 then
		v20 = -v20
	end

	local vector2_2 = Vector2.new(data.x - 1300, data.y - 1200)
	local v21

	if vector2_2.Magnitude > 0 then
		v21 = vector2_2.Unit
	else
		v21 = Vector2.new(0, 1)
	end

	if p.kind == "keystone" then
		v20 = v21
	end

	if p2 == 1 then
		v20 = -v20
	elseif p2 == 2 then
		v20 = v21
	elseif p2 == 3 then
		v20 = -v21
	elseif p2 == 4 then
		v20 = Vector2.new(data.tx, data.ty)
	elseif p2 == 5 then
		v20 = Vector2.new(-data.tx, -data.ty)
	end

	local v22 = data.r + 12 + (v20.Y > 0.45 and (v8 and 29 or 22) or 0)
	local v23 = Vector2.new(data.x, data.y) + v20 * v22
	local ax = math.abs(v20.X) > 0.45 and (v20.X > 0 and 0 or 1) or 0.5
	local ay = math.abs(v20.Y) > 0.45 and (v20.Y > 0 and 0 or 1) or 0.5
	local x0 = v23.X - v18 * ax
	local y0 = v23.Y - v19 * ay
	return {
		x0 = x0,
		y0 = y0,
		x1 = x0 + v18,
		y1 = y0 + v19,
		ax = ax,
		ay = ay
	}
end

local object = setmetatable({}, { __mode = "k" })
local function layoutOf(tree)
	if object[tree] then
		return object[tree]
	end

	local v17 = v14[tree.class] or v15
	local spines = {}

	for _, v18 in { "Q", "E", "R" } do
		spines[v18] = spineOf(v17[v18])
	end

	local v18 = {}

	for _, node in tree.nodes do
		local formatted = `{node.branch}{node.row}`
		v18[formatted] = v18[formatted] or {}
		table.insert(v18[formatted], node)
	end

	local vector2_2 = Vector2.new(1300, 1200)
	local spots = {}

	for _, v19 in v18 do
		local v20 = v19[1]
		local v21, v22 = spines[v20.branch].at(v16[v20.row])
		local vector2_3 = Vector2.new(-v22.Y, v22.X)
		local v23 = #v19 == 1 and { 0 } or { -1, 1 }
		local v24 = nil

		for _, v25 in v19 do
			if v25.kind == "synergy" then
				v24 = v25
			end
		end

		if v24 and #v19 == 2 then
			local v25 = spines[v24.partner].at(0.5)
			local v26 = (v21 + vector2_3 * 80 - v25).Magnitude < (v21 - vector2_3 * 80 - v25).Magnitude and 1 or -1

			for k, v27 in v19 do
				local v28

				if v27 == v24 then
					v28 = v26
				else
					v28 = -v26
				end

				v23[k] = v28
			end
		end

		for k, v25 in v19 do
			local side = v23[k]
			local v26 = side == 0 and 0 or v17.twig or 0
			local v27 = vector2_2 + v21 + vector2_3 * v17.pair * side + v22 * v26
			local v28 = vector2_3 * (side == 0 and 1 or side)
			spots[v25.id] = {
				x = v27.X,
				y = v27.Y,
				side = side,
				nx = v28.X,
				ny = v28.Y,
				tx = v22.X,
				ty = v22.Y,
				r = v9[v25.kind] / 2
			}
		end
	end

	local v19 = {
		{ x = 1300, y = 1200, r = 56 }
	}

	for _, node in tree.nodes do
		table.insert(v19, {
			id = node.id,
			x = spots[node.id].x,
			y = spots[node.id].y,
			r = spots[node.id].r
		})
	end

	local clone = table.clone(tree.nodes)
	table.sort(clone, function(a, b): boolean
		if (a.kind == "keystone") == (b.kind == "keystone") then
			return a.row < b.row
		end

		return a.kind == "keystone"
	end)

	local v20 = {}
	local labels = {}

	for _, node in tree.nodes do
		local v21 = spots[node.id]
		table.insert(v20, {
			x0 = v21.x - 36,
			x1 = v21.x + 36,
			y0 = v21.y + v21.r - 14,
			y1 = v21.y + v21.r + 18
		})
	end

	for _, v21 in clone do
		local v22 = labelBox(v21, spots[v21.id], 0)
		local v23 = 1e999

		for i = 0, 5 do
			local v24 = labelBox(v21, spots[v21.id], i)
			local total = 0

			for _, v25 in v19 do
				if v25.id == v21.id then
					continue
				end

				local v26 = math.clamp(v25.x, v24.x0, v24.x1)
				local v27 = math.clamp(v25.y, v24.y0, v24.y1)

				if not (Vector2.new(v26 - v25.x, v27 - v25.y).Magnitude < v25.r + 4) then
					continue
				end

				total += 5000
			end

			for _, v25 in v20 do
				total += math.max(0, math.min(v24.x1, v25.x1) - math.max(v24.x0, v25.x0)) * math.max(
					0,
					math.min(v24.y1, v25.y1) - math.max(v24.y0, v25.y0)
				)
			end

			if total < v23 then
				v22 = v24
				v23 = total
			end

			if total == 0 then
				break
			end
		end

		labels[v21.id] = v22
		table.insert(v20, v22)
	end

	local v21 = { spots = spots, spines = spines, labels = labels }
	object[tree] = v21
	return v21
end

local object2 = setmetatable({}, { __mode = "k" })
local function synergyRoutes(tree, spots)
	if object2[tree] then
		return object2[tree]
	end

	local v17 = {
		{ x = 1300, y = 1200, r = 72 }
	}

	for _, node in tree.nodes do
		table.insert(v17, {
			x = spots[node.id].x,
			y = spots[node.id].y,
			r = spots[node.id].r + 16,
			id = node.id
		})
	end

	local result = {}

	for _, node in tree.nodes do
		if not (node.kind == "synergy" and node.partner) then
			continue
		end

		local v18 = nil

		for _, node2 in tree.nodes do
			if node2.branch == node.partner and node2.row == 4 and node2.kind == "big" then
				v18 = node2
			end
		end

		if not v18 then
			continue
		end

		local vector2_2 = Vector2.new(spots[node.id].x, spots[node.id].y)
		local vector2_3 = Vector2.new(spots[v18.id].x, spots[v18.id].y)
		local v19 = vector2_3 - vector2_2
		local unit = Vector2.new(-v19.Y, v19.X).Unit

		if unit:Dot((vector2_2 + vector2_3) / 2 - Vector2.new(1300, 1200)) < 0 then
			unit = -unit
		end

		local points = nil

		for i = 120, 700, 20 do
			local v20 = vector2_2 + unit * i
			local v21 = vector2_3 + unit * i
			points = { vector2_2 }
			local flag = true

			for j = 1, 40 do
				local v22 = j / 40
				local v23 = 1 - v22
				local v24 = vector2_2 * (v23 * v23 * v23) + v20 * (v23 * 3 * v23 * v22) + v21 * (v23 * 3 * v22 * v22) + vector2_3 * (v22 * v22 * v22)
				table.insert(points, v24)

				if not (j < 40) then
					continue
				end

				for _, v25 in v17 do
					if not (v25.id ~= node.id and v25.id ~= v18.id and (v24 - Vector2.new(v25.x, v25.y)).Magnitude < v25.r) then
						continue
					end

					flag = false
				end
			end

			if flag then
				break
			end
		end

		table.insert(result, { a = node.id, b = v18.id, points = points })
	end

	object2[tree] = result
	return result
end

local function line(parent, p: number, p2: number, p3: number, p4: number, p5: number, backgroundColor: Color3, p6: number, zIndex: number)
	local v17 = p3 - p
	local v18 = p4 - p2
	return Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset((p + p3) / 2, (p2 + p4) / 2),
		Size = UDim2.fromOffset(math.sqrt(v17 * v17 + v18 * v18), p5),
		Rotation = math.deg((math.atan2(v18, v17))),
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = 1 - p6,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Parent = parent
	})
end

local function dashed(parent, p: number, p2: number, p3: number, p4: number, p5: number, backgroundColor: Color3, p6: number, zIndex: number, p7: number, p8: number)
	local v17 = math.sqrt((p3 - p) ^ 2 + (p4 - p2) ^ 2)

	if v17 < 1 then
		return
	end

	local v18 = (p3 - p) / v17
	local v19 = (p4 - p2) / v17
	local v20 = 0

	while v20 < v17 do
		local v21 = math.min(v20 + p7, v17)
		line(parent, p + v18 * v20, p2 + v19 * v20, p + v18 * v21, p2 + v19 * v21, p5, backgroundColor, p6, zIndex)
		v20 = v21 + p8
	end
end

local function glow(parent, p: number, p2: number, p3: number, imageColor: Color3, p4: number, zIndex: number)
	return Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(p, p2),
		Size = UDim2.fromOffset(p3, p3),
		BackgroundTransparency = 1,
		Image = Fx.GLOW,
		ImageColor3 = imageColor,
		ImageTransparency = 1 - p4,
		ZIndex = zIndex,
		Parent = parent
	})
end

local function shape(parent, _: string, p: number, p2: number, p3: number, zIndex: number)
	local v17 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(p, p2),
		Size = UDim2.fromOffset(p3 * 2, p3 * 2),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		Parent = parent
	})

	local parts = {}
	local function part(p4: number, p5: number, p6: number, p7: number, flag: boolean?)
		local parent2 = Create("Frame", {
			Position = UDim2.fromOffset(p4, p5),
			Size = UDim2.fromOffset(p6, p7),
			BorderSizePixel = 0,
			ZIndex = zIndex,
			Parent = v17
		})

		if flag then
			Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = parent2 })
		end

		table.insert(parts, parent2)
	end
	part(0, 0, p3 * 2, p3 * 2, true)
	return { frame = v17, parts = parts }
end

local function setShape(p, backgroundColor: Color3, value: number?) -- 5 equivalent calls inferred from this helper
	for _, part in p.parts do
		part.BackgroundColor3 = backgroundColor
		part.BackgroundTransparency = value or 0
	end
end

local function nodeIcon(p: string, id: string) -- 1 equivalent call inferred from this helper
	local formatted = `mastery_{p}_{id}`

	if PixelUi.sprite(`icon_{formatted}`) then
		return formatted
	end

	return `mastery_{id}`
end

local function pointIcon(p) -- 6 equivalent calls inferred from this helper
	p.ImageColor3 = color8
	return Kit.icon("starSilver", p)
end

local MasteryTree = {}
MasteryTree.__index = MasteryTree

function MasteryTree.new(warmParent, lobbyView)
	local object3 = setmetatable({}, MasteryTree)
	local full = ClassSelect.on()

	if full then
		warmParent = FullScreen.layer("MasteryScreen", warmParent, lobbyView.connections)
	end

	setLayout(Kit.isTouch()) -- inferred equivalent call
	object3.full = full
	object3.lobbyView = lobbyView
	object3.profile = lobbyView.profile
	object3.classId = "Survivor"
	object3.selected = nil
	object3.time = 0
	object3.zoom = Kit.isTouch() and 1 or 0.8
	object3.offset = Vector2.new()
	object3.resetArmedUntil = 0
	object3.nodeViews = {}

	if full then
		object3.shop = object3:createFullShell(warmParent)
	else
		object3.shop = ShopParts.window(warmParent, {
			Name = "MasteryTree",
			Title = "Mastery",
			Icon = "classSurvivor",
			Size = vector2,
			Money = false,
			OnClose = function()
				object3:close()
			end,
			Connections = lobbyView.connections
		})
	end

	object3.warmParent = warmParent
	object3.warmed = {}
	object3:warmTree(lobbyView.profile and lobbyView.profile.class or "Survivor")

	if RunService:IsStudio() and workspace:GetAttribute("EagerLoadOld") == true then
		object3:warmAll()
		object3:build()
	end

	return object3
end

function MasteryTree:warmTree(p: string)
	local tree = Mastery.trees[p]
	local v17 = tree and tree.nodes[1]

	if not v17 or self.warmed[p] then
		return
	end

	self.warmed[p] = true
	Kit.icon(nodeIcon(p, v17.id), { -- inferred equivalent call
		Name = `MasteryArtWarm{p}`,
		Size = UDim2.fromOffset(2, 2),
		ImageTransparency = 0.98,
		Parent = self.warmParent
	})
end

function MasteryTree:warmAll()
	for k in Mastery.trees do
		self:warmTree(k)
	end
end

function MasteryTree:createFullShell(parent)
	local columns = ClassSelect.columns()
	local shell = { cols = columns }
	shell.stack = columns.bigH + 10 + columns.smallH + 10
	local v17 = Create("Frame", {
		Name = "MasteryTree",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		Visible = false,
		ZIndex = 50,
		Parent = parent
	})

	shell.root = v17
	TopBar.cover(v17)
	Create("Frame", {
		Name = "Veil",
		Position = UDim2.fromOffset(-400, -400),
		Size = UDim2.new(1, 800, 1, 800),
		BackgroundColor3 = color3,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = v17
	})

	local function group(name: string, zIndex: number)
		local parent2 = Create("Frame", {
			Name = name,
			Size = UDim2.fromOffset(columns.designW, 900),
			BackgroundTransparency = 1,
			ZIndex = zIndex,
			Parent = v17
		})

		return parent2, Create("UIScale", { Parent = parent2 })
	end

	shell.scrim = Create("Frame", {
		Name = "HeaderScrim",
		BackgroundColor3 = color3,
		BorderSizePixel = 0,
		ZIndex = 20,
		Parent = v17
	})

	shell.scrimGradient = Create("UIGradient", { Rotation = 90, Parent = shell.scrim })
	local right, rightScale = group("RightColumn", 30)
	shell.right = right
	shell.rightScale = rightScale
	local left, leftScale = group("TopLeft", 40)
	shell.left = left
	shell.leftScale = leftScale
	shell.panel = Create("Frame", {
		Name = "Panel",
		Position = UDim2.fromOffset(columns.x - 12, columns.panelTop),
		Size = UDim2.fromOffset(columns.width + 24, columns.panelBottom - columns.panelTop),
		BackgroundColor3 = color4,
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		Active = true,
		Parent = shell.right
	}, { Create("UIStroke", {
			Color = color5,
			Thickness = 2,
			Transparency = 0.55,
			LineJoinMode = Enum.LineJoinMode.Miter,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	shell.host = Create("Frame", {
		Name = "Host",
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.new(1, -24, 1, -24),
		BackgroundTransparency = 1,
		Parent = shell.panel
	})

	shell.close = Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromOffset(columns.designW - 20, 4),
		Size = UDim2.fromOffset(72, 68),
		Kind = "danger",
		Text = "X",
		TextSize = 30,
		OnClick = function()
			self:close()
		end,
		Parent = shell.right
	})

	shell.close.face.SelectionOrder = 100

	if v8 then
		shell.close.root.ZIndex = 3
		shell.closeHit = ClassSelect.touchHitArea("CloseHit", shell.right, function()
			self:close()
		end)
	end

	shell.fade = Create("Frame", {
		Name = "Fade",
		Position = UDim2.fromOffset(-400, -400),
		Size = UDim2.new(1, 800, 1, 800),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 90,
		Parent = v17
	})

	Gamepad.register(v17, {
		back = function()
			self:close()
		end
	})

	self.shell = shell
	local fullShell = {
		root = v17,
		body = v17,
		window = { root = shell.left }
	}
	function fullShell.open()
		v17.Visible = true
		Sounds.play("UIOpen")
		shell.fade.BackgroundTransparency = 0
		Kit.tween(shell.fade, 0.15, { BackgroundTransparency = 1 })
	end
	function fullShell.close()
		ShopParts.closeConfirms(v17)
		v17.Visible = false
	end
	function fullShell.isOpen()
		return v17.Visible
	end

	return fullShell
end

function MasteryTree:createFullHeader()
	local left = self.shell.left
	local button = Kit.button({
		Position = UDim2.fromOffset(20, 4),
		Size = UDim2.fromOffset(72, 68),
		Kind = "secondary",
		Text = "‹",
		TextSize = 40,
		OnClick = function()
			self.lobbyView:openMenu("ClassShop", self.classId)
		end,
		Parent = left
	})

	self.shell.back = button

	if v8 then
		button.root.ZIndex = 2
		self.shell.backHit = ClassSelect.touchHitArea("BackHit", left, function()
			self.lobbyView:openMenu("ClassShop", self.classId)
		end)
	end

	local v17 = Create("TextButton", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(108, 38),
		Size = UDim2.fromOffset(0, 56),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = left
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	self.shell.title = v17
	self.shell.titleScale = Create("UIScale", { Parent = v17 })
	v17.Activated:Connect(function()
		self:toggleClassPicker()
	end)
	self.headerEmblem = Kit.icon("classSurvivor", {
		Size = UDim2.fromOffset(1, 1),
		Visible = false,
		Parent = v17
	})

	self.headerName = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		TextSize = v8 and 49 or 36,
		Outline = 3,
		LayoutOrder = 2,
		Parent = v17
	})

	self.headerArrow = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		Text = "▼",
		TextSize = v8 and 24 or 18,
		TextColor3 = color.textDim,
		Outline = 2,
		LayoutOrder = 3,
		Parent = v17
	})

	local v18 = Create("Frame", {
		Position = UDim2.fromOffset(20, 80),
		Size = UDim2.fromOffset(900, 40),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = left
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	self.levelText = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		TextSize = v8 and 35 or 26,
		Outline = 2,
		TextColor3 = Color3.fromRGB(108, 195, 255),
		LayoutOrder = 1,
		Parent = v18
	})

	self.bar = Create("Frame", {
		Size = UDim2.fromOffset(204, v8 and 32 or 26),
		BackgroundColor3 = color.inset,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Parent = v18
	}, { Create("UIStroke", { Color = color12, Thickness = 2 }) })

	self.barFill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Color3.fromRGB(108, 195, 255),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = self.bar
	})

	self.barNumbers = xpNumbers(self.bar, v8 and 23 or 17)
	self.nextIcon = pointIcon({ -- inferred equivalent call
		Size = UDim2.fromOffset(v8 and 29 or 22, v8 and 29 or 22),
		LayoutOrder = 3,
		Parent = v18
	})
	self.barText = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		TextSize = v8 and 26 or 19,
		Outline = 1.5,
		TextColor3 = Color3.fromRGB(205, 200, 222),
		LayoutOrder = 4,
		Parent = v18
	})

	self.headerRow = v18
end

function MasteryTree:fitHeaderRow()
	local shell = self.shell

	if not (self.full and shell.rowRoom) then
		return
	end

	local scale = shell.leftScale.Scale
	local v17 = shell.title.AbsoluteSize.X / (scale * shell.titleScale.Scale)

	if v17 > 0 then
		local scale2 = math.min(1, shell.titleRoom / v17)

		if math.abs(scale2 - shell.titleScale.Scale) > 0.005 then
			shell.titleScale.Scale = scale2
		end
	end

	if not self.xpCard then
		return
	end

	local v18 = not self.levelMaxed
	local v19 = self.barText.AbsoluteSize.X / scale + (v8 and 29 or 22) + 12
	local v20 = self.levelText.AbsoluteSize.X / scale + 12 + 204 + 12 + self.xpCard.AbsoluteSize.X / scale
	local v21 = v20 + (not v18 and 0 or 12 + v19) <= shell.rowRoom

	local v22 = math.floor(v21 and 204 or math.clamp(204 - (v20 - shell.rowRoom), 150, 204))

	if self.bar.Size.X.Offset ~= v22 then
		self.bar.Size = UDim2.fromOffset(v22, v8 and 32 or 26)
	end

	local visible = v21 and v18

	if self.barText.Visible ~= visible then
		self.barText.Visible = visible
	end

	if self.nextIcon.Visible ~= visible then
		self.nextIcon.Visible = visible
	end
end

function MasteryTree:placeXpHit()
	local shell = self.shell
	local xpHit = shell.xpHit

	if not (xpHit and self.xpCard) then
		return
	end

	local scale = shell.leftScale.Scale
	local v17 = (self.xpCard.AbsolutePosition - shell.left.AbsolutePosition) / scale
	local v18 = self.xpCard.AbsoluteSize.X / scale
	xpHit.Position = UDim2.fromOffset(v17.X - 6, 72)
	xpHit.Size = UDim2.fromOffset(v18 + 12, shell.xpHitBottom - 72)
end

function MasteryTree:layoutFull()
	local shell = self.shell
	local root = shell.root
	local layerCollector = root:FindFirstAncestorWhichIsA("LayerCollector")
	local absoluteSize = root.AbsoluteSize

	if not layerCollector or absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return
	end

	local topBarBottom = Kit.topBarBottom()
	local metrics = ClassSelect.metrics(absoluteSize, topBarBottom)
	local cols = shell.cols
	shell.leftScale.Scale = metrics.sL
	shell.left.Position = UDim2.fromOffset(metrics.margin, topBarBottom + metrics.topGap)
	shell.rightScale.Scale = metrics.sR
	local v17 = math.round(absoluteSize.X - metrics.margin - cols.designW * metrics.sR)
	shell.right.Position = UDim2.fromOffset(v17, metrics.vTop)

	local v18 = root.AbsolutePosition - layerCollector.AbsolutePosition
	local absoluteSize2 = layerCollector.AbsoluteSize
	local v19 = v8 and 1440 or 1200
	local v20 = v8 and 640 or 720
	local scale = math.min(1.6, (absoluteSize.Y - topBarBottom) / v20, absoluteSize.X / v19)

	local v21 = v17 + (cols.x - 12) * metrics.sR
	local v22 = math.ceil((v18.X + v21) / scale)
	local v23 = math.ceil(absoluteSize2.Y / scale)
	local v24 = v22 ~= v or v23 ~= v2 or scale ~= shell.viewScale.Scale
	v = v22
	v2 = v23
	shell.viewScale.Scale = scale
	self.view.Position = UDim2.fromOffset(-v18.X, -v18.Y)
	self.view.Size = UDim2.fromOffset(v22, v23)

	local v25 = topBarBottom + metrics.topGap + 126 * metrics.sL
	shell.rowRoom = (v21 - 12 - metrics.margin - 20 * metrics.sL) / metrics.sL
	shell.titleRoom = (v21 - 12 - metrics.margin - 108 * metrics.sL) / metrics.sL
	shell.xpHitBottom = math.max(126, 72 + cols.hitMin / metrics.sL)

	local v26 = math.max(24, (math.round(70 * metrics.sL)))
	local v27 = v18.Y + v25
	local v28 = v27 + v26
	shell.scrim.Position = UDim2.fromOffset(-v18.X, -v18.Y)
	shell.scrim.Size = UDim2.fromOffset(absoluteSize2.X, v28)
	shell.scrimGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.03),
		NumberSequenceKeypoint.new(v27 / v28, 0.1),
		NumberSequenceKeypoint.new(1, 1)
	})

	if shell.closeHit then
		ClassSelect.placeTouchHits(
			shell.closeHit,
			shell.backHit,
			metrics,
			topBarBottom,
			absoluteSize,
			v18,
			absoluteSize2
		)
	end

	self.viewInset = {
		left = (v18.X + metrics.margin) / scale,
		top = math.max(
			v27 + v26 / 2,
			not shell.xpHit and 0 or v18.Y + topBarBottom + metrics.topGap + shell.xpHitBottom * metrics.sL + 2
		) / scale,
		right = 12 / scale,
		bottom = math.max(0, absoluteSize2.Y - (v18.Y + absoluteSize.Y - 6)) / scale
	}

	local freeRect, v29, v30 = self:freeRect()
	self.hint.Position = UDim2.fromOffset(math.round((freeRect + v30) / 2), (math.round(v29 + 6)))
	self:fitHeaderRow()
	self:placeXpHit()

	if v24 then
		Kit.unstickText(root)

		if self:isOpen() and self.tree then
			self:fitVisible()
		end
	end
end

function MasteryTree:freeRect()
	local viewInset = self.viewInset

	if viewInset then
		return viewInset.left, viewInset.top, v - viewInset.right, v2 - viewInset.bottom
	end

	return 0, 0, v, v2
end

function MasteryTree:createHeader()
	if self.full then
		self:createFullHeader()
		return
	end

	local window = self.shop.window
	window.title.Visible = false

	if window.icon then
		window.icon.Visible = false
	end

	local header = window.header
	local button = Kit.button({
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, -1),
		Size = UDim2.fromOffset(48, 42),
		Kind = "secondary",
		Icon = "play",
		IconSize = 24,
		Text = "",
		ZIndex = 4,
		OnClick = function()
			self.lobbyView:openMenu("ClassShop", self.classId)
		end,
		Parent = header
	})

	if button.icon then
		Kit.flipIcon(button.icon)
	end

	local v17 = Create("Frame", {
		Position = UDim2.fromOffset(72, 0),
		Size = UDim2.new(1, -142, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = header
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 14),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local parent = Create("TextButton", {
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = 1,
		ZIndex = 3,
		Parent = v17
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	parent.Activated:Connect(function()
		self:toggleClassPicker()
	end)
	self.headerEmblem = Kit.icon("classSurvivor", {
		Size = UDim2.fromOffset(36, 36),
		LayoutOrder = 1,
		ZIndex = 3,
		Parent = parent
	})

	self.headerName = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		TextSize = Style.textSize.title,
		LayoutOrder = 2,
		ZIndex = 3,
		Parent = parent
	})

	self.headerArrow = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		Text = "▼",
		TextSize = 16,
		TextColor3 = color.textDim,
		LayoutOrder = 3,
		ZIndex = 3,
		Parent = parent
	})

	self.levelText = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		TextSize = 26,
		Outline = 2,
		TextColor3 = Color3.fromRGB(108, 195, 255),
		LayoutOrder = 2,
		ZIndex = 3,
		Parent = v17
	})

	local parent2 = Create("Frame", {
		Size = UDim2.fromOffset(v8 and 260 or 220, 26),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		ZIndex = 3,
		Parent = v17
	})

	self.bar = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color.inset,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = parent2
	}, { Create("UIStroke", { Color = color12, Thickness = 2 }) })

	self.barFill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Color3.fromRGB(108, 195, 255),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = self.bar
	})

	self.barNumbers = xpNumbers(self.bar, v8 and 21 or 16)
	self.nextIcon = pointIcon({ -- inferred equivalent call
		Size = UDim2.fromOffset(v8 and 29 or 22, v8 and 29 or 22),
		LayoutOrder = 4,
		ZIndex = 3,
		Parent = v17
	})
	self.barText = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		TextSize = v8 and 23 or 18,
		TextColor3 = color.textDim,
		LayoutOrder = 5,
		ZIndex = 3,
		Parent = v17
	})

	self.headerRow = v17
end

local color16 = Color3.fromRGB(255, 214, 92)
function MasteryTree:createXpPass(parent)
	if not Store.passes.DoubleXp then
		return
	end

	local full = self.full
	local v17

	if full then
		v17 = v8 and 56 or 44
	else
		v17 = v8 and 73 or 56
	end

	local anchorPoint

	if full then
		anchorPoint = Vector2.zero
	else
		anchorPoint = Vector2.new(1, 0)
	end

	local position

	if full then
		position = UDim2.new()
	else
		position = UDim2.new(1, -12, 0, 12)
	end

	local v18 = Create("TextButton", {
		AnchorPoint = anchorPoint,
		Position = position,
		LayoutOrder = 5,
		Size = UDim2.fromOffset(0, v17),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(14, 12, 24),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 50,
		Parent = parent
	}, {
		Create("UIStroke", { Color = color16, Thickness = 2, Transparency = 0.2 }),
		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, full and 6 or 8)
		}),
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, full and 8 or 10),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	self.xpCard = v18
	local v19

	if full then
		v19 = v17 - 12
	else
		v19 = v8 and 49 or 38
	end

	Kit.icon(Kit.hasIcon("doubleXp") and "doubleXp" or "star", {
		Size = UDim2.fromOffset(v19, v19),
		LayoutOrder = 1,
		ZIndex = 51,
		Parent = v18
	})

	local parent2 = Create("Frame", {
		Size = UDim2.fromOffset(0, v17 - 8),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		ZIndex = 51,
		Parent = v18
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 0),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	self.xpBuyText = Kit.label({
		Size = UDim2.fromOffset(0, v8 and 34 or 26),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		TextSize = v8 and 31 or 24,
		TextColor3 = color16,
		Outline = 2,
		Text = "2x XP",
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 1,
		ZIndex = 52,
		Parent = parent2
	})

	self.xpTipText = Kit.label({
		Size = UDim2.fromOffset(0, v8 and 26 or 20),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		TextSize = v8 and 22 or 16,
		TextColor3 = Color3.fromRGB(232, 224, 248),
		Text = "Level up twice as fast",
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 2,
		ZIndex = 52,
		Parent = parent2
	})

	local buyButton = StoreCards.buyButton
	local size

	if full then
		size = UDim2.fromOffset(v8 and 128 or 104, v17 - 10)
	else
		size = UDim2.fromOffset(v8 and 156 or 120, v17 - 12)
	end

	local textSize

	if full then
		textSize = v8 and 28 or 22
	else
		textSize = v8 and 31 or 24
	end

	local iconSize

	if full then
		iconSize = v8 and 28 or 22
	else
		iconSize = v8 and 31 or 24
	end

	self.xpBuy = buyButton({
		Size = size,
		TextSize = textSize,
		IconSize = iconSize,
		LayoutOrder = 3,
		ZIndex = 52,
		Parent = v18
	}, function()
		Purchases.prompt("DoubleXp", "MasteryTree")
	end)

	v18.Activated:Connect(function()
		if self.xpBuy.root.Visible then
			Purchases.prompt("DoubleXp", "MasteryTree")
		end
	end)
	self.xpBadge = self.xpBuyText

	if full then
		self.xpTipText.Visible = false
		local shell = self.shell

		if v8 then
			shell.xpHit = ClassSelect.touchHitArea("XpHit", shell.left, function()
				if self.xpBuy.root.Visible then
					Purchases.prompt("DoubleXp", "MasteryTree")
				end
			end)
		end

		local v20 = false
		local nows = {}
		local v21 = 0
		local function refit()
			if v20 or os.clock() < v21 then
				return
			end

			v20 = true
			task.defer(function()
				v20 = false

				if not v18.Parent then
					return
				end

				local now = os.clock()
				table.insert(nows, now)

				while nows[1] and now - nows[1] > 1 do
					table.remove(nows, 1)
				end

				if #nows > 30 then
					table.clear(nows)
					v21 = now + 1
					task.delay(1.05, function()
						if v18.Parent then
							self:fitHeaderRow()
							self:placeXpHit()
						end
					end)
				else
					self:fitHeaderRow()
					self:placeXpHit()
				end
			end)
		end

		for _, v22 in {
			v18:GetPropertyChangedSignal("AbsoluteSize"),
			v18:GetPropertyChangedSignal("AbsolutePosition"),
			self.levelText:GetPropertyChangedSignal("AbsoluteSize"),
			self.barText:GetPropertyChangedSignal("AbsoluteSize"),
			shell.title:GetPropertyChangedSignal("AbsoluteSize")
		} do
			table.insert(self.lobbyView.connections, v22:Connect(refit))
		end
	end

	self:refreshXpPass()
end

function MasteryTree:refreshXpPass()
	if not self.xpBuy then
		return
	end

	local passes = self.profile and self.profile.passes
	local v17

	if passes == nil then
		v17 = false
	else
		v17 = passes.DoubleXp == true
	end

	self.xpBuy.root.Visible = not v17
	self.xpBuy.setText(withCommas(Purchases.price("DoubleXp")))
	self.xpBuyText.Text = v17 and (self.full and "2x XP on" or "2x XP is on") or "2x XP"

	if self.shell and self.shell.xpHit then
		self.shell.xpHit.Visible = not v17
	end

	self.xpTipText.Text = v17 and "Mastery and Camp XP x2" or "Level up twice as fast"
	self.xpCard.Active = not v17
end

function MasteryTree:toggleClassPicker()
	if self.picker then
		self:closeClassPicker()
		return
	end

	local v17 = {}

	for k in self.profile.classes or {} do
		if Mastery.treeOf(k) and Classes[k] then
			table.insert(v17, k)
		end
	end

	table.sort(v17, function(a, b): boolean
		return Classes[a].order < Classes[b].order
	end)
	local v18 = v8 and 68 or 52
	local v19 = #v17 * (v18 + 6) + 12
	local v20

	if self.full then
		local scale = self.shell.leftScale.Scale
		v20 = math.min(
			v19,
			(math.floor((self.shell.root.AbsoluteSize.Y - (self.shell.left.Position.Y.Offset + 72 * scale) - 8) / scale))
		)
	else
		v20 = v19
	end

	local v21 = self.full and "ScrollingFrame" or "Frame"
	local position

	if self.full then
		position = UDim2.fromOffset(108, 72)
	else
		position = UDim2.fromOffset(60, 52)
	end

	local scrollingFrame = Create(v21, {
		Position = position,
		Size = UDim2.fromOffset(v8 and 364 or 280, v20),
		BackgroundColor3 = color.panelEdge,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ZIndex = 60,
		Parent = self.shop.window.root
	}, {
		Create("UIStroke", { Color = color12, Thickness = 3 }),
		Create("UIPadding", {
			PaddingTop = UDim.new(0, 6),
			PaddingBottom = UDim.new(0, 6),
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6)
		}),
		Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	})

	scrollingFrame.Active = true

	if scrollingFrame:IsA("ScrollingFrame") then
		scrollingFrame.CanvasSize = UDim2.fromOffset(0, v19)
		scrollingFrame.ScrollingDirection = Enum.ScrollingDirection.Y
		scrollingFrame.ScrollBarThickness = v20 < v19 and 6 or 0
	end

	self.picker = scrollingFrame

	self.pickerPad = Gamepad.register(scrollingFrame, {
		priority = 20,
		back = function()
			self:closeClassPicker()
		end
	})

	for k, v22 in v17 do
		local button = Kit.button({
			Size = UDim2.new(1, 0, 0, v18),
			Kind = v22 == self.classId and "primary" or "secondary",
			Icon = Classes[v22].emblem,
			IconSize = v8 and 42 or 32,
			Text = Classes[v22].name,
			TextSize = v8 and 26 or 20,
			LayoutOrder = k,
			ZIndex = 61,
			OnClick = function()
				self:closeClassPicker()

				if v22 ~= self.classId then
					self:open(v22)
				end
			end,
			Parent = scrollingFrame
		})

		button.root.ZIndex = 61
	end
end

function MasteryTree:closeClassPicker()
	if self.pickerPad then
		self.pickerPad()
		self.pickerPad = nil
	end

	if self.picker then
		self.picker:Destroy()
		self.picker = nil
	end
end

function MasteryTree:createBoard(parent)
	local v17 = Create("Frame", {
		Position = UDim2.fromOffset(20, 14),
		Size = UDim2.fromOffset(v, v2),
		BackgroundColor3 = Color3.fromRGB(14, 10, 24),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		Parent = parent
	}, { Create("UIStroke", { Color = color12, Thickness = 3 }) })

	self.view = v17

	if self.full then
		v17.BackgroundTransparency = 1
		v17.ZIndex = 10
		v17:FindFirstChildOfClass("UIStroke"):Destroy()
		self.shell.viewScale = Create("UIScale", { Parent = v17 })
	else
		glow(v17, v / 2, v2 * 0.8, v * 1.6, Color3.fromRGB(60, 40, 110), 0.45, 1)
	end

	local v18 = Create("Frame", {
		Size = UDim2.fromOffset(2600, 2400),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = v17
	})

	self.board = v18
	self.boardScale = Create("UIScale", { Scale = self.zoom, Parent = v18 })

	local v19 = 7
	local function rnd() -- 3 equivalent calls inferred from this helper
		v19 = v19 * 16807 % 2147483647
		return v19 / 2147483647
	end

	for _ = 1, 140 do
		local v20 = rnd() -- inferred equivalent call
		local v21 = {
			Position = UDim2.fromOffset(math.floor(rnd() * 2600 / 3) * 3, math.floor(rnd() * 2400 / 3) * 3), -- inferred equivalent call
			Size = UDim2.fromOffset(3, 3),
			BackgroundColor3 = 0,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = 0
		}
		local color17

		if v20 > 0.85 then
			color17 = Color3.fromRGB(185, 168, 255)
		elseif v20 > 0.5 then
			color17 = Color3.fromRGB(74, 60, 110)
		else
			color17 = Color3.fromRGB(44, 36, 64)
		end

		v21.BackgroundColor3 = color17

		v21.Parent = v18
		Create("Frame", v21)
	end

	self.layer = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = v18
	})

	self.fxLayer = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 40,
		Parent = v18
	})
	self.hint = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, (v8 and 73 or 56) + 12 + 8),
		Size = UDim2.fromOffset(0, v8 and 39 or 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = color12,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ZIndex = 50,
		Parent = v17
	}, { Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }) })

	self.hintText = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		TextSize = v8 and 23 or 18,
		TextColor3 = color.textDim,
		ZIndex = 51,
		Text = v8 and "Drag to look around · pinch to zoom" or "Drag to look around · wheel to zoom",
		Parent = self.hint
	})

	self.markerLayer = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 45,
		Parent = v17
	})

	local parent2 = if self.full then self.shell.host else v17
	local inset = Kit.inset
	local anchorPoint

	if self.full then
		anchorPoint = Vector2.new(0, 1)
	end

	local position

	if self.full then
		position = UDim2.new(0, 0, 1, -self.shell.stack)
	else
		position = UDim2.fromOffset(12, 12)
	end

	self.pointsChip = inset({
		AnchorPoint = anchorPoint,
		Position = position,
		Size = UDim2.fromOffset(v5, v8 and 73 or 56),
		ZIndex = 50,
		Parent = parent2
	})
	self.pointsGlow = glow(parent2, v5 / 2 + 12, (v8 and 36 or 28) + 12, v5 * 1.5, color8, 0, 49)

	if self.full then
		self.pointsGlow.Visible = false
	end

	local parent3 = Create(
		"Frame",
		{
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 51,
			Parent = self.pointsChip
		},
		{ Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) }
	)

	self.pointsIcon = pointIcon({ -- inferred equivalent call
		Size = UDim2.fromOffset(v8 and 47 or 36, v8 and 47 or 36),
		LayoutOrder = 1,
		ZIndex = 52,
		Parent = parent3
	})
	self.pointsPulse = Create("UIScale", { Parent = self.pointsIcon })
	self.pointsNumber = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		TextSize = v8 and 44 or 34,
		Outline = 2,
		LayoutOrder = 2,
		ZIndex = 52,
		Parent = parent3
	})

	self.pointsWord = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		TextSize = v8 and 23 or 18,
		TextColor3 = color.textDim,
		LayoutOrder = 3,
		ZIndex = 52,
		Parent = parent3
	})

	if self.full then
		v17 = self.headerRow
	end

	self:createXpPass(v17)
end

function MasteryTree:createPanel(parent)
	local full = self.full
	local parent2

	if full then
		parent2 = self.shell.host
	else
		parent2 = Create("Frame", {
			Name = "Panel",
			Position = UDim2.fromOffset(v3, 14),
			Size = UDim2.fromOffset(v4, v2),
			BackgroundTransparency = 1,
			Parent = parent
		})
	end

	local v17 = if full then self.shell.cols.width else v4
	local v18 = v8 and 73 or 56
	local v19

	if full then
		v19 = Create("Frame", {
			Position = UDim2.fromOffset(0, 2),
			Size = UDim2.fromOffset(96, 96),
			BackgroundTransparency = 1,
			Parent = parent2
		})
	elseif PixelUi.on() then
		v19 = PixelUi.image("ui_card", {
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(120, 120),
			Parent = parent2
		})
	else
		v19 = Kit.inset({
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(120, 120),
			Parent = parent2
		})
	end

	self.panelBox = v19
	local icon = Kit.icon
	local v20 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = 0,
		Parent = 0
	}
	local size

	if full then
		size = UDim2.fromOffset(92, 92)
	else
		size = UDim2.fromOffset(78, 78)
	end

	v20.Size = size
	v20.Parent = v19
	self.panelIcon = icon("classSurvivor", v20)

	local v21 = (full and 108 or 134) + 0
	local v22 = v17 - (v21 - 0)
	local parent3

	if full then
		parent3 = Create(
			"Frame",
			{
				Position = UDim2.fromOffset(v21, 58),
				Size = UDim2.fromOffset(v22, 34),
				BackgroundTransparency = 1,
				Parent = parent2
			},
			{ Create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 6),
					SortOrder = Enum.SortOrder.LayoutOrder
				}) }
		)
	else
		parent3 = nil
	end

	local v23 = {
		Position = UDim2.fromOffset(v21, 2),
		Size = 0,
		AutomaticSize = 0,
		BackgroundColor3 = 0,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		Parent = 0
	}
	local size2

	if full then
		size2 = UDim2.fromScale(0, 1)
	else
		size2 = UDim2.fromOffset(0, v8 and 34 or 26)
	end

	v23.Size = size2
	v23.AutomaticSize = Enum.AutomaticSize.X
	v23.BackgroundColor3 = v13.big
	v23.BackgroundTransparency = full and 1 or 0

	v23.Parent = parent3 or parent2
	self.kindChip = Create("Frame", v23)

	if not full then
		Create("UIStroke", { Color = color12, Thickness = 2, Parent = self.kindChip })
		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
			Parent = self.kindChip
		})
	end

	self.kindText = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		TextSize = v8 and 27 or full and 19 or 16,
		Outline = full and 1.5 or nil,
		Parent = self.kindChip
	})

	if full then
		Kit.label({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.heavy,
			Text = "·",
			TextSize = v8 and 27 or 19,
			TextColor3 = color.textDim,
			LayoutOrder = 2,
			Parent = parent3
		})
	end

	local label = Kit.label
	local v24 = {
		Position = UDim2.fromOffset(v21, full and 0 or v8 and 44 or 34),
		Size = UDim2.fromOffset(v22, full and 58 or v8 and 50 or 56),
		FontFace = 0,
		TextSize = 0,
		Fit = 0,
		TextWrapped = 0,
		Outline = 0,
		TextColor3 = 0,
		TextXAlignment = 0,
		TextYAlignment = 0,
		Parent = 0
	}
	local fontFace = if full then font.display else font.heavy
	v24.FontFace = fontFace
	local textSize2

	if full then
		textSize2 = v8 and 46 or 38
	else
		textSize2 = v8 and 34 or 26
	end

	v24.TextSize = textSize2
	v24.Fit = full and 22 or 16
	v24.TextWrapped = not full
	v24.Outline = full and 3 or nil
	local textColor2

	if full then
		textColor2 = Color3.fromRGB(255, 214, 92)
	end

	v24.TextColor3 = textColor2
	v24.TextXAlignment = Enum.TextXAlignment.Left
	local textYAlignment

	if full then
		textYAlignment = Enum.TextYAlignment.Center
	else
		textYAlignment = Enum.TextYAlignment.Top
	end

	v24.TextYAlignment = textYAlignment
	v24.Parent = parent2
	self.nodeName = label(v24)

	local label2 = Kit.label
	local v25 = {
		Position = UDim2.fromOffset(v21, 92),
		Size = 0,
		AutomaticSize = 0,
		FontFace = 0,
		TextSize = 0,
		Fit = 0,
		Outline = 0,
		TextXAlignment = 0,
		LayoutOrder = 3,
		Parent = 0
	}
	local size3

	if full then
		size3 = UDim2.fromScale(0, 1)
	else
		size3 = UDim2.fromOffset(v22, 28)
	end

	v25.Size = size3
	local automaticSize

	if full then
		automaticSize = Enum.AutomaticSize.X
	end

	v25.AutomaticSize = automaticSize
	v25.FontFace = font.bold
	v25.TextSize = v8 and 25 or 19
	v25.Fit = not full and 13 or nil
	v25.Outline = full and 1.5 or nil
	v25.TextXAlignment = Enum.TextXAlignment.Left

	v25.Parent = parent3 or parent2
	self.branchText = label2(v25)

	if parent3 then
		self.pickDot = Kit.label({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.heavy,
			Text = "·",
			TextSize = v8 and 27 or 19,
			TextColor3 = color.textDim,
			LayoutOrder = 4,
			Visible = false,
			Parent = parent3
		})

		self.pickText = Kit.label({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.heavy,
			Text = "",
			TextSize = v8 and 27 or 19,
			Outline = 1.5,
			LayoutOrder = 5,
			Visible = false,
			Parent = parent3
		})

		local uiListLayout = parent3:FindFirstChildOfClass("UIListLayout")
		local metaFit = Create("UIScale", { Parent = parent3 })
		local function fitMeta()
			local x = parent3.AbsoluteSize.X
			local x2 = uiListLayout.AbsoluteContentSize.X

			if x > 0 and x2 > 0 then
				local scale = math.floor(x / x2 * 100) / 100

				if scale < 1 and scale < metaFit.Scale - 0.005 then
					metaFit.Scale = scale
				end
			end
		end
		uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitMeta)
		parent3:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitMeta)
		self.metaFit = metaFit
	end

	local v26 = full and 110 or 134
	local v27

	if full then
		v27 = self.shell.stack + v18 + 8
	else
		v27 = (v8 and 60 or 46) + 10 + (v8 and 114 or 88) + 8
	end

	local parent4 = Create("Frame", {
		Position = UDim2.fromOffset(0, v26),
		Size = UDim2.new(0, v17, 1, -(v27 + v26)),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = parent2
	}, { Create("UIListLayout", {
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local function lineLabel(layoutOrder: number, textSize: number, textColor: Color3)
		local label3 = Kit.label
		local v28 = {
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			FontFace = font.bold,
			TextSize = 0,
			TextWrapped = true,
			TextColor3 = 0,
			Outline = 0,
			TextXAlignment = 0,
			LayoutOrder = 0,
			Parent = 0
		}
		textSize = T(textSize) -- inferred equivalent call
		v28.TextSize = textSize

		v28.TextColor3 = textColor
		v28.Outline = full and 1.5 or nil
		v28.TextXAlignment = Enum.TextXAlignment.Left
		v28.LayoutOrder = layoutOrder
		v28.Parent = parent4
		return label3(v28)
	end

	self.descText = lineLabel(1, 22, color2)
	self.effectText = lineLabel(2, 20, Color3.fromRGB(120, 235, 130))
	self.weakText = lineLabel(3, 19, Color3.fromRGB(255, 160, 80))
	self.noteText = lineLabel(4, 18, color.textDim)
	self.revealText = lineLabel(5, 18, color15:Lerp(color2, 0.3))
	local cols

	if full then
		cols = self.shell.cols
	end

	local v28

	if cols then
		v28 = cols.smallH
	else
		v28 = v8 and 60 or 46
	end

	local v29

	if cols then
		v29 = cols.bigH
	else
		v29 = v8 and 81 or 62
	end

	local v30 = not full and 0 or -(v29 + 10)
	local v31 = full and 0 or -(v28 + 10)
	local v32 = (v17 - 10) / 2
	self.autoButton = Kit.button({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, v30),
		Size = UDim2.fromOffset(v32, v28),
		Kind = "secondary",
		Text = "Auto",
		TextSize = v8 and 26 or 20,
		OnClick = function()
			self.lobbyView:masteryRequest("Auto", self.classId)
		end,
		Parent = parent2
	})

	self.resetButton = Kit.button({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0 + v32 + 10, 1, v30),
		Size = UDim2.fromOffset(v32, v28),
		Kind = "secondary",
		Text = "Reset",
		TextSize = v8 and 26 or 20,
		OnClick = function()
			self:onReset()
		end,
		Parent = parent2
	})

	local v47 = not full and 0 or v5 + 0 + 10
	local v48

	if full then
		v48 = -(self.shell.stack + v18)
	else
		v48 = v31 - (v8 and 114 or 88)
	end

	local v49 = not full and (v8 and 31 or 24) or v18
	self.reasonBase = {
		x = v47,
		y = v48,
		w = v17 - (v47 - 0),
		h = v49
	}
	local v53

	if full then
		v53 = v48 + math.floor((v18 - (v8 and 29 or 22)) / 2)
	else
		v53 = v48
	end

	self.reasonIcon = pointIcon({ -- inferred equivalent call
		Position = UDim2.new(0, v47, 1, v53),
		Size = UDim2.fromOffset(v8 and 29 or 22, v8 and 29 or 22),
		Parent = parent2
	})

	self.reasonText = Kit.label({
		Position = UDim2.new(0, v47, 1, v48),
		Size = UDim2.fromOffset(v17 - (v47 - 0), v49),
		FontFace = font.heavy,
		TextSize = v8 and 25 or 19,
		Fit = full and 16 or 11,
		TextWrapped = full,
		Outline = 1.5,
		TextColor3 = color9,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent2
	})
	local v54 = v8 and 104 or 80
	local v60

	if full then
		v60 = -(self.shell.stack + v18 + 10 + v54)
	else
		v60 = v31 - (v8 and 81 or 62) - 12 - v54
	end

	self.lockCard = Create("Frame", {
		Position = UDim2.new(0, 0, 1, v60),
		Size = UDim2.fromOffset(v17, v54),
		BackgroundColor3 = Color3.fromRGB(14, 12, 24),
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 4,
		Parent = parent2
	}, { Create("UIStroke", { Color = color11, Thickness = 2, Transparency = 0.4 }) })

	self.lockTitle = Kit.label({
		Position = UDim2.fromOffset(12, v8 and 10 or 8),
		Size = UDim2.new(1, -24, 0, v8 and 29 or 22),
		FontFace = font.heavy,
		TextSize = v8 and 21 or 16,
		Fit = 11,
		TextColor3 = color11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = self.lockCard
	})

	self.lockPips = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, v8 and 10 or 8),
		Size = UDim2.fromOffset(0, v8 and 26 or 20),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = self.lockCard
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	self.lockLine = Kit.label({
		Position = UDim2.fromOffset(12, v8 and 47 or 36),
		Size = UDim2.new(1, -24, 0, v8 and 47 or 36),
		FontFace = font.bold,
		TextSize = v8 and 22 or 17,
		Fit = 11,
		TextWrapped = true,
		TextColor3 = Color3.fromRGB(232, 224, 248),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = self.lockCard
	})

	self.learnButton = Kit.button({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, v31),
		Size = UDim2.fromOffset(v17, v29),
		Kind = "primary",
		Text = "LEARN",
		TextSize = full and (v8 and 47 or 36) or 30,
		OnClick = function()
			self:onLearn()
		end,
		Parent = parent2
	})

	if full then
		self.learnButton.label.FontFace = font.display
	end

	self.learnButton.face.SelectionOrder = -5
	Kit.keyBadge(nil, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(v8 and 44 or 34, v8 and 44 or 34),
		ZIndex = 9,
		Parent = self.learnButton.face
	}, ButtonX, true)

	self.costChip = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(0, v8 and 52 or 40),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = color12,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = self.learnButton.face
	}, {
		Create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 8) }),
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	pointIcon({ -- inferred equivalent call
		Size = UDim2.fromOffset(v8 and 36 or 28, v8 and 36 or 28),
		LayoutOrder = 1,
		ZIndex = 9,
		Parent = self.costChip
	})
	self.costText = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		TextSize = v8 and 34 or 26,
		Outline = 2,
		LayoutOrder = 2,
		ZIndex = 9,
		Parent = self.costChip
	})
end

function MasteryTree:bindInput()
	local connections = self.lobbyView.connections

	table.insert(connections, {
		Disconnect = InputMode.onPress(function(p, flag: boolean)
			if not (flag and self:isOpen()) or p ~= ButtonX and p ~= Enum.KeyCode.ButtonR2 or self.picker then
				return
			end

			local v17 = self.nodeViews and self.nodeViews[self.selected or ""]
			local selectedObject = GuiService.SelectedObject

			if not v17 or selectedObject ~= v17.button and selectedObject ~= self.learnButton.face then
				return
			end

			if self.learnButton.root.Visible and self.learnButton.enabled ~= false then
				Sounds.play("UIClick")
				self:onLearn()
			end
		end)
	})
	local function inView(p): boolean
		local absolutePosition = self.view.AbsolutePosition
		local absoluteSize = self.view.AbsoluteSize

		if
			p.X < absolutePosition.X
			or p.Y < absolutePosition.Y
			or p.X > absolutePosition.X + absoluteSize.X
			or p.Y > absolutePosition.Y + absoluteSize.Y
		then
			return false
		end

		if not self.full then
			return true
		end

		local shell = self.shell

		for _, v17 in {
			shell.panel,
			shell.backHit or shell.back.root,
			shell.title,
			shell.closeHit or shell.close.root,
			shell.xpHit or shell.close.root,
			self.xpCard,
			self.picker
		} do
			if not (v17 and v17.Visible) then
				continue
			end

			local absolutePosition2 = v17.AbsolutePosition
			local absoluteSize2 = v17.AbsoluteSize

			if
				p.X >= absolutePosition2.X
				and p.Y >= absolutePosition2.Y
				and p.X <= absolutePosition2.X + absoluteSize2.X
				and p.Y <= absolutePosition2.Y + absoluteSize2.Y
			then
				return false
			end
		end

		return true
	end

	local function designScale() -- 3 equivalent calls inferred from this helper
		return (math.max(0.01, self.view.AbsoluteSize.X / v))
	end

	table.insert(connections, UserInputService.InputBegan:Connect(function(input)
		if not self:isOpen() then
			return
		end

		local userInputType = input.UserInputType

		if
			userInputType ~= Enum.UserInputType.MouseButton1 and userInputType ~= Enum.UserInputType.Touch
			or (self.drag or not inView(input.Position))
		then
			return
		end

		self.drag = { input = input, start = input.Position, last = input.Position, moved = false }
	end))

	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		if not self:isOpen() then
			return
		end

		local userInputType = input.UserInputType

		if userInputType == Enum.UserInputType.MouseWheel then
			if inView(input.Position) then
				local v17 = designScale() -- inferred equivalent call
				local absolutePosition = self.view.AbsolutePosition
				local v18 = Vector2.new(input.Position.X - absolutePosition.X, input.Position.Y - absolutePosition.Y) / v17
				self:zoomAt(input.Position.Z > 0 and 1.12 or 0.8928571428571428, v18)
			end
		else
			local drag = self.drag

			if
				not drag
				or (userInputType ~= Enum.UserInputType.MouseMovement or drag.input.UserInputType ~= Enum.UserInputType.MouseButton1)
				and input ~= drag.input
			then
				return
			end

			local v17 = input.Position - drag.last
			drag.last = input.Position

			if not drag.moved and (input.Position - drag.start).Magnitude > 8 then
				drag.moved = true
				self.hint.Visible = false
			end

			if drag.moved then
				self:pan(Vector2.new(v17.X, v17.Y) / designScale()) -- inferred equivalent call
			end
		end
	end))

	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		local drag = self.drag

		if drag and (input == drag.input or input.UserInputType == drag.input.UserInputType) then
			local dragMovedAt

			if drag.moved then
				dragMovedAt = self.time
			else
				dragMovedAt = self.dragMovedAt
			end

			self.dragMovedAt = dragMovedAt
			self.drag = nil
		end
	end))

	table.insert(connections, UserInputService.TouchPinch:Connect(function(list, p, _, p2)
		if not self:isOpen() or #list < 2 then
			return
		end

		if p2 == Enum.UserInputState.Begin then
			self.pinchZoom = self.zoom
			self.drag = nil
		else
			if not self.pinchZoom then
				return
			end

			local midpoint = (list[1] + list[2]) / 2

			if not inView(midpoint) then
				return
			end

			local v17 = (midpoint - self.view.AbsolutePosition) / designScale() -- inferred equivalent call
			self:zoomAt(self.pinchZoom * p / self.zoom, v17)

			if p2 == Enum.UserInputState.End then
				self.pinchZoom = nil
			end
		end
	end))
end

function MasteryTree:applyCamera()
	local zoom = self.zoom
	local content = self.content or { left = 0, right = 2600, top = 0, bottom = 2400 }
	local freeRect, v17, v18, v19 = self:freeRect()
	local midpoint = (freeRect + v18) / 2
	local midpoint2 = (v17 + v19) / 2
	local v20 = math.clamp(self.offset.X, midpoint - content.right * zoom, midpoint - content.left * zoom)
	local v21 = math.clamp(self.offset.Y, midpoint2 - content.bottom * zoom, midpoint2 - content.top * zoom)
	self.offset = Vector2.new(v20, v21)
	self.board.Position = UDim2.fromOffset(math.round(v20), (math.round(v21)))
	self.boardScale.Scale = zoom
	self:updateMarkers()
end

function MasteryTree:pan(vector2_2: Vector2)
	self.offset += vector2_2
	self:applyCamera()
end

function MasteryTree:zoomAt(p: number, vector2_2: Vector2)
	local zoom = self.zoom
	local zoom2 = math.clamp(zoom * p, 0.3, 1.3)

	if zoom2 == zoom then
		return
	end

	local v17 = (vector2_2 - self.offset) / zoom
	self.zoom = zoom2
	self.offset = vector2_2 - v17 * zoom2
	self:applyCamera()
end

function MasteryTree:centerOn(p: number, p2: number)
	self.offset = Vector2.new(v / 2 - p * self.zoom, v2 / 2 - p2 * self.zoom)
	self:applyCamera()
end

function MasteryTree:keepInView(p: number, p2: number)
	local v17 = self.offset.X + p * self.zoom
	local v18 = self.offset.Y + p2 * self.zoom

	local freeRect, v19, v20, v21 = self:freeRect()

	if v17 < freeRect + 90 or v18 < v19 + 90 or v20 - 90 < v17 or v21 - 90 < v18 then
		self.offset = Vector2.new((freeRect + v20) / 2 - p * self.zoom, (v19 + v21) / 2 - p2 * self.zoom)
		self:applyCamera()
	end
end

function MasteryTree:entry()
	local mastery = self.profile.mastery
	local v17

	if typeof(mastery) == "table" and typeof(mastery.classes) == "table" then
		v17 = mastery.classes[self.classId]
	end

	return
		(not v17 or typeof(v17.picks) ~= "table") and {} or v17.picks,
		(not v17 or typeof(v17.seen) ~= "table") and {} or v17.seen,
		(Mastery.classSummary(self.classId, v17))
end

function MasteryTree:stateOf(data, items, p, p2: number): string
	if items[data.id] then
		return "learned"
	end

	if not Mastery.isRevealed(self.tree, data, items, p) then
		return "fog"
	end

	if data.kind == "keystone" then
		local v17 = false

		for k in items do
			local v18 = self.tree.byId[k]

			if v18 and v18.branch == data.branch and v18.row == data.row - 1 then
				v17 = true
			end
		end

		if not v17 then
			if RunService:IsStudio() and workspace:GetAttribute("MasteryHideKeystones") == true then
				return "fog"
			end

			return "far"
		end
	end

	if Mastery.canLearn(self.tree, items, p, data, p2) then
		return "open"
	end

	return "locked"
end

function MasteryTree:drawBoard()
	local layer = self.layer
	layer:ClearAllChildren()
	self.edgesInto = {}
	self.edgeFrames = {}
	table.clear(self.nodeViews)
	local tree = self.tree

	if not tree then
		return
	end

	local entry, v17, summary = self:entry()

	self.lockPicks = entry
	self.lockSeen = v17
	self.lockSpent = Mastery.spentOf(tree, entry)
	local autoPlan = Mastery.autoPlan(tree, entry, v17, summary.level)
	self.pointsLeft = summary.points
	self.nextId = autoPlan[1]
	self.plan = autoPlan
	local v18 = layoutOf(tree)
	local spots = v18.spots
	self.labels = v18.labels
	local states = {}

	for _, node in tree.nodes do
		states[node.id] = self:stateOf(node, entry, v17, summary.level)
	end

	local function shown(p: string): boolean -- 5 equivalent calls inferred from this helper
		if p == "root" then
			return true
		elseif states[p] == "fog" then
			return false
		else
			return states[p] ~= nil
		end
	end

	local function lit(p: string): boolean -- 2 equivalent calls inferred from this helper
		return p == "root" or states[p] == "learned"
	end

	local function spotOf(p: string) -- 1 equivalent call inferred from this helper
		if p == "root" then
			return { x = 1300, y = 1200, side = 0 }
		end

		return spots[p]
	end

	for _, spine in v18.spines do
		local v19 = 30 / spine.total
		local v20 = v19

		while v20 < 1 do
			local v21 = spine.at(v20)
			Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(1300 + v21.X, 1200 + v21.Y),
				Size = UDim2.fromOffset(5, 5),
				BackgroundColor3 = Color3.fromRGB(110, 92, 168),
				BackgroundTransparency = 0.45,
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = layer
			})

			v20 += v19
		end
	end

	local function remember(id: string, frame)
		if frame then
			self.edgeFrames[id] = self.edgeFrames[id] or {}
			table.insert(self.edgeFrames[id], {
				frame = frame,
				transparency = frame.BackgroundTransparency
			})
		end
	end

	for _, node in tree.nodes do
		local ids = {}

		if node.row == 1 then
			ids = { "root" }
		else
			for _, node2 in tree.nodes do
				if node2.branch == node.branch and node2.row == node.row - 1 then
					table.insert(ids, node2.id)
				end
			end
		end

		local v19 = states[node.id]

		for _, v20 in ids do
			if not (shown(v20) and shown(node.id) and v19 ~= "far") then -- inferred equivalent call
				continue
			end

			local v21 = spotOf(v20) -- inferred equivalent call
			local spot = spots[node.id]

			if lit(v20) and v19 == "learned" then -- inferred equivalent call
				local frames = {
					line(layer, v21.x, v21.y, spot.x, spot.y, 26, Color3.fromRGB(255, 138, 32), 0.35, 4),
					line(layer, v21.x, v21.y, spot.x, spot.y, 12, Color3.fromRGB(255, 176, 48), 1, 5),
					line(layer, v21.x, v21.y, spot.x, spot.y, 3, Color3.fromRGB(255, 242, 176), 1, 6)
				}

				self.edgesInto[node.id] = self.edgesInto[node.id] or {}
				table.insert(self.edgesInto[node.id], {
					frames = frames,
					ax = v21.x,
					ay = v21.y,
					bx = spot.x,
					by = spot.y
				})

				for _, v22 in frames do
					remember(node.id, v22)
				end
			else
				remember(node.id, line(layer, v21.x, v21.y, spot.x, spot.y, 18, color12, 1, 4))
				remember(node.id, line(layer, v21.x, v21.y, spot.x, spot.y, 9, Color3.fromRGB(46, 38, 69), 1, 5))

				if lit(v20) and (v19 == "next" or v19 == "open") then -- inferred equivalent call
					local v22

					if v19 == "next" then
						v22 = guide
					else
						v22 = Color3.fromRGB(200, 184, 255)
					end

					dashed(layer, v21.x, v21.y, spot.x, spot.y, 7, v22, v19 == "next" and 0.9 or 0.5, 6, 9, 9)
				end
			end
		end
	end

	self.synergyLinks = {}

	for _, v19 in synergyRoutes(tree, spots) do
		if not (shown(v19.a) and shown(v19.b)) then -- inferred equivalent call
			continue
		end

		local points = v19.points
		local frames = {}

		for i = 2, #points do
			if i % 2 ~= 0 then
				continue
			end

			local point = points[i - 1]
			local point2 = points[i]
			local v20 = line(layer, point.X, point.Y, point2.X, point2.Y, 8, color10, 1, 3)
			v20.Visible = false
			table.insert(frames, v20)
		end

		table.insert(self.synergyLinks, { a = v19.a, b = v19.b, frames = frames })
	end

	self:drawNode(layer, nil, 1300, 1200, "learned", 0)
	local idSet = {}
	local v19 = 1300
	local v20 = 1300
	local v21 = 1200
	local v22 = 1200

	for _, node in tree.nodes do
		if not shown(node.id) then -- inferred equivalent call
			continue
		end

		local spot = spots[node.id]
		self:drawNode(layer, node, spot.x, spot.y, states[node.id], spot.side)
		idSet[node.id] = true
		local label = v18.labels[node.id]
		v19 = math.min(v19, spot.x - spot.r, label.x0)
		v20 = math.max(v20, spot.x + spot.r, label.x1)
		v21 = math.min(v21, spot.y - spot.r, label.y0)
		v22 = math.max(v22, spot.y + spot.r, label.y1)
	end

	self.content = {
		left = v19 - 160,
		right = v20 + 160,
		top = v21 - 160,
		bottom = v22 + 160
	}
	self:drawMarkers(tree, spots, states)
	local visible

	if self.visibleClass == self.classId then
		visible = self.visible
	end

	local v23 = {}

	if visible then
		for k in idSet do
			if not visible[k] or self.states and self.states[k] == "far" and states[k] ~= "far" then
				table.insert(v23, k)
			end
		end
	end

	local classId = self.classId
	self.visible = idSet
	self.visibleClass = classId

	if #v23 > 0 then
		self:bloom(v23)
	end

	self.states = states
	self.picks = entry
	self.seen = v17
	self.summary = summary

	local idSet2 = {}

	for _, node in tree.nodes do
		local v24

		if idSet[node.id] then
			v24 = self:lockInfo(node)
		end

		if v24 and v24.kind == "Partner" then
			idSet2[node.id] = true
		end
	end

	local partnerLocked

	if self.lockedClass == self.classId then
		partnerLocked = self.partnerLocked
	end

	local classId2 = self.classId
	self.partnerLocked = idSet2
	self.lockedClass = classId2

	if partnerLocked then
		for k in partnerLocked do
			if not idSet2[k] and idSet[k] and not entry[k] then
				self:synergyOpened(k)
				break
			end
		end
	end

	self.guideLayer = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 25,
		Parent = layer
	})

	self:refreshSynergy()
end

function MasteryTree:lockInfo(data)
	local tree = self.tree
	local lockPicks = self.lockPicks
	local lockSpent = self.lockSpent

	if not tree or not lockPicks or not lockSpent or not data or lockPicks[data.id] then
		return nil
	end

	if not Mastery.isRevealed(tree, data, lockPicks, self.lockSeen) then
		return nil
	end

	local need = Mastery.rowGate[data.row] or 0
	local have = lockSpent[data.branch] or 0

	if have < need then
		return { kind = "Row", branch = data.branch, have = have, need = need }
	end

	if data.partner then
		local have2 = lockSpent[data.partner] or 0

		if have2 < Mastery.synergyPartnerMin then
			return {
				kind = "Partner",
				branch = data.partner,
				have = have2,
				need = Mastery.synergyPartnerMin
			}
		end
	end

	return nil
end

function MasteryTree:lockTarget(p)
	local tree = self.tree
	local picks = self.picks
	local seen = self.seen
	local summary = self.summary

	if not (tree and picks and summary) then
		return nil
	end

	local v17 = nil
	local v18 = false

	for _, node in tree.nodes do
		if
			node.branch ~= p.branch
			or picks[node.id]
			or node.kind == "keystone"
			or not (self.visible or {})[node.id]
		then
			continue
		end

		local v19 = Mastery.canLearn(tree, picks, seen, node, summary.level) == true

		if not (v17 == nil or v19 and not v18 or v19 == v18 and node.row < v17.row) then
			continue
		end

		v18 = v19
		v17 = node
	end

	return v17
end

function MasteryTree:refreshGuide()
	local guideLayer = self.guideLayer

	if not (guideLayer and guideLayer.Parent) then
		return
	end

	guideLayer:ClearAllChildren()
	self.guideTargetId = nil
	local v17 = self.tree and self.selected and self.tree.byId[self.selected]
	local v18 = v17 and self.states

	if v18 then
		if self.states[v17.id] == "far" then
			v18 = false
		else
			v18 = self:lockInfo(v17)
		end
	end

	if not v18 then
		return
	end

	local v19 = self:lockTarget(v18)
	local nodeView = self.nodeViews[v17.id]
	local v20 = v19 and self.nodeViews[v19.id]

	if not (nodeView and v20) then
		return
	end

	self.guideTargetId = v19.id
	local v21 = v20.x - nodeView.x
	local v22 = v20.y - nodeView.y
	local v23 = math.sqrt(v21 * v21 + v22 * v22)

	if nodeView.r + v20.r + 20 < v23 then
		local v24 = v21 / v23
		local v25 = v22 / v23

		local function crossing(data)
			if not data then
				return nil
			end

			local maxValue = -1e999
			local minValue = 1e999

			for _, v26 in {
				{
					nodeView.x,
					v24,
					data.x0 - 4,
					data.x1 + 4
				},
				{
					nodeView.y,
					v25,
					data.y0 - 4,
					data.y1 + 4
				}
			} do
				local v27 = v26[1]
				local v28 = v26[2]
				local v29 = v26[3]
				local v30 = v26[4]

				if math.abs(v28) < 1e-6 then
					if v27 < v29 or v30 < v27 then
						return nil
					end
				else
					local v31 = (v29 - v27) / v28
					local v32 = (v30 - v27) / v28
					maxValue = math.max(maxValue, (math.min(v31, v32)))
					minValue = math.min(minValue, (math.max(v31, v32)))
				end
			end

			if maxValue <= minValue and minValue > 0 and maxValue < v23 then
				return { maxValue, minValue }
			end

			return nil
		end

		local v26 = nodeView.r + 8
		local v27 = v23 - (v20.r + 14)
		local v28 = crossing(self.labels and self.labels[v17.id])

		if v28 then
			v26 = math.max(v26, v28[2] + 6)
		end

		local v29 = crossing(self.labels and self.labels[v19.id])

		if v29 then
			v27 = math.min(v27, v29[1] - 6)
		end

		if v27 - v26 < 20 then
			v26 = nodeView.r + 8
			v27 = v23 - (v20.r + 14)
		end

		dashed(
			guideLayer,
			nodeView.x + v24 * v26,
			nodeView.y + v25 * v26,
			nodeView.x + v24 * v27,
			nodeView.y + v25 * v27,
			6,
			guide,
			0.9,
			25,
			14,
			10
		)
	end

	glow(guideLayer, v20.x, v20.y, v20.r * 3.2, guide, 0.22, 25)
	Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v20.x, v20.y),
		Size = UDim2.fromOffset(v20.r * 2 + 18, v20.r * 2 + 18),
		BackgroundTransparency = 1,
		ZIndex = 40,
		Parent = guideLayer
	}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }), Create("UIStroke", {
			Color = guide,
			Thickness = 5
		}) })

	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(v20.x, v20.y - v20.r - 14),
		Size = UDim2.fromOffset(0, v8 and 36 or 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(16, 110, 58),
		BorderSizePixel = 0,
		ZIndex = 41,
		Parent = guideLayer
	}, {
		Create("UIStroke", { Color = color12, Thickness = 2 }),
		Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
	})

	Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		TextSize = v8 and 23 or 18,
		Outline = 1.5,
		Text = "Start here",
		ZIndex = 42,
		Parent = parent
	})
end

function MasteryTree:synergyOpened(p: string)
	local v17 = self.tree and self.tree.byId[p]
	task.delay(0.65, function()
		local nodeView = self.nodeViews[p]

		if not (nodeView and self:isOpen()) then
			return
		end

		self:keepInView(nodeView.x, nodeView.y)
		self:flare(nodeView.x, nodeView.y, nodeView.r * 2, 3.5, color10, 0.85, 0.6)
		self:ring(nodeView.x, nodeView.y, nodeView.r, nodeView.r * 3, 6, color10, 0.55)
		self:sparks(nodeView.x, nodeView.y, 12, nodeView.r * 3, { color10, color2 }, 0.55)
		Kit.popIn(nodeView.scale)
		self:bannerText("SYNERGY UNLOCKED!", color10, 1.2)
		Sounds.play(Sounds.has("CardCombo") and "CardCombo" or "CardShineEpic", 0.8)

		if v17 and self.selected ~= p then
			self:select(p)
		end
	end)
end

function MasteryTree:drawMarkers(p, p2, p3)
	self.markerLayer:ClearAllChildren()
	self.markers = {}

	for _, node in p.nodes do
		if not (node.kind == "keystone" and p3[node.id] ~= "fog") then
			continue
		end

		local v17 = p2[node.id]
		local v18 = Create("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(v7, v7),
			BackgroundColor3 = color12,
			BackgroundTransparency = 0.25,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 46,
			Parent = self.markerLayer
		}, {
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
			Create("UIStroke", { Color = color14, Thickness = 2, Transparency = 0.4 })
		})

		local v19 = p3[node.id] == "far"
		local icon = Kit.icon
		local v20

		if v19 then
			v20 = "mastery_hidden"
		else
			local classId = self.classId
			local id = node.id
			v20 = `mastery_{classId}_{id}`

			if not PixelUi.sprite(`icon_{v20}`) then
				v20 = `mastery_{id}`
			end
		end

		local v21 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(v7 - (v8 and 21 or 16), v7 - (v8 and 21 or 16)),
			ImageColor3 = 0,
			ZIndex = 47,
			Parent = 0
		}
		local imageColor = if v19 then color7 else color2
		v21.ImageColor3 = imageColor

		v21.Parent = v18
		icon(v20, v21)

		Kit.label({
			Visible = not v19,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 1, 2),
			Size = UDim2.fromOffset(0, v8 and 26 or 20),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.heavy,
			TextSize = v8 and 20 or 15,
			TextColor3 = Color3.fromRGB(214, 176, 92),
			Outline = 1.5,
			Text = node.short,
			ZIndex = 47,
			Parent = v18
		})

		v18.Activated:Connect(function()
			self:panTo(v17.x, v17.y, 0.6)
			self:select(node.id)
		end)
		local width

		if v19 then
			width = v7
		else
			width = math.max(v7, #node.short * (v8 and 20 or 15) * 0.62 + 10)
		end

		table.insert(self.markers, {
			button = v18,
			x = v17.x,
			y = v17.y,
			r = v17.r,
			width = width
		})
	end

	self:updateMarkers()
end

function MasteryTree:updateMarkers()
	local v17 = v7 / 2
	local v18 = v17 + 6
	local freeRect, v19, v20, v21 = self:freeRect()
	local vector2_2 = Vector2.new((freeRect + v20) / 2, (v19 + v21) / 2)
	local v22 = (v8 and 73 or 56) + 12 + 10 - 10

	local v23 = {}

	for _, marker in self.markers or {} do
		local vector2_3 = Vector2.new(self.offset.X + marker.x * self.zoom, self.offset.Y + marker.y * self.zoom)
		local v24 = marker.r * self.zoom
		local x = vector2_3.X
		local v25

		if freeRect - v24 < x then
			local y = vector2_3.Y

			if v19 - v24 < y and vector2_3.X < v20 + v24 then
				v25 = vector2_3.Y < v21 + v24
			else
				v25 = false
			end
		else
			v25 = false
		end

		marker.button.Visible = not v25

		if v25 then
			continue
		end

		local v26 = vector2_3 - vector2_2
		local v27 = v26.X == 0 and 1e999 or ((v20 - freeRect) / 2 - v18) / math.abs(v26.X)
		local v28 = v26.Y == 0 and 1e999 or ((v21 - v19) / 2 - v18 - (v8 and 18 or 14)) / math.abs(v26.Y)
		local v29 = vector2_2 + v26 * math.min(v27, v28)
		local v30

		if v27 < v28 then
			v30 = v26.X < 0 and "L" or "R"
		else
			v30 = v26.Y < 0 and "T" or "B"
		end

		v23[v30] = v23[v30] or {}
		table.insert(v23[v30], { p = v29, marker = marker })
	end

	local v24 = v7 + (v8 and 34 or 26)

	for k, list in v23 do
		local v25 = k == "L" or k == "R"
		local function along(p) -- 3 equivalent calls inferred from this helper
			return if v25 then p.p.Y else p.p.X
		end

		table.sort(list, function(a, b): boolean
			return along(a) < along(b) -- inferred equivalent call
		end)

		local v26 = self.xpCard ~= nil
		local v27

		if self.full then
			local v28 = if v25 then v19 else freeRect
			v27 = v28 + v18
		elseif v25 and (k == "L" or k == "R" and v26) then
			v27 = v22 + v17
		else
			v27 = v18
		end

		local v28 = if v25 then v21 else v20
		local v29 = v28 - v18

		if k == "T" and not self.full then
			v27 = math.max(v27, v5 + 12 + v17 + 8)

			if v26 then
				v29 = math.min(v29, v - 12 - v6 - v17 - 8)
			end
		end

		if self.full and not v25 then
			v27 = freeRect + list[1].marker.width / 2 + 4
			v29 = v20 - list[#list].marker.width / 2 - 4
		end

		local function spacing(p, p2) -- 2 equivalent calls inferred from this helper
			if v25 then
				return v24
			end

			return (p.marker.width + p2.marker.width) / 2 + (v8 and 10 or 8)
		end

		local v30 = {}

		for k2, item in list do
			local v31 = math.max(along(item), v27) -- inferred equivalent call

			if k2 > 1 then
				local v32 = v30[k2 - 1]
				v31 = math.max(v31, v32 + spacing(list[k2 - 1], item)) -- inferred equivalent call
			end

			v30[k2] = v31
		end

		for i = #list, 1, -1 do
			local v31 = v30[i]
			local v32

			if i < #list then
				v32 = v30[i + 1] - spacing(list[i], list[i + 1]) -- inferred equivalent call
			else
				v32 = v29
			end

			v30[i] = math.min(v31, v32)
		end

		for k2, item in list do
			local vector2_3

			if v25 then
				vector2_3 = Vector2.new(item.p.X, v30[k2])
			else
				vector2_3 = Vector2.new(v30[k2], item.p.Y)
			end

			if self.full and v25 then
				local v31 = item.marker.width / 2 + 4
				vector2_3 = Vector2.new(
					math.clamp(vector2_3.X, freeRect + v31, (math.max(freeRect + v31, v20 - v31))),
					vector2_3.Y
				)
			end

			item.marker.button.Position = UDim2.fromOffset(math.round(vector2_3.X), (math.round(vector2_3.Y)))
		end
	end
end

function MasteryTree:fitVisible()
	local tree = self.tree

	if not tree then
		return
	end

	local v17 = layoutOf(tree)

	local function add(state, k: string, flag: boolean) -- 1 equivalent call inferred from this helper
		local spot = v17.spots[k]
		local label = v17.labels[k]
		state.left = math.min(state.left, spot.x - spot.r, not flag and 1e999 or label.x0)
		state.right = math.max(state.right, spot.x + spot.r, not flag and -1e999 or label.x1)
		state.top = math.min(state.top, spot.y - spot.r, not flag and 1e999 or label.y0)
		state.bottom = math.max(state.bottom, spot.y + spot.r + 18, not flag and -1e999 or label.y1)
	end

	local v18 = { left = 1230, right = 1370, top = 1130, bottom = 1270 }

	local v19 = {}

	for k in self.visible or {} do
		if self.states[k] == "far" then
			table.insert(v19, k)
		else
			add(v18, k, true)
		end
	end

	local v20 = v8 and 1 or 0.8
	local freeRect, top, v21, v22 = self:freeRect()
	local v23

	if self.full then
		v23 = {
			top = top,
			bottom = v2 - v22,
			left = freeRect,
			right = v - v21
		}
	else
		v23 = {
			top = (v8 and 73 or 56) + 12 + 10,
			bottom = 0,
			left = 0,
			right = 0
		}
	end

	local v24

	if not v8 then
		v24 = 0.3
	elseif not self.full then
		v24 = 0.7
	else
		v24 = math.clamp(0.364 / self.shell.viewScale.Scale, 0.3, 0.7)
	end

	local function rawFor(data) -- 4 equivalent calls inferred from this helper
		local v25 = data.right - data.left + 100
		local v26 = data.bottom - data.top + 100
		return (math.min(v20, (v - v23.left - v23.right) / v25, (v2 - v23.top - v23.bottom) / v26))
	end

	local function zoomFor(data) -- 1 equivalent call inferred from this helper
		return (math.clamp(rawFor(data), v24, 1.3)) -- inferred equivalent call
	end

	local v25 = rawFor(v18) -- inferred equivalent call
	local v26 = {}

	for _, v27 in v19 do
		local clone = table.clone(v18)
		add(clone, v27, false) -- inferred equivalent call
		local v28 = rawFor(clone) -- inferred equivalent call

		if v25 * 0.85 <= v28 and v24 <= v28 then
			v18 = clone
		else
			table.insert(v26, v27)
		end
	end

	local midpoint = (v18.left + v18.right) / 2
	local v27 = (v18.top + v18.bottom) / 2

	for _, v28 in v26 do
		local spot = v17.spots[v28]
		local v29 = (spot.x - midpoint) / v
		local v30 = (spot.y - v27) / v2
		local v31

		if math.abs(v29) > math.abs(v30) then
			v31 = v29 < 0 and "left" or "right"
		else
			v31 = v30 < 0 and "top" or "bottom"
		end

		if v31 ~= "top" or self.full then
			v23[v31] += v7 + 12
		end
	end

	self.zoom = zoomFor(v18) -- inferred equivalent call
	local v28 = midpoint - (v23.left - v23.right) / 2 / self.zoom
	local v29 = v27 - (v23.top - v23.bottom) / 2 / self.zoom

	if rawFor(v18) < v24 then -- inferred equivalent call
		v28 = 1300 - (v23.left - v23.right) / 2 / self.zoom
		v29 = 1200 - (v23.top - v23.bottom) / 2 / self.zoom

		if self.full then
			local v30 = (v2 - v23.top - v23.bottom) / self.zoom

			if not (v18.bottom - v18.top <= v30) then
				v27 = math.max(v18.top + v30 / 2 - 8 / self.zoom, 1200 - v30 / 2 + 110 / self.zoom)
			end

			v29 = v27 - (v23.top - v23.bottom) / 2 / self.zoom
		end
	end

	self:centerOn(v28, v29)
end

function MasteryTree:panTo(p: number, p2: number, value: number?)
	local freeRect, v17, v18, v19 = self:freeRect()
	local vector2_2 = Vector2.new((freeRect + v18) / 2 - p * self.zoom, (v17 + v19) / 2 - p2 * self.zoom)
	self.panMove = {
		from = self.offset,
		to = vector2_2,
		start = self.time,
		time = value or 0.6
	}
end

function MasteryTree:bloom(items)
	local total = 0
	local total2 = 0
	local count = 0

	for k, item in items do
		local nodeView = self.nodeViews[item]

		if not nodeView then
			continue
		end

		nodeView.scale.Scale = 0.01

		for _, v17 in self.edgeFrames[item] or {} do
			v17.frame.BackgroundTransparency = 1
		end

		total += nodeView.x
		total2 += nodeView.y
		count += 1
		task.delay((k - 1) * 0.05 + 0.52, function()
			if not nodeView.holder.Parent then
				return
			end

			Kit.tween(nodeView.scale, 0.42, { Scale = 1 }, Enum.EasingStyle.Back)

			for _, v17 in self.edgeFrames[item] or {} do
				Kit.tween(v17.frame, 0.35, { BackgroundTransparency = v17.transparency })
			end

			self:flare(nodeView.x, nodeView.y, nodeView.r * 2, 3, Color3.fromRGB(220, 210, 255), 0.7, 0.5)
			self:sparks(nodeView.x, nodeView.y, 8, nodeView.r * 2, { color6, color2 }, 0.45)
		end)
	end

	if count > 0 then
		task.delay(0.52, function()
			if not self:isOpen() then
				return
			end

			local v17 = total / count
			local v18 = total2 / count
			local v19 = self.offset.X + v17 * self.zoom
			local v20 = self.offset.Y + v18 * self.zoom
			local freeRect, v21, v22, v23 = self:freeRect()

			if v19 < freeRect + 120 or v20 < v21 + 120 or v22 - 120 < v19 or v23 - 120 < v20 then
				local lerped = (Vector2.new((freeRect + v22) / 2 - self.offset.X, (v21 + v23) / 2 - self.offset.Y) / self.zoom):Lerp(
					Vector2.new(v17, v18),
					0.6
				)
				self:panTo(lerped.X, lerped.Y, 0.7)
			end

			Sounds.play("CardShineEpic", 0.6, 1.15)
		end)
	end
end

function MasteryTree:drawNode(parent, data, p: number, p2: number, p3: string, _: number)
	local kind = not data and "root" or data.kind
	local shapeR = v9[kind] / 2
	local v17 = not data and "root" or data.id
	local v18

	if data == nil then
		v18 = v11.C
	elseif kind == "synergy" then
		v18 = v11.S
	else
		v18 = v11[data.branch]
	end

	local v19 = p3 == "learned"
	local v20 = { id = v17, x = p, y = p2, r = shapeR }

	local v21 = Create("Frame", {
		Position = UDim2.fromOffset(p, p2),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 10,
		Parent = parent
	})

	v20.holder = v21
	v20.scale = Create("UIScale", { Parent = v21 })
	v20.kind = kind
	v20.shapeR = shapeR

	local v22 = 0
	local v23 = 0

	if v19 then
		glow(v21, v22, v23, shapeR * 3.2, v18, 0.55, 10)
	end

	if kind == "keystone" then
		glow(v21, v22, v23, shapeR * 3.6, color14, v19 and 0.45 or 0.12, 10)

		for i = 0, 7 do
			local v24 = i / 8 * 3.141592653589793 * 2
			local v25 = math.cos(v24)
			local v26 = math.sin(v24)
			line(
				v21,
				v22 + v25 * (shapeR + 8),
				v23 + v26 * (shapeR + 8),
				v22 + v25 * (shapeR + 22),
				v23 + v26 * (shapeR + 22),
				6,
				color14,
				v19 and 1 or 0.4,
				10
			)
		end
	end

	if p3 == "hidden" then
		glow(v21, v22, v23, shapeR * 2.6, Color3.fromRGB(122, 76, 255), 0.3, 10)
	end

	v20.select = shape(v21, kind, v22, v23, shapeR + 9, 11)
	setShape(v20.select, color2) -- inferred equivalent call
	v20.select.frame.Visible = false

	if p3 == "next" then
		v20.pulseGlow = glow(v21, v22, v23, shapeR * 3, guide, 0.25, 10)
		v20.pulse = shape(v21, kind, v22, v23, shapeR + 14, 11)

		for _, part in v20.pulse.parts do
			part.BackgroundColor3 = guide
			part.BackgroundTransparency = 0.4
		end
	end

	setShape(shape(v21, kind, v22, v23, shapeR, 12), color12) -- inferred equivalent call

	local v24 = shape(v21, kind, v22, v23, shapeR - 3, 13)
	local v25 = shape(v21, kind, v22, v23, shapeR - (kind == "keystone" and 12 or 9), 14)
	local color17, v26

	if p3 == "hidden" then
		color17 = color15
		v26 = Color3.fromRGB(13, 10, 22)
	elseif kind == "keystone" then
		if v19 then
			color17 = Color3.fromRGB(255, 224, 138)
		else
			color17 = Color3.fromRGB(138, 106, 42)
		end

		if v19 then
			v26 = v18:Lerp(color13, 0.55)
		else
			v26 = Color3.fromRGB(18, 15, 28)
		end
	elseif v19 then
		color17 = v18:Lerp(color2, 0.45)
		v26 = v18:Lerp(color13, 0.4)
	elseif p3 == "next" then
		color17 = Color3.fromRGB(156, 255, 196)
		v26 = Color3.fromRGB(29, 23, 48)
	elseif p3 == "open" then
		color17 = Color3.fromRGB(200, 184, 255)
		v26 = Color3.fromRGB(29, 23, 48)
	else
		color17 = Color3.fromRGB(58, 49, 80)
		v26 = Color3.fromRGB(18, 15, 28)
	end

	if kind == "synergy" and not v19 and p3 ~= "hidden" and p3 ~= "next" then
		color17 = v11.S:Lerp(color12, p3 == "open" and 0.1 or 0.45)
	end

	setShape(v24, color17) -- inferred equivalent call
	setShape(v25, v26) -- inferred equivalent call

	if kind == "big" or kind == "keystone" or kind == "synergy" then
		local v27 = shapeR - (kind == "keystone" and 20 or 15)
		Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(v22, v23),
			Size = UDim2.fromOffset(v27 * 2, v27 * 2),
			BackgroundTransparency = 1,
			ZIndex = 14,
			Parent = v21
		}, {
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
			Create("UIStroke", {
				Color = color17,
				Thickness = 3,
				Transparency = (v19 or p3 == "next") and 0 or 0.35
			})
		})
	end

	if v19 and data then
		Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(v22, v23),
			Size = UDim2.fromOffset(shapeR * 2 + 12, shapeR * 2 + 12),
			BackgroundTransparency = 1,
			ZIndex = 11,
			Parent = v21
		}, {
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
			Create("UIStroke", { Color = v18:Lerp(color2, 0.25), Thickness = 5, Transparency = 0.1 })
		})
	end

	v20.flash = shape(v21, kind, v22, v23, shapeR - 3, 16)

	for _, part in v20.flash.parts do
		part.BackgroundColor3 = color2
		part.BackgroundTransparency = 1
	end

	local v27

	if data == nil then
		v27 = Classes[self.classId] and Classes[self.classId].emblem or "classSurvivor"
	elseif p3 == "hidden" or p3 == "far" then
		v27 = "mastery_hidden"
	else
		local classId = self.classId
		local id = data.id
		v27 = `mastery_{classId}_{id}`

		if not PixelUi.sprite(`icon_{v27}`) then
			v27 = `mastery_{id}`
		end
	end

	local v28 = p3 == "locked" and 0.32 or p3 == "open" and 0.7 or 1
	local icon = Kit.icon
	local v29 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v22, v23),
		Size = UDim2.fromOffset(v10[kind], v10[kind]),
		ImageColor3 = 0,
		ZIndex = 15,
		Parent = 0
	}
	local imageColor

	if p3 == "far" then
		imageColor = color7
	else
		imageColor = Color3.new(v28, v28, v28)
	end

	v29.ImageColor3 = imageColor

	v29.Parent = v21
	icon(v27, v29)
	local v30

	if data and p3 ~= "learned" and p3 ~= "hidden" and p3 ~= "far" then
		v30 = self:lockInfo(data)
	end

	if v30 then
		local parent2 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(v22, v23 + shapeR + 2),
			Size = UDim2.fromOffset(0, v8 and 34 or 26),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = color12,
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			ZIndex = 17,
			Parent = v21
		}, {
			Create("UIStroke", { Color = color11, Thickness = 2 }),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 5) }),
			Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 2),
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		})

		Kit.icon("lock", {
			Size = UDim2.fromOffset(v8 and 21 or 16, v8 and 21 or 16),
			LayoutOrder = 1,
			ZIndex = 18,
			Parent = parent2
		})
		Kit.label({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.display,
			TextSize = v8 and 23 or 18,
			TextColor3 = color11:Lerp(color2, 0.3),
			Text = `{v30.have}/{v30.need}`,
			LayoutOrder = 2,
			ZIndex = 18,
			Parent = parent2
		})
	elseif data and p3 ~= "learned" and p3 ~= "hidden" and p3 ~= "far" then
		local v31 = data.cost <= (self.pointsLeft or 0)
		local v32 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(v22, v23 + shapeR + 2),
			Size = UDim2.fromOffset(0, v8 and 34 or 26),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = color12,
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			ZIndex = 17,
			Parent = v21
		}

		local color18 = if v31 then color8 else color.deny
		local parent2 = Create("Frame", v32, {
			Create("UIStroke", { Color = color18, Thickness = 2 }),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 5) }),
			Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 2),
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		})

		pointIcon({ -- inferred equivalent call
			Size = UDim2.fromOffset(v8 and 23 or 18, v8 and 23 or 18),
			LayoutOrder = 1,
			ZIndex = 18,
			Parent = parent2
		})
		local label = Kit.label
		local v43 = {
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.display,
			TextSize = v8 and 26 or 20,
			TextColor3 = 0,
			Text = 0,
			LayoutOrder = 2,
			ZIndex = 18,
			Parent = 0
		}

		local textColor = if v31 then color2 else color.deny
		v43.TextColor3 = textColor
		v43.Text = tostring(data.cost)

		v43.Parent = parent2
		label(v43)
	end

	local v31 = data and self.labels and self.labels[data.id]

	if data and v31 and data.short and p3 ~= "far" then
		local textSize = T(kind == "keystone" and 26 or kind == "small" and 20 or 22) -- inferred equivalent call
		local textColor

		if kind == "keystone" then
			if v19 then
				textColor = Color3.fromRGB(255, 224, 138)
			else
				textColor = Color3.fromRGB(176, 138, 58)
			end
		elseif v19 then
			textColor = color2
		elseif p3 == "next" then
			textColor = Color3.fromRGB(156, 255, 196)
		elseif p3 == "open" then
			textColor = Color3.fromRGB(224, 216, 255)
		else
			textColor = Color3.fromRGB(124, 112, 148)
		end

		local label = Kit.label({
			AnchorPoint = Vector2.new(v31.ax, 0),
			Position = UDim2.fromOffset(v31.x0 + (v31.x1 - v31.x0) * v31.ax - v20.x, v31.y0 - v20.y),
			Size = UDim2.fromOffset(0, textSize + 6),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.heavy,
			TextSize = textSize,
			TextColor3 = textColor,
			Outline = 2,
			Text = data.short,
			ZIndex = 16,
			Parent = v21
		})

		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 2),
			Parent = label
		})
	end

	local button = Create("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v22, v23),
		Size = UDim2.fromOffset(shapeR * 2 + 8, shapeR * 2 + 8),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 18,
		Parent = v21
	})

	button.Activated:Connect(function()
		if self.drag and self.drag.moved or self.dragMovedAt and self.time - self.dragMovedAt < 0.1 then
			return
		end

		self:select(v17)
		Sounds.play("UIClick")
	end)
	button.MouseEnter:Connect(function()
		self.hoverId = v17
		self:refreshSynergy()
	end)
	button.MouseLeave:Connect(function()
		if self.hoverId == v17 then
			self.hoverId = nil
			self:refreshSynergy()
		end
	end)
	button.SelectionGained:Connect(function()
		self:select(v17)
		self:keepInView(v20.x, v20.y)
	end)
	v20.button = button
	self.nodeViews[v17] = v20
end

function MasteryTree:refreshSynergy()
	for _, v17 in self.synergyLinks or {} do
		local visible = v17.a == self.selected
			or v17.b == self.selected
			or v17.a == self.hoverId
			or v17.b == self.hoverId

		for _, frame in v17.frames do
			frame.Visible = visible
		end
	end
end

function MasteryTree:select(selected: string)
	local nodeView = self.nodeViews[self.selected or ""]

	if nodeView then
		nodeView.select.frame.Visible = false
	end

	self.selected = selected
	local nodeView2 = self.nodeViews[selected]

	if nodeView2 then
		nodeView2.select.frame.Visible = true
	end

	self:refreshSynergy()
	self:refreshGuide()
	self:refreshPanel()
end

function MasteryTree:refreshPanel()
	local tree = self.tree

	if not (tree and self.summary) then
		return
	end

	local summary = self.summary
	local picks = self.picks
	local seen = self.seen

	local v17 = math.max(summary.points, 0)
	self.pointsNumber.Text = tostring(v17)
	self.pointsWord.Text = v17 == 1 and "point left" or "points left"
	self.pointsIcon.ImageTransparency = v17 > 0 and 0 or 0.6
	local pointsNumber = self.pointsNumber
	local textColor = if v17 > 0 then color2 else color.textDim
	pointsNumber.TextColor3 = textColor
	local v18 = self.plan and #self.plan > 0
	self.autoButton.setEnabled(v18 == true)

	local v19 = next(picks) ~= nil
	local v20 = self.time < self.resetArmedUntil
	self.resetButton.setEnabled(v19)
	self.resetButton.setText(v20 and "Sure?" or "Reset")
	self.resetButton.setKind(v20 and "danger" or "secondary")

	self.levelText.RichText = true
	local levelText = self.levelText
	local text

	if summary.xpNext > 0 then
		text = `Lv {summary.level}<font color="#8c93b4"> / {Mastery.maxLevel}</font>`
	else
		text = `Lv {summary.level} <font color="#ffd65c">· MAX</font>`
	end

	levelText.Text = text

	if summary.xpNext > 0 then
		self.barFill.Size = UDim2.fromScale(math.clamp(summary.xpInLevel / summary.xpNext, 0, 1), 1)
		self.barNumbers.Text = `{withCommas((math.floor(summary.xpInLevel)))} / {withCommas(summary.xpNext)} XP`
		self.barText.Text = `+1 at Lv {summary.level + 1}`
		self.nextIcon.Visible = true
	else
		self.barFill.Size = UDim2.fromScale(1, 1)
		self.barNumbers.Text = ""
		self.barText.Text = ""
		self.nextIcon.Visible = false
	end

	if not self.full then
		self.barText.Visible = summary.xpNext > 0
	end

	if self.full then
		self.levelMaxed = summary.xpNext <= 0
		self:fitHeaderRow()
	end

	local selected = self.selected
	local v21

	if selected and selected ~= "root" then
		v21 = tree.byId[selected]
	end

	local learnButton = self.learnButton

	if v21 then
		local state = self.states[v21.id]
		local v22 = state == "far"
		local v23 = state == "hidden" or v22
		local setIcon = Kit.setIcon
		local panelIcon = self.panelIcon
		local v24

		if v23 then
			v24 = "mastery_hidden"
		else
			local classId = self.classId
			local id = v21.id
			v24 = `mastery_{classId}_{id}`

			if not PixelUi.sprite(`icon_{v24}`) then
				v24 = `mastery_{id}`
			end
		end

		setIcon(panelIcon, v24)
		local panelIcon2 = self.panelIcon
		local imageColor = if v22 then color7 else color2
		panelIcon2.ImageColor3 = imageColor
		local kindChip = self.kindChip
		local backgroundColor

		if v22 then
			backgroundColor = v13.keystone
		elseif v23 then
			backgroundColor = color15:Lerp(color12, 0.4)
		else
			backgroundColor = v13[v21.kind]
		end

		kindChip.BackgroundColor3 = backgroundColor

		self.kindText.Text = v22 and "KEYSTONE" or v23 and "HIDDEN" or v12[v21.kind]

		if self.full then
			self.kindText.TextColor3 = self.kindChip.BackgroundColor3:Lerp(color2, 0.4)
		end

		self.nodeName.Text = v23 and "???" or v21.name
		local branchName = tree.branchNames[v21.branch]
		local branchText = self.branchText
		local text2

		if v21.partner then
			text2 = `{branchName} + {tree.branchNames[v21.partner]} · {v21.branch}`
		else
			text2 = `{branchName} · {v21.branch}`
		end

		branchText.Text = text2

		local branchText2 = self.branchText
		local v25

		if v21.kind == "synergy" then
			v25 = v11.S
		else
			v25 = v11[v21.branch]
		end

		branchText2.TextColor3 = v25:Lerp(color2, 0.2)

		self:setPick(v21)
		self.descText.Text = v22 and "A hidden keystone. Learn the node before it to find out what it is."
			or v23 and "A hidden node. Learn the node before it to find out what it is."
			or v21.text
			or ""
		self.effectText.Text = v23 and "" or fn(v21)
		self.weakText.Text = (v23 or not v21.weak) and "" or `− {v21.weak}`
		self.noteText.Text = (v23 or not v21.note) and "" or v21.note
		local count = 0

		for _, v26 in state == "learned" and {} or Mastery.revealsOf(tree, v21) do
			if not (self.visible and self.visible[v26.id]) then
				count += 1
			end
		end

		local text3 = count == 1 and "Learn it to open 1 new node"
			or not (count > 1) and ""
			or `Learn it to open {count} new nodes`

		self.revealText.Text = text3
		self:hideEmptyLines()

		local costChip = self.costChip
		costChip.Visible = state ~= "learned" and not v23
		self.costText.Text = tostring(v21.cost)
		local costText = self.costText
		local textColor2

		if v21.cost <= v17 then
			textColor2 = color2
		else
			textColor2 = color.deny
		end

		costText.TextColor3 = textColor2
		self.lockCard.Visible = false

		if state == "learned" then
			local canRemove = Mastery.canRemove
			local v26, v27

			if canRemove then
				v26, v27 = canRemove(tree, picks, v21)
			else
				v26 = true
			end

			learnButton.setText("REMOVE")
			learnButton.setKind("secondary")
			learnButton.setEnabled(v26 == true)

			if v26 then
				self:setReason(
					color8:Lerp(color2, 0.4),
					v21.cost == 1 and "Free · get 1 point back" or `Free · get {v21.cost} points back`
				)
			else
				self:setReason(color9, v27 or "Other nodes need this one. Remove them first.")
			end
		else
			local canLearn, v26, v27 = Mastery.canLearn(tree, picks, seen, v21, summary.level)
			learnButton.setText("LEARN")
			learnButton.setEnabled(canLearn == true)
			learnButton.setKind("primary")
			local v28

			if not v23 then
				v28 = self:lockInfo(v21)
			end

			if v28 then
				self:showLock(v28)
				self.costChip.Visible = false
				learnButton.setText(`Show {tree.branchNames[v28.branch]}  ›`)
				learnButton.setKind("info")
				learnButton.setEnabled(self.guideTargetId ~= nil)
				self:setReason(nil, "")
			else
				self.lockCard.Visible = false

				if canLearn then
					self:setReason(color8:Lerp(color2, 0.4), `{v17} → {v17 - v21.cost} left`)
					return
				end

				if v27 ~= "Points" then
					self:setReason(nil, v26 or "")

					return
				end

				local v29 = v21.cost - v17
				local v30 = (summary.spent or 0) + v21.cost
				local v31

				if v30 <= Mastery.maxLevel then
					v31 = `Need {v29} more · reach Lv {v30}`
				else
					v31 = `Need {v29} more`
				end

				self:setReason(color9, v31)
			end
		end
	else
		local class = Classes[self.classId]
		Kit.setIcon(self.panelIcon, class.emblem)
		self.panelIcon.ImageColor3 = color2
		self.kindChip.BackgroundColor3 = v13.keystone
		self.kindText.Text = "CLASS"

		if self.full then
			self.kindText.TextColor3 = v13.keystone:Lerp(color2, 0.4)
		end

		self.nodeName.Text = class.name
		self.branchText.Text = `{tree.branches.Q} · {tree.branches.E} · {tree.branches.R}`
		self.branchText.TextColor3 = color.textDim
		self:setPick(nil)
		self.descText.Text = "Pick a node to see what it does. Learn nodes to make your skills stronger."
		self.effectText.Text = ""
		self.weakText.Text = ""
		self.noteText.Text = "Change anytime in Camp"
		self.revealText.Text = ""
		self:hideEmptyLines()
		self:setReason(nil, "")
		learnButton.setText("LEARN")
		learnButton.setKind("primary")
		learnButton.setEnabled(false)
		self.costChip.Visible = false
		self.lockCard.Visible = false
	end
end

function MasteryTree:setPick(p)
	local v17 = nil
	local textColor = color.accent

	if p and p.kind == "keystone" and not self.picks[p.id] then
		local count = 0

		for _, node in self.tree.nodes do
			if node.kind == "keystone" then
				count += 1
			end
		end

		local keystones = Mastery.rulesOf().keystones
		local _, _, v18 = Mastery.spentOf(self.tree, self.picks)

		if keystones < count then
			if keystones <= v18 then
				v17 = `{v18}/{keystones} picked`
			else
				v17 = `Pick {keystones} of {count}`
			end

			if keystones <= v18 then
				textColor = color.textDim
			else
				textColor = color.accent
			end
		end
	end

	if self.pickText then
		self.pickText.Text = v17 or ""
		self.pickText.TextColor3 = textColor
		self.pickText.Visible = v17 ~= nil
		self.pickDot.Visible = v17 ~= nil
		local formatted = `{self.kindText.Text}|{self.branchText.Text}|{v17 or ""}`

		if formatted ~= self.metaKey then
			self.metaKey = formatted
			self.metaFit.Scale = 1
		end
	elseif v17 then
		self.branchText.Text = `{self.branchText.Text} · {v17}`
	end
end

function MasteryTree:showLock(data)
	local branchName = self.tree.branchNames[data.branch]
	local backgroundColor = v11[data.branch] or color11
	self.lockCard.Visible = true
	local lockTitle = self.lockTitle
	local text

	if data.kind == "Partner" then
		text = `UNLOCKS WITH {string.upper(branchName)}`
	else
		text = `{string.upper(branchName)} {data.have}/{data.need}`
	end

	lockTitle.Text = text

	local v17 = data.need - data.have
	self.lockLine.Text = `Learn {v17} more {v17 == 1 and "point" or "points"} in {branchName} to unlock this.`
	self.lockPips:ClearAllChildren()
	Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = self.lockPips
	})
	local v18

	if data.need <= 8 then
		v18 = data.need * (v8 and 34 or 26) + (data.need - 1) * 5
	else
		v18 = v8 and 169 or 130
	end

	self.lockTitle.Size = UDim2.new(1, -24 - v18 - 12, 0, v8 and 29 or 22)

	if data.need <= 8 then
		for i = 1, data.need do
			local v19 = {
				Size = UDim2.fromOffset(v8 and 34 or 26, v8 and 21 or 16),
				BackgroundColor3 = 0,
				BorderSizePixel = 0,
				LayoutOrder = 0,
				Parent = 0
			}
			local backgroundColor2

			if i <= data.have then
				backgroundColor2 = backgroundColor
			else
				backgroundColor2 = Color3.fromRGB(52, 46, 72)
			end

			v19.BackgroundColor3 = backgroundColor2

			v19.LayoutOrder = i
			v19.Parent = self.lockPips
			Create("Frame", v19, { Create("UIStroke", { Color = color12, Thickness = 2 }) })
		end
	else
		local parent = Create("Frame", {
			Size = UDim2.fromOffset(v8 and 169 or 130, v8 and 18 or 14),
			BackgroundColor3 = Color3.fromRGB(52, 46, 72),
			BorderSizePixel = 0,
			LayoutOrder = 1,
			Parent = self.lockPips
		}, { Create("UIStroke", { Color = color12, Thickness = 2 }) })

		Create("Frame", {
			Size = UDim2.fromScale(math.clamp(data.have / data.need, 0, 1), 1),
			BackgroundColor3 = backgroundColor,
			BorderSizePixel = 0,
			Parent = parent
		})
	end
end

function MasteryTree:setReason(color17: Color3?, text: string)
	local v17 = color17 and (v8 and 34 or 26) or 0
	local reasonIcon = self.reasonIcon
	reasonIcon.Visible = color17 ~= nil and text ~= ""
	local reasonBase = self.reasonBase
	self.reasonText.Position = UDim2.new(0, reasonBase.x + v17, 1, reasonBase.y)
	self.reasonText.Size = UDim2.fromOffset(reasonBase.w - v17, reasonBase.h)
	self.reasonText.TextColor3 = color17 or color9
	self.reasonText.Text = text
end

fn = function(p)
	local effectLines = Mastery.effectLines

	if type(effectLines) ~= "function" then
		return ""
	end

	local success, result = pcall(effectLines, p)

	if success and type(result) == "table" then
		return table.concat(result, "  ·  ")
	end

	return ""
end

function MasteryTree:hideEmptyLines()
	for _, v17 in { self.descText, self.effectText, self.weakText, self.noteText, self.revealText } do
		v17.Visible = v17.Text ~= ""
	end
end

function MasteryTree:onLearn()
	local selected = self.selected

	if
		not selected
		or selected == "root"
		or selected == self.lastPressId and self.time - (self.lastPressAt or -1) < 0.5
	then
		return
	end

	self.lastPressId = selected
	self.lastPressAt = self.time

	if self.picks and self.picks[selected] then
		self.lobbyView:masteryRequest("Remove", { class = self.classId, node = selected })
		return
	end

	local v17 = self.tree and self.tree.byId[selected]

	if not (v17 and self:lockInfo(v17)) then
		self.lobbyView:masteryRequest("Learn", { class = self.classId, node = selected })
		return
	end

	local v18 = self.guideTargetId and self.nodeViews[self.guideTargetId]

	if v18 then
		self:panTo(v18.x, v18.y, 0.5)
		self:select(self.guideTargetId)
		Sounds.play("UIClick")
	end
end

function MasteryTree:onReset()
	if self.time < self.resetArmedUntil then
		self.resetArmedUntil = 0
		self.lobbyView:masteryRequest("Reset", self.classId)
	else
		self.resetArmedUntil = self.time + 3
		Sounds.play("UIClick")
	end

	self:refreshPanel()
end

local function sfx(p: string, p2: string, p3: number?, p4: number?)
	local play = Sounds.play

	if not Sounds.has(p) then
		p = p2
	end

	play(p, p3, p4)
end

function MasteryTree:flare(p: number, p2: number, p3: number, p4: number, imageColor: Color3, p5: number, p6: number)
	local v17 = glow(self.fxLayer, p, p2, p3, imageColor, p5, 41)
	Kit.tween(v17, p6, {
		Size = UDim2.fromOffset(p3 * p4, p3 * p4),
		ImageTransparency = 1
	}, Enum.EasingStyle.Quad)

	task.delay(p6 + 0.05, function()
		v17:Destroy()
	end)
end

function MasteryTree:ring(p: number, p2: number, p3: number, p4: number, thickness: number, color17: Color3, p5: number)
	local create = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(p, p2),
		Size = UDim2.fromOffset(p3, p3),
		BackgroundTransparency = 1,
		ZIndex = 42,
		Parent = self.fxLayer
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Create("UIStroke", { Color = color17, Thickness = thickness })
	})

	Kit.tween(create, p5, { Size = UDim2.fromOffset(p4, p4) }, Enum.EasingStyle.Quad)
	Kit.tween(create:FindFirstChildOfClass("UIStroke"), p5, { Transparency = 1 }, Enum.EasingStyle.Quad)
	task.delay(p5 + 0.05, function()
		create:Destroy()
	end)
end

function MasteryTree:sparks(p: number, p2: number, p3: number, p4: number, list, p5: number)
	for i = 1, p3 do
		local v17 = (i / p3 + math.random() * 0.08) * 3.141592653589793 * 2
		local v18 = p4 * (0.6 + math.random() * 0.5)
		local v19 = math.random() > 0.5 and 9 or 6
		local create = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(p, p2),
			Size = UDim2.fromOffset(v19, v19),
			BackgroundColor3 = list[i % #list + 1],
			BorderSizePixel = 0,
			ZIndex = 43,
			Parent = self.fxLayer
		})

		Kit.tween(create, p5, {
			Position = UDim2.fromOffset(p + math.cos(v17) * v18, p2 + math.sin(v17) * v18),
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(3, 3)
		}, Enum.EasingStyle.Quad)
		task.delay(p5 + 0.05, function()
			create:Destroy()
		end)
	end
end

function MasteryTree:bannerText(text: string, textColor: Color3, duration: number)
	if self.banner then
		self.banner:Destroy()
	end

	local label = Kit.label
	local v17 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = 0,
		Size = 0,
		AutomaticSize = 0,
		FontFace = 0,
		TextSize = 0,
		TextColor3 = 0,
		Outline = 3,
		Text = 0,
		ZIndex = 60,
		Parent = 0
	}
	local position

	if self.full then
		position = UDim2.fromOffset(
			math.round((select(1, self:freeRect()) + select(3, self:freeRect())) / 2),
			(math.round(select(2, self:freeRect()) + (v8 and 52 or 40)))
		)
	else
		position = UDim2.new(0.5, 0, 0, v8 and 99 or 76)
	end

	v17.Position = position

	v17.Size = UDim2.fromOffset(0, v8 and 73 or 56)
	v17.AutomaticSize = Enum.AutomaticSize.X
	v17.FontFace = font.display
	v17.TextSize = v8 and 60 or 46
	v17.TextColor3 = textColor

	v17.Text = text

	v17.Parent = self.view
	local v18 = label(v17)

	self.banner = v18
	local create = Create("UIScale", { Scale = 0.3, Parent = v18 })
	Kit.tween(create, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(duration, function()
		if v18.Parent then
			Kit.tween(v18, 0.35, { TextTransparency = 1 })
			local uiStroke = v18:FindFirstChildOfClass("UIStroke")

			if uiStroke then
				Kit.tween(uiStroke, 0.35, { Transparency = 1 })
			end

			Kit.tween(create, 0.35, { Scale = 1.15 })
			task.delay(0.4, function()
				v18:Destroy()
			end)
		end
	end)
end

function MasteryTree:ignite(p: string, duration: number, duration2: number, p2: number)
	local nodeView = self.nodeViews[p]
	local v17 = self.tree and self.tree.byId[p]

	if not (nodeView and v17) then
		return 0
	end

	local v18

	if v17.kind == "keystone" then
		v18 = color14
	elseif v17.kind == "synergy" then
		v18 = v11.S
	else
		v18 = v11[v17.branch]
	end

	local v19 = self.edgesInto[p] or {}

	for _, v20 in v19 do
		for _, frame in v20.frames do
			frame.Size = UDim2.fromOffset(0, frame.Size.Y.Offset)
			frame.Position = UDim2.fromOffset(v20.ax, v20.ay)
		end
	end

	nodeView.scale.Scale = 0.72
	task.delay(duration, function()
		if not nodeView.holder.Parent then
			return
		end

		Sounds.play(Sounds.has("MasteryIgnite") and "MasteryIgnite" or "CardLevelUp", 0.9, p2)

		for _, v20 in v19 do
			local v21 = math.sqrt((v20.bx - v20.ax) ^ 2 + (v20.by - v20.ay) ^ 2)

			for _, frame in v20.frames do
				Kit.tween(frame, duration2, {
					Size = UDim2.fromOffset(v21, frame.Size.Y.Offset),
					Position = UDim2.fromOffset((v20.ax + v20.bx) / 2, (v20.ay + v20.by) / 2)
				}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end

			for _, v22 in {
				glow(self.fxLayer, v20.ax, v20.ay, 70, Color3.fromRGB(255, 190, 80), 0.95, 44),
				(glow(self.fxLayer, v20.ax, v20.ay, 30, Color3.fromRGB(255, 250, 220), 1, 45))
			} do
				Kit.tween(
					v22,
					duration2,
					{
						Position = UDim2.fromOffset(v20.bx, v20.by)
					},
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.In
				)
				local v23 = v22
				task.delay(duration2 + 0.05, function()
					v23:Destroy()
				end)
			end
		end

		task.delay(duration2, function()
			if not nodeView.holder.Parent then
				return
			end

			for _, part in nodeView.flash.parts do
				part.BackgroundTransparency = 0.05
				Kit.tween(part, 0.35, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
			end

			nodeView.scale.Scale = 1.35
			Kit.tween(nodeView.scale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
			self:flare(nodeView.x, nodeView.y, nodeView.r * 2.4, 3.2, v18, 0.95, 0.5)
			self:ring(nodeView.x, nodeView.y, nodeView.r * 2, nodeView.r * 5.5, 7, v18, 0.45)
			self:sparks(
				nodeView.x,
				nodeView.y,
				12,
				nodeView.r * 2.6,
				{ v18, Color3.fromRGB(255, 242, 176), color2 },
				0.5
			)
			Sounds.play("RewardPop", 1, p2)
		end)
	end)
	return duration + duration2
end

function MasteryTree:keystoneBlast(p: string)
	local nodeView = self.nodeViews[p]

	if not nodeView then
		return
	end

	self:keepInView(nodeView.x, nodeView.y)
	local v17 = self.full and 400 or 0
	local create = Create("Frame", {
		Position = UDim2.fromOffset(-v17, -v17),
		Size = UDim2.new(1, v17 * 2, 1, v17 * 2),
		BackgroundColor3 = color14,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ZIndex = 80,
		Parent = self.shop.body
	})

	Kit.tween(create, 0.8, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
	task.delay(0.85, function()
		create:Destroy()
	end)
	self.shakeUntil = self.time + 0.45

	for i = 0, 11 do
		local v18 = i / 12 * 3.141592653589793 * 2
		local v19 = math.cos(v18)
		local v20 = math.sin(v18)
		local v21 = line(
			self.fxLayer,
			nodeView.x,
			nodeView.y,
			nodeView.x + v19 * 40,
			nodeView.y + v20 * 40,
			10,
			Color3.fromRGB(255, 232, 140),
			1,
			42
		)

		local v22 = nodeView.r * 4.5
		Kit.tween(v21, 0.6, {
			Size = UDim2.fromOffset(v22, 4),
			Position = UDim2.fromOffset(nodeView.x + v19 * v22 * 0.75, nodeView.y + v20 * v22 * 0.75),
			BackgroundTransparency = 1
		}, Enum.EasingStyle.Quad)
		task.delay(0.65, function()
			v21:Destroy()
		end)
	end

	self:flare(nodeView.x, nodeView.y, nodeView.r * 3, 5, color14, 1, 0.9)
	self:ring(nodeView.x, nodeView.y, nodeView.r * 2, nodeView.r * 9, 12, color14, 0.7)
	task.delay(0.12, function()
		self:ring(nodeView.x, nodeView.y, nodeView.r * 2, nodeView.r * 6, 6, color2, 0.55)
	end)
	self:sparks(nodeView.x, nodeView.y, 24, nodeView.r * 4, { color14, Color3.fromRGB(255, 242, 176), color2 }, 0.8)
	self:bannerText("KEYSTONE!", color14, 1.3)
	Sounds.play(Sounds.has("MasteryKeystone") and "MasteryKeystone" or "CardLegendary", 1, nil)

	if not Sounds.has("MasteryKeystone") then
		Sounds.play("MultiKill", 0.8, 0.8)
	end
end

function MasteryTree:reveal(list, duration: number)
	task.delay(duration, function()
		if not self:isOpen() then
			return
		end

		task.delay(0.3, function()
			self:bannerText(#list == 1 and "NEW NODE FOUND!" or `{#list} NEW NODES FOUND!`, color6, 1.2)
			Sounds.play("CardShineEpic", 1)
		end)
	end)
end

function MasteryTree:resetDrain(options, flag: boolean?)
	local spots = self.spots
	local count = 0

	for k in options or {} do
		local spot = spots[k]

		if not spot then
			continue
		end

		count += 1
		local v17 = math.min(count * 0.03, 0.4)
		task.delay(v17, function()
			local v18 = glow(self.fxLayer, spot.x, spot.y, 60, Color3.fromRGB(255, 160, 60), 0.9, 44)

			if flag then
				Kit.tween(
					v18,
					0.45,
					{ Size = UDim2.fromOffset(110, 110), ImageTransparency = 1 },
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.Out
				)
			else
				Kit.tween(
					v18,
					0.45,
					{
						Position = UDim2.fromOffset(1300, 1200),
						Size = UDim2.fromOffset(22, 22),
						ImageTransparency = 0.3
					},
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.In
				)
			end

			task.delay(0.47, function()
				v18:Destroy()
			end)
		end)
	end

	if flag then
		Sounds.play("UIClick", 1, 0.85)
	elseif Sounds.has("MasteryReset") then
		Sounds.play("MasteryReset", 1)
	else
		Sounds.play("Disintegrate", 1, 0.7)
	end

	if flag then
		return
	end

	task.delay(math.min(count * 0.03, 0.4) + 0.45, function()
		local root = self.nodeViews.root

		if root and root.holder.Parent then
			root.scale.Scale = 1.3
			Kit.tween(root.scale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
			self:flare(1300, 1200, 140, 3, v11.C, 0.9, 0.5)
			self:ring(1300, 1200, 120, 420, 8, v11.C, 0.5)
		end

		Sounds.play("RewardPop", 1, 0.8)
	end)
end

function MasteryTree:onResult(data)
	if not (self:isOpen() and data.ok) then
		return
	end

	local tree = self.tree

	if not tree then
		return
	end

	if data.kind == "MasteryReset" then
		self:centerOn(1300, 1000)
		self:resetDrain(self.lastPicks)
	elseif data.kind == "MasteryRemove" then
		if typeof(data.id) == "string" then
			self:resetDrain({ [data.id] = true }, true)
		end
	else
		local v17 = data.kind == "MasteryAuto"
		local v18

		if data.kind == "MasteryLearn" then
			v18 = { data.id }
		else
			v18 = typeof(data.learned) ~= "table" and {} or data.learned
		end

		local maxValue = 0
		local v19 = nil

		for k, v20 in v18 do
			local v21 = tree.byId[v20]

			if not v21 then
				continue
			end

			local v22 = not v17 and 0 or (k - 1) * 0.14
			local v23 = not v17 and 1 or math.min(1 + (k - 1) * 0.04, 1.5)
			maxValue = math.max(maxValue, (self:ignite(v20, v22, v17 and 0.24 or 0.4, v23)))

			if v21.kind == "keystone" then
				v19 = v20
			end
		end

		if v19 then
			task.delay(maxValue + (v17 and 0.15 or 0), function()
				self:keystoneBlast(v19)
			end)
		elseif v17 and #v18 > 1 then
			task.delay(maxValue + 0.1, function()
				Sounds.play("LevelUp", 0.9)
			end)
		end

		local v20 = typeof(data.revealed) ~= "table" and {} or data.revealed

		if #v20 > 0 then
			self:reveal(v20, maxValue + (v19 and v17 and 1.1 or 0.15))
		end
	end
end

function MasteryTree:refresh()
	self.tree = Mastery.treeOf(self.classId)
	self.spots = not self.tree and {} or layoutOf(self.tree).spots
	local class = Classes[self.classId]
	local headerName = self.headerName
	local text

	if self.full then
		text = string.upper(`{class.name} Mastery`)
	else
		text = `{class.name} Mastery`
	end

	headerName.Text = text
	Kit.setIcon(self.headerEmblem, class.emblem)
	self:refreshXpPass()
	self:drawBoard()
	local selected = self.selected
	self:select(not (selected and self.nodeViews[selected]) and "root" or selected)
end

function MasteryTree:setProfile(profile)
	local lastPicks

	if self.picks then
		lastPicks = table.clone(self.picks)
	end

	self.lastPicks = lastPicks
	self.profile = profile

	if self:isOpen() then
		self:refresh()
	end
end

function MasteryTree:build()
	if self.built then
		return
	end

	self.built = true
	local lobbyView = self.lobbyView

	if self.full then
		self.backdrop = FullScreen.backdrop(self.shop.root, 0)
	end

	local body = self.shop.body
	self:createHeader()
	self:createBoard(body)
	self:createPanel(body)
	self:bindInput()

	if self.full then
		local function relayout() -- 1 equivalent call inferred from this helper
			self:layoutFull()
		end
		local layerCollector = self.shop.root:FindFirstAncestorWhichIsA("LayerCollector")

		for _, v17 in {
			self.shop.root:GetPropertyChangedSignal("AbsoluteSize"),
			layerCollector:GetPropertyChangedSignal("AbsoluteSize"),
			GuiService:GetPropertyChangedSignal("TopbarInset")
		} do
			table.insert(lobbyView.connections, v17:Connect(relayout))
		end

		relayout() -- inferred equivalent call
	end
end

function MasteryTree:open(p: string?)
	local classId = p or self.profile.class

	if not Mastery.treeOf(classId) then
		return
	end

	self:build()
	self:warmAll()

	if classId ~= self.classId then
		self.selected = nil
	end

	self.classId = classId
	self.resetArmedUntil = 0
	self.hint.Visible = true
	self.hintUntil = self.time + 3
	self:closeClassPicker()
	self.hintText.Text = Kit.isTouch() and "Drag to look around · pinch to zoom"
		or "Drag to look around · wheel to zoom"

	self.visible = nil

	if self.full then
		self:layoutFull()
	end

	if self.backdrop then
		self.backdrop.setClass(classId)
	end

	self:refresh()
	self:fitVisible()
	self.shop.open()
end

function MasteryTree:close()
	self:closeClassPicker()
	self.drag = nil
	self.pinchZoom = nil
	self.shop.close()
end

function MasteryTree.isOpen(p)
	return p.shop.isOpen()
end

function MasteryTree:update(p: number)
	self.time += p
	local panMove = self.panMove

	if panMove then
		local v17 = math.clamp((self.time - panMove.start) / panMove.time, 0, 1)
		local v18 = 1 - (1 - v17) ^ 3
		self.offset = panMove.from:Lerp(panMove.to, v18)
		self:applyCamera()

		if v17 >= 1 or self.drag then
			self.panMove = nil
		end
	end

	local v17 = self.nextId and self.nodeViews[self.nextId]

	if v17 and v17.pulse then
		local v18 = math.sin(self.time * 5)
		setShape(v17.pulse, guide, 1 - (v18 * 0.3 + 0.35)) -- inferred equivalent call
		local v19 = v17.shapeR * (v18 * 0.6 + 3)
		v17.pulseGlow.Size = UDim2.fromOffset(v19, v19)
		v17.pulseGlow.ImageTransparency = 0.8 - v18 * 0.15
	end

	if self.drag ~= nil and self.drag.moved or self.panMove ~= nil then
		self.busyUntil = self.time + 0.4
	end

	local v18 = not self.full

	if v18 then
		if self.busyUntil == nil then
			v18 = false
		else
			v18 = self.time < self.busyUntil
		end
	end

	if self.pointsChip.Visible == v18 then
		self.pointsChip.Visible = not v18
		self.pointsGlow.Visible = not v18
	end

	if self.xpCard and self.xpCard.Visible == v18 then
		self.xpCard.Visible = not v18
	end

	if self.pointsPulse then
		local v19 = (self.summary and self.summary.points or 0) > 0
		local v20 = math.max(0, (math.sin(self.time * 4)))
		self.pointsPulse.Scale = not v19 and 1 or v20 * 0.12 + 1
		self.pointsGlow.ImageTransparency = not v19 and 1 or 0.75 - v20 * 0.25
	end

	if self.hintUntil and self.time >= self.hintUntil then
		self.hintUntil = nil
		self.hint.Visible = false
	end

	if self.shakeUntil then
		local v19 = self.shakeUntil - self.time

		if v19 > 0 then
			local v20 = 14 * v19 / 0.45
			self.board.Position = UDim2.fromOffset(
				math.round(self.offset.X + (math.random() * 2 - 1) * v20),
				(math.round(self.offset.Y + (math.random() * 2 - 1) * v20))
			)
		else
			self.shakeUntil = nil
			self:applyCamera()
		end
	end

	if self.resetArmedUntil > 0 and self.time >= self.resetArmedUntil then
		self.resetArmedUntil = 0
		self:refreshPanel()
	end
end

return MasteryTree