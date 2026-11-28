local Shapes = require(script.Parent.Shapes)

local Flames = {}

Flames.COLORS = {
	outer = Color3.fromRGB(255, 116, 42),
	mid = Color3.fromRGB(255, 190, 72),
	core = Color3.fromRGB(255, 246, 196),
	glow = Color3.fromRGB(255, 150, 70),
	ember = Color3.fromRGB(255, 170, 70)
}

local v = {
	{ color = Flames.COLORS.outer, scale = 1, lift = 0 },
	{ color = Flames.COLORS.mid, scale = 0.66, lift = 0.08 },
	{ color = Flames.COLORS.core, scale = 0.36, lift = 0.14 }
}

Flames.LAYER_COLORS = { Flames.COLORS.outer, Flames.COLORS.mid, Flames.COLORS.core }

function Flames.tongue(p, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number?)
	local parts = {}

	for i = 1, p7 or #v do
		local v2 = v[i]
		local v3 = p4 * v2.scale
		local v4 = p5 * v2.scale
		local baseY = p3 - p5 * v2.lift - v3 * 0.3
		table.insert(parts, {
			base = Shapes.circle(p, p2, baseY, v3, v3 * 0.82, v2.color, {
				z = p6 + i * 2
			}),
			tip = Shapes.isosceles(p, p2, baseY, v3 * 0.94, v4, v2.color, {
				z = p6 + i * 2 + 1
			}),
			w = v3,
			h = v4,
			baseY = baseY
		})
	end

	return {
		x = p2,
		parts = parts,
		phase = math.random() * 10
	}
end

function Flames.tint(p, list)
	for k, part in p.parts do
		local v2 = list[k] or list[#list]
		part.base.BackgroundColor3 = v2
		part.tip.ImageColor3 = v2
	end
end

function Flames.animate(data, p: number, p2: number)
	local v2 = p * 9 + data.phase
	local v3 = math.sin(v2) * 0.14 + 1 + math.sin(v2 * 2.37) * 0.07 + (math.random() - 0.5) * 0.06
	local v4 = math.sin(p * 5.3 + data.phase) * p2

	for _, part in data.parts do
		local v5 = part.h * v3
		part.tip.Size = UDim2.fromOffset(part.w * 0.94, v5)
		part.tip.Position = UDim2.fromOffset(data.x + v4, part.baseY - v5 / 2)
		part.base.Size = UDim2.fromOffset(part.w * (0.96 + 0.04 * v3), part.w * 0.82)
	end
end

return Flames