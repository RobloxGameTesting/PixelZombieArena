local RunService = game:GetService("RunService")

local Cards = require(script.Parent.Cards)
local Classes = require(script.Parent.Classes)
local Mastery = require(script.Parent.Mastery)
local Missions = require(script.Parent.Missions)
local Pets = require(script.Parent.Pets)
local Raid = require(script.Parent.Raid)
local Reforge = require(script.Parent.Reforge)
local Merchant = require(script.Parent.Merchant)
local Season = require(script.Parent.Season)
local Ultimates = require(script.Parent.Ultimates)

local News = {}
News.shown = 5
News.GAME_NAME = "Pixel Zombie Arena"
News.OLD_GAME_NAME = "Survive Zombie Invasion"
News.tags = {
	Update = { text = "UPDATE", color = Color3.fromRGB(86, 198, 102) },
	Event = { text = "EVENT", color = Color3.fromRGB(150, 92, 230) },
	Notice = { text = "NOTICE", color = Color3.fromRGB(255, 202, 72), dark = true }
}

News.sections = {
	New = { text = "NEW FEATURES", color = Color3.fromRGB(86, 198, 102) },
	Changes = { text = "CHANGES", color = Color3.fromRGB(70, 160, 240) },
	Fixes = { text = "FIXES", color = Color3.fromRGB(255, 150, 60) }
}

News.posts = {
	{
		id = 22,
		tag = "Event",
		date = "Dec 5, 2026",
		title = "Gift Tower Hard!",
		pixelBanner = "banner_GiftTowerHard",
		pixelBannerFallback = "banner_GiftTower",
		popup = true,
		requires = { "pixel", "holiday", "towerHard" },
		countdown = "season",
		action = { text = "Climb the Tower", open = "towerHard" },
		lines = {
			{
				icon = "giftTower",
				text = "Reach step 200 in the Gift Tower to unlock Hard. Then talk to the Event Host and press the red Hard button."
			},
			{
				icon = "star",
				text = "It never ends, and it gets harder as you climb: more crumbling platforms and more snowballs!"
			},
			{
				icon = "wardrobe",
				text = "Gifts on the way up: Gingerbread, Holiday Crates, Ice Crystal Wings at Hard step 200 and the Blizzard effect at Hard step 400."
			},
			{
				icon = "trophy",
				text = "Hard has its own leaderboard. The Top 100 get a Holiday 2026 Hard medal when the event ends!"
			}
		}
	},
	{
		id = 21,
		tag = "Event",
		date = "Dec 4, 2026",
		title = "Season 3 + Christmas Gift Tower!",
		pixelBanner = "banner_GiftTower",
		pixelBannerFallback = "banner_Season3",
		popup = true,
		requires = { "pixel", "holiday" },
		countdown = "season",
		action = { text = "Climb the Tower", open = "tower" },
		lines = {
			{
				icon = "giftTower",
				text = "Climb the Christmas Gift Tower! Talk to the Event Host by the gift sleigh to start."
			},
			{
				icon = "star",
				text = "Grab gifts every 50 steps: a Santa Hat, Frost Crates, a Frost Star Egg, Holiday Crates and Reindeer Antlers!"
			},
			{ icon = "gingerbread", text = "Earn Gingerbread from matches, missions and raids." },
			{
				icon = "crate",
				text = "Open Holiday Crates with Gingerbread at the Event Host: Santa outfit pieces, 3 holiday guns and Jingle Fawn!"
			},
			{
				icon = "seasonPass",
				text = "Season 3: Deep Freeze starts today too. See below!",
				requires = "season:3"
			}
		}
	},
	{
		id = 20,
		tag = "Event",
		date = "Dec 4, 2026",
		title = "Frost Star Egg",
		pixelBanner = "news_FrostEgg",
		requires = { "pixel", "pets", "season:3" },
		action = { text = "Hatch Eggs", open = "eggs" },
		lines = {
			{
				icon = "pets",
				text = "5 winter pets: Snowman, Penguin, Husky Pup, Yeti Cub and the Glacier Drake!"
			},
			{
				icon = "star",
				text = "Every one has its own skill, like Frost Breath and Blizzard Roar."
			},
			{ icon = "seasonPass", text = "Earn Frost Star Eggs in the Season Pass." },
			{
				icon = "pets",
				text = "Fill the new Winter page in the Pet Book for Earmuffs and Snow Steps!"
			}
		}
	},
	{
		id = 19,
		tag = "Event",
		date = "Dec 4, 2026",
		title = "Frost Crates & the Frostbreaker",
		pixelBanner = "banner_FrostCrate",
		popup = true,
		requires = { "season:3", "crates" },
		action = { text = "View Frost Crates", open = "crates" },
		lines = {
			{
				icon = "crate",
				text = "4 ice weapons: Ice Skipper, Shatterblast, Icicle Crossbow and the Frost Staff"
			},
			{
				icon = "star",
				text = "The rarest prize: the Frostbreaker class! Frozen Orb, Frost Wyrm and Glacier Fall."
			},
			{
				icon = "upgrade",
				text = "Call a frost wyrm across the sky and drop a giant ice crystal!"
			},
			{ icon = "star", text = "See the odds for every prize before you open a crate." }
		}
	},
	{
		id = 18,
		tag = "Event",
		date = "Dec 4, 2026",
		title = "Season 3: Deep Freeze",
		pixelBanner = "banner_Season3",
		popup = true,
		requires = "season:3",
		countdown = "season",
		action = { text = "Open Season Pass", open = "season" },
		lines = {
			{
				icon = "seasonPass",
				text = "Season 3 is here! Climb 40 tiers for Frost Crates, money and more."
			},
			{
				icon = "seasonTier",
				text = "Free pass: Snow Boots, a Knit Sweater, 5 Frost Crates and Frost Star Eggs"
			},
			{
				icon = "seasonTier",
				text = "Premium pass: the Exclusive Frost Mage Robe, a Frost Mage Hat, Trapper Hat and 12 Frost Crates"
			},
			{ icon = "uiProfile", text = "Snow has fallen on the Survivor Camp!" },
			{ icon = "crate", text = "New Frost Crates are in the Shop!", requires = "crates" }
		}
	},
	{
		id = 17,
		tag = "Update",
		date = "Nov 24, 2026",
		title = "Ultimates Are Here!",
		pixelBanner = "news_Ultimates",
		pixelBannerFallback = "news_Mastery",
		popup = true,
		requires = { "pixel", "ult" },
		action = { text = "See Classes", open = "classes" },
		lines = {
			{ icon = "ult_Survivor", text = "Every class now has an Ultimate: one huge move!" },
			{ icon = "upgrade", text = "Unlock a class's Ultimate at Mastery Lv 10." },
			{
				icon = "zombie",
				text = "The gauge starts half full each match. Kills fill it faster!"
			},
			{ icon = "play", text = "Press T, D-pad left, or tap the Ultimate button!" },
			{
				icon = "ult_Ninja",
				text = "Issen stops time. Titan Squad stomps in. The Kraken rises!"
			},
			{ icon = "crown", text = "Higher tier classes get bigger Ultimates!" },
			{
				icon = "classSurvivor",
				text = "New Class window: see every class in full art!",
				requires = "classSelect"
			}
		},
		footer = "Which class will you master first?"
	},
	{
		id = 16,
		tag = "Update",
		date = "Nov 19, 2026",
		title = "New Raid: The Overseer!",
		pixelBanner = "news_Overseer",
		pixelBannerFallback = "news_Raid",
		popup = true,
		requires = { "pixel", "raid", "overseer" },
		lines = {
			{ icon = "skull", text = "A giant machine eye runs a secret zombie lab!" },
			{ icon = "trophy", text = "Reach wave 45 in Normal to unlock it." },
			{ icon = "play", text = "Press Play and pick Overseer Raid, or take the helicopter." },
			{
				icon = "pin",
				text = "Fight up through the lab, then smash the robot arms and the eye."
			},
			{
				icon = "uiPlayers",
				text = "When the lab starts to blow up, hold out and get to the helicopter!"
			},
			{
				icon = "labCrate",
				text = "Win a Lab Crate: the Mechanist class, 4 lab guns and the Watcher pet!"
			}
		},
		footer = "Watch the red circles. The arms are coming!"
	},
	{
		id = 15,
		tag = "Notice",
		date = "Nov 19, 2026",
		title = "New Comeback Rules!",
		pixelBanner = "news_DeepWaves",
		pixelBannerFallback = "news_Mastery",
		requires = { "pixel" },
		action = { text = "See Updates", open = "notes" },
		lines = {
			{
				icon = "revive",
				text = "Each time you fall, it takes one more wave to come back, up to 4 waves."
			},
			{ icon = "healPulse", text = "Revive Tickets and Medics still get you up right away!" },
			{
				icon = "diamond",
				text = "Diamond rewards stop growing after wave 50. Save them for big moments!"
			},
			{ icon = "fire", text = "Smoother big waves, fewer stuck zombies and faster phones!" }
		},
		footer = "Stay alive and help your squad!"
	},
	{
		id = 14,
		tag = "Update",
		date = "Nov 17, 2026",
		title = "New Class: Brawler!",
		pixelBanner = "news_Brawler",
		pixelBannerFallback = "news_Mastery",
		popup = true,
		requires = { "pixel", "brawler" },
		action = { text = "See the Brawler", open = "brawler" },
		lines = {
			{
				icon = "classBrawler",
				text = "Meet the Brawler, an Epic class you earn by fighting!"
			},
			{ icon = "comboStrike", text = "Q: throw a combo. Jab, hook, then a big tiger strike!" },
			{
				icon = "whirlwindKick",
				text = "E: spin kick that knocks zombies away and shields you."
			},
			{
				icon = "kiBlast",
				text = "R: fire a slow ki blast that carries zombies and bursts where you aim."
			},
			{
				icon = "trophy",
				text = "Unlock it: defeat 150,000 zombies and reach wave 60 (or Hard wave 40)."
			},
			{ icon = "play", text = "Try it first in Classes!" }
		},
		footer = "No money or Robux needed. Just keep fighting!"
	},
	{
		id = 13,
		tag = "Update",
		date = "Nov 15, 2026",
		title = "Moon Eggs & the Pet Book!",
		pixelBanner = "news_PetBook",
		pixelBannerFallback = "news_Pets",
		popup = true,
		requires = { "pixel", "pets", "moon" },
		action = { text = "Open Pet Book", open = "book" },
		lines = {
			{ icon = "pets", text = "A glowing Moon Egg is in the Egg Nest! 25,000 Money." },
			{ icon = "star", text = "Hatch 5 night pets. Each one has a power and a skill." },
			{ icon = "check", text = "The new Pet Book shows every pet you have ever owned." },
			{ icon = "crown", text = "Fill a page to win eggs, then new hats and footprints!" },
			{ icon = "pets", text = "Dojo pets got stronger too!" },
			{
				icon = "trophy",
				text = "New map leaderboards started today. Win medals on every map!",
				requires = "squads"
			}
		},
		footer = "See the odds before you hatch!"
	},
	{
		id = 12,
		tag = "Update",
		date = "Nov 12, 2026",
		title = "Kraken Raid!",
		pixelBanner = "news_Raid",
		pixelBannerFallback = "play_Raid",
		popup = true,
		requires = { "pixel", "raid" },
		lines = {
			{ icon = "skull", text = "A giant Zombie Kraken is attacking a ship at sea!" },
			{ icon = "trophy", text = "Reach wave 30 in Normal to unlock Raids." },
			{ icon = "pin", text = "Find the helicopter at the new Heliport in camp." },
			{ icon = "play", text = "Or press Play and pick Kraken Raid!" },
			{ icon = "uiPlayers", text = "Raid with up to 4 players, even from other camps." },
			{
				icon = "crate",
				text = "Win a Kraken Crate: Tidecaller class, 4 raid guns and the Baby Kraken pet!"
			},
			{ icon = "krakenMedal", text = "Earn Kraken Medals and spend them at the Raid Shop." }
		},
		footer = "Watch the red zones and dodge the waves!"
	},
	{
		id = 11,
		tag = "Event",
		date = "Nov 7, 2026",
		title = "Dojo Star Egg!",
		pixelBanner = "news_DojoEgg",
		pixelBannerFallback = "banner_DojoCrate",
		popup = true,
		requires = { "pixel", "pets", "season:2", "crates" },
		action = { text = "See Dojo Pets", open = "eggs" },
		lines = {
			{ icon = "pets", text = "The Dojo Star Egg has 5 ninja pets with their own skills!" },
			{
				icon = "star",
				text = "Shadow (Legendary) strikes from the shadows with a huge sword."
			},
			{ icon = "fire", text = "Kitsune's blue foxfire burns zombies and blocks their spit." },
			{
				icon = "pets",
				text = "Ninja Frog lashes zombies, pulls them in and grabs supply crates."
			},
			{
				icon = "target",
				text = "Ninja Cat throws a boomerang shuriken. Samurai Shiba sends a sword wave."
			},
			{
				icon = "medalGold",
				text = "Merge 3 for Gold, then 3 Gold for Rainbow: faster, bigger skills."
			}
		},
		footer = "See the odds before you hatch!"
	},
	{
		id = 10,
		tag = "Update",
		date = "Nov 7, 2026",
		title = "Pets Are Here!",
		pixelBanner = "news_Pets",
		popup = true,
		requires = { "pixel", "pets" },
		action = { text = "Hatch Eggs", open = "eggs" },
		lines = {
			{
				icon = "pets",
				text = "Pets are here! Your pet follows you everywhere, even in matches."
			},
			{ icon = "pin", text = "Visit the new Pet Den on the west side of camp." },
			{ icon = "money", text = "Hatch a Camp Egg at the Egg Nest for 6,000 Money." },
			{
				icon = "playGift",
				text = "Play for 20 minutes to get a free Camp Egg from Play Gifts!"
			},
			{
				icon = "star",
				text = "Every pet has a power, like more health or more skill damage."
			},
			{
				icon = "medalGold",
				text = "Merge 3 pets into Gold, then 3 Gold into Rainbow. Each step is 1.5x power!"
			},
			{
				icon = "seasonPass",
				text = "Earn Dojo Star Eggs in the Season Pass!",
				requires = "season:2"
			}
		},
		footer = "Talk to the Pet Keeper to pick your pet!"
	},
	{
		id = 9,
		tag = "Event",
		date = "Nov 6, 2026",
		title = "Dojo Crates & the Ninja",
		pixelBanner = "banner_DojoCrate",
		popup = true,
		requires = { "season:2", "crates" },
		action = { text = "View Dojo Crates", open = "crates" },
		lines = {
			{
				icon = "crate",
				text = "4 ninja weapons: Throwing Stars, Kunai Volley, Chain Sickle and Crescent Katana"
			},
			{
				icon = "star",
				text = "The rarest prize: the Ninja class! Shuriken Storm, Substitution and Thousand Cuts."
			},
			{ icon = "star", text = "See the odds for every prize before you open a crate." }
		}
	},
	{
		id = 8,
		tag = "Event",
		date = "Nov 6, 2026",
		title = "Season 2: Neon Dojo",
		pixelBanner = "banner_Season2",
		popup = true,
		requires = "season:2",
		countdown = "season",
		action = { text = "Open Season Pass", open = "season" },
		lines = {
			{
				icon = "seasonPass",
				text = "Season 2 is here! Climb 40 tiers for Dojo Crates, money and more."
			},
			{
				icon = "seasonTier",
				text = "Free pass: Tabi Boots, the Indigo Shinobi outfit, 5 Dojo Crates and more"
			},
			{
				icon = "seasonTier",
				text = "Premium pass: the Exclusive Shadow Ninja outfit, Ninja Mask, Shadow Tabi and 12 Dojo Crates"
			},
			{ icon = "crate", text = "New Dojo Crates are in the Shop!", requires = "crates" }
		}
	},
	{
		id = 7,
		tag = "Update",
		date = "Nov 5, 2026",
		title = "Class Mastery!",
		pixelBanner = "news_Mastery",
		popup = true,
		requires = { "pixel", "mastery" },
		action = { text = "Open Mastery", open = "mastery" },
		lines = {
			{ icon = "star", text = "Every class now has its own Mastery tree!" },
			{
				icon = "classSurvivor",
				text = "Play a class to level it up. Every level gives 1 point."
			},
			{
				icon = "upgrade",
				text = "3 branches, one for each skill. Pick a node to see what's next!"
			},
			{ icon = "trophy", text = "Pick 1 Keystone per class to make a skill way stronger." },
			{ icon = "retry", text = "Change your picks anytime, for free." },
			{
				icon = "uiProfile",
				text = "Camp Level goes up with every run and gives small bonuses."
			},
			{ icon = "upgrade", text = "Not sure what to pick? Press Auto!" }
		},
		footer = "Reach Mastery 50 to fill a whole tree!"
	},
	{
		id = 4,
		tag = "Update",
		date = "Oct 30, 2026",
		title = "A Brand-New Look!",
		pixelBanner = "news_NewLook",
		popup = true,
		requires = "pixel",
		action = { text = "Open Outfits", open = "outfits" },
		lines = {
			{
				icon = "party",
				text = `{News.OLD_GAME_NAME} is now {News.GAME_NAME}! Your save and favorites stay the same.`
			},
			{ icon = "star", text = "The camp, every survivor and every menu got new pixel art." },
			{ icon = "wardrobe", text = "Mix any Top with any Bottom in Outfits." },
			{
				icon = "pin",
				text = "All 3 maps got a pixel makeover: Rooftops, Cargo Ship and Subway. Hard mode nights too!"
			},
			{ icon = "playGift", text = "Get Play Gifts every day just by playing!" },
			{
				icon = "check",
				text = "Everything you owned is still yours, redrawn in the new style."
			}
		},
		footer = "Thanks for surviving with us. See you on the rooftops!"
	},
	{
		id = 3,
		tag = "Event",
		date = "Oct 9, 2026",
		title = "Season 1: Rise of the Dead",
		banner = "rbxassetid://92791985438100",
		pixelBanner = "banner_Season",
		popup = true,
		requires = "season:1",
		countdown = "season",
		action = { text = "Open Season Pass", open = "season" },
		lines = {
			{
				icon = "seasonPass",
				text = "Season 1 is here! Earn Season XP from every run and daily quest."
			},
			{
				icon = "seasonTier",
				text = "Climb 40 tiers for money, Revive Tickets, Diamond Boosts and more."
			},
			{
				icon = "wardrobe",
				text = "Unlock the Skeleton set for free, or the Necro Lord set with Premium."
			},
			{ icon = "check", text = "Your tier 1 reward is already waiting. Claim it now!" }
		}
	},
	{
		id = 2,
		tag = "Event",
		date = "Oct 9, 2026",
		title = "Necro Crates & the Necromancer",
		banner = "rbxassetid://82075982432856",
		pixelBanner = "banner_Crates",
		popup = true,
		requires = { "season:1", "crates" },
		action = { text = "View Necro Crates", open = "crates" },
		lines = {
			{
				icon = "necroCrate",
				text = "Necro Crates are here! Open them at camp for bone-themed loot."
			},
			{
				icon = "skullCannon",
				text = "4 crate-only guns, from the Bone Pistol to the Skull Cannon."
			},
			{
				icon = "classNecromancer",
				text = "The rarest prize: the Necromancer class. Raise fallen zombies as your own ghouls!"
			},
			{
				icon = "abomination",
				text = "Summon an Abomination. Nearby zombies attack it instead of you."
			}
		}
	},
	{
		id = 1,
		tag = "Notice",
		date = "Oct 9, 2026",
		title = "Grand Opening!",
		banner = "rbxassetid://98794434879708",
		pixelBanner = "news_GrandOpening",
		popup = true,
		action = { text = "See Updates", open = "notes" },
		lines = {
			{
				icon = "party",
				text = `Welcome to {News.GAME_NAME}! Team up in squads of up to 4 and hold the line.`
			},
			{
				icon = "money",
				text = "Every run earns money. Spend it at camp on guns, classes and upgrades."
			},
			{
				icon = "trophy",
				text = "Climb the Top Survivors boards. #1 stands on the podium in camp!"
			}
		},
		footer = "Thanks for playing, Survivor!"
	}
}

News.notes = {
	{
		id = 59,
		version = "6.4",
		title = "Hold Skills & More Checkpoints",
		date = "Dec 8, 2026",
		requires = { "pixel" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "target",
						text = "Hold a skill button to keep using it. Let go to stop. Walls, turrets, bunkers and stations still go down one per press."
					},
					{
						icon = "steelBarricade",
						text = "Remove your own wall, turret, bunker or station: stand on it and hold its skill button. You get 20% of its diamonds back."
					},
					{
						icon = "settings",
						text = "New setting: Teammate effects. Turn it OFF to hide your squad's bullets and effects so you can find yourself in big fights."
					},
					{
						icon = "uiPlayers",
						color = Color3.fromRGB(120, 200, 255),
						text = "Your squad's names now show their class mark, above their heads and in the squad list."
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "giftTower",
						text = "More Gift Tower checkpoints: every 50 steps up to step 400, on Normal and Hard.",
						requires = "holiday"
					},
					{
						icon = "labCrate",
						text = "Overseer Raid: the final escape is shorter, 45 seconds instead of 75. Survive, then run to the helicopter!",
						requires = "overseer"
					},
					{
						icon = "uiSettings",
						color = Color3.fromRGB(200, 200, 210),
						text = "Low graphics runs smoother on phones in big squad fights."
					},
					{
						icon = "glacierFall",
						text = "Frostbreaker: Glacier Fall now works from inside a bunker."
					},
					{
						icon = "bunker",
						text = "Bunkers: your own bunker now has a white outline, its health bar shows above zombies, and you show up right away when it breaks."
					},
					{
						icon = "uiProfile",
						text = "In big fights your character gets a white outline, so you can always find yourself."
					}
				}
			}
		}
	},
	{
		id = 58,
		version = "6.3",
		title = "Clan Hall Coming Soon",
		date = "Dec 7, 2026",
		requires = { "pixel" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "shield",
						text = "A new building has appeared in camp: the Clan Hall. Clans are coming soon!"
					},
					{
						icon = "check",
						text = "If your game closes during a run, you'll see everything you earned the next time you're in camp."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "uiFire",
						text = "Holding or sliding off a skill button on phones no longer uses it by mistake."
					},
					{
						icon = "star",
						text = "Controllers: moving around the Mastery tree works better."
					},
					{
						icon = "target",
						text = "PC: Titan Rocket Barrage and Multi-Lock now aim at the nearest crowd when no zombie is near your cursor."
					},
					{
						icon = "crate",
						text = "Crate guarantee text no longer hides behind Buy with Robux in the raid shop.",
						requires = { "raid" }
					}
				}
			}
		}
	},
	{
		id = 57,
		version = "6.2",
		title = "Crate Guarantee",
		date = "Dec 6, 2026",
		requires = { "pixel" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "crate",
						text = "Crate Guarantee: if a crate's class hasn't dropped yet, your 100th crate of that kind gives it."
					},
					{
						icon = "crate",
						text = "Works for Necro, Dojo, Frost, Kraken and Lab Crates. Already opened 100 or more? The class is yours when you join."
					}
				}
			}
		}
	},
	{
		id = 56,
		version = "6.1",
		title = "Tower Checkpoints",
		date = "Dec 6, 2026",
		requires = { "pixel" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "giftTower",
						text = "Gift Tower checkpoints (Normal and Hard): once you reach step 100, 200, 300 or 400, tap the button to start from there.",
						requires = "holiday"
					},
					{
						icon = "giftTower",
						text = "There are no checkpoints above step 400: that part is for the leaderboard.",
						requires = "holiday"
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "trophy",
						text = "Tower leaderboard times count only for climbs from the bottom. Your best step counts either way.",
						requires = "holiday"
					},
					{
						icon = "giftTower",
						text = "Hard Gift Tower: snowballs come a little less often.",
						requires = "holiday"
					},
					{
						icon = "frostStaff",
						text = "Frost Staff buff: ice lances pierce more zombies, and giant lances stay strong through the whole line."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "skull",
						text = "Overseer raid: jumping can no longer carry you past a closed gate."
					},
					{
						icon = "uiFire",
						text = "On phones, skill buttons no longer stop working for the rest of a match."
					},
					{
						icon = "vibration",
						text = "Controllers: the Settings button shows its button hint, and the back button always closes menus."
					}
				}
			}
		}
	},
	{
		id = 55,
		version = "6.0",
		title = "Custom Crosshairs & Rejoin",
		date = "Dec 6, 2026",
		popup = true,
		requires = { "pixel" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "play",
						text = "Disconnected from a squad match? Come back within 5 minutes and press Rejoin in camp to jump back into the same match."
					},
					{
						icon = "target",
						text = "Customize your crosshair in Settings: 8 shapes, 8 colors, size, thickness, gap and outline."
					},
					{
						icon = "uiFire",
						text = "On phones, you can change the color and size of the target marker."
					},
					{
						icon = "trophyHard",
						text = "Show your Hard Mode best wave on your name tag with a red skull trophy. Pick it in your Profile."
					},
					{
						icon = "uiPlayers",
						text = "Squad hosts can turn on \"Wait for a full squad\": the truck waits up to 60 seconds for more players."
					},
					{
						icon = "seasonPass",
						text = "Season Pass BONUS: after tier 40, keep playing for 60 more rewards like Money, Diamond Boosts, Revive Tickets and crates. Free for everyone!",
						requires = "season"
					},
					{
						icon = "crown",
						text = "Tower Crown: the Top 3 on each Gift Tower leaderboard (Normal and Hard) win a gold mini crown, the Top 10 a silver one, when the event ends. Already have it? You get 15,000 Money.",
						requires = "holiday"
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "gingerbread",
						text = "The results screen now shows the Gingerbread you earned.",
						requires = "holiday"
					},
					{
						icon = "giftTower",
						text = "Gift Tower Hard: thrown snowballs are easier to see.",
						requires = "holiday"
					},
					{
						icon = "giftTower",
						text = "On phones, the Gift Tower step counter is now in the top bar.",
						requires = "holiday"
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{ icon = "warning", text = "Fixed dark stripes on buttons on some phones." },
					{
						icon = "giftTower",
						text = "Gift Tower: the gift ladder now fits on small phone screens.",
						requires = "holiday"
					},
					{
						icon = "wardrobe",
						text = "Gift Tower rewards like wings now unlock in Outfits right away. No need to leave and come back.",
						requires = "holiday"
					},
					{
						icon = "wardrobe",
						text = "Gift Tower and Holiday Crate outfits no longer show a wrong SEASON tag.",
						requires = "holiday"
					},
					{
						icon = "frostWyrm",
						text = "Frostbreaker Double Pass: the second dragon no longer flies off the map."
					},
					{
						icon = "clock",
						text = "Skills no longer miss a press when you tap them right as they're ready."
					},
					{
						icon = "wardrobe",
						text = "Santa Specs: picking a color no longer changes your eye color by mistake.",
						requires = "holiday"
					},
					{
						icon = "classTidecaller",
						text = "Tidecaller: no more big blue circles when you use skills quickly."
					}
				}
			}
		}
	},
	{
		id = 54,
		version = "5.9",
		title = "Crate Fixes",
		date = "Dec 5, 2026",
		popup = false,
		requires = { "pixel" },
		sections = {
			{
				kind = "Changes",
				lines = {
					{
						icon = "crate",
						text = "Can't buy crates with Robux on your account? Crates you earn by playing now go to your crate bag instead of turning into Money."
					},
					{
						icon = "seasonTier",
						text = "On those accounts, Season tier skips are no longer sold."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "jumpJet",
						text = "Titan: Jump Jet no longer fires again by itself if you press it while it's recharging."
					},
					{
						icon = "rocketSwarm",
						text = "Titan: rockets always show when you fire them, even when lots of rockets are flying."
					}
				}
			}
		}
	},
	{
		id = 53,
		version = "5.8",
		title = "Gift Tower Hard",
		date = "Dec 5, 2026",
		popup = false,
		requires = { "pixel", "holiday", "towerHard" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "giftTower",
						text = "Gift Tower Hard: unlocks at step 200 in the Gift Tower. Press the red Hard button at the Event Host."
					},
					{
						icon = "star",
						text = "An endless icy tower that gets harder as you climb: more crumbling platforms and more snowballs."
					},
					{
						icon = "trophy",
						text = "Its own leaderboard, and a Holiday 2026 Hard medal for the Top 100 when the event ends."
					},
					{
						icon = "wardrobe",
						text = "New gifts: Ice Crystal Wings at Hard step 200 and the Blizzard effect at Hard step 400, plus Gingerbread and Holiday Crates."
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "krakenMedal",
						text = "Kraken: the head can now be damaged while the ship is breaking.",
						requires = "raid"
					},
					{
						icon = "traitPunchy",
						text = "Reforge: Punchy now only appears on guns that really push zombies back. Got Punchy on a gun like the AK-47 or SMG? You keep it, and that slot gets one free re-roll.",
						requires = "reforge"
					},
					{
						icon = "missions",
						text = "7-Day Quest Day 5 is easier: upgrade a skill just once."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "giftTower",
						text = "Gift Tower: fixed steps sometimes not counting after a jump."
					},
					{
						icon = "missions",
						text = "Weekly Kraken quests now only count Kraken raids.",
						requires = "raid"
					},
					{
						icon = "bunker",
						text = "Sentinel: bunkers can now be placed right next to walls and corners."
					},
					{
						icon = "play",
						text = "Overseer Raid: players who join a little late can now join in the first room.",
						requires = "overseer"
					}
				}
			}
		}
	},
	{
		id = 52,
		version = "5.7",
		title = "Necromancer Update",
		date = "Dec 4, 2026",
		popup = false,
		requires = { "pixel", "season:3" },
		sections = {
			{
				kind = "Changes",
				lines = {
					{
						icon = "classNecromancer",
						text = "Necromancer: controlled zombies now take damage from area attacks like blasts, fire and slams. Bullets and turrets still pass through them."
					}
				}
			}
		}
	},
	{
		id = 51,
		version = "5.6",
		title = "Christmas Gift Tower",
		date = "Dec 4, 2026",
		popup = false,
		requires = { "pixel", "holiday" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "giftTower",
						text = "Christmas Gift Tower: jump up step by step and climb the leaderboard!"
					},
					{
						icon = "star",
						text = "Tower gifts every 50 steps, like Holiday Crates and Reindeer Antlers. After step 400 the tower never ends: how high can you climb?"
					},
					{
						icon = "gingerbread",
						text = "Gingerbread: earn it from matches, missions and raids."
					},
					{
						icon = "crate",
						text = "Holiday Shop: open Holiday Crates with Gingerbread for Santa outfit pieces, holiday guns and the Jingle Fawn pet."
					},
					{
						icon = "xmasTreeSmg",
						text = "Holiday guns: Tree SMG, Candy Cane Sniper and the Legendary Snowman Launcher!"
					},
					{
						icon = "pets",
						text = "New Holiday page in the Pet Book.",
						requires = { "pets", "book" }
					},
					{
						icon = "missions",
						text = "Gingerbread Missions in the Holiday tab of Quests."
					},
					{ icon = "uiProfile", text = "Find the Event Host by the gift sleigh in camp." }
				}
			}
		}
	},
	{
		id = 50,
		version = "5.5",
		title = "Season 3: Deep Freeze",
		date = "Dec 4, 2026",
		popup = false,
		requires = "season:3",
		sections = {
			{
				kind = "New",
				lines = {
					{ icon = "seasonPass", text = "Season 3 Pass with 5 new winter outfits." },
					{
						icon = "crate",
						text = "Frost Crate: 4 ice weapons that slow zombies, plus the Frostbreaker class.",
						requires = "crates"
					},
					{
						icon = "star",
						text = "Frostbreaker Mastery tree with 3 keystones.",
						requires = { "crates", "mastery" }
					},
					{
						icon = "pets",
						text = "Frost Star Egg: 5 winter pets with new skills.",
						requires = "pets"
					},
					{
						icon = "pets",
						text = "New Winter page in the Pet Book.",
						requires = { "pets", "book" }
					},
					{ icon = "uiProfile", text = "Snowy Survivor Camp for this season." },
					{
						icon = "thumbUp",
						text = "New emote: Thumbs Up! Get 5 thumbs up from other players to unlock it."
					},
					{
						icon = "thumbUp",
						text = "When a player gets a thumbs up, everyone in camp sees it pop over their head."
					},
					{
						icon = "wardrobe",
						text = "New in Outfits: Flower Steps for 10 thumbs up and Star Halo for 25!"
					},
					{
						icon = "skull",
						text = "New zombie from wave 100: the Burrower digs under your defenses and bursts up next to you. Watch the ground!",
						requires = "burrower"
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "crate",
						text = "Dojo Crates are still in the Shop.",
						requires = "crates"
					},
					{ icon = "thumbUp", text = "You can give 10 thumbs up a day (was 5)." },
					{
						icon = "skull",
						text = "From wave 100, zombies are easier to take down but hit harder and break defenses faster. New season, new records!"
					},
					{ icon = "target", text = "Bosses after wave 50 are much easier to beat now!" },
					{
						icon = "zombie",
						text = "Fewer zombies swarm you at once, but each one is a little tougher."
					},
					{
						icon = "skull",
						text = "Kraken Raid is tougher for squads: the head has more health and the waves are stronger.",
						requires = { "raid", "raidLate" }
					},
					{
						icon = "skull",
						text = "Kraken Raid: the Kraken has a new water attack!",
						requires = "raidShell"
					},
					{
						icon = "skull",
						text = "Overseer Raid is tougher for squads: more boss health, stronger lasers and more bullets.",
						requires = { "overseer", "raidLate" }
					},
					{
						icon = "skull",
						text = "Overseer Raid: the Overseer has a new electric attack!",
						requires = "raidFloor"
					},
					{
						icon = "warning",
						text = "Overseer Raid: the boss now attacks bunkers and Titan mechs with players inside.",
						requires = { "overseer", "raidLate" }
					},
					{
						icon = "krakenMedal",
						text = "Raids: Season XP rebalanced.",
						requires = "raid"
					},
					{
						icon = "zombie",
						text = "Big zombies get stuck at bridges much less, so more of them make it across."
					},
					{
						icon = "target",
						text = "Bosses get stuck at narrow gaps much less, so they keep coming."
					},
					{
						icon = "zombie",
						text = "Zombies are much better at reaching you in narrow gaps."
					},
					{
						icon = "traitPunchy",
						text = "Punchy now pushes as hard as it says with shotguns, too.",
						requires = "reforge"
					},
					{
						icon = "trophy",
						text = "Highest Wave and Hard Mode now rank each map on its own. The All maps board is gone."
					},
					{
						icon = "clock",
						text = "Only matches you start in the new season count for its leaderboards."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "zombie",
						text = "Flying bat zombies (Rotwings) no longer push you around.",
						requires = "rotwing"
					},
					{
						icon = "warning",
						text = "Overseer Raid: fixed bunker bugs.",
						requires = { "overseer", "raidLate" }
					}
				}
			}
		}
	},
	{
		id = 49,
		version = "5.4",
		title = "Necromancer: Mind Control",
		date = "Dec 3, 2026",
		popup = false,
		requires = { "pixel" },
		sections = {
			{
				kind = "Changes",
				lines = {
					{
						icon = "deathMarch",
						text = "Necromancer: R is now Mind Control. A dark pulse hits every zombie in the circle, and up to 15 left standing fight for you for 8 seconds.",
						requires = "crates"
					},
					{
						icon = "deathMarch",
						text = "Wraith mastery nodes now power Mind Control. Your points stay.",
						requires = "crates"
					},
					{
						icon = "deathMarch",
						text = "Necromancer: the Soul Storm keystone is now Mind Chain. When a controlled zombie falls or breaks free, 2 nearby join you.",
						requires = "crates"
					},
					{
						icon = "abomination",
						text = "Necromancer: Abominations now slam the ground around them every 6 seconds, knocking zombies down.",
						requires = "crates"
					},
					{
						icon = "raiseDead",
						text = "Necromancer: Bone Burst ghouls now also burst when new ghouls replace them.",
						requires = "crates"
					},
					{
						icon = "raiseDead",
						text = "Necromancer: ghouls and Abominations are easier to see in big hordes, and ghouls spread out to reach zombies farther away.",
						requires = "crates"
					},
					{
						icon = "jumpJet",
						text = "Titan: Jump Jet has a longer cooldown (also in the mech) and a slightly shorter time in the air."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "uiPlayers",
						text = "Squad matchmaking: fixed squads with players from another camp sometimes starting alone."
					}
				}
			}
		}
	},
	{
		id = 48,
		version = "5.3",
		title = "Reforge Anytime & More",
		date = "Dec 3, 2026",
		popup = false,
		requires = { "pixel" },
		sections = {
			{
				kind = "Changes",
				lines = {
					{
						icon = "upgrade",
						text = "Reforge as much as you like: no more daily limit!",
						requires = "reforge"
					},
					{
						icon = "money",
						text = "Every reforge costs the same: 2,250 to 12,000 money by rarity. Your free daily reforge stays!",
						requires = "reforge"
					},
					{
						icon = "star",
						text = "Mastery: you can now remove a learned node and get its point back for free.",
						requires = "mastery"
					},
					{
						icon = "turret",
						text = "Bosses no longer get stuck between turrets. They walk right past them now!"
					},
					{
						icon = "pcard_AirSupport",
						text = "Boss Air Strike kills now count for everyone in the match."
					},
					{
						icon = "party",
						text = "Squad Matchmaking waits up to 10 more seconds when players from other camps are about to join."
					},
					{ icon = "classNinja", text = "Ninja: Issen charges 15% faster." },
					{
						icon = "bunker",
						text = "Sentinel: the Exit Bunker button is now red and easier to see."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "upgrade",
						text = "Reforge: Skip works right away after Keep or Swap.",
						requires = "reforge"
					},
					{ icon = "wardrobe", text = "Maid Wings no longer hide behind long hair." }
				}
			}
		}
	},
	{
		id = 47,
		version = "5.2",
		title = "Weapon Reforge",
		date = "Dec 1, 2026",
		popup = true,
		requires = { "pixel", "reforge" },
		sections = {
			{
				kind = "New",
				title = "WEAPON REFORGE",
				lines = {
					{
						icon = "upgrade",
						text = "Weapon Reforge! Upgrade a gun to +3, then reforge it for a special power."
					},
					{
						icon = "traitHeavy",
						text = "Guns can be upgraded to +7 now. Power slots open at +3, +5 and +7."
					},
					{ icon = "star", text = "Powers have 1 to 3 stars. More stars, more power!" },
					{
						icon = "traitRapid",
						text = "Not the one you want? Reforge again and choose: Keep or Swap."
					},
					{ icon = "traitHeavy", text = "Got the same power in two slots? They add up!" },
					{
						icon = "daily",
						text = "One free reforge every day, and the first one in every slot is free."
					},
					{
						icon = "traitBurning",
						text = "Fire, Shock and Frost powers are elements. They change your shot color. One element per gun."
					},
					{
						icon = "target",
						text = "Try at Range: shoot your reforged gun at the practice dummies and see what its powers do."
					}
				}
			},
			{
				kind = "New",
				lines = {
					{
						icon = "thumbUp",
						text = "Tap a player in camp to see their card. You can give a thumbs up or add a friend!"
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "upgrade",
						text = "Upgrades window: pick a class or a gun on the left, see its upgrades on the right."
					},
					{
						icon = "money",
						text = "Not enough money? Upgrade buttons show how much more you need."
					},
					{
						icon = "upgrade",
						text = "Guns that were fully upgraded at +5 can be upgraded again."
					},
					{ icon = "missions", text = "7-Day Quest goals have a Go button now." }
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "uiPlayers",
						text = "Friends in your camp now show Join and Ask buttons in the player list."
					},
					{
						icon = "uiPlayers",
						text = "The results screen no longer asks you to add players who are already your friends."
					},
					{
						icon = "play",
						text = "On most phones, the wave panel is now at the top in solo matches, too."
					},
					{
						icon = "clock",
						text = "Long messages stay on screen longer, so you can read them."
					},
					{
						icon = "uiFire",
						text = "On smaller phones, the Auto Fire button no longer gets cut off."
					},
					{
						icon = "jumpJet",
						text = "Titan: Jump Jet no longer gets stuck in tight spots, like roof edges."
					},
					{
						icon = "upgrade",
						text = "Tapping Upgrade twice fast no longer buys two levels."
					},
					{
						icon = "star",
						text = "Clearer Mastery text for Rocket Barrage and Sky Overdrive. They work the same as before.",
						requires = "mastery"
					},
					{
						icon = "skull",
						text = "Deep waves run smoother when lots of zombies throw at once."
					},
					{
						icon = "uiPlayers",
						text = "The player list in camp no longer jumps back to the top."
					},
					{
						icon = "check",
						text = "Text no longer overlaps in the New Squad window and on the results screen."
					},
					{
						icon = "uiSettings",
						text = "On phones and tablets, you no longer keep walking after opening the Roblox menu."
					}
				}
			}
		}
	},
	{
		id = 46,
		version = "5.1",
		title = "Every Pet Counts",
		date = "Nov 30, 2026",
		popup = false,
		requires = "pixel",
		sections = {
			{
				kind = "Changes",
				lines = {
					{
						icon = "pets",
						text = "The Collect pets achievement now counts every kind of pet, not just Camp Egg pets.",
						requires = "pets"
					},
					{
						icon = "raiseDead",
						text = "Necromancer: command up to 25 ghouls at once (was 15).",
						requires = "crates"
					}
				}
			}
		}
	},
	{
		id = 45,
		version = "5.0",
		title = "Solo Pause & Fixes",
		date = "Nov 30, 2026",
		popup = false,
		requires = "pixel",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "uiPause",
						text = "Playing solo? You can pause now! Tap the pause button at the top right or press P."
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "uiSettings",
						text = "Game laggy? Set Graphics to Low in Settings: fewer effects, less lag."
					},
					{
						icon = "star",
						text = "Mastery shows your level out of 50, and that you can pick 1 of 3 Keystones per class.",
						requires = "mastery"
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "wardrobe",
						text = "Outfits: the peek of the next row works better in tabs like Extras."
					},
					{
						icon = "play",
						text = "Fixed a spot where you could get pushed off the map on slow devices."
					},
					{
						icon = "abomination",
						text = "Necromancer: Ghoul Feast no longer raises bosses by mistake.",
						requires = { "crates", "mastery" }
					}
				}
			}
		}
	},
	{
		id = 44,
		version = "4.9",
		title = "Outfit Delete & Fixes",
		date = "Nov 29, 2026",
		popup = false,
		requires = "pixel",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "wardrobe",
						text = "Delete a saved outfit: tap the trash can next to Save in Outfits."
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "wardrobe",
						text = "Outfits shows a peek of the next row, so you know there's more below."
					},
					{ icon = "wardrobe", text = "The Maid Wings card in Outfits is bigger." }
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "labCrate",
						text = "Overseer Raid: the shutters go back up properly, and the lab no longer gets stuck on screen.",
						requires = "overseer"
					},
					{
						icon = "uiPlayers",
						text = "Fewer times when a squad member can't get into the match."
					},
					{ icon = "play", text = "Joining a match is a bit smoother on slower phones." }
				}
			}
		}
	},
	{
		id = 43,
		version = "4.8",
		title = "Outfit Presets",
		date = "Nov 29, 2026",
		popup = false,
		requires = "pixel",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "wardrobe",
						text = "Save up to 5 outfits in Outfits and switch your look with one tap!"
					}
				}
			}
		}
	},
	{
		id = 42,
		version = "4.7",
		title = "Sand Mummies & Ult Batteries",
		date = "Nov 29, 2026",
		popup = false,
		requires = "pixel",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "zombie",
						text = "Sand Mummies! From wave 101, the horde wakes up from the sand with a brand-new look. 12 kinds to find!"
					},
					{
						icon = "zombie",
						text = "Sand Mummies change colors at waves 111, 121, 131 and 141."
					},
					{
						icon = "zombie",
						text = "New boss: the Sand Pharaoh rises at wave 110 and sends waves of sand rolling at you!"
					},
					{
						icon = "ult_Survivor",
						text = "Ult Battery: from wave 30, supply drops can bring one. Grab it to fill 15% of your Ultimate (25% from wave 100)!",
						requires = "ult"
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "defibrillator",
						text = "Medic: Defibrillator cooldown is now 10s and Heal Pulse 3s."
					},
					{
						icon = "bunker",
						text = "Sentinel: Flame Vent now sprays fire much longer. Bunker Guard makes drones fire 30% faster in a bunker."
					},
					{
						icon = "jumpJet",
						text = "Titan: Jump Jet now has a short cooldown while you're in the mech."
					},
					{
						icon = "raiseDead",
						text = "Necromancer: Raise Dead always works now. Not enough fallen zombies? Bone ghouls dig up from the ground!"
					},
					{
						icon = "abomination",
						text = "Necromancer: Abominations now pull in scrap and mummy zombies too."
					},
					{
						icon = "teslaCoil",
						text = "Technician: Tesla Coils deal 11% more damage with 73% more health, and Steel Barricades have 25% more health."
					},
					{
						icon = "shurikenStorm",
						text = "Ninja: Shuriken Storm and Thousand Cuts hit 10% harder, and Issen charges 8% faster."
					},
					{
						icon = "substitution",
						text = "Ninja: Your Substitution log now fools spitters and deep-wave zombies too."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "uiSettings",
						text = "Phone: the wave info moved up so you can see more of the arena."
					},
					{ icon = "wardrobe", text = "Snow Flurry now shows its real snowflakes." },
					{
						icon = "turret",
						text = "Smoother big turret fights and less memory use on phones."
					}
				}
			},
			{
				kind = "Changes",
				title = "COMING SOON",
				lines = {
					{
						icon = "skull",
						text = "Coming with Season 3 on Dec 4: a big wave rework! Deep-wave zombies go down easier but hit much harder."
					}
				}
			}
		}
	},
	{
		id = 41,
		version = "4.6",
		title = "The Mystery Merchant",
		date = "Nov 28, 2026",
		popup = true,
		requires = "pixel",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "merchant",
						text = "A Mystery Merchant now shows up in camp now and then. Nobody knows when! He sells 4 goods picked just for you, for Money.",
						requires = "merchant"
					},
					{
						icon = "wardrobe",
						text = "New outfits only he sells: Traveler's Hat, Maid Ribbon, Maid Dress and Shadow Bangs!",
						requires = "merchant"
					},
					{
						icon = "crate",
						text = "Sometimes he brings a crate or an egg from past seasons.",
						requires = { "merchant", "crates" }
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "uiFire",
						text = "Auto Fire on PC now aims for you, like on phones. Hold left click to aim yourself."
					},
					{
						icon = "uiSettings",
						text = "Codes now work even with extra spaces or symbols."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "retry",
						text = "Fewer loading, sound and crash problems, especially on iPhone."
					}
				}
			}
		}
	},
	{
		id = 40,
		version = "4.5",
		title = "Auto Fire & Codes",
		date = "Nov 28, 2026",
		popup = false,
		requires = "pixel",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "uiFire",
						text = "Auto Fire: turn on the new AUTO FIRE button in matches, and your gun shoots whenever zombies are in range!"
					},
					{
						icon = "uiSettings",
						text = "Got a code? Enter it in Settings at camp for a free reward!"
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "uiPlayers",
						text = "You can now add your squadmates as friends right from the results screen!"
					},
					{
						icon = "star",
						text = "Mastery nodes, keystones and upgrades now show clearer numbers."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "play",
						text = "Fixed the loading screen sometimes staying up for a long time when you join."
					},
					{
						icon = "party",
						text = "Fixed Skip turning itself off when someone joined the squad mid-match."
					}
				}
			}
		}
	},
	{
		id = 39,
		version = "4.4",
		title = "7-Day Quest & Friends Online",
		date = "Nov 28, 2026",
		popup = false,
		requires = "pixel",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "uiLeave",
						text = "New Leave button in matches: leave anytime and keep what you earned!"
					},
					{
						icon = "uiPlayers",
						text = "See when your friends come online, right in camp!"
					},
					{
						icon = "missions",
						text = "7-Day Quest: two goals and rewards each day you play. Finish Day 7 for the Survivor Scanner!"
					},
					{
						icon = "missions",
						text = "Played before? Your past days open at once, and wave goals you already beat are ready to claim!"
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{ icon = "party", text = "New players find a squad faster." },
					{
						icon = "uiProfile",
						text = "Your Profile shows your best Hard Mode wave too."
					},
					{
						icon = "uiSettings",
						text = "Bigger, easier-to-read text on phones and tablets."
					},
					{
						icon = "events",
						text = "Weekend Events: Dec 19 is now 2x Mastery XP, and Dec 26 is 2x Season XP for the Season 3 Final Weekend!"
					}
				}
			}
		}
	},
	{
		id = 38,
		version = "4.3",
		title = "Faster Squads & Weekend Events",
		date = "Nov 27, 2026",
		popup = false,
		requires = "pixel",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "party",
						text = "When someone in your squad presses Play Again, everyone ready starts together after 20 seconds."
					},
					{ icon = "uiPlayers", text = "Join your friends' squads from the player list." },
					{
						icon = "events",
						text = "Weekend Events: a new bonus every weekend, like 2x Season XP! See the Weekend tab in Events."
					}
				}
			}
		}
	},
	{
		id = 37,
		version = "4.2",
		title = "Squad Matchmaking & More Gifts",
		date = "Nov 26, 2026",
		popup = false,
		requires = "pixel",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "party",
						text = "Squad Matchmaking: players from other camps can now join your squad on the same map."
					},
					{
						icon = "playGift",
						text = "Play Gifts: a Camp Egg at 60 minutes and a Star Egg at 90 minutes of play each day!",
						requires = "pets"
					},
					{
						icon = "item_hat_bunnyears",
						text = "New hat: Bunny Ears! A thank-you gift with your first Robux purchase."
					},
					{
						icon = "item_hat_bunnyears",
						text = "Already bought something with Robux? Your Bunny Ears are waiting in Outfits."
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{ icon = "shopBasket", text = "The Shop window is bigger on phones." }
				}
			}
		}
	},
	{
		id = 36,
		version = "4.1",
		title = "Bigger Camp & Crate Keeper",
		date = "Nov 25, 2026",
		popup = false,
		requires = { "pixel", "band" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "crate",
						text = "Meet the Crate Keeper in camp to open your crates.",
						requires = "crates"
					},
					{
						icon = "events",
						text = "Something festive is coming! Visit the sleigh in camp for the countdown."
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{ icon = "trophy", text = "Camp is bigger! Top Survivors moved further south." }
				}
			}
		}
	},
	{
		id = 35,
		version = "4.0",
		title = "Ultimates & New Class Window",
		date = "Nov 24, 2026",
		popup = false,
		requires = { "pixel", "ult" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "ult_Titan",
						text = "Ultimates: every class has one, unlocked at Mastery Lv 10."
					},
					{
						icon = "play",
						text = "Fill the gauge, then press T, D-pad left, or tap the Ultimate button."
					},
					{
						icon = "classSurvivor",
						text = "New full-screen Class window with art for every class.",
						requires = "classSelect"
					},
					{
						icon = "zombie",
						text = "New flying zombie: the Rotwing swoops in from wave 41!",
						requires = "rotwing"
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{ icon = "play", text = "Try any class anytime, even ones you own." },
					{ icon = "star", text = "Class Trials now end with the class's Ultimate." }
				}
			}
		}
	},
	{
		id = 34,
		version = "3.9",
		title = "Titan & Raid Changes",
		date = "Nov 22, 2026",
		popup = false,
		sections = {
			{
				kind = "New",
				lines = {
					{ icon = "wardrobe", text = "New in Outfits: Little Devil Horns." }
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "titanMech",
						text = "Titan: the mech now has a health bar instead of being invincible. If it runs out, the mech blows up early."
					},
					{
						icon = "titanMech",
						text = "Hiding in it forever was too safe. It's still big and very tough!"
					},
					{
						icon = "upgrade",
						text = "Titan's Duration upgrade is now Armor (more mech health). Your upgrade levels stay."
					},
					{
						icon = "skull",
						text = "Overseer Raid is tougher for full 4-player squads: more bullets, double laser sweeps and two arms at once.",
						requires = "overseer"
					},
					{
						icon = "daily",
						text = "Daily Rewards now start over after day 7, so you can keep collecting!"
					},
					{
						icon = "crate",
						text = "From round 2, days 2 and 7 give a Season Crate.",
						requires = "crates"
					}
				}
			}
		}
	},
	{
		id = 33,
		version = "3.8",
		title = "Overseer Raid",
		date = "Nov 19, 2026",
		popup = false,
		requires = { "pixel", "raid", "overseer" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "skull",
						text = "New raid: The Overseer, a giant machine eye in a zombie lab. Unlocks at Normal wave 45."
					},
					{
						icon = "warning",
						text = "Dodge its bullet storms: spirals, rings and aimed shots!"
					},
					{
						icon = "uiPlayers",
						text = "Final stage: survive the exploding lab and escape on the helicopter!"
					},
					{
						icon = "labCrate",
						text = "Lab Crates: win them in the raid or buy them with Lab Medals at the Raid Shop."
					},
					{
						icon = "classMechanist",
						text = "New class Mechanist: spark bots, a laser turret and a Sky Mech."
					},
					{
						icon = "syringePistol",
						text = "4 lab guns: Syringe Pistol, Nail Gun, Shrink Ray, Photon Lance."
					},
					{
						icon = "pets",
						text = "New pet Watcher: a flying eye that fires a red orb and shields you.",
						requires = "pets"
					},
					{ icon = "trophy", text = "The Overseer has its own raid leaderboard." }
				}
			}
		}
	},
	{
		id = 32,
		version = "3.7",
		title = "Comeback Rules & Fixes",
		date = "Nov 19, 2026",
		popup = true,
		requires = { "pixel" },
		sections = {
			{
				kind = "Changes",
				lines = {
					{
						icon = "revive",
						text = "Each time you fall, it takes one more wave to come back, up to 4 waves."
					},
					{
						icon = "revive",
						text = "Revive Tickets and Medics still get you up right away!"
					},
					{
						icon = "diamond",
						text = "Diamond rewards now stop growing after wave 50. Spend them wisely in deep waves!"
					},
					{ icon = "shield", text = "Shields now stack, up to half your max health." },
					{
						icon = "crate",
						text = "Raid clears give 1 crate, with a 35% chance of a second.",
						requires = "raid"
					},
					{
						icon = "krakenMedal",
						text = "Raid Medals are a bit harder to earn now. Medals you already have keep their value!",
						requires = "raid"
					},
					{
						icon = "warning",
						text = "Kraken Raid attacks now hit bunkers too. No more hiding inside!",
						requires = "raid"
					},
					{
						icon = "healPulse",
						text = "The Medic Station range circle now shows only while you place it."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "zombie",
						text = "Fixed lag in very deep waves when Frost Giants called too many helpers."
					},
					{
						icon = "pin",
						text = "Zombies stuck in the sea or off the roof now climb back onto the map."
					},
					{ icon = "settings", text = "Smoother play on phones and in big waves." },
					{
						icon = "pets",
						text = "The Ninja Frog's tongue looks right again.",
						requires = "pets"
					}
				}
			}
		}
	},
	{
		id = 31,
		version = "3.6",
		title = "Face Gear",
		date = "Nov 17, 2026",
		popup = false,
		requires = { "pixel" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "item_fg_sun",
						text = "New Face slot in Outfits: Round Glasses, Sunglasses, Tinted Shades and a Neon Visor!"
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "wardrobe",
						text = "Color picker: new brightness bar and darker colors."
					}
				}
			}
		}
	},
	{
		id = 30,
		version = "3.5",
		title = "Brawler",
		date = "Nov 17, 2026",
		popup = false,
		requires = { "pixel", "brawler" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "classBrawler",
						text = "New Epic class: the Brawler. Unlock it with zombie kills and a deep wave."
					},
					{
						icon = "star",
						text = "The Brawler has its own Mastery tree with 3 keystones."
					},
					{ icon = "play", text = "Try the Brawler in Classes before you unlock it." }
				}
			}
		}
	},
	{
		id = 29,
		version = "3.4",
		title = "Deep Run Money",
		date = "Nov 15, 2026",
		popup = false,
		requires = { "pixel" },
		sections = {
			{
				kind = "Changes",
				lines = {
					{ icon = "money", text = "Runs past wave 50 earn money a bit more gently." }
				}
			}
		}
	},
	{
		id = 28,
		version = "3.3",
		title = "Pet Book",
		date = "Nov 15, 2026",
		popup = false,
		requires = { "pixel", "pets" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "pets",
						text = "Moon Egg: 5 night pets, each with a power and a skill!",
						requires = "moon"
					},
					{
						icon = "check",
						text = "Pet Book: see every pet you have ever owned.",
						requires = "book"
					},
					{
						icon = "star",
						text = "Fill a page with Normal pets to get eggs.",
						requires = "book"
					},
					{
						icon = "crown",
						text = "Fill it in Gold for a hat, and in Rainbow for footprints or an effect!",
						requires = "book"
					},
					{
						icon = "wardrobe",
						text = "New hats: Paw Beanie, Night Cap and Dojo Headband. Pick any color!",
						requires = "book"
					},
					{
						icon = "wardrobe",
						text = "New footprints: Paw Prints and Neon Steps. New effect: Moonlight.",
						requires = "book"
					},
					{
						icon = "wardrobe",
						text = "Footprints have their own slot now. Wear them with any effect!",
						requires = "book"
					},
					{
						icon = "trophy",
						text = "Every map now has its own Top 100 for Highest Wave and Hard Mode!",
						requires = "squads"
					},
					{
						icon = "star",
						text = "Map boards start fresh today. Be the first #1!",
						requires = "squads"
					},
					{
						icon = "party",
						text = "Squads that play together share the same rank and stand together!",
						requires = "squads"
					},
					{
						icon = "medalGold",
						text = "Top 100 on a map board wins a medal. Top 10 and Top 3 win crowns!",
						requires = "squads"
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "pets",
						text = "Dojo pets are about 30% stronger. Their skills stay the same."
					}
				}
			}
		}
	},
	{
		id = 27,
		version = "3.2",
		title = "New Zombies",
		date = "Nov 14, 2026",
		popup = false,
		requires = { "pixel" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "zombie",
						text = "Splitter: a big zombie carrying three little ones. Knock it down and they jump off!"
					},
					{
						icon = "warning",
						text = "Spore Pods fall from the sky! Get out of the red circle before they land."
					},
					{
						icon = "target",
						text = "Shoot a Spore Pod to break it and stop the Crawlers."
					},
					{
						icon = "skull",
						text = "Crawlers: tiny, fast critters that pop out of Spore Pods."
					},
					{
						icon = "steelBarricade",
						text = "From wave 41, scrap versions show up with carts, drums and metal plates."
					}
				}
			}
		}
	},
	{
		id = 26,
		version = "3.1",
		title = "Any Color You Like",
		date = "Nov 13, 2026",
		popup = false,
		requires = { "pixel" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "wardrobe",
						text = "Pick any color for hair, eyes, hats, tops, pants and shoes!"
					},
					{ icon = "wardrobe", text = "My colors keeps your favorite colors." },
					{
						icon = "wardrobe",
						text = "Same color for all: match your top, pants and shoes in one tap."
					}
				}
			}
		}
	},
	{
		id = 25,
		version = "3.0",
		title = "Kraken Raid",
		date = "Nov 12, 2026",
		popup = false,
		requires = { "pixel", "raid" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "skull",
						text = "Kraken Raid: fight a giant Zombie Kraken on a ship at sea."
					},
					{ icon = "trophy", text = "Raids unlock at Normal wave 30." },
					{ icon = "pin", text = "New Heliport in the northeast corner of camp." },
					{
						icon = "uiPlayers",
						text = "Raid with up to 4 players, matched across camps."
					},
					{
						icon = "classTidecaller",
						text = "New class Tidecaller: waves, kraken arms and whirlpools."
					},
					{
						icon = "harpoonPistol",
						text = "4 raid guns: Harpoon Pistol, Tide Shotgun, Riptide Rifle, Anchor Cannon."
					},
					{
						icon = "pets",
						text = "New pet Baby Kraken: hits bosses harder.",
						requires = "pets"
					},
					{
						icon = "krakenMedal",
						text = "Spend Kraken Medals on more Kraken Crates at the Raid Shop."
					},
					{
						icon = "crate",
						text = "Kraken Crates are also in the Shop.",
						requires = { "raid", "crates" }
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{ icon = "skull", text = "Very deep waves now hit harder." },
					{
						icon = "play",
						text = "After you unlock Raids, Play lets you pick Survival or Kraken Raid."
					},
					{
						icon = "pin",
						text = "Camp: the quest board is a little smaller and moved near the Heliport."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{ icon = "uiSettings", text = "Fewer crashes on PlayStation." },
					{
						icon = "seasonPass",
						text = "Season Pass: Dojo Star Eggs now show in the Premium list.",
						requires = { "season:2", "pets" }
					}
				}
			}
		}
	},
	{
		id = 24,
		version = "2.9",
		title = "Dojo Star Egg",
		date = "Nov 7, 2026",
		requires = { "pixel", "pets", "season:2", "crates" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "pets",
						text = "Dojo Star Egg in the Shop: 5 ninja pets (Rare, Epic and Legendary)."
					},
					{
						icon = "star",
						text = "Star Egg pets have a power AND a skill they use in matches."
					},
					{
						icon = "upgrade",
						text = "Pet skills hit harder every wave and grow with your gun."
					}
				}
			},
			{
				kind = "New",
				title = "DOJO PETS",
				lines = {
					{
						icon = "health",
						text = "Samurai Shiba: +4.5% max health, sends a sword wave"
					},
					{
						icon = "uiDash",
						text = "Ninja Cat: -0.07s dash cooldown, throws a boomerang shuriken"
					},
					{
						icon = "play",
						text = "Kitsune: +5% move speed, blue foxfire blocks spit and bursts"
					},
					{
						icon = "fire",
						text = "Ninja Frog: +7% skill damage, tongue pulls in zombies and grabs crates"
					},
					{
						icon = "pistol",
						text = "Shadow: +7.5% gun damage, strikes with a huge sword"
					}
				}
			}
		}
	},
	{
		id = 23,
		version = "2.8",
		title = "Pets!",
		date = "Nov 7, 2026",
		requires = { "pixel", "pets" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "pets",
						text = "Pets: hatch an egg and pick a pet to follow you around."
					},
					{
						icon = "pin",
						text = "New Pet Den in camp: the Egg Nest for eggs, the Pet Keeper for your pets."
					},
					{
						icon = "money",
						text = "Camp Egg: 6,000 Money. See the odds before you hatch."
					},
					{
						icon = "medalGold",
						text = "Merge 3 of the same pet into Gold, and 3 Gold into Rainbow."
					},
					{
						icon = "seasonPass",
						text = "Dojo Star Eggs are now in the Season Pass.",
						requires = "season:2"
					},
					{ icon = "missions", text = "Quest stars now give Camp Eggs too." }
				}
			},
			{
				kind = "New",
				title = "PET POWERS",
				lines = {
					{ icon = "health", text = "Puppy: +3.5% max health" },
					{ icon = "healPulse", text = "Kitty: +20% health regen" },
					{ icon = "play", text = "Bunny: +4% move speed" },
					{ icon = "uiDash", text = "Fox Cub: -0.06s dash cooldown" },
					{ icon = "pistol", text = "Leaf Tanuki: +4% gun damage" },
					{ icon = "fire", text = "Baby Dragon: +7% skill damage" },
					{ icon = "medalGold", text = "Gold pets are 1.5x, Rainbow pets are 2.25x!" }
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "playGift",
						text = "Play Gifts: the 20-minute gift is now a Camp Egg."
					}
				}
			}
		}
	},
	{
		id = 20,
		version = "3.0",
		title = "Power Cards!",
		popup = true,
		requires = { "pixel", "powerCards" },
		sections = {
			{
				kind = "New",
				lines = {
					{ icon = "pcard_backmark", text = "Every 5 waves, pick 1 of 3 cards!" },
					{ icon = "star", text = "Cards come in Common, Rare, Epic and Legendary." },
					{
						icon = "pcard_AirSupport",
						text = "Legendary cards call air strikes, lightning and more!"
					},
					{ icon = "upgrade", text = "Pick the same card again to level it up." },
					{
						icon = "pcard_BlackHole",
						text = "Black holes, meteors, slow time... 36 cards to find!"
					},
					{ icon = "pcard_Wildfire", text = "Match 2 cards to find secret Combos!" },
					{ icon = "trophy", text = "Every match is a new build. Try them all!" }
				}
			}
		}
	},
	{
		id = 22,
		version = "2.7",
		title = "Season 2: Neon Dojo",
		date = "Nov 6, 2026",
		popup = true,
		requires = "season:2",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "seasonPass",
						text = "Season 2: Neon Dojo is here with a new 40-tier Season Pass!"
					},
					{
						icon = "wardrobe",
						text = "Earn the Indigo Shinobi outfit and Tabi Boots for free."
					},
					{
						icon = "wardrobe",
						text = "Go Premium for the Exclusive Shadow Ninja outfit, Ninja Mask and Shadow Tabi."
					},
					{
						icon = "dojoCrate",
						text = "New Dojo Crate: 4 ninja weapons and the Ninja class (1% per crate).",
						requires = "crates"
					},
					{
						icon = "classNinja",
						text = "Ninja: a new Legendary class with Shuriken Storm, Substitution and Thousand Cuts.",
						requires = "crates"
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "crate",
						text = "Season Pass crates are now Dojo Crates. Necro Crates are still in the Shop.",
						requires = "crates"
					},
					{
						icon = "shopBasket",
						text = "Flip through the Shop's Crates section to find past season crates.",
						requires = "crates"
					}
				}
			}
		}
	},
	{
		id = 21,
		version = "2.6",
		title = "Class Mastery",
		date = "Nov 5, 2026",
		requires = { "pixel", "mastery" },
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "star",
						text = "Class Mastery: level up each class and build its skill tree."
					},
					{ icon = "trophy", text = "Each class has 3 Keystones. You can pick 1." },
					{
						icon = "upgrade",
						text = "Your tree opens up as you go: each pick shows the next nodes."
					},
					{
						icon = "star",
						text = "Some nodes link two branches: spend points in both to unlock them."
					},
					{
						icon = "uiProfile",
						text = "Camp Level: every run counts, with 5 small bonuses."
					},
					{ icon = "trophy", text = "See your Mastery and Camp XP after every run." },
					{
						icon = "money",
						text = "Today's Map: play the daily map for +20% Money!",
						requires = "todayMap"
					},
					{
						icon = "doubleXp",
						text = "New 2x XP pass in the Shop: level up your Mastery twice as fast."
					},
					{
						icon = "uiPlayers",
						text = "Invite a friend and play together to both get Buddy Sparks!",
						requires = "invite"
					}
				}
			},
			{
				kind = "New",
				title = "KEYSTONES",
				lines = {
					{
						icon = "classSurvivor",
						text = "Survivor: Rotary Turret, Double Blast, Thorn Wall"
					},
					{
						icon = "classMarksman",
						text = "Marksman: Bullet Hail, Deadeye Stance, Mega Rail"
					},
					{
						icon = "classEngineer",
						text = "Technician: Fortress Plate, Tesla Tower, Overclock Max"
					},
					{ icon = "classMedic", text = "Medic: Life Wave, Mega Station, Phoenix" },
					{
						icon = "classDemolitionist",
						text = "Demolitionist: Skip Bomb, Shock Toss, Fire Link"
					},
					{
						icon = "classCryo",
						text = "Cryo: Blizzard Bomb, Glacier Pylon, Absolute Shatter"
					},
					{
						icon = "classChemist",
						text = "Plague Doctor: Plague Cloud, Plague Lantern, Pandemic"
					},
					{
						icon = "classBastion",
						text = "Sentinel: Fortress Bunker, Dragon Turret, Drone Swarm"
					},
					{ icon = "classTitan", text = "Titan: Titan Slam, Rocket Barrage, Mega Mech" },
					{
						icon = "classNecromancer",
						text = "Necromancer: Grave Lords, Behemoth, Soul Storm",
						requires = "crates"
					},
					{
						icon = "classNinja",
						text = "Ninja: Star Tempest, Shadow Swap, Shadow Dance",
						requires = { "crates", "season:2" }
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "shopBasket",
						text = "The Shop is simpler: crates are now at the top."
					},
					{
						icon = "upgrade",
						text = "The Classes window is simpler: short lines, tap a card for details."
					},
					{
						icon = "retry",
						text = "Reset a tree for free anytime at camp, or press Auto to fill it."
					}
				}
			}
		}
	},
	{
		id = 18,
		version = "2.5",
		title = "Bigger & Brighter!",
		date = "Nov 3, 2026",
		popup = true,
		requires = "pixel",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "pin",
						text = "The Subway is rebuilt! Zombies pour out of a wrecked train."
					},
					{
						icon = "warning",
						text = "Red lights flash over the train doors that are about to open."
					},
					{
						icon = "skull",
						text = "Subway bosses smash their way out of the big middle door!"
					},
					{
						icon = "item_fx_sparkles",
						text = "Neon glow! Bullets, blasts and lights now shine bright."
					},
					{
						icon = "star",
						text = "Rooftops in the evening: city lights, taxis below and a HOTEL sign."
					},
					{
						icon = "pin",
						text = "Cargo Ship: waves splash on the hulls and the radar spins."
					},
					{
						icon = "tent",
						text = "The camp comes alive: trucks rumble and the campfire smokes."
					},
					{
						icon = "titanMech",
						text = "Titan can dash in the mech, and missiles fly from a new pod!"
					},
					{
						icon = "pistol",
						text = "Shooting feels punchier: a new aim pose, bright bullets and hot flashes!"
					},
					{
						icon = "zombie",
						text = "Zombies flinch, fly back and fall in new ways to lightning and blasts."
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "shotgun",
						text = "Every gun sounds and feels different: pumps, clacks, heat-up and booms!"
					},
					{
						icon = "assaultRifle",
						text = "Switch guns to hear a reload and see the gun's name over your head."
					},
					{
						icon = "diamond",
						text = "Ding! A sound tells you when your next gun is ready to buy."
					},
					{
						icon = "trophy",
						text = "The last zombie of each wave goes down in slow motion."
					},
					{
						icon = "dualPistols",
						text = "Bullets now match your aim exactly, and your teammates' do too."
					}
				}
			}
		}
	},
	{
		id = 17,
		version = "2.4",
		title = "The Horde Is Coming!",
		date = "Nov 2, 2026",
		popup = true,
		requires = "pixel",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "wardrobe",
						text = "New sets, hair, faces and hats in Outfits, and you can pick their colors!",
						requires = "outfits2"
					},
					{
						icon = "skull",
						text = "Hurt a boss below 30% and it calls a horde for help. Finish it fast!"
					},
					{
						icon = "warning",
						text = "The mark on the boss health bar shows when the horde will come."
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "zombie",
						text = "More zombies show up in waves 5 to 19, but each one is no tougher."
					},
					{
						icon = "uiFire",
						text = "Waves 13 to 26 get harder: zombies take more hits and hit harder."
					},
					{
						icon = "health",
						text = "After the boss air strike, you get 1 heal pack instead of 2 supply drops."
					},
					{
						icon = "diamond",
						text = "Zombies blasted by the air strike drop half the diamonds."
					},
					{
						icon = "star",
						text = "Your combo now stays alive in the break after every cleared wave."
					},
					{
						icon = "minigun",
						text = "The slot 4 gun now costs 1,200 diamonds (was 1,400)."
					},
					{
						icon = "play",
						text = "Phones and tablets: a big Buy button pops up when your next gun is ready."
					},
					{
						icon = "trophy",
						text = "Your next goal now shows right above Play Again after a run."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{ icon = "wardrobe", text = "Characters in menus look sharp on phones now." },
					{
						icon = "uiProfile",
						text = "Fixed name tags left behind in camp when someone jumps off screen."
					}
				}
			}
		}
	},
	{
		id = 16,
		version = "2.3",
		title = "Boss Air Strike!",
		date = "Oct 31, 2026",
		popup = true,
		requires = "pixel",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "pcard_AirSupport",
						text = "Beat a boss and a giant bomber swoops in to blast the zombies away!"
					},
					{ icon = "emoteYay", text = "Everyone cheers when the boss goes down. Yay!" },
					{
						icon = "diamondCrate",
						text = "After the air strike, grab 2 supply drops and catch your breath for 5 seconds."
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "zombie",
						text = "From wave 4, more zombies swarm in, but each one goes down faster!"
					},
					{
						icon = "skull",
						text = "Waves 10 and 20 bring a giant horde with the boss. Blast them all!"
					},
					{
						icon = "star",
						text = "Your combo stays alive through the air strike and the break."
					},
					{
						icon = "missions",
						text = "Kill and combo quests need a few more now, since there are more zombies to go around."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "uiProfile",
						text = "Fixed your survivor jittering while walking in camp on phones."
					}
				}
			}
		}
	},
	{
		id = 15,
		version = "2.2",
		title = "New Bosses & Scrap Horde",
		date = "Oct 31, 2026",
		popup = true,
		requires = "pixel",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "skull",
						text = "Two new bosses! The Leaper jumps in at wave 30 and the Wrecker smashes in at wave 40."
					},
					{
						icon = "zombie",
						text = "From wave 41, the Scrap Horde shows up: Junkers, Scrap Rats, Gas Cans and more!"
					},
					{
						icon = "fire",
						text = "Gas Cans spill oil. Set it on fire to burn the zombies standing in it!"
					},
					{
						icon = "trophy",
						text = "Survive until time runs out to see WAVE SURVIVED! Defeat every zombie for a big WAVE CLEAR!"
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{ icon = "skull", text = "From wave 50, bosses come back in new colors." },
					{ icon = "star", text = "Zombies change color as the waves get harder." },
					{
						icon = "clock",
						text = "Big waves now spread out over the whole wave instead of rushing in all at once."
					},
					{
						icon = "flameTurret",
						text = "Flame Turret and Flamethrower fire now looks as long as it really reaches."
					},
					{
						icon = "settings",
						text = "On phones, the health and gun buttons now sit right under the top bar."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "retry",
						text = "Fixed an endless loading screen when joining a match."
					},
					{
						icon = "check",
						text = "Fixed your survivor sometimes not showing in the first match."
					},
					{
						icon = "zombie",
						text = "Zombies move smoothly even when your connection is slow."
					}
				}
			}
		}
	},
	{
		id = 14,
		version = "2.1",
		title = "Quests, Dash & More",
		date = "Oct 30, 2026",
		popup = true,
		requires = "pixel",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "uiDash",
						text = "New Dash move! Zip through zombies with Shift, the dash button or your controller."
					},
					{
						icon = "missions",
						text = "One Quests window for Daily Quests, Weekly Quests and Achievements!"
					},
					{
						icon = "star",
						text = "Quests now give gold stars. Fill the Star Board for money, crates, wings and more!"
					},
					{
						icon = "clock",
						text = "New Weekly Quests: bigger goals that reset every week."
					},
					{
						icon = "trophy",
						text = "Achievements: earn stars for big goals like reaching wave 25 or defeating 10,000 zombies."
					},
					{
						icon = "classChemist",
						text = "New Epic class: the Plague Doctor! Green gas spreads from zombie to zombie."
					},
					{
						icon = "target",
						text = "New Shooting Range in camp! Try any gun on training dummies, even ones you don't own yet."
					},
					{
						icon = "playGift",
						text = "New Play Gifts! Keep playing to unlock up to 6 gifts a day. Claim them in Events at camp."
					},
					{
						icon = "trophy",
						text = "A new results screen! Your squad lines up by damage and the top player wears the MVP crown."
					},
					{
						icon = "emoteHaha",
						text = "On PC, press 1 to 7 to emote right away, even in a match."
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "skull",
						text = "Whole squad down? LAST STAND gives you one big Revive button."
					},
					{
						icon = "missions",
						text = "The results screen now shows your next goal and its reward."
					},
					{
						icon = "diamond",
						text = "Playing in a squad? You now get more diamonds when a teammate defeats a zombie."
					},
					{
						icon = "health",
						text = "Your health comes back faster when your max health is higher."
					},
					{ icon = "health", text = "You can grab heal packs even at full health." },
					{
						icon = "clock",
						text = "Less waiting: the next wave starts 3 seconds after you clear one."
					},
					{ icon = "rifle", text = "Bullets fly faster, so they reach zombies sooner." },
					{
						icon = "upgrade",
						text = "Gun and skill upgrades are stronger. Late waves (35+) grow tougher more slowly, and solo bosses have less health."
					},
					{
						icon = "crate",
						text = "Crates no longer have guaranteed drops. Every crate shows its odds before you open it.",
						requires = "crates"
					},
					{
						icon = "crate",
						text = "Getting a crate prize you already own now gives less money.",
						requires = "crates"
					},
					{
						icon = "music",
						text = "New sounds for class skills, and the music is a little quieter."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "target",
						text = "Shots now hit where you aim. Aim at a zombie's body and it gets hit!"
					}
				}
			}
		}
	},
	{
		id = 13,
		version = "2.0",
		title = "New Look!",
		date = "Oct 30, 2026",
		popup = true,
		requires = "pixel",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "party",
						text = `{News.OLD_GAME_NAME} is now {News.GAME_NAME}!`
					},
					{ icon = "star", text = "The whole game has a brand-new pixel art style!" },
					{
						icon = "pin",
						text = "All 3 maps got a pixel makeover: Rooftops, Cargo Ship and Subway. Hard mode nights too!"
					},
					{
						icon = "wardrobe",
						text = "Outfits now come as Tops and Bottoms. Mix and match them!"
					},
					{
						icon = "check",
						text = "Every outfit you owned was redrawn for you. You kept them all!"
					},
					{
						icon = "wardrobe",
						text = "3 new hairstyles in Outfits: Fluffy Curls, Messy Short and Shaggy!"
					},
					{
						icon = "wardrobe",
						text = "New Extras tab in Outfits! Add wings, a fox tail and sparkly effects to your survivor."
					},
					{
						icon = "wardrobe",
						text = "2 new free outfits: Everyday Hoodie and Track Jacket!"
					},
					{
						icon = "wardrobe",
						text = "Pick your hoodie color, or change the trim on the Tactical Vest and Biker Jacket."
					}
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "settings",
						text = "Screen shake is off now. Turn it on in Settings if you like it!"
					},
					{ icon = "tent", text = "You now walk faster around camp." }
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "retry",
						text = "Stuck on a loading screen? A Rejoin button now shows up."
					}
				}
			}
		}
	},
	{
		id = 10,
		version = "1.9",
		title = "Send Us Feedback",
		date = "Oct 20, 2026",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "feedback",
						text = "Tell us what you think! Open the menu at the top right and pick Feedback."
					},
					{
						icon = "thumbUp",
						text = "Give the game a thumbs up or down and write a message. We read every one!"
					}
				}
			}
		}
	},
	{
		id = 9,
		version = "1.8",
		title = "Smoother Mobile",
		date = "Oct 20, 2026",
		sections = {
			{
				kind = "Changes",
				lines = {
					{
						icon = "target",
						text = "Phones: just hold the fire button to auto-aim. Drag it to aim yourself."
					},
					{ icon = "zombie", text = "Big zombie hordes run smoother on phones." }
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "diamond",
						text = "Phones: the BUY buttons are back at the top left, away from your thumb."
					}
				}
			}
		}
	},
	{
		id = 8,
		version = "1.7",
		title = "New Map: Subway",
		date = "Oct 18, 2026",
		popup = true,
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "pin",
						text = "New map: Subway! Fight across three platforms in an abandoned station."
					},
					{
						icon = "zombie",
						text = "Zombies climb up from the tracks and pour down the stairs."
					},
					{ icon = "shield", text = "Take cover behind pillars and stopped trains." },
					{ icon = "skull", text = "Hard mode: the station runs on emergency power." },
					{ icon = "music", text = "The station has its own music." }
				}
			},
			{
				kind = "Changes",
				lines = {
					{
						icon = "play",
						text = "Map arrows now loop around, so both arrows always work."
					}
				}
			}
		}
	},
	{
		id = 7,
		version = "1.6",
		title = "Quick Play",
		date = "Oct 14, 2026",
		sections = {
			{
				kind = "Changes",
				lines = {
					{
						icon = "party",
						text = "Press Play to jump straight into a squad. No more walking to the pads!"
					}
				}
			}
		}
	},
	{
		id = 6,
		version = "1.5",
		title = "Four New Guns",
		date = "Oct 12, 2026",
		popup = true,
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "rayGun",
						text = "Ray Gun (Legendary pistol): plasma balls that pop and hit every zombie nearby."
					},
					{
						icon = "buzzsaw",
						text = "Buzzsaw (Legendary): three spinning saw blades that rip through every zombie in their path."
					},
					{
						icon = "seekerRifle",
						text = "Seeker Rifle (Epic rifle): smart rounds curve to chase down zombies."
					},
					{
						icon = "gatlingCannon",
						text = "Gatling Cannon (Epic heavy): spins up to over 30 shots a second. Hold the trigger!"
					},
					{ icon = "money", text = "Find them all in Guns at camp." }
				}
			}
		}
	},
	{
		id = 5,
		version = "1.4",
		title = "Easier Names",
		date = "Oct 12, 2026",
		sections = {
			{
				kind = "Changes",
				lines = {
					{ icon = "pistol", text = "Loadout is now called Guns." },
					{ icon = "wardrobe", text = "The Tailor's shop is now called Outfits." },
					{ icon = "turret", text = "Class gear is now called Skills." },
					{ icon = "daily", text = "Login Rewards are now Daily Rewards." },
					{ icon = "party", text = "Squad buttons now say Create Squad and Start!" }
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "party",
						text = "The camp guide now points at the squad buttons after you step on a pad."
					}
				}
			}
		}
	},
	{
		id = 4,
		version = "1.3",
		title = "Faster Results",
		date = "Oct 12, 2026",
		sections = {
			{
				kind = "Changes",
				lines = {
					{
						icon = "skull",
						text = "Whole squad down? Your results and the Revive button now show on one screen."
					},
					{
						icon = "revive",
						text = "Revive to keep going, or pick Lobby or Play Again to end the run."
					},
					{
						icon = "party",
						text = "Down while your squad fights? A smaller bar lets you spectate them. Switch with the arrows or A/D."
					}
				}
			}
		}
	},
	{
		id = 3,
		version = "1.2",
		title = "Leaderboard Seasons",
		date = "Oct 10, 2026",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "clock",
						text = "Top Survivors boards now run in 4-week seasons. Each board shows the time left."
					},
					{
						icon = "medalGold",
						text = "Finish a season in the Top 100 to earn a medal. Your best one stays next to your name!"
					},
					{
						icon = "crown",
						text = "Top 10 earn the Silver Crown and Top 3 the Gold Crown. Wear them in Outfits!"
					},
					{
						icon = "trophy",
						text = "Every past season keeps its final ranks. Check them on the Leaderboard!"
					},
					{ icon = "uiProfile", text = "Your season medals are kept in your Profile." }
				}
			}
		}
	},
	{
		id = 2,
		version = "1.1",
		title = "Balance Update",
		date = "Oct 10, 2026",
		sections = {
			{
				kind = "Changes",
				lines = {
					{
						icon = "healPulse",
						text = "Medic: Heal Pulse now has a 2s cooldown and Defibrillator a 5s cooldown."
					},
					{
						icon = "steelBarricade",
						text = "Turrets, barricades and bunkers gain less health after wave 25."
					},
					{
						icon = "skull",
						text = "After wave 30, zombie hits slowly get stronger again."
					}
				}
			},
			{
				kind = "Fixes",
				lines = {
					{
						icon = "classNecromancer",
						text = "Got a class from a crate or login reward? \"Unlock a new class\" now counts it."
					},
					{
						icon = "trophy",
						text = "VIEW ALL on the Top Survivors boards now works on phones."
					}
				}
			}
		}
	},
	{
		id = 1,
		version = "1.0",
		title = "Grand Opening",
		date = "Oct 9, 2026",
		sections = {
			{
				kind = "New",
				lines = {
					{
						icon = "party",
						text = "4-player co-op wave defense. Survive as long as you can!"
					},
					{ icon = "pin", text = "Two maps: Rooftops and Cargo Ship." },
					{
						icon = "classSurvivor",
						text = "8 classes with 3 unique gadgets each. Unlock new ones with money."
					},
					{
						icon = "assaultRifle",
						text = "18 guns across 4 slots. Upgrade each one up to level 5."
					},
					{ icon = "upgrade", text = "Upgrade every class gadget at the Upgrades shop." },
					{
						icon = "minigun",
						text = "Have all 4 guns in a run? Keep buying Damage +15% to hit harder!"
					},
					{
						icon = "health",
						text = "Supply drops: heal packs and diamonds fall during runs. Grab them!"
					},
					{
						icon = "skull",
						text = "Hard Mode unlocks at wave 20: night siege, Blood Moon boss waves and 2x money."
					},
					{
						icon = "trophy",
						text = "Top Survivors boards: Highest Wave, Zombie Kills and Hard Mode."
					},
					{
						icon = "missions",
						text = "Five daily quests, plus Daily Rewards every day you play."
					},
					{
						icon = "seasonPass",
						text = "Season Pass with 40 tiers of rewards.",
						requires = "season"
					},
					{
						icon = "necroCrate",
						text = "Necro Crates with 4 crate-only guns and the Necromancer class.",
						requires = "crates"
					},
					{
						icon = "wardrobe",
						text = "Dress up with hairstyles, faces, outfits, shoes and hats."
					},
					{
						icon = "emoteHaha",
						color = Color3.fromRGB(255, 214, 70),
						text = "Emotes in camp: press B or tap the Emotes button."
					},
					{ icon = "vibration", text = "Controller support with vibration." }
				}
			}
		}
	}
}

News.latestPost = 0

for _, post in News.posts do
	News.latestPost = math.max(News.latestPost, post.id)
end

News.latestNote = 0

for _, note in News.notes do
	News.latestNote = math.max(News.latestNote, note.id)
end

local function notOpenedYet(requires, p: number): boolean
	if type(requires) == "table" then
		for _, item in requires do
			if notOpenedYet(item, p) then
				return true
			end
		end

		return false
	else
		if requires == "powerCards" then
			return not Cards.isEnabled(RunService:IsStudio())
		elseif requires == "mastery" then
			return not Mastery.isEnabled()
		elseif requires == "pets" then
			return not Pets.on()
		elseif requires == "raid" then
			return not Raid.on()
		elseif requires == "merchant" then
			return not Merchant.on()
		elseif requires == "moon" then
			return not Pets.moonOn()
		elseif requires == "book" then
			return not Pets.bookOn()
		elseif requires == "brawler" then
			return not Missions.on(Classes.Brawler)
		elseif requires == "overseer" then
			return not Raid.overseerOn()
		elseif requires == "ult" then
			return not Ultimates.on()
		elseif requires == "holiday" then
			local CampEvent = require(script.Parent.CampEvent)
			return CampEvent.state(p) ~= "live"
		elseif requires == "reforge" then
			return not Reforge.on()
		elseif requires == "towerHard" then
			local Towers = require(script.Parent.Towers)
			return not Towers.hardOn()
		elseif requires == "band" then
			local Plaza = require(script.Parent.Plaza)
			return not Plaza.band
		end

		local v = tonumber(string.match(type(requires) ~= "string" and "" or requires, "^season:(%d+)$"))
		local v2 = v and Season.byId[v]
		return v2 ~= nil and Season.clock(p) < v2.startsAt
	end
end

function News.seenAtStart(p: number)
	local maxId = 0
	local maxId2 = 0

	for _, post in News.posts do
		if not notOpenedYet(post.requires, p) then
			maxId = math.max(maxId, post.id)
		end
	end

	for _, note in News.notes do
		if not notOpenedYet(note.requires, p) then
			maxId2 = math.max(maxId2, note.id)
		end
	end

	return maxId, maxId2
end

return News