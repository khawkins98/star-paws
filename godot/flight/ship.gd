extends Node3D

## The preview and flight use the same local coordinates. Negative Z is the
## nose. The sockets, starboard and port, line up on every custom layout.
const Batch = preload("res://flight/batch.gd")
const SIZE := 1.20
const SOCKET := Vector3(0.79, -0.032, 0.79) * SIZE
const COATS := [0xff6909, 0x03dcb0, 0x964fff, 0xff236c, 0xffb400]
const NAVY := 0x122151
const STEEL := 0x47638b
const ICE := 0x8cffff
const WHITE := 0xf2f7ff
const AXIS := Batch.Z_AXIS
const O := Vector3.ZERO

var in_flight := false
var _coat: int
var _layout: String
var _b: Batch
var badge := ""


func configure(config: Dictionary) -> void:
	badge = preload("res://locker/wardrobe.gd").equipped(config.get("outfit", {}))
	_coat = COATS[clampi(int(config.get("paint", 0)), 0, COATS.size() - 1)]
	_layout = str(config.get("ship", ""))


func _ready() -> void:
	_b = Batch.new(1 if in_flight else 0)
	if _layout.length() == 42 and _layout.is_valid_int():
		_voxel()
	else:
		_comet()
	Batch.put(self, _b.mesh(Batch.material(0x9fe0ff, 0.0, 0.0, true)), O, SIZE)
	_b = null


func _paw(z: float, y: float, size: float) -> void:
	if badge:
		var colours := preload("res://locker/wardrobe.gd").DYES
		var unit := .031 * size
		var dir := signf(z)
		for i in badge.length():
			var colour := int(badge[i])
			if colour:
				var pos := Vector3(dir * (i % 9 - 4) * unit, y + (4 - floori(float(i) / 9.)) * unit, z)
				_b.box(colours[colour], pos, Vector3(unit, unit, .009), O, .81)
		return
	_b.orb(WHITE, Vector3(0, y - size * 0.064, z), Vector3(size * 0.096, size * 0.073, 0.013), O, 1)
	for side: int in [-1, 1]:
		_b.orb(
			WHITE,
			Vector3(0.048 * side * size, y + 0.084 * size, z),
			Vector3(0.036 * size, 0.053 * size, 0.014),
			Vector3(0, 0, -side * 0.14),
			1
		)
		_b.orb(
			WHITE,
			Vector3(0.125 * side * size, y + 0.011 * size, z),
			Vector3(0.031 * size, 0.046 * size, 0.013),
			Vector3(0, 0, -side * 0.43),
			1
		)


## Horizontal sections of a shell share their rim with the next panel.
func _band(ink: int, x: float, y: float, z0: float, r0: float, z1: float, r1: float) -> void:
	_b.tube(ink, Vector3(x, y, (z0 + z1) * 0.5), r0, r1, z1 - z0, AXIS, 0, 32, true, false)


func _comet() -> void:
	var center := Vector3(0, 0, -0.138)
	var extent := Vector3(0.589, 0.47, 1.26)
	_b.orb(_coat, center, extent, O, 0, 48, 9, 0, PI * 0.35)
	_b.orb(NAVY, center, extent, O, 0, 48, 1, PI * 0.35, PI * 0.375)
	_b.orb(WHITE, center, extent, O, 0, 48, 6, PI * 0.375, PI * 0.555)
	_b.orb(STEEL, center, extent, O, 0, 48, 2, PI * 0.555, PI * 0.596)
	_b.orb(NAVY, center, extent, O, 0, 48, 10, PI * 0.596, PI)
	# Nautical glass, with reflected stripes following the curved canopy.
	var dome := Vector3(0, 0.44, -0.122)
	var lens := Vector3(0.385, 0.362, 0.67)
	_b.orb(NAVY, dome - Vector3.UP * 0.169, Vector3(0.432, 0.279, 0.76), O, 0, 40, 12)
	_b.orb(WHITE, dome - Vector3.UP * 0.033, Vector3(0.401, 0.073, 0.703), O, 0, 40, 8)
	_b.orb(0x081940, dome, lens, O, 0.23, 48, 9, PI * 0.24, PI / 2, 0, TAU, 0x068edf)
	_b.orb(0x068edf, dome, lens, O, 0.23, 48, 9, 0, PI * 0.24, 0, TAU, 0x7aeaff)
	for a: float in [0.64, 3.78]:
		_b.orb(0xd2ffff, dome, lens * 1.013, O, 0.94, 10, 4, 0.6, 0.704, a, 0.77)
		_b.orb(ICE, dome, lens * 1.014, O, 0.91, 4, 4, 0.579, 0.69, a + 0.87, 0.16)
	# Forward crest and rear shield.
	_b.tube(NAVY, Vector3(0, 0.021, -1.37), 0.17, 0.187, 0.115, AXIS, 0, 28, true)
	_b.tube(STEEL, Vector3(0, 0.021, -1.423), 0.152, 0.152, 0.03, AXIS, 0, 28, true)
	_b.tube(NAVY, Vector3(0, 0.021, -1.439), 0.128, 0.128, 0.015, AXIS, 0, 28, true)
	_paw(-1.45, 0.021, 0.66)
	_b.tube(NAVY, Vector3(0, 0.02, 0.932), 0.354, 0.354, 0.208, AXIS, 0, 32, true)
	_b.tube(_coat, Vector3(0, 0.02, 1.064), 0.34, 0.277, 0.15, AXIS, 0, 32, true)
	_b.tube(NAVY, Vector3(0, 0.02, 1.143), 0.222, 0.222, 0.036, AXIS, 0, 32, true)
	_b.ring(ICE, Vector3(0, 0.02, 1.153), 0.207, 0.01, O, 0.93)
	_paw(1.165, 0.02, 1.05)
	for side: int in [-1, 1]:
		for i in 3:
			var p := Vector3((0.199 + i * 0.059) * side, 0.022, -1.316 + i * 0.059)
			var r := Vector3(0, -side * 0.77, 0)
			_b.orb(NAVY, p, Vector3(0.052, 0.067, 0.063), r)
			_b.orb(ICE, p + Vector3(side * 0.031, 0, -0.025), Vector3(0.03, 0.043, 0.048), r, 0.96)
		_b.plate(
			NAVY,
			[
				Vector2(0.27 * side, -0.75),
				Vector2(1.61 * side, 0.405),
				Vector2(1.57 * side, 0.8),
				Vector2(0.3 * side, 0.513)
			],
			Vector3(0, -0.022, 0),
			0.17,
			AXIS,
			0.036
		)
		_b.plate(
			WHITE,
			[
				Vector2(0.27 * side, -0.79),
				Vector2(1.592 * side, 0.373),
				Vector2(1.56 * side, 0.726),
				Vector2(0.3 * side, 0.49)
			],
			Vector3(0, 0.064, 0),
			0.103,
			AXIS,
			0.023
		)
		_b.plate(
			_coat,
			[
				Vector2(1.145 * side, -0.02),
				Vector2(1.58 * side, 0.37),
				Vector2(1.551 * side, 0.71),
				Vector2(1.2 * side, 0.623)
			],
			Vector3(0, 0.117, 0),
			0.019,
			AXIS
		)
		# Swept tail fins with a painted tip and a running lamp.
		_b.orb(NAVY, Vector3(side * 1.511, 0.11, 0.48), Vector3(0.122, 0.159, 0.47), O, 0, 20, 10)
		var rot := Vector3(0.51, 0, -side * 0.282)
		var fin := Vector3(side * 1.562, 0.36, 0.622)
		_b.orb(WHITE, fin, Vector3(0.086, 0.405, 0.264), rot, 0, 24, 4, 0, 0.662)
		_b.orb(_coat, fin, Vector3(0.086, 0.405, 0.264), rot, 0, 24, 10, 0.662, PI)
		_b.orb(ICE, Vector3(side * 1.514, 0.139, 0.917), Vector3(0.072, 0.069, 0.065), O, 1)
		_nacelle(side * 0.79)


func _nacelle(x: float) -> void:
	var y := -0.032
	_band(STEEL, x, y, -0.846, 0.215, -0.673, 0.157)
	_band(_coat, x, y, -0.846, 0.215, -0.814, 0.255)
	_band(_coat, x, y, -0.814, 0.255, -0.731, 0.278)
	_band(_coat, x, y, -0.731, 0.278, -0.65, 0.284)
	_band(NAVY, x, y, -0.65, 0.284, -0.608, 0.285)
	_band(WHITE, x, y, -0.608, 0.285, -0.341, 0.315)
	_band(WHITE, x, y, -0.341, 0.315, -0.169, 0.322)
	_band(WHITE, x, y, -0.169, 0.322, 0.103, 0.322)
	_band(_coat, x, y, 0.103, 0.322, 0.244, 0.316)
	_band(WHITE, x, y, 0.244, 0.316, 0.363, 0.294)
	_band(NAVY, x, y, 0.363, 0.294, 0.434, 0.294)
	_b.tube(NAVY, Vector3(x, y, -0.684), 0.18, 0.18, 0.02, AXIS, 0, 24, true)
	for i in 10:
		var a := i * TAU / 10
		_b.box(
			STEEL,
			Vector3(x + cos(a) * 0.116, y + sin(a) * 0.116, -0.718),
			Vector3(0.112, 0.029, 0.053),
			Vector3(0, 0, a + 0.33)
		)
	_b.ring(0x3cdafa, Vector3(x, y, -0.773), 0.171, 0.028, O, 0.72)
	_b.orb(ICE, Vector3(x, y, -0.741), Vector3(0.068, 0.068, 0.079), O, 0.82)
	_b.tube(_coat, Vector3(x, y, 0.524), 0.316, 0.273, 0.19, AXIS, 0, 32, true)
	_b.tube(STEEL, Vector3(x, y, 0.658), 0.261, 0.223, 0.158, AXIS, 0, 32, true)
	_b.tube(NAVY, Vector3(x, y, 0.719), 0.21, 0.21, 0.097, AXIS, 0, 32, true)
	_b.ring(0x1fdbff, Vector3(x, y, 0.77), 0.169, 0.037, O, 0.97)
	_b.orb(0xf6ffff, Vector3(x, y, 0.768), Vector3(0.16, 0.16, 0.049), O, 1, 16, 8)
	for i in 3:
		_b.box(NAVY, Vector3(x, 0.286, 0.043 - i * 0.079), Vector3(0.151, 0.023, 0.041), O, 0, 0.008)


func _voxel() -> void:
	var colors := [0, _coat, WHITE, 0x00dffa, 0xffbe08]
	for i in 42:
		var row := floori(i / 7.0)
		var column := (i % 7) - 3
		var code := int(_layout[i])
		if code <= 0 or code > 4 or column == 0 or i == 36 or i == 40:
			continue
		var p := Vector3(
			column * 0.395, 0.015 * (5 - row) + 0.009 * (absi(column) - 1), 0.586 + (row - 5) * 0.348
		)
		var glow := 0.65 if code == 3 else 0.0
		_b.box(NAVY, p - Vector3.UP * 0.081, Vector3(0.389, 0.103, 0.342), O, 0, 0.026)
		_b.box(colors[code], p + Vector3.UP * 0.015, Vector3(0.383, 0.16, 0.336), O, glow, 0.03)
		_b.tube(colors[code], p + Vector3.UP * 0.115, 0.119, 0.112, 0.052, O, glow, 16, true)
		_b.tube(
			ICE if code == 3 else colors[code], p + Vector3.UP * 0.147, 0.112, 0.102, 0.014, O, glow, 16, true
		)
		if code == 3:
			for side: int in [-1, 1]:
				_b.box(ICE, p + Vector3(0, 0.028, 0.17 * side), Vector3(0.219, 0.056, 0.011), O, 1)
		elif code == 4:
			for side: int in [-1, 1]:
				_b.plate(
					0xfffcdd,
					[Vector2(-0.02, 0), Vector2(0, -0.098), Vector2(0.02, 0), Vector2(0, 0.098)],
					p + Vector3.UP * 0.155,
					0.004,
					Vector3(PI / 2, side * 0.785, 0),
					0,
					1
				)
	# The keel is assembled in the Y/Z plane, including an angular glass canopy.
	_spine(NAVY, [-1.42, 0.01, -1.23, -0.17, 0.57, -0.2, 0.79, -0.08, 0.79, 0.15, -1.27, 0.15], 0.39)
	_spine(
		_coat, [-1.4, 0.035, -1.29, 0.17, -0.7, 0.32, 0.36, 0.3, 0.75, 0.19, 0.75, 0.09, -1.28, 0.067], 0.383
	)
	_spine(NAVY, [-1.05, 0.212, -0.58, 0.6, -0.071, 0.61, 0.304, 0.249], 0.511, 0.041)
	_spine(0x071847, [-1.047, 0.255, -0.593, 0.642, -0.068, 0.659, 0.295, 0.288], 0.467, 0.032, 0x39dfff)
	_spine(0x092459, [-0.873, 0.292, -0.56, 0.551, -0.118, 0.553, 0.114, 0.306], 0.532, 0.008, 0x15c4ff)
	_spine(_coat, [0.062, 0.269, 0.594, 0.624, 0.754, 0.608, 0.682, 0.21], 0.106)
	_spine(WHITE, [0.444, 0.523, 0.601, 0.628, 0.751, 0.61, 0.724, 0.49], 0.117, 0.012)
	_b.box(ICE, Vector3(0, 0.561, 0.753), Vector3(0.1, 0.047, 0.034), O, 1)
	_b.box(WHITE, Vector3(0, 0.044, -1.34), Vector3(0.414, 0.18, 0.17), O, 0, 0.035)
	_b.box(NAVY, Vector3(0, 0.056, -1.435), Vector3(0.302, 0.109, 0.04), O, 0, 0.016)
	_b.box(0xd7ffff, Vector3(0.096, 0.545, -0.768), Vector3(0.052, 0.016, 0.21), Vector3(-0.706, 0, 0), 0.95)
	_b.box(ICE, Vector3(0.096, 0.431, -0.902), Vector3(0.052, 0.015, 0.05), Vector3(-0.706, 0, 0), 0.9)
	_b.box(0xf1ffff, Vector3(-0.104, 0.562, 0.076), Vector3(0.057, 0.013, 0.172), Vector3(0.812, 0, 0), 0.96)
	_b.box(NAVY, Vector3(0, 0.009, 0.787), Vector3(0.376, 0.28, 0.052), O, 0, 0.022)
	_b.tube(_coat, Vector3(0, 0.005, 0.824), 0.169, 0.169, 0.04, AXIS)
	_b.tube(NAVY, Vector3(0, 0.005, 0.848), 0.134, 0.134, 0.034, AXIS)
	_paw(0.87, 0.005, 0.655)
	_b.box(STEEL, Vector3(0, -0.078, 0.586), Vector3(1.58, 0.125, 0.159), O, 0, 0.02)
	_b.box(ICE, Vector3(0, -0.072, 0.667), Vector3(1.58, 0.03, 0.008), O, 1)
	for s: int in [-1, 1]:
		_b.box(NAVY, Vector3(0.269 * s, 0.421, -0.278), Vector3(0.011, 0.284, 0.037), Vector3(0.27, 0, 0))
		_b.box(ICE, Vector3(0.269 * s, 0.489, -0.506), Vector3(0.009, 0.023, 0.139), O, 0.88)
		_b.box(ICE, Vector3(0.079 * s, 0.056, -1.456), Vector3(0.081, 0.049, 0.015), O, 1)
		_b.box(
			WHITE,
			Vector3(0.18 * s, 0.107, -0.561),
			Vector3(0.11, 0.14, 1.42),
			Vector3(-0.036, 0, 0),
			0,
			0.024
		)
		_b.box(
			ICE, Vector3(0.235 * s, 0.114, -0.71), Vector3(0.018, 0.037, 0.52), Vector3(-0.036, 0, 0), 0.93
		)
		_b.box(STEEL, Vector3(0.196 * s, 0.106, 0.484), Vector3(0.063, 0.17, 0.415), Vector3(0.14, 0, 0))
		_block_engine(0.79 * s)


func _spine(ink: int, data: Array, width: float, bevel := 0.018, top := -1) -> void:
	var shape := PackedVector2Array()
	for i in range(0, data.size(), 2):
		shape.append(Vector2(-data[i], data[i + 1]))
	_b.plate(ink, shape, O, width, Vector3(0, PI / 2, 0), bevel, 0.26 if top > 0 else 0.0, top)


func _block_engine(x: float) -> void:
	var p := Vector3(x, -0.032, 0.586)
	_b.box(WHITE, p, Vector3(0.393, 0.507, 0.323), O, 0, 0.037)
	_b.box(_coat, p, Vector3(0.398, 0.518, 0.135), O, 0, 0.024)
	_b.box(NAVY, p + Vector3.UP * 0.232, Vector3(0.21, 0.076, 0.22), O, 0, 0.018)
	for i in range(-1, 2):
		_b.box(STEEL, p + Vector3(0, 0.27, i * 0.061), Vector3(0.148, 0.018, 0.03))
	_b.tube(STEEL, p - Vector3.BACK * 0.162, 0.181, 0.181, 0.045, AXIS)
	_b.tube(NAVY, p - Vector3.BACK * 0.191, 0.142, 0.142, 0.019, AXIS)
	_b.tube(ICE, p - Vector3.BACK * 0.201, 0.084, 0.084, 0.013, AXIS, 0.95)
	_b.tube(NAVY, p + Vector3.BACK * 0.156, 0.211, 0.211, 0.064, AXIS)
	_b.tube(0x13dfff, p + Vector3.BACK * 0.187, 0.163, 0.163, 0.019, AXIS, 0.96)
	_b.tube(0xf3ffff, p + Vector3.BACK * 0.202, 0.123, 0.123, 0.02, AXIS, 1)
