return {
	sheets = {
		roofV1_floor = {
			image = "rbxassetid://82791590006094",
			size = { 882, 594 },
			unit = 2.2222222
		},
		roofV1_roof = {
			image = "rbxassetid://98218488494703",
			size = { 1024, 160 },
			unit = 2.2222222
		},
		roofV1_night = {
			image = "rbxassetid://127727065528426",
			size = { 882, 594 },
			unit = 2.2222222
		},
		roofV1_floorboot = {
			image = "rbxassetid://83822346032343",
			size = { 882, 594 },
			unit = 2.2222222
		},
		roofV1_mapprops = {
			image = "rbxassetid://78756376564654",
			size = { 1024, 257 },
			unit = 2.2222222
		}
	},
	sprites = {
		map_Rooftops_floor = {
			sheet = "roofV1_floor",
			frames = {
				{ 0, 0, 882, 594 }
			},
			anchor = { 0, 0 }
		},
		decor_Helipad = {
			sheet = "roofV1_roof",
			frames = {
				{ 0, 0, 151, 151 }
			},
			anchor = { 75, 75 },
			points = {
				lights = {
					{ 141, 102 },
					{ 102, 141 },
					{ 47, 141 },
					{ 8, 102 },
					{ 8, 47 },
					{ 47, 8 },
					{ 102, 8 },
					{ 141, 47 }
				}
			}
		},
		prop_Sandbags_150 = {
			sheet = "roofV1_roof",
			frames = {
				{ 596, 0, 70, 15 }
			},
			anchor = { 1, 14 }
		},
		prop_Sandbags_170 = {
			sheet = "roofV1_roof",
			frames = {
				{ 668, 0, 79, 15 }
			},
			anchor = { 1, 14 }
		},
		prop_Crates_72 = {
			sheet = "roofV1_roof",
			frames = {
				{ 397, 0, 34, 32 }
			},
			anchor = { 1, 31 }
		},
		prop_StairHut_S = {
			sheet = "roofV1_roof",
			frames = {
				{ 243, 0, 34, 51 }
			},
			anchor = { 1, 44 },
			points = {
				lamp = { 16, 22 }
			}
		},
		prop_StairHut_E = {
			sheet = "roofV1_roof",
			frames = {
				{ 279, 0, 40, 45 }
			},
			anchor = { 1, 44 },
			points = {
				lamp = { 28, 19 }
			}
		},
		prop_AirCon_Fan = {
			sheet = "roofV1_roof",
			frames = {
				{ 321, 0, 36, 42 }
			},
			anchor = { 1, 41 }
		},
		prop_AirCon_Low = {
			sheet = "roofV1_roof",
			frames = {
				{ 433, 0, 36, 30 }
			},
			anchor = { 1, 29 }
		},
		prop_Crates = {
			sheet = "roofV1_roof",
			frames = {
				{ 359, 0, 36, 34 }
			},
			anchor = { 1, 33 }
		},
		prop_Sandbags = {
			sheet = "roofV1_roof",
			frames = {
				{ 749, 0, 79, 15 }
			},
			anchor = { 1, 14 }
		},
		prop_Penthouse_S = {
			sheet = "roofV1_roof",
			frames = {
				{ 153, 0, 88, 122 }
			},
			anchor = { 1, 115 },
			points = {
				lamp = { 43, 87 }
			}
		},
		map_Rooftops_lights = {
			sheet = "roofV1_night",
			frames = {
				{ 0, 0, 882, 594 }
			},
			anchor = { 0, 0 },
			night = true
		},
		map_Rooftops_floor_bootcamp = {
			sheet = "roofV1_floorboot",
			frames = {
				{ 0, 0, 882, 594 }
			},
			anchor = { 0, 0 }
		},
		prop_Sandbags_160 = {
			sheet = "roofV1_mapprops",
			frames = {
				{ 174, 209, 74, 15 }
			},
			anchor = { 1, 14 }
		},
		card_Rooftops = {
			sheet = "roofV1_mapprops",
			frames = {
				{ 522, 0, 134, 60 }
			},
			anchor = { 0, 0 }
		},
		cardmini_Rooftops = {
			sheet = "roofV1_mapprops",
			frames = {
				{ 250, 209, 32, 13 }
			},
			anchor = { 0, 0 }
		},
		card_Rooftops_night = {
			sheet = "roofV1_mapprops",
			frames = {
				{ 658, 0, 134, 60 }
			},
			anchor = { 0, 0 }
		},
		cardmini_Rooftops_night = {
			sheet = "roofV1_mapprops",
			frames = {
				{ 284, 209, 32, 13 }
			},
			anchor = { 0, 0 }
		}
	}
}