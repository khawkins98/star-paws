extends RefCounted

## Gold is always a collectible, cyan always signals a burst of speed.
const Batch = preload("res://flight/batch.gd")
const Route = preload("res://flight/route.gd")
const O := Vector3.ZERO
const CREAM := 0xfffcf1
const CITRUS := 0xffaa00
const NAVY := 0x11205b
const FRIENDS := [0xff994a, 0x66e6d9, 0xfa7aad, 0xa784ff, 0x56bfff]

var companions: Array[Mesh] = []
var orbit: Mesh


func configure(parent: Node3D, route: Route) -> void:
	var mat := Batch.material(0xfde08f, 0.12, 0.0, true)
	var star := _star().mesh(mat)
	var hoop := _hoop(false).mesh(mat)
	orbit = _hoop(true).mesh(mat)
	for i in route.junctions.size():
		var ink: int = FRIENDS[(i + route.zone + route.episode) % FRIENDS.size()]
		companions.append(_friend(ink).mesh(mat))
	for item in route.targets:
		var model: Mesh = star if item.kind == Route.STAR else hoop
		if item.kind == Route.BUDDY:
			item.node = Batch.put(parent, orbit)
			Batch.put(item.node, companions[item.fork], Vector3(0, 0.28, 0), 1.21)
		else:
			item.node = Batch.put(parent, model)
		item.node.position = route.center(item.distance) + Vector3(item.lane.x, item.lane.y, 0)
		item.node.hide()


func _star() -> Batch:
	var b := Batch.new(1)
	var shape := PackedVector2Array()
	for i in 8:
		var a := PI * i / 4
		var point := Vector2(cos(a) * 0.925, sin(a))
		shape.append(point * (0.432 if i % 2 else 1.0))
	# Fan triangulation at the centre keeps the deep notches in the star.
	for layer in 3:
		var size: float = [1.0, 0.826, 0.548][layer]
		var ink: int = [0xff7f00, 0xffd51a, 0xfffdec][layer]
		var edge: int = [0xde4a03, 0xffab09, 0xffed68][layer]
		var z := 0.19 * layer
		for i in 8:
			var p := shape[i] * size
			var q := shape[(i + 1) % 8] * size
			var a := Vector3(p.x, p.y, z)
			var c := Vector3(q.x, q.y, z)
			var h := Vector3(0, 0, z + 0.155)
			var n := (a - h).cross(c - h).normalized()
			var start := b.points.size()
			b.vertex(a, n, Batch.tint(ink, 0.74))
			b.vertex(c, n, Batch.tint(ink, 0.74))
			b.vertex(h, n, Batch.tint(CREAM if layer == 2 else ink, 1))
			b.triangle(start, start + 1, start + 2)
			b.panel(c, a, a - Vector3.BACK * 0.19, c - Vector3.BACK * 0.19, Batch.tint(edge, 0.8))
	return b


func _hoop(gold: bool) -> Batch:
	var b := Batch.new(1)
	var color := 0xffb505 if gold else 0x00ffe1
	var edge := 0xca521d if gold else 0x0d568f
	var radius := 3.14
	b.ring(edge, O, radius, 0.295, O, 0.43, 40, 7)
	b.ring(color, Vector3.BACK * 0.206, radius, 0.199, O, 1, 40)
	b.ring(CREAM, Vector3.BACK * 0.38, radius, 0.064, O, 1, 40, 5)
	for i in 8:
		var a := i * TAU / 8
		var p := Vector3(cos(a), sin(a), 0) * 3.35
		b.ring(CREAM, Vector3.BACK * 0.183, 3.349, 0.143, Vector3(0, 0, a + 0.205), 0.91, 6, 5, 0.383)
		b.orb(color, p + Vector3.BACK * 0.26, Vector3(0.27, 0.22, 0.24), Vector3(0, 0, a), 0.91, 8, 4)
	if gold:
		var paw := Vector3(0, -2.14, 0.32)
		b.tube(edge, paw, 0.874, 0.874, 0.16, Batch.Z_AXIS, 0.63, 20)
		b.tube(color, paw + Vector3.BACK * 0.075, 0.78, 0.78, 0.14, Batch.Z_AXIS, 0.91, 20)
		b.orb(CREAM, paw + Vector3(0, -0.19, 0.15), Vector3(0.373, 0.28, 0.072), O, 1)
		for s: int in [-1, 1]:
			b.orb(
				CREAM,
				paw + Vector3(s * 0.183, 0.36, 0.15),
				Vector3(0.146, 0.197, 0.069),
				Vector3(0, 0, -0.136 * s),
				1
			)
			b.orb(
				CREAM,
				paw + Vector3(s * 0.493, 0.094, 0.15),
				Vector3(0.118, 0.18, 0.069),
				Vector3(0, 0, -0.42 * s),
				1
			)
	else:
		for s: int in [-1, 1]:
			for i in 2:
				b.box(
					0xc9ffff,
					Vector3(s * 0.391, -2.46 + i * 0.54, 0.31),
					Vector3(1.03, 0.26, 0.135),
					Vector3(0, 0, -s * 0.58),
					1
				)
	return b


func _friend(ink: int) -> Batch:
	var b := Batch.new(1)
	var head := Vector3(0, 0.06, 0)
	b.orb(ink, head, Vector3(1.09, 0.92, 0.82), O, 0.37, 16, 10)
	for side: int in [-1, 1]:
		var tilt := Vector3(0, 0, -0.39 * side)
		b.tube(ink, Vector3(0.71 * side, 0.89, 0), 0.47, 0.034, 0.94, tilt, 0.39, 7)
		b.tube(0xff6d89, Vector3(0.732 * side, 0.928, 0.225), 0.27, 0.025, 0.653, tilt, 0.46, 7)
		b.orb(CREAM, Vector3(side * 0.234, -0.226, 0.661), Vector3(0.372, 0.292, 0.154), O, 0.69, 9, 6)
		var eye := Vector3(side * 0.416, 0.159, 0.723)
		b.orb(NAVY, eye, Vector3(0.135, 0.198, 0.1), O, 1, 9, 6)
		b.orb(CREAM, eye + Vector3(0.021, 0.071, 0.096), Vector3.ONE * 0.054, O, 1, 7, 4)
		b.orb(0xff6d83, Vector3(side * 0.681, -0.101, 0.615), Vector3(0.157, 0.093, 0.084), O, 0.82, 7, 4)
		b.orb(CREAM, Vector3(side * 0.71, -0.79, 0.305), Vector3(0.273, 0.235, 0.294), O, 0.61, 8, 5)
	b.orb(NAVY, Vector3(0, -0.088, 0.817), Vector3(0.125, 0.082, 0.062), O, 1)
	b.tube(0x116caa, Vector3(0, -0.994, 0), 0.57, 1.176, 0.527, O, 0.13, 18, true)
	b.tube(NAVY, Vector3(0, -0.728, 0), 1.22, 1.22, 0.13, O, 0.16, 18, true)
	b.tube(0x40ffff, Vector3(0, -0.848, 0), 1.081, 1.113, 0.106, O, 1, 18)
	return b
