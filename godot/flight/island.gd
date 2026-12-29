extends RefCounted

## Each island is baked into a single draw. The same seed gives both
## silhouettes and detailed models an identical outline.
const Route = preload("res://flight/route.gd")
const Biome = preload("res://flight/biome.gd")
const Batch = preload("res://flight/batch.gd")
const Landmarks = preload("res://flight/landmarks.gd")
const O := Vector3.ZERO

var b := Batch.new()
var rng := RandomNumberGenerator.new()
var details := RandomNumberGenerator.new()
var t: Biome
var episode: int
var zone: int
var far: bool
var variety: int


func _init(route: Route, palette: Biome, variant: int, distant: bool) -> void:
	t = palette
	zone = route.zone
	episode = route.episode
	far = distant
	b.detail = 2 if far else 0
	variety = variant
	rng.seed = route.seed_value + 7013 * variant
	details.seed = rng.seed + 11
	if episode == 1:
		Landmarks.new(b, t, zone, far).station(variant)
		return
	_cliffs()
	var show_river := variant == 0 and not episode in [3, 5]
	if show_river:
		_waterfall()
		_tree(Vector3(-2.39, 0, -0.83), 1.53)
		_tree(Vector3(2.4, 0, -0.91), 1.24)
		_crystal(Vector3(0, 0, -2.61), 3.7, 0)
	elif episode == 0:
		match variant:
			1:
				_columns()
			2:
				_grove()
			3:
				_cluster()
	elif episode == 2:
		if variant == 1:
			Landmarks.new(b, t, zone, far).dish()
		elif variant == 2 and zone != 2:
			_tree(Vector3(-2.15, 0, -0.51), 1.96)
			_tree(Vector3(1.48, 0, 1.08), 1.49)
			_crystal(Vector3(1.6, 0, -1.7), 5, -0.13)
		elif variant == 3:
			_cluster()
		else:
			_grove()
	elif episode == 3:
		Landmarks.new(b, t, zone, far).seascape(variant)
	elif episode == 4:
		if variant == 2 and zone != 2:
			_grove()
		else:
			Landmarks.new(b, t, zone, far).archive(variant)
	elif episode == 5:
		if variant == 3 and zone == 1:
			_cluster()
		else:
			Landmarks.new(b, t, zone, far).lanterns(variant)
	if not far:
		_detail(show_river)


func _cliffs() -> void:
	var sides := 11
	var heights := [0.0, -0.53, -1.16, -1.62, -4.59, -7.4]
	var widths := [4.51, 5.01, 4.85, 4.52, 2.1, 0.07]
	var paints := [t.turf, t.edge, t.sand, t.stone, t.dark]
	var rim := PackedVector3Array()
	var first := PackedVector3Array()
	for i in sides:
		var a := i * TAU / sides
		var point := Vector3(sin(a), 0, cos(a)) * rng.randf_range(0.94, 1.07)
		rim.append(point)
		first.append(point * widths[0])
	b.tube(t.turf, 4.0 * Vector3.DOWN * 0.1, 4.81, 4.52, 0.81, O, 0, 11)
	for j in 5:
		var next := PackedVector3Array()
		for i in sides:
			next.append(rim[i] * widths[j + 1] + Vector3.UP * (heights[j + 1] + rng.randf_range(-0.15, 0.15)))
		for i in sides:
			var k := (i + 1) % sides
			b.panel(first[i], next[i], next[k], first[k], Batch.tint(paints[j]))
		first = next
	for i in 11:
		var angle := TAU * i / 11
		var x := sin(angle)
		var z := cos(angle)
		var s := rng.randf_range(0.77, 1.6)
		var depth := rng.randf_range(1.7, 2.64)
		var rock := Vector3(x * 2.7, -2.6, z * 2.7)
		var tilt := Vector3(z * 0.29, angle, -x * 0.29)
		b.tube(t.stone if i % 2 else t.dark, rock, 0.03, s, depth * 1.72, tilt, 0, 5)
		if not far:
			b.orb(
				t.turf,
				Vector3(x * 4.19, -0.26, z * 4.19),
				Vector3(1.38, 0.59, 1.29),
				Vector3(0, angle, 0),
				0,
				6,
				3
			)
		if i % 3 == 0 and not far:
			var yaw := Vector3(0.22 * z, 0, -0.22 * x)
			b.tube(t.gem, Vector3(2.93 * x, -3.59, 2.93 * z), 0.01, 0.76, 3.98, yaw, 0.27, 5)
			if not far:
				b.tube(
					t.light, Vector3(2.94 * x + 0.46, -3.43, 2.94 * z + 0.23), 0.01, 0.44, 2.73, yaw, 0.4, 5
				)
				var loose := Vector3(4.41 * x, -5.7 - details.randf() * 1.72, 4.5 * z)
				b.orb(t.stone, loose, Vector3(0.47, 0.69, 0.44), yaw, 0, 5, 3)
				b.orb(t.gem, loose - Vector3(0.36, 0.65, 0.53), Vector3(0.23, 0.3, 0.24), yaw, 0.54, 5, 3)


func _detail(river: bool) -> void:
	for i in 12:
		var a := TAU * i / 12
		var p := Vector3(sin(a) * 3.81, 0.19, cos(a) * 3.81)
		if p.z > 2.4 and river:
			continue
		var s := 0.41 + details.randf() * 0.5
		b.orb(t.edge, p, Vector3(s, s * 0.73, s), O, 0, 6, 4)
		if i % 3 == 0 and not far:
			_crystal(p + Vector3.RIGHT * 0.31, s * 2.06, -0.39)
		else:
			for j in 3:
				var pos := p + Vector3(sin(j * 2.06) * 0.34, s * 0.57, cos(j * 2.06) * 0.34)
				b.orb(0xff5d8a if i % 2 else t.light, pos, Vector3(0.206, 0.27, 0.21), O, 0.44, 5, 3)


func _crystal(p: Vector3, s: float, angle: float, custom_ink := -1) -> void:
	var tilt := Vector3(0, 0, angle)
	var axis := Basis.from_euler(tilt).y * s
	var ink := t.gem if custom_ink < 0 else custom_ink
	b.tube(ink, p + axis * 0.43, 0.175 * s, 0.25 * s, 1.09 * s, tilt, 0.24, 6, false, true, t.light)
	b.tube(t.light, p + axis * 1.145, 0.25 * s, 0.0, 0.34 * s, tilt, 0.52, 6)
	if not far:
		b.tube(t.light, p + axis * 0.722, 0.236 * s, 0.241 * s, 0.057 * s, tilt, 0.89, 6)


func _tree(p: Vector3, s: float) -> void:
	if not far:
		b.tube(t.edge, p + Vector3(-0.17, 0.012, 0) * s, s * 0.89, s * 0.89, 0.028)
	b.tube(0x8e4a43, p + Vector3.UP * 0.69 * s, 0.276 * s, 0.157 * s, 1.49 * s)
	if (episode == 0 and zone == 1) or (episode == 2 and zone != 2):
		var dark := episode == 2
		b.orb(
			0x7839fc if dark else t.pine,
			p + Vector3.UP * 1.78 * s,
			Vector3(1.19, 0.76, 1.16) * s,
			O,
			0.1,
			9,
			5
		)
		b.orb(
			0xff78f6 if dark else 0xffeda5,
			p + Vector3.UP * 1.47 * s,
			Vector3(1.23, 0.24, 1.22) * s,
			O,
			0.85,
			9,
			4
		)
		if not far:
			for i in 5:
				var a := TAU * i / 5
				var dot := Vector3(sin(a) * 0.77, 2.27, cos(a) * 0.77) * s
				b.orb(t.light, p + dot, Vector3(0.19, 0.14, 0.18) * s, O, 0.92, 5, 3)
	elif episode == 4:
		for i in 5:
			var a := i * TAU / 5
			var h := 1.49 + 0.42 * sin(i * 1.17)
			var pos := p + Vector3(cos(a) * 0.86, h + 0.53, sin(a) * 0.86) * s
			b.bar(0x843946, p + Vector3.UP * s, pos, 0.15 * s)
			b.orb(t.leaf if i % 2 else t.pine, pos, Vector3(1.04, 1.09, 1.13) * s, O, 0, 8, 4)
		b.orb(t.leaf, p + Vector3.UP * 3.13 * s, Vector3(1.41, 1.3, 1.3) * s)
	else:
		b.tube(t.pine, p + Vector3.UP * 1.62 * s, 1.12 * s, 0.14 * s, 1.96 * s)
		b.tube(t.leaf, p + Vector3.UP * 2.36 * s, 0.93 * s, 0.11 * s, 1.74 * s)
		b.tube(t.turf, p + Vector3.UP * 3.17 * s, 0.74 * s, 0.0, 1.81 * s)
		if zone == 2:
			b.orb(0xffed86, p + Vector3.UP * 4.08 * s, Vector3(0.17, 0.23, 0.17) * s, O, 1, 6, 4)


func _waterfall() -> void:
	var ink := episode == 4 and zone == 1
	var water := 0x7d26fa if ink else 0x3fdbfc
	var crest := 0xffb5fb if ink else 0xe7fffd
	b.tube(water, Vector3(0, 0.034, 1.84), 2.39, 2.39, 0.1, O, 0.47, 14)
	for i in range(-3, 4):
		var x := i * 0.39
		var length := 14.0 + rng.randf() * 3.04
		var color := water if i % 2 else (0xc94bfe if ink else 0x3cc3fd)
		b.box(color, Vector3(x, 0, 4.27), Vector3(0.41, 0.18, 2.29), O, 0.5)
		b.box(
			color,
			Vector3(x, -length / 2 + 0.05, 5.63),
			Vector3(0.41, length, 0.37),
			Vector3(-0.057, 0, 0),
			0.47
		)
		if not far:
			b.orb(
				crest,
				Vector3(x, 0.12, 5.22),
				Vector3(0.354, 0.17 + details.randf() * 0.19, 0.349),
				O,
				0.3,
				6,
				4
			)
			var drop := 1.0 + details.randf() * 3.7
			b.box(
				crest,
				Vector3(x, -drop, 5.52 + drop * 0.057),
				Vector3(0.116, 1.29 + details.randf(), 0.15),
				Vector3(-0.057, 0, 0),
				0.79
			)
	for i in range(-2, 3):
		b.orb(
			crest,
			Vector3(i * 1.1, -15 + rng.randf(), 6.24),
			Vector3(1.65, 0.8 + rng.randf(), 1.53),
			O,
			0.25,
			8,
			4
		)


func _columns() -> void:
	for i in 5:
		var a := i * TAU / 5
		var p := Vector3(sin(a) * 1.78, 0, cos(a) * 1.78)
		var h := (2.1 + rng.randf() * 4.6) * (1.79 if zone == 1 else 1.0)
		b.tube(t.stone, p + Vector3.UP * h * 0.49, 1.48, 1.12, h)
		b.tube(t.sand, p + Vector3.UP * h * 0.78, 1.34, 1.32, h * 0.113)
		b.tube(t.turf, p + Vector3.UP * h, 1.53, 1.37, 0.58)


func _grove() -> void:
	_tree(Vector3(0.61, 0, -1.59), 2.15)
	_tree(Vector3(2.44, 0, 1.1), 1.52)
	_tree(Vector3(-2.38, 0, 0.64), 1.78)
	_tree(Vector3(0.21, 0, 2.56), 0.89)


func _cluster() -> void:
	_crystal(Vector3(0, 0, -1.06), 5.51, 0.165)
	_crystal(Vector3(-1.72, 0, 0.57), 3.25, 0.42, t.light)
	_crystal(Vector3(1.88, 0, 0.23), 3.82, -0.43)
	_crystal(Vector3(0.79, 0, 1.62), 1.82, -0.25, 0xf979c0)
