local Subway = require(script.Parent.Subway)

local v = {
	floor = Color3.fromRGB(120, 124, 130),
	joint = Color3.fromRGB(98, 102, 110),
	edgeLine = Color3.fromRGB(172, 176, 182),
	safety = Color3.fromRGB(196, 164, 66),
	ballast = Color3.fromRGB(60, 56, 52),
	sleeper = Color3.fromRGB(94, 76, 58),
	rail = Color3.fromRGB(184, 190, 198)
}

local SubwayPlatform = {
	chunkSize = Subway.chunkSize,
	loadMargin = Subway.loadMargin,
	background = Subway.background,
	poster = { x = 0, y = 0 }
}

local function drawPlatform(object)
	object:place(0, 327, 1400, 746, v.floor, { z = 10 })

	for i = -660, 699, 40 do
		object:place(i, 327, 1.5, 746, v.joint, { z = 11, transparency = 0.35 })
	end

	for i = -6, 699, 40 do
		object:place(0, i, 1400, 1.5, v.joint, { z = 11, transparency = 0.35 })
	end

	object:place(0, -44, 1400, 4, v.edgeLine, { z = 12 })
	object:place(0, -32.5, 1400, 9, v.safety, { z = 13 })
end

local function drawTrack(object)
	object:place(0, -106, 1400, 120, v.ballast, { z = 1 })

	for i = -689, 700, 22 do
		object:place(i, -90, 10, 60, v.sleeper, { z = 2 })
	end

	for _, v2 in { 58, 94 } do
		object:place(0, -166 + v2, 1400, 4, v.rail, { z = 4 })
	end
end

function SubwayPlatform.decorate(p, p2: number, p3: number, _)
	if p2 == 0 and p3 == 0 then
		drawPlatform(p)
		drawTrack(p)
	end
end

function SubwayPlatform.posterArt(parent)
	local train = Subway.sprites.Train
	local v2 = 560 * train.h / train.w
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Position = UDim2.fromScale(-340, -50 - v2)
	imageLabel.Size = UDim2.fromOffset(560, v2)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = Subway.image
	imageLabel.ImageRectOffset = Vector2.new(train.x, train.y)
	imageLabel.ImageRectSize = Vector2.new(train.w, train.h)
	imageLabel.ZIndex = 30
	imageLabel.Parent = parent
end

return SubwayPlatform