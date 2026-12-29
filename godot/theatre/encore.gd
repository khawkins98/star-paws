extends Node3D

## A pair of endings for each friend. Prepare only this play's two sets.
## Everything, including Pip's bite, seeks from the stage clock so pause,
## previous and a still frame work even in the middle of an entrance.
const Assembly := preload("res://world/assembly.gd")
const Props := preload("res://theatre/props.gd")
const Friend := preload("res://world/companion.gd")
const Batch := preload("res://flight/batch.gd")
const Landmarks := preload("res://world/landmarks.gd")
const Pip := preload("res://world/pip.gd")
const X := Vector3.RIGHT
const Y := Vector3.UP
const F := Vector3.BACK
const Z := Vector3.ZERO
const FACE := Vector3(PI / 2., 0, 0)
const W := Color("fff7db")
const SNOW := Color("efffff")
const GOLD := Color("ffae1b")
const LEMON := Color("fff477")
const NIGHT := Color("151441")
const RED := Color("fc2347")
const PINK := Color("ff65bf")
const BLUE := Color("1776db")
const SKY := Color("38dcff")
const ICE := Color("8cffff")
const PLUM := Color("6c30cc")
const MINT := Color("65ffac")
const TANGERINE := Color("ff7c15")
const SIDES := [-1., 1.]

# Same order as Scripts.PLAYS, in pairs for the final word.
enum {
	RED_STAR,
	SNEEZES,
	CHEESE,
	HALF,
	SNOWBALLS,
	WAVES,
	PRIZE,
	CHASE,
	CARROT,
	BIRTHDAY,
	BEDTIME,
	CRATER,
	TINY_VOICE,
	BAND,
	SEATS,
	TRAMPOLINE,
	SNORING,
	LESSON,
	SUNSET,
	SHOWER,
	DANCER,
	CHAIRS,
	PLANET,
	SILVER_FISH,
	YAWN,
	TREES,
	FULL_STOPS,
	COMMA,
	TIMER,
	DAYBREAK,
	SOCKS,
	PUDDLES,
	AFTER_YOU,
	REFLECTION,
	STARRY_SKY,
	DRAGON
}

var sets: Array[Node3D] = []
var movers: Array[Node3D] = []
var play_id := -1
var scene := -1
var mover: Node3D
var k := Assembly.new()
var pip: Pip
var carrot: Node3D
var wings: Array[Node3D] = []
var masks: Array[Node3D] = []
var marks: Array[Node3D] = []
var gloves: Array[Node3D] = []


func prepare(id: int, friend: Friend, toy: Node3D) -> void:
	hide()
	play_id = id
	for pick in 2:
		var deck := k.node(self)
		var prop := k.node(deck)
		sets.append(deck)
		movers.append(prop)
		_build(deck, prop, id * 2 + pick)
		k.flush(prop)
		deck.hide()
	if id * 2 in [CARROT, SNORING, YAWN, STARRY_SKY]:
		_make_mask(friend.body, Vector3(0, .017, .454), 1.)
	if id * 2 == STARRY_SKY:
		_make_mask(toy.get_child(0) as Node3D, Vector3(0, .089, .336), .776)
	if id * 2 == PRIZE:
		_make_gloves()


func set_cue(cue: String, pick: int) -> void:
	for mask in masks:
		mask.visible = cue == "sleep" or (cue == "curtain" and pick == 0)
	for glove in gloves:
		glove.visible = cue in ["race", "bow", "curtain"]
	if cue != "curtain":
		hide()
		return
	sets[1 - pick].hide()
	sets[pick].show()
	scene = play_id * 2 + pick
	mover = movers[pick]
	if pip:
		carrot.visible = scene == CARROT
	show()


func pose(t: float, cue: String) -> void:
	if not gloves.is_empty() and gloves[0].visible:
		_duet(t, cue)
	if not visible:
		return
	var pop := smoothstep(.18 if scene == HALF else .05, .4, t)
	var swing := sin(TAU * t) * sin(PI * t)
	var hop := absf(sin(TAU * t))
	# Keep the set grounded as it rises between the actors.
	scale = Vector3.ONE * maxf(.001, pop + .055 * step_bounce(t))
	position.y = -1.26 * (1. - pop)
	if scene in [SILVER_FISH, LESSON, DAYBREAK, AFTER_YOU]:
		# Fly in from the rafters clear of the puppets' faces.
		position.y = 1.17 * (1. - pop)
	mover.rotation = F * (.13 * swing)
	mover.position.y = .065 * sin(PI * t)
	match scene:
		RED_STAR:
			mover.rotation.z = .95 * (1. - smoothstep(.2, .82, t))
		SNEEZES:
			mover.scale = Vector3.ONE * (1. - .21 * hop)
		HALF:
			mover.position.x = -.35 * (1. - smoothstep(.26, .65, t))
		SNOWBALLS:
			var throw := PI * (t * 2.5 + .12)
			mover.position = Vector3(1.017 * cos(throw), -.28 + 1.12 * absf(sin(throw)), .85)
		WAVES, SILVER_FISH:
			mover.position.x = -.87 * (1. - pop) + .36 * swing
		CHASE:
			mover.position.x = -.54 + t * .783
			mover.position.y = -.34 + .18 * absf(sin(TAU * t * 2.))
			mover.rotation.z = -.37 + .15 * cos(t * TAU * 2.)
		CARROT, BIRTHDAY:
			_feast(t)
		CRATER, FULL_STOPS:
			_count_up(t)
		TINY_VOICE, BAND, SNORING, YAWN:
			mover.position.y = -.36 * (1. - pop) + .085 * hop
		TRAMPOLINE:
			mover.scale.y = 1. - .47 * _compression(t)
			mover.position.y = -1.3 * (1. - mover.scale.y)
			mover.rotation = X * .071
		SHOWER:
			mover.position.y = .33 * (1. - t)
		DANCER:
			mover.rotation.y = TAU * smoothstep(.28, .92, t)
			mover.position.y = .26 * hop
		CHAIRS:
			var bow := step_bounce(t, .35, .64, .96)
			mover.rotation = X * .81 * bow
			mover.position = Vector3(0, -1.23 + .085 * bow, .89)
		PLANET:
			mover.rotation.y = 1.15 * (t - 1.)
		COMMA:
			var length := smoothstep(.43, .88, t)
			mover.scale.y = maxf(.001, length)
			mover.position.y = .15 * (1. - length)
			mover.rotation = Z
		TIMER:
			# One minute per beat, from twelve to the very next hour mark.
			mover.rotation = -F * TAU / 60. * _count_up(t)
		SOCKS:
			mover.rotation.z = .08 * sin(TAU * t * 2.) * sin(PI * t)
		DRAGON:
			mover.rotation.z = -.08 + .1 * hop
			mover.position.y -= .115
			wings[0].rotation.z = -.52 - .47 * sin(TAU * t * 3.) * sin(PI * t)
			wings[1].rotation.z = -.19


func _mark(host: Node3D, at: Vector3) -> void:
	var mark := k.node(host, at)
	k.flush(mark)
	marks.append(mark)


func _count_up(t: float) -> float:
	var beats := clampf((t - .27) / .65, 0., 1.) * marks.size()
	var count := 0.
	for i in marks.size():
		var phase := smoothstep(0., .65, beats - i)
		count += phase
		marks[i].visible = phase > 0.
		marks[i].scale = Vector3.ONE * maxf(.001, phase + .1 * sin(PI * phase))
	return count


static func step_bounce(t: float, start := .25, peak := .42, end := .56) -> float:
	return smoothstep(start, peak, t) - smoothstep(peak, end, t)


static func _compression(t: float) -> float:
	# The cloth and both puppets sink together on landing.
	return maxf(0., cos(TAU * (t * 2. + .41))) ** 5


## Reposition the two puppets without moving their local artwork or
## disturbing the opening marks for the next duet.
func actor(puppet: Node3D, index: int, t: float) -> void:
	var x := 1. if index else -1.
	var spread := 1.52
	var rise := 0.
	var size := 1.
	var tilt := x * .09
	var nod := .21 * step_bounce(t, .03, .18, .38)
	var bounce := absf(sin(TAU * t))
	match scene:
		RED_STAR:
			if index:
				spread = 0.
				rise = .89
				size = .81
			else:
				tilt = -.32
		SNEEZES:
			spread = 2.71
			tilt = x * (.52 + .21 * bounce)
			size = .68
		CHEESE, PLANET, FULL_STOPS, TIMER, SOCKS:
			spread = 1.69
		HALF:
			if index:
				# Replace the whole sandwich with two matching portions.
				size = .001
				spread = 0.
			else:
				spread = 1.86
		SNOWBALLS:
			tilt = .32 * sin(TAU * t * 1.5)
			rise = .13 * bounce
		WAVES:
			rise = .16 + .22 * bounce
		CHASE:
			spread = 1.79
			tilt = -.32
			rise = .17 * absf(sin(TAU * t * 2.))
		CARROT, SNORING, YAWN, STARRY_SKY:
			tilt = x * .63
			spread = 1.72 if scene == CARROT else 1.27
			size = .89
			rise = -.14
		BIRTHDAY:
			spread = 1.78
			rise = .37 * bounce
		BAND:
			rise = .43
			size = .77
			spread = 1.69
		SEATS:
			spread = 1.01
			size = .84
			rise = .264 if index else .154
		TRAMPOLINE:
			spread = .92
			size = .835
			var jump := fposmod(t * 2. + .41, 1.)
			rise = .087 + 2.23 * jump * (1. - jump) - .16 * _compression(t)
			tilt = .27 * x
		LESSON, DAYBREAK:
			if index:
				size = .84
		SHOWER:
			spread = 1.36
			rise = .14 * bounce
		TREES:
			rise = .677 + .099 * bounce
			size = .785
			tilt = -.24
		AFTER_YOU:
			nod += .71 * step_bounce(t, .26, .56, .91)
			rise = -.17 * nod - .15
			size = .854
		DRAGON:
			spread = 1.82
			tilt = .26 * sin(t * TAU * 2.)
	var settle := smoothstep(0., .37, t)
	if scene == HALF and index == 1:
		settle = smoothstep(0., .21, t)
	puppet.position.x = lerpf(puppet.position.x, x * spread, settle)
	puppet.position.y += rise * settle
	puppet.scale *= lerpf(1., size, settle)
	puppet.rotation.x += nod
	puppet.rotation.z = tilt * settle


func _feast(t: float) -> void:
	var party := scene == BIRTHDAY
	pip.pose(2.4 * t, 0., 0., false, false, 0., party)
	if party:
		pip.head.rotation.z = 0.
		pip.position.y = -1.28 + .11 * absf(sin(t * TAU))
		return
	pip.position.y = -1.28
	var bite := step_bounce(t, .27, .68, .94)
	pip.head.rotation = Vector3(.012 + .16 * bite, -.18 * (1. - bite), .17 * sin(t * TAU))
	pip.eyes.scale.y = 1. - .91 * step_bounce(t, .6, .7, .84)
	var arm := pip.arms[0]
	arm.rotation = Vector3(-1.0 - .65 * bite, 0, -.55)
	# Keep the carrot in Pip's mitten. His chin comes down to meet it.
	carrot.position = arm.transform * Vector3(-.054, -.436, .086) + F * .123
	carrot.rotation = Vector3(0., -.13, .49 - .51 * bite)
	carrot.scale.x = 1. - .26 * smoothstep(.68, .76, t)


func _duet(t: float, cue: String) -> void:
	# These two are the subject of "They took a bow" / "They ran away".
	# Keep them on stage so the audience can see who gets chased.
	for i in 2:
		var glove := gloves[i]
		var x := 2. * i - 1.
		var step := sin(TAU * t * 2. + PI * i)
		var enter := smoothstep(.04, .31, t)
		var spot := Vector3(.433 * x, .652, .704)
		var tilt := -.18 * x
		var bend := 0.
		if cue == "curtain":
			enter = 1.
			if scene == PRIZE:
				spot.x = x * lerpf(.433, .74, smoothstep(0., .39, t))
				spot.y -= .151 + .116 * step
				tilt += .37 * step
			else:
				spot.x += .13 + .856 * t
				spot.y += step * .115
				tilt = -.52 + .24 * step
		elif cue == "bow":
			bend = 1.13 * step_bounce(t, .35, .613, .895)
			spot.y -= bend * .16
		else:
			spot.x += .88 * sin(TAU * t) * enter
			spot.y += .15 * step
			tilt = -.52 + .24 * step
		glove.position = Vector3(1.133, -.199, -.05).lerp(spot, enter)
		glove.rotation = Vector3(bend, 0, tilt)
		glove.scale = Vector3.ONE * maxf(enter, .001)


## Flush stationary pieces onto the deck. The remaining shapes are baked
## together as the moving part. The kit shares meshes within this set.
func _build(deck: Node3D, prop: Node3D, scene_id: int) -> void:
	match scene_id:
		RED_STAR:
			_star(Vector3(0, .27, -.81), .89, RED)
			for i in 7:
				var p := Vector3((i - 3) * .07, -.45 - .114 * i, -.69)
				k.ball(p, .054 - .005 * i, GOLD, .9)
		SNEEZES:
			for x: float in SIDES:
				for i in 4:
					var v := Vector3(x * (3.48 - .16 * i), -.21, .93)
					k.pipe(v, 2.1, .162, Color("c01d34") if i % 2 else Color("9b0a32"), .124)
					k.ball(v - Y * 1.025 + F * .047, .104, GOLD)
				k.rod(Vector3(2.83 * x, .877, .984), Vector3(3.66 * x, .877, .984), .061, GOLD)
				k.ball(Vector3(2.819 * x, .877, .984), .101, LEMON)
			k.flush(deck)
			for x: float in SIDES:
				for i in 5:
					var a := PI * i * .4
					k.ball(Vector3(x * (2. + .16 * cos(a)), .28 + .136 * sin(a), .2), .118, W, .47)
				for i in 3:
					var p := Vector3(x * 1.63, .18 * i + .1, .22)
					k.rod(p, p - X * x * .27 + Y * .093 * (i - 1), .033, GOLD, .009, .87)
		CHEESE, CRATER:
			_rocky_moon(deck, scene_id == CHEESE)
		HALF:
			_share(deck, prop)
		SNOWBALLS:
			for i in 6:
				var place := Vector3((i % 3 - 1) * .27, -1.15 + .23 * floorf(i / 3.), 0)
				k.ball(place, .157, SNOW, .12, 18)
			k.ball(-Y * .695, .17, SNOW)
			k.flush(deck)
			k.ball(Z, .128, SNOW, .27, 20)
			for i in 3:
				k.ball(Vector3(.181 + .05 * i, .08 * sin(i * 3.4), 0), .044 - i * .01, SNOW, .55)
		WAVES:
			k.orb(-Y * 1.12, Vector3(2.62, .16, .66), BLUE)
			for i in 24:
				var p := Vector3((i - 11.5) * .212, -1.02 + .052 * cos(i * 1.7), .26)
				k.ball(p, .16, ICE, .35)
				k.ball(p - Y * .044 + F * .061, .107, W, .25)
			k.flush(deck)
			for x: float in SIDES:
				for i in 16:
					var a := .236 * i - .91
					var p := Vector3(x * (.74 - .47 * cos(a)), -.5 + .54 * sin(a), .1)
					k.ball(p, .251 - i * .011, SKY, .24)
					k.ball(p + Vector3(-x * .097, .08, .031), .151 - i * .0068, SNOW, .69)
				for i in 4:
					k.ball(
						Vector3(x * (.42 + .18 * i), .276 + .23 * absf(sin(i * 1.63)), 0),
						.071 - i * .014,
						SNOW,
						.65
					)
		PRIZE:
			_trophy()
		CHASE:
			for x: float in SIDES:
				_sock(Vector3(.37 * x, .32 * x, .53), PINK if x < 0 else SKY, true)
		CARROT:
			_make_pip()
			for x: float in SIDES:
				var base := Vector3(1.72 * x, -1.075, .895)
				k.orb(base, Vector3(.808, .265, .133), BLUE)
				k.orb(base + Y * .18, Vector3(.788, .086, .14), ICE, Z, .16)
				for i in 3:
					_star(base + X * .296 * (i - 1) + F * .13, .09, GOLD)
			k.flush(deck)
		BIRTHDAY:
			_party()
		BEDTIME:
			_miniature(prop, 14, Y * .16, .929)
			_nightcap(Y * .56, .86)
			_snores(Vector3(.52, .39, 0), .56)
		TINY_VOICE, BAND:
			if scene_id == BAND:
				for i in 3:
					_cave(Vector3((i - 1) * 1.32, -1.22, .47), 1. + .21 * (i % 2))
			else:
				_cave(-Y * 1.22, 1.)
			k.flush(deck)
			for i in 3 if scene_id == BAND else 1:
				var pos := Vector3(.87 * (i - 1) if scene_id == BAND else -.094, .38 - .19 * cos(i * 3.), 0)
				_note(pos, [LEMON, PINK, ICE][i])
		SEATS:
			for x: float in SIDES:
				_chair(Vector3(1.01 * x, -1.285, -.39), 1.46)
			k.flush(deck)
			for x: float in SIDES:
				_star(Vector3(x * 1.01, .851, -.32), .198, GOLD)
		TRAMPOLINE:
			k.pipe(-Y * 1.031, .15, 1.91, NIGHT, -1, Z, 0., 32)
			k.ring(-Y * .971, 1.9, .097, PINK, Z, .3)
			k.ring(-Y * .941, 1.702, .042, SKY, Z, .3)
			for i in 9:
				k.rod(Vector3((i - 4) * .437, -1.29, .21), Vector3((i - 4) * .39, -1.109, .21), .029, ICE)
		SNORING, YAWN:
			_snores(Vector3(1.11, .203, 0), 1.02)
			_snores(Vector3(-1.32, .19, 0), .57)
		LESSON:
			var p := Vector3(1.53, .022, .166)
			k.pipe(p, .174, .339, NIGHT, -1, Z, .14, 18)
			k.block(p + Y * .133, Vector3(.86, .066, .802), NIGHT, Vector3(.169, .695, 0), .13)
			k.rod(p + F * .485 + Y * .07, p + F * .485 + X * .37 + Y * .102, .019, GOLD)
			k.rod(p + X * .37 + F * .485 + Y * .102, p + X * .42 + F * .494 - Y * .25, .021, GOLD)
			k.ball(p + X * .42 + F * .494 - Y * .256, .048, LEMON)
			k.flush(deck)
			_star(Y * .48, .283, GOLD)
		SUNSET:
			var p := Vector3(0, .19, -.942)
			k.ball(p, .68, Color("ff8839"), .76, 25)
			k.halo(p - F * .346, 1.65, 1.55, RED)
			for i in 7:
				var v := Vector3(.12 * sin(i), -.115 - i * .145, -.143)
				k.orb(v, Vector3(1.34 - i * .116, .089, .123), PINK if i % 2 else BLUE, Z, .29)
				k.orb(v + F * .138, Vector3(.58 - i * .06, .047, .07), LEMON, Z, .83)
		SHOWER:
			for i in 10:
				k.ball(Vector3((i - 4.5) * .31, .801 + .121 * sin(i * 2.), -.92), .285, SNOW, .14)
			for x: float in SIDES:
				_medal(Vector3(x * 1.36, -.885, .91))
			k.flush(deck)
			for i in 26:
				var p := Vector3((i % 9 - 4) * .5, .36 - floorf(i / 9.) * .297 + .108 * sin(i * 2.), -.83)
				k.rod(p, p + Vector3(.032, .119, 0), .03, SKY, .016, .85)
		DANCER:
			_ballerina()
		CHAIRS:
			for x: float in SIDES:
				_chair(X * .397 * x, .714)
		PLANET:
			_planet()
		SILVER_FISH:
			for i in 4:
				var v := Vector3(.77 * (i - 1.5), .64 + .195 * sin(2.3 * i), 0.)
				k.orb(v, Vector3(.266, .121, .133), SNOW, Z, .32)
				k.ball(v + Vector3(.145, .014, .114), .031, NIGHT)
				for x: float in SIDES:
					k.rod(v - X * .155, v - X * .373 + Y * x * .115, .053, ICE, .086, .46)
				_star(v + Y * .217, .07, W)
		TREES:
			for i in 12:
				var h := .29 + .32 * absf(sin(i * 2.1))
				var p := Vector3(.427 * (i - 5.5), -1.27, -.32)
				k.rod(p, p + Y * .41, .05, TANGERINE)
				for layer in 3:
					var pos := p + Y * (.3 + h * .37 * layer)
					k.pipe(pos, h, .253 - layer * .032, [Color("136575"), Color("16ae8a"), MINT][layer], .013)
			k.flush(deck)
			for x: float in SIDES:
				_star(Vector3(.51 * x, .45, 0), .086, GOLD)
		FULL_STOPS, COMMA:
			_punctuation(deck, scene_id == COMMA)
		TIMER:
			_timer(deck)
		DAYBREAK:
			_sun(Vector3(-.133, .268, -.429), .76)
			_nightcap(Vector3(1.545, -.128, .128), .97)
		SOCKS:
			_sun(Y * .725, .48)
			k.flush(deck)
			k.rod(Vector3(-.92, .17, .25), Vector3(.92, .17, .25), .027, W)
			for i in 3:
				_sock(Vector3((i - 1) * .52, -.193, .238), [RED, ICE, PINK][i], false)
				k.block(Vector3((i - 1) * .52, .164, .39), Vector3(.064, .217, .078), GOLD)
		PUDDLES:
			for x: float in SIDES:
				var p := Vector3(1.5 * x, -1.201, .33)
				k.orb(p, Vector3(.942, .11, .73), BLUE)
				k.orb(p + Y * .069, Vector3(.842, .087, .68), SKY)
				_sun(p + F * .798 + Y * .082, .285)
			k.flush(deck)
			_sun(Y * .345, .775)
		AFTER_YOU:
			for x: float in SIDES:
				var p := Vector3(x * 1.52, .66, 0)
				k.pipe(p, .379, .235, PLUM, .268, Z, .24, 18)
				k.pipe(p - Y * .167, .052, .413, PLUM, -1, Z, .16, 20)
				k.pipe(p - Y * .074, .123, .258, RED, .268, Z, .21, 18)
				k.ball(p - Y * .074 + F * .248, .059, GOLD)
			_heart(Y * .237, .207)
		REFLECTION:
			_miniature(prop, 16, Y * .267, .919)
			_eyes(Y * .336 + F * .337, .668)
			_heart(Y * .228 + F * .337, .066)
		STARRY_SKY:
			# A constellation of Pip to watch over the last goodnight.
			for x: float in SIDES:
				var path := [
					Y * .61,
					Vector3(x * .523, 1., 0),
					Vector3(x * .57, .537, 0),
					Vector3(x * .788, .284, 0),
					Y * .011
				]
				for i in path.size() - 1:
					k.rod(path[i], path[i + 1], .014, ICE, -1, .74)
					if i or x < 0:
						_star(path[i], .091, LEMON)
				_star(Vector3(x * .273, .356, 0), .069, SNOW)
			_star(Y * .011, .112, LEMON)
			_snores(Vector3(-1.67, .284, 0), .5)
		DRAGON:
			var factory := Landmarks.new()
			factory.k = k
			factory.dragon(prop, Color("5becba"), Color("127ecd"))
			for wing: Dictionary in factory.moving:
				wings.append(wing.node)
			_nightcap(Y * 1.001 + F * .286, .719)


static func _miniature(host: Node3D, id: int, p: Vector3, factor: float) -> void:
	var model := Props.new().make(id)
	host.add_child(model)
	model.position = p
	model.scale = Vector3.ONE * factor


func _star(p: Vector3, s: float, hue: Color) -> void:
	k.ball(p, s * .49, hue, .45)
	for i in 5:
		var axis := Y.rotated(F, TAU * i / 5.)
		k.rod(p + axis * .194 * s, p + axis * s, s * .368, hue, s * .015, .36, 7)


func _heart(p: Vector3, s: float) -> void:
	for x: float in SIDES:
		var lobe := p + Vector3(x * .407, .28, 0) * s
		k.ball(lobe, s * .532, PINK, .22)
		k.rod(lobe, p - Y * .847 * s, s * .526, PINK, .013, .26, 16)


func _eyes(p: Vector3, s: float) -> void:
	for x: float in SIDES:
		var centre := p + X * x * s * .171
		k.orb(centre, Vector3(.059, .09, .056) * s, NIGHT)
		k.ball(centre + Vector3(-.013, .028, .05) * s, .022 * s, W, 1.)


func _rocky_moon(deck: Node3D, cheese: bool) -> void:
	k.ball(Z, .633, Color("abb2d2"), .033, 24)
	if cheese:
		for i in 6:
			var radial := Y.rotated(F, i * TAU / 6.)
			var p := radial * .421 + F * .478
			var r := .078 + .04 * sin(3.1 * i + .41)
			var axis_normal := Basis(Quaternion(Y, p.normalized()))
			k.orb(p, Vector3(r, .027, r), Color("627db2"), axis_normal)
			k.ring(p, r, .02, W, axis_normal, .17)
		var axis := Vector3(.186, 0, .331)
		k.ring(Z, .817, .129, GOLD, axis, .34)
		for i in 6:
			var p := Vector3((i - 2.5) * .24, -.279 + (i - 2.5) * .082, .733)
			k.orb(p, Vector3(.073, .208 - .067 * sin(i * 1.63), .117), GOLD, Z, .21)
	else:
		k.orb(F * .597, Vector3(.275, .27, .112), Color("59699d"))
		k.ring(F * .658, .265, .042, W, FACE)
		k.flush(deck)
		for i in 6:
			var p := Vector3((i - 2.5) * .253, .883 - .035 * absf(i - 2.5), -.11)
			_star(Z, .101, LEMON)
			_mark(deck, p)


func _share(deck: Node3D, prop: Node3D) -> void:
	# Both servings use exactly the same mesh, including the filling.
	var shape := PackedVector2Array([Vector2(-.493, -.279), Vector2(.493, -.279), Vector2(0, .214)])
	var sandwich := Batch.new()
	var layers := [0xcb5320, 0xffcb79, 0xbc371f, 0x84cd3d, 0xffc42b, 0xffdf8f, 0xef9949]
	for i in layers.size():
		sandwich.plate(layers[i], shape, F * .075 * (i - layers.size()), .079, Z, .015, .27)
	var piece := sandwich.mesh(Batch.material(0xa2deff, 0., 0., true))
	for side in 2:
		var plate := prop if side else deck
		var pos := Vector3(-.351 + 1.562 * side, -.11, 0)
		var wedge := Batch.put(plate, piece, pos + F * .22)
		wedge.rotation.x = -.619
		for i in 4:
			var point := Vector3(.087 * (i - 1.5), .084 * sin(i * 1.91) - .074, -.028)
			k.orb(point, Vector3(.028, .014, .011), W, F * (i * .87), .21)
		for i in 8:
			var v := Vector3(.119 * (i - 3.5), -.273, -.284)
			k.orb(v, Vector3(.078, .062, .032), Color("7cd936"), Y * .45 * sin(i * 2.), .27)
		k.flush(wedge)
		k.orb(pos - Y * .52, Vector3(.682, .095, .493), W)
		k.ring(pos - Y * .492, .59, .026, SKY)
		k.flush(plate)
	_heart(Vector3(1.217, .566, 0), .212)


func _sock(p: Vector3, hue: Color, angry: bool) -> void:
	k.pipe(p, .547, .158, hue, -1, Z, .14)
	k.pipe(p + Y * .23, .142, .19, W)
	k.pipe(p + Y * .207, .047, .194, RED)
	k.orb(p + Vector3(.068, -.247, 0), Vector3(.245, .144, .158), hue)
	k.orb(p + Vector3(.244, -.243, 0), Vector3(.114, .129, .143), W)
	if angry:
		_eyes(p + F * .156, .434)
		for x: float in SIDES:
			k.rod(p + Vector3(.108 * x, .108, .183), p + Vector3(.035 * x, .064, .183), .015, NIGHT)


func _make_gloves() -> void:
	for x: float in SIDES:
		var glove := Node3D.new()
		glove.hide()
		add_sibling(glove)
		gloves.append(glove)
		k.orb(Z, Vector3(.191, .204, .085), GOLD)
		for i in 4:
			var start := Vector3((i - 1.5) * .084, .071, 0)
			var tip := start + Vector3((i - 1.5) * .016, .226 - .033 * absf(i - 1.5), 0)
			k.rod(start, tip, .058, GOLD, .043)
			k.ball(tip, .043, GOLD)
		k.orb(Vector3(-.173 * x, -.012, 0), Vector3(.064, .142, .069), GOLD, F * x * .68)
		k.pipe(-Y * .193, .095, .156, RED)
		k.pipe(-Y * .233, .031, .16, W)
		_eyes(F * .085, .448)
		k.orb(F * .089 - Y * .076, Vector3(.026, .016, .011), NIGHT)
		k.flush(glove)


func _trophy() -> void:
	k.pipe(-Y * .407, .169, .373, BLUE, .347)
	k.pipe(-Y * .323, .052, .364, GOLD)
	k.pipe(-Y * .217, .28, .19, GOLD, .094)
	k.pipe(Y * .149, .465, .17, GOLD, .346, Z, .19, 21)
	k.ring(Y * .394, .341, .043, GOLD)
	k.pipe(Y * .392, .025, .314, Color("da5524"))
	for x: float in SIDES:
		k.ring(Vector3(.359 * x, .192, 0), .159, .04, GOLD, FACE, .25)
	_star(Vector3(0, .176, .282), .166, LEMON)
	_star(Y * .82, .23, GOLD)


func _make_pip() -> void:
	pip = Pip.new()
	add_child(pip)
	pip.assemble(k, true)
	pip.bit.hide()
	k.shadow(-Y * 1.29, .566, .8, .67, Color("601b21"))
	var spot := k.node(self)
	spot.rotation.x = .085
	k.flush(spot)
	carrot = k.node(pip.torso)
	k.rod(Z, X * .598, .126, TANGERINE, .013, .22, 17)
	k.ball(Z, .126, TANGERINE, .16)
	for i in 3:
		var p := Vector3(.129 + i * .115, 0, .102 - i * .021)
		k.rod(p - Y * .027, p + Y * .035, .011, Color("b8490e"))
	for i in 3:
		var d := Vector3(-.362, (i - 1) * .172, 0)
		k.orb(
			d * .536, Vector3(.205, .064, .067), MINT if i == 1 else Color("49b943"), F * (1 - i) * .51, .19
		)
	k.flush(carrot)


func _make_mask(host: Node3D, at: Vector3, factor: float) -> void:
	var mask := k.node(host, at)
	mask.scale = Vector3.ONE * factor
	masks.append(mask)
	for x: float in SIDES:
		var p := X * .147 * x
		k.orb(p, Vector3(.171, .119, .052), ICE)
		k.orb(p + F * .014, Vector3(.155, .106, .056), BLUE)
		for i in 3:
			var a := PI * i / 3.
			var b := PI * (i + 1) / 3.
			k.rod(
				p + Vector3(.063 * cos(a), -.02 * sin(a), .076),
				p + Vector3(.063 * cos(b), -.02 * sin(b), .076),
				.011,
				NIGHT
			)
	_star(F * .058, .049, LEMON)
	k.flush(mask)
	mask.hide()


func _party() -> void:
	var p := Vector3(0, -.911, .825)
	k.pipe(p, .461, .422, PINK, -1, Z, .16, 24)
	k.pipe(p - Y * .126, .073, .431, W, -1, Z, .27, 24)
	k.pipe(p - Y * .238, .05, .494, SKY, -1, Z, .27, 24)
	k.pipe(p + Y * .228, .079, .441, W, -1, Z, .18, 25)
	for i in 9:
		var a := i * TAU / 9.
		k.ball(p + Vector3(.37 * cos(a), .267, .373 * sin(a)), .067, RED)
		k.orb(p + Vector3(.43 * cos(a), .104, .43 * sin(a)), Vector3(.045, .131, .045), W)
	k.pipe(p + Y * .398, .276, .04, ICE)
	k.orb(p + Y * .601, Vector3(.061, .112, .069), GOLD, Z, .74)
	k.ball(p + Y * .581 + F * .047, .04, LEMON, 1.)
	for x: float in SIDES:
		var pos := Vector3(1.121 * x, .581, -.254)
		k.orb(pos, Vector3(.273, .351, .246), PINK if x < 0 else SKY)
		k.orb(pos + Vector3(-.083, .177, .211), Vector3(.057, .039, .018), W, Z, .82)
		k.rod(pos - Y * .328, pos - Vector3(.068 * x, 1.32, 0), .01, W)


func _nightcap(p: Vector3, s: float) -> void:
	var tip := p + Vector3(-.239, .37, 0.) * s
	k.rod(p, tip, .322 * s, PLUM, .046 * s, .13, 18)
	k.ring(p, .316 * s, .059 * s, ICE)
	k.ball(tip, .103 * s, SNOW)
	_star(p + Vector3(-.094, .139, .275) * s, .089 * s, GOLD)


func _snores(p: Vector3, s: float) -> void:
	for i in 3:
		var c := p + Vector3(i * .153, i * .304, 0) * s
		var h := (.054 + i * .038) * s
		k.rod(c + (Y - X) * h, c + (Y + X) * h, h * .244, ICE, -1, .87)
		k.rod(c + (Y + X) * h, c - (Y + X) * h, h * .247, ICE, -1, .87)
		k.rod(c - (Y + X) * h, c + (X - Y) * h, h * .243, ICE, -1, .87)


func _cave(p: Vector3, s: float) -> void:
	k.orb(p + Y * .33 * s, Vector3(.519, .451, .231) * s, PLUM)
	k.orb(p + Vector3(0, .184, .146) * s, Vector3(.264, .259, .099) * s, NIGHT)
	k.orb(p + Vector3(0, .057, .244) * s, Vector3(.124, .044, .023) * s, PINK)
	_eyes(p + Vector3(0, .508, .216) * s, .965 * s)
	for x: float in SIDES:
		k.ball(p + Vector3(x * .454, .153, .127) * s, .153 * s, BLUE)
		k.ball(p + Vector3(x * .293, .446, .173) * s, .065 * s, PINK, .32)


func _note(p: Vector3, hue: Color) -> void:
	k.orb(p, Vector3(.158, .101, .097), hue, F * .267, .36)
	k.rod(p + X * .089, p + Vector3(.089, .464, 0), .042, hue, -1, .46)
	k.rod(p + Vector3(.089, .464, 0), p + Vector3(.329, .34, 0), .078, hue, .04, .46)


func _chair(p: Vector3, s: float) -> void:
	for x: float in SIDES:
		var side := p + X * x * .397 * s
		k.rod(side, side + Y * .304 * s, .055 * s, GOLD)
		k.orb(side + Vector3(0, .461, .238) * s, Vector3(.085, .197, .193) * s, RED)
		k.ball(side + Vector3(0, .619, .294) * s, .065 * s, GOLD)
	k.orb(p + Vector3(0, .689, -.092) * s, Vector3(.437, .553, .097) * s, Color("a91553"))
	k.orb(p + Vector3(0, .684, -.054) * s, Vector3(.38, .462, .086) * s, RED)
	k.orb(p + Vector3(0, .309, .153) * s, Vector3(.474, .158, .345) * s, RED)
	k.ball(p + Vector3(0, .798, .055) * s, .044 * s, GOLD)
	k.orb(p + Y * .058 * s, Vector3(.52, .063, .436) * s, NIGHT)


func _medal(p: Vector3) -> void:
	for x: float in SIDES:
		k.block(p + Vector3(.067 * x, -.128, 0), Vector3(.09, .28, .036), RED, -F * x * .319)
	k.pipe(p + F * .073, .084, .173, GOLD, -1, FACE, .27, 20)
	_star(p + F * .127, .106, LEMON)


func _ballerina() -> void:
	k.ball(Y * .462, .26, SNOW)
	k.ball(Y * .651 - F * .028, .209, RED)
	k.ball(Y * .829, .109, GOLD)
	_eyes(Y * .472 + F * .246, .522)
	k.orb(Y * .104, Vector3(.149, .194, .104), PLUM)
	k.pipe(-Y * .04, .17, .391, PINK, .136, Z, .218, 22)
	k.ring(-Y * .131, .381, .028, W)
	for x: float in SIDES:
		var hand := Vector3(.374 * x, .417, 0)
		k.rod(X * x * .051 + Y * .19, hand, .037, SNOW)
		k.ball(hand, .068, SNOW)
		var toe := Vector3(.07 * x, -.538, 0) if x < 0 else Vector3(.42, -.334, 0.)
		k.rod(X * x * .067 - Y * .113, toe, .042, SNOW)
		k.ball(toe, .071, PINK)
	k.pipe(-Y * .663, .139, .341, BLUE, .288)
	k.ring(-Y * .604, .29, .035, GOLD)


func _planet() -> void:
	k.ball(Z, .734, BLUE, .12, 27)
	for i in 7:
		var a := i * TAU / 7.
		var axis := Vector3(sin(a), .48 * cos(1.86 * a), cos(a)).normalized()
		k.orb(axis * .664, Vector3(.242, .331, .13), MINT, Vector3(-axis.y, a, .57 * i), .04, 18)
		k.ball(axis * .723 - Y * .178, .102, MINT)
	k.orb(Y * .674, Vector3(.337, .091, .33), SNOW)
	k.orb(-Y * .674, Vector3(.337, .091, .33), SNOW)


func _punctuation(deck: Node3D, comma: bool) -> void:
	var paper_size := Vector3(1.383, 1.289, .12) if comma else Vector3(1.709, .914, .12)
	k.block(-F * .161, paper_size + Vector3(.071, .067, .002), GOLD)
	k.block(-F * .094, paper_size, W, Z, .83)
	k.flush(deck)
	if comma:
		k.ball(Y * .15, .224, PLUM, .21, 24)
		k.flush(deck)
		var p := Vector3(.091, .156, .037)
		for i in 7:
			var u := (i + 1.) / 7.
			var tip := Vector3(.107 - .282 * u * u, .15 - .587 * u, .031)
			k.rod(p, tip, .118 - .014 * i, PLUM, .104 - .014 * i, .38, 16)
			k.ball(tip, .104 - .014 * i, PLUM, .38, 16)
			p = tip
	else:
		for i in 4:
			k.ball(Z, .131, PLUM, .21, 21)
			_mark(deck, X * (i - 1.5) * .382)


func _sun(p: Vector3, s: float) -> void:
	k.halo(p - F * .23 * s, 1.18 * s, 1.18 * s, TANGERINE)
	k.ball(p, .59 * s, GOLD, .76, 22)
	for i in 12:
		var d := Y.rotated(F, TAU * i / 12.)
		k.rod(p + d * .667 * s, p + d * .917 * s, .084 * s, LEMON, .013 * s, .63)
	_eyes(p + F * .563 * s, s)
	for x: float in SIDES:
		k.rod(p + Vector3(0, -.183, .566) * s, p + Vector3(.118 * x, -.128, .566) * s, .02 * s, NIGHT)


func _timer(deck: Node3D) -> void:
	for i in 12:
		var axis := Y.rotated(F, TAU * i / 12.)
		k.rod(axis * .491, axis * .789, .126, GOLD, .02, .67)
		k.rod(axis * .356 + F * .16, axis * .421 + F * .16, .024, NIGHT)
	k.pipe(Z, .29, .526, LEMON, -1, FACE, .59, 28)
	k.ring(F * .151, .487, .034, GOLD, FACE, .31)
	k.flush(deck)
	for i in 5:
		k.ball((Y.rotated(F, -TAU * (i + 1) / 60.) * .423) + F * .198, .014, RED, .48)
	k.flush(deck)
	for i in 5:
		_star(Z, .092, LEMON)
		_mark(deck, Vector3((i - 2) * .261, 1., 0))
	k.rod(F * .187, F * .187 + Y * .301, .034, RED)
	k.ball(F * .198, .059, NIGHT)
