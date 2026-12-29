extends Node
## A single render-once portrait sheet serves all eighteen cards. A second
## small transparent viewport animates only the chosen character.
const Friend := preload("res://world/companion.gd")
const Kit := preload("res://world/kit.gd")
const COLUMNS := 6
const ROWS := 3
const TILE := 192

var still := false
var sheet: SubViewport
var stage: SubViewport
var creature: Friend
var stand: Node3D
var phase := 0.
var hop := 0.
var spin := 0.
var speed := 0.


func setup(reduced: bool, portraits_only := false) -> void:
	still = reduced
	sheet = _camera(Vector2i(COLUMNS, ROWS) * TILE, 6.)
	sheet.render_target_update_mode = SubViewport.UPDATE_ONCE
	for i in Friend.IDS.size():
		var mini := _companion(sheet, i, true)
		mini.position = Vector3((i % COLUMNS) * 2. - 5., 1.82 - floori(i / 6.) * 2., 0)
		mini.rotation = Vector3(-.066, .112, 0.)
		mini.scale = Vector3.ONE * 1.061
	if portraits_only:
		set_process(false)
		return
	stage = _camera(Vector2i(640, 416), 2.02)
	stage.msaa_3d = Viewport.MSAA_2X
	_podium()
	set_process(not still)


func _camera(pixels: Vector2i, extent: float) -> SubViewport:
	var view := SubViewport.new()
	view.size = pixels
	view.own_world_3d = true
	view.transparent_bg = true
	add_child(view)
	var lens := Camera3D.new()
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.size = extent
	lens.position = Vector3(0, 0, 6.)
	view.add_child(lens)
	lens.make_current()
	return view


func portrait(id: int) -> AtlasTexture:
	var crop := AtlasTexture.new()
	crop.atlas = sheet.get_texture()
	crop.region = Rect2((id % COLUMNS) * TILE, floori(id / 6.) * TILE, TILE, TILE)
	crop.filter_clip = true
	return crop


func _podium() -> void:
	var k := Kit.new()
	stand = Node3D.new()
	stage.add_child(stand)
	stand.position = Vector3(0, -.741, -.1)
	stand.rotation.x = .142
	k.pipe(Vector3.DOWN * .06, .102, .857, Kit.DARK, .956)
	k.pipe(Vector3.ZERO, .05, .956, Kit.STEEL)
	k.pipe(Vector3.UP * .021, .053, .884, Kit.DARK)
	k.ring(Vector3.UP * .03, .923, .017, Kit.ICE, Vector3.ZERO, 1., 46)
	k.ring(Vector3.UP * .047, .693, .018, Kit.HONEY, Vector3.ZERO, .79, 42)
	k.shadow(Vector3.UP * .068, .66, .42, .71)
	for i in 14:
		var at := Vector3(cos(i * TAU / 14.), .07, sin(i * TAU / 14.))
		k.ball(at * .831, .019, Kit.ICE, .97, 7)
	k.flush(stand)


func _companion(host: SubViewport, id: int, reduced: bool) -> Friend:
	var model := Friend.new()
	model.configure(Friend.IDS[id], reduced)
	host.add_child(model)
	return model


func show_friend(id: int) -> void:
	if creature:
		stage.remove_child(creature)
		creature.queue_free()
	creature = _companion(stage, id, still)
	spin = 0.
	speed = 0.
	hop = 0. if still else 1.
	creature.position.y = -.068
	creature.rotation.y = .108
	if still:
		stage.render_target_update_mode = SubViewport.UPDATE_ONCE


func cheer() -> void:
	if still:
		return
	hop = 1.
	speed = 13.


func _process(delta: float) -> void:
	if not creature:
		return
	phase += delta
	hop = maxf(0., hop - delta * 1.75)
	var bounce := sin(hop * PI)
	speed = move_toward(speed, 0., delta * 14.)
	spin = spin + speed * delta if speed > 0. else lerp_angle(spin, 0., 1. - exp(-delta * 9.))
	creature.rotation.y = spin + .284 * sin(phase * 1.793) - hop * .863
	creature.position.y = -.081 + .116 * bounce
	creature.scale = Vector3.ONE * (1.008 + .06 * bounce - .23 * pow(hop, 4.))
	stand.position.y = -.734 + .015 * cos(phase * 1.72)
