extends RefCounted

## Silhouettes for each story, sized to a 10 metre island. The player flies
## on a clear central corridor, with details facing inward from either bank.
const Batch = preload("res://flight/batch.gd")
const Biome = preload("res://flight/biome.gd")
const O := Vector3.ZERO
const AXIS := Batch.Z_AXIS
const NAVY := 0x182855
const STEEL := 0x435183
const WHITE := 0xfff0da
const TEAL := 0x57ffff
const GOLD := 0xffaf29
const COPPER := 0xce552b
const WOOD := 0x863c42
const HOT := 0xff3d6c

var b: Batch
var t: Biome
var zone: int
var far: bool


func _init(batch: Batch, palette: Biome, area: int, distant: bool) -> void:
	b = batch
	t = palette
	zone = area
	far = distant


func _tower(position: Vector3, radius: float, height: float, light: int) -> void:
	b.tube(STEEL, position + Vector3.UP * height * 0.5, radius, radius * 0.96, height, O, 0, 12)
	var strips := 3 if far else 7
	for i in strips:
		var y := (i + 0.5) * height / strips
		b.tube(
			light, position + Vector3.UP * y, radius * 1.03, radius * 1.03, height * 0.35 / strips, O, 1, 12
		)
	b.tube(GOLD, position + Vector3.UP * (height + radius), radius * 1.05, 0.0, radius * 2.08)


func _lights(p: Vector3, span: float, glow: int) -> void:
	var pieces := 9
	var last := p + Vector3(-span / 2, 1.15, 0)
	for i in pieces:
		var x := span * i / (pieces - 1) - span * 0.5
		var point := p + Vector3(x, 1.15 * pow(x / (span * 0.5), 2.0), 0)
		if i > 0:
			b.bar(NAVY, last, point, 0.055)
		var center := point - Vector3.UP * 0.51
		b.orb(glow if i % 2 else HOT, center, Vector3(0.397, 0.528, 0.388), O, 0.83, 7, 5)
		if not far:
			b.tube(WHITE, center, 0.41, 0.41, 0.098, O, 1)
			b.tube(GOLD, center + Vector3.UP * 0.475, 0.25, 0.22, 0.14)
		last = point


func _freight(p: Vector3) -> void:
	b.box(WHITE, p + Vector3.UP * 0.82, Vector3(1.78, 1.63, 1.78))
	for s: int in [-1, 1]:
		b.box(GOLD, p + Vector3(s * 0.63, 0.82, 0), Vector3(0.25, 1.68, 1.84))
	b.box(NAVY, p + Vector3(0, 0.94, 0.903), Vector3(0.87, 0.45, 0.075))
	if not far:
		b.box(TEAL, p + Vector3(0, 0.92, 0.945), Vector3(0.67, 0.18, 0.055), O, 1)


func _stall(variant: int) -> void:
	var fabric: int = [0xff3441, 0x04bec4, 0xf52479, 0xea395b][variant]
	b.box(WOOD, Vector3(0, 0.81, 0.24), Vector3(5.54, 1.62, 2.68))
	b.box(GOLD, Vector3(0, 1.69, 0.24), Vector3(5.94, 0.26, 2.97))
	for s: int in [-1, 1]:
		b.box(WOOD, Vector3(s * 2.53, 2.42, 0), Vector3(0.23, 4.7, 0.26))
	for i in range(-3, 4):
		var color := fabric if i % 2 else WHITE
		b.box(color, Vector3(i * 0.88, 4.21, 0.23), Vector3(0.88, 0.34, 4.34), Vector3(0.235, 0, 0))
		b.box(color, Vector3(i * 0.88, 3.54, 2.31), Vector3(0.88, 0.46, 0.21))
		b.orb(GOLD if i % 2 else HOT, Vector3(i * 0.69, 2.0, 0.81), Vector3.ONE * 0.39, O, 0.35, 6, 4)
	if not far:
		# A steaming cup above the striped awning.
		var p := Vector3(0, 5.08, 0)
		b.tube(WHITE, p, 0.62, 0.91, 1.21, O, 0, 12)
		b.tube(0x753f51, p + Vector3.UP * 0.62, 0.76, 0.76, 0.04, O, 0, 12)
		b.ring(WHITE, p + Vector3.RIGHT * 0.87, 0.34, 0.11, O, 0, 14)


func express() -> void:
	b.box(STEEL, Vector3(0, 0.18, 0), Vector3(10.36, 0.4, 2.81))
	b.box(TEAL, Vector3(0, 0.2, 1.47), Vector3(10.34, 0.18, 0.15), O, 1)
	for side: int in [-1, 1]:
		var x := side * 1.98
		b.box(WHITE, Vector3(x, 1.56, 0), Vector3(3.83, 2.14, 2.47))
		b.box(GOLD, Vector3(x, 1.13, 0), Vector3(3.85, 0.39, 2.51))
		b.box(NAVY, Vector3(x, 2.03, 0), Vector3(3.85, 0.96, 2.57))
		for i in range(-1, 2):
			b.box(0xffcc79, Vector3(x + i * 1.17, 2.04, 1.307), Vector3(0.96, 0.595, 0.074), O, 1)
		b.orb(WHITE, Vector3(side * 3.76, 1.52, 0), Vector3(1.47, 1.06, 1.24))
		b.orb(NAVY, Vector3(side * 3.87, 1.88, 0), Vector3(1.29, 0.72, 1.21))
		b.orb(TEAL, Vector3(side * 4.85, 1.54, 0.18), Vector3(0.34, 0.11, 0.73), O, 1)


func station(variant: int) -> void:
	b.tube(STEEL, Vector3(0, -0.7, 0), 5, 5, 1.22, O, 0, 24)
	b.tube(t.turf, Vector3(0, -0.07, 0), 5.08, 5.08, 0.14, O, 0, 24)
	b.tube(TEAL if variant % 2 else t.light, Vector3(0, -0.53, 0), 5.04, 5.04, 0.17, O, 1, 24)
	b.tube(t.dark, Vector3(0, -2.61, 0), 1.42, 4.62, 2.7, O, 0, 18)
	b.tube(STEEL, Vector3(0, -4, 0), 1.58, 1.58, 1.11)
	b.tube(TEAL, Vector3(0, -4.47, 0), 1.61, 1.61, 0.12, O, 1)
	b.tube(NAVY, Vector3(0, -5.7, 0), 0, 1.42, 2.4)
	if not far:
		for i in 12:
			var a := i * TAU / 12
			b.box(
				t.light,
				Vector3(sin(a) * 4.96, -0.92, cos(a) * 4.96),
				Vector3(0.89, 0.16, 0.21),
				Vector3(0, a, 0),
				1
			)
	if zone == 0 and variant != 3:
		for i in range(-1, 2):
			_freight(Vector3(i * 1.94, 0, 0.68))
		_freight(Vector3(0, 1.68, 0.68))
		_freight(Vector3(-1.94 if variant % 2 else 1.94, 1.68, 0.68))
		if variant == 0:
			_freight(Vector3(0, 3.36, 0.68))
	elif zone == 1 and variant != 3:
		_stall(variant)
	elif zone == 2 and variant % 2 == 0:
		express()
	else:
		for i in range(-1, 2):
			_tower(Vector3(i * 1.98, 0, -1), 0.87, 4 + (variant + 3 if i == 0 else 0), t.light)
	if zone != 2:
		for side: int in [-1, 1]:
			b.box(STEEL, Vector3(side * 3.79, 3.6, 0.72), Vector3(0.17, 7.23, 0.17))
		_lights(Vector3(0, 6.1, 0.72), 7.58, t.light)


func _roundhouse(radius: float, wall: int, lights: int) -> void:
	b.tube(wall, Vector3.UP * 1.15, radius, radius, 2.3, O, 0, 12)
	b.tube(NAVY, Vector3.UP * 1.56, radius * 1.045, radius * 1.045, 0.92, O, 0, 12)
	for i in 12:
		var angle := (i + 0.5) * TAU / 12
		var p := Vector3(sin(angle) * radius * 1.021, 1.51, cos(angle) * radius * 1.021)
		b.box(lights, p, Vector3(radius * 0.375, 0.55, 0.12), Vector3(0, angle, 0), 1)
	b.tube(t.turf, Vector3.UP * 2.37, radius * 1.07, radius * 1.07, 0.23, O, 0, 12)


func dish() -> void:
	_roundhouse(2.51, STEEL, 0xffcf6d)
	for side: int in [-1, 1]:
		var p := Vector3(side * 0.69, 4.62, 0)
		b.box(STEEL, p, Vector3(0.32, 4.56, 0.41), Vector3(0, 0, side * 0.14))
		b.box(TEAL, p + Vector3.BACK * 0.205, Vector3(0.078, 4.56, 0.06), Vector3(0, 0, side * 0.14), 0.8)
		if not far:
			b.box(STEEL, Vector3(0, 4.37, 0), Vector3(0.17, 3.81, 0.23), Vector3(0, 0, side * 0.44))
	var r := Vector3(0.61, 0, 0.36)
	var axis := Basis.from_euler(r).y
	var center := Vector3(0, 7.04, 0)
	var orient := (Basis.from_euler(r) * Basis.from_euler(AXIS)).get_euler()
	b.tube(0x6578c6, center, 0.78, 2.53, 1.29, r, 0, 18, true, false)
	b.ring(TEAL, center + axis * 0.645, 2.53, 0.119, orient, 1, 24, 5)
	b.bar(STEEL, center, center + axis * 2.94, 0.1)
	b.orb(0xff2359, center + axis * 2.94, Vector3.ONE * 0.36, O, 1)


## Copper gearing and a warm, spiral-striped lighthouse.
func gear(p: Vector3, radius: float) -> void:
	b.ring(COPPER, p, radius * 0.91, radius * 0.122, O, 0, 24, 5)
	b.ring(GOLD, p + Vector3.BACK * radius * 0.067, radius * 0.97, radius * 0.033, O, 0.26, 24, 5)
	b.tube(GOLD, p, radius * 0.25, radius * 0.25, radius * 0.34, AXIS)
	b.tube(t.gem, p, radius * 0.135, radius * 0.135, radius * 0.41, AXIS, 0.82)
	for i in 12:
		var a := i * TAU / 12
		var r := Vector3(0, 0, a)
		var v := Vector3(cos(a), sin(a), 0) * radius
		b.box(COPPER, p + v * 1.075, Vector3(0.213, 0.246, 0.269) * radius, r)
		if i % 2 == 0:
			b.box(COPPER, p + v * 0.473, Vector3(0.716, 0.123, 0.111) * radius, r)


func _coral(p: Vector3, s: float) -> void:
	var tip := p + Vector3.UP * s * 1.82
	b.bar(t.pine, p, tip, s * 0.19)
	b.orb(t.leaf, tip, Vector3.ONE * 0.245 * s, O, 0.5, 6, 4)
	for side: int in [-1, 1]:
		var bend := p + Vector3(side * 0.69, 0.94 + side * 0.19, 0.35 * side) * s
		var end := bend + Vector3(side * 0.081, 0.54, 0) * s
		b.bar(t.pine, p + Vector3.UP * 0.68 * s, bend, 0.153 * s)
		b.bar(t.pine, bend, end, 0.137 * s)
		b.orb(t.leaf, end, Vector3.ONE * 0.189 * s, O, 0.41, 6, 4)
		if not far:
			b.ring(GOLD, bend, 0.155 * s, 0.052 * s, O, 0.49, 8, 4)


func seascape(variant: int) -> void:
	if zone == 2 and variant != 3:
		var h := 7.61 + variant * 0.92
		b.tube(WHITE, Vector3.UP * h / 2, 1.89, 1.07, h, O, 0, 16, true)
		var pieces := 24 if far else 48
		var previous := O
		for i in pieces + 1:
			var a := TAU * 2.31 * i / pieces
			var r := 1.82 - 0.71 * i / pieces
			var pos := Vector3(sin(a) * r, 0.57 + (h - 1.11) * i / pieces, cos(a) * r)
			if i:
				b.bar(0xdc3449, previous, pos, 0.389)
			previous = pos
		var top := Vector3.UP * h
		b.tube(NAVY, top, 1.61, 1.61, 0.51, O, 0, 16)
		b.tube(t.light, top + Vector3.UP * 1.16, 1.12, 1.12, 1.92, O, 1, 16)
		b.tube(COPPER, top + Vector3.UP * 2.8, 1.65, 0, 1.71, O, 0, 12)
		for i in 6:
			var a := TAU * i / 6
			b.tube(NAVY, top + Vector3(sin(a) * 1.12, 1.14, cos(a) * 1.12), 0.097, 0.097, 1.89)
	elif zone == 1 and variant != 0:
		_coral(Vector3(0, 0, -1.62), 3.46)
		_coral(Vector3(-2.31, 0, 1.03), 2.12)
		_coral(Vector3(1.77, 0, 2.04), 1.47)
		gear(Vector3(0.32, 1.95, 0.51), 1.61)
	else:
		for i in range(-2, 3):
			b.box(WOOD, Vector3(i * 1.43, 0.3, 1.12), Vector3(1.38, 0.57, 5.43))
		for s: int in [-1, 1]:
			b.tube(WOOD, Vector3(s * 2.84, 1.37, 2.9), 0.31, 0.26, 3.09)
		b.box(WOOD, Vector3(0, 2.19, 0), Vector3(0.73, 4.38, 0.82))
		gear(Vector3(0, 3.86, 0.79), 3.15)
		if variant % 2:
			gear(Vector3(-2.42, 1.71, 0.97), 1.32)


## Winged books roost in broadleaf trees and circle the archive.
func book(p: Vector3, size: float, color: int) -> void:
	for s: int in [-1, 1]:
		var a := 0.21 * s
		var r := Vector3(0, 0, a)
		var pos := p + Vector3(0.673 * s, 0.11, 0) * size
		b.box(color, pos, Vector3(1.42, 0.14, 1.63) * size, r)
		b.box(WHITE, pos + Vector3.UP * 0.153 * size, Vector3(1.28, 0.25, 1.51) * size, r)
		for i in 3:
			var q := pos + Vector3(s * (1.07 - i * 0.144), 0.49 - i * 0.098, -0.49 + i * 0.49) * size
			b.orb(0xe4fdff, q, Vector3(0.85, 0.15, 0.33) * size, Vector3(0, 0, 0.55 * s), 0.27, 8, 4)
	b.box(GOLD, p + Vector3.UP * size * 0.09, Vector3(0.18, 0.39, 1.82) * size)


func archive(variant: int) -> void:
	if zone == 2:
		_roundhouse(3.11, t.stone, t.light)
		var dome := Vector3.UP * 2.39
		b.orb(0x295abf, dome, Vector3.ONE * 3.01, O, 0.11, 20, 7, 0, PI * 0.5)
		b.ring(GOLD, dome, 3.01, 0.134, AXIS, 0.45, 28, 5)
		var angle := 0.94 if variant % 2 else 0.71
		var r := Vector3(angle, 0, 0)
		var axis := Basis.from_euler(r).y
		var rim := dome + axis * 5.53
		b.tube(COPPER, dome + axis * 3.34, 0.72, 1.17, 4.39, r, 0, 16)
		b.tube(GOLD, rim, 1.22, 1.22, 0.45, r, 0, 16)
		b.tube(NAVY, rim + axis * 0.26, 0.974, 0.974, 0.14, r, 0, 16)
		b.tube(TEAL, rim + axis * 0.35, 0.775, 0.775, 0.09, r, 0.84, 16)
		b.ring(t.light, dome, 3.43, 0.062, Vector3(1.23, 0.59, 0.41), 0.87, 24, 4)
	elif variant == 1:
		b.tube(WOOD, Vector3(0, 2.77, -0.51), 0.89, 0.51, 5.56)
		for i in 5:
			var a := TAU * i / 5
			var p := Vector3(sin(a) * 1.79, 4.86 + sin(a * 2.0), cos(a) * 1.79)
			b.bar(WOOD, Vector3(0, 2.35, 0), p, 0.378)
			b.orb(t.pine if i % 2 else t.leaf, p, Vector3(2.01, 1.84, 2.08), O, 0, 9, 6)
		book(Vector3(0, 6.73, 1.49), 1.37, HOT)
	else:
		for i in 5:
			var p := Vector3(0, 0.52 + i * 1.08, -0.26)
			var r := Vector3(0, i * 1.77, 0)
			b.box(t.pine if i % 2 else t.leaf, p, Vector3(4.88, 1.06, 3.44), r)
			b.box(WHITE, p, Vector3(4.91, 0.7, 3.49), r)
		book(Vector3(0, 5.45, 0), 1.13, HOT)


func lantern(p: Vector3, s: float) -> void:
	b.orb(t.gem, p, Vector3(1.09, 1.41, 1.09) * s, O, 0.86, 10, 7)
	for side: int in [-1, 1]:
		b.tube(COPPER, p + Vector3.UP * s * side * 1.29, 0.54 * s, 0.54 * s, 0.26 * s)
		b.ring(t.light, p + Vector3.UP * s * side * 0.41, 1.034 * s, 0.054 * s, AXIS, 1, 14, 4)
	b.ring(GOLD, p + Vector3.UP * s * 1.71, 0.36 * s, 0.074 * s, O, 0.22, 12, 4)
	b.tube(HOT, p - Vector3.UP * s * 1.84, 0.18 * s, 0.053 * s, 0.94 * s)


func lanterns(variant: int) -> void:
	if zone == 1:
		var r := Vector3(PI / 2 + 0.25, 0, 0)
		var p := Vector3(0, 4.69, 0)
		b.bar(t.stone, O, p, 0.57)
		b.tube(GOLD, p, 3.45, 3.45, 0.36, r, 0.1, 8)
		b.tube(0x56bfea, p, 3.18, 3.18, 0.39, r, 0.62, 8, false, true, 0x71d2fa)
		for i in 8:
			var a := TAU * i / 8
			var crystal := p + Vector3(3.45 * cos(a), 3.38 * sin(a), 0.82 * sin(a))
			b.orb(t.light, crystal, Vector3(0.32, 0.42, 0.38), O, 0.88, 6, 4)
		b.ring(t.light, p, 3.74, 0.091, Vector3(0.25, 0, 0), 0.9, 24, 4)
		# A glancing reflection identifies the mirror from either side.
		for side: int in [-1, 1]:
			var pane := Basis.from_euler(Vector3(0.25, 0, 0))
			var rotation := (pane * Basis.from_euler(Vector3(0, 0, -0.42))).get_euler()
			for i in 2:
				var position := p + pane * Vector3(-1.41 + 0.84 * i, 0.26, side * 0.201)
				b.box(0xf0ffff, position, Vector3(0.52 - 0.31 * i, 4.0 + i * 0.71, 0.018), rotation, 0.81)
	elif zone == 2:
		var p := Vector3.UP * 4.31
		b.ring(t.stone, p, 3.63, 0.79, O, 0, 12, 6)
		b.ring(t.gem, p, 3.12, 0.21, O, 1, 18, 5)
		b.ring(t.light, p, 3.82, 0.11, Vector3(0.24, 0, 0), 1, 18, 4)
		lantern(p, 1.02 + 0.23 * variant)
	else:
		_roundhouse(2.41, COPPER, t.light)
		var high := 5.61 + 0.6 * variant
		lantern(Vector3.UP * high, 1.46)
		for side: int in [-1, 1]:
			var p := Vector3(side * 2.67, high * 0.58, 1.29)
			b.bar(WOOD, p - Vector3.UP * high * 0.58, p, 0.18)
			lantern(p, 0.73)
