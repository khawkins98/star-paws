extends Control
## Live text is also a drop target. A numbered hole, a filled part and the socket below it
## all address the same piece. Draw each word part at a shared baseline with no button gaps.

signal selected(slot: int)

const UI := preload("res://ui/kit.gd")
const Book := preload("res://radio/messages.gd")

var text := ""
var marks: Array[Rect2] = []
var _chunks: Array[Dictionary] = []
var _font_px := 50
var _down := -1


func show_copy(task: Dictionary, filled: Array, focus: int, sent: bool) -> void:
	text = Book.message(task, filled)
	accessibility_name = text
	var segments: PackedStringArray = task.frame.split("|")
	_chunks.clear()
	marks.clear()
	_add(segments[0], Color.WHITE)
	for i in filled.size():
		var part: String = filled[i]
		var empty := part == ""
		if empty:
			part = str(i + 1)
		elif i == 0 and not task.stem.is_empty():
			part = Book.transform(task.stem, part)
		_add(part, UI.GOLD if empty and i == focus else UI.PALE if empty else UI.MINT, i, empty)
		_add(segments[i + 1], Color.WHITE)
	_font_px = 50
	while _font_px > 23 and _measure() > size.x - 12:
		_font_px -= 1
	var x := (size.x - _measure()) * 0.5
	for chunk in _chunks:
		var width: float = chunk.width
		chunk.x = x
		if chunk.slot >= 0:
			marks.append(Rect2(x - 2, 0, width + 4, size.y))
		x += width
	mouse_filter = Control.MOUSE_FILTER_IGNORE if sent else Control.MOUSE_FILTER_STOP
	queue_redraw()


func _add(copy: String, colour: Color, slot := -1, empty := false) -> void:
	if copy:
		_chunks.append({"copy": copy, "ink": colour, "slot": slot, "empty": empty, "x": 0.0, "width": 0.0})


func _measure() -> float:
	var sum := 0.0
	for chunk in _chunks:
		var width := UI.BOLD.get_string_size(chunk.copy, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_px).x
		chunk.width = _font_px * 1.24 if chunk.empty else width
		sum += chunk.width
	return sum


func target(at: Vector2) -> int:
	if not Rect2(Vector2.ZERO, size).has_point(at):
		return -1
	var best := -1
	var nearest := INF
	for i in marks.size():
		var rect := marks[i]
		var dx := absf(at.x - rect.get_center().x)
		if dx <= maxf(31, rect.size.x * 0.5) and dx < nearest:
			nearest = dx
			best = i
	return best


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		mouse_default_cursor_shape = CURSOR_POINTING_HAND if target(event.position) >= 0 else CURSOR_ARROW
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var index := target(event.position)
		if event.pressed:
			_down = index
		elif not event.canceled and index >= 0 and index == _down:
			selected.emit(index)
			_down = -1
		accept_event()


func _draw() -> void:
	var y := (size.y + UI.BOLD.get_ascent(_font_px) - UI.BOLD.get_descent(_font_px)) * 0.5
	for chunk in _chunks:
		var ink: Color = chunk.ink
		if chunk.empty:
			var middle := Vector2(chunk.x + chunk.width * 0.5, size.y * 0.5)
			var radius := _font_px * 0.52
			draw_circle(middle + Vector2.DOWN * 3, radius, ink.darkened(0.6), true, -1, true)
			draw_circle(middle, radius, ink, true, -1, true)
			var font_px := roundi(_font_px * 0.72)
			var base := (size.y + UI.TITLE.get_ascent(font_px) - UI.TITLE.get_descent(font_px)) * 0.5
			draw_string(
				UI.TITLE,
				Vector2(chunk.x, base).round(),
				chunk.copy,
				HORIZONTAL_ALIGNMENT_CENTER,
				chunk.width,
				font_px,
				UI.INK
			)
		else:
			draw_string(
				UI.BOLD, Vector2(chunk.x, y).round(), chunk.copy, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_px, ink
			)
