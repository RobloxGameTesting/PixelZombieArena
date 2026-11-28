local colors = { wall = Color3.fromRGB(38, 40, 46) }
return {
	chunkSize = 512,
	loadMargin = 0,
	background = colors.wall,
	poster = { x = 0, y = 0 },
	colors = colors,
	image = "rbxassetid://86162946176502",
	sprites = {
		Exit = {
			x = 0,
			y = 0,
			w = 324,
			h = 300,
			lamp = { 0.4985, 0.4921 },
			hazard = { 0.4971, 0.6839 }
		},
		Elevator = {
			x = 332,
			y = 0,
			w = 188,
			h = 240,
			lamp = { 0.5001, 0.4914 },
			hazard = { 0.4922, 0.7033 }
		},
		Booth = {
			x = 528,
			y = 0,
			w = 260,
			h = 260,
			body = 0.85,
			lamp = { 0.9014, 0.4186 },
			hazard = { 0.953, 0.448 }
		},
		Stairwell = {
			x = 0,
			y = 308,
			w = 232,
			h = 260,
			lamp = { 0.0797, 0.0543 },
			hazard = { 0.078, 0.4867 }
		},
		Pillar = { x = 240, y = 308, w = 80, h = 300 },
		Bench = { x = 328, y = 308, w = 223, h = 110 },
		Vending = { x = 559, y = 308, w = 145, h = 240 },
		Train = { x = 0, y = 616, w = 978, h = 225 }
	},
	decorate = function() end,
	night = { color = Color3.fromRGB(8, 12, 28), transparency = 0.62 }
}