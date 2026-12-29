extends Control

## A separate world so the inspection camera cannot take over a live flight.
signal hit(index: int)
signal pointing(index: int)

const Blueprint = preload("res://hangar/blueprint.gd")
const Ship = preload("res://flight/ship.gd")
const UI = preload("res://ui/kit.gd")

var thumbnail := false
var reduced := false
var yaw := PI - 0.61
var _target := yaw
var _puzzle := false
var _turning := false
var _view := SubViewport.new()
var _camera := Camera3D.new()
var _ship: Ship
var outfit: Dictionary = {}
var _last_layout := "unset"
var _last_paint := -1
var _clock := 0.0
var _age := 0.0
var _cooldown := 0.0
var _marker: Control
var _highlight := -1
var _mirror := false
var _press := Vector2.ZERO
var _drag := false
var _feedback := -1
var _flash := 0.0


func _ready() -> void:
	_view.own_world_3d = true
	_view.transparent_bg = true
	_view.msaa_3d = Viewport.MSAA_2X
	_view.size = Vector2i(size)
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_view)
	_camera.fov = 20.5
	_camera.current = true
	_view.add_child(_camera)
	var viewport_image := UI.texture(self, Rect2(Vector2.ZERO, size), _view.get_texture(), false)
	if thumbnail:
		# Fleet cards use one static frame and pass all input to the button.
		set_process(false)
		reduced = true
		return
	viewport_image.mouse_filter = Control.MOUSE_FILTER_STOP
	viewport_image.mouse_default_cursor_shape = Control.CURSOR_DRAG
	viewport_image.gui_input.connect(_spin)
	viewport_image.mouse_exited.connect(_leave)
	_marker = UI.view(self)
	_marker.draw.connect(_mark)


func present(layout: String, paint: int, puzzle: bool) -> void:
	# Facing the tail straight on keeps the right wing on the child's right.
	if _puzzle != puzzle or _last_layout == "unset" or layout.is_empty() != _last_layout.is_empty():
		_flash = 0.0
		_puzzle = puzzle
		yaw = 0.0 if _puzzle else PI - 0.61 if layout.is_empty() else -0.44
		_target = yaw
		_turning = false
		_pose()
	if layout == _last_layout and paint == _last_paint:
		return
	if is_instance_valid(_ship):
		_view.remove_child(_ship)
		_ship.queue_free()
	_ship = Ship.new()
	_ship.configure({"paint": paint, "ship": layout, "outfit": outfit})
	_view.add_child(_ship)
	_last_layout = layout
	_last_paint = paint
	_pose()


func turn(direction: int) -> void:
	_target += PI * 0.25 * direction
	_cooldown = 2.0
	if reduced:
		yaw = _target
		_pose()


func indicate(index: int, paired: bool) -> void:
	_highlight = index
	_mirror = paired
	_marker.queue_redraw()


func celebrate(index: int) -> void:
	if not reduced:
		_feedback = index
		_flash = 1.0
		_marker.queue_redraw()


func _leave() -> void:
	pointing.emit(-1)


func _spin(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_press = e.position
			_drag = false
			_turning = true
		elif _turning:
			_turning = false
			if not _drag and _press.distance_to(e.position) < 8.0:
				var index := _pick(e.position)
				if index >= 0:
					hit.emit(index)
		_cooldown = 2.0
	elif e is InputEventMouseMotion:
		if _turning and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
			if _press.distance_to(e.position) > 7.0:
				_drag = true
			if _drag:
				pointing.emit(-1)
				_target += e.relative.x * 0.012
				yaw = _target
				_pose()
		else:
			_turning = false
			pointing.emit(_pick(e.position))


## Project the same socket spacing as the ship mesh. Hit testing on these
## faces avoids a separate physics world and keeps drag-to-turn responsive.
func _face(index: int) -> PackedVector2Array:
	var row := floori(index / 7.0)
	var column := (index % 7) - 3
	var level := 0.015 * (5 - row) + 0.009 * (absi(column) - 1)
	var p := Vector3(column * 0.395, level + 0.128, 0.586 + (row - 5) * 0.348)
	var poly := PackedVector2Array()
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var vertex := p + Vector3(corner.x * 0.193, 0, corner.y * 0.171)
		poly.append(_camera.unproject_position(_ship.to_global(vertex * Ship.SIZE)))
	return poly


func _pick(p: Vector2) -> int:
	if _last_layout.is_empty() or not is_instance_valid(_ship):
		return -1
	for i in 42:
		if not Blueprint.fixed(i) and Geometry2D.is_point_in_polygon(p, _face(i)):
			return i
	return -1


func _mark() -> void:
	if _last_layout.is_empty() or not is_instance_valid(_ship):
		return
	if _highlight >= 0:
		for i: int in [_highlight, Blueprint.twin(_highlight)]:
			var face := _face(i)
			var tint := UI.GOLD if _puzzle else UI.MINT
			_marker.draw_colored_polygon(face, Color(tint, 0.19))
			face.append(face[0])
			_marker.draw_polyline(face, Color("193664"), 5, true)
			_marker.draw_polyline(face, tint, 3, true)
			if not _mirror:
				break
	if _flash > 0:
		var face := _face(_feedback)
		var center := (face[0] + face[2]) * 0.5
		for i in 7:
			var a := i * TAU / 7
			var p := center + Vector2(cos(a), sin(a)) * (63 - 41 * _flash)
			var arm := Vector2.RIGHT * 6 * _flash
			var color := Color(UI.GOLD, _flash)
			_marker.draw_line(p - arm, p + arm, color, 3, true)
			arm = Vector2.UP * 8 * _flash
			_marker.draw_line(p - arm, p + arm, color, 3, true)


func _pose() -> void:
	if _marker:
		_marker.queue_redraw()
	var pitch := 0.919 if _puzzle else 0.465 if _last_layout.is_empty() else 0.55
	var distance := 10.11 if _last_layout.is_empty() else 9.22 + absf(sin(yaw)) * 0.85
	if thumbnail:
		pitch = 0.79
	_camera.position = Vector3(0, sin(pitch) * distance + 0.14, cos(pitch) * distance)
	_camera.rotation.x = -pitch
	if is_instance_valid(_ship):
		_ship.rotation.y = yaw
		_ship.position.y = 0 if reduced else 0.062 * sin(_clock * 2.39)
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _process(dt: float) -> void:
	if _flash > 0:
		_flash = maxf(0, _flash - 2.84 * dt)
		_marker.queue_redraw()
	if reduced or _turning:
		return
	_clock += dt
	_cooldown = maxf(0, _cooldown - dt)
	if _cooldown <= 0 and not _puzzle:
		_target += 0.115 * cos(_clock * 0.71) * dt
	_age += dt
	if absf(yaw - _target) < 0.019 and _age < 1.0 / 28.0:
		return
	yaw = lerpf(yaw, _target, 1.0 - exp(-_age * 13.9))
	_age = 0.0
	_pose()


func _draw() -> void:
	if thumbnail:
		return
	# A soft contact shadow and docking lights on the painted turntable.
	draw_set_transform(Vector2(size.x / 2, size.y * 0.844), 0, Vector2(1, 0.19))
	for i in 12:
		draw_circle(Vector2.ZERO, 197 - i * 8, Color(0.01, 0.04, 0.14, 0.072), true, -1, true)
	draw_arc(Vector2.ZERO, 224, 0, TAU, 104, Color("3ce7ff62"), 3, true)
	for i in 6:
		draw_arc(Vector2.ZERO, 231, TAU * i / 6 + 0.27, TAU * i / 6 + 0.64, 13, Color("8affffae"), 5, true)
