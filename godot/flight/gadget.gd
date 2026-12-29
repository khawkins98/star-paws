extends Node3D
## Use the hardware from the launch pad for every ship, including custom builds.
const Batch := preload("res://flight/batch.gd")
const Ship := preload("res://flight/ship.gd")
const MAGNET := 0
const TURBO := 1
const BOTS := 2
const NAMES := ["Magnet", "Rainbow rush", "Wing bots"]
const LABELS := ["Magnet", "Rush", "Wing bots"]
const HELP := [
	"Pull in every spark you pass.", "Blast ahead on a rainbow.", "Each spark you catch is worth two."
]
const SYMBOLS := ["Magnet", "Zap", "Bot"]
const FX := ["magnet", "turbo", "squad"]
const GOLD := 0xffb52c
const RED := 0xee374e
const INK := 0x0b1957
const BLUE := 0x1593d9
const WHITE := 0xf3feff
const ICE := 0x62ffff
const O := Vector3.ZERO
const Y := Vector3.UP
const AXIS := Vector3(PI * .5, 0, 0)
const PALETTE := [0xff3d72, 0xff9833, 0xffef34, 0x52ffbf, 0x35ccff, 0xa464ff]
var models: Array[MeshInstance3D] = []
var type := 0
var quiet := false


func choose(id: int, less: bool) -> void:
	type = id
	quiet = less
	for m in models:
		m.hide()
		m.queue_free()
	models.clear()
	if id == MAGNET:
		return
	var paint := Batch.material(0xfaf2ea, .0, .0, true)
	for side: int in [-1, 1]:
		var kit := _bot(side) if id == BOTS else _jet(side)
		models.append(Batch.put(self, kit.mesh(paint), O, .77 if id == BOTS else .62))


func _bot(side: int) -> Batch:
	var b := Batch.new(1)
	var tone := RED if side > 0 else BLUE
	b.orb(WHITE, O, Vector3(.436, .328, .318), O, .07, 20, 12)
	b.orb(INK, Vector3(0, .01, .133), Vector3(.395, .275, .246), O, .0, 18, 12)
	b.tube(INK, Vector3(0, -.268, 0), .142, .232, .159)
	b.tube(ICE, Vector3(0, -.358, 0), .132, .132, .052, O, 1.)
	for s: int in [-1, 1]:
		b.orb(tone, Vector3(s * .414, -.004, 0), Vector3(.083, .166, .163), O, .11)
		b.orb(ICE, Vector3(s * .126, .032, .361), Vector3(.036, .073, .02), O, .94)
		b.bar(ICE, Vector3(0, -.101, .36), Vector3(.057 * s, -.072, .36), .015, .98)
		b.bar(GOLD, Vector3(.201 * s, .231, 0), Vector3(.245 * s, .394, -.053), .019, .15)
		b.orb(tone, Vector3(.245 * s, .394, -.053), Vector3.ONE * .065, O, .36)
	return b


func _jet(side: int) -> Batch:
	var b := Batch.new(1)
	b.tube(INK, O, .205, .251, .65, AXIS, .05, 12)
	b.tube(WHITE, Vector3(0, 0, -.273), .032, .211, .377, AXIS, .07, 14)
	b.tube(INK, Vector3(0, 0, .322), .236, .214, .121, AXIS)
	b.ring(GOLD, Vector3(0, 0, .367), .234, .024, O, .36)
	b.orb(ICE, Vector3(0, 0, .378), Vector3(.183, .183, .048), O, .86)
	for i in 6:
		b.ring(PALETTE[i], Vector3(0, 0, (i - 2) * .069), .221 + i * .006, .029, O, .56)
	return b


func advance(ship: Ship, time: float, intensity: float, fitting := false) -> void:
	for i in models.size():
		var side := i * 2 - 1
		var m := models[i]
		var pulse := 0. if quiet else sin(time * 4.1 + PI * i)
		if type == BOTS:
			var width := 2.087 if fitting else lerpf(1.923, 2.964, intensity)
			var p := Vector3(side * width, .493 + pulse * .163, .411 - intensity * .864)
			# Keep pilots level when the player barrel-rolls.
			m.position = ship.position + p.rotated(Y, ship.rotation.y)
			m.rotation = Vector3(
				-.12, -side * .214 if fitting else ship.rotation.y - side * .214, pulse * .147
			)
			m.scale = Vector3.ONE * (.987 if fitting else .787 + intensity * .15)
		else:
			var pos := Vector3(side * 1.78, -.108, .447)
			m.transform = ship.transform * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * .85), pos)
