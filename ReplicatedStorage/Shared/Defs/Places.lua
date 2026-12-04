local Places = {}
Places.start = 133429828096108
Places.battle = 134888121143501
Places.split = true

function Places.ours(p): boolean
	return p == Places.start or p == Places.battle
end

function Places.inBattle(): boolean
	return game.PlaceId == Places.battle
end

return Places