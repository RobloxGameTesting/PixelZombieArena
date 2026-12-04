local Admins = require(script.Parent.Parent.Admins)
local Classes = require(script.Parent.Classes)
local Crates = require(script.Parent.Crates)
local Season = require(script.Parent.Season)

local ClassTrial = {}
ClassTrial.enabled = true
ClassTrial.maxMatches = 6
ClassTrial.reward = 1000
ClassTrial.damageTaken = 0.5
ClassTrial.npc = "Instructor"
ClassTrial.gunTier = 3
ClassTrial.introTime = 3
ClassTrial.beatDelay = 1
ClassTrial.placeWait = 6
ClassTrial.beatTimeout = 22
ClassTrial.nextDelay = 1.5
ClassTrial.completeTime = 1.5
ClassTrial.campDelay = 3
ClassTrial.uses = 3
ClassTrial.lines = {
	Start = "Show me what you've got! I'll cover you.",
	Complete = "Want it for real? See me at Classes!",
	CompleteOwned = "Nice work! Come back and practice anytime.",
	Down = "Up you get! Keep going!"
}

function ClassTrial.isOn(p)
	local RunService = game:GetService("RunService")
	local isStudio = RunService:IsStudio()

	if ClassTrial.enabled == true then
		return true
	end

	return ClassTrial.enabled == "studio" and isStudio and (p == nil or Admins.canCheat(p))
end

function ClassTrial.canTry(value, _, p)
	if typeof(value) ~= "string" or not ClassTrial.isOn(p) then
		return false
	end

	local class = Classes[value]

	if typeof(class) ~= "table" or not class.gears or class.comingSoon or not ClassTrial.beats[value] then
		return false
	end

	if Crates.hides(class, p) then
		return false
	end

	local RunService = game:GetService("RunService")
	local v

	if RunService:IsServer() then
		v = os.time()
	else
		v = workspace:GetServerTimeNow()
	end

	return Season.opened(class, v)
end

local function g(...)
	return { ... }
end

ClassTrial.beats = {
	Survivor = {
		{
			slot = 1,
			card = "Put a wall in front of you",
			say = "Wall them off!",
			spawn = {
				{
					shape = "cluster",
					distance = 320,
					groups = { g("Walker", 10), g("Runner", 2) }
				}
			}
		},
		{
			slot = 2,
			wait = "placed",
			card = "Zombies blow up when they step on it",
			say = "Drop a mine and let them walk in!",
			spawn = {
				{
					shape = "around",
					distance = 220,
					sides = 2,
					groups = { g("Walker", 6) },
					speed = 0.6
				}
			}
		},
		{
			slot = 3,
			uses = 2,
			wait = "placed",
			card = "A turret shoots on its own",
			say = "Set up a turret!",
			spawn = {
				{
					shape = "around",
					distance = 240,
					sides = 3,
					groups = { g("Walker", 5), g("Runner", 1) }
				}
			}
		}
	},
	Marksman = {
		{
			slot = 1,
			card = "Lock onto all of them at once",
			say = "Spread out targets? Lock them all!",
			spawn = {
				{
					shape = "grid",
					distance = 280,
					gap = 120,
					groups = { g("Walker", 8) },
					speed = 0.5
				}
			}
		},
		{
			slot = 2,
			card = "Aim steady and shoot through the line",
			say = "Steady... your shots go through!",
			spawn = {
				{
					shape = "line",
					distance = 400,
					gap = 30,
					groups = { g("Walker", 12) },
					speed = 0.6
				}
			}
		},
		{
			slot = 3,
			uses = 2,
			card = "One shot clears the whole line",
			say = "Line them up and fire the rail!",
			spawn = {
				{
					shape = "line",
					distance = 420,
					gap = 24,
					groups = { g("Walker", 18), g("Brute", 1) },
					speed = 0.6
				}
			}
		}
	},
	Engineer = {
		{
			slot = 1,
			card = "Put a wall in front of you",
			say = "Wall them off!",
			spawn = {
				{
					shape = "cluster",
					distance = 320,
					groups = { g("Walker", 10), g("Runner", 4) }
				}
			}
		},
		{
			slot = 2,
			wait = "placed",
			card = "Drop a coil, it zaps on its own",
			say = "Drop a coil and watch it zap!",
			spawn = {
				{
					shape = "around",
					distance = 200,
					sides = 2,
					groups = { g("Walker", 8) }
				}
			}
		},
		{
			slot = 3,
			uses = 2,
			extra = { gear = "TeslaCoil", uses = 1 },
			wait = "placed",
			waitGear = "TeslaCoil",
			waitCount = 2,
			card = "Overclock your coils near you",
			say = "Drop another coil, then overclock them!",
			spawn = {
				{
					shape = "around",
					gear = "TeslaCoil",
					distance = 220,
					sides = 3,
					groups = { g("Walker", 8), g("Runner", 2) }
				}
			}
		}
	},
	Medic = {
		{
			slot = 1,
			lowHp = 0.6,
			card = "Heal yourself and push them back",
			say = "Patch up and push them away!",
			spawn = {
				{
					shape = "cluster",
					distance = 340,
					groups = { g("Spitter", 3), g("Walker", 6) }
				}
			}
		},
		{
			slot = 2,
			wait = "placed",
			card = "A station heals you while you fight",
			say = "Set up a station and hold here!",
			spawn = {
				{
					shape = "sides",
					sides = 2,
					distance = 320,
					groups = { g("Walker", 10) },
					speed = 0.7
				}
			}
		},
		{
			slot = 3,
			uses = 2,
			lowHp = 0.3,
			card = "Shock yourself back to full health",
			say = "You're hurt! Use the defibrillator!",
			spawn = {
				{
					shape = "ring",
					distance = 260,
					groups = { g("Walker", 8) }
				}
			}
		}
	},
	Demolitionist = {
		{
			slot = 1,
			card = "Throw it into the crowd",
			say = "Big crowd? Blow it up!",
			spawn = {
				{
					shape = "cluster",
					distance = 300,
					groups = { g("Walker", 16) },
					speed = 0.5
				}
			}
		},
		{
			slot = 2,
			card = "Drop it at your feet, then step back",
			say = "Drop the bomb and step back!",
			spawn = {
				{
					shape = "cluster",
					distance = 460,
					groups = { g("Runner", 8) },
					speed = 0.7,
					delay = 1.5
				}
			}
		},
		{
			slot = 3,
			uses = 2,
			card = "Set their path on fire",
			say = "Here they come! Light up the path!",
			spawn = {
				{
					shape = "door",
					gap = 0.3,
					groups = { g("Walker", 20) }
				}
			}
		}
	},
	Cryo = {
		{
			slot = 1,
			card = "Freeze them, then shoot for extra damage",
			say = "Freeze them solid!",
			spawn = {
				{
					shape = "cluster",
					distance = 300,
					groups = { g("Walker", 12), g("Brute", 1) },
					speed = 0.6
				}
			}
		},
		{
			slot = 2,
			wait = "placed",
			card = "It slows everything nearby",
			say = "Drop an emitter and slow them down!",
			spawn = {
				{
					shape = "around",
					distance = 220,
					sides = 2,
					groups = { g("Runner", 8) }
				}
			}
		},
		{
			slot = 3,
			uses = 2,
			card = "Freeze everything around you",
			say = "They're all around you! Freeze them!",
			spawn = {
				{
					shape = "ring",
					distance = 260,
					groups = { g("Walker", 24) },
					speed = 0.6
				}
			}
		}
	},
	Chemist = {
		{
			slot = 1,
			card = "Poison the whole crowd",
			say = "Toss it right in the middle!",
			spawn = {
				{
					shape = "cluster",
					distance = 300,
					groups = { g("Walker", 14) },
					speed = 0.6
				}
			}
		},
		{
			slot = 2,
			wait = "placed",
			card = "Its gas hurts everything around it",
			say = "Set it down and let the gas work!",
			spawn = {
				{
					shape = "around",
					distance = 220,
					sides = 2,
					groups = { g("Walker", 10) }
				}
			}
		},
		{
			slot = 3,
			uses = 2,
			extra = { gear = "ToxicFlask", uses = 2 },
			card = "Poison them with Q, then burst with R",
			say = "Poison them first, then burst!",
			spawn = {
				{
					shape = "ring",
					distance = 300,
					groups = { g("Walker", 20) },
					speed = 0.6
				}
			}
		}
	},
	Sentinel = {
		{
			slot = 1,
			card = "Build a bunker and hop in",
			say = "Get in the bunker, quick!",
			spawn = {
				{
					shape = "cluster",
					distance = 420,
					groups = { g("Brute", 2), g("Walker", 10) }
				}
			}
		},
		{
			slot = 2,
			wait = "placed",
			card = "Leave the bunker, then drop a flame turret",
			say = "Step out and set up the flamer!",
			spawn = {
				{
					shape = "fan",
					gear = "FlameTurret",
					distance = 300,
					far = 420,
					groups = { g("Walker", 14) }
				}
			}
		},
		{
			slot = 3,
			uses = 2,
			card = "Drones fly with you and shoot",
			say = "Send out the drones!",
			spawn = {
				{
					shape = "sides",
					sides = 4,
					distance = 340,
					groups = { g("Walker", 6) }
				}
			}
		}
	},
	Titan = {
		{
			slot = 1,
			card = "Jump into the crowd and crush them",
			say = "Jump right on them!",
			spawn = {
				{
					shape = "cluster",
					distance = 380,
					groups = { g("Walker", 14) },
					speed = 0.6
				}
			}
		},
		{
			slot = 2,
			card = "Rockets find their own targets",
			say = "Fire the rockets!",
			spawn = {
				{
					shape = "fan",
					distance = 300,
					far = 450,
					groups = { g("Walker", 8), g("Runner", 4) }
				}
			}
		},
		{
			slot = 3,
			uses = 1,
			wait = "used",
			waitDelay = 0.6,
			card = "Call your mech and melt them all",
			say = "Call the mech!",
			spawn = {
				{
					shape = "sides",
					sides = 4,
					distance = 320,
					groups = { g("Walker", 9) }
				},
				{
					shape = "cluster",
					distance = 360,
					groups = { g("Brute", 2) }
				}
			}
		}
	},
	Necromancer = {
		{
			slot = 1,
			pre = {
				{
					shape = "cluster",
					distance = 220,
					groups = { g("Walker", 6) },
					speed = 0.5
				}
			},
			preCard = "Shoot them first",
			preSay = "Take them down first!",
			wait = "used",
			card = "Raise them with Q",
			say = "Now raise them!",
			spawn = {
				{
					shape = "cluster",
					distance = 400,
					groups = { g("Walker", 10) }
				}
			}
		},
		{
			slot = 2,
			wait = "placed",
			card = "Zombies attack your abomination first",
			say = "Bring out the big one!",
			spawn = {
				{
					shape = "cluster",
					distance = 360,
					groups = { g("Walker", 14), g("Brute", 1) }
				}
			}
		},
		{
			slot = 3,
			uses = 2,
			card = "Blast them with R. Those left fight for you!",
			say = "Blast them! The ones left will fight for us!",
			spawn = {
				{
					shape = "cluster",
					distance = 450,
					groups = { g("Walker", 18) },
					speed = 0.6,
					survive = 1.1
				},
				{
					shape = "cluster",
					distance = 560,
					groups = { g("Brute", 3) },
					speed = 0.6,
					survive = 2.5
				}
			}
		}
	},
	Ninja = {
		{
			slot = 1,
			card = "Stars fly out all around you",
			say = "They're all around! Let the stars fly!",
			spawn = {
				{
					shape = "ring",
					distance = 200,
					groups = { g("Walker", 12) },
					speed = 0.6
				}
			}
		},
		{
			slot = 2,
			card = "Swap with a log, they chase the log",
			say = "Swap out when they get close!",
			spawn = {
				{
					shape = "cluster",
					distance = 400,
					groups = { g("Brute", 2), g("Runner", 6) }
				}
			}
		},
		{
			slot = 3,
			uses = 2,
			card = "Slice through up to 10 of them",
			say = "Cut them all down!",
			spawn = {
				{
					shape = "cluster",
					distance = 250,
					groups = { g("Walker", 10) },
					speed = 0.6
				}
			}
		}
	},
	Tidecaller = {
		{
			slot = 1,
			card = "A big wave washes them away",
			say = "Here they come! Wash them away!",
			spawn = {
				{
					shape = "fan",
					distance = 220,
					far = 400,
					groups = { g("Walker", 10), g("Brute", 2) },
					speed = 0.6
				}
			}
		},
		{
			slot = 2,
			wait = "placed",
			card = "Kraken arms slam zombies on every side",
			say = "Call an arm and let it slam!",
			spawn = {
				{
					shape = "around",
					distance = 230,
					sides = 3,
					groups = { g("Walker", 5), g("Runner", 1) }
				}
			}
		},
		{
			slot = 3,
			uses = 2,
			card = "Pull the whole crowd into a whirlpool",
			say = "Big crowd? Suck them all in!",
			spawn = {
				{
					shape = "cluster",
					distance = 360,
					groups = { g("Walker", 16), g("Brute", 1) },
					speed = 0.5
				}
			}
		}
	},
	Brawler = {
		{
			slot = 1,
			uses = 3,
			card = "Press Q again and again: jab, hook, tiger!",
			say = "Get in close and throw a combo!",
			spawn = {
				{
					shape = "fan",
					distance = 200,
					far = 340,
					groups = { g("Walker", 8) },
					speed = 0.6
				}
			}
		},
		{
			slot = 2,
			wait = "used",
			card = "Spin kick knocks them away and shields you",
			say = "They've got you surrounded? Kick!",
			spawn = {
				{
					shape = "around",
					distance = 180,
					sides = 4,
					groups = { g("Walker", 3) }
				},
				{
					shape = "around",
					distance = 180,
					sides = 2,
					groups = { g("Runner", 1) }
				}
			}
		},
		{
			slot = 3,
			uses = 2,
			card = "Blast a ball of ki through the crowd",
			say = "Big crowd? Blast them!",
			spawn = {
				{
					shape = "cluster",
					distance = 420,
					groups = { g("Walker", 16), g("Brute", 1) },
					speed = 0.6
				}
			}
		}
	},
	Mechanist = {
		{
			slot = 1,
			uses = 3,
			wait = "used",
			card = "Spark bots circle you and zap zombies",
			say = "Call some bots and let them come to you!",
			spawn = {
				{
					shape = "ring",
					distance = 240,
					groups = { g("Walker", 12), g("Runner", 2) },
					speed = 0.6
				}
			}
		},
		{
			slot = 2,
			wait = "placed",
			card = "The laser burns one zombie, hotter and hotter",
			say = "Set a turret and watch the big ones melt!",
			spawn = {
				{
					shape = "around",
					distance = 240,
					sides = 3,
					groups = { g("Walker", 4), g("Brute", 1) }
				}
			}
		},
		{
			slot = 3,
			uses = 1,
			card = "Call the Sky Mech to rain bolts and missiles",
			say = "Big crowd? Call in the Sky Mech!",
			spawn = {
				{
					shape = "cluster",
					distance = 380,
					groups = { g("Walker", 16), g("Brute", 2) },
					speed = 0.5
				}
			}
		}
	},
	Frostbreaker = {
		{
			slot = 1,
			uses = 3,
			card = "Launch an orb that sprays ice shards",
			say = "Here they come! Smash them with ice!",
			spawn = {
				{
					shape = "fan",
					distance = 200,
					far = 320,
					groups = { g("Walker", 5), g("Runner", 1) },
					speed = 0.6
				},
				{
					shape = "fan",
					distance = 380,
					far = 500,
					groups = { g("Walker", 5), g("Runner", 1) },
					speed = 0.6
				}
			}
		},
		{
			slot = 2,
			card = "A frost wyrm breathes ice across your row",
			say = "They're lined up! Call the wyrm!",
			spawn = {
				{
					shape = "line",
					distance = 170,
					gap = 29,
					groups = { g("Walker", 7), g("Runner", 1) },
					speed = 0.6
				},
				{
					shape = "line",
					distance = -373,
					gap = 29,
					groups = { g("Walker", 7), g("Runner", 1) },
					speed = 0.6
				}
			}
		},
		{
			slot = 3,
			uses = 2,
			card = "Drop a giant ice crystal on the crowd",
			say = "Big crowd? Drop the glacier!",
			spawn = {
				{
					shape = "cluster",
					distance = 400,
					groups = { g("Walker", 16), g("Brute", 1) },
					speed = 0.5
				}
			}
		}
	}
}

ClassTrial.ultLinger = 6

ClassTrial.ultBeats = {
	Survivor = {
		say = "Call in the sentry!",
		spawn = {
			{
				shape = "ring",
				distance = 260,
				groups = { g("Walker", 12), g("Runner", 2) },
				speed = 0.6
			}
		}
	},
	Marksman = {
		say = "Call down the satellite!",
		spawn = {
			{
				shape = "sides",
				sides = 3,
				distance = 360,
				groups = { g("Walker", 6) },
				speed = 0.6
			}
		}
	},
	Engineer = {
		say = "Brew a storm over them!",
		spawn = {
			{
				shape = "ring",
				distance = 250,
				groups = { g("Walker", 12) },
				speed = 0.6
			}
		}
	},
	Medic = {
		lowHp = 0.3,
		npcDown = true,
		say = "I'm down! Use your Miracle!",
		spawn = {
			{
				shape = "ring",
				distance = 300,
				groups = { g("Walker", 8) },
				speed = 0.6
			}
		}
	},
	Demolitionist = {
		say = "Bomb everything!",
		spawn = {
			{
				shape = "ring",
				distance = 300,
				groups = { g("Walker", 16) },
				speed = 0.6
			}
		}
	},
	Cryo = {
		say = "They're all over you. Whiteout!",
		spawn = {
			{
				shape = "ring",
				distance = 220,
				groups = { g("Walker", 14), g("Runner", 2) },
				speed = 0.6
			}
		}
	},
	Chemist = {
		say = "Poison every last one of them!",
		spawn = {
			{
				shape = "sides",
				sides = 4,
				distance = 520,
				groups = { g("Walker", 6) },
				speed = 0.7
			},
			{
				shape = "cluster",
				distance = 520,
				groups = { g("Brute", 1) },
				speed = 0.7
			}
		}
	},
	Brawler = {
		say = "Jump and stomp them!",
		spawn = {
			{
				shape = "ring",
				distance = 240,
				groups = { g("Walker", 12), g("Runner", 2) },
				speed = 0.6
			}
		}
	},
	Sentinel = {
		say = "Raise the wall!",
		spawn = {
			{
				shape = "ring",
				distance = 250,
				groups = { g("Walker", 14), g("Brute", 2) },
				speed = 0.6
			}
		}
	},
	Titan = {
		say = "Call the squad!",
		spawn = {
			{
				shape = "sides",
				sides = 4,
				groups = { g("Walker", 6) },
				speed = 0.7
			},
			{
				shape = "cluster",
				distance = 400,
				groups = { g("Brute", 2) },
				speed = 0.7
			}
		}
	},
	Necromancer = {
		say = "Reap them all!",
		spawn = {
			{
				shape = "ring",
				distance = 400,
				groups = { g("Walker", 18) },
				speed = 0.6
			}
		}
	},
	Ninja = {
		say = "Stop time and cut them all!",
		spawn = {
			{
				shape = "sides",
				sides = 4,
				distance = 520,
				groups = { g("Walker", 6) },
				speed = 0.7
			}
		}
	},
	Tidecaller = {
		say = "Wake the deep!",
		spawn = {
			{
				shape = "sides",
				sides = 4,
				distance = 520,
				groups = { g("Walker", 6) },
				speed = 0.7
			},
			{
				shape = "cluster",
				distance = 520,
				groups = { g("Brute", 1) },
				speed = 0.7
			}
		}
	},
	Mechanist = {
		say = "Make it rain bots!",
		spawn = {
			{
				shape = "sides",
				sides = 4,
				distance = 520,
				groups = { g("Walker", 6) },
				speed = 0.7
			}
		}
	},
	Frostbreaker = {
		say = "Freeze them all!",
		spawn = {
			{
				shape = "sides",
				sides = 4,
				distance = 520,
				groups = { g("Walker", 6) },
				speed = 0.7
			}
		}
	}
}

function ClassTrial.beatsFor(p: string, flag: boolean?)
	local beat = ClassTrial.beats[p]
	local ultBeat = ClassTrial.ultBeats[p]

	if not (beat and flag and ultBeat) then
		return beat
	end

	local clone = table.clone(beat)
	local clone2 = table.clone(ultBeat)
	clone2.slot = 4
	clone2.ult = true
	table.insert(clone, clone2)
	return clone
end

return ClassTrial