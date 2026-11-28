local City = require(script.City)

return {
	City = City,
	CityArena = setmetatable({ props = false, roadSpacing = 8192 }, { __index = City }),
	Plaza = require(script.Plaza),
	Rooftop = require(script.Rooftop),
	Sea = require(script.Sea),
	SeaNight = require(script.SeaNight),
	ShipDeck = require(script.ShipDeck),
	Snow = require(script.Snow),
	StreetBelow = require(script.StreetBelow),
	StreetBelowNight = require(script.StreetBelowNight),
	Subway = require(script.Subway),
	SubwayPlatform = require(script.SubwayPlatform)
}