extends Control

## Visible only during this task. No marks or typed notes go into the save.
const PALETTE := [Color("92fff4"), Color("ffe26e"), Color("ffbace"), Color.WHITE]
var strokes: Array = []
var down := false
var pen := 0


func _ready() -> void:
	mouse_default_cursor_shape = CURSOR_CROSS
	mouse_filter = MOUSE_FILTER_STOP
	clip_contents = true


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		down = event.pressed
		if down:
			strokes.append({"pen": pen, "points": PackedVector2Array([event.position])})
		queue_redraw()
		accept_event()
	elif event is InputEventMouseMotion and down and not strokes.is_empty():
		var last: Vector2 = strokes.back().points[-1]
		if event.position.distance_squared_to(last) > 3:
			strokes.back().points.append(event.position)
			queue_redraw()
		accept_event()


func undo() -> void:
	down = false
	strokes.pop_back()
	queue_redraw()


func erase() -> void:
	down = false
	strokes.clear()
	queue_redraw()


func select(value: int) -> void:
	pen = value
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("0a1841"))
	for i in range(20, size.x, 40):
		for j in range(16, size.y, 40):
			draw_circle(Vector2(i, j), 2, Color("3a5988"))
	for path: Dictionary in strokes:
		var color: Color = PALETTE[path.pen]
		if path.points.size() > 1:
			draw_polyline(path.points, color, 6, true)
		draw_circle(path.points[0], 3, color)
		draw_circle(path.points[-1], 3, color)
	draw_rect(Rect2(Vector2.ZERO, size), PALETTE[pen], 4)
