extends RefCounted

## Once per adventure. The last station sends up a different constellation.
## All points share one mesh and draw call. The sky is above the island,
## with enough room left for the collector, Pip and the restored landmark.
const Places := preload("res://world/attractions.gd")
const Y := Vector3.UP
const TEAL := Color("57f5ff")
const PINK := Color("ff2368")
const ROSE := Color("ff96da")
const WHITE := Color("fffce2")
const GOLD := Color("ffae1b")
const LEAF := Color("45ffc5")
const PLUM := Color("933fff")

var episode := -1
var reduced := false
var batch := MultiMesh.new()
var light := MultiMesh.new()
var ends := PackedVector3Array()
var colours := PackedColorArray()
var starts := PackedFloat32Array()
var scales := PackedFloat32Array()
var launch := Vector3.ZERO
var side := 1.
var offset := .076
var size := 1.52


func setup(places: Places) -> void:
	var b := places.b
	if b.zone != 2 or b.leg != 2:
		return
	episode = b.episode
	side = places.geo.opposite
	reduced = b.reduced
	if episode == 5:
		size = 1.27
		offset = .126
	if reduced:
		# The close camera leaves a smaller gap above the treetops.
		offset = .047 if episode == 5 else 0.
	match episode:
		0:
			_paw()
		1:
			_festival()
		2:
			_heart()
		3:
			_ship()
		4:
			_moth()
		5:
			_sky()
	var points := SphereMesh.new()
	points.radius = 1.
	points.height = 2.
	points.radial_segments = 6
	points.rings = 2
	_mount(places.root, batch, points, places.k.opaque)
	_mount(places.root, light, QuadMesh.new(), places.k.soft)
	launch = places.prop_rows[2].position + Y * 2.7
	for i in ends.size():
		var colour := colours[i]
		batch.set_instance_custom_data(i, colour)
		colour.a = .27
		light.set_instance_custom_data(i, colour)


func _mount(root: Node3D, instances: MultiMesh, mesh: Mesh, material: Material) -> void:
	instances.mesh = mesh
	instances.transform_format = MultiMesh.TRANSFORM_3D
	instances.use_custom_data = true
	instances.instance_count = ends.size()
	instances.visible_instance_count = 0
	var stars := MultiMeshInstance3D.new()
	stars.multimesh = instances
	stars.material_override = material
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(stars)


func dot(point: Vector2, c: Color, delay: float, radius := .075) -> void:
	ends.append(Vector3(point.x, point.y, sin(ends.size() * 2.38) * .071))
	colours.append(c)
	starts.append(delay)
	scales.append(radius)


func oval(at: Vector2, w: float, h: float, tilt: float, color: Color, n: int, delay: float) -> void:
	for i in n:
		var theta := TAU * i / n
		dot(at + Vector2(w * cos(theta), h * sin(theta)).rotated(tilt), WHITE if i % 5 == 1 else color, delay)


func line(a: Vector2, b: Vector2, c: Color, time: float, radius := .072) -> void:
	var steps := maxi(1, roundi(a.distance_to(b) / .169))
	for i in steps:
		dot(a.lerp(b, float(i) / steps), c, time + i * .012, radius)


func _paw() -> void:
	oval(Vector2(0, -.331), .816, .541, 0., GOLD, 26, .36)
	for x: float in [-1., 1.]:
		oval(Vector2(.338 * x, .638), .188, .38, -x * .196, TEAL, 12, .599)
		oval(Vector2(.964 * x, .291), .18, .319, -x * .53, ROSE, 10, .713)
	_star(Vector2(-1.819, -.112), .382, GOLD, .657)
	_star(Vector2(1.777, -.177), .359, LEAF, .779)


func _festival() -> void:
	var locations := [Vector2(-1.892, -.327), Vector2(.153, .227), Vector2(1.834, -.587)]
	for j in 3:
		for i in 12:
			var dir := Vector2.from_angle(i * TAU / 12. + j * .177)
			for k in 4:
				var colour: Color = [PINK, TEAL, GOLD][j]
				dot(
					locations[j] + dir * (.304 + .177 * k),
					colour if k % 3 else WHITE,
					.283 + j * .266 + k * .025,
					.058 + k * .009
				)


func _heart() -> void:
	for i in 52:
		var a := TAU * i / 52.
		var p := Vector2(
			16. * pow(sin(a), 3.), 13. * cos(a) - 5. * cos(2. * a) - 2. * cos(3. * a) - cos(4. * a) + 2.
		)
		dot(p * .074, PINK if i % 4 else WHITE, .37 + i * .007, .097)
		if i % 2 == 0:
			dot(p * .051, ROSE, .578 + i * .007, .052)
	for x: float in [-1., 1.]:
		_star(Vector2(x * 1.873, .38), .33, TEAL, .708)


func _ship() -> void:
	line(Vector2(-1.298, -.225), Vector2(1.389, -.225), TEAL, .377)
	line(Vector2(1.389, -.225), Vector2(.716, -.961), GOLD, .422)
	line(Vector2(.716, -.961), Vector2(-.728, -.961), GOLD, .514)
	line(Vector2(-.728, -.961), Vector2(-1.298, -.225), GOLD, .591)
	line(Vector2(-.196, -.225), Vector2(-.196, 1.121), WHITE, .473)
	line(Vector2(-.196, 1.121), Vector2(.941, -.052), WHITE, .529)
	line(Vector2(.941, -.052), Vector2(-.196, -.052), WHITE, .659)
	line(Vector2(-.196, 1.121), Vector2(-.823, .912), PINK, .766, .114)


func _moth() -> void:
	for x: float in [-1., 1.]:
		oval(Vector2(x * .701, .428), .37, .782, -x * .723, WHITE, 20, .344)
		oval(Vector2(x * .516, -.578), .271, .485, x * .764, TEAL, 16, .446)
		dot(Vector2(.692 * x, .424), PLUM, .708, .15)
		line(Vector2(0., .533), Vector2(x * .331, 1.05), GOLD, .611)
	line(Vector2(0., -.779), Vector2(0., .596), GOLD, .39, .11)


func _star(at: Vector2, radius: float, color: Color, time: float) -> void:
	for i in 10:
		var angle := i * PI * .2 + PI * .5
		dot(
			at + Vector2.from_angle(angle) * radius * (1. if i % 2 == 0 else .498), color, time + i * .01, .07
		)
	dot(at, WHITE, time + .15, .125)


func _sky() -> void:
	var trail := [
		Vector2(-2.898, -.477),
		Vector2(-2.041, .622),
		Vector2(-.798, .38),
		Vector2(.034, -.521),
		Vector2(1.396, -.31),
		Vector2(2.446, .727)
	]
	for i in 6:
		if i > 0:
			line(trail[i - 1], trail[i], WHITE, .302 + .128 * i, .043)
		_star(trail[i], .373, [GOLD, PINK, LEAF, TEAL, ROSE, GOLD][i], .274 + .128 * i)


func tick(landing: float, camera: Camera3D) -> void:
	if episode < 0 or landing <= 0.:
		return
	if reduced and batch.visible_instance_count != 0:
		return
	var screen := camera.get_viewport().get_visible_rect().size
	var sky := Vector2(.5 + side * offset, .121 if reduced else .176)
	var center := camera.project_position(screen * sky, 18.)
	for i in ends.size():
		var delay := starts[i]
		var t := 1. if reduced else smoothstep(delay * .841, delay * .841 + .79, landing)
		var pos := launch.lerp(center + ends[i] * size, t)
		var r := scales[i] * size * (1. if reduced else .943 + .13 * sin(i * 1.129 + landing * 5.2))
		if t < 1.:
			pos += Vector3(side * 1.623, 1.911, .32) * sin(t * PI)
			r *= .453 + .547 * t
			if t == 0.:
				r = .0001
		batch.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * r), pos))
		light.set_instance_transform(i, Transform3D(camera.basis.scaled(Vector3.ONE * r * 5.422), pos))
	batch.visible_instance_count = ends.size()
	light.visible_instance_count = ends.size()
