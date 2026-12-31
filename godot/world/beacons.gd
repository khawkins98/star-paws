extends RefCounted

## Each bridge reveals the next gold station. Finished paws turn green.
const Kit = preload("res://world/kit.gd")
const Ground = preload("res://world/ground.gd")
const Biome = preload("res://world/biome.gd")
const D = Kit.DARK
const S = Kit.STEEL
const W = Kit.SNOW
const H = Kit.HONEY
const C = Kit.ICE
const L = Kit.LEMON
const G = Color("36ff97")
const HALF = PI * .5
const Y = Vector3.UP
const Z = Vector3.ZERO
const CAPACITY = 96

var k: Kit
var b: Biome
var geo: Ground
var root: Node3D
var markers: Array[Node3D] = []
var badges: Array[Node3D] = []
var checked: Array[Node3D] = []
var busy: Array[Node3D] = []
var pulse: Array[Node3D] = []
var path: Array[Node3D] = []
var pickups := {}
var particles: Array[Dictionary] = []
var crystal: Node3D
var star: Node3D
var ring: Node3D
var confetti := MultiMesh.new()
var next := -1
var last_time := 0.
var ping: Node3D


func build(kit: Kit, biome: Biome, ground: Ground, host: Node3D, collected: Array) -> void:
	k = kit
	b = biome
	geo = ground
	root = host
	for i in 3:
		station(i)
	ping = k.node(host)
	ping.visible = false
	k.ring(Y * .04, .43, .042, C, Z, 1.)
	k.ring(Y * .03, .232, .021, C, Z, 1.)
	k.flush(ping)
	# Duplicating these small nodes shares geometry and saturated glows.
	star = k.node(root)
	star.visible = false
	k.ball(Z, .119, L, .79, 7)
	for x: float in [-1., 1.]:
		k.rod(Z, Y * .329 * x, .123, H, .001, .57, 4)
		k.rod(Z, Vector3(.229 * x, 0, 0), .122, H, .001, .57, 4)
	k.halo(Z, .54, .54, H, .66)
	k.ball(Vector3(0, 0, .1), .067, Kit.WHITE, 1., 7)
	k.flush(star)
	crystal = k.node(root)
	crystal.visible = false
	var color := Color("ea4cfe")
	k.pipe(Y * .111, .23, .321, color, .188, Z, .42, 6)
	k.pipe(-Y * .224, .451, .004, Color("9461ff"), .321, Z, .42, 6)
	k.ring(Z, .316, .025, W, Z, .94)
	k.ring(-Y * .087, .623, .023, H, Vector3(HALF, 0., 0.), .91)
	k.halo(Z, 1.31, 1.31, color, .45)
	k.flush(crystal)
	ring = k.node(host)
	ring.visible = false
	k.ring(Z, 1.34, .056, D, Vector3(HALF, 0., 0.), .06, 36)
	k.ring(Z, 1.306, .049, C, Vector3(HALF, 0., 0.), 1., 36)
	for x: float in [-1., 1.]:
		for i in 3:
			var q := Vector3(x * 1.374, .207 - i * .241, 0)
			k.rod(q, q + Vector3(x * (.72 - .116 * i), .27, 0), .156, W if i == 0 else C, .03, .77)
		k.ball(Vector3(x * 1.31, 0, 0), .176, Kit.BLUE)
		k.ball(Vector3(x * 1.31, 0, .134), .107, H, .93)
		k.rod(Z, Y * .443 * x, .171, Kit.LEMON, .012, 1., 4)
		k.rod(Z, Vector3(.34 * x, 0, 0), .146, H, .01, .9, 4)
	k.halo(Z, .79, .79, H, .42)
	k.flush(ring)
	confetti.transform_format = MultiMesh.TRANSFORM_3D
	confetti.use_custom_data = true
	confetti.mesh = BoxMesh.new()
	confetti.instance_count = CAPACITY
	confetti.visible_instance_count = 0
	var effect := MultiMeshInstance3D.new()
	effect.multimesh = confetti
	effect.material_override = k.opaque
	effect.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	host.add_child(effect)
	for i in 3:
		var group := k.node(host)
		path.append(group)
		var a := Vector3(0, 0, 5.1) if i == 0 else geo.goals[i - 1]
		var z := geo.goals[i]
		var count := 3 if i == 0 else 8
		for j in count:
			var t := (j + 1.) / (count + 1.)
			var p := a.lerp(z, t)
			var key := "trail-%d-%d" % [i, j]
			# Keep the trail over the centre of a bridge even on sharper corners.
			if i > 0:
				var origin := geo.centres[i - 1]
				var target := geo.centres[i]
				var ratio := (p.z - origin.z) / (target.z - origin.z)
				var curve := smoothstep(.19, .36, ratio) * (1. - smoothstep(.72, .947, ratio))
				p.x = lerpf(p.x, lerpf(origin.x, target.x, ratio), curve)
			if not key in collected:
				pickup(key, p + Y * .758, 1, i)
		if not geo.clearings.is_empty():
			var spot := geo.clearings[i]
			var side := signf(spot.x - geo.centres[i].x)
			for j in 3:
				var code := "grove-%d-%d" % [i, j]
				if not code in collected:
					var offset := Vector3(side * (2.03 if j == 1 else -.83), .78, (1 - j) * 2.45)
					pickup(code, spot + offset, 1, i)
		var gem_id := "prism-%d" % i
		if not gem_id in collected:
			pickup(gem_id, geo.secret_points[i], 5, i)
		else:
			gem_taken(i)
		if i > 0:
			for j in 3:
				var ring_id := "sky-%d-%d" % [i, j]
				if not ring_id in collected:
					pickup(ring_id, geo.ring_lines[i - 1][j], 1, i, true)


func station(i: int) -> void:
	var node := k.node(root, geo.goals[i])
	markers.append(node)
	k.shadow(Y * .04, 2.284, 1.491)
	k.pipe(Y * .086, .16, 1.12, D, -1, Z, 0., 28)
	k.pipe(Y * .244, .173, 1.12, S, .883, Z, 0., 28)
	k.pipe(Y * .555, .499, .638, Kit.BLUE, .514)
	k.pipe(Y * .773, .292, .632, S, .894)
	k.pipe(Y * .962, .168, .916, W, .867, Z, 0., 28)
	k.pipe(Y * 1.059, .063, .844, D, .811, Z, 0., 26)
	for x: float in [-1., 1.]:
		k.rod(Vector3(.453 * x, .263, .408), Vector3(.577 * x, .786, .378), .086, H)
		k.orb(Vector3(x * .772, .498, .063), Vector3(.122, .321, .188), D, Vector3(0., 0., x * .089))
		k.orb(Vector3(x * .772, .49, .198), Vector3(.073, .168, .068), C, Z, .83)
	k.paw(Vector3(0, .564, .633), .922, Kit.WHITE, .74)
	k.flush(node)
	var active := k.node(node)
	busy.append(active)
	k.ring(Y * .21, 1.084, .034, H, Z, .96)
	k.ring(Y * .919, .91, .049, H, Z, .96)
	k.ring(Y * 1.095, .622, .058, L, Z, .96)
	k.halo(Y * 1.82, 1.2, 1.2, H, .47)
	k.ring(Y * .041, 2.38, .036, H, Z, .93, 55)
	k.flush(active)
	var prize := k.node(active)
	badges.append(prize)
	k.pipe(Z, .113, .731, D, -1, Vector3(HALF, 0, 0), 0., 32)
	k.ring(Z, .657, .081, H, Vector3(HALF, 0, 0), .56)
	k.ring(Vector3(0, 0, .043), .623, .027, L, Vector3(HALF, 0, 0), 1.)
	k.ring(Vector3(0, 0, .04), .553, .014, H, Vector3(HALF, 0, 0), .87)
	k.paw(Vector3(0, -.076, .071), 2.156, L, .91)
	k.flush(prize)
	var marker := k.node(active)
	pulse.append(marker)
	for x: float in [-1., 1.]:
		k.rod(Vector3(x * .425, .275, 0), Z, .082, H, -1, 1.)
		k.rod(Vector3(x * .394, .321, .01), Y * .062, .042, L, -1, 1.)
	k.halo(Y * .06, .857, .62, L, .34)
	k.flush(marker)
	var done := k.node(node)
	checked.append(done)
	k.ring(Y * .211, 1.089, .046, G, Z, 1.)
	k.ring(Y * 1.086, .607, .034, G, Z, 1.)
	k.rod(Vector3(-.355, 1.644, 0), Vector3(-.119, 1.421, 0), .081, G, -1, 1.)
	k.rod(Vector3(-.155, 1.404, 0), Vector3(.421, 2.013, 0), .082, G, -1, 1.)
	k.halo(Y * 1.7, .87, .82, G, .32)
	k.flush(done)


func pickup(id: String, p: Vector3, value: int, stage: int, air := false) -> void:
	var node: Node3D = (ring if air else crystal if value == 5 else star).duplicate()
	path[stage].add_child(node)
	node.position = p
	node.visible = true
	pickups[id] = {"node": node, "at": p, "value": value, "stage": stage, "air": air}


func ring_touch(screen: Vector2, cam: Camera3D, badge_score: float) -> bool:
	for code in pickups:
		var item: Dictionary = pickups[code]
		if not item.air or item.stage != next:
			continue
		var p: Vector3 = item.at
		if cam.position.z - p.z < 4.:
			continue
		var centre := cam.unproject_position(p)
		var radius := centre.distance_to(cam.unproject_position(p + Y * 1.58))
		var delta := (screen - centre) * Vector2(.76, 1.)
		var score := delta.length() / maxf(1., radius)
		if score <= 1. and score < badge_score:
			return true
	return false


func gem_taken(i: int) -> void:
	var badge := k.node(root, geo.pads[i])
	k.ring(Y * .232, 1.06, .044, G, Z, 1.)
	k.flush(badge)


func change(stage: int) -> void:
	next = stage
	for i in 3:
		busy[i].visible = i == stage
		checked[i].visible = i < stage
		path[i].visible = i <= stage


func collect(p: Vector3, stage: int, floating := false) -> Array:
	var gifts := []
	for key in pickups.keys():
		var piece: Dictionary = pickups[key]
		if piece.stage > stage:
			continue
		var gem: bool = piece.value > 1
		var reach := 1.77 if gem or piece.air else 1.42
		var delta: Vector3 = piece.at - p
		if floating and not piece.air and not gem:
			delta.y = 0.
		if delta.length_squared() > reach * reach:
			continue
		gifts.append([key, piece.value])
		spray(piece.node.position, 15 if piece.air else 9 if gem else 4, C if piece.air else G if gem else L)
		if gem:
			gem_taken(piece.stage)
		piece.node.queue_free()
		pickups.erase(key)
	return gifts


func spray(p: Vector3, count: int, color: Color) -> void:
	if b.reduced:
		return
	for i in count:
		if particles.size() >= CAPACITY:
			return
		var dir := Vector3(sin(i * 2.39), k.rng.randf_range(.62, 2.45), cos(i * 2.39))
		var hue := color
		if count >= 12:
			hue = [color, H, C, Color("ff589f"), L, G][i % 6]
		(
			particles
			. append(
				{
					"at": p + dir * .231,
					"age": 0.,
					"life": k.rng.randf_range(.43, 1.16),
					"dir": dir * k.rng.randf_range(1.46, 3.8),
					"colour": hue,
					"size": Vector3(.08, .152, .04) * k.rng.randf_range(.44, 1.29),
				}
			)
		)


func tick(dt: float, t: float, cam: Camera3D, hero: Vector3) -> void:
	for i in 3:
		var p := geo.goals[i]
		var distance := cam.global_position.distance_to(p)
		var clear := p.z < hero.z + .04 or Ground.sight(cam.position, hero, p, .84, 2.24) > .07
		markers[i].visible = clear and i <= next and (i == next or p.z < cam.position.z - 4.)
		if i != next:
			continue
		var wave := 0. if b.reduced else sin(t * 2.93)
		badges[i].position.y = 2.197 + .11 * wave
		badges[i].rotation.y = .243 * wave
		pulse[i].position.y = 3.286 + .149 * wave
		pulse[i].scale = Vector3.ONE * clampf(distance / 12., 1., 1.9)
	for piece: Dictionary in pickups.values():
		if piece.stage > next:
			continue
		if piece.air:
			var at: Vector3 = piece.at
			piece.node.visible = at.z < cam.position.z - 4.
			piece.node.rotation.z = .116 * sin(t * 2.6 + at.z * .46)
			continue
		if piece.value == 5:
			# Always show the crystal's full gold circle. A free rotation can
			# turn the prize edge-on right as a player comes up to the pad.
			var range_z: float = cam.position.z - piece.at.z
			piece.node.visible = range_z > .81
			piece.node.scale = Vector3.ONE * clampf(range_z / 6.1, .084, 1.)
			var eye: Vector3 = cam.position - piece.at
			piece.node.rotation.y = atan2(eye.x, eye.z) + .139 * sin(t * 1.9)
			piece.node.rotation.x = -atan2(eye.y, Vector2(eye.x, eye.z).length())
		else:
			piece.node.rotation.y = .723 * sin(t * 1.921 + piece.at.z)
		piece.node.position.y = piece.at.y + .114 * sin(t * 3.1 + piece.at.z * .6)
	for i in range(particles.size() - 1, -1, -1):
		var f := particles[i]
		f.age += dt
		if f.age >= f.life:
			particles.remove_at(i)
	for i in particles.size():
		var f := particles[i]
		f.dir.y -= 9.5 * dt
		f.at += f.dir * dt
		var basis := Basis.from_euler(Vector3(6., 4., 8.) * f.age)
		var size: Vector3 = f.size * (1. - f.age / f.life)
		confetti.set_instance_transform(i, Transform3D(basis.scaled_local(size), f.at))
		confetti.set_instance_custom_data(i, f.colour)
	confetti.visible_instance_count = particles.size()
