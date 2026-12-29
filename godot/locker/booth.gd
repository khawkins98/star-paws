extends Node

## One still sheet of miniature models and one live turntable.
const Pip := preload("res://world/pip.gd")
const Kit := preload("res://world/kit.gd")
const Hat := preload("res://locker/hats.gd")
const Wardrobe := preload("res://locker/wardrobe.gd")
const UI := preload("res://ui/kit.gd")
const TILE := 196
const CENTER := Vector2(429, 414)
const SURFACE := Vector2i(832, 742)
const FRONT := -.172
var booth: SubViewport
var shelf: SubViewport
var hero: Pip
var k := Kit.new()
var clock := 0.
var spin := FRONT
var yaw := FRONT
var stage: TextureRect
var pressed := false
var turn := 0.
var angle := 0.
var start := 0.
var dragged := false
var resting := false
var motion := 0
var remaining := 0.


func setup(page: Control, reduced: bool) -> void:
	resting = reduced
	booth = _camera(SURFACE, 3.015, Vector3(0, 1.81, 6.), -.102)
	stage = UI.texture(
		page, Rect2(CENTER - Vector2(SURFACE) * .5, Vector2(SURFACE)), booth.get_texture(), false
	)
	stage.mouse_filter = Control.MOUSE_FILTER_STOP
	stage.mouse_default_cursor_shape = Control.CURSOR_DRAG
	stage.gui_input.connect(_spin)
	k.lite = false
	booth.msaa_3d = Viewport.MSAA_2X
	var base := Node3D.new()
	booth.add_child(base)
	k.shadow(Vector3(0, -.013, .11), .604, .39, .56)
	k.flush(base)
	_icons()


func _camera(pixels: Vector2i, extent: float, at: Vector3, pitch := 0.) -> SubViewport:
	var viewport := SubViewport.new()
	viewport.size = pixels
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	add_child(viewport)
	var eye := Camera3D.new()
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.position = at
	eye.rotation.x = pitch
	eye.size = extent
	viewport.add_child(eye)
	eye.current = true
	return viewport


func _icons() -> void:
	shelf = _camera(Vector2i(4, 3) * TILE, 3.93, Vector3(0, 0, 6.))
	shelf.render_target_update_mode = SubViewport.UPDATE_ONCE
	for i in Wardrobe.HATS.size():
		var mount := Node3D.new()
		shelf.add_child(mount)
		mount.position = Vector3((i % 4 - 1.5) * 1.31, (1. - floori(i / 4.)) * 1.31 - .602, 0.)
		mount.rotation = Vector3(.171, -.251, .04)
		if i == 0:
			mount.position.y += .518
			k.ring(Vector3(0, .028, 0), .445, .061, Kit.DARK, Vector3(PI * .5, 0, 0))
			for side in [-1, 1]:
				k.orb(Vector3(.467 * side, -.117, 0), Vector3(.159, .233, .236), Kit.BLUE)
				k.ring(Vector3(.522 * side, -.122, 0), .185, .041, Kit.HONEY, Vector3(0, 0, PI * .5))
			k.rod(Vector3(.453, -.227, .08), Vector3(.138, -.45, .205), .033, Kit.DARK)
			k.ball(Vector3(.138, -.45, .205), .074, Kit.DARK)
			k.flush(mount)
		else:
			Hat.make(k, mount, i)


func thumb(i: int) -> AtlasTexture:
	var crop := AtlasTexture.new()
	crop.atlas = shelf.get_texture()
	crop.region = Rect2(i % 4 * TILE, floori(i / 4.) * TILE, TILE, TILE)
	crop.filter_clip = true
	return crop


func wear(outfit: Wardrobe, chosen: int) -> void:
	var data := outfit.save()
	data.hat = chosen
	if hero:
		hero.hide()
		hero.queue_free()
	hero = Pip.new()
	booth.add_child(hero)
	hero.assemble(k, resting, data)
	hero.bit.hide()
	hero.rotation.y = spin
	hero.pose(clock, 0., 0., false, false, 0.)
	booth.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE


func face(back := false) -> void:
	yaw = PI - .22 if back else FRONT
	remaining = 0.
	motion = 0
	if resting:
		spin = yaw
	booth.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE


func turn_by(n: int) -> void:
	yaw += n * PI * .5
	if resting:
		spin = yaw
	booth.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE


func perform() -> void:
	motion = motion % 3 + 1
	remaining = 2.24
	yaw = FRONT
	if resting:
		spin = FRONT
	booth.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE


func _spin(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		pressed = e.pressed
		if pressed:
			start = e.position.x
			angle = spin
			dragged = false
		elif not dragged:
			perform()
	elif pressed and e is InputEventMouseMotion:
		var change: float = e.position.x - start
		if absf(change) > 3. or dragged:
			dragged = true
			yaw = angle + change * .012
			spin = yaw
			booth.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE


func _process(delta: float) -> void:
	if not hero:
		return
	if resting and remaining == 0. and booth.render_target_update_mode == SubViewport.UPDATE_DISABLED:
		return
	var dt := minf(delta, .10)
	if not resting:
		clock += dt
		spin = lerp_angle(spin, yaw, 1. - exp(-10. * dt))
	hero.rotation.y = spin
	var posing := remaining > 0.
	var stretch := posing and motion == 3
	hero.wave = 1. if posing and motion == 1 else 0.
	hero.pose(clock, dt, 0., stretch, stretch, 0., posing and motion == 2)
	hero.position.y = .127 if stretch else .0
	if resting:
		if posing:
			remaining = maxf(0., remaining - dt)
		else:
			booth.render_target_update_mode = SubViewport.UPDATE_ONCE
	elif posing:
		remaining = maxf(0., remaining - dt)
		if motion == 2:
			hero.rotation.y += .35 * sin(clock * 11.)
		if stretch:
			hero.position.y += sin(clock * 6.) * .067
