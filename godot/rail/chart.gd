extends Control

## Direct manipulation of the projected tabletop. One keyboard tab stop.
signal edit(cell: Vector2i, drag: bool)
const Route := preload("res://rail/route.gd")
const Railway := preload("res://rail/railway.gd")
const UI := preload("res://ui/kit.gd")
const Tickets := preload("res://rail/tickets.gd")
const OUTLINE := Color("123455")
const TRANSLATE := Vector2(8, 108)

var plan: Route
var point := Route.BAD
var tip := Route.BAD
var drag := false
var previous := Route.BAD
var held := -1
var walking := false
var show_marks := false
var phase := .0
var still := false
var _focus_box: StyleBoxFlat
var _step_box: StyleBoxFlat
var _grey_box: StyleBoxFlat
var _target_box: StyleBoxFlat
var _star_box: StyleBoxFlat
var _track_box: StyleBoxFlat


func setup(route: Route, quiet: bool) -> void:
	plan = route
	still = quiet
	previous = plan.path.back()
	point = plan.path.back()
	focus_mode = Control.FOCUS_ALL
	accessibility_name = "Track. Use arrow keys, then press Enter to build or undo up to a square."
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	mouse_filter = Control.MOUSE_FILTER_STOP
	_focus_box = UI.shape(Color("fffeb72d"), Color.WHITE, 16, 5)
	_step_box = UI.shape(Color("ffffff19"), Color("fcffec8a"), 14, 3)
	_grey_box = UI.shape(Color("112455eb"), Color("5981cf"), 17, 2)
	_target_box = UI.shape(UI.GOLD, Color("ffffbc"), 16, 3)
	_star_box = UI.shape(Color("fffdad21"), Color("fff77f"), 15, 6)
	_track_box = UI.shape(Color("0a416400"), Color("175d64bd"), 16, 4)
	mouse_exited.connect(_outside)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func _outside() -> void:
	if not UI.pad:
		point = Route.BAD
	queue_redraw()


func stop_drag() -> void:
	drag = false
	held = -1
	previous = Route.BAD


func _move(where: Vector2, down: bool) -> void:
	point = Railway.grid(where + TRANSLATE)
	queue_redraw()
	if not Route.valid(point):
		return
	if down or (drag and point != previous):
		previous = point
		edit.emit(point, not down)


func _gui_input(event: InputEvent) -> void:
	if walking:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		drag = event.pressed
		if drag:
			_move(event.position, true)
		else:
			stop_drag()
		accept_event()
	elif event is InputEventMouseMotion:
		_move(event.position, false)
	elif event.is_action_pressed("ui_accept"):
		if not Route.valid(point):
			point = plan.path.back()
		edit.emit(point, false)
		accept_event()
	else:
		var step := Vector2i.ZERO
		for action: String in ["ui_left", "ui_up", "ui_right", "ui_down"]:
			if event.is_action_pressed(action, true):
				step = {
					"ui_left": Vector2i.LEFT,
					"ui_up": Vector2i.UP,
					"ui_right": Vector2i.RIGHT,
					"ui_down": Vector2i.DOWN
				}[action]
		if step == Vector2i.ZERO:
			return
		if not Route.valid(point):
			point = plan.path.back()
		if Route.valid(point + step):
			point += step
			accept_event()
			queue_redraw()


func _process(dt: float) -> void:
	if not still and not walking:
		phase += dt
		if tip != Route.BAD:
			queue_redraw()


func _badge(where: Vector2, text: String, active: bool) -> void:
	var box := Rect2(where - Vector2(20, 19), Vector2(40, 38))
	draw_style_box(_target_box if active else _grey_box, box)
	draw_string(
		UI.TITLE,
		box.position + Vector2(0, 28),
		text,
		HORIZONTAL_ALIGNMENT_CENTER,
		40,
		26,
		OUTLINE if active else Color.WHITE
	)


func _star(pos: Vector2, number: int) -> void:
	var points := PackedVector2Array()
	var edge := PackedVector2Array()
	for i in 10:
		var angle := Vector2.UP.rotated(TAU * i / 10.)
		edge.append(pos + angle * (39 if i % 2 == 0 else 25))
		points.append(pos + angle * (32 if i % 2 == 0 else 21))
	draw_colored_polygon(edge, Color("a34119"))
	draw_colored_polygon(points, UI.GOLD)
	draw_string(UI.TITLE, pos + Vector2(-16, 10), str(number), HORIZONTAL_ALIGNMENT_CENTER, 32, 28, OUTLINE)


func _draw() -> void:
	if not plan:
		return
	var current := Route.valid(point) and (not UI.pad or has_focus())
	var p: Vector2i = point if current else plan.path.back()
	for x in 9:
		var cell := Vector2i(x, 0)
		_badge(Vector2(Railway.screen(cell).x, 139) - TRANSLATE, Route.COLS[x], x == p.x)
	for y in 6:
		var cell := Vector2i(0, y)
		_badge(Vector2(43, Railway.screen(cell).y) - TRANSLATE, str(y + 1), y == p.y)
	if walking:
		return
	var end: Vector2i = plan.path.back()
	for dir: Vector2i in [Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN]:
		if plan.can_add(end + dir):
			var q := Railway.screen(end + dir) - TRANSLATE
			draw_style_box(_step_box, Rect2(q - Vector2(48, 40), Vector2(96, 80)))
			draw_circle(q, 15, Color("ffffff92"))
			draw_circle(q, 9, Color("0d6371cd"))
	if plan.level != Tickets.TOY:
		draw_style_box(_track_box, _rect(plan.exit))
	if (plan.topic == 0 or show_marks) and plan.level != Tickets.TOY:
		for i in range(plan.next, plan.stops.size()):
			_star(Railway.screen(plan.stops[i]) - TRANSLATE, i + 1)
	if plan.path.size() > 1:
		draw_style_box(_track_box, _rect(end))
	if current:
		draw_style_box(_focus_box, _rect(p))
	if tip != Route.BAD:
		draw_style_box(_star_box, _rect(tip))
		var at := Railway.screen(tip) - TRANSLATE
		draw_circle(at, 35 + 4 * sin(phase * 4.), OUTLINE, false, 8, true)
		draw_circle(at, 35 + 4 * sin(phase * 4.), UI.GOLD, false, 5, true)


func _rect(cell: Vector2i) -> Rect2:
	return Rect2(Railway.screen(cell) - TRANSLATE - Vector2(52.5, 44), Vector2(105, 88))
