extends RefCounted
const Kit = preload("res://world/kit.gd")
const Outfit = preload("res://locker/wardrobe.gd")

const Z := Vector3.ZERO
const Y := Vector3.UP
const SKY := Color("0f92c4")
const GREEN := Color("67d747")
const RED := Color("e42641")
const JAM := Color("8b2381")
const INDIGO := Color("502ab6")
const AQUA := Color("21ffe0")
const ORANGE := Color("ff7324")
const BLUSH := Color("ff7a91")
const HONEY := Kit.HONEY
const LEMON := Kit.LEMON
const DARK := Kit.DARK
const STEEL := Kit.STEEL
const WHITE := Kit.SNOW
const INK := Kit.INK
const X := Vector3.RIGHT
const AXIS := Vector3(PI / 2., 0, 0)


## All dimensions are local to the same head in the fitting room and on foot.
## The headset is a separate sculpt, so the bare-head option adds no geometry.
static func make(k: Kit, head: Node3D, id: int) -> Node3D:
	var base := k.node(head)
	match id:
		1, 6:
			var navy := id == 1
			var fabric := WHITE if navy else Color("10899f")
			k.pipe(Y * .48, .176, .35, fabric, .438, Z, 0., 32)
			k.orb(Y * .573, Vector3(.442, .12, .43), fabric, Z, .04, 24)
			k.pipe(Y * .426, .093, .37, DARK, .39, Z, 0, 28)
			k.ring(Y * .468, .394, .021, HONEY, Z, .26, 30)
			k.orb(Vector3(0, .381, .313), Vector3(.344, .03, .247), HONEY, Z, .16, 26)
			k.orb(Vector3(0, .399, .314), Vector3(.35, .03, .235), DARK, Z, .03, 28)
			if not navy:
				for x in [-.27, -.18, -.09, .09, .18, .27]:
					k.rod(
						Vector3(x, .534, sqrt(.428 * .428 - x * x)),
						Vector3(x, .654, sqrt(.363 * .363 - x * x)),
						.014,
						WHITE
					)
			k.pipe(Vector3(0, .566, .423), .047, .111, DARK, -1, AXIS, .03, 24)
			k.ring(Vector3(0, .566, .449), .103, .012, HONEY, AXIS, .14)
			k.paw(Vector3(0, .557, .457), .533, HONEY, .74)
		2:
			k.orb(Y * .416, Vector3(.382, .249, .377), RED, Z, .04, 26)
			k.ring(Y * .395, .376, .033, SKY)
			k.orb(Vector3(0, .392, .304), Vector3(.34, .036, .284), SKY, Z, .15, 26)
			k.pipe(Y * .728, .245, .031, STEEL)
			k.ring(Y * .657, .07, .037, HONEY)
			k.flush(base)
			var blades := k.node(base, Y * .858)
			for i in 3:
				var turn := i * TAU / 3.
				k.orb(
					Vector3(.207, 0, 0).rotated(Y, turn),
					Vector3(.203, .023, .079),
					[HONEY, GREEN, AQUA][i],
					Vector3(-.26, turn, 0.),
					.13,
					18
				)
			k.ball(Z, .077, RED)
			k.flush(blades)
			blades.name = "Blades"
		3:
			k.ring(Vector3(0, .289, 0), .431, .043, Color("71353c"))
			k.rod(Vector3(-.25, .354, .376), Vector3(.25, .354, .376), .045, DARK)
			for s in [-1, 1]:
				var p := Vector3(.186 * s, .37, .354)
				var spin := Vector3(-.46, .267 * s, 0)
				var face := Basis.from_euler(spin).z
				k.orb(p, Vector3(.17, .17, .083), DARK, spin)
				k.pipe(p + face * .069, .053, .155, HONEY, -1, Vector3(1.11, .267 * s, 0), .14, 24)
				k.ring(p + face * .099, .146, .019, LEMON, Vector3(1.11, .267 * s, 0), .21, 26)
				k.orb(p + face * .085, Vector3(.129, .129, .054), Color("084795"), spin, .31, 22)
				k.orb(p + face * .117, Vector3(.103, .111, .023), SKY, spin, .34, 22)
				k.orb(
					p + face * .141 + Vector3(-.04, .054, 0),
					Vector3(.021, .051, .015),
					WHITE,
					Vector3(-.37, .256 * s, -.62),
					.93
				)
		4:
			k.orb(Y * .41, Vector3(.408, .283, .408), GREEN, Z, .09, 24)
			k.ring(Y * .372, .386, .048, Color("24ab73"))
			for s in [-1, 1]:
				k.ball(Vector3(.189 * s, .619, .228), .121, GREEN)
				k.ball(Vector3(.189 * s, .621, .255), .096, WHITE)
				k.ball(Vector3(.189 * s, .626, .311), .059, INK)
				k.ball(Vector3(.189 * s - .018, .646, .363), .017, WHITE, .98)
				k.orb(Vector3(.202 * s, .466, .342), Vector3(.059, .026, .027), BLUSH)
				k.rod(Vector3(0, .456, .412), Vector3(.082 * s, .476, .404), .013, INK)
		5:
			k.pipe(Y * .505, .249, .294, WHITE, .337, Z, 0., 26)
			k.ring(Y * .434, .311, .033, RED)
			k.ring(Y * .396, .286, .018, HONEY)
			for i in 8:
				k.orb(
					Vector3(.246, .732, 0.).rotated(Y, i * TAU / 8.),
					Vector3(.207, .18 + .034 * (i % 3), .207),
					WHITE,
					Z,
					.09,
					18
				)
			k.orb(Vector3(0, .799, 0), Vector3(.26, .193, .26), WHITE, Z, .07, 24)
		7:
			k.pipe(Y * .4, .057, .539, INDIGO, .551, Z, .04, 32)
			k.ring(Y * .403, .554, .017, HONEY, Z, .18)
			k.pipe(Y * .584, .34, .337, INDIGO, .161, Z, .056, 24)
			k.rod(Y * .693, Vector3(.101, .899, 0), .193, INDIGO, .109, .04, 22)
			k.rod(Vector3(.069, .867, 0), Vector3(.367, .87, 0), .119, INDIGO, .025, .02, 22)
			k.pipe(Y * .48, .077, .337, JAM, .29, Z, .08, 24)
			k.ball(Vector3(.364, .832, 0), .068, HONEY, .59)
			k.ball(Vector3(.364, .81, .04), .028, LEMON, .78)
			_star(k, Vector3(0, .616, .236), .105)
			_star(k, Vector3(-.124, .69, .172), .046)
			_star(k, Vector3(.136, .533, .26), .05)
			k.ring(Y * .536, .266, .016, HONEY)
		8:
			k.orb(Y * .407, Vector3(.39, .286, .415), ORANGE, Z, .06, 22)
			k.ring(Y * .402, .393, .021, RED)
			for s in [-1, 1]:
				k.rod(Vector3(.127 * s, .571, .214), Vector3(.188 * s, .797, .278), .037, ORANGE)
				k.ball(Vector3(.188 * s, .796, .278), .097, WHITE)
				k.ball(Vector3(.179 * s, .793, .35), .051, INK)
				k.ball(Vector3(.178 * s - .015, .819, .393), .014, WHITE, .98)
				k.rod(Vector3(.31 * s, .456, .167), Vector3(.545 * s, .538, .291), .041, RED)
				for m in [-1, 1]:
					k.orb(
						Vector3(.548 * s, .59, .274 + .057 * m),
						Vector3(.105, .131, .068),
						ORANGE,
						Vector3(.26 * m, 0, -.33 * s),
						.08
					)
				k.rod(Vector3(0, .467, .416), Vector3(.047 * s, .484, .413), .01, INK)
		9:
			k.pipe(Y * .394, .047, .485, DARK, -1, Z, .054, 32)
			k.ring(Y * .397, .478, .02, STEEL)
			k.pipe(Y * .662, .49, .30, DARK, .355, Z, .046, 32)
			k.ring(Y * .907, .347, .024, STEEL)
			k.pipe(Y * .53, .114, .322, RED, .33, Z, .07, 26)
			k.ring(Y * .576, .325, .01, HONEY, Z, .07)
			_star(k, Vector3(.147, .515, .301), .084)
			k.orb(Vector3(-.143, .735, .314), Vector3(.028, .12, .019), STEEL, Vector3(0, -.38, .05))
		10:
			k.pipe(Y * .523, .182, .34, HONEY, .376, Z, .18, 30)
			k.ring(Y * .452, .339, .032, LEMON, Z, .43)
			k.ring(Y * .584, .372, .026, LEMON, Z, .36)
			for i in 8:
				var turn := i * TAU / 8.
				var p := Vector3(0, .588, .33).rotated(Y, turn)
				var q := Vector3(0, .816 if i % 2 == 0 else .77, .429).rotated(Y, turn)
				k.rod(p, q, .149, HONEY, .018, .23)
				k.ball(q, .042, LEMON, .5)
				k.orb(
					p * Vector3(1.168, 1., 1.168),
					Vector3(.053, .081, .036),
					RED if i % 2 == 0 else SKY,
					Vector3(0, turn, 0),
					.39
				)
		11:
			k.orb(Y * .429, Vector3(.409, .271, .412), INDIGO, Z, .056, 26)
			k.ring(Y * .382, .398, .033, JAM)
			k.orb(Vector3(0, .395, .393), Vector3(.193, .097, .14), JAM, Z, .03, 16)
			for i in 4:
				k.rod(
					Vector3(0, .6, -.15 + i * .109), Vector3(0, .797, -.241 + i * .109), .077, AQUA, .006, .42
				)
			for s in [-1, 1]:
				k.orb(Vector3(.201 * s, .533, .31), Vector3(.078, .104, .052), AQUA, Z, .4)
				k.orb(Vector3(.199 * s, .535, .364), Vector3(.032, .068, .017), INK)
				k.ball(Vector3(.064 * s, .436, .510), .022, INK)
				k.rod(Vector3(.071 * s, .361, .441), Vector3(.08 * s, .282, .471), .028, WHITE, .003)
				k.rod(Vector3(.213 * s, .571, .11), Vector3(.331 * s, .818, .099), .086, HONEY, .037, .13, 14)
				k.rod(Vector3(.321 * s, .788, .105), Vector3(.332 * s, .934, .056), .051, LEMON, .007, .21)
	k.flush(base)
	return base


static func _star(k: Kit, p: Vector3, r: float) -> void:
	k.ball(p, r * .52, LEMON, .66)
	for i in 5:
		k.rod(p, p + Vector3(0, r, 0).rotated(Vector3.BACK, i * TAU / 5.), r * .37, LEMON, .027 * r, .66)


static func patch(k: Kit, host: Node3D, cells: String) -> void:
	if not Outfit.valid(cells):
		return
	var base := k.node(host, Vector3(0, .348, -.349))
	base.rotation.y = PI
	k.block(Vector3.ZERO, Vector3(.302, .295, .052), Kit.DARK)
	k.block(Vector3(0, 0, .026), Vector3(.266, .266, .009), Kit.STEEL)
	for i in cells.length():
		var ink := int(cells[i])
		k.block(
			Vector3(i % 9 - 4, 4 - floori(float(i) / 9.), 1.24) * .028,
			Vector3(.027, .027, .01),
			Outfit.ink(Outfit.DYES[ink]),
			Vector3.ZERO,
			.45
		)
	k.flush(base)
