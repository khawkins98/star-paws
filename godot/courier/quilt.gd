extends Node3D
## Six loads build the blanket in order. All pieces share Nori's local
## space so a half-finished quilt travels with her when the lift arrives.
const B := preload("res://flight/batch.gd")
const M := preload("res://courier/models.gd")
const O := Vector3.ZERO
const ONE := Vector3.ONE
const GOLD := 0xffc635
const MILK := 0xfff9ea
const CORAL := 0xff4664

var warm: MeshInstance3D
var cool: MeshInstance3D
var clasp: MeshInstance3D
var wool: MeshInstance3D
var pillow: MeshInstance3D
var fringe: MeshInstance3D
var stars: MeshInstance3D
var sewn := 0


func _ready() -> void:
	hide()


func stitch() -> void:
	cool = _patchwork(false)
	warm = _patchwork(true)
	clasp = _button()
	wool = _fleece()
	pillow = _cushion()
	fringe = _tassel()
	stars = _embroidery()


# x runs from the shoulder to the tail. The second coordinate follows
# the curve of the whale from behind her back to just below the fin.
static func _hem(x: float, y: float, thickness := 0.) -> Vector3:
	var rad := .853 - .452 * x + .126 * sin(PI * x) + thickness
	var a := lerpf(-.513, 2.224, y)
	return Vector3(.275 + 1.414 * x + .11 * y, .125 * x + rad * cos(a), -.064 - .135 * x + rad * sin(a))


func _patchwork(toasty: bool) -> MeshInstance3D:
	var b := B.new()
	var cols := [0x663bbc, 0xbc61f3] if not toasty else [0xea5327, 0xffaf3d]
	# Each quilt square puffs between its seams.
	const N := 5
	for i in 4:
		for j in 4:
			var start := b.points.size()
			var ink: int = cols[(i + j) % 2]
			for u in N + 1:
				for v in N + 1:
					var f := u / float(N)
					var g := v / float(N)
					var x := (i + f) * .25
					var y := (j + g) * .25
					var puff := sin(PI * f) * sin(PI * g)
					var normal := _hem(x, y, .01) - _hem(x, y)
					var tint := B.tint(ink, .34).darkened(.14 * (1. - puff))
					b.vertex(_hem(x, y, puff * .051), normal.normalized(), tint)
					if u and v:
						var k := start + u * (N + 1) + v
						b.quad(k - N - 2, k - N - 1, k, k - 1)
	for side: int in [0, 1]:
		for i in 20:
			b.bar(0x651e69, _hem(side, i * .05), _hem(side, (i + 1) * .05), .042, .4)
			b.bar(GOLD, _hem(i * .05, side), _hem((i + 1) * .05, side), .036, .63)
	# A broken running stitch down each line of the patchwork.
	for i in 3:
		for j in 11:
			var x := .25 * (i + 1)
			var y := (j + 1) * .08
			b.bar(MILK, _hem(x, y, .017), _hem(x, y + .037, .017), .012, .66)
	return M.put(self, b, false)


func _button() -> MeshInstance3D:
	var b := B.new(1)
	var p := _hem(.30, .73, .079)
	# Enamel heart set in a gold safety clasp.
	b.tube(0x9a3948, p, .201, .214, .107, B.Z_AXIS, .41, 28, true)
	p.z += .06
	b.tube(GOLD, p, .217, .198, .061, B.Z_AXIS, .63, 28, true)
	for s: int in [-1, 1]:
		b.orb(
			CORAL,
			p + Vector3(.048 * s, .005, .041),
			Vector3(.083, .138, .047),
			Vector3(0, 0, -s * .596),
			.65,
			14,
			9
		)
	b.orb(MILK, p + Vector3(.064, .061, .084), ONE * .025, O, 1)
	return M.put(self, b)


func _fleece() -> MeshInstance3D:
	var b := B.new(1)
	for i in 14:
		var p := _hem(0, i / 13., .015)
		b.orb(0xfbbacd, p, Vector3(.114, .129, .116), O, .5, 13, 9, 0, PI, 0, TAU, MILK)
	for i in 13:
		var p := _hem(i / 12., 1)
		b.orb(MILK, p, ONE * .102, O, .58, 11, 8)
	return M.put(self, b, false)


func _cushion() -> MeshInstance3D:
	var b := B.new(1)
	# A second sleeper tucked under her cheek.
	for i in 5:
		var a := i * TAU / 5. + .24
		var p := Vector3(.302 * cos(a), .106 * sin(a), 0)
		b.orb(0xa672ef, p, Vector3(.229, .214, .197), O, .59, 19, 12, 0, PI, 0, TAU, MILK)
	b.orb(0xdac6ff, O, Vector3(.416, .242, .244), O, .65, 24, 12, 0, PI, 0, TAU, MILK)
	for s: int in [-1, 1]:
		var p := Vector3(.147 * s, .053, .242)
		b.ring(M.NAVY, p, .056, .021, Vector3(0, 0, PI), .64, 20, 5, PI)
		b.orb(CORAL, Vector3(.216 * s, -.043, .219), Vector3(.057, .025, .021), O, .9)
	b.orb(M.NAVY, Vector3(0, -.061, .244), ONE * .031, O, 1)
	return M.put(self, b, false)


func _tassel() -> MeshInstance3D:
	var b := B.new(1)
	b.bar(GOLD, O, Vector3(.127, -.19, 0), .028, .56)
	b.orb(CORAL, Vector3(.127, -.19, 0), ONE * .099, O, .51, 14, 8)
	b.ring(GOLD, Vector3(.127, -.232, 0), .078, .025, B.Z_AXIS, .81, 15)
	for i in 7:
		b.bar(
			GOLD if i % 2 else CORAL,
			Vector3(.127, -.24, 0),
			Vector3(.031 + .054 * i, -.49 + .02 * sin(i), .04 * sin(3 * i)),
			.038,
			.62
		)
	var piece := M.put(self, b)
	piece.position = _hem(1, .943, .048)
	return piece


func _embroidery() -> MeshInstance3D:
	var b := B.new(1)
	for h in [
		Vector3(.61, .55, .183), Vector3(.836, .34, .121), Vector3(.85, .78, .099), Vector3(.242, .323, .127)
	]:
		var p := _hem(h.x, h.y, .097)
		for a in 4:
			b.plate(
				MILK,
				PackedVector2Array([Vector2(-h.z * .3, 0), Vector2(h.z * .3, 0), Vector2(0, h.z)]),
				p,
				.036,
				Vector3(0, 0, a * PI * .5),
				.01,
				.92
			)
		b.orb(GOLD, p + Vector3.BACK * .024, ONE * h.z * .24, O, .98)
	return M.put(self, b)


func pose(done: int, t: float, settle: float) -> void:
	sewn = mini(done, 6)
	visible = sewn > 0
	if not visible:
		return
	warm.visible = sewn >= 4
	cool.visible = not warm.visible
	wool.visible = sewn >= 2
	pillow.visible = sewn >= 3
	fringe.visible = sewn >= 5
	stars.visible = sewn >= 6
	pillow.position = Vector3(.137, -.523 + .013 * sin(1.76 * t), .793)
	pillow.rotation.z = .13 + .059 * sin(t * 1.52)
	fringe.rotation.z = .193 + .271 * sin(t * 2.479 - .6)
	scale = ONE * (1. + settle * .076)
