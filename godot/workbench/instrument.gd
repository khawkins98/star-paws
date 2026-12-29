extends Control
## Shared layout, accessible buttons and single-gesture undo for all six tools.

signal sound(event: String)

const TITLE: Font = preload("res://assets/fonts/title.ttf")
const BOLD: Font = preload("res://assets/fonts/bold.ttf")
const BIT: Texture2D = preload("res://assets/art/bit.webp")
const STAR: Texture2D = preload("res://assets/art/star.webp")
const INK := Color("06153b")
const WELL := Color("081c4a")
const DECK := Color("102b65")
const TRIM := Color("295299")
const SKY := Color("62efff")
const ICE := Color("bde7ff")
const GOLD := Color("ffdb68")
const MINT := Color("65ffbd")
const VIOLET := Color("bfa8ff")
const WHITE := Color("ffffff")
const BLUE := Color("1554b7")
const SEA := Color("00667f")
const PURPLE := Color("5334af")
const OFF := Color("243d70")
const SHADOW := Color(0.01, 0.045, 0.15, 0.8)
const PRESS_DISTANCE := 7.0

var reduced := false
var state: Dictionary = {}
var history: Array[Dictionary] = []
var spots: Dictionary[String, BaseButton] = {}
var first := ""
var help := ""
var note := ""
var _valid: Array[String] = []
var _draggable: Array[String] = []
var _style_cache: Dictionary[String, StyleBoxFlat] = {}
var _textures: Dictionary[String, Texture2D] = {}
var _pulse := 0.0
var _pulse_pos := Vector2.ZERO
var _note_time := 0.0
var hold := ""
var origin := Vector2.ZERO
var live := Vector2.ZERO
var dragging := false


func _ready() -> void:
	set_process(false)
	state = _initial()
	_sync()


func focus_first() -> void:
	if spots.has(first):
		spots[first].grab_focus()


# Each gesture commits a single snapshot, even after a long drag.
func _initial() -> Dictionary:
	return {}


func _reset() -> Dictionary:
	return _initial()


func _layout() -> void:
	pass


func _paint() -> void:
	pass


func _press(_id: String, _at: Vector2) -> String:
	return "click"


func _start(_id: String) -> void:
	pass


func _slide(_id: String) -> void:
	pass


func _drop(_id: String, _at: Vector2) -> String:
	return ""


func _ghost(_id: String) -> void:
	pass


func _sync() -> void:
	_valid.clear()
	_draggable.clear()
	_layout()
	spot("undo", Rect2(1012, 442, 183, 77), "Undo one move")
	spot("reset", Rect2(1209, 442, 184, 77), "Reset this tool")
	for id in spots:
		spots[id].visible = _valid.has(id)
	queue_redraw()


func spot(id: String, rect: Rect2, label: String, draggable := false, keyboard := true) -> void:
	_valid.append(id)
	if draggable:
		_draggable.append(id)
	if not spots.has(id):
		var button := BaseButton.new()
		button.name = id
		button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		button.focus_mode = FOCUS_ALL if keyboard else FOCUS_NONE
		# Pointer gestures use capture. Built-in ui_accept still handles keys and pads.
		button.button_mask = 0
		button.pressed.connect(_activate.bind(id))
		button.gui_input.connect(_pointer.bind(id))
		button.focus_entered.connect(queue_redraw)
		button.focus_exited.connect(queue_redraw)
		button.mouse_entered.connect(queue_redraw)
		button.mouse_exited.connect(queue_redraw)
		button.button_down.connect(queue_redraw)
		button.button_up.connect(queue_redraw)
		spots[id] = button
		add_child(button)
	var item := spots[id]
	item.position = rect.position
	item.size = rect.size
	item.accessibility_name = tr(label)


func area(id: String) -> Rect2:
	return spots[id].get_rect()


func _activate(id: String) -> void:
	if hold.is_empty():
		_commit(id, area(id).get_center(), false)


func _pointer(event: InputEvent, id: String) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		# The project's touch emulation has already sent the same gesture as mouse input.
		spots[id].accept_event()
		return
	if event is InputEventJoypadButton and event.pressed:
		_joypad(event, id)
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var at: Vector2 = event.position + spots[id].position
		if event.pressed:
			origin = at
			live = at
			hold = id
			dragging = false
			_start(id)
		elif hold == id:
			_move(at)
			if not event.canceled and (dragging or area(id).has_point(at)):
				_commit(id, at, dragging)
			hold = ""
			dragging = false
		queue_redraw()
	elif event is InputEventMouseMotion and hold == id:
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_move(event.position + spots[id].position)
		else:
			hold = ""
			dragging = false
			queue_redraw()


func _joypad(event: InputEventJoypadButton, id: String) -> void:
	# Leave any actions bound by the surrounding game to Godot's normal handling.
	var directions := {
		JOY_BUTTON_DPAD_LEFT: [SIDE_LEFT, "ui_left"],
		JOY_BUTTON_DPAD_RIGHT: [SIDE_RIGHT, "ui_right"],
		JOY_BUTTON_DPAD_UP: [SIDE_TOP, "ui_up"],
		JOY_BUTTON_DPAD_DOWN: [SIDE_BOTTOM, "ui_down"]
	}
	if event.button_index == JOY_BUTTON_A and not event.is_action_pressed("ui_accept"):
		spots[id].accept_event()
		_activate(id)
	elif directions.has(event.button_index):
		var mapping: Array = directions[event.button_index]
		if not event.is_action_pressed(mapping[1]):
			var neighbor := spots[id].find_valid_focus_neighbor(mapping[0])
			if neighbor:
				spots[id].accept_event()
				neighbor.grab_focus()


func _move(at: Vector2) -> void:
	live = at
	if not dragging and _draggable.has(hold) and live.distance_to(origin) > PRESS_DISTANCE:
		dragging = true
	if dragging:
		_slide(hold)
		queue_redraw()


func _commit(id: String, at: Vector2, dragged: bool) -> void:
	note = ""
	var event := ""
	if id == "undo":
		if history.is_empty():
			note = "When you make a move, Undo brings back the last set-up."
			event = "click"
		else:
			state = history.pop_back()
			event = "undo"
	else:
		var before := state.duplicate(true)
		if id == "reset":
			state = _reset()
			event = "clear"
		else:
			event = _drop(id, at) if dragged else _press(id, at)
		if state != before:
			history.append(before)
			if history.size() > 160:
				history.pop_front()
	if not note.is_empty():
		_note_time = 5.2
		set_process(true)
	if not event.is_empty():
		if not reduced and event in ["place", "trade"]:
			_pulse = 1.0
			_pulse_pos = at
			set_process(true)
		sound.emit(event)
	_sync()


func _process(delta: float) -> void:
	if _pulse > 0.0:
		_pulse = maxf(0.0, _pulse - 3.8 * delta)
		queue_redraw()
	if _note_time > 0.0:
		_note_time -= delta
		if _note_time <= 0.0:
			note = ""
			queue_redraw()
	if _pulse <= 0.0 and _note_time <= 0.0:
		set_process(false)


func _draw() -> void:
	_paint()
	panel(Rect2(7, 442, 990, 77), WELL, TRIM, 24)
	draw_texture_rect(BIT, Rect2(14, 432, 91, 91), false)
	words(
		note if note else help,
		Rect2(109, 445, 861, 71),
		25,
		GOLD if note else WHITE,
		BOLD,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	key("undo", "Undo", BLUE if not history.is_empty() else OFF, 29, "RotateCcw")
	key("reset", "Reset", OFF, 29, "Trash2")
	for id in _valid:
		var item := spots[id]
		var rect := area(id)
		if item.has_focus(true):
			panel(rect.grow(4), Color.TRANSPARENT, GOLD, 15, 4)
		elif hold == id or item.is_pressed():
			panel(rect.grow(-1), Color(1, 1, 1, 0.15), SKY, 14, 3)
		elif item.is_hovered():
			panel(rect.grow(-1), Color(1, 1, 1, 0.065), Color(SKY, 0.68), 14, 2)
	if _pulse > 0:
		for i in 6:
			var p := _pulse_pos + Vector2.UP.rotated(TAU * i / 6) * (21 + 40 * (1 - _pulse))
			draw_circle(p, 5 * _pulse, Color(GOLD if i % 2 else SKY, _pulse), true, -1, true)
	if dragging:
		_ghost(hold)


func panel(rect: Rect2, fill: Color, edge := Color.TRANSPARENT, radius := 20, width := 2) -> void:
	var id := "%s%s/%d/%d" % [fill.to_html(), edge.to_html(), radius, width]
	if not _style_cache.has(id):
		var style := StyleBoxFlat.new()
		style.bg_color = fill
		style.set_corner_radius_all(radius)
		if edge.a > 0.0:
			style.border_color = edge
			style.set_border_width_all(width)
		_style_cache[id] = style
	draw_style_box(_style_cache[id], rect)


func words(
	text: String,
	rect: Rect2,
	height: int,
	colour := WHITE,
	face: Font = TITLE,
	align := HORIZONTAL_ALIGNMENT_CENTER
) -> void:
	var copy := tr(text)
	var measured := face.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, height)
	if measured.x > rect.size.x:
		height = maxi(10, floori(height * rect.size.x / measured.x))
	# Centre using the baseline metrics so digits stay still while values change.
	var baseline := rect.position.y + (rect.size.y + face.get_ascent(height) - face.get_descent(height)) / 2
	draw_string(
		face, Vector2(rect.position.x, baseline).round(), copy, align, rect.size.x + 1, height, colour
	)


func icon(name_in: String, rect: Rect2, colour := WHITE) -> void:
	if not _textures.has(name_in):
		_textures[name_in] = load("res://assets/icons/%s.svg" % name_in)
	draw_texture_rect(_textures[name_in], rect, false, colour)


func key(id: String, caption: String, fill := BLUE, height := 29, glyph := "", selected := false) -> void:
	var rect := area(id)
	var border := GOLD if selected else fill.lightened(0.31)
	panel(rect, fill.darkened(0.45), border, 18)
	var face := rect.grow(-2.5)
	face.size.y -= 4
	panel(face, fill, Color.TRANSPARENT, 15)
	draw_line(
		face.position + Vector2(16, 1), face.position + Vector2(face.size.x - 16, 1), Color(WHITE, 0.18), 2
	)
	var inside := face.grow(-6)
	if glyph:
		var scale_px := minf(36, minf(inside.size.y, inside.size.x))
		var pos := inside.get_center() - Vector2.ONE * (scale_px / 2)
		if caption:
			pos.x = inside.position.x + 9
			inside.position.x += scale_px + 6
			inside.size.x -= scale_px + 6
		icon(glyph, Rect2(pos, Vector2.ONE * scale_px), GOLD if selected else WHITE)
	if caption:
		words(caption, inside, height, GOLD if selected else WHITE)


func token(pos: Vector2, radius: float, hue := GOLD) -> void:
	# Two bevels and a glint keep individual counters visible on crowded boards.
	draw_circle(pos + Vector2.DOWN * radius * 0.18, radius, hue.darkened(0.60), true, -1, true)
	draw_circle(pos, radius, hue.lightened(0.45), true, -1, true)
	draw_circle(pos, 0.83 * radius, hue, true, -1, true)
	draw_circle(pos + Vector2(-0.25, -0.37) * radius, 0.24 * radius, WHITE, true, -1, true)


func snapshot() -> Dictionary:
	return {"state": state.duplicate(true), "history": history.duplicate(true)}


func restore(data: Dictionary) -> void:
	state = data.state
	history.assign(data.get("history", []))
	_sync()


func fresh() -> Dictionary:
	return _reset()
