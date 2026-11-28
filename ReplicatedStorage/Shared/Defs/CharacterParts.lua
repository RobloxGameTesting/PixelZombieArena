return {
	height = 1300,
	atlasScale = 0.5,
	bones = {
		{ name = "torso", x = 0, y = -352 },
		{ name = "head", parent = "torso", x = -10, y = -363 },
		{
			name = "armL",
			parent = "torso",
			x = -80,
			y = -285,
			rest = 17.7
		},
		{
			name = "armR",
			parent = "torso",
			x = 78,
			y = -295,
			rest = -16.8
		},
		{ name = "handL", parent = "armL", x = 0, y = 286 },
		{ name = "handR", parent = "armR", x = 0, y = 286 },
		{ name = "legL", x = -65, y = -342 },
		{ name = "legR", x = 70, y = -342 },
		{ name = "eyeL", parent = "head", x = -45, y = -234 },
		{ name = "eyeR", parent = "head", x = 192, y = -226 },
		{ name = "browL", parent = "head", x = -34, y = -366 },
		{ name = "browR", parent = "head", x = 185, y = -360 },
		{ name = "nose", parent = "head", x = 130, y = -160 },
		{ name = "mouth", parent = "head", x = 102, y = -100 },
		{ name = "back", parent = "torso", x = 0, y = -170 },
		{ name = "neck", parent = "torso", x = -10, y = -363 }
	},
	slots = {
		{ name = "hairBack", bone = "head", mirror = false },
		{ name = "bag", bone = "back", mirror = false },
		{ name = "legR", bone = "legR", mirror = false },
		{ name = "pantsR", bone = "legR", mirror = false },
		{ name = "shoeR", bone = "legR", mirror = false },
		{ name = "legL", bone = "legL", mirror = false },
		{ name = "pantsL", bone = "legL", mirror = false },
		{ name = "shoeL", bone = "legL", mirror = false },
		{ name = "armR", bone = "armR", mirror = false },
		{ name = "sleeveR", bone = "armR", mirror = false },
		{ name = "torso", bone = "torso", mirror = false },
		{ name = "neck", bone = "neck", mirror = false },
		{ name = "waist", bone = "torso", mirror = false },
		{ name = "dress", bone = "torso", mirror = false },
		{ name = "top", bone = "torso", mirror = false },
		{ name = "armL", bone = "armL", mirror = false },
		{ name = "sleeveL", bone = "armL", mirror = false },
		{ name = "head", bone = "head", mirror = false },
		{ name = "browL", bone = "browL", mirror = false },
		{ name = "browR", bone = "browR", mirror = false },
		{ name = "eyeL", bone = "eyeL", mirror = false },
		{ name = "eyeR", bone = "eyeR", mirror = false },
		{ name = "nose", bone = "nose", mirror = false },
		{ name = "mouth", bone = "mouth", mirror = false },
		{ name = "hairFront", bone = "head", mirror = false },
		{ name = "weapon", bone = "handR", mirror = false },
		{ name = "hat", bone = "head", mirror = false },
		{ name = "hairOver", bone = "head", mirror = false }
	},
	atlases = {
		"rbxassetid://137905427458644",
		"rbxassetid://92654884307910",
		"rbxassetid://81342208716714",
		"rbxassetid://83002920654553",
		"rbxassetid://74578936071547",
		"rbxassetid://139206843066490",
		"rbxassetid://106036653358091",
		"rbxassetid://109070412164791"
	},
	parts = {
		body_head = {
			atlas = 5,
			rect = { 2, 2, 293, 298 },
			pivot = { 152, 304 },
			skin = "body_head_skin"
		},
		body_torso = {
			atlas = 5,
			rect = { 837, 596, 139, 214 },
			pivot = { 68, 191.5 },
			skin = "body_torso_skin"
		},
		body_neck = {
			atlas = 7,
			rect = { 134, 898, 55, 47 },
			pivot = { 30, 38 },
			skin = "body_neck_skin"
		},
		body_arm = {
			atlas = 6,
			rect = { 610, 424, 57, 194 },
			pivot = { 31, 27 },
			skin = "body_arm_skin"
		},
		body_leg = {
			atlas = 6,
			rect = { 478, 218, 63, 200 },
			pivot = { 32.5, 25 },
			skin = "body_leg_skin"
		},
		eye_hurt_L = {
			atlas = 7,
			rect = { 83, 836, 77, 59 },
			pivot = { 30, 26 }
		},
		eye_hurt_R = {
			atlas = 7,
			rect = { 253, 836, 53, 55 },
			pivot = { 19, 29 }
		},
		brow_hurt_L = {
			atlas = 7,
			rect = { 706, 949, 82, 32 },
			pivot = { 28, -3.5 }
		},
		brow_hurt_R = {
			atlas = 7,
			rect = { 921, 949, 50, 29 },
			pivot = { 24, -3.5 }
		},
		nose_basic = {
			atlas = 7,
			rect = { 594, 992, 13, 19 },
			pivot = { -3, 4 }
		},
		mouth_hurt = {
			atlas = 7,
			rect = { 515, 992, 62, 20 },
			pivot = { 32, 9 }
		},
		eye_basic_L = {
			atlas = 7,
			rect = { 116, 531, 109, 79 },
			pivot = { 46, 36 },
			iris = "eye_basic_L_iris"
		},
		eye_basic_R = {
			atlas = 7,
			rect = { 926, 531, 78, 76 },
			pivot = { 22, 42 },
			iris = "eye_basic_R_iris"
		},
		brow_basic_L = {
			atlas = 7,
			rect = { 726, 836, 69, 50 },
			pivot = { 27, 12.5 }
		},
		brow_basic_R = {
			atlas = 7,
			rect = { 797, 836, 43, 49 },
			pivot = { 10, 12.5 }
		},
		mouth_smile = {
			atlas = 7,
			rect = { 795, 992, 40, 17 },
			pivot = { 11, 5 }
		},
		eye_closed_L = {
			atlas = 7,
			rect = { 587, 898, 95, 45 },
			pivot = { 42, 22 }
		},
		eye_closed_R = {
			atlas = 7,
			rect = { 684, 898, 60, 45 },
			pivot = { 24, 30 }
		},
		eye_gentle_L = {
			atlas = 7,
			rect = { 671, 435, 112, 83 },
			pivot = { 51, 38 },
			iris = "eye_gentle_L_iris"
		},
		eye_gentle_R = {
			atlas = 7,
			rect = { 126, 613, 59, 75 },
			pivot = { 20, 39 },
			iris = "eye_gentle_R_iris"
		},
		brow_gentle_L = {
			atlas = 7,
			rect = { 339, 836, 75, 53 },
			pivot = { 32, 18.5 }
		},
		brow_gentle_R = {
			atlas = 7,
			rect = { 496, 836, 40, 51 },
			pivot = { 8, 13.5 }
		},
		nose_gentle = {
			atlas = 7,
			rect = { 683, 992, 13, 18 },
			pivot = { 1, 3 }
		},
		mouth_gentle = {
			atlas = 7,
			rect = { 837, 992, 40, 17 },
			pivot = { 15, 6 }
		},
		eye_gentle_closed_L = {
			atlas = 7,
			rect = { 842, 836, 98, 49 },
			pivot = { 45, 17 }
		},
		eye_gentle_closed_R = {
			atlas = 7,
			rect = { 746, 898, 61, 44 },
			pivot = { 23, 16 }
		},
		eye_sassy_L = {
			atlas = 7,
			rect = { 542, 613, 109, 73 },
			pivot = { 47, 29 },
			iris = "eye_sassy_L_iris"
		},
		eye_sassy_R = {
			atlas = 7,
			rect = { 541, 691, 57, 72 },
			pivot = { 18, 36 },
			iris = "eye_sassy_R_iris"
		},
		brow_sassy_L = {
			atlas = 7,
			rect = { 609, 992, 72, 19 },
			pivot = { 22, 0.5 }
		},
		brow_sassy_R = {
			atlas = 7,
			rect = { 267, 992, 40, 25 },
			pivot = { 9, 6.5 }
		},
		nose_sassy = {
			atlas = 8,
			rect = { 269, 2, 13, 12 },
			pivot = { -4, -3 }
		},
		mouth_sassy = {
			atlas = 7,
			rect = { 879, 992, 44, 16 },
			pivot = { 13, 8 }
		},
		eye_sassy_closed_L = {
			atlas = 7,
			rect = { 910, 898, 103, 41 },
			pivot = { 44, 15 }
		},
		eye_sassy_closed_R = {
			atlas = 7,
			rect = { 853, 898, 55, 42 },
			pivot = { 18, 17 }
		},
		eye_grin_L = {
			atlas = 7,
			rect = { 474, 531, 91, 77 },
			pivot = { 43, 38 },
			iris = "eye_grin_L_iris"
		},
		eye_grin_R = {
			atlas = 7,
			rect = { 2, 613, 60, 76 },
			pivot = { 26, 43 },
			iris = "eye_grin_R_iris"
		},
		brow_grin_L = {
			atlas = 7,
			rect = { 397, 898, 71, 46 },
			pivot = { 37, 10.5 }
		},
		brow_grin_R = {
			atlas = 7,
			rect = { 942, 836, 48, 49 },
			pivot = { 18, 14.5 }
		},
		nose_grin = {
			atlas = 7,
			rect = { 698, 992, 13, 18 },
			pivot = { 6, 5 }
		},
		mouth_grin = {
			atlas = 7,
			rect = { 58, 992, 56, 28 },
			pivot = { 31, 12 }
		},
		eye_grin_closed_L = {
			atlas = 7,
			rect = { 45, 898, 87, 48 },
			pivot = { 38, 21 }
		},
		eye_grin_closed_R = {
			atlas = 7,
			rect = { 35, 949, 56, 40 },
			pivot = { 24, 25 }
		},
		eye_calm_L = {
			atlas = 7,
			rect = { 2, 766, 104, 68 },
			pivot = { 38, 22 },
			iris = "eye_calm_L_iris"
		},
		eye_calm_R = {
			atlas = 7,
			rect = { 965, 691, 55, 70 },
			pivot = { 17, 32 },
			iris = "eye_calm_R_iris"
		},
		brow_calm_L = {
			atlas = 7,
			rect = { 713, 992, 80, 18 },
			pivot = { 20, -18.5 }
		},
		brow_calm_R = {
			atlas = 7,
			rect = { 309, 992, 47, 24 },
			pivot = { 12, -8.5 }
		},
		nose_calm = {
			atlas = 8,
			rect = { 284, 2, 12, 12 },
			pivot = { -7, -5 }
		},
		mouth_calm = {
			atlas = 8,
			rect = { 354, 2, 26, 10 },
			pivot = { 0, -1 }
		},
		eye_calm_closed_L = {
			atlas = 7,
			rect = { 537, 949, 84, 33 },
			pivot = { 33, -4 }
		},
		eye_calm_closed_R = {
			atlas = 7,
			rect = { 2, 992, 54, 29 },
			pivot = { 23, 0 }
		},
		eye_cocky_L = {
			atlas = 7,
			rect = { 662, 691, 100, 71 },
			pivot = { 37, 36 },
			iris = "eye_cocky_L_iris"
		},
		eye_cocky_R = {
			atlas = 7,
			rect = { 432, 766, 57, 67 },
			pivot = { 17, 41 },
			iris = "eye_cocky_R_iris"
		},
		brow_cocky_L = {
			atlas = 7,
			rect = { 790, 949, 75, 31 },
			pivot = { 15, -3.5 }
		},
		brow_cocky_R = {
			atlas = 7,
			rect = { 809, 898, 42, 44 },
			pivot = { 13, 4.5 }
		},
		nose_cocky = {
			atlas = 8,
			rect = { 298, 2, 13, 12 },
			pivot = { -6, 5 }
		},
		mouth_cocky = {
			atlas = 7,
			rect = { 358, 992, 52, 24 },
			pivot = { 20, 18 }
		},
		eye_cocky_closed_L = {
			atlas = 7,
			rect = { 304, 949, 87, 35 },
			pivot = { 33, 7 }
		},
		eye_cocky_closed_R = {
			atlas = 7,
			rect = { 247, 949, 55, 36 },
			pivot = { 23, 11 }
		},
		eye_sparkly_L = {
			atlas = 7,
			rect = { 446, 329, 113, 99 },
			pivot = { 63, 42 },
			iris = "eye_sparkly_L_iris"
		},
		eye_sparkly_R = {
			atlas = 7,
			rect = { 931, 180, 79, 105 },
			pivot = { 25, 57 },
			iris = "eye_sparkly_R_iris"
		},
		brow_sparkly_L = {
			atlas = 7,
			rect = { 470, 898, 68, 46 },
			pivot = { 42, 16.5 }
		},
		brow_sparkly_R = {
			atlas = 7,
			rect = { 538, 836, 44, 51 },
			pivot = { 13, 28.5 }
		},
		nose_sparkly = {
			atlas = 7,
			rect = { 447, 992, 15, 21 },
			pivot = { 4, 13 }
		},
		mouth_sparkly = {
			atlas = 7,
			rect = { 93, 949, 50, 38 },
			pivot = { 24, 18 }
		},
		eye_sparkly_closed_L = {
			atlas = 7,
			rect = { 567, 531, 100, 77 },
			pivot = { 54, 23 }
		},
		eye_sparkly_closed_R = {
			atlas = 7,
			rect = { 669, 531, 61, 77 },
			pivot = { 23, 31 }
		},
		eye_blush_L = {
			atlas = 7,
			rect = { 95, 435, 112, 92 },
			pivot = { 62, 35 },
			iris = "eye_blush_L_iris"
		},
		eye_blush_R = {
			atlas = 7,
			rect = { 2, 329, 78, 104 },
			pivot = { 25, 53 },
			iris = "eye_blush_R_iris"
		},
		brow_blush_L = {
			atlas = 7,
			rect = { 191, 898, 56, 47 },
			pivot = { 27, 11.5 }
		},
		brow_blush_R = {
			atlas = 7,
			rect = { 2, 898, 41, 49 },
			pivot = { 11, 18.5 }
		},
		nose_blush = {
			atlas = 8,
			rect = { 149, 2, 12, 14 },
			pivot = { 0, 2 }
		},
		mouth_blush = {
			atlas = 7,
			rect = { 179, 992, 86, 26 },
			pivot = { 62, 20 }
		},
		eye_blush_closed_L = {
			atlas = 7,
			rect = { 764, 691, 96, 71 },
			pivot = { 49, 14 }
		},
		eye_blush_closed_R = {
			atlas = 7,
			rect = { 600, 691, 60, 72 },
			pivot = { 22, 24 }
		},
		eye_fierce_L = {
			atlas = 7,
			rect = { 108, 766, 107, 68 },
			pivot = { 48, 34 },
			iris = "eye_fierce_L_iris"
		},
		eye_fierce_R = {
			atlas = 7,
			rect = { 217, 766, 59, 68 },
			pivot = { 19, 40 },
			iris = "eye_fierce_R_iris"
		},
		brow_fierce_L = {
			atlas = 7,
			rect = { 623, 949, 81, 33 },
			pivot = { 22, -5.5 }
		},
		brow_fierce_R = {
			atlas = 7,
			rect = { 393, 949, 49, 35 },
			pivot = { 14, 1.5 }
		},
		nose_fierce = {
			atlas = 7,
			rect = { 579, 992, 13, 20 },
			pivot = { -4, 11 }
		},
		mouth_fierce = {
			atlas = 7,
			rect = { 116, 992, 61, 27 },
			pivot = { 23, 18 }
		},
		eye_fierce_closed_L = {
			atlas = 7,
			rect = { 444, 949, 91, 35 },
			pivot = { 42, 15 }
		},
		eye_fierce_closed_R = {
			atlas = 7,
			rect = { 192, 949, 53, 37 },
			pivot = { 17, 19 }
		},
		eye_scar_L = {
			atlas = 7,
			rect = { 642, 180, 109, 114 },
			pivot = { 54, 57 },
			iris = "eye_scar_L_iris"
		},
		eye_scar_R = {
			atlas = 7,
			rect = { 925, 766, 62, 61 },
			pivot = { 23, 35 },
			iris = "eye_scar_R_iris"
		},
		brow_scar_L = {
			atlas = 7,
			rect = { 82, 329, 154, 104 },
			pivot = { 77, 44.5 }
		},
		brow_scar_R = {
			atlas = 7,
			rect = { 464, 992, 49, 21 },
			pivot = { 14, 0.5 }
		},
		nose_scar = {
			atlas = 7,
			rect = { 925, 992, 13, 16 },
			pivot = { -4, 7 }
		},
		mouth_scar = {
			atlas = 7,
			rect = { 940, 992, 46, 15 },
			pivot = { 22, 12 }
		},
		eye_scar_closed_L = {
			atlas = 7,
			rect = { 753, 180, 95, 114 },
			pivot = { 43, 57 }
		},
		eye_scar_closed_R = {
			atlas = 7,
			rect = { 867, 949, 52, 30 },
			pivot = { 18, 18 }
		},
		hair_ponytail_front = {
			atlas = 4,
			rect = { 328, 354, 324, 322 },
			pivot = { 167, 319 }
		},
		hair_ponytail_back = {
			atlas = 2,
			rect = { 2, 2, 474, 514 },
			pivot = { 257, 395 }
		},
		hair_long_front = {
			atlas = 4,
			rect = { 360, 2, 324, 332 },
			pivot = { 167, 319 }
		},
		hair_long_back = {
			atlas = 1,
			rect = { 521, 2, 405, 545 },
			pivot = { 232, 351 }
		},
		hair_bob_front = {
			atlas = 4,
			rect = { 686, 2, 324, 324 },
			pivot = { 167, 319 }
		},
		hair_bob_back = {
			atlas = 3,
			rect = { 2, 394, 398, 386 },
			pivot = { 220, 358 }
		},
		hair_short_front = {
			atlas = 5,
			rect = { 297, 2, 316, 297 },
			pivot = { 163, 319 }
		},
		hair_short_back = {
			atlas = 3,
			rect = { 402, 394, 361, 353 },
			pivot = { 207, 358 }
		},
		hair_spiky_front = {
			atlas = 5,
			rect = { 615, 2, 320, 292 },
			pivot = { 163, 319 }
		},
		hair_spiky_back = {
			atlas = 3,
			rect = { 2, 2, 410, 390 },
			pivot = { 217, 396 }
		},
		hair_wolf_front = {
			atlas = 4,
			rect = { 2, 354, 324, 324 },
			pivot = { 167, 319 }
		},
		hair_wolf_back = {
			atlas = 2,
			rect = { 419, 518, 440, 429 },
			pivot = { 231, 393 }
		},
		hair_twintails_front = {
			atlas = 4,
			rect = { 2, 680, 324, 308 },
			pivot = { 167, 319 }
		},
		hair_twintails_back = {
			atlas = 1,
			rect = { 2, 2, 517, 555 },
			pivot = { 280, 356 }
		},
		hair_twintails_over = {
			atlas = 7,
			rect = { 231, 180, 78, 132 },
			pivot = { 97, 18 }
		},
		hair_halfup_front = {
			atlas = 4,
			rect = { 654, 354, 324, 320 },
			pivot = { 167, 319 }
		},
		hair_halfup_back = {
			atlas = 2,
			rect = { 478, 2, 508, 459 },
			pivot = { 282, 404 }
		},
		jacket_top = {
			atlas = 7,
			rect = { 655, 2, 131, 157 },
			pivot = { 58, 190.5 }
		},
		cargo_waist = {
			atlas = 7,
			rect = { 209, 435, 147, 91 },
			pivot = { 68, 60.5 }
		},
		jacket_sleeve = {
			atlas = 7,
			rect = { 463, 435, 61, 88 },
			pivot = { 34, 37 }
		},
		cargo_leg = {
			atlas = 6,
			rect = { 785, 820, 71, 177 },
			pivot = { 37.5, 32 }
		},
		jacket_torso_base = {
			atlas = 6,
			rect = { 2, 2, 139, 214 },
			pivot = { 68, 191.5 },
			skin = "jacket_torso_base_skin"
		},
		jacket_leg_base = {
			atlas = 6,
			rect = { 543, 218, 63, 200 },
			pivot = { 32.5, 25 },
			skin = "jacket_leg_base_skin"
		},
		tactical_top = {
			atlas = 6,
			rect = { 743, 626, 137, 190 },
			pivot = { 58, 187.5 },
			skin = "tactical_top_skin"
		},
		tactical_waist = {
			atlas = 7,
			rect = { 561, 329, 157, 95 },
			pivot = { 70, 60.5 },
			skin = "tactical_waist_skin"
		},
		tactical_sleeve = {
			atlas = 6,
			rect = { 2, 820, 82, 189 },
			pivot = { 52, 48 },
			skin = "tactical_sleeve_skin"
		},
		tactical_leg = {
			atlas = 6,
			rect = { 715, 820, 68, 181 },
			pivot = { 39.5, 36 }
		},
		tactical_torso_base = {
			atlas = 6,
			rect = { 143, 2, 139, 214 },
			pivot = { 68, 191.5 },
			skin = "tactical_torso_base_skin"
		},
		tactical_leg_base = {
			atlas = 6,
			rect = { 608, 218, 61, 200 },
			pivot = { 32.5, 25 },
			skin = "tactical_leg_base_skin"
		},
		biker_top = {
			atlas = 7,
			rect = { 870, 2, 125, 151 },
			pivot = { 59, 183.5 },
			skin = "biker_top_skin"
		},
		biker_waist = {
			atlas = 7,
			rect = { 491, 766, 135, 67 },
			pivot = { 62, 60.5 }
		},
		biker_sleeve = {
			atlas = 6,
			rect = { 581, 820, 67, 183 },
			pivot = { 35, 49 },
			skin = "biker_sleeve_skin"
		},
		biker_leg = {
			atlas = 6,
			rect = { 858, 820, 69, 177 },
			pivot = { 39.5, 32 },
			skin = "biker_leg_skin"
		},
		biker_torso_base = {
			atlas = 6,
			rect = { 334, 424, 133, 197 },
			pivot = { 62, 191.5 },
			skin = "biker_torso_base_skin"
		},
		biker_leg_base = {
			atlas = 6,
			rect = { 671, 218, 61, 200 },
			pivot = { 32.5, 25 },
			skin = "biker_leg_base_skin"
		},
		police_top = {
			atlas = 7,
			rect = { 450, 2, 131, 162 },
			pivot = { 66, 189.5 },
			skin = "police_top_skin"
		},
		police_waist = {
			atlas = 7,
			rect = { 337, 531, 135, 78 },
			pivot = { 62, 60.5 }
		},
		police_sleeve = {
			atlas = 7,
			rect = { 372, 329, 72, 100 },
			pivot = { 37, 24 },
			skin = "police_sleeve_skin"
		},
		police_leg = {
			atlas = 6,
			rect = { 510, 820, 69, 184 },
			pivot = { 39.5, 39 }
		},
		police_torso_base = {
			atlas = 6,
			rect = { 565, 2, 133, 207 },
			pivot = { 62, 191.5 },
			skin = "police_torso_base_skin"
		},
		police_leg_base = {
			atlas = 6,
			rect = { 734, 218, 61, 200 },
			pivot = { 32.5, 25 },
			skin = "police_leg_base_skin"
		},
		skeleton_top = {
			atlas = 6,
			rect = { 250, 820, 132, 187 },
			pivot = { 59, 189.5 },
			skin = "skeleton_top_skin"
		},
		skeleton_waist = {
			atlas = 7,
			rect = { 526, 435, 143, 88 },
			pivot = { 69, 61.5 }
		},
		skeleton_sleeve = {
			atlas = 6,
			rect = { 544, 424, 64, 195 },
			pivot = { 32, 51 },
			skin = "skeleton_sleeve_skin"
		},
		skeleton_leg = {
			atlas = 6,
			rect = { 718, 424, 67, 192 },
			pivot = { 39.5, 45 }
		},
		skeleton_torso_base = {
			atlas = 6,
			rect = { 284, 2, 138, 214 },
			pivot = { 67, 191.5 },
			skin = "skeleton_torso_base_skin"
		},
		skeleton_leg_base = {
			atlas = 6,
			rect = { 797, 218, 61, 200 },
			pivot = { 32.5, 25 },
			skin = "skeleton_leg_base_skin"
		},
		necro_top = {
			atlas = 5,
			rect = { 682, 596, 153, 220 },
			pivot = { 75, 189.5 },
			skin = "necro_top_skin"
		},
		necro_waist = {
			atlas = 7,
			rect = { 187, 613, 137, 75 },
			pivot = { 66, 60.5 }
		},
		necro_sleeve = {
			atlas = 6,
			rect = { 86, 820, 68, 189 },
			pivot = { 33, 47 }
		},
		necro_leg = {
			atlas = 6,
			rect = { 882, 626, 67, 190 },
			pivot = { 33.5, 44 }
		},
		necro_torso_base = {
			atlas = 6,
			rect = { 840, 2, 136, 205 },
			pivot = { 66, 191.5 },
			skin = "necro_torso_base_skin"
		},
		necro_leg_base = {
			atlas = 6,
			rect = { 860, 218, 63, 200 },
			pivot = { 32.5, 25 },
			skin = "necro_leg_base_skin"
		},
		techwear_waist = {
			atlas = 7,
			rect = { 278, 766, 152, 68 },
			pivot = { 69, 52.5 }
		},
		techwear_sleeve = {
			atlas = 6,
			rect = { 435, 820, 73, 185 },
			pivot = { 39, 47 },
			skin = "techwear_sleeve_skin"
		},
		techwear_leg = {
			atlas = 6,
			rect = { 925, 218, 69, 200 },
			pivot = { 35.5, 44 },
			skin = "techwear_leg_skin"
		},
		techwear_torso_base = {
			atlas = 6,
			rect = { 700, 2, 138, 206 },
			pivot = { 67, 191.5 },
			skin = "techwear_torso_base_skin"
		},
		techwear_leg_base = {
			atlas = 6,
			rect = { 2, 424, 63, 200 },
			pivot = { 32.5, 25 },
			skin = "techwear_leg_base_skin"
		},
		techwear_dress = {
			atlas = 6,
			rect = { 557, 626, 135, 191 },
			pivot = { 60, 201 },
			skin = "techwear_dress_skin"
		},
		puffer_waist = {
			atlas = 7,
			rect = { 386, 613, 154, 74 },
			pivot = { 69, 60.5 }
		},
		puffer_sleeve = {
			atlas = 6,
			rect = { 156, 820, 92, 189 },
			pivot = { 47, 44 },
			skin = "puffer_sleeve_skin"
		},
		puffer_leg = {
			atlas = 6,
			rect = { 262, 424, 70, 199 },
			pivot = { 36.5, 44 },
			skin = "puffer_leg_skin"
		},
		puffer_torso_base = {
			atlas = 6,
			rect = { 2, 218, 138, 204 },
			pivot = { 67, 191.5 },
			skin = "puffer_torso_base_skin"
		},
		puffer_leg_base = {
			atlas = 6,
			rect = { 67, 424, 63, 200 },
			pivot = { 32.5, 25 },
			skin = "puffer_leg_base_skin"
		},
		puffer_dress = {
			atlas = 6,
			rect = { 318, 218, 158, 203 },
			pivot = { 60, 189 },
			skin = "puffer_dress_skin"
		},
		sailor_dress = {
			atlas = 6,
			rect = { 142, 218, 174, 204 },
			pivot = { 82, 183 },
			skin = "sailor_dress_skin"
		},
		sailor_sleeve = {
			atlas = 7,
			rect = { 933, 435, 60, 80 },
			pivot = { 31, 37 }
		},
		sailor_leg = {
			atlas = 7,
			rect = { 583, 2, 70, 162 },
			pivot = { 34.5, -30 }
		},
		sailor_torso_base = {
			atlas = 7,
			rect = { 2, 180, 122, 147 },
			pivot = { 58, 191.5 },
			skin = "sailor_torso_base_skin"
		},
		sailor_leg_base = {
			atlas = 6,
			rect = { 132, 424, 63, 200 },
			pivot = { 32.5, 25 },
			skin = "sailor_leg_base_skin"
		},
		ranger_dress = {
			atlas = 4,
			rect = { 699, 680, 207, 302 },
			pivot = { 101, 211 },
			skin = "ranger_dress_skin"
		},
		ranger_waist = {
			atlas = 7,
			rect = { 720, 329, 148, 95 },
			pivot = { 69, 60.5 }
		},
		ranger_sleeve = {
			atlas = 6,
			rect = { 650, 820, 63, 182 },
			pivot = { 36, 41 }
		},
		ranger_leg = {
			atlas = 6,
			rect = { 469, 424, 73, 197 },
			pivot = { 39.5, 40 },
			skin = "ranger_leg_skin"
		},
		ranger_torso_base = {
			atlas = 6,
			rect = { 424, 2, 139, 214 },
			pivot = { 68, 191.5 },
			skin = "ranger_torso_base_skin"
		},
		ranger_leg_base = {
			atlas = 6,
			rect = { 197, 424, 63, 200 },
			pivot = { 32.5, 25 },
			skin = "ranger_leg_base_skin"
		},
		boots_combat = {
			atlas = 7,
			rect = { 850, 180, 79, 112 },
			pivot = { 33.5, -80 }
		},
		shoes_hightop = {
			atlas = 7,
			rect = { 2, 435, 91, 94 },
			pivot = { 39.5, -98 }
		},
		boots_long = {
			atlas = 7,
			rect = { 311, 180, 87, 132 },
			pivot = { 34.5, -60 }
		},
		boots_rain = {
			atlas = 7,
			rect = { 509, 180, 83, 116 },
			pivot = { 38.5, -76 }
		},
		shoes_bone = {
			atlas = 7,
			rect = { 785, 435, 80, 83 },
			pivot = { 33.5, -109 }
		},
		boots_necro = {
			atlas = 7,
			rect = { 788, 2, 80, 152 },
			pivot = { 36.5, -40 }
		},
		shoes_maryjane = {
			atlas = 7,
			rect = { 870, 329, 99, 95 },
			pivot = { 39.5, -97 }
		},
		boots_fur = {
			atlas = 7,
			rect = { 126, 180, 103, 134 },
			pivot = { 39.5, -58 }
		},
		shoes_neon = {
			atlas = 7,
			rect = { 358, 435, 103, 90 },
			pivot = { 39.5, -102 }
		},
		hat_cap = {
			atlas = 5,
			rect = { 469, 302, 414, 244 },
			pivot = { 175, 410 }
		},
		hat_beanie = {
			atlas = 4,
			rect = { 328, 680, 369, 308 },
			pivot = { 184, 417 }
		},
		hat_helmet = {
			atlas = 2,
			rect = { 2, 518, 415, 445 },
			pivot = { 217, 416 }
		},
		hat_fox = {
			atlas = 5,
			rect = { 2, 596, 339, 227 },
			pivot = { 179, 438 },
			accent = "hat_fox_accent"
		},
		hat_catphones = {
			atlas = 3,
			rect = { 414, 2, 376, 388 },
			pivot = { 227, 420 },
			accent = "hat_catphones_accent"
		},
		hat_crown_gold = {
			atlas = 7,
			rect = { 2, 2, 222, 176 },
			pivot = { 140, 449 }
		},
		hat_crown_silver = {
			atlas = 7,
			rect = { 226, 2, 222, 176 },
			pivot = { 140, 449 }
		},
		gun_pistol = {
			atlas = 7,
			rect = { 238, 329, 132, 102 },
			pivot = { 35, 54 }
		},
		body_head_skin = {
			atlas = 5,
			rect = { 2, 302, 283, 292 },
			pivot = { 147, 298 }
		},
		body_torso_skin = {
			atlas = 7,
			rect = { 653, 613, 75, 73 },
			pivot = { 54, 186.5 }
		},
		body_neck_skin = {
			atlas = 7,
			rect = { 249, 898, 41, 47 },
			pivot = { 21, 38 }
		},
		body_arm_skin = {
			atlas = 6,
			rect = { 384, 820, 49, 186 },
			pivot = { 27, 22 }
		},
		body_leg_skin = {
			atlas = 6,
			rect = { 787, 424, 55, 192 },
			pivot = { 28.5, 21 }
		},
		eye_basic_L_iris = {
			atlas = 7,
			rect = { 227, 531, 108, 79 },
			pivot = { 46, 36 }
		},
		eye_basic_R_iris = {
			atlas = 7,
			rect = { 326, 613, 58, 75 },
			pivot = { 20, 41 }
		},
		eye_gentle_L_iris = {
			atlas = 7,
			rect = { 786, 766, 50, 64 },
			pivot = { 0, 25 }
		},
		eye_gentle_R_iris = {
			atlas = 7,
			rect = { 162, 836, 36, 59 },
			pivot = { 11, 26 }
		},
		eye_sassy_L_iris = {
			atlas = 7,
			rect = { 540, 898, 45, 46 },
			pivot = { -4, 5 }
		},
		eye_sassy_R_iris = {
			atlas = 7,
			rect = { 292, 898, 27, 47 },
			pivot = { 11, 14 }
		},
		eye_grin_L_iris = {
			atlas = 7,
			rect = { 732, 531, 91, 77 },
			pivot = { 43, 38 }
		},
		eye_grin_R_iris = {
			atlas = 7,
			rect = { 64, 613, 60, 76 },
			pivot = { 26, 43 }
		},
		eye_calm_L_iris = {
			atlas = 7,
			rect = { 321, 898, 74, 47 },
			pivot = { 17, 4 }
		},
		eye_calm_R_iris = {
			atlas = 7,
			rect = { 584, 836, 45, 51 },
			pivot = { 12, 15 }
		},
		eye_cocky_L_iris = {
			atlas = 7,
			rect = { 862, 691, 101, 71 },
			pivot = { 38, 36 }
		},
		eye_cocky_R_iris = {
			atlas = 7,
			rect = { 628, 766, 54, 67 },
			pivot = { 17, 41 }
		},
		eye_sparkly_L_iris = {
			atlas = 7,
			rect = { 684, 766, 56, 67 },
			pivot = { 17, 29 }
		},
		eye_sparkly_R_iris = {
			atlas = 7,
			rect = { 742, 766, 42, 67 },
			pivot = { 16, 42 }
		},
		eye_blush_L_iris = {
			atlas = 7,
			rect = { 2, 531, 112, 80 },
			pivot = { 62, 35 }
		},
		eye_blush_R_iris = {
			atlas = 7,
			rect = { 867, 435, 64, 81 },
			pivot = { 24, 53 }
		},
		eye_fierce_L_iris = {
			atlas = 7,
			rect = { 631, 836, 54, 51 },
			pivot = { 4, 19 }
		},
		eye_fierce_R_iris = {
			atlas = 7,
			rect = { 687, 836, 37, 51 },
			pivot = { 14, 26 }
		},
		eye_scar_L_iris = {
			atlas = 7,
			rect = { 145, 949, 45, 38 },
			pivot = { 5, 10 }
		},
		eye_scar_R_iris = {
			atlas = 7,
			rect = { 2, 949, 31, 41 },
			pivot = { 15, 18 }
		},
		jacket_torso_base_skin = {
			atlas = 7,
			rect = { 730, 613, 75, 73 },
			pivot = { 54, 186.5 }
		},
		jacket_leg_base_skin = {
			atlas = 6,
			rect = { 844, 424, 55, 192 },
			pivot = { 28.5, 21 }
		},
		tactical_top_skin = {
			atlas = 7,
			rect = { 838, 766, 85, 63 },
			pivot = { 54, 170.5 }
		},
		tactical_waist_skin = {
			atlas = 8,
			rect = { 2, 2, 100, 15 },
			pivot = { 37, 60.5 }
		},
		tactical_sleeve_skin = {
			atlas = 8,
			rect = { 163, 2, 33, 13 },
			pivot = { 20, -123 }
		},
		tactical_torso_base_skin = {
			atlas = 7,
			rect = { 807, 613, 75, 73 },
			pivot = { 54, 186.5 }
		},
		tactical_leg_base_skin = {
			atlas = 6,
			rect = { 901, 424, 55, 192 },
			pivot = { 28.5, 21 }
		},
		biker_top_skin = {
			atlas = 7,
			rect = { 416, 836, 78, 53 },
			pivot = { 54, 169.5 }
		},
		biker_sleeve_skin = {
			atlas = 8,
			rect = { 198, 2, 34, 13 },
			pivot = { 21, -120 }
		},
		biker_leg_skin = {
			atlas = 7,
			rect = { 594, 180, 46, 115 },
			pivot = { 25.5, -27 }
		},
		biker_torso_base_skin = {
			atlas = 7,
			rect = { 884, 613, 75, 73 },
			pivot = { 54, 186.5 }
		},
		biker_leg_base_skin = {
			atlas = 6,
			rect = { 958, 424, 55, 192 },
			pivot = { 28.5, 21 }
		},
		police_top_skin = {
			atlas = 7,
			rect = { 2, 836, 79, 60 },
			pivot = { 59, 170.5 }
		},
		police_sleeve_skin = {
			atlas = 7,
			rect = { 412, 992, 33, 24 },
			pivot = { 18, -52 }
		},
		police_torso_base_skin = {
			atlas = 7,
			rect = { 2, 691, 75, 73 },
			pivot = { 54, 186.5 }
		},
		police_leg_base_skin = {
			atlas = 6,
			rect = { 2, 626, 55, 192 },
			pivot = { 28.5, 21 }
		},
		skeleton_top_skin = {
			atlas = 7,
			rect = { 200, 836, 51, 57 },
			pivot = { 54, 168.5 }
		},
		skeleton_sleeve_skin = {
			atlas = 8,
			rect = { 313, 2, 39, 11 },
			pivot = { 22, -125 }
		},
		skeleton_torso_base_skin = {
			atlas = 7,
			rect = { 79, 691, 75, 73 },
			pivot = { 54, 186.5 }
		},
		skeleton_leg_base_skin = {
			atlas = 6,
			rect = { 59, 626, 55, 192 },
			pivot = { 28.5, 21 }
		},
		necro_top_skin = {
			atlas = 6,
			rect = { 116, 626, 104, 192 },
			pivot = { 68, 171.5 }
		},
		necro_torso_base_skin = {
			atlas = 7,
			rect = { 156, 691, 75, 73 },
			pivot = { 54, 186.5 }
		},
		necro_leg_base_skin = {
			atlas = 6,
			rect = { 222, 626, 55, 192 },
			pivot = { 28.5, 21 }
		},
		techwear_sleeve_skin = {
			atlas = 8,
			rect = { 234, 2, 33, 13 },
			pivot = { 11, -125 }
		},
		techwear_leg_skin = {
			atlas = 6,
			rect = { 694, 626, 47, 191 },
			pivot = { 24.5, 40 }
		},
		techwear_torso_base_skin = {
			atlas = 7,
			rect = { 233, 691, 75, 73 },
			pivot = { 54, 186.5 }
		},
		techwear_leg_base_skin = {
			atlas = 6,
			rect = { 279, 626, 55, 192 },
			pivot = { 28.5, 21 }
		},
		techwear_dress_skin = {
			atlas = 7,
			rect = { 308, 836, 29, 55 },
			pivot = { 54, 169 }
		},
		puffer_sleeve_skin = {
			atlas = 8,
			rect = { 104, 2, 43, 15 },
			pivot = { 17, -130 }
		},
		puffer_leg_skin = {
			atlas = 6,
			rect = { 669, 424, 47, 194 },
			pivot = { 25.5, 40 }
		},
		puffer_torso_base_skin = {
			atlas = 7,
			rect = { 310, 691, 75, 73 },
			pivot = { 54, 186.5 }
		},
		puffer_leg_base_skin = {
			atlas = 6,
			rect = { 336, 626, 55, 192 },
			pivot = { 28.5, 21 }
		},
		puffer_dress_skin = {
			atlas = 7,
			rect = { 400, 180, 107, 120 },
			pivot = { 48, 171 }
		},
		sailor_dress_skin = {
			atlas = 7,
			rect = { 825, 531, 99, 77 },
			pivot = { 55, 167 }
		},
		sailor_torso_base_skin = {
			atlas = 7,
			rect = { 387, 691, 75, 73 },
			pivot = { 54, 186.5 }
		},
		sailor_leg_base_skin = {
			atlas = 6,
			rect = { 393, 626, 55, 192 },
			pivot = { 28.5, 21 }
		},
		ranger_dress_skin = {
			atlas = 5,
			rect = { 287, 302, 180, 291 },
			pivot = { 83, 201 }
		},
		ranger_leg_skin = {
			atlas = 6,
			rect = { 450, 626, 48, 192 },
			pivot = { 24.5, 36 }
		},
		ranger_torso_base_skin = {
			atlas = 7,
			rect = { 464, 691, 75, 73 },
			pivot = { 54, 186.5 }
		},
		ranger_leg_base_skin = {
			atlas = 6,
			rect = { 500, 626, 55, 192 },
			pivot = { 28.5, 21 }
		},
		hat_fox_accent = {
			atlas = 5,
			rect = { 343, 596, 337, 224 },
			pivot = { 177, 437 }
		},
		hat_catphones_accent = {
			atlas = 4,
			rect = { 2, 2, 356, 350 },
			pivot = { 223, 397 }
		}
	},
	items = {
		Base = {
			category = "base",
			name = "Default",
			pieces = {
				head = "body_head",
				torso = "body_torso",
				neck = "body_neck",
				armL = "body_arm",
				armR = "body_arm",
				legL = "body_leg",
				legR = "body_leg"
			}
		},
		face_hurt = {
			category = "face",
			name = "Ouch",
			reaction = true,
			pieces = {
				eyeL = "eye_hurt_L",
				eyeR = "eye_hurt_R",
				browL = "brow_hurt_L",
				browR = "brow_hurt_R",
				nose = "nose_basic",
				mouth = "mouth_hurt"
			}
		},
		face_basic = {
			category = "face",
			name = "Basic",
			order = 1,
			pieces = {
				eyeL = "eye_basic_L",
				eyeR = "eye_basic_R",
				browL = "brow_basic_L",
				browR = "brow_basic_R",
				nose = "nose_basic",
				mouth = "mouth_smile"
			},
			blink = { eyeL = "eye_closed_L", eyeR = "eye_closed_R" }
		},
		face_gentle = {
			category = "face",
			name = "Gentle",
			order = 2,
			pieces = {
				eyeL = "eye_gentle_L",
				eyeR = "eye_gentle_R",
				browL = "brow_gentle_L",
				browR = "brow_gentle_R",
				nose = "nose_gentle",
				mouth = "mouth_gentle"
			},
			blink = { eyeL = "eye_gentle_closed_L", eyeR = "eye_gentle_closed_R" }
		},
		face_sassy = {
			category = "face",
			name = "Sassy",
			order = 3,
			pieces = {
				eyeL = "eye_sassy_L",
				eyeR = "eye_sassy_R",
				browL = "brow_sassy_L",
				browR = "brow_sassy_R",
				nose = "nose_sassy",
				mouth = "mouth_sassy"
			},
			blink = { eyeL = "eye_sassy_closed_L", eyeR = "eye_sassy_closed_R" }
		},
		face_grin = {
			category = "face",
			name = "Grin",
			order = 4,
			pieces = {
				eyeL = "eye_grin_L",
				eyeR = "eye_grin_R",
				browL = "brow_grin_L",
				browR = "brow_grin_R",
				nose = "nose_grin",
				mouth = "mouth_grin"
			},
			blink = { eyeL = "eye_grin_closed_L", eyeR = "eye_grin_closed_R" }
		},
		face_calm = {
			category = "face",
			name = "Calm",
			order = 5,
			pieces = {
				eyeL = "eye_calm_L",
				eyeR = "eye_calm_R",
				browL = "brow_calm_L",
				browR = "brow_calm_R",
				nose = "nose_calm",
				mouth = "mouth_calm"
			},
			blink = { eyeL = "eye_calm_closed_L", eyeR = "eye_calm_closed_R" }
		},
		face_cocky = {
			category = "face",
			name = "Cocky",
			order = 6,
			pieces = {
				eyeL = "eye_cocky_L",
				eyeR = "eye_cocky_R",
				browL = "brow_cocky_L",
				browR = "brow_cocky_R",
				nose = "nose_cocky",
				mouth = "mouth_cocky"
			},
			blink = { eyeL = "eye_cocky_closed_L", eyeR = "eye_cocky_closed_R" }
		},
		face_sparkly = {
			category = "face",
			name = "Sparkly",
			order = 7,
			pieces = {
				eyeL = "eye_sparkly_L",
				eyeR = "eye_sparkly_R",
				browL = "brow_sparkly_L",
				browR = "brow_sparkly_R",
				nose = "nose_sparkly",
				mouth = "mouth_sparkly"
			},
			blink = { eyeL = "eye_sparkly_closed_L", eyeR = "eye_sparkly_closed_R" }
		},
		face_blush = {
			category = "face",
			name = "Blush",
			order = 8,
			pieces = {
				eyeL = "eye_blush_L",
				eyeR = "eye_blush_R",
				browL = "brow_blush_L",
				browR = "brow_blush_R",
				nose = "nose_blush",
				mouth = "mouth_blush"
			},
			blink = { eyeL = "eye_blush_closed_L", eyeR = "eye_blush_closed_R" }
		},
		face_fierce = {
			category = "face",
			name = "Fierce",
			order = 9,
			pieces = {
				eyeL = "eye_fierce_L",
				eyeR = "eye_fierce_R",
				browL = "brow_fierce_L",
				browR = "brow_fierce_R",
				nose = "nose_fierce",
				mouth = "mouth_fierce"
			},
			blink = { eyeL = "eye_fierce_closed_L", eyeR = "eye_fierce_closed_R" }
		},
		face_scar = {
			category = "face",
			name = "Scar",
			order = 10,
			pieces = {
				eyeL = "eye_scar_L",
				eyeR = "eye_scar_R",
				browL = "brow_scar_L",
				browR = "brow_scar_R",
				nose = "nose_scar",
				mouth = "mouth_scar"
			},
			blink = { eyeL = "eye_scar_closed_L", eyeR = "eye_scar_closed_R" }
		},
		hair_ponytail = {
			category = "hair",
			name = "Ponytail",
			order = 1,
			tint = true,
			pieces = { hairFront = "hair_ponytail_front", hairBack = "hair_ponytail_back" }
		},
		hair_long = {
			category = "hair",
			name = "Long",
			order = 2,
			tint = true,
			pieces = { hairFront = "hair_long_front", hairBack = "hair_long_back" }
		},
		hair_bob = {
			category = "hair",
			name = "Bob",
			order = 3,
			tint = true,
			pieces = { hairFront = "hair_bob_front", hairBack = "hair_bob_back" }
		},
		hair_short = {
			category = "hair",
			name = "Short",
			order = 4,
			tint = true,
			pieces = { hairFront = "hair_short_front", hairBack = "hair_short_back" }
		},
		hair_spiky = {
			category = "hair",
			name = "Spiky",
			order = 5,
			tint = true,
			pieces = { hairFront = "hair_spiky_front", hairBack = "hair_spiky_back" }
		},
		hair_wolf = {
			category = "hair",
			name = "Wolf Cut",
			order = 6,
			tint = true,
			pieces = { hairFront = "hair_wolf_front", hairBack = "hair_wolf_back" }
		},
		hair_twintails = {
			category = "hair",
			name = "Twin Tails",
			order = 7,
			tint = true,
			pieces = {
				hairFront = "hair_twintails_front",
				hairBack = "hair_twintails_back",
				hairOver = "hair_twintails_over"
			}
		},
		hair_halfup = {
			category = "hair",
			name = "Half-Up",
			order = 8,
			tint = true,
			pieces = { hairFront = "hair_halfup_front", hairBack = "hair_halfup_back" }
		},
		outfit_jacket = {
			category = "outfit",
			name = "Field Jacket",
			order = 1,
			pieces = {
				top = "jacket_top",
				waist = "cargo_waist",
				sleeveL = "jacket_sleeve",
				sleeveR = "jacket_sleeve",
				pantsL = "cargo_leg",
				pantsR = "cargo_leg",
				torso = "jacket_torso_base",
				legL = "jacket_leg_base",
				legR = "jacket_leg_base"
			}
		},
		outfit_tactical = {
			category = "outfit",
			name = "Tactical Vest",
			order = 2,
			pieces = {
				top = "tactical_top",
				waist = "tactical_waist",
				sleeveL = "tactical_sleeve",
				sleeveR = "tactical_sleeve",
				pantsL = "tactical_leg",
				pantsR = "tactical_leg",
				torso = "tactical_torso_base",
				legL = "tactical_leg_base",
				legR = "tactical_leg_base"
			}
		},
		outfit_biker = {
			category = "outfit",
			name = "Biker Jacket",
			order = 3,
			pieces = {
				top = "biker_top",
				waist = "biker_waist",
				sleeveL = "biker_sleeve",
				sleeveR = "biker_sleeve",
				pantsL = "biker_leg",
				pantsR = "biker_leg",
				torso = "biker_torso_base",
				legL = "biker_leg_base",
				legR = "biker_leg_base"
			}
		},
		outfit_police = {
			category = "outfit",
			name = "Police Uniform",
			order = 4,
			pieces = {
				top = "police_top",
				waist = "police_waist",
				sleeveL = "police_sleeve",
				sleeveR = "police_sleeve",
				pantsL = "police_leg",
				pantsR = "police_leg",
				torso = "police_torso_base",
				legL = "police_leg_base",
				legR = "police_leg_base"
			}
		},
		outfit_skeleton = {
			category = "outfit",
			name = "Skeleton Suit",
			order = 5,
			pieces = {
				top = "skeleton_top",
				waist = "skeleton_waist",
				sleeveL = "skeleton_sleeve",
				sleeveR = "skeleton_sleeve",
				pantsL = "skeleton_leg",
				pantsR = "skeleton_leg",
				torso = "skeleton_torso_base",
				legL = "skeleton_leg_base",
				legR = "skeleton_leg_base"
			}
		},
		outfit_necrolord = {
			category = "outfit",
			name = "Necro Lord",
			order = 6,
			pieces = {
				top = "necro_top",
				waist = "necro_waist",
				sleeveL = "necro_sleeve",
				sleeveR = "necro_sleeve",
				pantsL = "necro_leg",
				pantsR = "necro_leg",
				torso = "necro_torso_base",
				legL = "necro_leg_base",
				legR = "necro_leg_base"
			}
		},
		outfit_techwear = {
			category = "outfit",
			name = "Neon Techwear",
			order = 8,
			pieces = {
				waist = "techwear_waist",
				sleeveL = "techwear_sleeve",
				sleeveR = "techwear_sleeve",
				pantsL = "techwear_leg",
				pantsR = "techwear_leg",
				torso = "techwear_torso_base",
				legL = "techwear_leg_base",
				legR = "techwear_leg_base",
				dress = "techwear_dress"
			}
		},
		outfit_puffer = {
			category = "outfit",
			name = "Winter Puffer",
			order = 10,
			pieces = {
				waist = "puffer_waist",
				sleeveL = "puffer_sleeve",
				sleeveR = "puffer_sleeve",
				pantsL = "puffer_leg",
				pantsR = "puffer_leg",
				torso = "puffer_torso_base",
				legL = "puffer_leg_base",
				legR = "puffer_leg_base",
				dress = "puffer_dress"
			}
		},
		outfit_sailor = {
			category = "outfit",
			name = "Sailor Uniform",
			order = 7,
			pieces = {
				dress = "sailor_dress",
				sleeveL = "sailor_sleeve",
				sleeveR = "sailor_sleeve",
				pantsL = "sailor_leg",
				pantsR = "sailor_leg",
				torso = "sailor_torso_base",
				legL = "sailor_leg_base",
				legR = "sailor_leg_base"
			}
		},
		outfit_ranger = {
			category = "outfit",
			name = "Ranger Coat",
			order = 9,
			pieces = {
				dress = "ranger_dress",
				waist = "ranger_waist",
				sleeveL = "ranger_sleeve",
				sleeveR = "ranger_sleeve",
				pantsL = "ranger_leg",
				pantsR = "ranger_leg",
				torso = "ranger_torso_base",
				legL = "ranger_leg_base",
				legR = "ranger_leg_base"
			}
		},
		boots_combat = {
			category = "boots",
			name = "Combat Boots",
			order = 1,
			pieces = { shoeL = "boots_combat", shoeR = "boots_combat" }
		},
		shoes_hightop = {
			category = "boots",
			name = "High-tops",
			order = 2,
			pieces = { shoeL = "shoes_hightop", shoeR = "shoes_hightop" }
		},
		boots_long = {
			category = "boots",
			name = "Long Boots",
			order = 3,
			pieces = { shoeL = "boots_long", shoeR = "boots_long" }
		},
		boots_rain = {
			category = "boots",
			name = "Rain Boots",
			order = 4,
			pieces = { shoeL = "boots_rain", shoeR = "boots_rain" }
		},
		shoes_bone = {
			category = "boots",
			name = "Bone Kicks",
			order = 5,
			pieces = { shoeL = "shoes_bone", shoeR = "shoes_bone" }
		},
		boots_necro = {
			category = "boots",
			name = "Necro Boots",
			order = 6,
			pieces = { shoeL = "boots_necro", shoeR = "boots_necro" }
		},
		shoes_maryjane = {
			category = "boots",
			name = "Mary Janes",
			order = 7,
			pieces = { shoeL = "shoes_maryjane", shoeR = "shoes_maryjane" }
		},
		boots_fur = {
			category = "boots",
			name = "Fur Boots",
			order = 8,
			pieces = { shoeL = "boots_fur", shoeR = "boots_fur" }
		},
		shoes_neon = {
			category = "boots",
			name = "Neon Runners",
			order = 9,
			pieces = { shoeL = "shoes_neon", shoeR = "shoes_neon" }
		},
		hat_cap = {
			category = "hat",
			name = "Cap",
			order = 1,
			pieces = { hat = "hat_cap" }
		},
		hat_beanie = {
			category = "hat",
			name = "Beanie",
			order = 2,
			pieces = { hat = "hat_beanie" }
		},
		hat_helmet = {
			category = "hat",
			name = "Helmet",
			order = 3,
			pieces = { hat = "hat_helmet" }
		},
		hat_fox = {
			category = "hat",
			name = "Fox Ears",
			order = 4,
			pieces = { hat = "hat_fox" },
			accent = {
				hue = { 6, 48 },
				minSat = 0.2,
				minValue = 0.3
			},
			palette = "hair"
		},
		hat_catphones = {
			category = "hat",
			name = "Cat Headphones",
			order = 5,
			pieces = { hat = "hat_catphones" },
			accent = {
				hue = { 290, 345 },
				minSat = 0.15,
				minValue = 0.3
			},
			palette = "neon"
		},
		hat_crown_gold = {
			category = "hat",
			name = "Gold Crown",
			order = 6,
			pieces = { hat = "hat_crown_gold" }
		},
		hat_crown_silver = {
			category = "hat",
			name = "Silver Crown",
			order = 7,
			pieces = { hat = "hat_crown_silver" }
		}
	},
	weapons = {
		pistol = {
			name = "Pistol",
			part = "gun_pistol",
			muzzle = { 187, -61 }
		}
	}
}