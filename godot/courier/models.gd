extends RefCounted

## Each part is a single mesh. Pan supports swivel independently, keeping
## their painted steel decks horizontal when the central rocker turns.
const B = preload("res://flight/batch.gd")
const Ship = preload("res://flight/ship.gd")
const O := Vector3.ZERO
const ONE := Vector3.ONE
const F := B.Z_AXIS
const NAVY := 0x112053
const DARK := 0x080f34
const MID := 0x374f96
const ACQUA := 0x58fafe
const MINT := 0x62ffd5
const STEEL := 0x9abff3
const IVORY := 0xf0faff
const RUBY := 0xf22b61
const AMBER := 0xff820f
const GOLD := 0xffcf39
const LEMON := 0xfff793
const VIOLET := 0x8651f6
const TONES := [0xfb7b23, 0x8e51ff, 0x009d9c, 0xfa396f, 0x2471fe, 0xeca81d]


static func put(parent: Node3D, b: B, shiny := true) -> MeshInstance3D:
	return B.put(parent, b.mesh(B.material(0xa6c8ff, 0.12, 0.0, shiny)))


static func slab(
	b: B, ink: int, x: float, y: float, z: float, w: float, h: float, d: float, edge := 0.03, light := 0.0
) -> void:
	b.box(ink, Vector3(x, y, z), Vector3(w, h, d), O, light, edge)


static func stud(b: B, p: Vector3, r := 0.042, metal := STEEL) -> void:
	b.tube(NAVY, p, r * 1.24, r * 1.24, .026, F, 0, 9)
	b.tube(metal, p + Vector3.BACK * .019, r, r, .035, F, 0.3, 7)


static func crate(parent: Node3D, code: int) -> MeshInstance3D:
	var b := B.new()
	var tint: int = TONES[code % TONES.size()]
	slab(b, 0x793621, 0, 0, 0, 1.31, .91, .84, .065)
	for k in 6:
		slab(b, 0xaa572a if k % 2 else 0xc36a31, (k - 2.5) * .199, 0, 0, .19, .77, .867, .015)
	slab(b, tint, 0, .376, 0, 1.338, .186, .904, .039)
	slab(b, tint, 0, -.387, 0, 1.338, .164, .904, .039)
	for s: int in [-1, 1]:
		slab(b, IVORY, s * .48, 0, 0, .105, .978, .932, .027)
		slab(b, tint, s * .48, 0, 0, .055, .993, .9, .008)
		for y: int in [-1, 1]:
			slab(b, GOLD, s * .57, y * .36, 0, .222, .241, .979, .033)
			stud(b, Vector3(.581 * s, .364 * y, .494), .04)
	# A white plate keeps the numeric tag legible on every livery.
	slab(b, NAVY, 0, -.006, .472, 1.289, .577, .074, .025, .5)
	slab(b, 0xfffcf4, 0, -.001, .516, 1.22, .496, .047, .021, 1)
	slab(b, NAVY, 0, .476, 0, .58, .076, .404, .021)
	slab(b, GOLD, 0, .525, 0, .424, .075, .297, .022)
	slab(b, IVORY, 0, .566, 0, .29, .031, .18, .011, .4)
	slab(b, ACQUA, 0, .364, .47, .413, .041, .046, .014, 1)
	return put(parent, b)


## The sealed parcel is always the same size, regardless of the mass.
## Its sliding lid can be animated independently when the latch opens.
static func lockbox(parent: Node3D) -> Node3D:
	var body := B.new()
	slab(body, VIOLET, 0, -.076, 0, 1.422, .776, .96, .096, .23)
	slab(body, 0x632ab8, 0, -.377, 0, 1.429, .133, 1., .042)
	for s: int in [-1, 1]:
		slab(body, GOLD, .497 * s, -.058, 0, .159, .846, 1.006, .042, .21)
		stud(body, Vector3(.491 * s, -.25, .511), .049)
	body.tube(NAVY, Vector3(0, 0, .481), .368, .368, .123, F, .33, 12)
	body.tube(GOLD, Vector3(0, 0, .532), .327, .327, .089, F, .45, 12)
	body.tube(LEMON, Vector3(0, 0, .58), .279, .279, .043, F, .74, 12)
	var part := put(parent, body)
	var lid := B.new()
	slab(lid, 0xb466ff, 0, .346, 0, 1.502, .258, 1.064, .071, .17)
	slab(lid, VIOLET, 0, .447, 0, 1.434, .109, .989, .038)
	for s: int in [-1, 1]:
		slab(lid, GOLD, .497 * s, .354, 0, .179, .327, 1.103, .049, .24)
		lid.ring(GOLD, Vector3(.097 * s, .701, .012), .097, .035, O, .28, 18)
	lid.tube(LEMON, Vector3(0, .583, 0), .082, .049, .223)
	put(part, lid)
	return part


static func pan(parent: Node3D, side: int) -> MeshInstance3D:
	var b := B.new()
	var tint := 0x0ac0e5 if side == 1 else 0x9b60fc
	slab(b, NAVY, 0, -.27, -.11, 4.2, .29, 1.04, .105)
	slab(b, tint, 0, -.19, 0, 4.82, .22, 1.26, .072)
	slab(b, IVORY, 0, -.078, 0, 4.91, .121, 1.31, .045)
	slab(b, MID, 0, -.015, 0, 4.66, .08, 1.19, .035)
	for i in range(-1, 2):
		slab(b, 0x172b61, i * 1.49, .018, 0, 1.42, .047, .99, .016)
		slab(b, ACQUA, i * 1.49, .027, .49, 1.12, .025, .035, .005, .9)
		for s: int in [-1, 1]:
			slab(b, STEEL, i * 1.49 + .51 * s, .031, -.32, .19, .04, .055, .014)
	slab(b, NAVY, 0, -.32, .561, 2.52, .715, .29, .115)
	slab(b, tint, 0, -.30, .706, 2.42, .641, .12, .046, .65)
	slab(b, 0x0e1c4a, 0, -.30, .77, 2.285, .556, .08, .037, .9)
	for s: int in [-1, 1]:
		slab(b, GOLD, s * 2.345, -.116, 0, .228, .36, 1.316, .099)
		stud(b, Vector3(2.343 * s, -.106, .676), .054)
		for i in 3:
			b.box(
				ACQUA if side == 1 else 0xf4ddff,
				Vector3((1.42 + i * .18) * s, -.223, .635),
				Vector3(.087, .132, .029),
				Vector3(0, 0, s * .26),
				1,
				.009
			)
		b.bar(NAVY, Vector3(s * 1.67, -.292, -.12), Vector3(.32 * s, -.662, -.12), .071)
		b.bar(STEEL, Vector3(s * 1.67, -.285, -.058), Vector3(.32 * s, -.654, -.058), .029)
	slab(b, NAVY, 0, -.661, -.2, .57, .853, .566, .109)
	slab(b, GOLD, 0, -.652, .003, .401, .75, .223, .071)
	b.tube(NAVY, Vector3(0, -.768, .19), .277, .277, .21, F, 0, 24, true)
	b.tube(AMBER, Vector3(0, -.768, .303), .207, .207, .064, F, 0, 24, true)
	stud(b, Vector3(0, -.768, .35), .103, LEMON)
	return put(parent, b)


static func rocker(parent: Node3D) -> MeshInstance3D:
	var b := B.new()
	slab(b, 0x121b46, 0, 0, -.37, 8.35, .362, .462, .122)
	slab(b, GOLD, 0, .019, -.132, 8.31, .297, .095, .044)
	slab(b, AMBER, 0, -.063, -.072, 8.11, .12, .054, .021)
	for s: int in [-1, 1]:
		for i in 14:
			var x: float = (i * .207 + .779) * s
			slab(b, NAVY, x, .09, -.076, .042, .131 if i % 4 == 0 else .084, .027, .009, .35)
		for i in 4:
			var x: float = (i * .731 + .696) * s
			b.bar(0x328eb3, Vector3(x, -.162, -.35), Vector3(x + .32 * s, -.419, -.35), .045)
			b.bar(0x59dce9, Vector3(x + .32 * s, -.419, -.35), Vector3(x + .729 * s, -.155, -.35), .047)
		slab(b, MID, 2.09 * s, -.443, -.35, 3.368, .108, .182, .04)
		slab(b, ACQUA, 2.09 * s, -.431, -.256, 3.125, .036, .026, .008, .92)
		b.tube(NAVY, Vector3(4.03 * s, 0, -.25), .314, .314, .54, F, 0, 24, true)
	return put(parent, b)


static func pedestal(parent: Node3D) -> MeshInstance3D:
	var b := B.new()
	for i in 5:
		var r: float = [1.435, 1.39, 1.405, 1.27, 1.177][i]
		var ink: int = [NAVY, AMBER, GOLD, NAVY, MID][i]
		b.tube(ink, Vector3(0, -.985 + i * .082, .0), r, r - .024, .114, O, .18, 40, true)
	for j in 17:
		var angle: float = (j - 8) * .16
		b.orb(ACQUA, Vector3(1.33 * sin(angle), -.748, 1.33 * cos(angle)), Vector3(.036, .024, .036), O, 1)
	slab(b, 0x152658, 0, -.448, .0, 1.61, .71, .874, .155)
	for s: int in [-1, 1]:
		b.bar(STEEL, Vector3(.956 * s, -.718, .33), Vector3(.433 * s, .115, .39), .104)
		b.bar(GOLD, Vector3(.956 * s, -.718, .419), Vector3(.433 * s, .115, .47), .043)
	b.tube(0x131749, Vector3(0, 0, .103), .838, .838, .831, F, .25, 48, true)
	b.tube(AMBER, Vector3(0, 0, .57), .776, .776, .144, F, 0, 48, true)
	b.tube(NAVY, Vector3(0, 0, .66), .683, .683, .112, F, .7, 48, true)
	b.ring(GOLD, Vector3(0, 0, .695), .729, .052, O, .36, 56)
	b.ring(STEEL, Vector3(0, 0, .752), .572, .019, O, .5, 40)
	for j in 28:
		var a: float = TAU * j / 28
		b.orb(
			LEMON if j % 7 == 0 else IVORY,
			Vector3(.632 * sin(a), .632 * cos(a), .726),
			ONE * (.03 if j % 7 == 0 else .012),
			O,
			.91,
			6,
			3
		)
	for j in 13:
		var a: float = (j - 6) * .102
		var p := Vector3(sin(a), cos(a), 0)
		b.bar(
			0xa8dcff,
			p * .86 + Vector3.BACK * .108,
			p * (1.025 if j % 3 == 0 else .936) + Vector3.BACK * .108,
			.017,
			.97
		)
	return put(parent, b)


static func needle(parent: Node3D) -> MeshInstance3D:
	var b := B.new()
	b.plate(
		RUBY,
		PackedVector2Array([Vector2(-.12, .742), Vector2(.12, .742), Vector2(0, 1.18)]),
		Vector3(0, 0, .336),
		.071,
		O,
		.026,
		.42
	)
	b.plate(
		LEMON,
		PackedVector2Array([Vector2(-.039, .812), Vector2(.039, .812), Vector2(0, 1.08)]),
		Vector3(0, 0, .376),
		.012,
		O,
		.002,
		.96
	)
	return put(parent, b)


static func dock(parent: Node3D, count: int) -> MeshInstance3D:
	var b := B.new()
	var width: float = count * 2.12 + .59
	slab(b, DARK, 0, -.304, -.2, 17, .51, 1.74, .19)
	slab(b, MID, 0, -.12, -.2, 16.9, .215, 1.692, .065)
	slab(b, STEEL, 0, .015, -.635, 16.52, .047, .38, .015, .42)
	for side: int in [-1, 1]:
		slab(b, NAVY, 0, -.111, .722 * side, width, .334, .226, .083)
		slab(b, GOLD, 0, -.092, .837 * side, width - .3, .108, .06, .025)
		for j in 4:
			var x := side * (7.597 - j * .198)
			b.box(LEMON, Vector3(x, -.208, .69), Vector3(.099, .321, .042), Vector3(0, 0, side * .33), .75)
	for i in count:
		var x := 2.12 * (i - (count - 1) * .5)
		slab(b, STEEL, x, -.003, 0, 1.945, .109, 1.492, .042)
		slab(b, NAVY, x, .038, 0, 1.889, .088, 1.423, .035)
		slab(b, 0x425695, x, .08, 0, 1.686, .045, 1.19, .017)
		for j in 4:
			slab(b, ACQUA, x - .539 + .362 * j, -.076, .887, .234, .042, .049, .015, 1)
		for side: int in [-1, 1]:
			slab(b, GOLD, x + .872 * side, .087, 0, .086, .083, .948, .026)
	return put(parent, b)


static func pilot(parent: Node3D, config: Dictionary) -> Node3D:
	var rig := Node3D.new()
	parent.add_child(rig)
	var ship := Ship.new()
	ship.in_flight = true
	ship.configure(config)
	rig.add_child(ship)
	ship.rotation.y = -PI * .68
	ship.scale = ONE * .543
	ship.position = Vector3(-.69, .062, -.35)
	var b := B.new()
	# Short, golden hydraulic boom leads to the red horseshoe magnet.
	b.bar(NAVY, Vector3(-.63, .02, .17), Vector3(-.12, .316, .171), .101)
	b.bar(GOLD, Vector3(-.63, .02, .21), Vector3(-.12, .316, .211), .068)
	b.bar(GOLD, Vector3(-.07, .316, .17), Vector3(.086, .308, .21), .081)
	b.bar(DARK, Vector3(0, .334, .19), Vector3(0, -.079, .19), .04)
	stud(b, Vector3(-.024, .32, .282), .098, AMBER)
	b.ring(GOLD, Vector3(0, -.1, .19), .08, .021, O, .26, 16)
	b.ring(RUBY, Vector3(0, -.387, .19), .256, .112, O, .16, 20, 7, PI)
	b.ring(RUBY, Vector3(0, -.387, .218), .26, .119, O, .13, 24, 7, PI)
	for s: int in [-1, 1]:
		slab(b, RUBY, s * .26, -.429, .204, .234, .215, .194, .034)
		slab(b, STEEL, s * .26, -.565, .204, .241, .126, .206, .025)
		slab(b, ACQUA, s * .26, -.633, .204, .259, .055, .219, .021, 1)
	put(rig, b)
	return rig


static func bun(parent: Node3D, frosted: bool) -> MeshInstance3D:
	var b := B.new(1)
	b.orb(0xaa5026, O, Vector3(.58, .34, .47), O, .31, 28, 16, 0, PI, 0, TAU, 0xffdb74)
	b.orb(0xe97824, Vector3(0, .098, 0), Vector3(.584, .28, .479), O, .31, 28, 16, 0, PI, 0, TAU, 0xffd961)
	for i in 12:
		var a := i * TAU / 12
		var point := Vector3(.45 * sin(a), .21, .36 * cos(a))
		b.orb(0xfff0ce if frosted else 0xffdd85, point, Vector3(.133, .14, .133), O, .45, 10, 6)
	b.orb(
		0xdbafff if frosted else 0xffce6e,
		Vector3(0, .23, 0),
		Vector3(.504, .205, .44),
		O,
		.48,
		18,
		10,
		0,
		PI,
		0,
		TAU,
		0xfffbdb
	)
	if frosted:
		for i in 3:
			var a := i * TAU / 3
			b.orb(
				RUBY if i != 1 else VIOLET,
				Vector3(.13 * cos(a), .456, .121 * sin(a)),
				ONE * .127,
				O,
				.31,
				14,
				9
			)
			b.orb(IVORY, Vector3(.13 * cos(a) + .045, .518, .121 * sin(a) + .076), ONE * .031, O, .95)
		for i in 9:
			var a := i * TAU / 9
			b.orb(ACQUA if i % 2 else GOLD, Vector3(.341 * sin(a), .362, .295 * cos(a)), ONE * .043, O, .78)
	return put(parent, b)
