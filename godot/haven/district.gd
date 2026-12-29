extends Node3D

## The brickwork is drawn in batches. Moving parts have separate pivots.
## The same world coordinates feed picking, guide marks and walking.
const Plot = preload("res://haven/settlement.gd")
const Build = preload("res://haven/craft.gd")
const Catalogue = preload("res://haven/catalogue.gd")
const Kit = preload("res://world/kit.gd")
const UI = preload("res://ui/kit.gd")
const U := Plot.SIDE
const Z := Vector3.ZERO
const Y := Vector3.UP
const X := Vector3.RIGHT
const F := Vector3.BACK
const OFF := Vector3i(100, 0, 100)
const HEIGHTS := {
	"brick": 1.,
	"timber": 1.,
	"path": .15,
	"window": 1.,
	"roof": .913,
	"deck": 1.,
	"pine": 1.4,
	"apple": 1.163,
	"flowers": .685,
	"pond": .181,
	"lamp": 1.34,
	"fountain": .637,
	"tent": .91,
	"cottage": 1.16,
	"tower": 1.438,
	"gate": 1.2,
	"fire": .265,
	"windmill": 1.321,
	"spring": .29,
	"pinwheel": 1.358,
	"stage": .215,
	"rocket": 1.232,
	"scope": 1.143,
	"carousel": 1.06,
}

var craft := Build.new()
var k: Kit = craft.k
var plot: Plot
var solids: Node3D
var moving: Node3D
var marks: Node3D
var signs: Node3D
var faces: Catalogue
var residents: Array[String] = []
var plaques: Dictionary = {}
var cursor: Node3D
var preview: Node3D
var level_grid: Node3D
var ghosts: Node3D
var animated: Array[Dictionary] = []
var focus := OFF
var old_preview := []
var old_delete := false
var still := false
var level := -1
var walking := false
var revealed := false
var highest := 0
var toy := OFF
var toy_age := 0.
var dropping: Node3D
var drop_age := 0.
var drop_origin := Z


func setup(board: Plot, reduced: bool) -> void:
	plot = board
	still = reduced
	solids = k.node(self)
	moving = k.node(self)
	marks = k.node(self)
	ghosts = k.node(self)
	level_grid = k.node(self)
	cursor = k.node(self)
	preview = k.node(self)
	signs = k.node(self)
	_grid()
	render()


static func elevation(kind: String) -> float:
	return HEIGHTS.get(kind, 1.) * U


func render(stamp := OFF) -> void:
	UI.clear(solids)
	UI.clear(moving)
	dropping = null
	animated.clear()
	highest = 0
	for at: Vector3i in plot.cells:
		if level >= 0 and at.y > level and not walking:
			continue
		highest = maxi(at.y, highest)
		var piece: Array = plot.cells[at]
		if at.y == 0 and piece[0] in Plot.STACK:
			k.shadow(Plot.point(at) + Vector3(.158, .033, -.126), U * .868, U * .817, .57)
		if at == stamp and not still:
			# Only the newest piece needs its own pivot. The next edit
			# automatically puts it back into the shared mesh batches.
			var pending := k.groups
			k.groups = {}
			drop_origin = Plot.point(at)
			dropping = k.node(solids, drop_origin + Y * .69)
			drop_age = 0.
			_add_piece(at, piece, dropping, Z)
			craft.flush(dropping)
			k.groups = pending
		else:
			_add_piece(at, piece, moving, Plot.point(at))
	craft.flush(solids)
	addresses()
	level_grid.position.y = level * U + .011
	level_grid.visible = level > 0 and not walking
	k.opaque.set_shader_parameter("cutaway", walking)
	instructions()
	point_to(OFF, [], false)


func _add_piece(at: Vector3i, piece: Array, host: Node3D, origin: Vector3) -> void:
	var live: bool = piece[0] in Build.MOTION and animated.size() < 36
	var where := craft.transform(origin, piece[2])
	craft.add(piece, where, not live)
	if live:
		var pending := k.groups
		k.groups = {}
		var base := k.node(host)
		base.transform = where
		var pivot := craft.pivot(piece[0])
		var rotor := k.node(base, pivot)
		craft.add_motion(piece, Transform3D(Basis.IDENTITY, -pivot))
		craft.flush(rotor)
		animated.append(
			{"node": rotor, "at": pivot, "kind": piece[0], "cell": at, "phase": at.x * .25 + at.z}
		)
		k.groups = pending


func _land(dt: float) -> void:
	drop_age += dt
	var fall := minf(1., drop_age / .141)
	dropping.position = drop_origin + Y * .69 * (1. - fall * fall)
	var squash := clampf((drop_age - .126) / .163, 0., 1.)
	var depth := sin(squash * PI) * (1. - squash) * .17
	dropping.scale = Vector3(1. + depth * .19, 1. - depth, 1. + depth * .19)
	if squash >= 1.:
		dropping = null


func addresses() -> void:
	UI.clear(signs)
	plaques.clear()
	if not faces or plot.homes.is_empty():
		return
	faces.people(residents)
	for id: String in plot.homes:
		if not id in residents or not plot.housed(id):
			continue
		var at: Vector3i = plot.homes[id]
		if not walking and level >= 0 and at.y > level:
			continue
		var piece: Array = plot.cells[at]
		var mount := Plot.point(at) + Y * elevation(piece[0]) * .566
		mount += Vector3(-.879, 0, .833).rotated(Y, piece[2] * PI * .5)
		var head := mount + Y * 1.415
		k.rod(mount, head, .059, Build.WOOD)
		var plaque := k.node(signs, head)
		plaques[at] = plaque
		var face := Sprite3D.new()
		plaque.add_child(face)
		face.texture = faces.portraits[id]
		face.pixel_size = 1.311 / face.texture.get_width()
		face.position = F * .103
	k.flush(signs)
	for plaque: Node3D in plaques.values():
		k.pipe(Z, .113, .645, Kit.DARK, -1., Build.FACE, .52, 16)
		k.ring(F * .046, .622, .058, Kit.HONEY, Build.FACE, .942, 20)
		k.flush(plaque)


func orient(lens: Camera3D) -> void:
	for plaque: Node3D in plaques.values():
		plaque.rotation = lens.rotation


func sign_at(screen: Vector2, lens: Camera3D) -> Vector3i:
	for at: Vector3i in plaques:
		var plaque: Node3D = plaques[at]
		if lens.is_position_behind(plaque.position):
			continue
		if lens.unproject_position(plaque.position).distance_to(screen) < 39.:
			return at
	return OFF


func _grid() -> void:
	for i in 12:
		var j: float = (i - 5.5) * U
		k.block(X * j, Vector3(.048, .03, U * 11.), Kit.ICE, Z, .64)
		k.block(F * j, Vector3(U * 11., .03, .048), Kit.ICE, Z, .64)
	k.flush(level_grid)


func _outline(origin: Vector3, width: float, tone: Color, weight: float) -> void:
	for x: float in [-1., 1.]:
		k.block(origin + X * width * .5 * x, Vector3(weight, .045, width + weight), tone, Z, .99)
		k.block(origin + F * width * .5 * x, Vector3(width + weight, .045, weight), tone, Z, .99)


func instructions() -> void:
	UI.clear(marks)
	UI.clear(ghosts)
	var plan := plot.plan()
	if not plan or walking:
		return
	var missing := plan.missing(plot.cells)
	var known := {}
	for at in missing:
		if at.y > level and level >= 0:
			continue
		var address := Vector2i(at.x, at.z)
		if known.has(address):
			continue
		known[address] = true
		var piece := plan.piece(at)
		var tint := Build.R if piece.is_empty() else craft.paint(piece[1])
		if not piece.is_empty() and plan.targets[at][1] < 0:
			tint = Kit.ICE
		var pos := Plot.point(at) + Y * .065
		if plot.cells.has(at):
			pos += Y * elevation(plot.cells[at][0])
		_outline(pos, U * .91, Kit.DARK, .17)
		_outline(pos + Y * .036, U * .91, tint, .111)
		if at.y > 0:
			for x: float in [-1., 1.]:
				var q := pos + X * x * U * .447
				k.rod(q, q + Y * .58, .039, tint, .019, .88)
		if revealed and missing[0] == at:
			k.ring(pos + Y * .056, .713, .067, Kit.LEMON, Z, .91, 18)
			k.ball(pos + Y * .13, .141, Kit.HONEY, .91, 8)
	craft.flush(marks)
	if revealed and not missing.is_empty():
		var at := missing[0]
		var piece := plan.piece(at)
		if not piece.is_empty():
			craft.add(piece, craft.transform(Plot.point(at), 0))
			craft.flush(ghosts, true)


func point_to(at: Vector3i, piece: Array, erase: bool) -> void:
	focus = at
	cursor.visible = Plot.valid(at) and not walking
	preview.visible = cursor.visible and not erase
	if not cursor.visible:
		return
	cursor.position = Plot.point(at) + Y * .059
	var existing: Array = plot.cells.get(at, [])
	if not existing.is_empty():
		cursor.position.y += elevation(existing[0])
	preview.position = Plot.point(at) + Y * .054
	if old_preview == piece and erase == old_delete and cursor.get_child_count() > 0:
		return
	UI.clear(cursor)
	UI.clear(preview)
	old_preview = piece.duplicate()
	old_delete = erase
	_outline(Z, U * .96, Kit.DARK, .211)
	_outline(Y * .05, U * .958, Build.R if erase else Kit.LEMON, .147)
	for i in 4:
		var p := craft.dir(PI * .25 + i * PI * .5) * U * .678
		k.ball(p + Y * .11, .125, Color.WHITE, .91, 8)
	if erase:
		for x: float in [-1., 1.]:
			k.block(Y * .09, Vector3(U * .813, .073, .156), Build.R, Y * x * .76, .97)
	craft.flush(cursor)
	if not erase and not piece.is_empty():
		craft.add(piece, craft.transform(Z, piece[2]))
		craft.flush(preview, true)


func ground(screen: Vector2, lens: Camera3D, height: float = 0.) -> Vector3:
	var ray := lens.project_ray_normal(screen)
	var start := lens.project_ray_origin(screen)
	return start + ray * ((height - start.y) / minf(-.01, ray.y))


func first_hit(screen: Vector2, lens: Camera3D) -> Vector3i:
	var ray := lens.project_ray_normal(screen)
	var start := lens.project_ray_origin(screen)
	var closest := INF
	var found := OFF
	for cell: Vector3i in plot.cells:
		if not walking and level >= 0 and cell.y > level:
			continue
		var piece: Array = plot.cells[cell]
		var h := elevation(piece[0])
		var w := U * (.36 if piece[0] in ["lamp", "pinwheel", "flowers", "pine", "apple"] else .493)
		var hit: Variant = (
			AABB(Plot.point(cell) - Vector3(w, 0, w), Vector3(w * 2., h, w * 2.)).intersects_ray(start, ray)
		)
		if hit == null:
			continue
		var dist := start.distance_squared_to(hit)
		if dist < closest:
			found = cell
			closest = dist
	return found


func pick(screen: Vector2, lens: Camera3D, erase: bool, kind: String) -> Vector3i:
	var projected := Plot.column(ground(screen, lens, maxi(0, level) * U))
	if level >= 0:
		projected.y = level
		return projected if Plot.valid(projected) else OFF
	var plan := plot.plan()
	if plan and not erase:
		# A raised blueprint can project on top of a different grass square.
		# Treat its actual visible centre as belonging to the raised cell.
		var best := INF
		var marked := OFF
		var visible_marks := {}
		for at in plan.missing(plot.cells):
			var pos_key := Vector2i(at.x, at.z)
			if visible_marks.has(pos_key):
				continue
			visible_marks[pos_key] = true
			var ray_pos := ground(screen, lens, at.y * U + .091)
			var pos := Plot.point(at)
			var score := maxf(absf(ray_pos.x - pos.x), absf(ray_pos.z - pos.z))
			if score < U * .448 and score < best:
				best = score
				marked = at
		if marked != OFF:
			return marked
	var hit := first_hit(screen, lens)
	if hit != OFF:
		if erase:
			return hit
		projected = hit
	if not Plot.valid(projected):
		return OFF
	return plot.site(projected, -1, erase, kind)


func animate(t: float, dt: float, night: float, actor: Vector3) -> void:
	if dropping:
		_land(dt)
	k.opaque.set_shader_parameter("night", night)
	if walking:
		k.opaque.set_shader_parameter("focus", actor + Y * 1.03)
	if toy != OFF:
		toy_age += dt
		if toy_age >= 2.36:
			toy = OFF
	for part in animated:
		var obj: Node3D = part.node
		var burst := 0. if part.cell != toy else sin(toy_age / 2.36 * PI)
		var wave := sin(t * 3.1 + part.phase)
		var at: Vector3 = part.at
		var spin: float = t + part.phase
		if still:
			continue
		match part.kind:
			"windmill":
				obj.rotation.z = -spin * .92 - burst * 5.
			"pinwheel":
				obj.rotation.z = spin * 2.7 + burst * 7.
			"carousel":
				obj.rotation.y = -spin * 1.36 - burst * 5.
			"fountain":
				obj.rotation.y = spin * .661
				obj.scale.y = .74 + .271 * wave + burst * 1.21
			"fire":
				obj.rotation.y = spin * 1.71
				obj.scale.y = .833 + .166 * wave + .124 * sin(9.1 * t)
			"stage":
				obj.rotation.y = spin * 2.31
			"rocket":
				obj.position = at + Y * (.052 + .051 * wave + burst * 3.18)
				obj.rotation.y = burst * TAU
