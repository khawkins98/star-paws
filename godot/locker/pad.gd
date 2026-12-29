extends Control

## Draw a stroke, even across a skipped frame. The entire drag is one undo.
signal painted
signal preview
const Wardrobe := preload("res://locker/wardrobe.gd")
const UI := preload("res://ui/kit.gd")
const SIZE := 49
const WIDTH := SIZE * 9
var outfit: Wardrobe
var down := false
var previous := Vector2i(-1, -1)
var cursor := Vector2i(4, 4)
var valid := Rect2i(0, 0, 9, 9)
var hover := false
var border := UI.shape(Color.TRANSPARENT, UI.GOLD, 7, 5)
var swatches: Array[StyleBoxFlat] = []


func setup(data: Wardrobe) -> void:
	outfit = data
	custom_minimum_size = Vector2(WIDTH, WIDTH)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_CROSS
	mouse_exited.connect(_outside)
	focus_mode = Control.FOCUS_ALL
	accessibility_name = "Draw a patch. Move with arrows. Press Enter to colour a square. Escape returns to the pens."
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	for ink: int in Wardrobe.DYES:
		swatches.append(
			UI.shape(
				Wardrobe.ink(ink), Color("4964a0") if ink == Wardrobe.DYES[0] else Color.TRANSPARENT, 6, 2
			)
		)


func _outside() -> void:
	hover = false
	previous = Vector2i(-1, -1)
	queue_redraw()


func _mark(p: Vector2i) -> void:
	if not valid.has_point(p):
		_outside()
		return
	if down:
		var d := p - previous
		if valid.has_point(previous):
			var steps := maxi(absi(d.x), absi(d.y))
			for i in range(1, steps):
				outfit.draw(Vector2i(Vector2(previous).lerp(p, float(i) / steps).round()))
		outfit.draw(p)
		preview.emit()
	previous = p
	cursor = p
	hover = true
	queue_redraw()


func finish() -> void:
	down = false
	previous = Vector2i(-1, -1)
	if outfit.finish():
		painted.emit()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			down = true
			previous = Vector2i(-1, -1)
			_mark(Vector2i((e.position / SIZE).floor()))
		else:
			finish()
		accept_event()
	elif e is InputEventMouseMotion:
		_mark(Vector2i((e.position / SIZE).floor()))
		accept_event()
	elif has_focus():
		var step := Vector2i.ZERO
		for a in ["ui_left", "ui_up", "ui_right", "ui_down"]:
			if e.is_action_pressed(a, true):
				step = {
					"ui_left": Vector2i.LEFT,
					"ui_up": Vector2i.UP,
					"ui_right": Vector2i.RIGHT,
					"ui_down": Vector2i.DOWN
				}[a]
		if step != Vector2i.ZERO:
			if not valid.has_point(cursor + step):
				return
			cursor += step
			queue_redraw()
			accept_event()
		elif e.is_action_pressed("ui_accept"):
			outfit.draw(cursor)
			finish()
			queue_redraw()
			accept_event()
		elif e.is_action_pressed("ui_cancel"):
			finish()
			var next := find_valid_focus_neighbor(SIDE_RIGHT)
			if next:
				UI.focus(next)
			accept_event()


func _square(p: Vector2i) -> Rect2:
	return Rect2(Vector2(p * SIZE) + Vector2(1, 1), Vector2(SIZE - 2, SIZE - 2))


func _draw() -> void:
	for i in Wardrobe.AREA:
		var p := Vector2i(i % 9, floori(i / 9.))
		draw_style_box(swatches[int(outfit.cells[i])], _square(p))
	if outfit.paired:
		draw_line(Vector2(WIDTH * .5, -4.), Vector2(WIDTH * .5, WIDTH + 4.), Color("f8ffd363"), 2.5)
	if (hover and not UI.pad) or (UI.pad and has_focus()):
		draw_style_box(border, _square(cursor))
		if outfit.paired:
			draw_style_box(border, _square(Vector2i(8 - cursor.x, cursor.y)))
