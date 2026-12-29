extends Node3D
## Pip's zero yaw looks towards +Z. Articulated limbs, soft scarf and tail.
const Kit = preload("res://world/kit.gd")
const N = Kit.DARK
const I = Kit.INK
const S = Kit.STEEL
const W = Kit.SNOW
const C = Kit.ICE
const O = Kit.SKIN
const H = Kit.HONEY
const A = Color("ea4b12")
const T = Color("ffe6bf")
const M = Color("ffc268")
const R = Color("ee1234")
const B = Color("a4073a")
const SKY = Color("1b7abe")
const Z = Vector3.ZERO
const HALF = PI * .5

var k: Kit
var torso: Node3D
var head: Node3D
var eyes: Node3D
var bit: Node3D
var boots: Array[Node3D] = []
var legs: Array[Node3D] = []
var arms: Array[Node3D] = []
var tail: ShaderMaterial
var ribbons: Array[ShaderMaterial] = []
var wings: Array[Node3D] = []
var trails: Array[Trail3D] = []
var fixed := false
var phase := 0.
var stride := 0.
var wind := 0.
var glide := 0.
var bounce := 0.
var wave := 0.

const Wardrobe := preload("res://locker/wardrobe.gd")
const Hats := preload("res://locker/hats.gd")
var suit_colour := W
var accent := SKY
var hat: Node3D
var propeller: Node3D


func assemble(kit: Kit, still := false, outfit: Dictionary = {}) -> void:
	k = kit
	fixed = still
	var tone := Wardrobe._number(outfit, "tone", Wardrobe.SUITS.size() - 1)
	suit_colour = Wardrobe.ink(Wardrobe.SUITS[tone])
	accent = Wardrobe.ink(Wardrobe.ACCENTS[tone])
	torso = k.node(self)
	head = k.node(torso, Vector3(0, .915, 0))
	fox()
	suit()
	hat = Hats.make(k, head, Wardrobe._number(outfit, "hat", Wardrobe.HATS.size() - 1))
	propeller = hat.get_node_or_null("Blades")
	Hats.patch(k, torso, Wardrobe.equipped(outfit))
	for sign_x: float in [-1., 1.]:
		limbs(sign_x)
	tail = sweep(Vector3(0, .069, -.183), 0.)
	for i in 2:
		ribbons.append(sweep(Vector3(.173, .539, -.208), 1. + i))
	bit = k.node(self)
	droid()
	pose(0, 0, 0, false, false, 0.)


func fox() -> void:
	k.orb(Z, Vector3(.51, .438, .461), O, Z, 0., 26)
	k.orb(Vector3(0, -.076, .039), Vector3(.555, .338, .43), O, Z, 0., 24)
	k.orb(Vector3(0, -.211, .115), Vector3(.437, .238, .354), T, Z, 0., 22)
	# Headset arch and rear logo.
	k.ring(Vector3(0, -.014, -.085), .484, .045, N, Vector3(HALF, 0., 0.), 0., 42)
	k.ring(Vector3(0, -.014, -.1), .519, .013, accent, Vector3(HALF, 0., 0.))
	for sign_x: float in [-1., 1.]:
		var x := sign_x
		var root := Vector3(x * .281, .212, -.028)
		var tip := Vector3(x * .51, .69, -.042)
		var ear := Vector3(x * .461, .58, -.036)
		k.rod(root, tip, .231, I, .017, 0., 14)
		k.rod(root, ear, .245, A, .087, 0., 16)
		k.rod(root + Vector3(0, .013, -.092), ear + Vector3(0, -.041, -.055), .171, O, .061)
		k.rod(root + Vector3(0, .027, -.13), ear + Vector3(0, -.062, -.083), .111, M, .014)
		k.rod(root + Vector3(0, 0, .046), ear + Vector3(0, 0, .042), .219, O, .073, 0., 16)
		k.rod(root + Vector3(0, .017, .106), ear + Vector3(0, 0, .065), .172, B, .022)
		k.rod(root + Vector3(x * .02, 0, .142), ear + Vector3(0, -.045, .082), .156, T, .022)
		# Cheeks form a wedge tapering away from the muzzle.
		k.orb(
			Vector3(x * .285, -.177, .287),
			Vector3(.248, .119, .122),
			T,
			Vector3(0, x * .568, x * .06),
			0.,
			20
		)
		k.rod(Vector3(x * .277, -.131, .316), Vector3(x * .556, -.092, .247), .095, T, .006)
		k.rod(Vector3(x * .285, -.207, .287), Vector3(x * .531, -.234, .201), .086, T, .012)
		k.rod(Vector3(x * .294, -.26, .209), Vector3(x * .47, -.343, .165), .074, T, .002)
		k.orb(Vector3(x * .119, -.2, .414), Vector3(.196, .133, .119), T, Vector3(0, x * .36, x * .09))
		k.orb(Vector3(x * .065, -.191, .50), Vector3(.104, .076, .083), Kit.WHITE)
		# Ear cups, small cyan ring and microphone.
		k.pipe(Vector3(x * .512, -.028, -.062), .17, .239, N, -1, Vector3(0, 0, HALF), 0., 24)
		k.pipe(Vector3(x * .609, -.028, -.062), .052, .215, accent, -1, Vector3(0, 0, HALF), 0., 24)
		k.pipe(Vector3(x * .643, -.028, -.062), .03, .168, N, -1, Vector3(0, 0, HALF), 0., 24)
		k.ring(Vector3(x * .658, -.028, -.062), .139, .021, H, Vector3(0, 0, HALF))
		k.ring(Vector3(x * .659, -.028, -.062), .10, .014, C, Vector3(0, 0, HALF), 1.)
		k.orb(Vector3(x * .657, -.028, -.062), Vector3(.03, .074, .074), S)
		k.orb(Vector3(x * .211, .19, .365), Vector3(.102, .027, .039), A, Vector3(0, x * .4, x * .29))
		# Tufts frame the headphones and catch the light from behind.
		k.rod(Vector3(x * .307, -.117, -.212), Vector3(x * .481, -.155, -.307), .089, O, .004)
		k.rod(Vector3(x * .268, -.199, -.227), Vector3(x * .399, -.267, -.28), .061, M, .003)
		k.orb(
			Vector3(x * .297, -.111, .427), Vector3(.066, .022, .021), Color("ff9765"), Vector3(0, x * .51, 0)
		)
	k.rod(Vector3(.528, -.174, .054), Vector3(.395, -.317, .425), .014, N)
	k.rod(Vector3(.395, -.317, .425), Vector3(.29, -.319, .481), .014, N)
	k.orb(Vector3(.28, -.319, .482), Vector3(.075, .046, .054), N)
	# Little swept tuft of fur and smile.
	k.rod(Vector3(0, .344, .159), Vector3(.229, .56, .201), .152, A, .002)
	k.rod(Vector3(-.037, .326, .23), Vector3(.149, .533, .253), .119, O, .002)
	k.rod(Vector3(-.116, .328, .219), Vector3(-.024, .471, .219), .087, O, .006)
	k.orb(Vector3(.084, .409, .281), Vector3(.052, .109, .032), M, Vector3(0, 0, -.76))
	k.orb(Vector3(0, -.136, .576), Vector3(.097, .066, .059), I)
	k.orb(Vector3(-.031, -.108, .621), Vector3(.026, .01, .007), W, Z, .76)
	k.orb(Vector3(0, -.262, .482), Vector3(.13, .092, .057), I)
	k.orb(Vector3(0, -.311, .52), Vector3(.073, .035, .02), Color("ff5667"))
	for x: float in [-1., 1.]:
		k.rod(Vector3(x * .072, -.292, .515), Vector3(x * .151, -.235, .499), .011, I, .008)
		k.ball(Vector3(x * .151, -.235, .499), .011, I)
	k.flush(head)
	eyes = k.node(head, Vector3(0, .01, 0))
	for x: float in [-1., 1.]:
		var spin := Vector3(0, x * .43, x * .10)
		k.orb(Vector3(x * .205, .005, .405), Vector3(.148, .169, .059), I, spin, 0., 20)
		k.orb(Vector3(x * .21, -.006, .418), Vector3(.134, .149, .061), Color.WHITE, spin, .5, 20)
		k.orb(Vector3(x * .209, -.007, .449), Vector3(.101, .134, .046), Color("0a4852"), spin, .4, 18)
		k.orb(Vector3(x * .212, -.025, .457), Vector3(.087, .113, .051), Color("08d6c1"), spin, .38, 18)
		k.orb(Vector3(x * .211, .013, .478), Vector3(.067, .093, .041), I, spin)
		k.ball(Vector3(x * .20 - .019, .065, .505), .029, Color.WHITE, 1.)
		k.ball(Vector3(x * .219, -.054, .509), .012, C, 1.)
	k.flush(eyes)


func suit() -> void:
	k.orb(Vector3(0, .194, 0), Vector3(.265, .309, .223), N)
	k.orb(Vector3(0, .316, .012), Vector3(.285, .289, .232), suit_colour)
	k.pipe(Vector3(0, .091, 0), .108, .259, S)
	k.block(Vector3(0, .099, .241), Vector3(.114, .1, .036), H)
	k.block(Vector3(0, .361, .214), Vector3(.232, .105, .067), N)
	k.block(Vector3(0, .361, .258), Vector3(.153, .032, .016), C, Z, 1.)
	k.orb(Vector3(0, .537, .011), Vector3(.352, .127, .312), B, Vector3(.01, 0., -.12))
	k.orb(Vector3(.007, .589, .05), Vector3(.345, .11, .323), R, Vector3(0, 0, .12))
	# Twin-pack glider and thrusters.
	k.block(Vector3(0, .338, -.177), Vector3(.388, .304, .177), N)
	k.block(Vector3(0, .334, -.282), Vector3(.283, .205, .048), S)
	for x: float in [-1., 1.]:
		k.pipe(Vector3(x * .162, .306, -.253), .25, .067, suit_colour)
		k.pipe(Vector3(x * .162, .169, -.253), .07, .043, N, .067)
		k.ring(Vector3(x * .162, .133, -.253), .036, .01, C, Z, 1.)
	k.block(Vector3(0, .262, -.313), Vector3(.18, .034, .013), C, Z, 1.)
	k.paw(Vector3(0, .358, -.314), .49, H, .67)
	k.flush(torso)


func limbs(x: float) -> void:
	var leg := k.node(torso, Vector3(.126 * x, .012, 0))
	k.rod(Z, Vector3(0, -.239, 0), .119, S, .097)
	k.pipe(Vector3(0, -.163, 0), .038, .106, H)
	k.rod(Vector3(0, -.053, 0), Vector3(0, -.14, 0), .13, suit_colour, .114)
	k.flush(leg)
	legs.append(leg)
	var boot := k.node(leg, Vector3(0, -.212, 0))
	k.pipe(Vector3(0, -.092, 0), .188, .122, suit_colour, .112)
	k.orb(Vector3(0, -.19, .049), Vector3(.135, .119, .193), N)
	k.orb(Vector3(0, -.239, .057), Vector3(.142, .069, .203), S)
	k.orb(Vector3(0, -.278, .051), Vector3(.138, .047, .193), H)
	k.pipe(Vector3(0, -.061, 0), .055, .128, SKY)
	k.block(Vector3(0, -.119, -.112), Vector3(.108, .047, .034), C, Z, 1.)
	k.flush(boot)
	boots.append(boot)
	var arm := k.node(torso, Vector3(x * .261, .41, 0))
	k.rod(Z, Vector3(x * .046, -.293, .015), .095, suit_colour, .085)
	k.ball(Z, .119, suit_colour)
	k.rod(Vector3(x * .036, -.32, .04), Vector3(x * .043, -.26, .023), .117, N)
	k.rod(Vector3(x * .039, -.365, .044), Vector3(x * .036, -.32, .04), .109, H)
	k.orb(Vector3(x * .054, -.436, .086), Vector3(.105, .128, .116), N)
	k.orb(Vector3(-x * .015, -.399, .164), Vector3(.058, .078, .068), S)
	k.flush(arm)
	arms.append(arm)
	var wing := k.node(torso, Vector3(x * .162, .362, -.225))
	k.rod(Z, Vector3(x * 1.35, .24, -.31), .071, H, .027)
	k.rod(Z, Vector3(x * .89, .148, -.197), .086, N, .041)
	for i in 5:
		var p := Vector3(x * (.18 + i * .211), .038 + .043 * i, -.05 - .049 * i)
		k.orb(
			p + Vector3(x * .153, .029, -.242 + i * .014),
			Vector3(.14, .035, .445 - .039 * i),
			[suit_colour, accent, C, suit_colour, H][i],
			Vector3(.01, -.463 * x, .19 * x),
			.63
		)
	k.ball(Vector3(x * 1.35, .24, -.31), .034, C, 1.)
	k.flush(wing)
	wings.append(wing)
	if not fixed:
		var trail := Trail3D.new()
		trail.emitting = false
		trail.position = Vector3(x * 1.35, .24, -.31)
		trail.width = .069
		trail.lifetime = .32
		var fade := Gradient.new()
		fade.set_color(0, Color(.39, 1., 1., .82))
		fade.set_color(1, Color(.88, 1., 1., 0.))
		trail.color_gradient = fade
		var taper := Curve.new()
		taper.add_point(Vector2(0., 1.))
		taper.add_point(Vector2(1., 0.))
		trail.width_curve = taper
		wing.add_child(trail)
		trails.append(trail)


func sweep(origin: Vector3, style: float) -> ShaderMaterial:
	const LENGTH := 19
	var sides := 18 if style == 0. else 9
	var vertices := PackedVector3Array()
	var coords := PackedVector2Array()
	var indices := PackedInt32Array()
	for i in LENGTH + 1:
		var along := float(i) / LENGTH
		for j in sides + 1:
			var angular := float(j) / sides
			vertices.append(Vector3(cos(angular * TAU), sin(angular * TAU), along))
			coords.append(Vector2(angular, along))
			if i == LENGTH or j == sides:
				continue
			var a := i * (sides + 1) + j
			var next := a + sides + 1
			indices.append_array(PackedInt32Array([a, a + 1, next, a + 1, next + 1, next]))
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_TEX_UV] = coords
	data[Mesh.ARRAY_INDEX] = indices
	var shape := ArrayMesh.new()
	shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	var surface := ShaderMaterial.new()
	surface.shader = preload("res://world/sweep.gdshader")
	surface.set_shader_parameter("style", style)
	var part := MeshInstance3D.new()
	part.mesh = shape
	part.extra_cull_margin = 2.
	part.material_override = surface
	part.position = origin
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	torso.add_child(part)
	return surface


func curve(surface: ShaderMaterial, a: Vector3, b: Vector3, c: Vector3) -> void:
	surface.set_shader_parameter("first", a)
	surface.set_shader_parameter("second", b)
	surface.set_shader_parameter("tip", c)


func droid() -> void:
	k.ball(Z, .213, W, 0., 22)
	k.orb(Vector3(0, .013, .104), Vector3(.205, .159, .131), N, Z, 0., 20)
	k.pipe(Vector3(0, -.174, 0), .071, .103, S, .132)
	k.ring(Vector3(0, -.207, 0), .076, .012, C, Z, 1.)
	k.ball(Vector3(0, -.236, 0), .044, C, 1.)
	for x: float in [-1., 1.]:
		k.pipe(Vector3(x * .2, .016, 0), .064, .079, H, -1, Vector3(0, 0, HALF))
		k.pipe(Vector3(x * .24, .016, 0), .016, .055, S, -1, Vector3(0, 0, HALF))
		k.rod(Vector3(.12 * x, .112, 0), Vector3(x * .213, .271, 0), .023, O, .046)
		k.ball(Vector3(x * .213, .271, 0), .046, H)
		k.ball(Vector3(x * .216, .265, .022), .031, C, .9)
		k.orb(Vector3(x * .194, -.128, 0), Vector3(.057, .094, .058), S, Vector3(.25, 0, x * .43))
		k.orb(Vector3(.075 * x, .042, .222), Vector3(.024, .047, .016), C, Z, 1.)
		k.rod(Vector3(0, -.062, .224), Vector3(x * .043, -.045, .224), .006, C, .005, 1.)
	k.flush(bit)


func pose(
	t: float, dt: float, speed: float, flying: bool, airborne: bool, vertical: float, celebrate := false
) -> void:
	stride = lerpf(stride, clampf(speed / 6., 0., 1.), 1. - exp(-16. * dt))
	phase += dt * speed * 2.35
	if not fixed:
		wind += dt * (4. + 4. * stride)
		if propeller:
			propeller.rotation.y = wind * 2.
	var swing := sin(phase) * stride
	var idle := sin(t * 2.7)
	var joy := 1. if celebrate else 0.
	var air := 1. if airborne else 0.
	glide = lerpf(glide, 1. if flying else 0., 1. - exp(-22. * dt))
	var rise := .12 * maxf(0., sin(t * 12.)) * joy
	torso.position.y = .528 + .015 * idle + .069 * absf(swing) + rise - bounce
	bounce = move_toward(bounce, 0., dt * .53)
	torso.rotation.x = .18 * stride + glide * .35 - clampf(vertical * .014, -.18, .18)
	torso.rotation.z = .042 * swing + .069 * idle * joy
	head.rotation.x = -.105 - .16 * stride - .08 * idle + .07 * air
	head.rotation.y = .176 * sin(t * 1.6) * (1. - stride)
	eyes.scale.y = maxf(.056, minf(1., absf(fmod(t + .3, 3.8) - 1.9) * 14.))
	for i in 2:
		var x: float = i * 2. - 1.
		var f := swing * x
		legs[i].rotation.x = (.746 * f + .04) * (1. - air) + air * (.24 + x * .441)
		boots[i].rotation.x = .04 + .69 * maxf(0., cos(phase) * x) * stride + .42 * air
		arms[i].rotation.x = -.962 * f * (1. - air) - .134
		arms[i].rotation.z = x * (.132 + .07 * idle + .065 * stride + 1.4 * air + 1.88 * joy)
		if i == 0:
			arms[i].rotation.z -= wave * (1.85 + .344 * sin(t * 12.))
		wings[i].scale.x = maxf(.002, glide)
		wings[i].visible = glide > .04
		wings[i].rotation.z = .1 * x * idle
		if not fixed:
			var live := flying and glide > .62
			if live and not trails[i].emitting:
				trails[i].clear()
			trails[i].emitting = live
		var d := 1. - .24 * i
		curve(
			ribbons[i],
			Vector3(.261, -.126, -.209),
			Vector3(.488, .117 * sin(wind + i) - .136 * i, -.454) * d,
			(
				Vector3(
					.691 - .221 * stride,
					.09 * sin(wind - 2. + i) - .266 * i - .046 + .219 * stride,
					-.758 - .27 * stride
				)
				* d
			)
		)
	var wag := .16 * sin(t * 3.) + .124 * swing
	curve(
		tail,
		Vector3(-.265, .042, -.277),
		Vector3(-.767 + wag * .57 + .336 * stride, -.13 + .084 * idle, -.438 - .436 * stride),
		Vector3(
			-.754 + wag + .52 * stride,
			.614 + .166 * sin(wind) - .432 * stride - .142 * air,
			-.716 - .48 * stride
		)
	)
