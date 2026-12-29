extends Node3D

## Nori is a little constellation of her own. Her brows and tail wake first.
const B = preload("res://flight/batch.gd")
const Models = preload("res://courier/models.gd")
const O := Vector3.ZERO
const ONE := Vector3.ONE
const INK := 0x171140
const CREAM := 0xfff1de
const GOLD := 0xffe267
const ICE := 0x81fffa
const BLUE := 0x1870ce
const TEAL := 0x38dfef
const LILAC := 0x8176fd
const ROSE := 0xff738f
const HEAD := Vector3(-.614, 0, 0)
const SIZE := Vector3(1.54, .892, .958)

var quilt: Node3D
var tail: Node3D
var fin: Node3D
var asleep: Node3D
var awake: Node3D
var body: Node3D


func _ready() -> void:
	var b := B.new(1)
	# Tapered rear body. The flukes pivot together about the tail joint.
	b.orb(
		BLUE,
		Vector3(.63, -.044, -.19),
		Vector3(.94, .596, .643),
		Vector3(0, 0, .055),
		.16,
		28,
		15,
		0,
		PI,
		0,
		TAU,
		LILAC
	)
	b.orb(
		BLUE,
		Vector3(1.375, .021, -.228),
		Vector3(.672, .352, .411),
		Vector3(0, 0, .195),
		.16,
		24,
		12,
		0,
		PI,
		0,
		TAU,
		TEAL
	)
	b.orb(
		BLUE,
		Vector3(1.861, .277, -.253),
		Vector3(.518, .206, .245),
		Vector3(0, 0, .64),
		.27,
		20,
		11,
		0,
		PI,
		0,
		TAU,
		TEAL
	)
	b.orb(
		0x2d95eb,
		Vector3(.207, .586, -.461),
		Vector3(.27, .554, .14),
		Vector3(0, 0, -.851),
		.22,
		20,
		10,
		0,
		PI,
		0,
		TAU,
		LILAC
	)
	# A cream belly and a blue-to-turquoise satin coat.
	b.orb(CREAM, HEAD, SIZE, O, .45, 44, 12, 1.87, PI)
	b.orb(0x2b83e9, HEAD, SIZE, O, .18, 44, 22, 0, 1.87, 0, TAU, 0x65e5ff)
	for i in 9:
		var x := -.26 + i * .222
		var y := .55 + .17 * sin(i * .88)
		if x > .6:
			y = .237 + .071 * sin(i * 1.35)
		var z := _skin(x, y) if x < .55 else .416 - (x - .61) * .348
		b.orb(ICE if i % 2 else LILAC, Vector3(x, y, z), ONE * (.064 if i % 2 else .044), O, .69)
	for i in 3:
		var p := Vector3(-1.741 + .169 * i, .421 + .095 * i, _skin(-1.741 + .169 * i, .421 + .095 * i))
		b.orb(ICE, p, ONE * (.038 + i * .014), O, .65)
	# Rosy cheeks, two gill stripes and a golden star on her brow.
	for s: int in [-1, 1]:
		var x := HEAD.x + s * .847
		var y := -.103
		b.orb(
			ROSE, Vector3(x, y, _skin(x, y)), Vector3(.185, .079, .047), Vector3(0, s * .394, 0), .81, 15, 8
		)
		for j in 2:
			var p := Vector3(x - .067 + j * .089, y, _skin(x - .067 + j * .089, y) + .045)
			b.orb(0xffc7cf, p, Vector3(.016, .039, .012), Vector3(0, 0, -.287), .74)
	var star := Vector3(HEAD.x, .57, _skin(HEAD.x, .57) + .036)
	_star(b, star, .205)
	for s: int in [-1, 1]:
		b.orb(GOLD, star + Vector3(s * .23, .004, -.026), ONE * .038, O, .87)
	# Small, scalloped, golden sailor's crown.
	b.tube(Models.AMBER, HEAD + Vector3(0, .847, 0), .239, .256, .1, O, .28, 24, true)
	b.ring(GOLD, HEAD + Vector3(0, .896, 0), .237, .035, B.Z_AXIS, .48, 26)
	for i in 5:
		var p := HEAD + Vector3(.194 * sin(i * TAU / 5), .979, .194 * cos(i * TAU / 5))
		b.tube(GOLD, p, .114, .031, .18, O, .36, 9)
		b.orb(ICE, p + Vector3.UP * .096, ONE * .043, O, .93)
	body = Models.put(self, b)
	b = B.new(1)
	var shoulder := Vector3(.81, .021, -.177)
	b.orb(0x6535a8, shoulder, Vector3(.679, .676, .698), O, .31, 33, 19, 0, PI, 0, TAU, 0xc164e4)
	for i in 11:
		var a := i * PI / 10
		b.orb(GOLD, shoulder + Vector3(.575 * cos(a), -.286, .59 * sin(a)), ONE * .074, O, .83)
	_star(b, shoulder + Vector3(.16, .233, .645), .145)
	for p in [
		Vector3(.334, .067, .61),
		Vector3(.078, .411, .56),
		Vector3(-.043, .038, .71),
		Vector3(.405, .302, .476)
	]:
		b.orb(CREAM, shoulder + p, ONE * .024, O, .91)
	quilt = Models.put(self, b)
	quilt.hide()
	b = B.new(1)
	for s: int in [-1, 1]:
		b.orb(
			BLUE,
			Vector3(.333 * s, .189, 0),
			Vector3(.205, .52, .163),
			Vector3(0, 0, -s * 1.017),
			.28,
			24,
			12,
			0,
			PI,
			0,
			TAU,
			TEAL
		)
		for j in 3:
			b.orb(
				ICE, Vector3(.18 * s + j * .105 * s, .054 + j * .076, .149), ONE * (.036 - j * .005), O, .76
			)
	tail = Models.put(self, b)
	tail.position = Vector3(2.07, .497, -.246)
	b = B.new(1)
	b.orb(
		0x3650ac,
		Vector3(.397, -.244, .113),
		Vector3(.68, .243, .189),
		Vector3(0, 0, -.563),
		.25,
		28,
		13,
		0,
		PI,
		0,
		TAU,
		TEAL
	)
	for i in 4:
		b.orb(ICE, Vector3(.437 + i * .115, -.25 - i * .068, .282), ONE * (.041 - i * .005), O, .83)
	fin = Models.put(self, b)
	fin.position = Vector3(.418, -.134, .59)
	_face()


static func _star(b: B, p: Vector3, r: float) -> void:
	for s: int in [-1, 1]:
		b.plate(
			GOLD,
			PackedVector2Array([Vector2(-r * .31, 0), Vector2(r * .31, 0), Vector2(0, -s * r)]),
			p,
			.028,
			O,
			.01,
			.95
		)
		b.plate(
			GOLD,
			PackedVector2Array([Vector2(0, -r * .31), Vector2(0, r * .31), Vector2(s * r * .76, 0)]),
			p,
			.028,
			O,
			.01,
			.95
		)
	b.orb(CREAM, p + Vector3.BACK * .021, ONE * r * .212, O, 1)


static func _skin(x: float, y: float) -> float:
	var a: float = (x - HEAD.x) / SIZE.x
	var k: float = y / SIZE.y
	return SIZE.z * sqrt(maxf(.01, 1 - a * a - k * k))


static func _smile(b: B, x: float, y: float, r: float, d: float, w: float) -> void:
	for i in 13:
		var t := i / 6.0 - 1.0
		var point := Vector3(x + r * t, y + d * t * t, 0)
		point.z = _skin(point.x, point.y) + .018
		b.orb(INK, point, Vector3(w * 1.217, w, w), O, .94)


func _face() -> void:
	var b := B.new(1)
	for s: int in [-1, 1]:
		_smile(b, HEAD.x + .573 * s, .099, .192, .076, .04)
	_smile(b, HEAD.x, -.075, .136, .047, .021)
	asleep = Models.put(self, b)
	b = B.new(1)
	for s: int in [-1, 1]:
		var x := HEAD.x + .573 * s
		var p := Vector3(x, .118, _skin(x, .118))
		b.orb(INK, p, Vector3(.174, .236, .093), Vector3(0, .21 * s, 0), .95, 21, 12)
		b.orb(0x289bbb, p + Vector3(0, -.113, .056), Vector3(.113, .087, .031), O, .88, 16, 8)
		b.orb(CREAM, p + Vector3(.051, .078, .099), ONE * .064, O, 1)
		b.orb(ICE, p + Vector3(-.062, -.06, .099), ONE * .03, O, 1)
	var mouth := HEAD + Vector3(0, -.094, .967)
	b.orb(INK, mouth, Vector3(.18, .134, .021), O, .9, 18, 9)
	b.orb(ROSE, mouth + Vector3(0, -.071, .019), Vector3(.124, .053, .015), O, .82, 14, 9)
	awake = Models.put(self, b)


func pose(t: float, rise: float, excited: float, reduced: bool) -> void:
	awake.visible = rise > .5
	asleep.visible = not awake.visible
	if reduced:
		return
	var breath := sin(t * 1.762)
	tail.rotation.z = -.42 + .163 * sin(t * 2.479) + excited * .31
	fin.rotation.z = .084 * cos(t * 2.263) + rise * (.512 + .23 * sin(t * 6.0))
	body.scale.y = 1 + .016 * breath
	rotation.z = .023 * breath + .076 * excited
	rotation.y = .032 * sin(t * .71)
