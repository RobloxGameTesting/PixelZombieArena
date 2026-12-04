local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterParts = require(ReplicatedStorage.Shared.Defs.CharacterParts)
local Sounds = require(script.Parent.Parent.Sounds)

local v = { "leftArm", "rightArm", "leftLeg", "rightLeg", "head", "bob" }
local v2 = { leftLeg = true, rightLeg = true }

local color = Color3.fromRGB(255, 214, 70)
local color2 = Color3.fromRGB(140, 205, 255)
local color3 = Color3.fromRGB(255, 92, 150)
local color4 = Color3.fromRGB(255, 160, 200)
local color5 = Color3.fromRGB(255, 160, 64)
local color6 = Color3.fromRGB(255, 226, 96)
local v3 = {
	Color3.fromRGB(255, 92, 150),
	Color3.fromRGB(255, 214, 70),
	Color3.fromRGB(90, 210, 255),
	Color3.fromRGB(140, 235, 100),
	Color3.fromRGB(255, 150, 60),
	Color3.fromRGB(190, 130, 255)
}

local color7 = Color3.fromRGB(120, 196, 255)
local color8 = Color3.fromRGB(110, 180, 245)
local v4 = { z = 30, life = 2.5 }
local color9 = Color3.fromRGB(255, 64, 56)
local color10 = Color3.fromRGB(238, 238, 242)
local color11 = Color3.fromRGB(150, 140, 120)
local color12 = Color3.fromRGB(130, 235, 190)

local random = Random.new()
local function rand(p: number, p2: number) -- 35 equivalent calls inferred from this helper
	return random:NextNumber(p, p2)
end

local function ease(value: number) -- 8 equivalent calls inferred from this helper
	local v5 = math.clamp(value, 0, 1)
	return v5 * v5 * (3 - v5 * 2)
end

local v5 = {
	Hi = {
		duration = 2.2,
		expression = { mouth = "mouth_grin", pixel = "happy" },
		pose = function(p: number, p2)
			p2.rightArm = math.sin(p * 14) * 17 + -95
			p2.leftArm = 6
			p2.head = math.sin(p * 7.5) * 2 + -4
			p2.bob = -6 - math.abs((math.sin(p * 7.5))) * 4
			return not (p < 0.3) and 0 or math.sin(3.141592653589793 * p / 0.3) * 8, 0, 0
		end,
		pixel = function(p: number, p2)
			p2.near = math.sin(p * 18) * 30 + -14
			p2.far = 115
			p2.over = true
			local v5 = not (p < 0.3) and 0 or math.sin(3.141592653589793 * p / 0.3)
			p2.lean = v5 > 0.2 and 1 or 0
			p2.body = math.sin(p * 9) > 0.6 and -1 or 0
			return v5 * 10, 0
		end,
		events = {
			{
				0.05,
				function(object, p: number, p2: number, p3: number, p4: number)
					object:word({
						text = "Hi!",
						x = p + p3 * 34,
						y = p2 - 56,
						size = 21,
						color = color2,
						vy = -10,
						drag = 1,
						rotation = p3 * -8,
						life = 1.5
					})

					Sounds.play("UIOpen", p4, 1.3)
				end
			}
		}
	},
	Haha = {
		duration = 2.6,
		expression = { closed = true, mouth = "mouth_grin", pixel = "happy" },
		pose = function(p: number, p2)
			local v5 = math.sin(p * 22)
			p2.leftArm = v5 * 6 + -138
			p2.rightArm = v5 * 6 + -16
			p2.head = v5 * 3 + -6
			p2.bob = -4 - math.abs(v5) * 7
			return 0, math.sin(p * 11) * 2 + -5, 0
		end,
		pixel = function(p: number, p2)
			local v5 = math.sin(p * 22)
			p2.near = v5 * 8 + -40
			p2.far = v5 * 8 + 40
			p2.over = true
			p2.body = v5 > 0 and 1 or 0
			p2.lean = math.sin(p * 7) > 0 and -1 or 0
			return math.max(0, (math.sin(p * 11))) * 3, 0
		end,
		repeats = {
			{
				0.34,
				0.08,
				function(object, p: number, p2: number, p3: number, p4: number, p5: number)
					if p5 % 2 ~= 0 then
						p3 = -p3
					end

					object:word({
						text = "HA",
						x = p + p3 * rand(26, 32), -- inferred equivalent call
						y = p2 - 55 - 4 + rand(-4, 4), -- inferred equivalent call
						size = rand(15, 19), -- inferred equivalent call
						color = color,
						vx = p3 * 18,
						vy = -42,
						drag = 1.2,
						rotation = p3 * rand(8, 16), -- inferred equivalent call
						life = 0.8
					})

					if p5 == 0 then
						Sounds.play("ComboTier", p4 * 0.6, 1.5)
					end
				end,
				2.1
			}
		}
	},
	Love = {
		duration = 2.8,
		expression = { closed = true, mouth = "mouth_gentle", pixel = "love" },
		pose = function(p: number, p2)
			local v5 = math.sin(p * 4)
			p2.leftArm = math.sin(p * 8) * 3 + 30
			p2.rightArm = 30
			p2.head = v5 * 5 + 6
			p2.bob = -5 - math.abs(v5) * 4
			return 0, v5 * 4, 0
		end,
		pixel = function(p: number, p2)
			local v5 = math.sin(p * 4)
			p2.near = 128
			p2.far = math.sin(p * 8) * 6 + 142
			p2.lean = math.round(v5 * 1.4)
			p2.body = math.abs(v5) < 0.3 and 1 or 0
			return math.abs((math.sin(p * 4))) * 3, 0
		end,
		events = {
			{
				0.05,
				function(object, p: number, p2: number, p3: number, p4: number)
					object:glyph({
						icon = "emoteLove",
						x = p + p3 * 22,
						y = p2 - 66,
						size = 24,
						color = color3,
						vy = -14,
						drag = 1,
						rise = 6,
						life = 1.3
					})

					Sounds.play("Buff", p4 * 0.7, 1.35)
				end
			}
		},
		repeats = {
			{
				0.17,
				0.25,
				function(object, p: number, p2: number, _: number, _: number, p3: number)
					local v5 = p3 % 2 == 0 and 1 or -1
					local v6 = {
						icon = "emoteLove",
						x = p + v5 * rand(6, 20), -- inferred equivalent call
						y = p2 - 55 + rand(-6, 10), -- inferred equivalent call
						size = rand(9, 14), -- inferred equivalent call
						color = 0,
						vx = 0,
						vy = 0,
						drag = 1,
						sway = 5,
						rotation = 0,
						life = 0
					}
					local color13

					if p3 % 3 == 0 then
						color13 = color4
					else
						color13 = color3
					end

					v6.color = color13
					v6.vx = v5 * rand(6, 18) -- inferred equivalent call
					v6.vy = -rand(40, 58) -- inferred equivalent call
					v6.rotation = v5 * rand(4, 14) -- inferred equivalent call
					v6.life = rand(1, 1.2) -- inferred equivalent call
					object:glyph(v6)
				end,
				2.3
			}
		}
	},
	Yay = {
		duration = 2.3,
		expression = { closed = true, mouth = "mouth_grin", pixel = "happy" },
		pose = function(p: number, p2)
			local v5 = 0
			p2.head = -6

			if p < 0.14 then
				local v6 = p / 0.14
				local leftArm = v6 * 24
				local rightArm = v6 * 10
				p2.leftArm = leftArm
				p2.rightArm = rightArm
				p2.bob = v6 * 18
			elseif p < 0.6 then
				local v6 = (p - 0.14) / 0.45999999999999996
				local v7 = ease(v6 * 3) -- inferred equivalent call
				local v8 = math.sin(3.141592653589793 * v6)
				v5 = v8 * 26
				p2.leftArm = v7 * 94 + 24
				p2.rightArm = v7 * -128 + 10
				local leftLeg = v8 * -14
				local rightLeg = v8 * 12
				p2.leftLeg = leftLeg
				p2.rightLeg = rightLeg
				p2.bob = -6
			else
				local v6 = p - 0.6
				local v7 = not (v6 < 0.12) and 0 or math.sin(3.141592653589793 * v6 / 0.12)
				local v8 = math.sin(v6 * 12)
				p2.leftArm = v8 * 10 + 112
				p2.rightArm = v8 * 10 + -112
				p2.bob = v7 * 16

				if v6 > 0.12 then
					v5 = math.abs((math.sin((v6 - 0.12) * 8))) * 4
				end
			end

			return v5, 0, 0
		end,
		pixel = function(p: number, p2)
			p2.over = true

			if p < 0.14 then
				p2.body = 2
				p2.near = 100
				p2.far = 115
				return 0, 0
			elseif p < 0.6 then
				local v5 = (p - 0.14) / 0.45999999999999996
				local v6 = ease(v5 * 3) -- inferred equivalent call
				p2.near = v6 * -120 + 100
				p2.far = v6 * 85 + 115
				p2.body = v5 < 0.15 and 1 or 0
				return math.sin(3.141592653589793 * v5) * 30, 0
			else
				local v5 = p - 0.6
				local v6 = not (v5 < 0.12) and 0 or math.sin(3.141592653589793 * v5 / 0.12)
				local v7 = math.sin(v5 * 14)
				p2.near = v7 * 25 + -5
				p2.far = 185 - v7 * 25
				p2.body = v6 > 0.3 and 2 or 0
				return not (v5 > 0.12) and 0 or math.abs((math.sin((v5 - 0.12) * 8))) * 5, 0
			end
		end,
		events = {
			{
				0.17,
				function(object, p: number, p2: number, p3: number, p4: number)
					for _ = 1, object.confetti and object:confetti(p, p2 - 58) and 0 or 22 do
						local v5 = rand(3, 5) -- inferred equivalent call
						object:particle({
							x = p + rand(-8, 8), -- inferred equivalent call
							y = p2 + rand(-3, 3), -- inferred equivalent call
							z = rand(50, 66), -- inferred equivalent call
							vx = rand(-120, 120), -- inferred equivalent call
							vy = rand(-30, 30), -- inferred equivalent call
							vz = rand(150, 270), -- inferred equivalent call
							gravity = 520,
							drag = 1.4,
							bounce = 0.2,
							spin = rand(-500, 500), -- inferred equivalent call
							rotation = rand(0, 180), -- inferred equivalent call
							w = v5,
							h = v5 * 1.6,
							color = v3[random:NextInteger(1, #v3)],
							life = rand(1.1, 1.5) -- inferred equivalent call
						})
					end

					for i = 1, 3 do
						local v5 = math.rad((i - 2) * 50 + -90)
						object:glyph({
							icon = "fxStar",
							x = p + math.cos(v5) * 18,
							y = p2 - 64 + math.sin(v5) * 14,
							size = rand(11, 15), -- inferred equivalent call
							color = color6,
							vx = math.cos(v5) * 60,
							vy = math.sin(v5) * 60,
							drag = 3,
							spin = rand(-160, 160), -- inferred equivalent call
							life = 0.8,
							delay = (i - 1) * 0.05
						})
					end

					object:word({
						text = "YAY!",
						x = p + p3 * 42,
						y = p2 - 68,
						size = 22,
						color = color5,
						vy = -18,
						drag = 1,
						rotation = p3 * -10,
						life = 1.4,
						delay = 0.06
					})

					Sounds.play("SmallExplosion", p4 * 0.4, 2.2)
					Sounds.play("ComboTier", p4 * 0.6, 1.2)
				end
			},
			{
				0.6,
				function(object, p: number, p2: number)
					object:dust(p, p2 + 2, 26, color11)
				end
			}
		}
	},
	Cry = {
		duration = 2.8,
		expression = { eyes = "hurt", brows = "hurt", mouth = "mouth_hurt", pixel = "sad" },
		pose = function(p: number, p2): (number, number, number)
			local v5 = math.sin(p * 20)
			local v6 = math.sin(p * 9)
			p2.leftArm = v6 * 7 + -132
			p2.rightArm = -118 - v6 * 7
			p2.head = v5 * 2 + 9
			p2.bob = v5 * 3 + 6
			return 0, 3, 0
		end,
		pixel = function(p: number, p2): (number, number)
			local v5 = math.sin(p * 9)
			p2.near = v5 * 12 + -70
			p2.far = -62 - v5 * 12
			p2.over = true
			p2.lean = 1
			p2.body = math.sin(p * 20) > 0.2 and 1 or 0
			return 0, 0
		end,
		events = {
			{
				0.05,
				function(_, _: number, _: number, _: number, p: number)
					Sounds.play("Denied", p * 0.6, 0.8)
				end
			},
			{
				0.9,
				function(object, p: number, p2: number)
					object:splat(p, p2 + 3, 22, color8, v4)
				end
			}
		},
		repeats = {
			{
				0.05,
				0.15,
				function(object, p: number, p2: number, p3: number, _: number, p4: number)
					local v5 = p4 % 2 == 0
					local v6 = {
						icon = "fxTear",
						x = p + (v5 and 14 or 2) * p3 + rand(-1.5, 1.5), -- inferred equivalent call
						y = p2 - (v5 and 52 or 55) + 2,
						size = rand(6, 7.5), -- inferred equivalent call
						color = color7,
						vx = 0,
						vy = 0,
						rise = -260,
						faceVelocity = true,
						pop = false,
						life = 0.62
					}

					if not v5 then
						p3 = -p3
					end

					v6.vx = p3 * rand(4, 10) -- inferred equivalent call
					v6.vy = rand(8, 18) -- inferred equivalent call
					object:glyph(v6)
				end,
				2.45
			}
		}
	},
	Angry = {
		duration = 2.4,
		expression = { brows = "cocky", mouth = "mouth_hurt", pixel = "angry" },
		pose = function(p: number, p2): (number, number, number)
			local v5 = p / 0.34
			local v6 = v5 % 1
			local v7 = not (v6 < 0.55) and 0 or math.sin(3.141592653589793 * v6 / 0.55)
			local v8 = math.floor(v5) % 2 == 0
			p2.leftLeg = not v8 and 0 or v7 * -22
			p2.rightLeg = v8 and 0 or v7 * -18
			local v9 = math.sin(p * 28)
			p2.leftArm = v9 * 5 + 20
			p2.rightArm = v9 * 5 + -18
			p2.head = v9 * 2 + 7
			p2.bob = 4 - v7 * 6
			return 0, 5, 0
		end,
		pixel = function(p: number, p2)
			local v5 = p / 0.34 % 1
			local v6 = not (v5 < 0.55) and 0 or math.sin(3.141592653589793 * v5 / 0.55)
			local v7 = math.sin(p * 28)
			p2.near = v7 * 8 + 50
			p2.far = 130 - v7 * 8
			p2.lean = 1
			p2.body = v6 < 0.15 and 1 or 0
			return v6 * 6, 0
		end,
		repeats = {
			{
				0.34,
				0.18700000000000003,
				function(object, p: number, p2: number, p3: number, p4: number, p5: number)
					local v5

					if p5 % 2 == 0 then
						v5 = p3 * -4
					else
						v5 = p3 * 4
					end

					object:dust(p + v5, p2 + 2, 16, color11)
					Sounds.play("Impact", p4 * 0.45, 0.85)
				end,
				2.2
			},
			{
				0.75,
				0.05,
				function(object, p: number, p2: number, p3: number)
					object:glyph({
						icon = "fxAnger",
						x = p + p3 * 17,
						y = p2 - 70,
						size = 17,
						color = color9,
						rotation = rand(-12, 12), -- inferred equivalent call
						life = 0.6
					})
				end,
				2
			},
			{
				0.2,
				0.2,
				function(object, p: number, p2: number, _: number, _: number, p3: number)
					local v5 = p3 % 2 == 0 and 1 or -1

					if object.steam and object:steam(p + v5 * rand(6, 12), p2 - 76 + 6) then -- inferred equivalent call
						return
					end

					local v6 = rand(5, 8) -- inferred equivalent call
					object:particle({
						x = p + v5 * rand(6, 12), -- inferred equivalent call
						y = p2 - 76 + 6,
						vx = v5 * rand(8, 18), -- inferred equivalent call
						vy = -rand(40, 60), -- inferred equivalent call
						drag = 1.5,
						w = v6,
						h = v6,
						round = true,
						color = color10,
						life = 0.45
					})
				end,
				2.1
			}
		}
	},
	ThumbsUp = {
		duration = 2.2,
		expression = { mouth = "mouth_grin", pixel = "happy" },
		pose = function(p: number, p2)
			p2.rightArm = ease(p / 0.25) * -92 -- inferred equivalent call
			p2.leftArm = 8
			p2.head = -4
			p2.bob = -5 - math.abs((math.sin(p * 6))) * 3
			return not (p < 0.3) and 0 or math.sin(3.141592653589793 * p / 0.3) * 8, 0, 0
		end,
		pixel = function(p: number, p2)
			local v5 = ease(p / 0.22) -- inferred equivalent call
			local v6 = not (p > 0.35 and p < 0.6) and 0 or math.sin(3.141592653589793 * (p - 0.35) / 0.25)
			p2.near = 90 - v5 * 92 - v6 * 10
			p2.far = v5 * 25 + 90
			p2.over = true
			local v7 = not (p < 0.3) and 0 or math.sin(3.141592653589793 * p / 0.3)
			p2.lean = (v7 > 0.2 or v6 > 0.4) and 1 or 0
			p2.body = v6 > 0.5 and -1 or 0
			return v7 * 8, 0
		end,
		events = {
			{
				0.35,
				function(object, p: number, p2: number, p3: number, p4: number)
					object:glyph({
						icon = "thumbUp",
						x = p + p3 * 32,
						y = p2 - 44,
						size = 26,
						color = Color3.new(1, 1, 1),
						vy = -12,
						drag = 1.2,
						rise = 3,
						life = 1.5
					})

					for i = 1, 3 do
						local v5 = math.rad((i - 2) * 48 + -90)
						object:glyph({
							icon = "fxStar",
							x = p + p3 * 32 + math.cos(v5) * 16,
							y = p2 - 52 + math.sin(v5) * 14,
							size = rand(9, 12), -- inferred equivalent call
							color = color6,
							vx = math.cos(v5) * 34,
							vy = math.sin(v5) * 34,
							drag = 3,
							spin = rand(-120, 120), -- inferred equivalent call
							life = 0.8,
							delay = (i - 1) * 0.07 + 0.08
						})
					end

					Sounds.play("UIOpen", p4, 1.15)
				end
			}
		}
	},
	Huh = {
		duration = 2.2,
		expression = { brows = "sassy", mouth = "mouth_calm", pixel = "surprised" },
		pose = function(p: number, p2)
			local v5 = ease(p / 0.25) -- inferred equivalent call
			p2.leftArm = v5 * 40
			p2.rightArm = v5 * -40
			p2.head = v5 * -12 + math.sin(p * 3) * 2
			p2.bob = v5 * -22
			return 0, v5 * -3, 0
		end,
		pixel = function(p: number, p2): (number, number)
			local v5 = ease(p / 0.25) -- inferred equivalent call
			local v6 = math.sin(p * 3) * 5
			p2.near = 90 - v5 * 78 + v6
			p2.far = v5 * 78 + 90 - v6
			p2.body = v5 > 0.5 and p < 0.9 and -1 or 0
			p2.lean = -math.round(v5)
			return 0, 0
		end,
		events = {
			{
				0.1,
				function(object, p: number, p2: number, p3: number, p4: number)
					object:glyph({
						icon = "emoteHuh",
						x = p + p3 * 26,
						y = p2 - 62,
						size = 22,
						color = color12,
						vy = -8,
						drag = 1,
						spin = p3 * -20,
						rotation = p3 * 10,
						life = 1.6
					})

					Sounds.play("Ping", p4 * 0.6, 0.75)
				end
			},
			{
				0.42,
				function(object, p: number, p2: number, p3: number)
					object:glyph({
						icon = "emoteHuh",
						x = p + p3 * 40,
						y = p2 - 46,
						size = 13,
						color = color12,
						vy = -10,
						drag = 1,
						rotation = p3 * 18,
						life = 1.2
					})
				end
			},
			{
				0.7,
				function(object, p: number, p2: number, p3: number)
					object:glyph({
						icon = "emoteHuh",
						x = p + p3 * 42,
						y = p2 - 74,
						size = 11,
						color = color12,
						vy = -8,
						drag = 1,
						rotation = p3 * -14,
						life = 1
					})
				end
			}
		}
	}
}

local v6 = {}
local function expressionFor(expression, value: string?)
	if not expression then
		return nil
	end

	local v7 = CharacterParts.items[value or ""]

	if not v7 or v7.category ~= "face" then
		v7 = CharacterParts.items.face_basic
	end

	local v8 = v6[expression]

	if not v8 then
		v8 = {}
		v6[expression] = v8
	end

	local v9 = v8[v7]

	if v9 then
		return v9
	end

	v9 = {}

	if expression.closed and v7.blink then
		local eyeL = v7.blink.eyeL
		local eyeR = v7.blink.eyeR
		v9.eyeL = eyeL
		v9.eyeR = eyeR
	elseif expression.eyes then
		local formatted = `eye_{expression.eyes}_L`
		local formatted2 = `eye_{expression.eyes}_R`
		v9.eyeL = formatted
		v9.eyeR = formatted2
	end

	if expression.brows then
		local formatted = `brow_{expression.brows}_L`
		local formatted2 = `brow_{expression.brows}_R`
		v9.browL = formatted
		v9.browR = formatted2
	end

	v9.mouth = expression.mouth
	v8[v7] = v9

	return v9
end

local EmoteMoves = {
	start = function(id: string, p: string?)
		local move = v5[id]

		if move then
			return {
				id = id,
				move = move,
				age = 0,
				fired = -1e-6,
				raw = {},
				out = {},
				expression = expressionFor(move.expression, p),
				pixelExpression = move.expression and move.expression.pixel
			}
		end

		return nil
	end,
	advance = function(p, p2: number)
		p.age += p2
	end,
	finished = function(p): boolean
		local duration = p.move.duration
		return duration ~= nil and duration <= p.age
	end,
	pose = function(data, p, flag: boolean)
		local move = data.move
		local raw = data.raw
		table.clear(raw)
		local age = data.age
		local pose, v7, v8 = move.pose(age, raw)
		local v9 = math.min(1, age / 0.12)

		if move.duration then
			v9 = math.min(v9, (move.duration - age) / 0.22)
		end

		local v10 = ease(v9) -- inferred equivalent call
		local out = data.out

		for _, v11 in v do
			local v12 = p[v11] or 0
			local v13 = raw[v11]

			if v13 ~= nil and not (flag and v2[v11]) then
				v12 += (v13 - v12) * v10
			end

			out[v11] = v12
		end

		if flag then
			return out, 0, 0, 0
		end

		return out, (pose or 0) * v10, (v7 or 0) * v10, (v8 or 0) * v10
	end,
	pixelPose = function(state, idle: number, flag: boolean)
		local move = state.move
		local pixelOut = state.pixelOut or { emote = {} }
		state.pixelOut = pixelOut
		pixelOut.idle = idle
		local emote = pixelOut.emote
		table.clear(emote)

		if not move.pixel then
			return pixelOut, 0, 0
		end

		local pixelRaw = state.pixelRaw or {}
		state.pixelRaw = pixelRaw
		table.clear(pixelRaw)
		local age = state.age
		local pixel, v7 = move.pixel(age, pixelRaw)
		local v8 = math.min(1, age / 0.12)

		if move.duration then
			v8 = math.min(v8, (move.duration - age) / 0.22)
		end

		local v9 = ease(v8) -- inferred equivalent call

		for _, v10 in { "near", "far" } do
			if pixelRaw[v10] then
				emote[v10] = 90 + (pixelRaw[v10] - 90) * v9
			end
		end

		emote.over = pixelRaw.over == true and v9 > 0.5

		if flag then
			return pixelOut, 0, 0
		end

		emote.body = math.round((pixelRaw.body or 0) * v9)
		emote.lean = math.round((pixelRaw.lean or 0) * v9)
		return pixelOut, (pixel or 0) * v9, (v7 or 0) * v9
	end
}

local function beatRange(fired: number, age: number, p: number, p2: number) -- 1 equivalent call inferred from this helper
	return math.floor((fired - p2) / p) + 1, (math.floor((age - p2) / p))
end

function EmoteMoves:emit(p, p2: number, p3: number, p4: number, flag: boolean)
	local fired = self.fired
	local age = self.age

	if age <= fired then
		return
	end

	self.fired = age
	local move = self.move
	local v7 = flag and 0.9 or 0.5

	if move.events then
		for _, event in move.events do
			local v8 = event[1]

			if fired < v8 and v8 <= age then
				event[2](p, p2, p3, p4, v7)
			end
		end
	end

	if move.repeats then
		for _, v8 in move.repeats do
			local v9 = v8[1]
			local v10 = v8[2]
			local v11 = v8[3]
			local v12 = v8[4]
			local v13, v14 = beatRange(fired, age, v9, v10) -- inferred equivalent call

			for i = math.max(v13, 0), v14 do
				local v15 = v10 + i * v9

				if v12 and v12 < v15 then
					break
				end

				v11(p, p2, p3, p4, v7, i)
			end
		end
	end
end

function EmoteMoves:skip()
	self.fired = self.age
end

return EmoteMoves