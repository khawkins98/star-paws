extends Node3D

const Batch = preload("res://flight/batch.gd")
const Biome = preload("res://flight/biome.gd")
const Route = preload("res://flight/route.gd")
const Island = preload("res://flight/island.gd")
const Landmarks = preload("res://flight/landmarks.gd")
const SkyArt = preload("res://flight/sky.gd")
const Caravan = preload("res://flight/caravan.gd")
const O := Vector3.ZERO


class Shelf:
	var node: MeshInstance3D
	var near_model: Mesh
	var far_model: Mesh
	var distance: float
	var remote: bool
	var detailed := true


var route: Route
var t: Biome
var rng := RandomNumberGenerator.new()
var material: ShaderMaterial
var caravan := Caravan.new()
var low_detail := false
var _terrain: Array[Shelf] = []


func configure(course: Route) -> void:
	route = course
	t = Biome.new(route.episode, route.zone)
	rng.seed = route.seed_value
	material = Batch.material(t.horizon, t.dusk)
	var sky := SkyArt.new()
	sky.configure(route, t)
	add_child(sky)
	caravan.configure(route, t)
	add_child(caravan)
	var hills: Array[Mesh] = []
	var distant: Array[Mesh] = []
	for i in 4:
		hills.append(Island.new(route, t, i, false).b.mesh(material))
		distant.append(Island.new(route, t, i, true).b.mesh(material))
	var cloud := _cloud()
	for i in 43:
		var d := 9.0 + i * 22.0
		for side: int in [-1, 1]:
			var s := rng.randf_range(0.98, 1.53)
			var variant := (i + route.leg + (1 if side > 0 else 0)) % 4
			var offset := 8 if side > 0 else 0
			var x := side * (9.6 + s * 5 + rng.randf() * 1.7)
			var y := rng.randf_range(-6.5, 2.4)
			var rotation_y := -side * rng.randf_range(0.55, 0.98)
			if i == 0:
				s = 1.18
				x = side * (13.7 if side < 0 else 17.3)
				y = -2.4 if side < 0 else -4.1
			var position_d := d + offset + rng.randf_range(0, 4)
			_place(hills[variant], position_d, x, y, s, rotation_y, distant[variant])
			_place(
				distant[rng.randi_range(0, 3)],
				d + rng.randf() * 8,
				side * rng.randf_range(37, 66),
				rng.randf_range(-14, 12),
				rng.randf_range(1.7, 3.14),
				rng.randf() * TAU
			)
			_place(
				cloud, d, side * rng.randf_range(12, 44), -14 - rng.randf() * 8, rng.randf_range(1.37, 2.3)
			)
		_place(cloud, d + 7, rng.randf_range(-5, 5), rng.randf_range(-17, -14), 1.46)
	_crossings()


func _place(model: Mesh, d: float, x: float, y: float, s: float, angle := 0.0, distant: Mesh = null) -> void:
	var shelf := Shelf.new()
	shelf.node = Batch.put(self, model, route.center(d) + Vector3(x, y, 0), s)
	shelf.node.rotation.y = angle
	shelf.near_model = model
	shelf.far_model = distant
	shelf.distance = d
	shelf.remote = absf(x) > 33 or (y < -10 and absf(x) > 7)
	_terrain.append(shelf)


func _cloud() -> Mesh:
	var b := Batch.new(1)
	for i in 9:
		var x := rng.randf_range(-6, 6)
		var p := Vector3(x, rng.randf() * 1.94 - absf(x) * 0.239, rng.randf_range(-3, 3))
		var s := rng.randf_range(1.2, 3.11)
		b.orb(t.cloud, p, Vector3(1.55, 1, 1) * s, O, 0.62, 8, 5, 0, PI, 0, TAU, t.horizon)
	return b.mesh(material)


func _crossings() -> void:
	var b := Batch.new()
	var landmarks := Landmarks.new(b, t, route.zone, false)
	match route.episode:
		0:
			# The old stone passages are overgrown with bright crystals.
			for side: int in [-1, 1]:
				for i in 6:
					var a := i * 0.252
					var p := Vector3(side * 10.48 * cos(a), 10.48 * sin(a), 0)
					var r := Vector3(0, 0, a * side)
					b.box(t.stone, p, Vector3(1.99, 2.54, 2.92), r)
					b.box(t.turf, p + Vector3.BACK * 1.49, Vector3(1.34, 2.49, 0.34), r)
					b.box(t.light, p + Vector3.BACK * 1.71, Vector3(0.35, 1.14, 0.18), r, 0.91)
				b.tube(t.stone, Vector3(side * 10.48, -5.3, 0), 1.72, 1.29, 9.3)
				b.tube(t.gem, Vector3(side * 10.48, -10.51, 0), 0, 1.07, 5.27, O, 0.55)
			b.orb(t.gem, Vector3(0, 10.48, 0), Vector3(2.04, 2.59, 2.13), O, 0.49, 7, 5)
		1:
			landmarks._lights(Vector3(0, 7.36, 0), 19.57, t.light)
			for side: int in [-1, 1]:
				b.tube(t.stone, Vector3(side * 9.79, 0, 0), 0.32, 0.22, 17.1)
				b.tube(t.light, Vector3(side * 9.79, 6.52, 0), 0.35, 0.35, 2.31, O, 1)
			if route.zone == 2:
				_railway()
		2:
			if route.zone == 1:
				b.orb(t.dark, Vector3(0, 15.46, 0), Vector3(22.7, 4.52, 9.1), O, 0, 9, 5)
				for i in range(-4, 5):
					var h := 5.86 + sin(i * 3.4)
					b.tube(
						t.gem, Vector3(i * 3.05, 13.43 - h * 0.5, sin(i * 1.89) * 3.1), 0, 1.61, h, O, 0.46, 6
					)
			else:
				b.ring(t.stone, O, 10.36, 0.53, O, 0, 24, 7)
				b.ring(t.light, O, 9.89, 0.16, O, 1, 32, 5)
				for i in 12:
					var a := TAU * i / 12
					var p := Vector3(cos(a), sin(a), 0) * 10.36
					b.box(t.gem, p, Vector3(1.38, 1.18, 1.28), Vector3(0, 0, a), 0.41)
		3:
			for side: int in [-1, 1]:
				var p := Vector3(12.42 * side, 0, 0)
				landmarks.gear(p, 3.42)
				b.bar(0xce552b, p, Vector3(8.27 * side, 8.29, 0), 0.29)
				b.bar(t.light, p, Vector3(8.27 * side, 8.29, 0), 0.21, 1)
			b.box(0xce552b, Vector3.UP * 8.34, Vector3(17, 0.88, 1.76))
		4:
			for i in range(-11, 12):
				var a := float(i)
				var h := 7.76 + 0.019 * a * a
				b.box(0x9a4e40, Vector3(a, h, 0), Vector3(0.91, 0.36, 3.81), Vector3(0, 0, 0.038 * a))
				b.box(
					0xffbf4f, Vector3(a, h + 1.89, 1.83), Vector3(1.19, 0.16, 0.16), Vector3(0, 0, 0.038 * a)
				)
				if i % 2 == 0:
					b.tube(0x8e4846, Vector3(a, h + 1, 1.83), 0.09, 0.09, 2)
				if i % 3 == 0:
					b.orb(t.leaf, Vector3(a, h - 0.44, 1.73), Vector3(1.24, 0.85, 0.93), O, 0, 7, 4)
		5:
			b.ring(t.stone, O, 10.73, 0.72, O, 0, 16, 6)
			b.ring(t.light, O, 10.19, 0.21, O, 1, 32, 5)
			for i in 8:
				var p := Vector3(cos(TAU * i / 8), sin(TAU * i / 8), 0) * 10.78
				landmarks.lantern(p, 0.79)
	var model := b.mesh(material)
	var spacing := 93 if route.episode == 2 and route.zone == 1 else 178
	for d in range(61, 822, spacing):
		_place(model, d, 0, 0, 1)


func _railway() -> void:
	var b := Batch.new()
	for i in 99:
		var a := route.center(i * 9.0) + Vector3.DOWN * 7.7
		var c := route.center(i * 9.0 + 9) + Vector3.DOWN * 7.7
		for side: int in [-1, 1]:
			var offset := Vector3.RIGHT * side * 2.83
			b.bar(0x25377d, a + offset, c + offset, 0.29)
			offset.y += 0.27
			b.bar(0x3fffff, a + offset, c + offset, 0.084, 1)
		b.box(0x3c4774, a - Vector3.UP * 0.38, Vector3(6.39, 0.29, 1.3))
		if i % 4 == 0:
			b.tube(0x36457a, a - Vector3.UP * 5.2, 0.77, 0.83, 10.34)
	Batch.put(self, b.mesh(material))


func update(distance: float) -> void:
	caravan.update(distance)
	for shelf in _terrain:
		var gap := shelf.distance - distance
		var limit := 154 if not low_detail else (46 if shelf.remote else 96)
		var active := gap > -23 and gap < limit
		if active != shelf.node.visible:
			shelf.node.visible = active
		if active and shelf.far_model != null:
			var detailed := gap < (29 if low_detail else 60)
			if detailed != shelf.detailed:
				shelf.detailed = detailed
				shelf.node.mesh = shelf.near_model if detailed else shelf.far_model
