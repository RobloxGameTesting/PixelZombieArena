return {
	legend = {
		o = { 18, 15, 28 },
		k = { 34, 34, 46 },
		d = { 62, 64, 80 },
		m = { 106, 110, 128 },
		l = { 166, 172, 190 },
		h = { 232, 236, 244 },
		w = { 36, 24, 30 },
		W = { 74, 34, 46 },
		r = { 196, 40, 62 },
		R = { 128, 22, 42 },
		g = { 222, 178, 74 },
		G = { 150, 108, 40 },
		n = { 255, 70, 90 },
		c = { 128, 132, 148 }
	},
	weapons = {
		throwingStars = {
			rows = {
				"......o......",
				".....oho.....",
				".....oho.....",
				"....ohhlo....",
				"...oohhloo...",
				".oohhhhllmoo.",
				"ohhhhhommmmmo",
				".oolllmdddoo.",
				"...oolmdoo...",
				"....ommdo....",
				".....omo.....",
				".....omo.....",
				"......o......"
			},
			grip = { 3, 6 },
			muzzle = { 13, 6 },
			hands = 1
		},
		kunaiVolley = {
			rows = {
				"...........oooo......",
				".ooooooooooklllooo...",
				"odddwrwrwrwklllllloo.",
				"od.drWrWrWrklllllhhho",
				"odddRwRwRwRkmmmmmmoo.",
				".ooooooooookmmmooo...",
				"...........oooo......"
			},
			grip = { 7, 3 },
			muzzle = { 21, 3 },
			hands = 1
		},
		crescentKatana = {
			rows = {
				"....................................",
				"..........oo.................ooooo..",
				".........oGGo..........oooooommmmho.",
				"ooooooooooVGooooooooooommmmmmrppppno",
				"GrwwrwwrwwgGgmmmmmmmmmmRRrrrrhlhhoo.",
				"gWrWWrWWrWgGGlllRRRRRRRhlhhhhoooo...",
				"GwwRwwRwwRgGohhhhhlhhhhoooooo.......",
				"oooooooooogGooooooooooo.............",
				".........oGGo.......................",
				"..........oro.......................",
				".........oRoro......................"
			},
			grip = { 4, 5 },
			support = { 8, 5 },
			muzzle = { 35, 3 },
			hands = 2,
			legend = {
				V = { 255, 236, 170 },
				p = { 255, 150, 176 }
			}
		},
		chainSickle = {
			rows = {
				"..........................",
				"..........................",
				"...................ooo....",
				"..................omllo...",
				".................omlhhlo..",
				"....ooooooooooooodlooohlo.",
				"...oggWWGWWWGWWggdo...ohho",
				"..ocGGwwwwwwwwwGGo....olho",
				".ocoooooooooooooo......ono",
				"..o.....................o.",
				".oco......................",
				"..ocoo.o.....o............",
				"...oococoo.oodo...........",
				".....o.oococdmo...........",
				".........o.ooo............",
				".........................."
			},
			grip = { 8, 6 },
			support = { 13, 6 },
			muzzle = { 25, 6 },
			hands = 2
		}
	},
	projectiles = {
		fx_proj_star = {
			frames = {
				{ "...o...", "..olo..", "ooolooo", "olhkdmo", "ooodooo", "..odo..", "...o..." },
				{ "oo...oo", "olo.odo", ".olodo.", "..oko..", ".odomo.", "odo.omo", "oo...oo" }
			},
			anchor = { 3, 3 },
			fps = 16
		},
		fx_proj_kunai = {
			frames = {
				{
					"........ooo.....",
					"ooooooookdlloo..",
					"o.oWrWrWkdmlhhlo",
					"ooooooookdmmoo..",
					"........ooo....."
				}
			},
			anchor = { 8, 2 },
			rotate = true
		},
		fx_proj_crescent = {
			frames = {
				{
					"RRRR..........",
					"ppppRR........",
					".rppppRR......",
					"...rwppRR..w..",
					"....rwppRR....",
					".....rwwpR....",
					"......rwppR...",
					".......rwpp...",
					".......rwwpR..",
					"........rwpR..",
					"........rwppRw",
					".........wwpR.",
					".........rwpR.",
					".........rwpR.",
					".........rwpR.",
					".........rwpR.",
					".........rwpR.",
					".........wwpR.",
					"........rwppRw",
					"........rwpR..",
					".......rwwpR..",
					".......rwpp...",
					"......rwppR...",
					".....rwwpR....",
					"....rwppRR....",
					"...rwppRR..w..",
					".rppppRR......",
					"ppppRR........",
					"RRRR.........."
				}
			},
			anchor = { 4, 14 },
			rotate = true,
			legend = {
				w = { 255, 246, 250 },
				p = { 255, 160, 190 },
				r = { 255, 70, 90 },
				R = { 150, 26, 56 }
			}
		},
		fx_proj_sickle = {
			frames = {
				{
					"...ooooo...",
					"..ollllho..",
					".old...oho.",
					".od.....oho",
					".od......ho",
					".od......no",
					"oggo.....o.",
					"oWWo.......",
					"oWWo.......",
					"oWWo.......",
					".oo........"
				},
				{
					".oooo......",
					"oWWWgoooo..",
					"oWWWgdddlo.",
					".oooo...dlo",
					".........lo",
					".........lo",
					".........lo",
					"........oho",
					".......oho.",
					"....onhho..",
					".....ooo..."
				},
				{
					"........oo.",
					".......oWWo",
					".......oWWo",
					".......oWWo",
					".o.....oggo",
					"on......do.",
					"oh......do.",
					"oho.....do.",
					".oho...dlo.",
					"..ohllllo..",
					"...ooooo..."
				},
				{
					"...ooo.....",
					"..ohhno....",
					".oho.......",
					"oho........",
					"ol.........",
					"ol.........",
					"ol.........",
					"old...oooo.",
					".oldddgWWWo",
					"..oooogWWWo",
					"......oooo."
				}
			},
			anchor = { 5, 5 },
			fps = 16
		}
	},
	crateIcon = {
		rows = {
			"........o..........",
			".......oPo..o......",
			"......opPpoopo.....",
			"...ooooopooppoo....",
			"..oTTTTTTTTTTTTo...",
			".otttttttttttttto..",
			"oNNNNNNNNNNNNNNNNo.",
			".ooooooooooooooooo.",
			"oVWWKNNNoooNNNKWWVo",
			"oWBBKBBolllolBKBBWo",
			"owBTKBomoolomoKBBwo",
			"oNTTTBollkklloBTTKo",
			"oNBBTKBomoolmoKBBKo",
			"oNBBBKBolllolBKBBKo",
			"owBBBKBBoooBBKBBBwo",
			"oWBBBKBBBBBBBKBBBWo",
			"oVWWKKKKKKKKKKKWWVo",
			".ooooooooooooooooo."
		},
		legend = {
			B = { 44, 18, 28 },
			N = { 26, 10, 18 },
			K = { 20, 8, 14 },
			T = { 255, 70, 90 },
			t = { 170, 30, 56 },
			W = { 222, 178, 74 },
			w = { 150, 108, 40 },
			V = { 255, 232, 160 },
			p = { 255, 170, 200 },
			P = { 255, 214, 228 },
			l = { 180, 186, 202 },
			m = { 110, 114, 132 },
			k = { 18, 15, 28 }
		}
	}
}