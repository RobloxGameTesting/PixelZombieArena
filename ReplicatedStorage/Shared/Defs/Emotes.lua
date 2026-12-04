local Thumbs = require(script.Parent.Thumbs)

local Emotes = {
	gap = 0.6,
	list = {
		{ id = "Hi", name = "Hi!", icon = "emoteHi", color = Color3.fromRGB(140, 205, 255) },
		{ id = "Haha", name = "Haha", icon = "emoteHaha", color = Color3.fromRGB(255, 214, 70) },
		{ id = "Love", name = "Love", icon = "emoteLove", color = Color3.fromRGB(255, 105, 160) },
		{ id = "Yay", name = "Yay!", icon = "emoteYay", color = Color3.fromRGB(255, 160, 64) },
		{ id = "Cry", name = "Cry", icon = "emoteCry", color = Color3.fromRGB(100, 175, 255) },
		{ id = "Angry", name = "Angry", icon = "emoteAngry", color = Color3.fromRGB(255, 90, 72) },
		{ id = "Huh", name = "Huh?", icon = "emoteHuh", color = Color3.fromRGB(130, 235, 190) },
		{
			id = "ThumbsUp",
			name = "Thumbs Up",
			icon = "emoteThumb",
			color = Color3.new(1, 1, 1),
			textColor = Color3.fromRGB(255, 196, 70),
			thumbs = Thumbs.emoteAt
		}
	},
	byId = {}
}

for k, item in Emotes.list do
	item.index = k
	Emotes.byId[item.id] = item
end

return Emotes