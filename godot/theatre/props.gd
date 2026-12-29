extends RefCounted

## Hand-built toys for the puppet theatre. IDs match world/companion.gd.
## Keep the root transform neutral. +Z is the audience, +Y is the sky.
const Kit := preload("res://world/kit.gd")
const Assembly := preload("res://world/assembly.gd")
const Batch := preload("res://flight/batch.gd")
const Z := Vector3.ZERO
const X := Vector3.RIGHT
const Y := Vector3.UP
const FRONT := Vector3.BACK
const FACE := Vector3(PI / 2., 0, 0)
const GOLD := Color("ffae1b")
const LEMON := Color("fff477")
const NIGHT := Color("141944")
const RED := Color("fe2742")
const W := Color("fff8db")
const ICE := Color("73fcff")
const TEAL := Color("10cdf9")
const BLUE := Color("2564dc")
const PLUM := Color("6226c9")
const PINK := Color("ff65bf")
const MINT := Color("5cffad")

## Assembly combines the island kit’s round parts. Batch handles the facets,
## bevels and paint gradients. Each toy needs only a handful of draw calls.
var k: Kit = Assembly.new()
var b: Batch
var tilt := Z
var offset := Z
var enamel := Batch.material(0xa2deff, 0., 0., true)


func make(id: int) -> Node3D:
	var toy := Node3D.new()
	var model := k.node(toy)
	b = Batch.new()
	tilt = Z
	offset = Z
	match id:
		0:
			_tulip()
		1:
			_volcano()
		2:
			_snowflake()
		3:
			_robot()
		4:
			_biscuit()
		5:
			_train()
		6:
			_trumpet()
		7:
			_crystals()
		8:
			_egg()
		9:
			_fish()
		10:
			_music_box()
		11:
			_boat()
		12:
			_book()
		13:
			_ink()
		14:
			_moon()
		15:
			_sunshine()
		16:
			_mirror()
		17:
			_moth()
	k.flush(model)
	if not b.points.is_empty():
		Batch.put(model, b.mesh(enamel))
	model.rotation = tilt
	model.position = offset
	return toy


func _shine(p: Vector3, r: float, color := W) -> void:
	k.orb(p, Vector3(.21, 1, .195) * r, color, Z, 1.)
	k.orb(p, Vector3(.73, .18, .19) * r, color, Z, 1.)
	k.ball(p, .28 * r, color, 1.)


func _tulip() -> void:
	tilt = Vector3(.12, -.1, 0)
	# Terracotta, turquoise glaze, golden paw.
	b.tube(0x9e2734, Vector3(0, -.413, 0), .19, .233, .245, Z, .08, 32, true, true, 0xfa6738)
	k.ring(Y * -.532, .179, .023, Color("d55021"))
	k.pipe(Y * -.286, .09, .257, Color("129db4"), .26, Z, .13, 32)
	k.ring(Y * -.252, .253, .023, ICE, Z, .23)
	k.pipe(Y * -.33, .026, .26, GOLD, -1, Z, .15, 36)
	k.pipe(Y * -.246, .017, .23, Color("52304a"), -1, Z, 0., 30)
	k.paw(Vector3(.021, -.422, .213), .454, LEMON, .69)
	k.rod(-Y * .24, Y * .205, .035, Color("28953d"))
	for side: float in [-1, 1]:
		var leaf := Vector3(.177 * side, -.11 + .024 * side, 0)
		k.orb(leaf, Vector3(.223, .092, .057), Color("56d531"), Vector3(0, 0, side * .54), .07, 21)
		k.rod(Vector3(0, -.21, .046), leaf + Vector3(.144 * side, .08, .04), .014, Color("b8ed50"), .004)
	# One large cup with a trio of overlapping petals.
	b.orb(0xbf0e3c, Y * .29, Vector3(.308, .235, .215), Z, .03, 32, 14, 0, PI, 0, TAU, 0xfd2832)
	for side: float in [-1, 1]:
		b.orb(
			0xe4053c,
			Vector3(.184 * side, .306, .054),
			Vector3(.129, .28, .159),
			Vector3(0, 0, -.49 * side),
			.08,
			24,
			14,
			0,
			PI,
			0,
			TAU,
			0xff4436
		)
	b.orb(0xb90a37, Vector3(0, .307, .136), Vector3(.18, .26, .136), Z, .05, 30, 16, 0, PI, 0, TAU, 0xff5348)
	k.orb(Vector3(-.081, .443, .242), Vector3(.049, .016, .013), Color("ffc9b4"), Vector3(0, 0, .91), .71)
	# Sprig is about to sneeze. The tulip is curious, a little worried.
	for side: float in [-1, 1]:
		_eye(Vector3(.078 * side, .271, .256), .035)
		k.rod(Vector3(.096 * side, .337, .248), Vector3(.048 * side, .351, .268), .009, NIGHT, -1, .094)
		k.orb(
			Vector3(.117 * side, .224, .233),
			Vector3(.033, .014, .015),
			Color("ff7779"),
			Vector3(0, side * .267, 0),
			.461,
			14
		)
	k.orb(Vector3(0, .204, .259), Vector3(.019, .024, .014), NIGHT, Z, .067, 17)
	k.orb(Vector3(0, .195, .272), Vector3(.012, .008, .004), PINK, Z, .418)


func _volcano() -> void:
	tilt = Vector3(.158, -.19, -.057)
	offset = Vector3(0, -.013, 0)
	# Thick toast, red tomato, cheese, a ruffle of lettuce, toast again.
	for n in 2:
		var y: float = -.424 + .308 * n
		var crust := Vector3(.9 - .09 * n, .138, .686 - .041 * n)
		b.box(0xd96623, Y * y, crust, Z, .09, .04)
		b.box(0xffcc79, Y * (y + .017), crust + Vector3(.008, -.064, .008), Z, .14, .026)
	b.tube(0x9b2b21, Y * -.331, .42, .422, .075, Z, .12, 22, true)
	b.box(0xffbc2b, Y * -.283, Vector3(.864, .047, .792), Vector3(0, .27, 0), .24, .018)
	for j in 17:
		var a := TAU * j / 17.
		var p := Vector3(.411 * sin(a), -.225 + .016 * cos(5 * a), .31 * cos(a))
		k.orb(p, Vector3(.121, .052, .09), Color("75dc34"), Vector3(0, a, .344 * sin(a * 4)), .1, 14)
	b.tube(0xb82f24, Y * -.055, .331, .332, .069, Z, .12, 22, true, true, 0xff4630)
	# Mountain of crust with gooey ketchup lava.
	b.tube(0x8c3319, Y * .133, .337, .163, .336, Z, .13, 12, false, true, 0xe27523, .18)
	k.pipe(Y * .291, .05, .19, RED, .163, Z, .21, 24)
	k.pipe(Y * .315, .021, .129, GOLD, -1, Z, .7, 24)
	for j in 9:
		var a := TAU * j / 9.
		var axis := Vector3(sin(a), 0, cos(a))
		var y := .2 - .084 * cos(4 * a)
		var end := axis * (.179 + (.3 - y) * .514) + Y * y
		k.rod(axis * .148 + Y * .303, end, .058, RED, .038, .19)
		k.ball(end, .04, RED, .19, 14)
	for i: float in [-1, 0, 1]:
		var p := Vector3(i * .172, .503 - .054 * absf(i), 0)
		k.rod(Vector3(.04 * i, .319, 0), p, .029, Color("ff7422"), .005, .7)
		k.ball(p, .052, GOLD, .52, 16)
		k.ball(Vector3(i * .27, .394 - .074 * absf(i), .064), .023, LEMON, .62)


func _snowflake() -> void:
	tilt = Vector3(.118, -.13, .14)
	for i in 6:
		var a := TAU * i / 6.
		var arm := Y.rotated(FRONT, a)
		var across := arm.cross(FRONT)
		var next := Y.rotated(FRONT, a + TAU / 6.)
		k.rod(arm * .09, arm * .545, .053, BLUE, .041, .19)
		k.rod(arm * .09 + FRONT * .033, arm * .545 + FRONT * .033, .036, ICE, .029, .31)
		k.rod(arm * .24, next * .24, .021, TEAL, -1, .16)
		for side: float in [-1, 1]:
			var tip := arm * .442 + across * .132 * side
			k.rod(arm * .309, tip, .041, TEAL, .032, .24)
			k.ball(tip, .038, ICE, .3)
		b.tube(0x155aec, arm * .547, .059, .059, .093, Vector3(PI * .5, 0, a), .17, 6)
		k.ball(arm * .547 + FRONT * .05, .03, W, .9, 12)
		k.ball(arm * .547 - FRONT * .05, .03, ICE, .9, 12)
	b.tube(0x4855cb, Z, .171, .171, .151, FACE, .05, 6)
	b.tube(0x14bdfe, FRONT * .116, .162, .083, .088, FACE, .243, 6)
	b.tube(0xf8ffff, FRONT * .191, .084, 0, .065, FACE, .48, 6)
	b.tube(0xbaffff, -FRONT * .133, .084, .162, .116, FACE, .384, 6)
	_shine(Vector3(.118, .099, .206), .058)


func _key(at: Vector3, s: float) -> void:
	k.pipe(at + Y * .053 * s, .158 * s, .024 * s, GOLD, -1, Z, .14, 18)
	k.pipe(at + Y * .019 * s, .043 * s, .055 * s, Color("ca6120"), -1, Z, .1, 18)
	for x: float in [-1, 1]:
		k.ring(at + Vector3(x * .078, .141, 0) * s, .079 * s, .024 * s, GOLD, FACE, .16)
		k.ball(at + Vector3(x * .086, .214, .015) * s, .013 * s, W, .78)


func _wheel(p: Vector3, r: float, hue: Color) -> void:
	k.pipe(Vector3(p.x, p.y, 0), p.z * 2., r * .33, NIGHT, -1, FACE, .06, 18)
	for side: float in [-1, 1]:
		var hub := Vector3(p.x, p.y, p.z * side)
		k.pipe(hub, .094, r, NIGHT, -1, FACE, .04, 24)
		k.pipe(hub + FRONT * .05 * side, .03, r * .783, hue, -1, FACE, .16, 24)
		k.ring(hub + FRONT * .066 * side, r * .754, r * .112, W, FACE, .13)
		k.ball(hub + FRONT * .062 * side, r * .327, GOLD, .17, 18)


func _robot() -> void:
	tilt = Vector3(.129, -.218, -.044)
	_key(Vector3(0, .361, 0), .932)
	b.box(0x2774f7, Vector3(0, .164, 0), Vector3(.689, .403, .453), Z, .09, .069)
	b.box(0x71dffe, Vector3(0, .169, .187), Vector3(.61, .35, .117), Z, .16, .052)
	b.box(0x132147, Vector3(0, .172, .208), Vector3(.566, .284, .118), Z, .04, .05)
	b.box(0x233555, -Y * .055, Vector3(.28, .11, .257), Z, .07, .029)
	b.box(0xf46d26, -Y * .212, Vector3(.466, .31, .361), Z, .13, .048)
	b.box(0xffbb27, Vector3(0, -.19, .175), Vector3(.351, .193, .051), Z, .16, .02)
	b.box(0x162448, -Y * .351, Vector3(.686, .063, .436), Z, .1, .036)
	for x: float in [-1, 1]:
		k.orb(Vector3(x * .351, .171, 0), Vector3(.065, .105, .114), GOLD, Z, .1, 18)
		k.orb(Vector3(x * .132, .195, .267), Vector3(.039, .069, .012), ICE, Z, .96, 17)
		k.orb(Vector3(x * .171, .107, .267), Vector3(.043, .021, .014), PINK, Z, .84, 14)
		k.rod(Vector3(0, .09, .268), Vector3(x * .049, .113, .265), .009, ICE, -1, .93)
		k.ball(Vector3(x * .246, -.136, 0), .075, NIGHT)
		var fist := Vector3(x * .421, -.237 + .168 * x, .054)
		k.rod(Vector3(x * .246, -.136, 0), fist, .057, BLUE, .072)
		k.ball(fist, .103, RED, .096, 18)
		_wheel(Vector3(x * .214, -.452, .155), .116, BLUE)
	for i in 3:
		k.ball(Vector3((i - 1) * .106, -.19, .2), .035, [RED, BLUE, ICE][i], .44, 15)
		b.box(0x073174, Vector3(0, .098 + i * .064, -.225), Vector3(.38, .035, .025), Z, .05, .009)
	k.paw(Vector3(0, -.214, -.18), .684, W, .6)


func _biscuit() -> void:
	tilt = Vector3(.091, -.321, -.094)
	b.tube(0xba551e, Z, .507, .505, .152, FACE, .081, 46, true, true, 0xe98121)
	b.orb(0xe08430, -FRONT * .061, Vector3(.479, .473, .046), Z, .138, 35, 14, 0, PI, 0, TAU, 0xffbd58)
	b.ring(0xdf7620, Z, .451, .084, Z, .09, 48, 13)
	b.orb(0xf69438, FRONT * .068, Vector3(.514, .518, .062), Z, .16, 44, 18, 0, PI, 0, TAU, 0xffce73)
	# An uneven edge and little sugar crumbs.
	for i in 31:
		var a := TAU * i / 31.
		var ax := Vector3(sin(a), cos(a), 0)
		k.ball(ax * (.458 + .013 * cos(a * 7)), .083, Color("dd7d2a"), .063)
		var spot := ax * (.317 + .12 * cos(a * 9))
		k.ball(
			spot + FRONT * (.127 - spot.length_squared() * .185),
			.014 + .005 * sin(4 * a),
			LEMON if i % 3 == 0 else Color("c16b2b"),
			.13,
			10
		)
	for p: Vector3 in [
		Vector3(-.25, .25, .089),
		Vector3(.025, .352, .071),
		Vector3(.307, .198, .084),
		Vector3(-.375, -.047, .063),
		Vector3(-.151, -.058, .061),
		Vector3(.08, .095, .102),
		Vector3(.32, -.095, .072),
		Vector3(.156, -.279, .068),
		Vector3(-.121, -.314, .095)
	]:
		var pos := Vector3(p.x, p.y, .129 - (p.x * p.x + p.y * p.y) * .129)
		var turn := Vector3(-p.y * .28, p.x * .28, p.x * 7.)
		k.orb(pos - FRONT * .008, Vector3(p.z * 1.141, p.z, .019), Color("b76924"), turn, .07, 17)
		b.box(0x752c19, Vector3(p.x, p.y, -.087), Vector3(p.z * 1.1, p.z * .976, .047), turn, .137, .011)
		b.box(0x602133, pos, Vector3(p.z * 1.62, p.z * 1.314, .089), turn, .061, .023)
		b.box(0x98422d, pos + FRONT * .016, Vector3(p.z * 1.252, p.z * .912, .073), turn, .13, .017)


func _train() -> void:
	tilt = Vector3(.154, .307, -.021)
	offset = Vector3(-.027, .023, 0)
	# Ruby cab, brass handrail, twin red buffers.
	b.box(0xe92e49, Vector3(.31, .094, 0), Vector3(.412, .587, .439), Z, .06, .044)
	for side: float in [-1, 1]:
		b.box(0x113148, Vector3(.31, .16, .221 * side), Vector3(.277, .234, .047), Z, .047, .02)
		b.box(0x56e5ff, Vector3(.31, .16, .249 * side), Vector3(.212, .171, .034), Z, .351, .015)
		k.block(Vector3(.31, .165, .271 * side), Vector3(.036, .202, .028), GOLD)
		k.rod(Vector3(-.393, -.319, .329 * side), Vector3(.37, -.319, .329 * side), .022, GOLD, -1, .18, 12)
		k.paw(Vector3(.313, -.057, .219 * side), .47, LEMON, .67)
	b.box(0x263581, Vector3(.31, .382, 0), Vector3(.54, .117, .591), Z, .06, .049)
	b.box(0xeda321, Vector3(.31, .329, 0), Vector3(.522, .032, .555), Z, .26, .014)
	var drum := Vector3(-.18, -.007, 0)
	var long_axis := Vector3(0, 0, PI * .5)
	k.pipe(drum, .603, .213, Color("02b8cb"), -1, long_axis, .094, 28)
	for x: float in [-.453, -.31, -.02]:
		k.pipe(Vector3(x, -.007, 0), .038, .221, GOLD, -1, long_axis, .1, 28)
	k.pipe(Vector3(-.512, -.007, 0), .077, .205, NIGHT, -1, long_axis, .1, 28)
	k.ball(Vector3(-.546, -.007, 0), .117, GOLD, .2, 21)
	k.ball(Vector3(-.593, -.007, 0), .083, LEMON, .75, 18)
	k.pipe(Vector3(-.332, .277, 0), .25, .066, NIGHT, .119, Z, .064, 20)
	k.pipe(Vector3(-.332, .4, 0), .051, .131, RED, -1, Z, .08, 24)
	k.ring(Vector3(-.332, .432, 0), .124, .016, GOLD)
	k.ball(Vector3(-.115, .212, 0), .067, GOLD, .11, 19)
	b.box(0x1e2551, Vector3(-.004, -.196, 0), Vector3(1.156, .116, .525), Z, .03, .046)
	for x: float in [-.523, .523]:
		k.ball(Vector3(x, -.214, .239), .055, RED, .17)
	for i in 3:
		_wheel(Vector3((i - 1) * .365, -.321, .241), .179 if i == 2 else .152, RED)
	b.box(0x971631, Vector3(.523, .157, 0), Vector3(.022, .24, .315), Z, .044, .009)
	for side: float in [-1, 1]:
		k.ball(Vector3(.511, -.061, .124 * side), .032, GOLD, .32)


# A five-pointed charm with ridges catching the key light.
func _star(at: Vector3, r: float, hue := 0xffca1c, angle := 0., glow := .32) -> void:
	var centre := at + FRONT * r * .381
	var low := at - FRONT * r * .237
	for i in 10:
		var az := angle + i * PI * .2
		var point := at + Y.rotated(FRONT, az) * r * (.46 if i % 2 else 1.)
		var next := at + Y.rotated(FRONT, az + PI * .2) * r * (1. if i % 2 else .46)
		var normal := (point - centre).cross(next - centre).normalized()
		var base := (next - low).cross(point - low).normalized()
		var start := b.points.size()
		for p: Vector3 in [centre, point, next]:
			b.vertex(p, normal, Batch.tint(hue, glow))
		for p: Vector3 in [low, next, point]:
			b.vertex(p, base, Batch.tint(hue, glow))
		b.triangle(start, start + 2, start + 1)
		b.triangle(start + 3, start + 5, start + 4)


func _trumpet() -> void:
	tilt = Vector3(.106, -.386, .216)
	offset = Vector3(-.067, -.023, -.067)
	var stem := Vector3(0, 0, -PI * .5)
	var brass := 0xffab1a
	# Lip, leadpipe, two sweeping bends and three piston valves.
	k.rod(Vector3(-.541, .106, 0), Vector3(-.464, .106, 0), .074, GOLD, .029, .18, 25)
	k.pipe(Vector3(-.546, .106, 0), .036, .084, LEMON, -1, stem, .1, 24)
	k.rod(Vector3(-.5, .106, 0), Vector3(.111, .106, 0), .043, GOLD, -1, .12, 18)
	b.ring(brass, Vector3(.111, -.093, 0), .199, .043, Vector3(0, 0, -PI * .5), .09, 24, 12, PI)
	b.ring(0x883be0, Vector3(-.305, -.166, 0), .126, .049, Vector3(0, 0, PI * .5), .1, 24, 12, PI)
	k.rod(Vector3(-.305, -.291, 0), Vector3(.111, -.291, 0), .044, GOLD, -1, .16, 18)
	k.rod(Vector3(-.305, -.04, 0), Vector3(.235, -.04, 0), .067, PLUM, -1, .13, 20)
	for i in 3:
		var x: float = -.238 + .144 * i
		k.pipe(Vector3(x, -.027, .058), .363, .045, PLUM, -1, Z, .14, 18)
		k.pipe(Vector3(x, .183, .058), .137, .023, GOLD, -1, Z, .21, 14)
		k.pipe(Vector3(x, .251, .058), .044, .056, GOLD, -1, Z, .12, 18)
		k.pipe(Vector3(x, .272, .058), .017, .049, W, -1, Z, .56, 18)
		for y: float in [-.185, .127]:
			k.pipe(Vector3(x, y, .058), .037, .049, GOLD, -1, Z, .172, 18)
	# Purple lacquer bell with a brass lip and a deep throat.
	var contour := [
		Vector2(.167, .06), Vector2(.344, .086), Vector2(.444, .124), Vector2(.529, .204), Vector2(.611, .353)
	]
	for i in 4:
		var start: Vector2 = contour[i]
		var end: Vector2 = contour[i + 1]
		var mid := Vector3((start.x + end.x) * .5, -.04, 0)
		b.tube(0x6528ba, mid, start.y, end.y, end.x - start.x, stem, .18, 26, true, false, 0x9647f6)
	k.pipe(Vector3(.284, -.04, 0), .055, .091, GOLD, -1, stem, .18, 24)
	k.pipe(Vector3(.444, -.04, 0), .035, .152, GOLD, -1, stem, .18, 24)
	b.tube(0x1e0a37, Vector3(.557, -.04, 0), .043, .343, .11, stem, .11, 34, true, false, 0xc33696)
	k.pipe(Vector3(.5, -.04, 0), .013, .051, NIGHT, -1, stem, .03, 18)
	b.ring(brass, Vector3(.61, -.04, 0), .35, .035, Vector3(0, PI * .5, 0), .21, 44, 12)
	_shine(Vector3(.566, .279, .159), .057, LEMON)


func _crystals() -> void:
	tilt = Vector3(.118, -.048, -.043)
	# Violet prisms with six distinct faces, a paler tip and a shadowed root.
	for crystal: Vector4 in [
		Vector4(.081, -.113, .966, .014),
		Vector4(-.137, -.047, .798, .471),
		Vector4(.212, -.037, .726, -.452),
		Vector4(.018, .081, .624, -.225),
		Vector4(-.061, .214, .471, .384),
		Vector4(.198, .211, .356, -.534)
	]:
		var foot := Vector3(crystal.x, -.42, crystal.y)
		var h := crystal.z
		var axis := Y.rotated(FRONT, crystal.w)
		var rot := Vector3(0, 0, crystal.w)
		var r := .165 * h + .03
		var rad := r * .918
		var colour := 0x9645ff if h > .7 else 0xc844fe
		b.tube(0x3f169d, foot + axis * h * .36, r, rad, h * .72, rot, .13, 6, false, true, colour, .21)
		b.tube(0xad4eff, foot + axis * h * .86, rad, 0, h * .28, rot, .21, 6, false, true, 0xffdcff, .21)
		var side := Vector3(cos(rot.z), sin(rot.z), 0)
		var rib := -side * r * .405 + FRONT * r * .811
		k.rod(foot + axis * h * .361 + rib, foot + axis * h * .684 + rib, .013, Color("f7caff"), .005, .61, 6)
	# Soft gold, amethyst and blue stones along the matrix.
	k.orb(Vector3(0, -.409, 0), Vector3(.507, .123, .312), Color("29165b"), Z, .13, 20)
	for i in 11:
		var x := float(i - 5) / 10.
		var p := Vector3(x, -.425 - .033 * cos(i * 4.), .329 - .62 * x * x)
		var gem := 0x5875fe if i % 3 == 0 else (0xa920de if i % 2 == 0 else 0x9835fd)
		b.orb(
			gem, p, Vector3(.093, .081, .076), Vector3(.17, -x, .35 * i), .08, 7, 5, 0, PI, 0, TAU, 0xd66fff
		)
		if i in [3, 7, 10]:
			k.ball(p + Vector3(-.042, .016, .045), .039, GOLD, .192)
	_shine(Vector3(-.285, .232, .054), .078)
	_shine(Vector3(.351, -.071, .24), .081, LEMON)
	_shine(Vector3(.169, .491, .038), .064)


func _egg() -> void:
	tilt = Vector3(.08, -.099, -.145)
	# The shell comprises two half ellipsoids. The top is noticeably taller.
	var centre := -Y * .102
	var r := .411
	b.orb(0x24d3c7, centre, Vector3(r, .652, r), Z, .14, 42, 18, 0, PI * .5, 0, TAU, 0xbefff7)
	b.orb(0x2884dd, centre, Vector3(r, .433, r), Z, .19, 42, 14, PI * .5, PI, 0, TAU, 0x24d3c7)
	for row in 4:
		var a := .948 - row * .591
		var h := .652 if a > 0 else .433
		var pitch := -atan(tan(a) * r / h)
		var n := 5 if row == 0 else 8
		for i in n:
			var u := i * TAU / n + (.416 if row % 2 else -.126)
			var p := centre + Vector3(sin(u) * r * cos(a), h * sin(a), cos(u) * r * cos(a))
			var size := .064 + .017 * cos(i * 4. + row * .92)
			var shade: Color = [BLUE, PLUM, TEAL][(i + row) % 3]
			if i == 0 and row == 2:
				shade = GOLD
			k.orb(p, Vector3(size, size, .024), shade, Vector3(pitch, u, 0), .06, 22)
	# A pair of curling baby horns.
	for side: float in [-1, 1]:
		var base := Vector3(side * .174, .396, .076)
		var elbow := Vector3(side * .286, .477, .051)
		k.rod(base, elbow, .093, GOLD, .055, .11, 19)
		k.ball(elbow, .055, GOLD, .16, 16)
		k.rod(elbow, Vector3(side * .293, .58, .019), .054, LEMON, .006, .08, 18)
	k.orb(Vector3(-.158, .287, .293), Vector3(.03, .093, .017), W, Vector3(-.534, -.384, -.36), .652, 17)
	k.ball(Vector3(-.191, .185, .326), .023, W, .72)
	_shine(Vector3(.218, -.357, .336), .063, W)


func _eye(p: Vector3, r: float, side := 1.) -> void:
	k.orb(p, Vector3(.94, 1.08, .61) * r, NIGHT, Z, .082, 21)
	k.ball(p + Vector3(-.237, .36, .521 * side) * r, r * .273, W, 1., 16)
	k.ball(p + Vector3(.35, -.197, .562 * side) * r, r * .128, ICE, .79)


func _fish() -> void:
	tilt = Vector3(.033, .077, .037)
	# Divided veil tail with gold fin rays.
	for side: float in [-1, 1]:
		var end := Vector3(.539, side * .267, 0)
		var join := Vector3(.247, .006, 0)
		b.orb(
			0xee3527,
			Vector3(.429, .139 * side, 0),
			Vector3(.241, .116, .061),
			Vector3(0, 0, side * .728),
			.135,
			24,
			11,
			0,
			PI,
			0,
			TAU,
			0xffae19
		)
		k.rod(join + FRONT * .039, end + FRONT * .054, .017, GOLD, .008, .214)
		k.rod(join + FRONT * .044, end + Vector3(.038, -.131 * side, .046), .014, GOLD, .006, .175)
	# Dorsal and pelvic fins.
	k.orb(Vector3(.02, .243, -.028), Vector3(.249, .149, .061), RED, Vector3(0, 0, .611), .07, 21)
	k.orb(Vector3(.048, -.291, -.06), Vector3(.147, .098, .062), RED, Vector3(0, 0, -.525), .09, 16)
	b.orb(0xff8416, Vector3(-.137, 0, 0), Vector3(.439, .361, .278), Z, .11, 36, 19, 0, PI, 0, TAU, 0xff5523)
	b.orb(
		0xffbe37, Vector3(-.18, -.147, 0), Vector3(.357, .215, .267), Z, .13, 28, 12, 0, PI, 0, TAU, 0xff8a19
	)
	for i in 3:
		for j in 2:
			var x := i * .088 - .048
			var y := j * .094 + .081 - .038 * (i % 2)
			var z := sqrt(1. - pow((x + .137) / .439, 2) - pow(y / .361, 2)) * .278
			for side: float in [-1, 1]:
				k.orb(
					Vector3(x, y, z * side),
					Vector3(.028, .039, .014),
					GOLD,
					Vector3(-.21 * side, (.2 + x) * side, 0),
					.18,
					13
				)
	for side: float in [-1, 1]:
		var gill := Vector3(.032, -.137, side * .266)
		k.orb(gill, Vector3(.168, .081, .047), RED, Vector3(0, 0, -.312), .13, 18)
		k.rod(
			gill + Vector3(-.109, .046, side * .029),
			gill + Vector3(.106, -.021, side * .049),
			.013,
			GOLD,
			.003,
			.29
		)
		var eye := Vector3(-.354, .061, side * .238)
		k.ball(eye, .131, W, .17, 23)
		_eye(eye + Vector3(-.022, .013, .087 * side), .105, side)
		k.orb(Vector3(-.323, -.109, side * .257), Vector3(.065, .033, .021), Color("fd6d61"), Z, .21, 17)
	for i in 2:
		k.orb(Vector3(-.548, -.047 - i * .059, .075), Vector3(.057, .038, .057), RED, Z, .19, 18)
	k.ring(Vector3(-.524, .314, 0), .055, .016, ICE, FACE, .31)
	k.ring(Vector3(-.425, .468, 0), .034, .012, TEAL, FACE, .31)
	_shine(Vector3(-.554, .347, .011), .033)


func _music_box() -> void:
	tilt = Vector3(.211, -.183, 0)
	offset = Vector3(-.056, .022, 0)
	# Chased gold box with sapphire enamel and a ruby clasp.
	for side: float in [-1, 1]:
		for z: float in [-.229, .229]:
			k.ball(Vector3(side * .337, -.455, z), .076, GOLD, .097, 19)
	b.box(0xb34624, -Y * .304, Vector3(.868, .317, .591), Z, .05, .053)
	b.box(0xe69715, -Y * .286, Vector3(.895, .285, .626), Z, .087, .044)
	for y: float in [-.439, -.141]:
		b.box(0xffcb37, Y * y, Vector3(.949, .082, .668), Z, .097, .038)
	b.box(0x70183c, -Y * .121, Vector3(.861, .069, .609), Z, .07, .032)
	k.pipe(-Y * .081, .035, .23, Color("d79724"), -1, Z, .146, 32)
	k.pipe(-Y * .061, .024, .185, Color("f23c54"), -1, Z, .07, 32)
	b.box(0x773435, Vector3(0, -.298, .313), Vector3(.679, .176, .022), Z, .067, .011)
	b.box(0x093773, Vector3(0, -.298, .336), Vector3(.636, .147, .022), Z, .14, .01)
	for x: float in [-.259, -.152, .152, .259]:
		_star(Vector3(x, -.298, .353), .058)
	k.ring(Vector3(0, -.261, .367), .089, .024, LEMON, FACE, .236)
	k.orb(Vector3(0, -.261, .367), Vector3(.081, .081, .067), RED, Z, .16, 17)
	k.ball(Vector3(-.031, -.216, .412), .015, W, .81)
	# Hinged lid with a gold musical symbol above the empty red dance floor.
	b.box(0xfc9b1d, Vector3(0, .162, -.313), Vector3(.934, .586, .125), Z, .09, .052)
	b.box(0xffce39, Vector3(0, .162, -.245), Vector3(.858, .536, .071), Z, .15, .035)
	b.box(0x192c74, Vector3(0, .162, -.202), Vector3(.785, .458, .039), Z, .08, .019)
	for side: float in [-1, 1]:
		var bar := Vector3(side * .097, .098 + side * .029, -.158)
		k.orb(bar - X * .047, Vector3(.083, .059, .046), LEMON, Vector3(0, 0, .382), .11, 18)
		k.rod(bar, bar + Y * .198, .019, GOLD, -1, .21, 14)
		k.rod(Vector3(side * .221, -.096, -.198), Vector3(side * .334, -.096, -.198), .028, GOLD)
		k.ball(Vector3(side * .322, .32, -.181), .025, LEMON, .26)
	b.box(0xffd64b, Vector3(0, .277, -.158), Vector3(.231, .062, .047), Vector3(0, 0, .281), .19, .015)
	b.box(0xac5731, Vector3(0, .162, -.381), Vector3(.731, .419, .038), Z, .073, .018)
	k.paw(Vector3(0, .162, -.407), 1.058, LEMON, .432)
	for x: float in [-.301, .301]:
		k.pipe(Vector3(x, -.133, -.347), .135, .045, GOLD, -1, Vector3(0, 0, PI * .5))
	k.rod(Vector3(.416, -.287, 0), Vector3(.589, -.287, 0), .033, GOLD, -1, .18, 16)
	for side: float in [-1, 1]:
		k.ring(Vector3(.59, -.287 + side * .069, 0), .061, .026, GOLD, FACE, .12)
	_shine(Vector3(.406, .367, -.146), .072)


# Small creased paper pieces. Project each triangle onto a thin, bevelled plate.
func _fold(a: Vector2, c: Vector2, d: Vector2, z: float, ink: int, top: int, rotation := Z) -> void:
	b.plate(ink, PackedVector2Array([a, c, d]), FRONT * z, .029, rotation, .006, .18, top)


func _boat() -> void:
	tilt = Vector3(.188, .086, .084)
	offset = Vector3(0, -.081, 0)
	# Fold both sides around the central triangle and close the ends.
	for side: float in [-1, 1]:
		b.panel(
			Vector3(.628 * side, .026, .128),
			Vector3(.628 * side, .026, -.128),
			Vector3(.364 * side, -.368, -.128),
			Vector3(.364 * side, -.368, .128),
			Batch.tint(0x86b9ff, .286)
		)
		_fold(
			Vector2(-.631, .026), Vector2(.631, .026), Vector2(.364, -.368), side * .097, 0x679eff, 0xd4faff
		)
		_fold(
			Vector2(-.631, .026), Vector2(-.364, -.368), Vector2(.364, -.368), side * .098, 0x8db5ff, 0xd4faff
		)
		_fold(
			Vector2(-.627, .026), Vector2(-.363, -.367), Vector2(.302, -.367), side * .115, 0xafdeff, 0xffffff
		)
		_fold(
			Vector2(.627, .026), Vector2(.361, -.367), Vector2(-.364, -.367), side * .129, 0xd7efff, 0xffffff
		)
	# Centre seam and two triangular peaks.
	_fold(Vector2(-.378, -.126), Vector2(.038, .267), Vector2(.031, -.136), .014, 0x44a5ed, 0xd1edff)
	_fold(Vector2(.031, -.136), Vector2(.038, .267), Vector2(.324, -.126), .018, 0xa0ccff, 0xfffcf4)
	b.box(0x6da5eb, Vector3(0, -.368, 0), Vector3(.72, .022, .271), Z, .17, .011)
	k.pipe(Vector3(.027, .222, 0), .677, .022, GOLD, -1, Z, .111, 14)
	_fold(Vector2(.029, .536), Vector2(.421, .451), Vector2(.029, .326), .012, 0xc71041, 0xff4355)
	k.ball(Vector3(.026, .561, 0), .046, GOLD, .264, 18)
	_star(Vector3(.143, .436, .034), .062, 0xfff47a)
	_star(Vector3(.198, -.244, .143), .082, 0x288af8, .13)
	k.rod(Vector3(-.379, -.337, .142), Vector3(.369, -.337, .142), .013, BLUE, -1, .16)


func _book() -> void:
	tilt = Vector3(.102, -.019, -.045)
	offset = Vector3(0, -.043, 0)
	# Feathers overlap the rear cover and taper towards the spine.
	for side: float in [-1, 1]:
		for i in 4:
			var p := Vector3((.423 + .06 * sin(i * .95)) * side, .276 - .089 * i, -.091)
			var rot := Vector3(.051, 0, (1.061 - .297 * i) * side)
			var radius := Vector3(.233 - .017 * i, .073, .038)
			k.orb(p, radius, Color("4394e7"), rot, .09, 21)
			k.orb(p + Vector3(.0, .014, .028), radius * .94, W, rot, .16, 21)
		var rot := Vector3(0, .354 * side, .113 * side)
		var pivot := Basis.from_euler(rot)
		var base := Vector3(.198 * side, -.068, .011)
		b.box(0xac0d3d, base, Vector3(.461, .597, .085), rot, .09, .018)
		for j in 3:
			var origin := base + pivot * Vector3(0, 0, .044 + .023 * j)
			b.box(
				0xffda73 if j == 0 else (0xfff0ac if j == 1 else 0xffffea),
				origin,
				Vector3(.402 - .016 * j, .533 - .017 * j, .026),
				rot,
				.179,
				.008
			)
		for i in 4:
			var origin := base + pivot * Vector3(0, -.142 + .058 * i, .108)
			b.box(0x966149, origin, Vector3(.161 + .032 * ((i + int(side + 1)) % 3), .015, .009), rot, .13)
		_star(base + pivot * Vector3(0, .134, .116), .071, 0x359afa if side < 0 else 0xf17917)
	k.pipe(Vector3(0, -.084, .00), .62, .038, GOLD, -1, Z, .13, 20)
	b.box(0xec194d, Vector3(.134, -.314, .129), Vector3(.079, .207, .019), Vector3(0, 0, .02), .12)
	k.ball(Vector3(0, .237, .01), .05, GOLD, .12)
	_shine(Vector3(.512, .371, .038), .049, LEMON)


func _ink() -> void:
	# Round shoulders rising out of a faceted bottle. The whole pot may topple.
	tilt = Vector3(.175, -.124, -.526)
	offset = Vector3(0, .037, 0)
	b.tube(0x2e1768, -Y * .135, .282, .374, .435, Z, .08, 10, false, true, 0x8d3bff, .122)
	b.tube(0x872cff, Y * .165, .374, .157, .165, Z, .07, 10, false, true, 0x331880, .122)
	k.pipe(Y * .283, .134, .153, PLUM, -1, Z, .031, 26)
	k.pipe(Y * .339, .068, .207, GOLD, -1, Z, .17, 26)
	k.ring(Y * .386, .189, .026, LEMON, Z, .19)
	k.pipe(Y * .379, .023, .163, Color("300b7e"), -1, Z, .12, 26)
	b.tube(0x261455, -Y * .387, .277, .314, .095, Z, .126, 10, false, true, 0x9256ff, .122)
	b.box(0xffb532, Vector3(0, -.111, .326), Vector3(.317, .286, .041), Vector3(.19, 0, 0), .18, .019)
	b.box(0xfff0bf, Vector3(0, -.111, .349), Vector3(.287, .251, .023), Vector3(.19, 0, 0), .33, .01)
	k.ball(Vector3(0, -.131, .369), .069, PLUM, .161, 19)
	k.rod(Vector3(0, -.126, .367), Vector3(0, -.011, .388), .064, PLUM, .002, .25)
	k.rod(Vector3(-.252, .035, .228), Vector3(-.211, .172, .208), .019, Color("fcb5ff"), .034, .594)
	k.ball(Vector3(-.208, -.059, .208), .022, W, .73)
	k.ball(Vector3(.149, .569, 0), .067, Color("a733ec"), .216, 19)
	k.rod(Vector3(.105, .452, 0), Vector3(.149, .569, 0), .006, PLUM, .064, .061)
	k.ball(Vector3(.356, .43, .01), .048, PLUM, .204, 18)


# Sweep a rounded section between two intersecting circles so the crescent
# has a continuous, tapering silhouette even when Cosmo and the moon nod.
func _moon_point(u: float, v: float) -> Vector3:
	var a := 1.217 + u * (TAU - 2.434)
	var outer := Vector3(.536 * cos(a), .536 * sin(a), 0)
	var edge := Vector2(.536 * cos(1.217) - .353, .536 * sin(1.217))
	var c := edge.angle() + u * (TAU - 2. * edge.angle())
	var inner := Vector3(.353 + edge.length() * cos(c), edge.length() * sin(c), 0)
	return outer.lerp(inner, .5 + .5 * cos(v)) + FRONT * (.146 * sin(u * PI) * sin(v))


func _moon() -> void:
	tilt = Vector3(.079, .122, -.145)
	const STEPS := 44
	const SIDES := 14
	for i in STEPS + 1:
		var u := float(i) / STEPS
		for j in SIDES + 1:
			var v := TAU * float(j) / SIDES
			var p := _moon_point(u, v)
			var tangent := _moon_point(u + .001, v) - _moon_point(u - .001, v)
			var span := _moon_point(u, v + .01) - _moon_point(u, v - .01)
			var normal := span.cross(tangent).normalized()
			if i == 0 or i == STEPS:
				normal = X
			var pigment := Batch.tint(0xff891c, .23).lerp(Batch.tint(0xffec69, .33), .5 + .45 * sin(v))
			b.vertex(p, normal, pigment)
			if i and j:
				var previous := b.points.size() - 1
				b.quad(previous - SIDES - 2, previous - SIDES - 1, previous, previous - 1)
	# Closed eyelid, lashes and a warm cheek.
	b.ring(0x561738, Vector3(-.351, .121, .137), .063, .014, Vector3(0, 0, PI), .123, 16, 6, PI)
	for i in 2:
		var lash := Vector3(-.41 + i * .03, .077 - i * .015, .141)
		k.rod(lash, lash - Vector3(.021 - i * .01, .03, 0), .009, NIGHT, .005)
	k.orb(Vector3(-.367, -.016, .139), Vector3(.054, .031, .011), Color("ff6f56"), Z, .28, 18)
	b.ring(0x943236, Vector3(-.258, -.034, .136), .053, .011, Vector3(0, 0, PI * 1.087), .17, 16, 8, 1.966)
	_star(Vector3(.203, .079, .04), .173, 0xffbc22, -.12)
	_star(Vector3(.427, .316, .012), .109, 0xfff2a4, .31)
	_star(Vector3(.407, -.244, .017), .12, 0xffc634, -.19)
	_shine(Vector3(.041, -.242, .081), .069)
	_shine(Vector3(.049, .353, .054), .047, ICE)


func _sunshine() -> void:
	tilt = Vector3(.102, -.043, .056)
	# Turquoise rim glass, a cork stopper and a glowing horizon.
	k.pipe(Y * -.453, .108, .323, Color("159ede"), .366, Z, .23, 32)
	b.ring(0x10cdf9, Y * -.481, .323, .039, FACE, .19, 32, 8)
	b.tube(0xff611a, -Y * .113, .358, .356, .619, Z, .51, 32, true, true, 0xffe26b)
	b.tube(0xffde85, Y * .269, .359, .192, .147, Z, .427, 32, true, true, 0x93fafe)
	k.pipe(Y * .376, .092, .183, Color("35cfe8"), -1, Z, .23, 30)
	k.pipe(Y * .466, .156, .163, Color("c2682c"), .188, Z, .037, 20)
	k.pipe(Y * .542, .029, .185, Color("f49e4f"), .174, Z, .08, 22)
	k.ring(Y * .41, .189, .041, ICE, Z, .116)
	b.ring(0x73fcff, Y * -.397, .365, .027, FACE, .25, 32, 8)
	for x: float in [-1, 1]:
		k.rod(Vector3(x * .346, -.399, .028), Vector3(x * .345, .198, .028), .025, ICE, -1, .346)
		k.rod(Vector3(x * .345, .198, .028), Vector3(x * .181, .355, .028), .024, ICE, .014, .261)
	k.rod(Vector3(-.298, -.251, .204), Vector3(-.294, .134, .206), .018, W, -1, .861)
	k.rod(Vector3(-.294, .134, .206), Vector3(-.209, .271, .199), .017, W, .006, .872)
	var centre := Vector3(.014, -.094, .347)
	for i in 12:
		var axis := Y.rotated(FRONT, TAU * i / 12.)
		k.rod(centre + axis * .168, centre + axis * (.268 if i % 2 else .294), .032, LEMON, .006, .95, 10)
	b.orb(0xffb025, centre, Vector3(.184, .181, .076), Z, .51, 29, 18, 0, PI, 0, TAU, 0xfffd84)
	for side: float in [-1, 1]:
		k.orb(centre + Vector3(side * .075, .019, .071), Vector3(.019, .032, .011), NIGHT, Z, .24, 16)
		k.ball(centre + Vector3(side * .103, -.026, .061), .021, Color("ff8953"), .41)
	b.ring(0x9a3832, centre + Vector3(0, -.013, .079), .042, .009, Vector3(0, 0, PI), .2, 15, 7, PI)
	_shine(Vector3(.367, .207, .092), .086)
	_shine(Vector3(-.423, -.108, .06), .067, LEMON)


func _oval(centre: Vector3, w: float, h: float, depth: float, bevel: float, hue: int, top: int) -> void:
	var outline := PackedVector2Array()
	for i in 42:
		var a := float(i) * TAU / 42.
		outline.append(Vector2(cos(a) * w, sin(a) * h))
	b.plate(hue, outline, centre, depth, Z, bevel, .18, top)


func _mirror() -> void:
	tilt = Vector3(.151, .04, -.306)
	var centre := Y * .129
	# Lacquer, gold bevels and silvered glass.
	k.pipe(-Y * .386, .357, .068, PLUM, .046, Z, .093, 20)
	k.ball(-Y * .561, .071, GOLD, .14, 18)
	k.pipe(-Y * .447, .04, .08, GOLD, -1, Z, .15, 20)
	k.ring(-Y * .284, .057, .024, GOLD)
	_oval(centre, .327, .377, .128, .029, 0xae380e, 0xffce34)
	_oval(centre - FRONT * .054, .284, .329, .062, .025, 0x6615a1, 0xc45ad4)
	k.paw(centre - FRONT * .093, 1.34, LEMON, .493)
	_oval(centre + FRONT * .051, .306, .357, .087, .033, 0x8241ee, 0x8937dc)
	_oval(centre + FRONT * .089, .269, .318, .061, .023, 0xff8518, 0xffec5a)
	_oval(centre + FRONT * .108, .247, .294, .046, .026, 0x3e92ee, 0x89fcff)
	# Two raking bands of light on the mirror.
	for i in 2:
		var pos := centre + Vector3(-.055 + i * .061, .061 - i * .061, .131)
		k.orb(pos, Vector3(.028 - i * .014, .231 + i * .028, .007), W, Vector3(0, 0, -.513), .84, 20)
	for side: float in [-1, 1]:
		k.ring(centre + Vector3(side * .269, -.24, .043), .069, .021, GOLD, FACE, .09)
		k.ball(centre + Vector3(side * .25, -.237, .054), .05, Color("f04a92"), .124, 15)
		k.orb(
			centre + Vector3(side * .105, .352, .051),
			Vector3(.049, .081, .036),
			GOLD,
			Vector3(0, 0, -side * .571),
			.07,
			18
		)
		k.ball(centre + Vector3(side * .299, .07, .07), .037, LEMON, .21, 14)
	_star(centre + Vector3(0, .348, .084), .114, 0xffce24)
	k.ball(centre + Vector3(0, .346, .109), .044, PINK, .16, 18)
	_shine(centre + Vector3(.108, .105, .148), .083)
	_shine(centre + Vector3(.151, -.098, .145), .046, ICE)
	_shine(centre + Vector3(-.295, .24, .051), .061, LEMON)


func _moth() -> void:
	tilt = Vector3(.089, .043, .073)
	# Moon moth. Leaf-shaped wings carry a little night sky on both sides.
	for side: float in [-1, 1]:
		var fore := Vector3(.352 * side, .152, -.041)
		var rear := Vector3(.291 * side, -.218, -.053)
		var up := Vector3(.079, 0, .734 * side)
		var down := Vector3(.079, 0, -.923 * side)
		for height: float in [-1, 1]:
			b.orb(
				0x397bf1,
				rear + FRONT * .031 * height,
				Vector3(.255, .163, .047),
				down,
				.207,
				23,
				11,
				0,
				PI,
				0,
				TAU,
				0x5afdf9
			)
			b.orb(
				0x389cfa,
				fore + FRONT * .026 * height,
				Vector3(.339, .165, .068),
				up,
				.276,
				27,
				15,
				0,
				PI,
				0,
				TAU,
				0xb7fdf9
			)
		var tip := Vector3(.429 * side, -.484, -.004)
		k.rod(rear, tip, .06, TEAL, .017, .26, 15)
		k.ball(tip, .034, ICE, .6)
		k.orb(rear + FRONT * .067, Vector3(.181, .106, .034), Color("9251eb"), down, .26, 20)
		k.orb(fore + FRONT * .081, Vector3(.251, .134, .038), Color("6264ec"), up, .31, 22)
		var star := fore + Vector3(.079 * side, .096, .123)
		k.ball(star, .063, Color("252178"), .26, 16)
		_star(star + FRONT * .044, .078, 0xffee62, .12 * side, .71)
		k.orb(rear + Vector3(.023 * side, -.041, .103), Vector3(.073, .036, .023), MINT, down, .54, 17)
		for i in 3:
			k.ball(fore + Vector3((-.083 + .05 * i) * side, -.111 - .013 * i, .109), .022, ICE, .61, 12)
	# Fuzzy tummy, ruff, large smiling eyes and luminous antennae.
	var tummy := Vector3(0, -.195, .021)
	var radii := Vector3(.119, .218, .133)
	b.orb(0x8037b8, tummy, radii, Z, .116, 23, 14)
	for i in 2:
		var lat := PI * .5 + .111 + .416 * i
		b.orb(0x99f4ff, tummy, radii * 1.054, Z, .44, 23, 3, lat, lat + .184)
	k.ball(Vector3(0, -.405, .033), .044, LEMON, .76, 18)
	for i in 6:
		k.ball(Vector3((i - 2.5) * .064, -.09 + .018 * cos(1.2 * i), .124), .071, W, .31, 18)
	k.orb(Vector3(0, .082, .141), Vector3(.239, .201, .18), Color("efe3ff"), Z, .11, 24)
	for side: float in [-1, 1]:
		var side_pos := Vector3(.119 * side, .089, .29)
		_eye(side_pos, .073)
		k.orb(side_pos - Vector3(-.036 * side, .078, .016), Vector3(.043, .024, .021), PINK, Z, .43, 17)
		k.rod(Vector3(0, .007, .32), Vector3(.035 * side, .029, .327), .009, NIGHT)
		var tip := Vector3(.213 * side, .411, .13)
		k.rod(Vector3(.073 * side, .212, .126), tip, .019, PLUM, .011, .1, 15)
		k.ball(tip, .054, GOLD, .27, 18)
		_shine(tip + FRONT * .051, .054, LEMON)
	k.ball(Vector3(0, .278, .177), .064, W, .12, 18)
