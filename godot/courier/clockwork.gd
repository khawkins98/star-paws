extends Node3D
## Twelve little wind-up toys. All the tiny parts on each rigid component
## are batched together. Some toys also have a special wind-up trick.
const B := preload("res://flight/batch.gd")
const Models := preload("res://courier/models.gd")
const CREAM := 0xfff6df
const INK := 0x170e45
const GOLD := 0xffc937
const ROSE := 0xff7c92
const LEMON := 0xffff82
const AQUA := 0x72ffff
const W := Vector3.ZERO
const ONE := Vector3.ONE
const F := B.Z_AXIS
const COATS := [
	0xff86bf,
	0xcb7739,
	0xff673a,
	0x8758ff,
	0xffaf21,
	0xff66b7,
	0xf64c4e,
	0x35d5a5,
	0x15cabe,
	0x7645ed,
	0x3673ff,
	0xf89a2d,
]
const TRIM := [
	0xffcff9,
	0xffba57,
	0xffac27,
	0xc98bff,
	0xffef42,
	0xffafdc,
	0xff9066,
	0x9dfa6d,
	0x75fff9,
	0xb385ff,
	0x8be4ff,
	0xffff69,
]
var toy: int
var coat: int
var light: int
var key: Node3D
var joints: Array[Node3D] = []
var rotor: Node3D
var eyelid: Node3D
var bubbles: Array[Node3D] = []


func build(number: int, small: bool) -> void:
	toy = number
	coat = COATS[number]
	light = TRIM[number]
	var body := B.new(1 if small else 0)
	if toy < 8:
		_animal(body)
	else:
		_robot(body)
	for s: int in [-1, 1]:
		var part := B.new(body.detail)
		_side(part, s)
		var limb := Models.put(self, part)
		limb.position = Vector3(s * .61, -.25 if toy != 6 else .08, .03)
		joints.append(limb)
	Models.put(self, body)
	var spindle := B.new()
	var anchor := Vector3(.49, -.13, -.31)
	spindle.tube(GOLD, Vector3(.35, 0, 0), .085, .085, .69, Vector3(0, 0, PI / 2.), .19, 16)
	for s: int in [-1, 1]:
		spindle.ring(GOLD, Vector3(.754, .133 * s, 0), .132, .044, W, .22, 16)
	spindle.orb(LEMON, Vector3(.68, 0, 0), ONE * .096, W, .45)
	key = Models.put(self, spindle)
	key.position = anchor
	if not small and toy in [4, 10]:
		_bubbles()
	pose(0., 0.)


func pose(t: float, power: float) -> void:
	key.rotation.x = t * (2.1 + (toy % 4) * .26)
	if rotor:
		rotor.rotation.y = t * 2.83
	if eyelid:
		eyelid.scale.y = lerpf(1., .12, smoothstep(.71, .95, power))
	for i in bubbles.size():
		var phase := fposmod(t * .28 + i * .191, 1.)
		var bubble := bubbles[i]
		bubble.visible = power > .01
		bubble.scale = ONE * maxf(.001, power * sin(PI * phase) * (.74 + .26 * (i % 3)))
		var side := 1. if i % 2 else -1.
		if toy == 4:
			bubble.position = Vector3(1.19 * side * sin(phase * PI * .58), 1.37 * phase, .79)
		else:
			bubble.position = Vector3(side * (.33 + phase * .19), -.85 - phase * .59, .098)
	for i in 2:
		var s := -1. if i == 0 else 1.
		var speed := 4.7 if toy != 3 else 7.3
		var wave := sin(speed * t + s * .53)
		joints[i].rotation.z = s * (.14 + (.16 + .59 * power) * wave)
		joints[i].rotation.x = .18 * sin(t * 3.1)
		joints[i].rotation.y = -s * (.18 + .16 * power)


func _bubbles() -> void:
	var bubble := B.new()
	bubble.ring(AQUA if toy == 4 else LEMON, W, .103, .015, W, .81, 14)
	bubble.orb(CREAM, Vector3(.044, .045, 0), ONE * .022, W, .85)
	var model := bubble.mesh(B.material(0xa6c8ff, .1, .0, true))
	for i in 8:
		bubbles.append(B.put(self, model))


func _eye(b: B, p: Vector3, scale_factor := 1., visor := false) -> void:
	b.orb(
		AQUA if visor else INK, p, Vector3(.091, .141, .064) * scale_factor, W, .91 if visor else .13, 16, 10
	)
	b.orb(0xffffff, p + Vector3(.019, .059, .054) * scale_factor, ONE * .034 * scale_factor, W, .98, 9, 6)


func _animal(b: B) -> void:
	var shape := Vector3(.783, .652, .669)
	if toy == 4:
		shape = Vector3(.784, .752, .741)
	elif toy == 5:
		shape = Vector3(.74, .799, .71)
	elif toy == 6:
		shape = Vector3(.838, .558, .59)
	var centre := Vector3(0, .098, .03)
	b.orb(coat, centre, shape, W, .16, 36, 22, 0, PI, 0, TAU, light)
	var z := shape.z
	if toy < 4:
		b.orb(coat, Vector3(0, -.418, -.137), Vector3(.58, .506, .49), W, .2, 28, 15)
		b.orb(CREAM, Vector3(0, -.519, .144), Vector3(.452, .367, .274), W, .45, 24, 12)
		b.orb(CREAM, Vector3(0, -.072, z - .044), Vector3(.298, .185, .126), W, .37, 22, 11)
		if toy == 3:
			b.tube(GOLD, Vector3(0, -.026, z + .085), .02, .105, .174, W, .37, 6)
		else:
			b.orb(INK if toy else ROSE, Vector3(0, -.001, z + .077), Vector3(.081, .056, .046))
			b.bar(INK, Vector3(0, -.02, z + .077), Vector3(0, -.083, z + .077), .013)
			for s: int in [-1, 1]:
				b.ring(INK, Vector3(.054 * s, -.071, z + .076), .058, .012, Vector3(0, 0, PI), .0, 12, 4, PI)
		# Pilot scarf
		b.orb(
			0x169595 if toy != 3 else 0xff5564,
			Vector3(0, -.453, .238),
			Vector3(.58, .113, .296),
			W,
			.21,
			24,
			12
		)
		b.orb(GOLD, Vector3(0, -.486, .543), ONE * .094, W, .45)
	else:
		b.orb(CREAM, centre - Vector3(0, .013, 0), shape * 1.004, W, .47, 36, 12, 1.98, PI)
		b.ring(INK, Vector3(0, .066, z + .024), .075, .018, Vector3(0, 0, PI), .0, 12, 4, PI)
		if toy == 5:
			b.tube(INK, Vector3(-.09, .829, -.02), .38, .29, .097, Vector3(0, 0, .146), .17, 24)
			b.tube(CREAM, Vector3(-.1, .926, -.02), .255, .29, .162, Vector3(0, 0, .146), .23, 24)
			b.ring(GOLD, Vector3(-.086, .929, .269), .047, .018)
		if toy == 7:
			b.orb(0x5334c7, Vector3(0, -.412, -.241), Vector3(.784, .427, .778), W, .29, 28, 16)
			b.ring(GOLD, Vector3(0, -.418, -.239), .78, .061, F, .38)
			for j in 35:
				var a := j * 2.39
				var k := .222 + fposmod(j * .47, 1.08)
				var dot := Vector3(.784 * cos(a) * sin(k), -.427 * cos(k), .778 * sin(a) * sin(k))
				b.orb(
					LEMON if j % 4 == 0 else AQUA,
					Vector3(0, -.412, -.241) + dot,
					ONE * (.036 if j % 4 == 0 else .019),
					W,
					.88
				)
			for j in 8:
				var p := Vector3(.69 * cos(TAU * j / 8), -.278, .69 * sin(TAU * j / 8) - .241)
				b.orb(CREAM, p, ONE * .062, W, .75)
		if toy == 4:
			for j in range(-2, 3):
				var r := Vector3(0, 0, j * .422)
				b.tube(
					coat, centre + Vector3(0, .799, 0).rotated(Vector3.BACK, r.z), .105, .005, .199, r, .28
				)
	for s: int in [-1, 1]:
		var p := Vector3(s * .268, .165, z - .014)
		if toy in [2, 3]:
			b.orb(CREAM, p - Vector3(0, .06, .113), Vector3(.292, .346, .144), W, .38, 24, 14)
			p.z += .044
		if toy == 6:
			p.y += .352
			p.z -= .189
			b.orb(CREAM, p - Vector3(0, 0, .132), ONE * .219, W, .41, 18, 10)
			p.z += .056
		_eye(b, p, 1.15 if toy == 3 else 1.)
		var y := .14 if toy == 6 else .002
		b.orb(
			ROSE,
			Vector3(.427 * s, y - .029, z - .115),
			Vector3(.1, .061, .041),
			Vector3(0, s * .532, 0),
			.73,
			15,
			8
		)
		if toy < 4:
			var r := Vector3(0, 0, -.28 * s)
			if toy == 0:
				b.orb(coat, Vector3(.363 * s, .737, .011), Vector3(.187, .481, .17), r, .21, 21, 14)
				b.orb(0xffcadd, Vector3(.363 * s, .737, .144), Vector3(.115, .373, .083), r, .48, 18, 12)
			elif toy == 1:
				b.orb(coat, Vector3(.518 * s, .616, .01), ONE * .281, W, .18, 21, 14)
				b.orb(0xffb871, Vector3(.518 * s, .616, .131), ONE * .177, W, .37, 21, 14)
			else:
				var ear := PackedVector2Array([Vector2(-.269, 0), Vector2(.269, 0), Vector2(0, .523)])
				var pin := Vector3(.462 * s, .462, -.053)
				b.plate(coat, ear, pin, .369, r, .065, .09)
				var inner := PackedVector2Array([Vector2(-.18, 0), Vector2(.18, 0), Vector2(0, .355)])
				b.plate(INK if toy == 2 else light, inner, pin + Vector3(0, 0, .192), .051, r, .018, .24)
			b.orb(light, Vector3(.329 * s, -.819, .14), Vector3(.268, .18, .364), W, .29, 20, 12)
		elif toy == 6:
			for j in 3:
				b.orb(
					coat,
					Vector3((.423 + j * .214) * s, -.398 + j * .068, .018),
					Vector3(.142, .352, .136),
					Vector3(0, 0, .371 * s),
					.27
				)
		elif toy == 5:
			for j in 2:
				b.orb(
					coat,
					Vector3((.163 + j * .292) * s, -.523, .331),
					Vector3(.163, .342, .168),
					Vector3(0, 0, .262 * s),
					.26,
					16,
					10
				)
				b.orb(light, Vector3((.233 + j * .292) * s, -.765, .476), ONE * .145, W, .41, 16, 9)


func _side(part: B, s: int) -> void:
	if toy == 6:
		part.bar(light, W, Vector3(.211 * s, .257, .01), .091)
		part.orb(coat, Vector3(.337 * s, .299, .009), Vector3(.209, .169, .18), W, .32, 16, 9)
		for j: int in [-1, 1]:
			part.tube(
				coat, Vector3(.334 * s + j * .118, .461, .009), .098, .031, .286, Vector3(0, 0, .363 * j), .34
			)
	elif toy in [3, 4, 7]:
		for j in 3:
			var spot := Vector3((.187 - j * .01) * s, .079 - j * .15, 0)
			part.orb(
				light if j == 0 else coat,
				spot,
				Vector3(.373 - j * .058, .114, .137),
				Vector3(0, 0, .218 * s),
				.32,
				14,
				9
			)
	elif toy < 8:
		part.orb(
			coat,
			Vector3(.163 * s, .009, .038),
			Vector3(.163, .3, .177),
			Vector3(0, 0, -1.23 * s),
			.24,
			21,
			12
		)
		part.orb(light, Vector3(.333 * s, .064, .045), ONE * .156, W, .35, 17, 10)
	else:
		part.tube(INK, Vector3(.2 * s, .02, 0), .096, .096, .399, Vector3(0, 0, PI / 2.), .19, 14)
		part.orb(GOLD, Vector3(.302 * s, .022, 0), ONE * .133, W, .16, 14, 9)
		part.orb(light, Vector3(.413 * s, .026, 0), Vector3(.179, .192, .181), W, .27, 20, 12)
		part.orb(0x2257b2, Vector3(.413 * s, .026, .162), ONE * .076, W, .36, 12, 7)


func _robot(b: B) -> void:
	var head := Vector3(0, .113, .011)
	if toy == 11:
		b.orb(coat, head, Vector3(.714, .675, .606), W, .13, 32, 18, 0, PI, 0, TAU, light)
		b.tube(GOLD, Vector3(0, -.387, 0), .875, .544, .392, W, .27, 32, true)
		b.ring(LEMON, Vector3(0, -.602, 0), .84, .086, F, .28)
		b.orb(ROSE, Vector3(0, .827, .011), ONE * .133)
	else:
		b.box(coat, head, Vector3(1.47, 1.152, 1.09), W, .21, .198)
	b.box(INK, Vector3(0, .1, .547), Vector3(1.197, .672, .193), W, .17, .118)
	b.box(0x2a4886, Vector3(0, .195, .638), Vector3(.948, .298, .012), W, .26, .061)
	for s: int in [-1, 1]:
		b.tube(GOLD, Vector3(.31 * s, -.633, .023), .11, .116, .33, W, .1, 12)
		b.box(coat, Vector3(.336 * s, -.795, .131), Vector3(.484, .26, .587), W, .16, .069)
		b.box(INK, Vector3(.336 * s, -.893, .131), Vector3(.496, .084, .584), W, .32, .022)
		b.orb(light, Vector3(.7 * s, .114, .012), Vector3(.142, .285, .221), W, .19, 21, 12)
		if toy == 9:
			b.ring(GOLD, Vector3(.262 * s, .145, .756), .188, .042, W, .29)
			b.tube(INK, Vector3(.262 * s, .145, .692), .223, .203, .128, F, .42, 24)
		if toy == 9 and s == 1:
			var eye := B.new()
			_eye(eye, W, 1., true)
			eyelid = Models.put(self, eye)
			eyelid.position = Vector3(.261, .143, .787)
		else:
			_eye(b, Vector3(.261 * s, .143, .787 if toy == 9 else .644), 1., true)
		b.orb(ROSE, Vector3(.438 * s, -.011, .646), Vector3(.072, .037, .024), W, .71)
	b.ring(AQUA, Vector3(0, .012, .659), .091, .018, Vector3(0, 0, PI), .72, 12, 4, PI)
	match toy:
		8:
			b.tube(GOLD, Vector3(0, .791, 0), .084, .08, .23)
			b.orb(INK, Vector3(0, .946, .013), ONE * .103)
			var propeller := B.new()
			for s: int in [-1, 1]:
				propeller.orb(ROSE, Vector3(.451 * s, 0, 0), Vector3(.454, .061, .156), W, .42, 20, 9)
			rotor = Models.put(self, propeller)
			rotor.position = Vector3(0, .946, 0)
		9:
			for s: int in [-1, 1]:
				var p := Vector3(.561 * s, .943, .016)
				b.bar(GOLD, Vector3(.323 * s, .611, 0), p, .039)
				b.orb(AQUA, p, ONE * .128, W, .59)
		10:
			b.tube(ROSE, Vector3(0, .897, 0), .438, .092, .492, W, .16, 22, true)
			b.tube(GOLD, Vector3(0, .691, 0), .458, .458, .105, W, .18, 22, true)
			b.orb(LEMON, Vector3(0, 1.147, .01), ONE * .102)
