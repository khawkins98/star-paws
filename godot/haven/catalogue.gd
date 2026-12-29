extends Node
## Generate both catalogues directly from playable geometry. A portrait sheet
## renders once, then every card samples a subregion of its texture.
const Plot = preload("res://haven/settlement.gd")
const Build = preload("res://haven/craft.gd")
const Friend = preload("res://world/companion.gd")
const Paints := [0, 3, 2, 1, 3, 4, 1, 1, 3, 2, 0, 2, 0, 3, 2, 4, 0, 3, 4, 3, 2, 3, 4, 0]
const UI = preload("res://ui/kit.gd")
const PIXELS := Vector2i(164, 150)
const SPAN := 1.82

var tiles: Array[AtlasTexture] = []
var plans: Array[AtlasTexture] = []
var model := Build.new()
var chosen: Camera3D
var displayed: Node3D
var preview: AtlasTexture
var style: Array = []
var portraits: Dictionary = {
	"pip": preload("res://assets/art/pip.webp"), "bit": preload("res://assets/art/bit.webp")
}


func _sheet(columns: int, rows: int, pixels: Vector2i, height: float, tilt: float, spin: float) -> Camera3D:
	var texture := SubViewport.new()
	texture.size = Vector2i(pixels.x * columns, pixels.y * rows)
	texture.transparent_bg = true
	texture.own_world_3d = true
	texture.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(texture)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.rotation = Vector3(-tilt, spin, 0.)
	cam.size = rows * height
	cam.position = cam.transform.basis.z * 52.
	texture.add_child(cam)
	cam.make_current()
	return cam


func _crop(cam: Camera3D, x: int, y: int, pixels: Vector2i) -> AtlasTexture:
	var piece := AtlasTexture.new()
	piece.atlas = cam.get_viewport().get_texture()
	piece.region = Rect2(x * pixels.x, y * pixels.y, pixels.x, pixels.y)
	piece.filter_clip = true
	return piece


func _height(kind: String) -> float:
	if kind in ["path", "pond", "stage", "spring"]:
		return .16
	if kind in ["pinwheel", "pine", "windmill", "tower", "cottage", "lamp"]:
		return .66
	return .47


func icons() -> void:
	var cam := _sheet(6, 4, PIXELS, SPAN, .47, .518)
	var batch := Node3D.new()
	cam.get_parent().add_child(batch)
	for i in 24:
		var col := i % 6
		var row := floori(i / 6.)
		var kind: String = Plot.KIT[i]
		var point := (
			cam.transform.basis * Vector3((col - 2.5) * SPAN * PIXELS.x / PIXELS.y, (1.5 - row) * SPAN, 0.)
		)
		model.add([kind, Paints[i], 0], model.transform(point - Vector3.UP * _height(kind), 0, 1.))
		tiles.append(_crop(cam, col, row, PIXELS))
	model.k.groups.erase("shadow")
	model.flush(batch)


func selected(index: int, paint: int, turn: int) -> AtlasTexture:
	# A gold path should look gold in the tray before the first tile lands.
	if Paints[index] == paint and turn == 0:
		return tiles[index]
	if style == [index, paint, turn]:
		return preview
	if not chosen:
		chosen = _sheet(1, 1, PIXELS, SPAN, .47, .518)
		displayed = Node3D.new()
		chosen.get_parent().add_child(displayed)
		preview = _crop(chosen, 0, 0, PIXELS)
	var kind: String = Plot.KIT[index]
	UI.clear(displayed)
	style = [index, paint, turn]
	model.add([kind, paint, turn], model.transform(Vector3.DOWN * _height(kind), turn, 1.))
	model.k.groups.erase("shadow")
	model.flush(displayed)
	var viewport := chosen.get_parent() as SubViewport
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	return preview


func people(ids: Array[String]) -> void:
	if portraits.size() > 2 or ids.size() <= 2:
		return
	var size := Vector2i(154, 154)
	var cam := _sheet(6, 3, size, 2., .056, .087)
	for id in ids:
		var i := Friend.IDS.find(id)
		if i < 0:
			continue
		var pet := Friend.new()
		pet.configure(id, true)
		cam.get_parent().add_child(pet)
		var row := floori(i / 6.)
		pet.position = cam.transform.basis * Vector3(2. * (i % 6) - 5., 1.83 - 2. * row, 0.)
		pet.scale = Vector3.ONE * 1.082
		portraits[id] = _crop(cam, i % 6, row, size)


func projects(plot: Plot) -> void:
	if not plans.is_empty():
		return
	var size := Vector2i(312, 176)
	var span := 5.82
	var cam := _sheet(4, 2, size, span, .726, .39)
	var craft := Build.new()
	var batch := Node3D.new()
	cam.get_parent().add_child(batch)
	var i := 0
	for plan in plot.plans.values():
		var col := i % 4
		var row := floori(i / 4.)
		var origin := cam.transform.basis * Vector3((col - 1.5) * span * size.x / size.y, (.5 - row) * span, 0.)
		var layout: Dictionary = plan.seed.duplicate()
		for place in plan.targets:
			layout[place] = plan.piece(place)
		var lower := Vector3(10, 10, 10)
		var upper := -lower
		for place in layout:
			lower = lower.min(Vector3(place))
			upper = upper.max(Vector3(place))
		var centre := (upper + lower) * .5 + Vector3.UP * .346
		var unit: float = [1.35, 1.40, 1.28, 1.49, 1.02, 1.173, 1.17, 1.61][i]
		for place in layout:
			var p := origin + (Vector3(place) - centre) * unit
			craft.add(layout[place], craft.transform(p, 0, unit))
		plans.append(_crop(cam, col, row, size))
		i += 1
	craft.k.groups.erase("shadow")
	craft.flush(batch)
