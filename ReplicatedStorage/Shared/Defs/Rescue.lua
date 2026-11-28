local Rescue = {}
Rescue.finalWave = 4
Rescue.damageTaken = 0.5
Rescue.startDelay = 1.5
Rescue.fill = { delay = 1.5, time = 0.5 }
Rescue.finalGift = 1000
Rescue.giftDelay = 1.5
Rescue.clearDelay = { 3, 1, 1.5 }

function Rescue.clearDelayOf(p: number, p2: number)
	return Rescue.clearDelay[p] or p2
end

Rescue.down = {
	time = 1.5,
	runTime = 0.4,
	grace = 2,
	pushRadius = 220,
	pushTo = 300,
	stun = 1
}

Rescue.npc = {
	start = 80,
	follow = 85,
	speed = 230,
	trailStep = 24,
	trailMax = 80,
	interval = 0.8,
	damage = 3,
	range = 300,
	muzzle = 32,
	muzzleHeight = -23,
	lookBack = 1.2,
	sendEvery = 1 / 15
}

Rescue.lines = {
	Start = { text = "Hey, survivor! Over here, they're coming!" },
	W1 = { text = "Here they come! Shoot them!" },
	FirstKill = { text = "Nice shot!" },
	W1Clear = { text = "Kills drop diamonds. Catch! Grab a Shotgun!" },
	W2 = {
		text = "Press V for a Shotgun, it's perfect up close!",
		pad = "Grab a Shotgun, it's perfect up close!",
		touch = "Grab a Shotgun, it's perfect up close!"
	},
	W2Melt = { text = "BOOM! That's the stuff!" },
	W2Clear = { text = "Catch! Build a turret with these!" },
	W3 = { text = "Drop a turret, it shoots on its own!" },
	W3Placed = { text = "Now hold the other side!" },
	W3Climb = { text = "They're climbing up! Hold the roof!" },
	W3Close = { text = "Dash through them!" },
	W3Clear = { text = "Here, patch yourself up. One more wave, the big one!" },
	FinalGift = { text = "Take these! The big ones are coming!" },
	Final = { text = "Here it comes! Take down the big one!" },
	FinalDown = { text = "WE DID IT!" },
	Win = { text = "We made it! Come on, our camp is close!" },
	Down = { text = "Get up! You got this!" }
}

return Rescue