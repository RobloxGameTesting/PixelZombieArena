local Sea = require(script.Parent.Sea)

local colors = {
	water = Color3.fromRGB(18, 46, 82),
	deep = Color3.fromRGB(10, 30, 60),
	shallow = Color3.fromRGB(30, 66, 104),
	wave = Color3.fromRGB(86, 132, 180),
	crest = Color3.fromRGB(214, 230, 255)
}

return {
	chunkSize = Sea.chunkSize,
	loadMargin = Sea.loadMargin,
	background = colors.water,
	poster = Sea.poster,
	drift = Sea.drift,
	colors = colors,
	decorate = Sea.decorator(colors),
	night = { color = Color3.fromRGB(8, 16, 40), transparency = 0.7 }
}