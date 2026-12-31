extends RefCounted

## Each landing and span has one geometric footprint shared by the artist
## and the player controller. The paths around the scenery stay traversable.
const Kit = preload("res://world/kit.gd")
const Biome = preload("res://world/biome.gd")
const Fringe = preload("res://world/grove.gd")
const D = Kit.DARK
const S = Kit.STEEL
const W = Kit.SNOW
const H = Kit.HONEY
const C = Kit.ICE
const HALF = PI * .5
const Y = Vector3.UP
const Z = Vector3.ZERO
const RADIUS = 10.25
const WIDTH = 2.32
const SPACING = 29.
const SECTIONS = 10

var k: Kit
var b: Biome
var root: Node3D
var r: RandomNumberGenerator
# Widen the lawns across the route, keeping bridge spans and travel times intact.
var lawn_scale := Vector3.ONE
var centres: Array[Vector3] = []
var clearings: Array[Vector3] = []
var goals: Array[Vector3] = []
var flowers: Array[Node3D] = []
var bridges: Array[Array] = [[], []]
var pads: Array[Vector3] = []
var pad_tops: Array[Node3D] = []
var crystals: Array[Vector3] = []
var secret_points: Array[Vector3] = []
var ring_lines: Array[PackedVector3Array] = []
var field := CylinderMesh.new()
var surface := ShaderMaterial.new()
var dock := false
var opposite: float
var detail: Array[Node3D] = []
var floaters: Array[Node3D] = []
var to_hide: Array[Node3D] = []
var obstacles: Array[Dictionary] = []
var fringe := Fringe.new()


func build(kit: Kit, biome: Biome, host: Node3D) -> void:
	k = kit
	b = biome
	fringe.configure(kit, biome)
	r = k.rng
	r.seed = 7834 + b.id * 11 + b.leg * 97
	root = host
	if b.id == 0:
		lawn_scale.x = 1.36
	setup_surface()
	opposite = 1. if (b.id + b.leg) % 2 == 0 else -1.
	# A gentle weave. Every new landing area can be seen from its approach.
	var bend: float = [3., -4.25, 5.25][b.leg] * opposite
	for i in 3:
		var centre := Vector3([0., bend, -bend * .5][i], 0, -i * SPACING)
		var side := (1. if i != 1 else -1.) * opposite
		centres.append(centre)
		goals.append(centre + Vector3(side * [1.91, 2.83, 3.55][b.leg], 0, -4.25 if i < 2 else -1.7))
		# Keep the bonus within sight from the approach and the station. In
		# particular, the second pad must not wind up behind the camera after
		# solving the second puzzle.
		var drift: float = [4.85, 5.03, 4.92][b.leg]
		var lane: float = [-1.6, -1.78, -1.94][b.leg] if i < 2 else -1.11
		pads.append(centre + Vector3(-side * drift, 0, lane))
		secret_points.append(pads[i] + Y * 3.48)
		if b.id == 0:
			clearings.append(centre + Vector3(side * 9.25, 0, .65))
		floor_isle(i)
		if i > 0:
			bridge(i - 1)
	distant_world()


func n(minimum: float, maximum: float) -> float:
	return r.randf_range(minimum, maximum)


func turn(a: float) -> Vector3:
	return Vector3(cos(a), 0, sin(a))


func setup_surface() -> void:
	dock = b.id in [3, 5, 8, 11, 14, 15]
	field.height = .35
	field.top_radius = RADIUS
	field.bottom_radius = RADIUS + .03
	field.radial_segments = 72
	field.rings = 0
	surface.shader = preload("res://world/field.gdshader")
	surface.set_shader_parameter("turf", Vector3(b.turf.r, b.turf.g, b.turf.b))
	surface.set_shader_parameter("trim", Vector3(b.trim.r, b.trim.g, b.trim.b))
	surface.set_shader_parameter("haze", Vector3(b.mist.r, b.mist.g, b.mist.b))
	surface.set_shader_parameter("night", b.night)
	surface.set_shader_parameter("dock", dock)
	surface.set_shader_parameter("frost", b.id in [2, 8, 16, 17])


func floor_isle(i: int) -> void:
	var origin := k.node(root, centres[i])
	var bed := k.node(origin)
	# Dark strata and bright layered rims give path edges a readable silhouette.
	k.pipe(Vector3(0, -4.32, 0), 6.2, 3.4, b.rock.darkened(.29), 10., Z, 0., 16)
	for j in 17:
		var p := turn(j * TAU / 17.) * n(7.84, 8.35)
		var h := n(4., 8.)
		k.pipe(
			p - Y * (.93 + h * .5),
			h,
			snappedf(n(.48, 1.3), .16),
			b.rock.lightened(n(0., .16)),
			2.22,
			Vector3(n(-.12, .12), n(0, 4.), n(-.12, .12)),
			0.,
			6
		)
	k.pipe(-Y * 1.1, 1., RADIUS - .08, b.trim.darkened(.12), RADIUS + .13, Z, 0., 42)
	k.pipe(-Y * .468, .64, RADIUS + .12, b.trim, RADIUS + .02, Z, 0., 52)
	var lawn := MeshInstance3D.new()
	lawn.mesh = field
	lawn.position = -Y * .176
	lawn.material_override = surface
	lawn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bed.add_child(lawn)
	k.ring(-Y * .196, RADIUS, .04, b.turf.lightened(.23), Z, .5, 68)
	if dock:
		for j in 2:
			k.ring(Y * .004, 8. + j * .22, .027, b.trim, Z, .4, 68)
		k.ring(-Y * .609, RADIUS + .143, .066, b.accent, Z, .84, 68)
	if b.id == 0:
		k.flush(bed)
		bed.scale = lawn_scale
	# A loose path crosses the central green. Individual stepping stones
	# are flat enough that a player never catches on raised geometry.
	var from := Vector3(0, 0, 5.44) if i == 0 else (centres[i - 1] - centres[i]).normalized() * 9.22
	var to := goals[i] - centres[i]
	var accent := b.turf.lightened(.188) if b.turf.v < .84 or b.turf.s > .5 else b.trim.lightened(.45)
	var dir := (to - from).normalized()
	var right := dir.cross(Y)
	for j in 11:
		var t := j / 10.
		var p := from.lerp(to, t) + right * sin(t * PI) * .74 * b.leg
		if dock:
			var rot := Vector3(0, -atan2(dir.z, dir.x) + HALF, 0)
			k.block(p, Vector3(2.4, .026, .81), b.turf.darkened(.11), rot)
			for x: float in [-1., 1.]:
				k.block(p + right * 1.09 * x + Y * .018, Vector3(.059, .026, .58), accent, rot)
		else:
			p += right * n(-.55, .55)
			k.pipe(p, .032, n(.42, .84), accent, -1, Vector3(0, n(0, 2.), 0), 0., 7)
			k.pipe(p + right * 1.05, .031, n(.14, .28), accent, -1, Z, 0., 6)
	k.flush(origin if b.id == 0 else bed)
	var fine := k.node(origin)
	detail.append(fine)
	for j in 65 if k.lite else 165:
		var a := n(0., TAU)
		var p := turn(a) * sqrt(r.randf()) * 9.97 * lawn_scale
		var c := accent if j % 2 == 0 else b.turf.darkened(.13)
		if dock:
			if j % 4 == 0:
				k.block(p, Vector3(.086, .015, .086), c)
		else:
			k.pipe(p, .011, n(.031, .135), c, -1, Z, 0., 6)
			if p.length() > 4.2 and absf(p.x) > 2.:
				for m in 3:
					var top := p + Y * n(.066, .216) + turn(a + m * 1.8) * .112
					k.rod(p, top, .048, c, .012, 0., 3)
	var side := -1. if pads[i].x < centres[i].x else 1.
	for sign_x: float in [-1., 1.]:
		var grove := k.node(origin)
		for j in 7:
			var a := -.96 + .308 * j + n(-.073, .073)
			var p := Vector3(sign_x * cos(a), 0, sin(a)) * n(8.64, 9.52)
			p *= lawn_scale
			var tall := n(.86, 1.53)
			if j < 4:
				if j == 3 and (sign_x == side or b.id == 0):
					tall *= .47
					if b.id == 0:
						# Leave the outer spark clear of the border rocks.
						p.x = sign_x * 12.8
				# Keep the tall silhouettes separable. Only the object that
				# crosses the camera line needs to move out of the picture.
				var plant := k.node(grove, p)
				# Keep all flowers and grass together. Give only the tall
				# silhouette its own transform for the camera sight test.
				var border := k.groups
				k.groups = {}
				var tree := j % 2 == 0
				if tree:
					flora(Z, tall)
				else:
					rock(Z, tall * .92)
				fringe.decorate(p, tall, tree)
				k.flush(plant)
				k.groups = border
				var width := 1.99 if tree and b.id in [6, 12, 13] else 1.33
				var height := 5.33 if tree else 2.22
				obstacles.append(
					{"node": plant, "root": centres[i] + p, "radius": tall * width, "height": tall * height}
				)
			else:
				rock(p, n(.26, .64))
			for m in 1 if k.lite else 3:
				var q := p + turn(a + m * 2.15) * n(1.05, 1.5)
				if (q / lawn_scale).length() > 9.81 or absf(q.x) < 4.:
					continue
				small(q, n(.48, 1.23))
	for j in 14 if k.lite else 28:
		var p := turn(n(0., TAU)) * n(3., 8.5)
		if absf(p.x) < 3. or p.distance_to(pads[i] - centres[i]) < 1.63 or p.distance_to(to) < 1.86:
			continue
		if dock:
			rock(p, .203)
		else:
			small(p, n(.27, .58))
	if b.id == 0:
		var spot := clearings[i] - centres[i]
		fringe.clearing(spot, i)
		# A second, smaller cluster beyond the spring pad.
		fringe.mushrooms(Vector3(-spot.x, 0., 1.9))
	k.flush(fine)
	spring_pad(i)
	var flags := k.node(origin, Vector3(0, 0, -8.75))
	for x: float in [-1., 1.]:
		k.origin.origin = Vector3(x * 4.4, 0., 0.)
		pole(-x)
	k.origin = Transform3D.IDENTITY
	k.flush(flags)
	to_hide.append(flags)
	if i == 0:
		k.pipe(Vector3(0, .026, 5.09), .097, 1.57, S)
		k.pipe(Vector3(0, .087, 5.09), .053, 1.37, D)
		k.ring(Vector3(0, .113, 5.09), 1.25, .04, C, Z, .96)
		k.ring(Vector3(0, .108, 5.09), 1.5, .034, H)
		k.flush(origin)


func rock(p: Vector3, s: float) -> void:
	k.shadow(p + Y * .029, s * 1.62, s * 1.2, .39)
	k.orb(
		p + Y * .30 * s,
		Vector3(.95, .88, .86) * s,
		b.rock.lightened(n(.01, .21)),
		Vector3(.12, n(0, 4.), .3),
		0.,
		6
	)
	if b.id in [2, 8, 16, 17]:
		k.orb(p + Y * .828 * s, Vector3(.84, .43, .74) * s, b.turf.lightened(.16), Z, 0., 7)
	if b.id in [0, 2, 7, 8, 13, 16, 17]:
		for j in 3:
			var q := p + turn(j * 1.75 + 1.) * s * .82
			gem(q, s * n(.55, 1.37), b.accent if j != 2 else b.bloom)


func gem(p: Vector3, s: float, c: Color) -> void:
	var mid := p + Vector3(.163, .88, -.083) * s
	k.rod(p - Y * .071, mid, .156 * s, c, .209 * s, .18, 5)
	k.rod(mid, mid + (mid - p) * .51, .209 * s, c.lightened(.29), .001, .37, 5)
	k.rod(
		mid - Vector3(.142, .15, -.059) * s,
		mid + Vector3(.004, .317, .059) * s,
		.032 * s,
		Color.WHITE,
		.001,
		.63,
		4
	)


func flora(p: Vector3, s: float) -> void:
	k.shadow(p + Y * .032, s * 2., s * 1.36, .41)
	match b.id:
		0, 2, 8, 17:
			pine(p, s, true)
		1:
			k.rod(p, p + Y * 2.14 * s, .268 * s, b.leaf)
			k.ball(p + Y * 2.14 * s, .268 * s, b.leaf)
			for x: float in [-1., 1.]:
				var q := p + Y * (1.12 + .187 * x) * s
				var arm := Vector3(x * .69, 0, 0) * s
				k.rod(q, q + arm, .178 * s, b.leaf)
				k.ball(q + arm, .178 * s, b.leaf)
				k.rod(q + arm, q + arm + Y * .69 * s, .178 * s, b.leaf)
				k.ball(q + arm + Y * .69 * s, .179 * s, b.leaf)
				k.ball(q + arm + Y * .89 * s, .114 * s, b.bloom)
			k.ball(p + Y * 2.47 * s, .152 * s, b.bloom)
		3, 5, 11, 14, 15:
			var q := p + Y * .47 * s
			for j in 3:
				var a := q + Vector3((j % 2) * .92, .94 * (j / 2), 0) * s
				k.block(a, Vector3.ONE * .92 * s, b.rock)
				k.block(a, Vector3(.956, .744, .756) * s, b.trim)
				k.block(a, Vector3(.978, .25, .49) * s, b.accent)
				k.block(a, Vector3(.7, .718, .94) * s, b.rock.lightened(.24))
		6, 12, 13:
			var crown := p + Y * 2.73 * s
			k.rod(p, crown, .47 * s, Color("683660"), .25 * s)
			for j in 5:
				var q := crown + turn(j * 1.29) * .93 * s + Y * s * (j * .25 - .16)
				k.rod(p + Y * 1.35 * s, q, .18 * s, Color("69385f"), .08 * s)
				k.orb(q, Vector3(1., .88, .96) * s, b.leaf.lightened(.05 * j), Z, 0., 9)
				k.ball(q - Y * .921 * s, .14 * s, b.accent, .74, 8)
			k.ball(crown + Y * 1.31 * s, s * 1.18, b.leaf.lightened(.12), 0., 10)
		4, 9, 10:
			for j in 5:
				var branch := turn(j * 1.28) * .56 * s
				var q := p + branch + Y * s * (1. + j * .29)
				var c := [b.leaf, b.bloom, b.accent][j % 3] as Color
				k.rod(p, q, .172 * s, c, .14 * s)
				k.ball(q, .14 * s, c)
				for x: float in [-1., 1.]:
					var m := q + Vector3(x * .28, .172 + n(-.11, .11), .16) * s
					k.rod(q - Y * .356 * s, m, .115 * s, c, .067 * s)
					k.ball(m, .099 * s, c.lightened(.23))
		_:
			for j in 5:
				gem(p + turn(j * 1.67) * .522 * s, n(.98, 2.44) * s, b.bloom if j % 2 else b.accent)


func pine(p: Vector3, s: float, nearby := false) -> void:
	k.rod(p, p + Y * 2.77 * s, .182 * s, b.rock.darkened(.22), .11 * s)
	for i in 3:
		var q := p + Y * s * (.62 + .72 * i)
		var root_radius := (1.019 - .19 * i) * s
		var colour := b.leaf.lightened(.078 * i)
		k.rod(q, q + Y * 1.55 * s, root_radius, colour, .003, 0., 9)
		if b.id != 0:
			k.rod(q + Y * .31 * s, q + Y * 1.675 * s, root_radius * .881, W, .003, 0., 9)
		if nearby:
			fringe.branches(i, q, root_radius, s, colour)


func small(p: Vector3, s: float) -> void:
	k.shadow(p + Y * .033, s * .68, s * .648, .35)
	if b.id in [2, 8, 16, 17]:
		k.orb(p + Y * .171 * s, Vector3(.46, .38, .48) * s, W, Z, 0., 7)
		gem(p + Vector3(.19, 0, .2) * s, .68 * s, b.accent)
	elif b.id in [3, 5, 7, 11, 14, 15]:
		gem(p, s, b.accent)
	else:
		var step := n(.0, 6.)
		for j in 2 if k.lite else 4:
			var q := p + turn(step + j * 1.6) * .266 * s + Y * .248 * s
			k.rod(p, q, .058 * s, b.leaf, .158 * s)
			k.ball(q, .158 * s, b.leaf, 0., 7)
		var top := p + Y * .68 * s
		k.rod(p, top, .041 * s, b.leaf)
		k.ball(top, .163 * s, b.bloom if step < 3. else Kit.WHITE, .21, 7)
		if s > .62 and (not k.lite or s > .95):
			for j in 5:
				var a := j * TAU / 5. + step
				var flower := top + Vector3(.162 * cos(a), .135 * sin(a), .033) * s
				k.orb(
					flower,
					Vector3(.128, .078, .073) * s,
					b.bloom.lightened(.52) if step < 3. else Kit.WHITE,
					Vector3(0, 0, a),
					.19,
					6
				)
			k.ball(top + Vector3(0, 0, .136) * s, .099 * s, H, .36, 6)
		k.ball(top + Y * .148 * s, .081 * s, H, .24, 7)


func pole(x: float) -> void:
	k.pipe(Y * .33, .66, .242, D, .196)
	k.ring(Y * .65, .184, .029, H)
	k.pipe(Y * 1.91, 2.62, .054, S)
	k.ball(Y * 3.23, .122, H)
	var q := Y * 2.91
	k.block(q + Vector3(.382 * x, 0, 0), Vector3(.78, .32, .069), b.bloom)
	k.block(q + Vector3(.197 * x, -.23, 0), Vector3(.413, .151, .069), b.accent)
	k.halo(Y * 3.23, .48, .48, H, .41)


func spring_pad(i: int) -> void:
	var p := pads[i]
	var s := k.node(root, p)
	k.shadow(Y * .036, 1.61, 1.52)
	k.pipe(Y * .11, .16, 1.064, D, .994, Z, 0., 28)
	k.ring(Y * .149, .986, .058, C, Z, 1.)
	k.pipe(Y * .193, .12, .941, Kit.BLUE, .864)
	k.flush(s)
	var pad := k.node(s)
	k.pipe(Z, .062, .88, Kit.HONEY)
	k.ring(Y * .03, .838, .049, Kit.LEMON, Z, .83)
	for j in 2:
		for x: float in [-1., 1.]:
			k.rod(Vector3(0, .052, -.445 + .394 * j), Vector3(.408 * x, .052, -.146 + .394 * j), .052, D)
	k.flush(pad)
	pad_tops.append(pad)


func bridge(i: int) -> void:
	var dir := (centres[i + 1] - centres[i]).normalized()
	var distance := centres[i + 1].distance_to(centres[i]) - 18.73
	var angle := atan2(-dir.x, -dir.z)
	var span := k.node(root, centres[i] + dir * 9.365)
	span.rotation.y = angle
	var kind := (b.leg + b.zone + i) % 3
	var hue := [b.accent, b.bloom, Kit.LEMON][kind] as Color
	var length := distance / SECTIONS
	# All three lines stay over the deck. Choosing to walk under the hoops
	# is always safe. The later routes add a slalom and a change of height.
	var line := PackedVector3Array()
	for j in 3:
		var stagger: float = [0., .628, .932][b.leg] * (1. if j == 1 else -1.) * opposite
		var height: float = 3.94 + ([.0, .38, -.29][j] if b.leg == 2 else 0.)
		line.append(span.position + dir * (.98 + distance * .412 * j) + dir.cross(Y) * stagger + Y * height)
	ring_lines.append(line)
	for j in SECTIONS:
		var tile := k.node(span, Vector3(0, -7., -length * (j + .5)))
		bridges[i].append(tile)
		var color := b.rock if j % 2 == 0 else b.trim
		k.block(-Y * .19, Vector3(WIDTH * 2., .38, length * .99), color)
		k.block(-Y * .031, Vector3(WIDTH * 1.71, .075, length * .975), color.lightened(.24))
		for x: float in [-1., 1.]:
			var post := Vector3(x * (WIDTH - .12), .04, 0.)
			k.block(post, Vector3(.19, .084, length * .97), hue, Z, .92)
			if j % 3 == 0:
				k.pipe(post + Y * .211, .448, .135, D)
				k.ball(post + Y * .47, .103, hue, .69)
				k.halo(post + Y * .47, .26, .26, hue, .49)
			if kind == 1:
				k.block(post * .52, Vector3(.129, .034, length), W)
			if kind == 2:
				k.rod(
					post * .034 + Y * .026,
					post * .32 + Y * .026 + Vector3(0, 0, .284),
					.042,
					Kit.LEMON,
					-1,
					.86
				)
		k.flush(tile)


func expand(i: int, t: float) -> void:
	for j in SECTIONS:
		var tile: Node3D = bridges[i][j]
		var f := clampf(t * 2.04 - j * .113, 0., 1.)
		tile.visible = f > 0.
		tile.position.y = -4. * pow(1. - f, 2.) + .15 * sin(f * PI)
		tile.rotation.x = (-1. if j % 2 else 1.) * .75 * (1. - f)


func over_span(p: Vector3, stage: int) -> bool:
	for i in mini(2, stage):
		var axis := centres[i + 1] - centres[i]
		var amount := (p - centres[i]).dot(axis) / axis.length_squared()
		if amount < .206 or amount > .806:
			continue
		if p.distance_squared_to(centres[i] + axis * amount) < 6.13:
			return true
	return false


func distant_world() -> void:
	# Rows of smaller islands, snowy cloud banks and water falling into the mist.
	# A small archipelago on each side shares one set of draw calls.
	var islands := 15 if k.lite else 21
	var sides := [{}, {}]
	for i in islands:
		var x := 1. if i % 2 else -1.
		var far := i % 4 > 1 and not k.lite
		var p := Vector3(x * n(16., 26.), n(-6., 1.92), -6. - floor(i * .5) * (11.6 if k.lite else 8.))
		var s := n(.67, 1.39)
		if far:
			p.x *= 1.88
			p.y += 2.45
			s *= 1.35
		if i >= (13 if k.lite else 18):
			p.x *= .77
		p.x += x * RADIUS * (lawn_scale.x - 1.)
		var first := i - i % 6
		var origin := Vector3(x * 20., 0., -13. - floori(first * .5) * (11.6 if k.lite else 8.))
		k.origin.origin = p - origin
		k.groups = sides[i % 2]
		var a := b.rock.lightened(n(.16, .3))
		k.pipe(-Y * 3.3 * s, 5.5 * s, .95 * s, a, 4.2 * s, Z, 0., 8)
		k.pipe(-Y * .56 * s, .69 * s, 4.16 * s, b.trim, 4.41 * s, Z, 0., 8)
		k.pipe(-Y * .193 * s, .409 * s, 4.43 * s, b.turf, 4.22 * s, Z, 0., 8)
		for j in 3 if k.lite else 6:
			var q := turn(j * 1.392) * 2.5 * s
			if j % 3 and b.id in [3, 5, 8, 11, 14, 15]:
				k.pipe(q, Y.y * n(1., 4.) * s, .915 * s, b.rock)
				k.pipe(q + Y * 1.5 * s, .26 * s, .946 * s, b.accent)
			elif j % 2 and b.id in [0, 2, 6, 12, 17]:
				pine(q, s * n(.47, 1.28))
			else:
				gem(q, n(.53, 2.8) * s, b.accent)
		if i % 3 != 1:
			var q := Vector3(-3.8 * s * x, -.176, 1.72 * s)
			var color := Color("9285fd") if b.id == 13 else Color("49eaff")
			k.rod(q, q - Y * 12. * s, .658 * s, color, .369 * s, .7)
			k.rod(
				q + Vector3(-.368 * x, 0, .24) * s,
				q + Vector3(-.389 * x, -12., .24) * s,
				.329 * s,
				Color("caffff"),
				.153 * s,
				.86
			)
		if i - first >= 4 or i + 2 >= islands:
			var stone := k.node(root, origin)
			k.flush(stone)
			floaters.append(stone)
	k.origin = Transform3D.IDENTITY
	k.groups = {}
	for i in 42 if k.lite else 99:
		var p := Vector3(n(-34., 34.), n(-19., -10.), n(-98., 19.))
		if i % 3 == 0:
			p.y += n(2., 6.)
		var c := W.lerp(b.rock, b.night * .59)
		k.orb(p, Vector3(n(4., 8.), n(1., 4.), n(3., 8.)), c, Z, .27, 9)
	k.flush(root)


## Project a conservative cylinder around an obstacle onto the camera line
## from Pip's feet. Include the near slope and the width of the headphones.
## This works for oblique views and for objects next to the camera as well.
static func sight(eye: Vector3, hero: Vector3, base: Vector3, radius: float, height: float) -> float:
	var axis := Vector2(eye.x - hero.x, eye.z - hero.z)
	var distance := maxf(.1, axis.length())
	axis /= distance
	var delta := Vector2(base.x - hero.x, base.z - hero.z)
	var along := clampf(delta.dot(axis), 0., distance)
	var side := (delta - axis * along).length()
	var low := lerpf(hero.y, eye.y, clampf((along - radius) / distance, 0., 1.))
	var lateral := smoothstep(radius + .57, radius + 1.48, side)
	var above := smoothstep(height + .12, height + 1.08, low - base.y)
	return maxf(lateral, above)


func tick(t: float, cam: Camera3D, hero: Vector3) -> void:
	for blocker in obstacles:
		var anchor: Vector3 = blocker.root
		var visible_amount := 1.
		if absf(anchor.x - hero.x) < 7.2 and anchor.z > hero.z - 5.:
			visible_amount = sight(cam.position, hero, anchor, blocker.radius, blocker.height)
		var plant: Node3D = blocker.node
		var height: float = -(1. - visible_amount) * blocker.height
		if not is_equal_approx(plant.position.y, height):
			plant.visible = visible_amount > .002
			plant.position.y = height
	for island in detail:
		island.visible = island.global_position.z > cam.position.z - 25.
	for i in pad_tops.size():
		pad_tops[i].position.y = .305 + .031 * sin(t * 3.1)
	for i in floaters.size():
		var node := floaters[i]
		var z := cam.position.z - node.global_position.z
		node.visible = z > -14. and z < (64. if k.lite else 86.)
		node.rotation.z = .026 * sin(t * .4 + i * 2.3)
	for pole_node in to_hide:
		pole_node.visible = pole_node.global_position.z < cam.global_position.z - 2.7
