extends Node3D

## A moving foreground in the sky. Each wildlife encounter uses a single
## reusable formation. Their path crosses above the collecting lanes.
const Batch = preload("res://flight/batch.gd")
const Biome = preload("res://flight/biome.gd")
const Route = preload("res://flight/route.gd")
const O := Vector3.ZERO
const CREAM := 0xfff3d9
const STEEL := 0x314379
const INK := 0x142351
const COPPER := 0xe46934
const LAMP := 0xffc448
const ICE := 0x67ffff
const SIDE := Vector3(0, 0, PI / 2)

var route: Route
var t: Biome
var bodies: Array[Node3D] = []
var _encounter := -1
var _speed := 1.0


func configure(course: Route, palette: Biome) -> void:
	route = course
	t = palette
	var main := Batch.new(1)
	var left := Batch.new(1)
	var right := Batch.new(1)
	var pieces := 1
	match route.episode:
		0:
			_whale(main, left, right)
			pieces = 2 if route.zone == 2 else 1
		1:
			_blimp(main, left, right)
		2:
			_listener(main, left, right)
		3:
			_submarine(main, left, right)
		4:
			_flying_book(main, left, right)
			pieces = 2
		5:
			_moth(main, left, right)
			pieces = 3
	var mat := Batch.material(t.horizon, t.dusk, 0.84)
	var meshes := [main.mesh(mat), left.mesh(mat), right.mesh(mat)]
	for i in pieces:
		var actor := Node3D.new()
		for shape in meshes:
			Batch.put(actor, shape)
		add_child(actor)
		bodies.append(actor)
	hide()


func update(distance: float) -> void:
	var start := 23.0 + route.leg * 8
	var elapsed := distance - start
	if elapsed < 0:
		hide()
		return
	var encounter := floori(elapsed / 176.0)
	var tick := elapsed - encounter * 176.0
	if tick > 108 or encounter >= 4:
		hide()
		return
	show()
	if encounter != _encounter:
		_encounter = encounter
		_speed = 0.79 + 0.12 * ((encounter + route.zone) % 4)
	var side := 1.0 if (encounter + route.leg) % 2 == 0 else -1.0
	var depth := 85.0 - tick
	var now := distance / 18.0
	var strength := 0.0 if route.reduced else 1.0
	for i in bodies.size():
		var actor := bodies[i]
		var phase := now * _speed + 0.41 * i
		var lag := i * (5.3 if route.episode == 5 else 7.5)
		var x := ((tick - 48.5) * 0.43 - lag) * side
		var y := 8.19 + 1.17 * sin(phase * 1.6) * strength + 0.91 * i
		if i == 2:
			y -= 3.32
		var d := distance + depth - 2.37 * i
		var size := 1.0 if not i else 0.68
		actor.position = route.center(d) + Vector3(x, y, 0)
		actor.rotation.y = (-0.21 if side > 0 else PI + 0.21) + strength * sin(phase * 1.23) * 0.12
		actor.rotation.z = cos(phase * 1.6) * 0.12 * strength
		actor.scale = Vector3.ONE * size * maxf(0.001, smoothstep(0, 14, tick))
		var a: MeshInstance3D = actor.get_child(1)
		var b: MeshInstance3D = actor.get_child(2)
		match route.episode:
			0:
				a.rotation.x = sin(phase * 3.48) * 0.49 * strength
				b.rotation.x = -a.rotation.x
			1, 3:
				a.rotation.x = now * 8.21 * strength
				b.rotation.x = -a.rotation.x
			2:
				a.rotation.y = now * 1.46 * strength
				b.rotation.z = now * 1.74 * strength
			4, 5:
				var rate := 4.52 if route.episode == 4 else 6.7
				a.rotation.x = -0.31 + sin(phase * rate) * 0.69 * strength
				b.rotation.x = -a.rotation.x


## A pair of independently flapping fins and a forked tail.
func _whale(body: Batch, a: Batch, b: Batch) -> void:
	var color: int = [0x2479e2, 0xce4278, 0x7758d9][route.zone]
	body.orb(color, Vector3(0.41, 0, 0), Vector3(3.43, 1.67, 1.61), O, 0.1, 18, 9)
	body.orb(CREAM, Vector3(0.76, -0.61, 0), Vector3(2.94, 1.21, 1.39), O, 0.24, 16, 8)
	body.orb(color, Vector3(-2.41, 0.28, 0), Vector3(2.4, 0.89, 0.86), Vector3(0, 0, -0.211), 0.17, 12, 6)
	body.orb(t.gem, Vector3(-4.51, 0.88, 0), Vector3(0.47, 0.36, 0.57), O, 0.41)
	for s: int in [-1, 1]:
		var fin := a if s > 0 else b
		var eye := Vector3(2.57, 0.073, s * 1.23)
		body.orb(INK, eye, Vector3(0.241, 0.328, 0.188), O, 1, 9, 6)
		body.orb(0xffffff, eye + Vector3(0.023, 0.107, s * 0.171), Vector3.ONE * 0.092, O, 1, 7, 4)
		body.orb(0xff8894, Vector3(2.23, -0.279, s * 1.33), Vector3(0.31, 0.131, 0.14), O, 0.76, 8, 4)
		for j in 4:
			body.orb(
				ICE,
				Vector3(1.47 - j * 0.64, 0.6, s * (1.4 - 0.048 * absf(j - 1.6))),
				Vector3.ONE * 0.14,
				O,
				1,
				6,
				4
			)
		var tilt := Vector3(s * 0.11, -s * 0.72, 0.21)
		fin.orb(color, Vector3(-0.49, -0.41, s * 1.95), Vector3(0.88, 0.359, 2.1), tilt, 0.2, 12, 6)
		fin.orb(ICE, Vector3(-1.09, -0.78, s * 2.71), Vector3(0.54, 0.171, 0.89), tilt, 0.82)
		body.orb(
			color,
			Vector3(-4.94, 1.02, s * 0.86),
			Vector3(0.897, 0.31, 1.84),
			Vector3(-s * 0.25, -s * 0.57, 0),
			0.21
		)
	body.orb(t.gem, Vector3(1.29, 1.92, 0), Vector3.ONE * 0.26, O, 0.79, 7, 4)
	body.orb(ICE, Vector3(0.94, 2.51, 0), Vector3.ONE * 0.169, O, 0.92, 7, 4)


func _fan(b: Batch, x: float, color: int) -> void:
	for i in 3:
		var a := TAU * i / 3
		var p := Vector3(x, cos(a) * 0.71, sin(a) * 0.71)
		b.orb(color, p, Vector3(0.11, 0.721, 0.196), Vector3(a, 0, 0), 0.16, 7, 4)
	b.tube(COPPER, Vector3(x, 0, 0), 0.301, 0.34, 0.51, SIDE)


func _blimp(body: Batch, a: Batch, b: Batch) -> void:
	var hull := Vector3(4.41, 1.84, 1.83)
	var rot := Vector3(0, 0, PI / 2)
	for i in 9:
		var ink := 0xf04766 if i % 2 == 0 else CREAM
		body.orb(ink, O, Vector3(1.84, hull.x, 1.83), rot, 0.21, 16, 2, i * PI / 9, (i + 1) * PI / 9)
	for s: int in [-1, 1]:
		body.box(STEEL, Vector3(s * 1.61, -2.14, 0), Vector3(0.129, 1.37, 0.134))
		body.box(LAMP, Vector3(-3.71, 0.787 * s, 0), Vector3(1.44, 2.11, 0.126), Vector3(0, 0, 0.43 * s))
	body.box(COPPER, Vector3(0, -2.98, 0), Vector3(3.92, 1.104, 1.73), O, 0.12, 0.153)
	for i in range(-2, 3):
		body.box(ICE, Vector3(i * 0.71, -2.879, 0), Vector3(0.53, 0.51, 1.75), O, 0.82)
	_fan(a, -4.41, STEEL)
	_fan(b, -4.69, LAMP)


func _listener(body: Batch, a: Batch, b: Batch) -> void:
	body.orb(0xa6c8fc, O, Vector3(2.07, 1.91, 1.81), O, 0.22, 15, 8)
	for s: int in [-1, 1]:
		body.orb(INK, Vector3(0.57, 0, s * 1.33), Vector3(1.58, 1.19, 0.59))
		for i in [-1, 1]:
			body.orb(
				ICE, Vector3(0.69 + 0.57 * i, 0.109, s * (1.9 - 0.11 * i)), Vector3(0.193, 0.461, 0.15), O, 1
			)
	body.tube(STEEL, Vector3(0, 2.19, 0), 0.095, 0.075, 1.16)
	body.orb(0xff2b76, Vector3(0, 2.83, 0), Vector3.ONE * 0.315, O, 1)
	a.ring(t.gem, O, 2.71, 0.13, Vector3(1.13, 0, 0), 0.94, 24, 5)
	a.orb(ICE, Vector3.RIGHT * 2.71, Vector3.ONE * 0.23, O, 1)
	b.ring(t.light, O, 3.18, 0.089, Vector3(0, 0.64, 0), 1, 24, 5)
	b.orb(t.gem, Vector3.UP * 3.18, Vector3.ONE * 0.26, O, 1)


func _submarine(body: Batch, a: Batch, b: Batch) -> void:
	body.orb(0xffba24, O, Vector3(3.95, 1.76, 1.73), O, 0.16, 18, 8)
	body.orb(COPPER, Vector3(0, -0.53, 0), Vector3(3.69, 1.36, 1.59), O, 0.31, 16, 7)
	body.box(COPPER, Vector3(0.34, 1.81, 0), Vector3(2.19, 1.08, 1.39), O, 0.16, 0.21)
	body.tube(STEEL, Vector3(0.46, 2.67, 0), 0.21, 0.21, 1.51)
	body.tube(CREAM, Vector3(0.82, 3.42, 0), 0.311, 0.33, 1.08, SIDE)
	for s: int in [-1, 1]:
		for i in range(-1, 2):
			var p := Vector3(i * 1.47, 0.097, (1.72 - 0.146 * abs(i)) * s)
			body.tube(STEEL, p, 0.592, 0.592, 0.24, Batch.Z_AXIS)
			body.tube(ICE, p, 0.431, 0.431, 0.279, Batch.Z_AXIS, 0.85)
		body.box(STEEL, Vector3(-3.24, s * 0.67, 0), Vector3(0.9, 1.87, 0.26), Vector3(0, 0, s * 0.48))
	_fan(a, -4.09, LAMP)
	_fan(b, -4.36, COPPER)


func _flying_book(body: Batch, a: Batch, b: Batch) -> void:
	body.box(0xc32953, O, Vector3(3.23, 0.49, 0.39), O, 0.26, 0.106)
	for i in range(-2, 3):
		body.box(LAMP, Vector3(i * 0.69, 0, 0), Vector3(0.105, 0.538, 0.45), O, 0.47)
	for s: int in [-1, 1]:
		var wing := a if s > 0 else b
		wing.box(0xbc2a5c, Vector3(0, 0, 1.21 * s), Vector3(3.21, 0.162, 2.44), O, 0.22)
		wing.box(CREAM, Vector3(0, 0.241, 1.21 * s), Vector3(3.07, 0.31, 2.28), O, 0.37)
		for i in range(-2, 3):
			var p := Vector3(i * 0.604, 0.19, (2.86 - i * 0.211) * s)
			wing.orb(0xfff5e1, p, Vector3(0.438, 0.173, 1.36), Vector3(-s * 0.33, -s * 0.45, 0), 0.56, 8, 4)
			wing.box(LAMP, Vector3(i * 0.48, 0.41, 1.31 * s), Vector3(0.11, 0.053, 1.42), O, 0.36)
	body.bar(LAMP, Vector3(-1.41, 0, 0), Vector3(-3.89, -0.82, 0), 0.134)
	body.orb(t.light, Vector3(-3.94, -0.88, 0), Vector3.ONE * 0.33, O, 1)


func _moth(body: Batch, a: Batch, b: Batch) -> void:
	body.orb(STEEL, O, Vector3(1.89, 0.52, 0.52), O, 0.16, 11, 6)
	body.orb(CREAM, Vector3(1.39, 0.13, 0), Vector3.ONE * 0.64, O, 0.28, 10, 5)
	for s: int in [-1, 1]:
		var wing := a if s > 0 else b
		var q := Vector3(2.43, 1.13, 0.48 * s)
		body.bar(INK, Vector3(1.53, 0, 0), q, 0.064)
		body.orb(t.light, q, Vector3.ONE * 0.138, O, 1)
		body.orb(INK, Vector3(1.63, 0.24, s * 0.49), Vector3.ONE * 0.19, O, 0.8)
		for j in [-1, 1]:
			var p := Vector3(j * 1.02, 0, 1.54 * s)
			var r := Vector3(-s * 0.27, s * 0.3 * j, 0)
			var size := 1.0 if j > 0 else 0.81
			wing.orb(0xedfbff, p, Vector3(1.28, 0.19, 2.24) * size, r, 0.54, 11, 6)
			wing.orb(0x418cff, p, Vector3(1.07, 0.234, 1.94) * size, r, 0.71, 10, 6)
			wing.orb(
				t.gem, p + Vector3(0.23 * j, 0.151, 0.58 * s), Vector3(0.57, 0.268, 0.78) * size, r, 1, 9, 5
			)
