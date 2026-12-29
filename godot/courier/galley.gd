extends RefCounted

## Miniature machinery and food on the far side of the lift. The movable
## pieces are batched separately so each can arrive on its own delivery.
const B := preload("res://flight/batch.gd")
const M := preload("res://courier/models.gd")
const O := Vector3.ZERO
const ONE := Vector3.ONE
const F := B.Z_AXIS
const MILK := 0xfff9ea
const RED := 0xf2365e
const ROSE := 0xff8193
const PLUM := 0x7d4ccc
const JADE := 0x00b8a5
const TURQ := 0x2bf7dc
const GOLD := M.GOLD


static func oven(parent: Node3D) -> Node3D:
	var b := B.new()
	# Candy red enamel, a large dark firebox, and chunky insulated feet.
	M.slab(b, RED, 0, 0, -.04, 2.4, 1.35, .86, .143, .33)
	M.slab(b, ROSE, 0, .528, -.046, 2.42, .156, .878, .062, .28)
	M.slab(b, 0x781844, -.246, -.018, .38, 1.76, 1.063, .136, .065, .37)
	M.slab(b, GOLD, -.246, -.018, .451, 1.691, .988, .07, .029, .47)
	M.slab(b, 0x331437, -.246, -.017, .49, 1.602, .891, .07, .031, .58)
	for i in 2:
		var y := .229 - .5 * i
		b.tube(M.NAVY, Vector3(.854, y, .388), .206, .201, .13, F, .36, 20, true)
		b.tube(MILK, Vector3(.854, y, .484), .17, .142, .137, F, .27, 20, true)
		b.box(RED, Vector3(.854, y, .568), Vector3(.055, .218, .048), Vector3(0, 0, -.6 + .7 * i), .6, .02)
		var x := 1.634 * i - .817
		b.tube(M.NAVY, Vector3(x, -.685, .159), .147, .187, .126, O, .41, 14)
		b.tube(TURQ, Vector3(x, -.766, .159), .098, .124, .063, O, 1, 14)
	# Whistling brass chimney.
	b.tube(M.AMBER, Vector3(-.84, .715, 0), .142, .142, .209, O, .48, 18)
	b.tube(GOLD, Vector3(-.84, .822, 0), .183, .168, .069, O, .62, 18)
	for i in 5:
		M.slab(b, MILK, -.645 + i * .203, .695, .201, .085, .138, .237, .03, .69)
	return M.put(parent, b)


static func fire(parent: Node3D) -> Node3D:
	var b := B.new(1)
	for i in range(-3, 4):
		var p := Vector3(-.246 + i * .205, -.351, .55)
		b.orb(0xf43223, p, Vector3(.147, .098, .067), O, .76, 12, 8)
		b.orb(GOLD, p + Vector3(0, .034, .057), Vector3(.08, .063, .034), O, .91, 9, 6)
		for j in 2:
			var a := i * 2.46 + j
			p = Vector3(-.246 + i * .214, -.18 + j * .309 + .087 * sin(a), .561)
			b.plate(
				GOLD if j else M.AMBER,
				PackedVector2Array(
					[Vector2(-.008, .105), Vector2(.095, -.057), Vector2(0, -.112), Vector2(-.081, -.022)]
				),
				p,
				.071,
				Vector3(0, 0, .292 * sin(a)),
				.021,
				.76,
				M.LEMON
			)
	return M.put(parent, b)


static func baking_tray(parent: Node3D) -> Node3D:
	var b := B.new()
	M.slab(b, M.NAVY, -.247, -.197, .843, 1.887, .118, .854, .039, .41)
	M.slab(b, JADE, -.247, -.166, .874, 1.962, .083, .891, .027, .41)
	M.slab(b, M.MINT, -.247, -.132, 1.314, 1.971, .068, .063, .023, .8)
	for s: int in [-1, 1]:
		b.bar(GOLD, Vector3(-.247 + s * .94, -.122, .886), Vector3(-.247 + s * 1.14, .067, .887), .056, .49)
	return M.put(parent, b)


static func mixer(parent: Node3D) -> Node3D:
	var b := B.new(1)
	for i in 46:
		var a := i * .411
		var r := .051 + i * .008
		b.orb(MILK if i % 4 else TURQ, Vector3(r * sin(a), i * .016, r * cos(a)), ONE * .063, O, .75)
	for i in 7:
		var a := i * .927
		b.orb(GOLD, Vector3(.508 * cos(a), .499 + .21 * sin(a), .505 * sin(a)), ONE * .055, O, .78)
	var whirl := M.put(parent, b)
	whirl.position = Vector3(-.247, -.067, 1.018)
	return whirl


static func dough(parent: Node3D) -> Node3D:
	var b := B.new(1)
	for s: int in [-1, 1]:
		var p := Vector3(.412 * s, .26, 0)
		b.orb(0xef9127, p, Vector3(.44, .366, .339), O, .39, 25, 11, 0, PI, 0, TAU, MILK)
		for i in 3:
			b.orb(
				0xffbf63,
				p + Vector3(.198 * (i - 1), .093, .261),
				Vector3(.061, .154, .084),
				Vector3(0, 0, -.38),
				.46
			)
	var rolls := M.put(parent, b)
	rolls.position = Vector3(-.247, -.066, 1.014)
	return rolls


static func platter(parent: Node3D) -> Node3D:
	var b := B.new()
	M.slab(b, M.NAVY, 0, -.555, 0, 3.546, .205, 1.153, .076, .24)
	M.slab(b, JADE, 0, -.467, 0, 3.678, .197, 1.291, .08, .28)
	M.slab(b, GOLD, 0, -.43, 0, 3.73, .093, 1.335, .035, .56)
	M.slab(b, 0xffe6c6, 0, -.371, 0, 3.69, .062, 1.331, .027, .91)
	for s: int in [-1, 1]:
		b.ring(GOLD, Vector3(s * 1.799, -.29, 0), .192, .048, O, .62, 20, 7, PI)
		b.tube(M.NAVY, Vector3(s * 1.271, -.66, 0), .152, .218, .109, O, .28, 18)
		b.tube(TURQ, Vector3(s * 1.271, -.731, 0), .113, .155, .066, O, .92, 18)
		for i in 7:
			M.slab(b, TURQ, s * (.283 + .198 * i), -.565, .622, .116, .061, .061, .021, .94)
	b.tube(M.NAVY, Vector3(0, -.499, .637), .219, .221, .095, F, .45, 18)
	b.tube(GOLD, Vector3(0, -.499, .701), .192, .183, .076, F, .55, 18)
	b.orb(RED, Vector3(0, -.499, .742), ONE * .112, O, .47, 12, 8)
	return M.put(parent, b)


static func wing(parent: Node3D, s: int) -> Node3D:
	var b := B.new(1)
	for i in 4:
		var p := Vector3((.323 - i * .042) * s, .244 - i * .132, 0)
		b.orb(
			0x66c9ff,
			p,
			Vector3(.566 - .065 * i, .132, .148),
			Vector3(0, 0, s * (.625 - i * .172)),
			.63,
			21,
			10,
			0,
			PI,
			0,
			TAU,
			MILK
		)
	b.orb(GOLD, O, ONE * .156, O, .45, 19, 10)
	b.orb(RED, Vector3(0, 0, .135), ONE * .097, O, .45, 14, 9)
	var part := M.put(parent, b)
	part.position = Vector3(s * 1.796, -.44, .557)
	return part


static func icing(parent: Node3D) -> MeshInstance3D:
	var b := B.new(1)
	b.orb(0x362ace, Vector3(0, .238, 0), Vector3(.559, .257, .465), O, .48, 28, 12, 0, PI, 0, TAU, 0x4eb7fa)
	for i in 12:
		var a := i * TAU / 12
		b.orb(
			0x4432ce,
			Vector3(.482 * sin(a), .252, .416 * cos(a)),
			Vector3(.16, .135 + .044 * cos(i * 2.74), .147),
			O,
			.46,
			13,
			9,
			0,
			PI,
			0,
			TAU,
			0x5586fa
		)
	return M.put(parent, b)


static func moons(parent: Node3D) -> MeshInstance3D:
	var b := B.new(1)
	for i in 3:
		var a := (i - 1) * .84
		var p := Vector3(.62 * sin(a), .28, .573 * cos(a))
		var r := Vector3(0, a * .85, 2.119)
		b.ring(GOLD, p, .08, .037, r, .94, 24, 7, 4.52)
	return M.put(parent, b)


static func cream(parent: Node3D) -> MeshInstance3D:
	var b := B.new(1)
	for i in 45:
		var u := i / 44.
		var a := i * .416
		var r := .361 * (1 - u)
		var p := Vector3(r * cos(a) + .11 * pow(u, 7), .411 + .455 * u, r * sin(a))
		b.orb(0xffebc8, p, ONE * (.152 - .088 * u), O, .62, 13, 7, 0, PI, 0, TAU, MILK)
	return M.put(parent, b, false)


static func sugar(parent: Node3D) -> MeshInstance3D:
	var b := B.new(1)
	for i in 7:
		var a := (i - 3) * .466
		var p := Vector3(.578 * sin(a), .044, .512 * cos(a))
		for s: int in [-1, 1]:
			b.plate(
				M.LEMON,
				PackedVector2Array([Vector2(0, .081), Vector2(-.079, -.04), Vector2(.079, -.04)]),
				p,
				.022,
				Vector3(0, a * .78, s * PI * .5),
				.004,
				.92
			)
	return M.put(parent, b)


static func sprinkles(parent: Node3D) -> MeshInstance3D:
	var b := B.new(1)
	for i in 17:
		var a := i * 2.51
		var r := .491 - .016 * i
		b.orb(
			[RED, GOLD, TURQ, PLUM][i % 4],
			Vector3(r * sin(a), .384 + i * .019, r * cos(a)),
			ONE * .052,
			O,
			.78,
			9,
			6
		)
	b.orb(RED, Vector3(.061, .873, 0), ONE * .135, O, .52, 16, 10)
	b.orb(MILK, Vector3(.097, .941, .089), ONE * .039, O, .95)
	return M.put(parent, b)


static func jars(parent: Node3D) -> Node3D:
	var b := B.new(1)
	for s: int in [-1, 1]:
		var x := s * 1.523
		b.tube(GOLD, Vector3(x, -.297, 0), .23, .252, .069, O, .54, 20)
		b.tube(RED, Vector3(x, -.097, 0), .216, .201, .377, O, .56, 22, true, true, ROSE)
		b.tube(MILK, Vector3(x, -.111, 0), .224, .217, .16, O, .68, 22, true)
		b.tube(PLUM, Vector3(x, .097, 0), .219, .22, .077, O, .57, 22)
		b.tube(GOLD, Vector3(x, .14, 0), .226, .202, .036, O, .67, 22)
		b.orb(RED, Vector3(x, -.111, .22), ONE * .069, O, .64, 11, 7)
		b.orb(JADE, Vector3(x + .049, -.051, .235), Vector3(.059, .021, .022), Vector3(0, 0, .52), .68)
	return M.put(parent, b)


static func teapot(parent: Node3D) -> Node3D:
	var b := B.new(1)
	var p := Vector3(0, .049, -.19)
	b.ring(GOLD, p + Vector3(-.331, .027, 0), .221, .067, O, .54, 21)
	b.bar(GOLD, p + Vector3(.304, .048, 0), p + Vector3(.477, .268, 0), .091, .68)
	b.tube(MILK, p + Vector3(.503, .305, 0), .082, .141, .129, Vector3(0, 0, -.583), .48, 16, true)
	b.orb(JADE, p, Vector3(.429, .393, .366), O, .51, 27, 15, 0, PI, 0, TAU, TURQ)
	b.ring(GOLD, p + Vector3(0, .212, 0), .347, .029, F, .66, 26)
	b.ring(GOLD, p + Vector3(0, -.228, 0), .337, .029, F, .66, 26)
	b.orb(MILK, p + Vector3(0, .38, 0), Vector3(.283, .091, .231), O, .58, 18, 10)
	b.orb(GOLD, p + Vector3(0, .503, 0), ONE * .079, O, .68, 13, 8)
	b.orb(MILK, p + Vector3(0, 0, .343), ONE * .135, O, .85, 15, 9)
	for s: int in [-1, 1]:
		b.orb(
			RED,
			p + Vector3(s * .039, 0, .465),
			Vector3(.054, .092, .032),
			Vector3(0, 0, -s * .589),
			.62,
			13,
			9
		)
	return M.put(parent, b)


static func napkins(parent: Node3D) -> Node3D:
	var b := B.new()
	for s: int in [-1, 1]:
		var p := Vector3(.861 * s, -.369, .693)
		for i in 2:
			var r := .357 - .084 * i
			b.plate(
				MILK if i == 0 else RED,
				PackedVector2Array([Vector2(-r, 0), Vector2(0, -.697 * r), Vector2(r, 0)]),
				p + Vector3(0, 0, i * .022),
				.036,
				O,
				.012,
				.67
			)
	return M.put(parent, b)


static func crumb_shadow(parent: Node3D) -> Node3D:
	var b := B.new(1)
	b.orb(0xf4cbad, O, Vector3(.559, .005, .432), O, .93, 27, 5)
	b.orb(0xd19a89, O, Vector3(.395, .011, .327), O, .95, 27, 5)
	return M.put(parent, b, false)


static func steam(parent: Node3D) -> Node3D:
	var b := B.new(1)
	# A pair of quavers in the curl of steam.
	for i in 2:
		var p := Vector3((i - .5) * .216, i * .103, 0)
		b.orb(MILK, p, Vector3(.083, .053, .041), Vector3(0, 0, .32), .94, 15, 7)
		p.x += .059
		b.bar(MILK, p, p + Vector3.UP * .211, .019, .96)
	b.bar(MILK, Vector3(-.049, .21, 0), Vector3(.167, .313, 0), .032, .95)
	return M.put(parent, b)


static func berry(parent: Node3D) -> MeshInstance3D:
	var b := B.new(1)
	b.orb(RED, O, ONE * .111, O, .49, 18, 11, 0, PI, 0, TAU, ROSE)
	b.orb(MILK, Vector3(-.037, .048, .077), ONE * .033, O, .94)
	return M.put(parent, b)
