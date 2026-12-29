extends Node3D
## Tiny, winged island friends. Shape, silhouette, colours and accessory
## identify each one without having to read the location name.
const Kit = preload("res://world/kit.gd")
const IDS = [
	"sprig",
	"pepper",
	"flurry",
	"widget",
	"crumb",
	"whistle",
	"echo",
	"amethyst",
	"pipette",
	"splash",
	"cog",
	"skipper",
	"quill",
	"blot",
	"cosmo",
	"ember",
	"glint",
	"luna",
]
const COLOURS = [
	["29c476", "adf33a"],
	["f14c31", "ffe048"],
	["fafcff", "6fd8ff"],
	["4699ff", "ffb72a"],
	["f19341", "713758"],
	["f7335e", "4c7aed"],
	["9855c9", "ff90ce"],
	["5820bc", "f05cfc"],
	["69d7f0", "d9ffff"],
	["4bd6d8", "257dd4"],
	["feac26", "bd5522"],
	["255eb4", "ffffff"],
	["ffe3a2", "eb443a"],
	["672ad2", "ff438a"],
	["294abc", "ffdd71"],
	["ff7f22", "ffdd29"],
	["ad72f7", "66ffff"],
	["c5f9ff", "609dff"],
]
const Z = Vector3.ZERO
const Y = Vector3.UP
const X = Vector3.RIGHT
const D = Kit.DARK
const I = Kit.INK
const W = Kit.SNOW
const H = Kit.HONEY
const C = Kit.ICE
const R = Color("ef4071")
const HALF = PI * .5
const FACE = Vector3(HALF, 0., 0.)

var species: String
var body: Node3D
var wings: Array[Node3D] = []
var fixed := false
var time := 0.
var index := 0
var k: Kit
var main: Color
var trim: Color


func configure(id: String, still := false) -> void:
	index = maxi(0, IDS.find(id))
	species = IDS[index]
	fixed = still


func _ready() -> void:
	k = Kit.new()
	main = Color(COLOURS[index][0])
	trim = Color(COLOURS[index][1])
	body = k.node(self)
	_shape()
	_costume()
	k.flush(body)
	for x: float in [-1., 1.]:
		_wing(x)
	set_process(not fixed)


func _shape() -> void:
	k.orb(Z, Vector3(.456, .424, .432), main, Z, .07, 17)
	k.orb(Vector3(0, -.109, .166), Vector3(.384, .311, .306), W, Z, .17, 14)
	for x: float in [-1., 1.]:
		k.orb(Vector3(.164 * x, .011, .448), Vector3(.061, .098, .035), I)
		k.ball(Vector3(.164 * x - .012, .048, .476), .022, W, 1., 7)
		k.orb(Vector3(.256 * x, -.066, .389), Vector3(.052, .031, .023), R, Z, .22, 9)
		k.rod(Vector3(0, -.091, .472), Vector3(x * .069, -.066, .467), .013, D)
		k.orb(Vector3(x * .181, -.351, .151), Vector3(.114, .1, .152), trim, Vector3(0, -x * .267, 0))
	k.orb(Vector3(0, -.168, -.42), Vector3(.161, .131, .186), trim)
	k.ball(Vector3(0, -.285, .4), .072, H, .534)
	k.ring(Vector3(0, -.285, .447), .051, .012, W, FACE, .94, 14)


func _costume() -> void:
	match species:
		"sprig":
			for x: float in [-1., 1.]:
				k.orb(
					Vector3(x * .114, .523, 0), Vector3(.112, .213, .047), trim, Vector3(.061, 0, -x * .853)
				)
				k.rod(Y * .396, Vector3(x * .234, .601, .06), .016, main)
		"pepper":
			k.rod(Y * .292, Vector3(.02, .624, 0), .283, main, .114)
			k.rod(Vector3(0, .576, 0), Vector3(.219, .716, 0), .081, Color("45db62"), .044)
			k.ball(Y * .606, .106, Color("45db62"))
		"flurry", "echo", "pipette":
			for x: float in [-1., 1.]:
				var q := Vector3(x * .457, .572, 0)
				k.rod(Vector3(x * .221, .239, -.031), q, .167, main, .012)
				k.rod(Vector3(x * .262, .294, .048), q - Y * .06, .097, trim, .005)
				if species == "flurry":
					k.ball(q, .069, trim)
					k.ring(Vector3(x * .328, .341, 0), .132, .016, H)
				elif species == "pipette":
					k.rod(Vector3(.144 * x, .282, 0), Vector3(.122 * x, .574, -.168), .113, H, .003)
		"widget":
			k.pipe(Y * .444, .197, .061, D)
			k.ball(Y * .548, .079, trim)
			for x: float in [-1., 1.]:
				k.orb(
					Vector3(.232 * x, .543, .089 * x),
					Vector3(.199, .027, .077),
					trim,
					Vector3(.311, -.381, 0)
				)
				k.orb(Vector3(.396 * x, .095, 0), Vector3(.082, .154, .174), D)
				k.ball(Vector3(.451 * x, .119, 0), .072, C, .876)
		"crumb":
			k.orb(Y * .318, Vector3(.399, .172, .403), trim, Z, .01, 12)
			for i in 7:
				var a := TAU * i / 7.
				k.ball(Vector3(sin(a) * .281, .423, cos(a) * .281), .042, Kit.WHITE, 0., 7)
			k.ball(Y * .511, .108, R)
		"whistle", "skipper":
			k.pipe(Y * .375, .196, .269, trim, .397)
			k.pipe(Y * .318, .068, .361, D)
			k.orb(Vector3(0, .273, .309), Vector3(.277, .038, .227), D)
			k.ball(Vector3(0, .399, .348), .072, H)
			if species == "whistle":
				k.pipe(Y * .588, .33, .111, D, .163)
				k.ring(Y * .74, .167, .022, H)
		"amethyst", "glint":
			for j in 3:
				var axis := Vector3((j - 1) * .201, .321 + .123 * (j % 2), 0)
				var base := Vector3((j - 1) * .105, .298, 0)
				k.rod(base, base + axis * .62, .05, trim, .111, .193, 5)
				k.rod(base + axis * .62, base + axis, .112, W, .004, .364, 5)
			if species == "glint":
				k.ring(Y * .732, .279, .023, H, Vector3(.281, 0, -.181))
		"splash":
			k.rod(Y * .263, Vector3(0, .611, -.124), .205, trim, .066)
			k.rod(Y * .405, Vector3(0, .677, -.244), .147, trim, .002)
			for i in 3:
				k.ball(Vector3(.173 * i - .168, .213, .331), .031, C, .81)
		"cog":
			for x: float in [-1., 1.]:
				var center := Vector3(x * .314, .271, .071)
				k.ring(center, .16, .032, trim, FACE, 0., 18)
				for i in 6:
					var angle := i * TAU / 6.
					k.block(
						center + Vector3(cos(angle), sin(angle), 0) * .188,
						Vector3(.072, .062, .073),
						H,
						Vector3(0, 0, angle)
					)
		"quill":
			k.pipe(Y * .366, .131, .279, trim, .368)
			k.orb(Vector3(.169, .488, .106), Vector3(.133, .306, .054), W, Vector3(.176, 0, -.739))
			k.rod(Vector3(0, .334, .167), Vector3(.305, .665, .162), .018, H)
		"blot":
			k.rod(Y * .267, Vector3(.141, .717, -.021), .281, main, .048)
			k.ball(Vector3(.166, .82, 0), .044, trim)
			k.orb(Vector3(-.103, .352, .245), Vector3(.063, .107, .041), trim, Vector3(.082, 0, -.211))
		"cosmo":
			k.ring(Y * .339, .538, .028, H, Vector3(.211, 0, -.253))
			k.ball(Vector3(.463, .183, -.098), .121, trim)
			k.ball(Vector3(-.321, .537, .228), .068, W)
		"ember":
			for i in 3:
				var base := Vector3((i - 1) * .142, .263, 0)
				k.rod(
					base, base + Vector3(-.093, .353 + .182 * (i % 2), 0), .146, main if i % 2 else trim, .011
				)
		"luna":
			for x: float in [-1., 1.]:
				k.rod(Y * .254, Vector3(x * .22, .554, -.048), .027, D, .016)
				k.ball(Vector3(x * .22, .554, -.048), .087, H, .733)
				k.ball(Vector3(x * .204, .232, .321), .041, trim, .45)


func _wing(x: float) -> void:
	var wing := k.node(body, Vector3(x * .353, .038, -.113))
	if species == "luna":
		for j in 2:
			var at := Vector3(.247 * x, .236 - j * .277, 0)
			var spin := Vector3(0, 0, -x * (.618 + j * 1.028))
			k.orb(at, Vector3(.18, .373, .042), trim, spin, .34, 9)
			k.orb(at + Vector3(0, 0, .033), Vector3(.113, .292, .029), W, spin, .56, 9)
	elif species in ["echo", "pipette"]:
		for j in 3:
			k.orb(
				Vector3((.176 - .041 * j) * x, .104 - j * .105, 0),
				Vector3(.288 - .034 * j, .099, .063),
				trim,
				Vector3(0, 0, (.418 - .157 * j) * x),
				.18,
				8
			)
	else:
		for j in 2:
			k.orb(
				Vector3(x * (.133 + j * .071), .071 - j * .114, 0),
				Vector3(.127, .312, .061),
				W if j == 0 else C,
				Vector3(0, 0, (-.84 - j * .38) * x),
				.2,
				9
			)
	k.flush(wing)
	wings.append(wing)


func _process(dt: float) -> void:
	time += dt
	body.position.y = .071 * sin(time * 3.64 + index)
	body.rotation.z = .084 * cos(time * 2.761 + index)
	for i in wings.size():
		var phase := sin(time * 13.4)
		wings[i].rotation.y = (i * 2. - 1.) * (.15 + .67 * phase)
		wings[i].rotation.z = (i * 2. - 1.) * .39 * cos(time * 13.4)
