extends RefCounted

const B = preload("res://flight/batch.gd")
const UI = preload("res://ui/kit.gd")
const DAWN = preload("res://courier/dawn.gdshader")
const O := Vector3.ZERO
const ONE := Vector3.ONE
const TILT := .242
const SKY_COLOURS := [
	[0x26227b, 0x55bef4, 0xffbecb],
	[0x473298, 0xf77895, 0xffe684],
	[0x132578, 0x42c7e9, 0x6fffdb],
	[0x221669, 0x8c74f6, 0xffcf8a],
]


static func point(p: Vector2, z: float) -> Vector3:
	return Vector3((p.x - 800) * .01, ((450 - p.y) * .01 + sin(TILT) * z) / cos(TILT), z)


static func gradient(parent: Node) -> ShaderMaterial:
	var sky := ColorRect.new()
	UI.mount(parent, sky, UI.SCREEN)
	var ink := ShaderMaterial.new()
	ink.shader = DAWN
	sky.material = ink
	return ink


static func tint(ink: ShaderMaterial, chapter: int) -> void:
	var colours: Array = SKY_COLOURS[chapter]
	for i in 3:
		ink.set_shader_parameter(["zenith", "horizon", "glow"][i], B.tint(colours[i]))


static func distant(root: Node3D) -> void:
	var b := B.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 341827
	# A parade of tiny floating post offices sits far behind the bridge.
	for i in 13:
		var y: float = 584 + 39.0 * cos(i * 1.1)
		var center := point(Vector2(-36 + 139 * i, y), -13.0)
		var f := rng.randf_range(.41, .84)
		_tower(b, center, f, rng)
	for side: int in [-1, 1]:
		var center := point(Vector2(800 + side * 795, 382 - side * 55), -8.5)
		_tower(b, center, 1.26, rng)
		for j in 35:
			var h := rng.randf_range(0, 1.15)
			var p := point(Vector2(800 + side * (739 - j * 22), 570 + h * 127 + sin(j * .32) * 83), -7.5)
			b.orb(
				0x9d8feb,
				p,
				Vector3(.68, .56, .67) * rng.randf_range(.43, 1.47),
				O,
				.54,
				12,
				8,
				0,
				PI,
				0,
				TAU,
				0xffe2d6
			)
		for j in 9:
			var p := point(Vector2(800 + side * (841 - j * 21), 365 + sin(j * .27) * 51), -6.1)
			b.orb(
				0x9398ea,
				p,
				Vector3(.36, .295, .58) * rng.randf_range(.62, 1.3),
				O,
				.51,
				12,
				7,
				0,
				PI,
				0,
				TAU,
				0xffe9e9
			)
	B.put(root, b.mesh(B.material(0x8895ee, .34, 2.52)))


static func planet(root: Node3D) -> Node3D:
	var b := B.new()
	var p := point(Vector2(1241, 181), -12.5)
	b.orb(0xe258ae, p, ONE * .651, O, .36, 36, 22, 0, PI, 0, TAU, 0xffd66a)
	for i in 3:
		b.ring(
			[0xffc265, 0xffe6aa, 0xfaa3fe][i],
			p,
			1.03 + .086 * i,
			.026 if i else .058,
			Vector3(1.09, 0, -.343),
			.8,
			56
		)
	for i in 6:
		b.orb(
			0xffedb5,
			p + Vector3(cos(i * 3.13) * (1.43 + .16 * i), sin(i * 13.9) * .39, .31),
			ONE * (.084 - i * .009),
			O,
			.74
		)
	return B.put(root, b.mesh(B.material(0x9ca6fb, .25, .26)))


static func _tower(b: B, p: Vector3, f: float, rng: RandomNumberGenerator) -> void:
	b.tube(0x302a7e, p - Vector3.UP * .292 * f, .153 * f, .74 * f, .822 * f, O, .18, 7, false, true, 0x6a8cdf)
	b.tube(0xcf98c7, p + Vector3.UP * .121 * f, .733 * f, .763 * f, .08 * f, O, .31, 8)
	b.tube(0xeecc9f, p + Vector3.UP * .192 * f, .716 * f, .718 * f, .1 * f, O, .2, 9)
	for i in 3:
		var h := rng.randf_range(.42, .89) + (.49 if i == 1 else 0.0)
		var w := rng.randf_range(.132, .195)
		var q := p + Vector3((i - 1) * .38, .22, .038 * i) * f
		b.tube(
			0x544eab, q + Vector3.UP * h * .5 * f, w * f, w * .89 * f, h * f, O, .23, 8, false, true, 0xb484e3
		)
		q += Vector3.UP * h * f
		b.tube(0x8c5bd4, q, w * 1.29 * f, w * 1.33 * f, .08 * f, O, .18, 9)
		b.orb(0xfd9454, q, ONE * w * f, O, .3, 12, 5, 0, PI * .49, 0, TAU, 0xffde81)
		b.bar(0xfdc56b, q, q + Vector3.UP * .413 * f, .019 * f, .69)
		for j in 3:
			b.orb(
				0xfff697,
				q + Vector3(.082 * (j - 1), -.12, w * .925) * f,
				Vector3(.023, .061, .021) * f,
				O,
				.9
			)
	for j in 3:
		var q := p + Vector3(rng.randf_range(-.5, .5), .107, .523) * f
		b.bar(0x69f5ff, q, q - Vector3.UP * rng.randf_range(.66, 1.49) * f, .023 * f, .54)
