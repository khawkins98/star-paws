extends RefCounted

## Each location has a machine or creature to restore. The moving parts
## react to solutions at the individual stations, including on resume.
const Kit = preload("res://world/kit.gd")
const Ground = preload("res://world/ground.gd")
const Biome = preload("res://world/biome.gd")
const Z = Vector3.ZERO
const Y = Vector3.UP
const X = Vector3.RIGHT
const F = Vector3.BACK
const HALF = PI / 2.
const FACE = Vector3(HALF, 0, 0)
const CROSS = Vector3(0, 0, HALF)
const D = Kit.DARK
const I = Kit.INK
const S = Kit.STEEL
const W = Kit.SNOW
const H = Kit.HONEY
const L = Kit.LEMON
const C = Kit.ICE
const O = Kit.SKIN
const R = Color("eb3052")
const M = Color("ae4ddf")
const T = Color("25d2ac")
const BLUE = Color("246bf2")
const BRASS = Color("e68239")
const COPPER = Color("a54722")
const BROWN = Color("703655")
const IVORY = Color("ffedbc")
const GLOW = Color("ffdf73")
const PLUM = Color("582b84")

var k: Kit
var b: Biome
var geo: Ground
var root: Node3D
var moving: Array[Dictionary] = []
var elapsed := [0., 0., 0.]
var prop_rows: Array[Node3D] = []
var active := 0
var sizes: Array[float] = []
var boing: Array[float] = [0., 0., 0.]
var lit := 0


func bump(id: int) -> void:
	if not b.reduced:
		boing[id] = 1.


func tracks(p: Vector3) -> void:
	k.origin = Transform3D(Basis(Vector3.RIGHT, -HALF), p + Y * .05)
	k.paw(Z, 1.05, H, .89)
	k.origin = Transform3D.IDENTITY
	k.flush(root)


func part(host: Node3D, position: Vector3, mode: String, axis := Z, amount := 1., offset := 0.) -> Node3D:
	k.flush(host)
	var node := k.node(host, position)
	moving.append(
		{
			"node": node,
			"at": position,
			"mode": mode,
			"axis": axis,
			"stage": active,
			"amount": amount,
			"phase": offset
		}
	)
	return node


func stage_change(stage: int) -> void:
	lit = stage
	# Match the landing of the energy packet. Solved stations also work on
	# a restored walk, where the builder already set them to full power.
	for i in mini(3, stage):
		if elapsed[i] == 0.:
			elapsed[i] = .999 if b.reduced else -.31


func tick(dt: float, t: float, camera: Camera3D, hero: Vector3) -> void:
	for i in 3:
		if i < lit:
			elapsed[i] = minf(1., elapsed[i] + dt * 1.024)
		if boing[i] > 0.:
			boing[i] = maxf(0., boing[i] - dt * 1.72)
			var stretch := boing[i] * sin(boing[i] * PI * 3.) * .124
			prop_rows[i].scale = Vector3(1. - stretch * .51, 1. + stretch, 1. - stretch * .51) * sizes[i]
		var p := prop_rows[i].global_position
		var distance := camera.position.z - p.z
		var radius := 1.52 if i < 2 else 2.92
		var in_front := p.z < hero.z - .56 or Ground.sight(camera.position, hero, p, radius, 6.) > .07
		prop_rows[i].visible = distance > 3.32 and distance < 61. and in_front
	for entry in moving:
		var node: Node3D = entry.node
		var value: float = elapsed[entry.stage]
		var f := smoothstep(.02, .92, value)
		var p: Vector3 = entry.at
		var axis: Vector3 = entry.axis
		var amount: float = entry.amount
		var wave := sin(t * 2.35 + entry.phase)
		match entry.mode:
			"turn":
				if not b.reduced:
					node.rotation += axis * dt * (f * amount + .046)
				else:
					node.rotation = axis * f * .52
			"roll":
				node.rotation = axis * amount * f
			"ring":
				# The bell starts ringing on discovery and rests once the door opens.
				var swing := 1. - f if amount < 0. else f
				node.rotation.z = .41 * swing * sin(t * 8.)
			"fold":
				node.rotation = axis * amount * (1. - f)
			"circle":
				var phase: float = t * (.44 + f * 1.329) + entry.phase
				node.position = p + Vector3(cos(phase) * 1.604, .447 * sin(phase * 2.), sin(phase) * 1.476)
				node.rotation = Vector3(.163 * sin(phase), .446 * cos(phase), -.45 * cos(phase))
			"move":
				node.position = p + axis * f
			"lift":
				node.position = p + axis * (f + .075 * sin(f * PI * 2.)) + Y * .08 * wave
			"float":
				node.position = p + Y * .14 * wave + axis * f
				node.rotation.y = sin(t * 1.6 + entry.phase) * .38
			"reveal":
				node.visible = f > .017
				node.scale = Vector3.ONE * maxf(.005, amount * (f + .28 * sin(f * PI)))
			"roam":
				node.visible = f > .003
				node.position = p + axis * f + Y * .236 * wave + X * .154 * cos(t * 1.31 + entry.phase)
				node.scale = Vector3.ONE * maxf(.005, amount * f)
				node.rotation = Vector3(.124 * wave, sin(t * .9 + entry.phase) * .4, .156 * wave)
			"flap":
				node.rotation = axis * (sin(t * amount + entry.phase) * .548 + .159)
			"spin":
				node.rotation.y = sin(t * .72) * amount * f + f * .42
			"signal":
				node.visible = f > .01
				var size := .5 if b.reduced else fmod(t * .88 + entry.phase, 1.)
				node.scale = Vector3.ONE * (size + .4)
				node.position = p + axis * size
			"beam":
				node.visible = f > .08
				node.position = p + axis * (1. - f)
				node.scale = Vector3(maxf(.003, f), 1, 1)
			"moth":
				var theta: float = t * .751 + entry.phase
				node.position = p.lerp(axis, f) + Vector3(cos(theta) * .67, wave * .32, sin(theta) * .53)
				node.rotation = Vector3(.17 * sin(theta * 3.), sin(theta) * .42, cos(theta * 3.1) * .39)
				node.scale = Vector3.ONE * amount


func dial(p: Vector3, r: float, h: float, outer: Color, inner: Color) -> void:
	k.pipe(p, h, r, outer, -1, Z, 0., 20)
	k.pipe(p + Y * h * .48, h * .24, r * .88, inner, -1, Z, 0., 20)
	k.ring(p + Y * h * .59, r * .89, r * .037, GLOW, Z, .71, 24)


func base(size := 1.) -> void:
	k.shadow(Y * .05, 2.4 * size, 1.65 * size, .52)
	dial(Y * .234, 1.48 * size, .47, S, D)
	k.ring(Y * .139, 1.46 * size, .028, C, Z, .92)


func light(host: Node3D, p: Vector3, size: float, c: Color) -> void:
	var glow := part(host, p, "reveal")
	k.ball(Z, size, c, 1., 9)
	k.halo(Z, 3.8 * size, 3.8 * size, c, .62)
	k.flush(glow)


func gear(p: Vector3, radius: float, color: Color, n := 12) -> void:
	k.ring(p, radius * .758, radius * .144, color, FACE, .05, 28)
	k.pipe(p, .21 * radius, .254 * radius, D, -1, FACE)
	k.pipe(p + F * .094 * radius, .05 * radius, .164 * radius, H, -1, FACE)
	for i in n:
		var a := TAU * i / n
		var edge := Vector3(cos(a), sin(a), 0) * radius
		k.block(p + edge * .91, Vector3(.221, .219, .211) * radius, color, Vector3(0, 0, a))
		if i % 2 == 0:
			k.rod(p + edge * .167, p + edge * .776, .057 * radius, color)


func charger(host: Node3D) -> void:
	base()
	for x: float in [-1., 1.]:
		var foot := Vector3(x * .943, .426, -.3)
		k.pipe(foot + Y * 1.174, 2.33, .429, W)
		k.pipe(foot + Y * 1.18, 1.746, .481, D)
		k.ring(foot + Y * 1.921, .471, .042, H)
		k.ball(foot + Y * 2.23, .312, S)
		for i in 4:
			k.orb(foot + Vector3(0, .622 + .369 * i, .45), Vector3(.26, .143, .06), S)
		var bars := part(host, foot, "reveal")
		for i in 4:
			k.orb(Vector3(0, .622 + .369 * i, .48), Vector3(.26, .143, .07), C, Z, 1.)
		k.halo(Y * 1.12 + F * .55, .841, 1.819, C, .39)
		k.flush(bars)
	k.pipe(Y * .991, 1.24, .249, b.accent)
	k.ring(Y * 1.61, .574, .068, H)
	var charge := part(host, Y * 2.24, "lift", Y * .948)
	geo.gem(Y * -.547, .959, b.accent)
	k.flush(charge)


func dish(host: Node3D) -> void:
	base()
	k.pipe(Y * 1.226, 1.639, .616, Kit.BLUE, .331)
	k.ring(Y * 1.137, .476, .061, W)
	k.pipe(Y * 2.037, .156, .644, S)
	var head := part(host, Y * 2.079, "spin", Z, .894)
	k.origin = Transform3D(Basis(X, .736), Z)
	k.pipe(Y * .388, .785, .493, W, 1.62)
	k.pipe(Y * .796, .02, 1.532, SKIN_DISH)
	k.ring(Y * .812, 1.543, .121, H)
	for i in 3:
		var p := Vector3(cos(i * TAU / 3.), 0, sin(i * TAU / 3.)) * 1.394 + Y * .816
		k.rod(p, Y * 1.677, .037, S)
	k.pipe(Y * 1.202, .804, .062, D)
	k.ball(Y * 1.651, .144, C, .92)
	k.origin = Transform3D.IDENTITY
	k.flush(head)
	for i in 2:
		var beam := part(head, Vector3(0, 1.304, 1.194), "signal", Vector3(0, .9, .788), 1., i * .5)
		k.ring(Z, .469, .026, C, Vector3(.736, 0, 0), 1.)
		k.flush(beam)


const SKIN_DISH = Color("758ad6")


func rescue(host: Node3D, c: Color) -> void:
	base(1.37)
	for x: float in [-1., 1.]:
		k.rod(Vector3(x * .895, .388, 0), Vector3(x * 1.617, 2., 0), .296, S, .23)
		k.ball(Vector3(x * 1.61, 2., 0), .318, Kit.BLUE)
	k.ring(Y * 2.61, 1.727, .141, D, FACE, 0., 48)
	k.ring(Y * 2.61, 1.88, .048, H, FACE, .47, 48)
	var circle := part(host, Y * 2.61, "turn", F, 1.44)
	for i in 10:
		var a := i * TAU / 10.
		k.ball(Vector3(cos(a), sin(a), .141) * 1.732, .124, b.accent, .66, 9)
	k.flush(circle)
	var glow := part(host, Y * 2.61, "reveal")
	k.ring(Z, 1.576, .085, L, FACE, 1., 44)
	k.halo(Z, 2.912, 2.912, c, .53)
	k.flush(glow)
	var star := part(host, Y * 2.628, "float", Vector3(.17, .52, 1.62))
	star_friend(c)
	k.flush(star)


func star_friend(c: Color) -> void:
	k.orb(Z, Vector3(.64, .637, .386), c, Z, .27, 20)
	for a in 5:
		var theta := a * TAU / 5.
		var axis := Vector3(sin(theta), cos(theta), 0)
		k.rod(axis * .365, axis * .946, .382, c, .149, .27, 12)
		k.ball(axis * .93, .151, c, .29)
	for x: float in [-1., 1.]:
		k.orb(Vector3(x * .219, .056, .357), Vector3(.079, .139, .058), I)
		k.ball(Vector3(x * .215, .111, .409), .024, W, 1.)
		k.orb(Vector3(x * .367, -.098, .298), Vector3(.097, .058, .039), R)
		k.rod(Vector3(x * .092, -.088, .388), Vector3(0, -.139, .387), .024, D)
	k.halo(Z, 1.448, 1.448, c, .447)


func crate(p: Vector3, c: Color) -> void:
	k.block(p, Vector3.ONE * 1.03, c)
	for x: float in [-1., 1.]:
		k.block(p + X * .382 * x, Vector3(.101, 1.076, 1.076), D)
		k.block(p + Y * .382 * x, Vector3(1.076, .101, 1.076), S)
	k.paw(p + F * .518, 1.07, IVORY)


func crate_stack(host: Node3D) -> void:
	k.shadow(Y * .042, 2.52, 1.49)
	for i in 3:
		for j in i + 1:
			crate(Vector3((i - 1) * 1.12, .513 + j * 1.087, 0), [BLUE, T, R][(j + i) % 3])
	var gift := part(host, Y * 2.821, "lift", Y * 1.22)
	crate(Z, H)
	k.flush(gift)


func crane(host: Node3D) -> void:
	base()
	k.rod(Y * .41 - X * .95, Y * 3.86 - X * .95, .326, H, .262)
	k.rod(Y * 2.53 - X * .95, Y * 3.89 + X * .845, .133, D)
	k.block(Vector3(-.92, 2.083, 0), Vector3(.924, .914, .992), W)
	k.block(Vector3(-.92, 2.166, 0), Vector3(.975, .569, 1.083), D)
	k.block(Y * 3.85, Vector3(3.47, .397, .583), H)
	k.ring(Y * 3.85 + X * 1.513, .358, .084, D, FACE)
	for j in 5:
		k.block(Vector3(-.424 + .271 * j, 3.85, .29), Vector3(.126, .344, .05), D, Vector3(0, 0, -.344))
	k.rod(Vector3(1.486, 3.852, .124), Vector3(1.486, 2.616, .124), .029, D)
	var hoist := part(host, Vector3(1.486, .661, .124), "lift", Y * 1.46)
	crate(Z, [R, BLUE, T][b.leg])
	k.rod(Y * .5, Y * 2.017, .026, S)
	k.ring(Y * .681, .129, .034, H, FACE)
	k.flush(hoist)


func stall(host: Node3D) -> void:
	k.shadow(Y * .05, 3.482, 2.016)
	k.block(Y * .641, Vector3(3.621, 1.216, 1.41), BROWN)
	k.block(Y * 1.301, Vector3(3.944, .163, 1.644), IVORY)
	for x: float in [-1., 1.]:
		k.block(Vector3(x * 1.68, 1.94, 0), Vector3(.163, 2.879, .163), H)
	for j in 9:
		var p := X * ((j - 4) * .43)
		var cloth := IVORY if j % 2 else [R, T, M][active] as Color
		k.block(p + Y * .684 + F * .718, Vector3(.418, 1.038, .029), cloth)
		k.block(p + Y * 3.154, Vector3(.424, .18, 2.08), cloth, Vector3(.301, 0, 0))
		k.orb(p + Y * 2.758 + F * .974, Vector3(.226, .251, .179), cloth)
	for i in 4:
		var p := X * (i * .846 - 1.228) + Y * 1.492
		k.orb(p, Vector3(.418, .122, .415), W)
		k.orb(p + Y * .184, Vector3(.319, .198, .32), H)
		k.orb(p + Y * .229, Vector3(.314, .191, .317), IVORY)
		k.ball(p + Y * .431, .093, R)
	var signplate := part(host, Y * 3.582, "lift", Y * .482)
	k.orb(Z, Vector3(.967, .639, .202), H)
	k.orb(F * .062, Vector3(.883, .579, .201), BROWN)
	k.paw(F * .282, 2.512, IVORY)
	k.flush(signplate)


func clock_face(host: Node3D) -> void:
	base()
	k.pipe(Y * 1.26, 1.782, .424, D, .286)
	var face := Y * 2.643
	k.pipe(face, .436, 1.26, BRASS, -1, FACE, 0., 32)
	k.pipe(face + F * .228, .041, 1.097, IVORY, -1, FACE, 0., 32)
	k.ring(face + F * .241, 1.13, .061, H, FACE)
	for j in 12:
		var angle := j * TAU / 12.
		var axis := Vector3(sin(angle), cos(angle), 0)
		k.rod(face + F * .281 + axis * .864, face + F * .281 + axis * .986, .029, D)
	var clock_hand := part(host, face + F * .327, "roll", -F, TAU * 1.5)
	k.rod(Z, Y * .794, .059, R, .027)
	k.flush(clock_hand)
	clock_hand = part(host, face + F * .362, "roll", -F, TAU * .125)
	k.rod(Z, X * .436, .094, D, .067)
	k.ball(Z, .105, H)
	k.flush(clock_hand)


func signals(host: Node3D) -> void:
	base()
	k.pipe(Y * 1.84, 2.967, .272, D, .216)
	k.block(Y * 2.814, Vector3(1.392, 2.626, .644), S)
	for i in 3:
		var p := Vector3(0, 1.973 + .79 * i, .518)
		k.pipe(p, .242, .383, D, -1, FACE)
		light(host, p + F * .114, .266, [GLOW, H, T][i])


func engine(host: Node3D) -> void:
	k.shadow(Y * .053, 3.826, 1.669, .62)
	for x: float in [-1., 1.]:
		k.block(Y * .103 + F * .71 * x, Vector3(8.164, .124, .198), S)
	var train := part(host, Y * .191, "move", X * 1.644)
	k.block(Y * .796, Vector3(5.58, .377, 1.79), D)
	k.pipe(Vector3(.784, 1.676, 0), 3.248, .829, R, -1, CROSS)
	k.pipe(Vector3(2.45, 1.676, 0), .228, .889, H, -1, CROSS)
	k.block(Vector3(-1.701, 1.96, 0), Vector3(1.892, 2.171, 1.693), BLUE)
	k.block(Vector3(-1.701, 2.371, 0), Vector3(1.942, .973, 1.746), D)
	k.block(Vector3(-1.701, 3.17, 0), Vector3(2.231, .194, 2.241), R)
	k.pipe(Vector3(1.71, 2.761, 0), .852, .278, D, .451)
	k.pipe(Vector3(1.71, 3.142, 0), .183, .467, H)
	k.flush(train)
	for j in 4:
		var wheel_node := part(train, Vector3(j * 1.33 - 2.04, .533, .854), "roll", -F, 3.08)
		k.pipe(Z, .278, .538, S, -1, FACE)
		k.ring(F * .154, .461, .046, H, FACE)
		k.block(F * .167, Vector3(.865, .103, .106), R)
		k.flush(wheel_node)
	for i in 3:
		var steam := part(train, Vector3(1.71, 3.264, 0), "signal", Vector3(-1.2, 1.91, .163), 1., i / 3.)
		k.ball(Z, .32, W, .53, 8)
		k.flush(steam)


func _aerial(host: Node3D) -> void:
	base()
	for x: float in [-1., 1.]:
		k.rod(Vector3(x * .963, .339, 0), Y * 4.628, .121, S, .078)
		for j in 4:
			var y := .518 + j * .874
			k.rod(
				Vector3(.916 * x * (1. - j * .211), y, 0),
				Vector3(-.717 * x * (1. - j * .243), y + .874, 0),
				.044,
				BRASS
			)
	k.pipe(Y * 4.82, .972, .091, W)
	k.ball(Y * 5.33, .217, R)
	light(host, Y * 5.33, .231, GLOW)
	for i in 3:
		var waves := part(host, Y * 5.33, "signal", Y * .34, 1., i / 3.)
		k.ring(Z, 1.08, .039, C, Vector3(.11, 0, 0), .91)
		k.flush(waves)


func radio(host: Node3D) -> void:
	_aerial(host)
	k.block(Y * 1.394, Vector3(2.396, 1.421, .922), BLUE)
	k.block(Y * 1.398 + F * .451, Vector3(2.068, 1.138, .118), D)
	k.paw(Y * 1.397 + F * .524 - X * .481, 2.26, C, .92)
	for i in 4:
		k.block(
			Vector3(.172 + i * .208, 1.46, .521),
			Vector3(.091, .24 + .439 * absf(sin(i * 1.25)), .079),
			C,
			Z,
			.94
		)


## Find the lit bell at the end of the trail, then help it speak on the next visit.
func tower_door(host: Node3D, opens: bool) -> void:
	_aerial(host)
	k.block(Y * 1.65, Vector3(3.21, 2.26, 1.36), D)
	k.block(Y * 2.83, Vector3(3.42, .24, 1.66), BLUE)
	k.block(Vector3(-.69, .62, .83), Vector3(1.81, .21, 1.03), W)
	k.block(Vector3(-.69, .36, 1.42), Vector3(1.97, .27, .61), S)
	k.block(Vector3(-.69, 1.68, .69), Vector3(1.55, 2., .1), IVORY, Z, .65)
	k.block(Vector3(-.69, 1.68, .748), Vector3(1.34, 1.83, .032), BLUE)
	k.paw(Vector3(-.69, 1.93, .775), 2.07, C, 1.)
	var hinge := part(host, Vector3(-1.38, 1.68, .87), "roll", -Y, 1.71 if opens else 0.)
	k.block(X * .69, Vector3(1.38, 1.86, .16), R)
	k.paw(Vector3(.69, .29, .1), 1.97, IVORY)
	k.ball(Vector3(1.12, -.23, .13), .141, H)
	k.flush(hinge)
	var bell := part(host, Vector3(.82, 2.42, 1.1), "ring", Z, -1. if opens else 1.)
	k.ball(Z, .146, BRASS)
	k.ball(-Y * .446, .4, H)
	k.pipe(-Y * .642, .49, .505, H, .371)
	k.pipe(-Y * .884, .122, .571, L)
	k.ball(-Y * 1.073, .173, R)
	k.flush(bell)
	var shine := k.node(bell) if opens else part(bell, Z, "reveal")
	k.halo(-Y * .58, 1.04, 1.06, L, .88)
	for x: float in [-1., 1.]:
		for i in 2:
			var ray := Vector3(x, .41 - i * .79, 0)
			k.rod(ray * .56 - Y * .45, ray * .83 - Y * .45, .05, L, .031, 1.)
	k.flush(shine)


func crystal_lock(host: Node3D) -> void:
	base()
	for i in 5:
		geo.gem(Vector3(.637 * i - 1.272, .428, 0), .876 + sin(i * .779) * 1.414, C if i % 2 else M)
	light(host, Y * 3.836, .158, Kit.LEMON)


func cave(host: Node3D) -> void:
	k.shadow(Y * .049, 4.028, 2.161)
	k.orb(Y * 1.824 - F * .48, Vector3(2.08, 2.366, .64), I)
	for i in 12:
		var a := i * PI / 11.
		var p := Vector3(cos(a) * 2.21, 1.642 + sin(a) * 2.35, 0)
		k.orb(
			p, Vector3(.731, .751, .91), b.rock.lightened(.05 * (i % 3)), Vector3(.18, .218 * i, .277), 0., 7
		)
		if i % 3 == 0:
			geo.gem(p + F * .43, 1.06, b.accent)
	for x: float in [-1., 1.]:
		k.pipe(X * 2.21 * x + Y * .891, 1.774, .872, b.rock, .679)
		var panel := part(host, X * x * .853 + Y * 1.743 + F * .18, "move", X * x * 1.579)
		k.block(Z, Vector3(1.709, 3.351, .294), PLUM)
		for i in 3:
			k.block(Y * (i - 1) * 1.224 + F * .174, Vector3(1.694, .171, .118), H)
		k.ball(F * .203 - X * x * .631, .148, H)
		k.flush(panel)
	if b.leg < 2:
		light(host, Y * 2.319, .248, L)
		return
	var flick := part(host, Y * 1.914 + F * .231, "roam", F * 1.54, 1.06)
	dragon(flick, Color("5becba"), Color("127ecd"))


func dragon_family(host: Node3D) -> void:
	base(1.8)
	var small := part(host, Y * 1.638 + F * 1.02, "float", Y * .339)
	dragon(small, Color("5becba"), Color("127ecd"))
	for x: float in [-1., 1.]:
		var friend := part(
			host, Vector3(x * 3.772, 4.469, 0), "roam", Vector3(-x * 2.467, -2.241, 0), 1.25, x * 2.
		)
		dragon(friend, Color("67dafe") if x > 0 else Color("98a0ff"), PLUM)


func dragon(host: Node3D, c: Color, fin: Color) -> void:
	k.orb(-Y * .341, Vector3(.545, .669, .41), c)
	k.orb(-Y * .38 + F * .158, Vector3(.361, .597, .358), IVORY)
	k.orb(Y * .406, Vector3(.75, .612, .572), c, Z, 0., 18)
	k.orb(Y * .181 + F * .523, Vector3(.447, .219, .292), c.lightened(.312))
	for x: float in [-1., 1.]:
		k.rod(Vector3(x * .412, .739, 0), Vector3(x * .593, 1.244, -.125), .182, H, .009)
		k.orb(Vector3(x * .328, .441, .503), Vector3(.139, .201, .078), I)
		k.ball(Vector3(x * .293, .514, .571), .046, W, 1.)
		k.ball(Vector3(x * .129, .241, .791), .034, D)
		k.orb(Vector3(x * .467, -.336, .14), Vector3(.144, .29, .221), c, Vector3(-.45, 0, x * .111))
		k.ball(Vector3(x * .271, -.817, .187), .207, c)
	k.flush(host)
	for x: float in [-1., 1.]:
		var fin_node := part(host, Vector3(x * .411, -.097, -.211), "flap", Y * x, 4.24)
		for j in 3:
			var d := Vector3(x * (.683 - j * .134), .228 - j * .175, 0)
			k.orb(
				d,
				Vector3(.602 - j * .071, .173, .088),
				fin.lightened(.084 * j),
				Vector3(0, 0, x * (.49 - j * .23))
			)
		k.flush(fin_node)


func wheel(host: Node3D) -> void:
	k.shadow(Y * .044, 3.319, 1.561)
	k.block(Y * .187, Vector3(4.79, .339, 1.728), BROWN)
	k.block(Y * .359, Vector3(4.614, .056, 1.467), b.accent)
	for x: float in [-1., 1.]:
		k.rod(X * x * 1.963 + Y * .212, Y * 2.186, .167, BROWN)
		k.pipe(X * x * 2.04 + Y * .762, 1.558, .182, BRASS)
		k.ring(X * x * 2.04 + Y * 1.468, .169, .031, H)
	var rotor := part(host, Y * 2.231 + F * .169, "turn", -F, 1.789)
	k.ring(Z, 1.37, .132, BRASS, FACE)
	k.ring(Z, 1.637, .079, H, FACE)
	k.pipe(Z, .81, .43, BRASS, -1, FACE)
	k.ball(F * .452, .25, H)
	for i in 12:
		var a := TAU * i / 12.
		var axis := Vector3(cos(a), sin(a), 0)
		if i % 2 == 0:
			k.rod(Z, axis * 1.36, .097, BROWN)
			k.block(axis * 1.559, Vector3(.453, .639, .592), COPPER, F * a)
		k.ball(axis * 1.371 + F * .133, .084, C, .721)
	k.flush(rotor)


func gears(host: Node3D) -> void:
	base(1.71)
	for i in 3:
		var dims := [1.32, .81, .544]
		var p := [Vector3(-.72, 2., 0), Vector3(1.179, 2.571, .163), Vector3(.959, 1.328, .24)][i] as Vector3
		k.rod(p - Y * .071, Vector3(p.x, .083, -.663), .142, PLUM)
		var moving_gear := part(host, p, "turn", F, [1.187, -2., 2.879][i])
		gear(Z, dims[i], [H, BRASS, GLOW][i])
		k.flush(moving_gear)
		light(moving_gear, F * .296, .104, C)
	var spray := part(host, Y * 1.311 - F * .828, "reveal")
	for j in 4:
		k.rod(
			X * (j - 1.534) * .579, Vector3(1.26 * (j - 1.45), 2.512 + sin(j) * .764, 0), .052, C, .021, .943
		)
	k.flush(spray)


func beacon(host: Node3D) -> void:
	base(1.54)
	for j in 6:
		var r := 1. - j * .081
		k.pipe(Y * (.866 + j * .767), .767, r, R if j % 2 == 0 else W, r - .08)
		if j % 2:
			k.orb(Vector3(.144, .866 + j * .767, r - .034), Vector3(.118, .182, .098), D)
	k.pipe(Y * 5.149, .201, 1.063, S)
	k.ring(Y * 5.368, .986, .05, BRASS)
	k.pipe(Y * 5.692, 1.033, .579, Color("3ab1d9"))
	k.pipe(Y * 6.491, .643, .976, R, .16)
	for i in 4:
		k.pipe(Y * 5.701 + geo.turn(i * HALF) * .623, 1.151, .053, D)
	k.ball(Y * 6.911, .156, H)
	var head := part(host, Y * 5.669, "spin", Z, .854)
	light(head, F * .62, .283, L)
	var rays := part(head, F * .744, "reveal")
	for i in 3:
		k.rod(Z, Vector3(-2.51, .163 - .496 * i, 1.83), .071, GLOW, .012, .872)
		k.halo(Vector3(-2.16, -.366, 1.7), 1.216, .638, GLOW, .174)
	k.flush(rays)
	if b.leg != 2:
		return
	var boat := part(host, Vector3(-3.438, .863, 1.7), "roam", Vector3(2.162, .568, .838), .923)
	k.pipe(Z, .358, .482, W, .761, Z, 0., 5)
	for x: float in [-1., 1.]:
		k.rod(X * .344 * x, Vector3(x * 1.13, .428, 0), .347, W, .006, .326, 4)
		k.rod(Y * .146, Y * 1.032 + X * .167 * x, .418, W, .004, .237, 4)
	k.orb(F * .329 + Y * .211, Vector3(.131, .218, .048), T, Vector3(.149, 0, -.469))
	k.flush(boat)


func bookcase(host: Node3D) -> void:
	k.shadow(Y * .039, 2.621, 1.526)
	k.block(Y * 1.759, Vector3(3.517, 3.501, .311), BROWN)
	for i in 4:
		k.block(Y * (.203 + i * 1.068) + F * .324, Vector3(3.821, .164, .911), BRASS)
	for x: float in [-1., 1.]:
		k.block(X * x * 1.743 + Y * 1.816 + F * .342, Vector3(.161, 3.384, .933), BROWN)
		k.ball(X * x * 1.743 + Y * 3.67 + F * .354, .158, H)
	for i in 3:
		for j in 8:
			var h := .718 + sin(j * 3.545 + i) * .12
			var p := Vector3((j - 3.5) * .394, .292 + h * .5 + i * 1.068, .428)
			k.block(p, Vector3(.333, h, .548), [T, R, BLUE, PURPLE, H][(i + j) % 5])
			k.block(p + Y * .07, Vector3(.191, .054, .591), IVORY)
	var signplate := part(host, Y * 3.824, "lift", Y * .417)
	k.orb(Z, Vector3(.768, .47, .191), BROWN)
	k.paw(F * .188, 1.975, H)
	k.flush(signplate)


const PURPLE = Color("7f43d4")


func wing_book(host: Node3D, c: Color) -> void:
	for x: float in [-1., 1.]:
		k.block(Vector3(x * .378, .06, 0), Vector3(.772, .151, .981), c, Vector3(.257, .021, -x * .217))
		k.block(
			Vector3(x * .372, .169, .03), Vector3(.727, .129, .892), IVORY, Vector3(.257, .021, -x * .217)
		)
		for j in 4:
			k.block(
				Vector3(x * .372, .306 - j * .043, -.232 + j * .171),
				Vector3(.571, .016, .034),
				c,
				Vector3(.257, .021, -x * .217)
			)
	k.pipe(Z, 1.017, .137, c, -1, Vector3(HALF + .257, 0, 0))
	k.flush(host)
	for x: float in [-1., 1.]:
		var wing := part(host, X * x * .723, "flap", F * x, 6.34)
		for j in 4:
			var at := Vector3((.384 - .054 * j) * x, .272 - .076 * j, j * .187 - .218)
			k.orb(at, Vector3(.439 - .056 * j, .075, .121), W, Vector3(0, 0, x * (.644 - .13 * j)))
		k.flush(wing)


func nest(host: Node3D) -> void:
	k.shadow(Y * .041, 2.61, 1.52)
	var p := Y * 2.369
	k.rod(Z, p, .811, BROWN, .38)
	for x: float in [-1., 1.]:
		k.rod(Y * .94, Vector3(1.812 * x, 2.773, 0), .338, BROWN, .144)
		k.orb(Vector3(1.814 * x, 2.61, 0), Vector3(1.39, .754, 1.38), b.leaf, Z, 0., 9)
	for j in 4:
		k.ring(p + Y * .119 * j, .952 + .1 * j, .128, BRASS, Vector3(.047 * sin(j), 0, .054 * cos(j)))
	if b.id == 17:
		for i in 3:
			var guest := part(host, p + Y * 1.211 + X * (i - 1) * .719, "roam", -Y * .491, 1., i * 1.672)
			moth(guest)
		return
	var drop := b.id == 12 and b.leg == 1 and active == 2
	var book := part(host, p + Y * .668, "float", Vector3(.031, -2.146 if drop else .887, 2.151))
	wing_book(book, BLUE)


func ink_river(host: Node3D) -> void:
	var violet := Color("9621e7")
	k.orb(Y * .131, Vector3(4.02, .354, 1.916), violet, Z, .21, 24)
	for j in 9:
		var p := Vector3((j - 4) * .771, .479, .341 * sin(j * 2.34))
		k.orb(p, Vector3(.556, .026, .057), M, Z, .48, 7)
		k.orb(p + F * .252, Vector3(.313, .026, .027), Color("bf79ff"), Z, .68, 7)
	for x: float in [-1., 1.]:
		k.pipe(Vector3(x * 3.16, 1.849, 0), 3.774, .147, BROWN)
		k.ring(Vector3(x * 3.16, 3.563, 0), .143, .053, H)
	var net := part(host, Y * .456, "lift", Y * 2.04)
	for i in 11:
		k.rod(Vector3((i - 5) * .57, 0, -.81), Vector3((i - 5) * .57, 0, .81), .024, IVORY)
	for j in 5:
		k.rod(Vector3(-3.17, 0, (j - 2) * .374), Vector3(3.17, 0, (j - 2) * .374), .031, IVORY)
	for x: float in [-1., 1.]:
		k.block(Vector3(x * 1.23, .071, -.22), Vector3(.991, .091, 1.111), W, Vector3(.1, x * .31, .07))
	k.flush(net)
	var book := part(host, Y * 1.784, "float", Y * 1.749)
	wing_book(book, R)


func observatory(host: Node3D) -> void:
	base(1.719)
	k.pipe(Y * 1.42, 2., 1.773, BLUE)
	k.orb(Y * 2.479, Vector3(1.96, 1.727, 1.96), PLUM)
	for i in 8:
		var p := geo.turn(i * PI / 4.)
		k.orb(p * 1.741 + Y * 1.573, Vector3(.357, .664, .357), D)
		k.orb(p * 1.842 + Y * 1.573, Vector3(.292, .505, .292), GLOW, Z, .886)
	k.ring(Y * 2.532, 1.949, .118, H)
	k.ring(Y * 3.746, 1.379, .107, BRASS)
	var lens := part(host, Y * 3.147, "spin", Z, .672)
	var end := Vector3(-1.93, 2.26, 1.68)
	k.rod(Z, end, .426, S, .625)
	k.rod(end * .816, end, .671, H)
	k.rod(end, end * 1.072, .548, C)
	k.flush(lens)
	var keeper := part(host, Vector3(1.439, 1.737, 1.856), "float", Vector3(-1.06, .912, 1.07))
	wick(keeper)


func wick(host: Node3D) -> void:
	k.orb(Y * .251, Vector3(.763, .663, .67), BRASS)
	k.orb(Y * .296 + F * .437, Vector3(.614, .487, .336), I)
	k.pipe(-Y * .492, .639, .358, COPPER, .446)
	k.ring(-Y * .771, .353, .078, H)
	k.rod(Y * .866, Y * 1.308, .061, D)
	k.orb(Y * 1.48 + X * .119, Vector3(.16, .33, .13), T, Vector3(0, 0, -.641))
	for x: float in [-1., 1.]:
		k.orb(Vector3(x * .726, .272, 0), Vector3(.131, .258, .148), H)
		k.orb(Vector3(x * .212, .342, .734), Vector3(.083, .136, .047), L, Z, 1.)
		k.ball(Vector3(x * .523, -.431, .142), .177, BRASS)
		k.rod(Vector3(0, .134, .747), Vector3(x * .098, .162, .741), .018, H)
	k.flush(host)


func lamp(host: Node3D) -> void:
	for x: float in [-1., 1.]:
		k.pipe(Y * x * .731, .165, .673, BRASS, .633)
		for z: float in [-1., 1.]:
			k.rod(Vector3(.392 * x, -.724, .391 * z), Vector3(.448 * x, .698, .436 * z), .062, D)
	k.pipe(Y * .938, .36, .606, H, .221)
	k.ring(Y * 1.317, .198, .056, D, FACE)
	k.orb(Z, Vector3(.488, .632, .489), Color("fc8924"), Z, .489)
	var inside := part(host, Z, "reveal")
	k.orb(Z, Vector3(.514, .686, .514), GLOW, Z, .892)
	k.halo(F * .44, 1.135, 1.328, H, .487)
	k.flush(inside)


func forge(host: Node3D) -> void:
	base(1.56)
	k.pipe(Y * .786, .69, 1.273, COPPER, 1.121)
	k.ring(Y * 1.135, 1.199, .091, H)
	for i in 8:
		var p := geo.turn(i * PI / 4.) * 1.686
		k.rod(p + Y * .241, p * 1.346 + Y * 1.39, .207, BRASS, .045)
		k.ball(p * 1.346 + Y * 1.392, .127, H)
	if b.leg == 0:
		var frame := part(host, Y * 1.211, "reveal")
		dial(Y * .362, .791, .756, H, D)
		k.flush(frame)
	elif b.leg == 1:
		var struts := part(host, Y * 1.179, "reveal")
		for i in 4:
			var foot := geo.turn(i * PI * .5 + .769) * .717
			k.rod(foot, foot + Y * 1.83, .106, BRASS)
		k.ring(Y * 1.849, .749, .137, H)
		k.flush(struts)
	else:
		var lantern := part(host, Y * 2.342, "float", Y * 1.279)
		lamp(lantern)


func mirror(host: Node3D) -> void:
	base(1.52)
	for x: float in [-1., 1.]:
		k.pipe(Vector3(x * 1.699, 1.436, 0), 2.336, .146, S)
		k.ball(Vector3(x * 1.699, 2.619, 0), .249, H)
	var plate := part(host, Y * 2.622, "spin", Z, .52)
	k.pipe(Z, .258, 1.482, BLUE, -1, FACE, 0., 8)
	k.pipe(F * .149, .063, 1.367, Color("82ddff"), -1, FACE, .47, 8)
	k.ring(Z, 1.489, .098, H, FACE, .381, 8)
	for x: float in [-1., 1.]:
		k.rod(Vector3(-.481 + x * .346, -1., .181), Vector3(.421 + x * .346, .925, .181), .061, W, .081, .732)
	k.flush(plate)
	var glint := part(plate, F * .221, "reveal")
	k.halo(Z, 2.057, 2.19, L, .569)
	k.rod(Z, Vector3(3.17, 1.317, .854), .076, L, .018, 1.)

	k.flush(glint)


func gate(host: Node3D) -> void:
	base(1.984)
	k.ring(Y * 3.132, 2.86, .239, D, FACE, .0, 48)
	k.ring(Y * 3.132, 3.083, .116, H, FACE, .36, 48)
	for i in 13:
		var a := i * TAU / 13.
		k.ball(Vector3(2.883 * cos(a), 3.132 + 2.883 * sin(a), .18), .164, b.accent, .915)
	var constellation := part(host, Y * 3.402, "reveal")
	if b.leg == 2:
		k.paw(Z, 7.193, W, 1.)
	k.ring(Z, 2.628, .104, C, FACE, 1., 48)
	k.halo(Z, 3.484, 3.484, C, .39)
	k.flush(constellation)
	if b.leg == 0:
		var flick := part(host, Y * 3.007, "roam", Vector3(.077, -.192, 2.067), 1.48)
		dragon(flick, Color("5becba"), Color("127ecd"))
		return
	for i in 8:
		var a := i * TAU / 8.
		var p := Vector3(cos(a) * 4.648, 3.562 + sin(a) * 2.726, 2.)
		var to := Vector3(cos(a + .623) * 2.21, 3.172 + sin(a + .623) * 1.868, 1.641)
		var flyer := part(host, p, "moth", to, .66 + i * .029, a)
		moth(flyer)


func moth(host: Node3D) -> void:
	k.orb(Z, Vector3(.109, .277, .118), PLUM)
	k.ball(Y * .178, .127, IVORY)
	k.halo(Z, .877, .871, C, .421)
	for x: float in [-1., 1.]:
		k.rod(Y * .225, Vector3(x * .183, .414, 0), .014, W)
		k.ball(Vector3(x * .183, .414, 0), .029, H)
	k.flush(host)
	for x: float in [-1., 1.]:
		var wing := part(host, Z, "flap", Y * x, 7.617)
		k.orb(Vector3(.286 * x, .193, 0), Vector3(.225, .432, .051), W, Vector3(0, 0, -.851 * x), .672, 9)
		k.orb(Vector3(.294 * x, -.139, 0), Vector3(.193, .288, .061), C, Vector3(0, 0, .627 * x), .738, 9)
		k.orb(
			Vector3(.328 * x, .221, .042), Vector3(.121, .24, .036), BLUE, Vector3(0, 0, -.851 * x), .463, 9
		)
		k.flush(wing)
