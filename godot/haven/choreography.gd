extends Node3D
## Pip's feet stay on the walkable surface. The suit and robot perform
## independently, so a walk or jump can interrupt any move immediately.
const Plot = preload("res://haven/settlement.gd")
const Kit = preload("res://world/kit.gd")
const Pip = preload("res://world/pip.gd")
const UI = preload("res://ui/kit.gd")
const Build = preload("res://haven/craft.gd")
const LENGTH := 4.8
const Y := Vector3.UP
const Z := Vector3.ZERO
const CUES := [
	"Rocket hops! Jump with Pip!",
	"Robot steps! Bit leads this one.",
	"Star spin! Round and round we go!",
	"Moon shuffle! Slide from side to side."
]
const COUNTS := [
	["1 row of 4 lights", "2 rows of 4 make 8 lights", "3 rows of 4 make 12 lights"],
	["5 blue tiles light up", "5 blue and 4 pink make 9 tiles"]
]

enum Move { ROCKET, ROBOT, SPIN, SHUFFLE }

var style := -1
var island := ""
var lights: Array[Node3D] = []
var floor_id := -1
var lit := 0
var moves: Array[int] = []
var slot := -1
var replaying := false
var halo: Node3D
var rows: Node3D
var quiet := false
var phase := 0.
var previous := ""


func setup(k: Kit, still: bool) -> void:
	quiet = still
	rows = k.node(self)
	halo = k.node(self)
	halo.hide()
	for i in 12:
		var place := Vector3(1.37, .1, 0).rotated(Y, i * TAU / 12.)
		var paint: Color = [Kit.HONEY, Build.ROSE, Kit.ICE][i % 3]
		k.ball(place, .107, paint, .9, 8)
		k.ball(place * .92 + Y * .05, .051, Kit.WHITE, .94, 8)
	k.ring(Y * .063, 1.24, .034, Kit.WHITE, Z, .94)
	k.flush(halo)


func stage(plot: Plot, k: Kit, on_foot: bool) -> void:
	halo.hide()
	UI.clear(rows)
	lights.clear()
	floor_id = -1
	lit = 0
	slot = -1
	replaying = false
	if not on_foot:
		return
	island = plot.current
	if island != previous:
		style = -1
		moves.clear()
	previous = island
	if not island in ["party", "dance"] or not plot.plan().missing(plot.cells).is_empty():
		return
	floor_id = 0 if island == "party" else 1
	# Keep the groups in the model. A row is four lights, the checkerboard
	# has a group of five blue tiles and another of four pink tiles.
	for n in COUNTS[floor_id].size():
		var bank := k.node(rows)
		lights.append(bank)
		bank.hide()
		for place: Vector3i in plot.plan().targets:
			var group: int = place.z + 1 if floor_id == 0 else plot.cells[place][1] - 2
			if group != n:
				continue
			var ink: Color = [Kit.LEMON, Kit.ICE, Build.ROSE][n + floor_id]
			var center := Plot.point(place) + Y * (.15 * Plot.SIDE + .072)
			_lamp(k, center, ink)
		k.flush(bank)


func _lamp(k: Kit, p: Vector3, ink: Color) -> void:
	# A dark bezel keeps the light distinct on any tile paint.
	k.pipe(p, .066, .69, Kit.DARK, .65, Z, .32, 18)
	k.ring(p + Y * .04, .577, .066, ink, Z, .92, 18)
	k.pipe(p + Y * .06, .074, .254, Kit.WHITE, .26, Z, .95, 10)
	for i in 5:
		var dir := Vector3.FORWARD.rotated(Y, TAU * i / 5.)
		k.rod(p + Y * .071 + dir * .13, p + Y * .071 + dir * .476, .156, Kit.WHITE, .009, .98, 6)


func start(choice := -1, replay := false) -> String:
	replaying = replay and not moves.is_empty()
	if replaying:
		slot = 0
		style = moves.front()
		return "Pip and Bit perform your dance!"
	if choice >= 0 and choice < CUES.size():
		style = choice
	elif style < 0:
		style = Move.ROCKET if island == "party" else Move.SPIN if island == "dance" else Move.SHUFFLE
	else:
		style = (style + 1) % CUES.size()
	moves.append(style)
	if moves.size() > 4:
		moves.pop_front()
	slot = moves.size() - 1
	phase = 0.
	return CUES[style]


func message() -> String:
	if floor_id >= 0 and lit > 0:
		return COUNTS[floor_id][lit - 1]
	return "Tap Dance again for a new move!"


func pose(pilot: Pip, remaining: float, yaw: float) -> void:
	halo.visible = remaining > 0.
	pilot.torso.position.x = 0.
	pilot.torso.rotation.y = 0.
	if remaining <= 0.:
		slot = -1
		replaying = false
		return
	var elapsed := LENGTH - remaining
	var cycle := 1.2
	if replaying:
		var span := LENGTH / moves.size()
		slot = mini(moves.size() - 1, floori(elapsed / span))
		style = moves[slot]
		cycle = span / maxf(1., roundf(span / cycle))
	phase = .89 if quiet else elapsed * TAU / cycle
	var left := sin(phase)
	var hop := absf(left)
	var accent := 1. if quiet else clampf(minf(remaining, elapsed) * 7., 0., 1.)
	halo.position = pilot.position
	halo.rotation.y = phase * .41
	halo.scale = Vector3.ONE * (.94 + .124 * hop)
	lit = lights.size() if quiet else mini(lights.size(), 1 + floori(elapsed / 1.2))
	for index in lights.size():
		lights[index].visible = index < lit
	if pilot.glide > .16:
		return
	pilot.rotation.y = yaw
	var torso := pilot.torso
	var eyes := pilot.head
	var arms := pilot.arms
	var legs := pilot.legs
	match style:
		Move.ROCKET:
			torso.position.y = .503 + hop * .84 * accent
			torso.rotation.z = .205 * left
			eyes.rotation.x = -.37 * hop
			for i in 2:
				var s := i * 2. - 1.
				arms[i].rotation.z = s * (.6 + hop * 1.84)
				legs[i].rotation.x = s * .75 * left
		Move.ROBOT:
			var step := clampf(left * 3.62, -1., 1.)
			torso.position.x = .27 * step * accent
			torso.rotation.z = .207 * step
			eyes.rotation.y = -.37 * step
			for i in 2:
				var s := i * 2. - 1.
				arms[i].rotation.z = s * .455
				arms[i].rotation.x = -1.02 - .76 * step * s
				legs[i].rotation.x = -.91 * maxf(0., step * s)
		Move.SPIN:
			torso.position.y = .59 + .24 * hop
			torso.rotation.y = .42 if quiet else phase
			torso.rotation.z = .23 * cos(phase)
			for i in 2:
				arms[i].rotation.z = (i * 2. - 1.) * 1.48
			legs[1].rotation.x = 1.12
		Move.SHUFFLE:
			torso.position.x = .68 * left * accent
			torso.rotation.y = -.85 * cos(phase)
			torso.rotation.z = -.133 * cos(phase)
			eyes.rotation.y = .31 * cos(phase)
			for i in 2:
				var s := i * 2. - 1.
				arms[i].rotation.x = -.76 * s * cos(phase * 2.)
				arms[i].rotation.z = s * .4
				legs[i].rotation.x = .776 * s * sin(phase * 2.)
				pilot.boots[i].rotation.x = .65 * maxf(0., cos(phase * 2.) * s)


func duet(bit: Node3D, yaw: float) -> Vector3:
	var side := sin(phase)
	var offset := Vector3(1.476, 1.68, -.045)
	var turn := Vector3(0, -.33, -.19)
	match style:
		Move.ROCKET:
			offset.y += absf(side) * 1.04
			turn.z = -.6 * side
		Move.ROBOT:
			var step := clampf(side * 3.62, -1., 1.)
			offset.x += step * .39
			turn.y += step * .604
		Move.SPIN:
			offset = offset.rotated(Y, phase)
			turn.y += phase
		Move.SHUFFLE:
			offset.x += side * .76
			turn.z += cos(phase) * .32
	turn.y += yaw
	bit.global_rotation = turn
	return offset.rotated(Y, yaw)
