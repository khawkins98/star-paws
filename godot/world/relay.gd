extends RefCounted

## A solved station sends light to its landmark. Players may also play
## catch with Bit there. It costs nothing and never changes a story flag.
const Kit := preload("res://world/kit.gd")
const Places := preload("res://world/attractions.gd")
const Beacons := preload("res://world/beacons.gd")
const Discovery := preload("res://world/discovery.gd")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.ZERO
const F := Vector3.BACK
const L := Kit.LEMON
const C := Kit.ICE
const H := Kit.HONEY
const W := Kit.SNOW
const AMBER := Color("bd652c")
const HOT_PINK := Color("f9286c")
const TRAIL := 14
const PULSE_TIME := .442
const PASS_TIME := 1.512

var props: Places
var beacons: Beacons
var bit: Node3D
var pulse: Node3D
var arc := MultiMesh.new()
var parcel: Node3D
var wings: Array[Node3D] = []
var spark_at := -1
var tossing := -1
var tapped := -1
var from := Vector3.ZERO
var start := Vector3.ZERO
var target := Vector3.ZERO
var held := -1
var elapsed := 0.
var age := 0.
var catches := 0
var passes := 0
var cooldown := 0.
var bounce := 0.
var wave := 0.
var reduced := false


func setup(set_pieces: Places, items: Beacons, droid: Node3D) -> void:
	props = set_pieces
	beacons = items
	bit = droid
	reduced = props.b.reduced
	var k := props.k
	pulse = k.node(props.root)
	pulse.hide()
	k.ball(Z, .231, L, 1., 9)
	k.halo(Z, .761, .761, H, .81)
	k.flush(pulse)
	arc.transform_format = MultiMesh.TRANSFORM_3D
	arc.use_custom_data = true
	var mote := SphereMesh.new()
	mote.radius = 1.
	mote.height = 2.
	mote.radial_segments = 7
	mote.rings = 3
	arc.mesh = mote
	arc.instance_count = TRAIL
	arc.visible_instance_count = 0
	var ribbon := MultiMeshInstance3D.new()
	ribbon.multimesh = arc
	ribbon.material_override = k.opaque
	ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	props.root.add_child(ribbon)
	for i in TRAIL:
		var tint := L.lerp(C, i / float(TRAIL))
		arc.set_instance_custom_data(i, tint)
	parcel = k.node(props.root)
	parcel.hide()
	_model(k, props.b.episode)


func _model(k: Kit, episode: int) -> void:
	match episode:
		0:
			k.ball(Z, .341, H, .61)
			k.orb(F * .151, Vector3(.279, .284, .221), L, Z, .93)
			for i in 5:
				var axis := Vector3(sin(TAU * i / 5.), cos(TAU * i / 5.), 0.)
				k.rod(axis * .202, axis * .562, .197, H, .024, .72, 7)
		1:
			k.orb(Z, Vector3(.482, .478, .128), AMBER)
			k.orb(F * .038, Vector3(.453, .457, .129), Color("ffbf5b"))
			for j in 7:
				var pos := Vector3(cos(j * 2.39), sin(j * 2.39), 0) * (.05 + j * .051)
				k.ball(pos + F * (.153 - .003 * j), .063, Color("713046"))
		2:
			k.block(Z, Vector3(.874, .591, .121), H)
			k.block(F * .058, Vector3(.765, .474, .075), W)
			for x: float in [-1., 1.]:
				k.rod(Vector3(.346 * x, .183, .111), Vector3(0, 0, .111), .023, Kit.BLUE)
			k.ball(F * .12, .111, HOT_PINK)
		3:
			var face := Vector3(PI * .5, 0, 0)
			k.ring(Z, .419, .038, C, face, .78, 24)
			k.ring(-Y * .028, .384, .017, Color("fb9dff"), face, .68, 24)
			k.halo(Z, .627, .62, C, .51)
			k.rod(Vector3(-.278, .147, .13), Vector3(-.164, .286, .13), .04, W, -1, .91)
			k.ball(Vector3(.229, -.16, .13), .064, W, .91)
		4:
			for x: float in [-1., 1.]:
				k.rod(Vector3(.249 * x, .07, -.364), F * .614, .284, W, .014, .254, 3)
				k.rod(Vector3(.081 * x, -.104, -.372), F * .608, .127, C, .022, .51, 3)
			k.rod(Vector3(0, -.116, -.376), F * .614, .113, Kit.BLUE, .014, .1, 3)
		5:
			k.orb(Z, Vector3(.084, .221, .073), Kit.DARK)
			k.ball(Y * .178, .109, H)
			for x: float in [-1., 1.]:
				k.rod(Y * .229, Vector3(x * .167, .412, 0), .017, Kit.DARK)
				var wing := k.node(parcel)
				k.flush(parcel)
				k.orb(Vector3(x * .265, .123, 0), Vector3(.148, .334, .051), C, F * (-x * .76), .63)
				k.orb(Vector3(x * .24, -.156, 0), Vector3(.122, .198, .054), W, F * (x * .786), .55)
				k.orb(Vector3(x * .311, .176, .041), Vector3(.081, .128, .03), Kit.BLUE, F * (-x * .776), .44)
				k.flush(wing)
				wings.append(wing)
	k.halo(Z, .841, .841, C if episode > 1 else H, .42)
	k.flush(parcel)


func focus(i: int) -> Vector3:
	return props.prop_rows[i].position + Y * (1.922 * props.sizes[i]) + F * .278


func power(i: int) -> String:
	parcel.hide()
	tossing = -1
	tapped = -1
	start = props.geo.goals[i] + Y * 1.887
	target = focus(i)
	elapsed = 0.
	if not reduced:
		spark_at = i
		pulse.position = start
		pulse.show()
	else:
		spark_at = -1
	if i == 2 and props.b.zone == 2 and props.b.leg == 2:
		return Discovery.FINISH[props.b.episode]
	return Discovery.cue(props.scenes[i], true, props.b.zone)


func _arc(u: float) -> Vector3:
	var h := sin(u * PI)
	return start.lerp(target, u) + Y * h * 1.238 + F * h * .778


func _glow(dt: float) -> bool:
	elapsed += dt
	var u := elapsed / PULSE_TIME
	if u >= 1.:
		props.bump(spark_at)
		beacons.spray(target, 17, props.b.accent)
		pulse.hide()
		arc.visible_instance_count = 0
		spark_at = -1
		return true
	pulse.position = _arc(u)
	arc.visible_instance_count = TRAIL
	for i in TRAIL:
		var a: float = i / float(TRAIL)
		var radius := .116 * (1. - a * .7)
		var mid := maxf(.0, u - .43 * a)
		arc.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * radius), _arc(mid)))
	return false


func in_view(cam: Camera3D, i: int) -> bool:
	if not props.prop_rows[i].visible or cam.is_position_behind(focus(i)):
		return false
	var range_z := cam.position.z - focus(i).z
	return range_z > 2.9 and range_z < 24.


func touches_parcel(cam: Camera3D, tap: Vector2, h: float) -> bool:
	if tossing < 0 or cam.is_position_behind(parcel.position):
		return false
	var centre := cam.unproject_position(parcel.position)
	var edge := parcel.position + X * (.651 * parcel.scale.x)
	var span := centre.distance_to(cam.unproject_position(edge))
	var closest := centre
	if not reduced:
		# Include the last fraction of the arc, where the finger aimed.
		var recent := _flight(maxf(0., age - .16) / PASS_TIME, bit.global_position)
		if not cam.is_position_behind(recent):
			closest = Geometry2D.get_closest_point_to_segment(tap, centre, cam.unproject_position(recent))
	return tap.distance_to(closest) < maxf(h * .044, span)


func touched(cam: Camera3D, screen: Vector2, h: float, stage: int) -> int:
	for i in range(stage, -1, -1):
		if not in_view(cam, i):
			continue
		var point := focus(i)
		var scale := props.sizes[i]
		var side := cam.unproject_position(point + X * scale * 1.54)
		var middle := cam.unproject_position(point)
		var top := cam.unproject_position(point + Y * scale * 1.07)
		var closest := Geometry2D.get_closest_point_to_segment(screen, middle, top)
		if closest.distance_to(screen) < maxf(h * .051, side.distance_to(middle)):
			return i
	return -1


func nearest(hero: Vector3, stage: int) -> int:
	var which := -1
	var d := INF
	for i in stage + 1:
		var dist := hero.distance_squared_to(props.prop_rows[i].position)
		if dist < d:
			d = dist
			which = i
	return which


func approached(hero: Vector3, stage: int) -> int:
	var i := nearest(hero, stage)
	var distance := hero.distance_to(props.prop_rows[i].position)
	if i != held and distance < 2.58 and i != tapped:
		held = i
		return i
	if distance > 3.32:
		held = -1
		tapped = -1
	return -1


func inspect(i: int, stage: int, hero: Vector3) -> String:
	if cooldown > 0. or spark_at >= 0 or i < 0:
		return ""
	tapped = i
	cooldown = .372
	props.bump(i)
	var juggling := tossing >= 0 and age < PASS_TIME
	passes = passes + 1 if juggling else 1
	from = parcel.position if juggling else focus(i)
	if from.distance_to(hero) > 13. or from.z > hero.z + 1.:
		from = hero + Vector3(-1.22, 1.22, -.517)
	age = 0.
	tossing = i
	beacons.spray(from, 7, Kit.LEMON)
	parcel.show()
	if reduced:
		parcel.position = bit.global_position + Y
		parcel.rotation = Vector3(-.562, .376, .05) if props.b.episode == 4 else Z
	else:
		parcel.position = from
	if juggling:
		return "Pass %d! Tap it again!" % passes
	return Discovery.cue(props.scenes[i], i < stage, props.b.zone)


func _flight(u: float, pos: Vector3) -> Vector3:
	var h := 4. * u * (1. - u)
	var mid := from.lerp(pos, u)
	mid.y += minf(4.05 - mid.y, 1.93) * h
	mid.x += h * (.406 if pos.x > from.x else -.406)
	mid.z += h * .38
	return mid


func _pass(dt: float) -> bool:
	age += dt
	var u := clampf(age / PASS_TIME, 0., 1.)
	if u >= 1.:
		tossing = -1
		catches += 1
		bounce = 0. if reduced else 1.
		beacons.spray(bit.global_position, 12, C)
		parcel.hide()
		return true
	if reduced:
		parcel.position = bit.global_position + Y
		return false
	var h := 4. * u * (1. - u)
	var pos := bit.global_position
	var curve := 1. if pos.x > from.x else -1.
	parcel.position = _flight(u, pos)
	parcel.scale = Vector3.ONE * (.662 + .76 * h - .398 * u) * (1.36 if props.b.episode == 4 else 1.)
	parcel.rotation = (
		Vector3(-.69, .448 * curve, h * .452)
		if props.b.episode == 4
		else Vector3(.026, .178 * sin(u * TAU), h * .488 * curve)
	)
	for i in wings.size():
		wings[i].rotation.y = sin(age * 11.) * (.709 if i == 0 else -.709)
	return false


func tick(dt: float) -> String:
	cooldown = maxf(0., cooldown - dt)
	bounce = maxf(0., bounce - dt * 1.41)
	wave = sin(bounce * PI)
	if spark_at >= 0 and _glow(dt):
		return "place"
	if tossing >= 0 and _pass(dt):
		return "trade"
	return ""
