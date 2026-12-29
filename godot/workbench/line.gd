extends "res://workbench/instrument.gd"
## Scale the marks with the hop size. Re-centre by whole hops, including below zero.

const STEPS := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 25, 50, 100]
const TICKS := 13
const LEFT := 76.0
const SPACING := 104.0
const FLOOR_Y := 228.0
const CHART := Rect2(7, 105, 1386, 204)

var _motion := 1.0
var _takeoff := 0


func _initial() -> Dictionary:
	return {"start": 0, "value": 9, "unit": 3, "left": 0, "trail": [0, 3, 6, 9], "hops": 3}


func _reset() -> Dictionary:
	return {"start": 0, "value": 0, "unit": 1, "left": 0, "trail": [0], "hops": 0}


func _at(i: int) -> int:
	return state.left + i * state.unit


func _x(n: int) -> float:
	return LEFT + float(n - state.left) * SPACING / state.unit


func _snap(cursor: Vector2) -> int:
	return _at(clampi(roundi((cursor.x - LEFT) / SPACING), 0, TICKS - 1))


func _layout() -> void:
	first = "forward"
	help = "Choose a hop size. Tap a number or drag the star to a mark."
	for i in STEPS.size():
		var unit: int = STEPS[i]
		spot("step%d" % unit, Rect2(169 + i * 94, 10, 85, 78), "Hop in %ds" % unit)
	for i in TICKS:
		spot(
			"tick%d" % i,
			Rect2(LEFT + i * SPACING - SPACING / 2, 113, SPACING, 188),
			"Land on %d" % _at(i),
			true
		)
	spot("back", Rect2(7, 327, 234, 95), "Hop back %d" % state.unit)
	spot("flag", Rect2(255, 327, 230, 95), "Set %d as the start" % state.value)
	spot("forward", Rect2(1138, 327, 255, 95), "Hop forward %d" % state.unit)


func _press(id: String, _at_point: Vector2) -> String:
	match id:
		"flag":
			state.start = state.value
			state.trail = [state.value]
			state.hops = 0
			note = "New start at %d. Try hopping forwards and back." % state.start
			return "click"
		"back":
			return _land(state.value - state.unit)
		"forward":
			return _land(state.value + state.unit)
		_:
			if id.begins_with("tick"):
				return _land(_at(int(id.trim_prefix("tick"))))
			var unit := int(id.trim_prefix("step"))
			if unit != state.unit:
				state.unit = unit
				if state.value >= 0 and state.value <= unit * (TICKS - 1):
					state.left = state.value % unit
				else:
					state.left = state.value - 6 * unit
				note = "Each big mark is now %d %s apart." % [unit, "step" if unit == 1 else "steps"]
			return "click"


func _drop(_id: String, at: Vector2) -> String:
	if not CHART.grow(18).has_point(at):
		return ""
	return _land(_snap(at))


func _land(value: int) -> String:
	if state.value == value:
		return ""
	_takeoff = state.value
	state.value = value
	state.trail.append(value)
	if state.trail.size() > 8:
		state.trail.pop_front()
	state.hops += 1
	# On a long trip retain room for another hop in the same direction.
	if value > _at(TICKS - 1):
		state.left += 4 * state.unit
	elif value < state.left:
		state.left -= 4 * state.unit
	if not reduced:
		_motion = 0.0
		set_process(true)
	return "place"


func _start(_id: String) -> void:
	_motion = 1.0


func _process(delta: float) -> void:
	super(delta)
	if _motion < 1.0:
		_motion = minf(1, _motion + delta * 4.1)
		queue_redraw()
		set_process(true)


func _paint() -> void:
	words("Hop by", Rect2(6, 9, 150, 78), 35, ICE)
	for unit in STEPS:
		var selected: bool = unit == state.unit
		key("step%d" % unit, str(unit), PURPLE if selected else BLUE, 34, "", selected)
	panel(CHART, WELL, TRIM, 24)
	draw_line(Vector2(35, FLOOR_Y), Vector2(1365, FLOOR_Y), ICE, 4, true)
	for direction in [-1, 1]:
		var tip := Vector2(700 + direction * 669, FLOOR_Y)
		draw_line(tip, tip + Vector2(-14 * direction, -10), ICE, 4, true)
		draw_line(tip, tip + Vector2(-14 * direction, 10), ICE, 4, true)
	for i in TICKS:
		var x := LEFT + SPACING * i
		var number := _at(i)
		var selected: bool = number == (_snap(live) if dragging else state.value)
		var tick := Rect2(x - 48, 247, 96, 52)
		if selected:
			panel(tick, GOLD, GOLD, 15)
		draw_line(Vector2(x, FLOOR_Y - 9), Vector2(x, FLOOR_Y + 14), GOLD if selected else ICE, 4, true)
		words(str(number), tick.grow(-5), 36 if selected else 31, INK if selected else WHITE)
		if i < TICKS - 1 and state.unit > 1:
			var small := mini(10, state.unit) if state.unit <= 10 else 5
			for j in range(1, small):
				var u := x + SPACING * j / small
				draw_line(Vector2(u, FLOOR_Y), Vector2(u, FLOOR_Y + 7), ICE, 2)
	if state.start >= state.left and state.start <= _at(TICKS - 1):
		var offset := -41 if state.value >= state.start else -5
		icon("Flag", Rect2(_x(state.start) + offset, FLOOR_Y - 53, 45, 45), MINT)
	_trail()
	key("back", "Back %d" % state.unit, BLUE, 31, "ArrowLeft")
	key("flag", "Set start", SEA, 30, "Flag")
	key("forward", "Forward %d" % state.unit, BLUE, 30, "ArrowRight")
	panel(Rect2(499, 327, 625, 95), DECK, TRIM, 22)
	var n: int = _snap(live) if dragging else state.value
	var distance: int = n - state.start
	var equation := _equation(n, distance)
	words(equation, Rect2(511, 332, 397, 79), 42, GOLD)
	var hops: int = state.hops + (1 if n != state.value else 0)
	words("%d %s" % [hops, "hop" if hops == 1 else "hops"], Rect2(915, 332, 196, 79), 31, ICE, BOLD)


func _equation(n: int, distance: int) -> String:
	var moves: Array = state.trail.duplicate()
	if n != state.value:
		moves.append(n)
	if moves.size() == 1:
		return "Start at %d" % n
	# Keep short journeys as repeated additions. Longer ones show net displacement.
	if state.hops <= 3 and moves.size() <= 4:
		var expression := str(moves[0])
		for i in range(1, moves.size()):
			var diff: int = moves[i] - moves[i - 1]
			if i == 1 and moves[0] == 0:
				expression = str(diff)
			else:
				expression += " %s %d" % ["+" if diff > 0 else "−", absi(diff)]
		if expression != str(n):
			return "%s = %d" % [expression, n]
	return "%d %s %d = %d" % [state.start, "+" if distance >= 0 else "−", absi(distance), n]


func _trail() -> void:
	var route: Array = state.trail.duplicate()
	if dragging and route.back() != _snap(live):
		route.append(_snap(live))
	# Newer jumps take priority if paths cross. Keep arrowheads legible on a return trip.
	var regions: Array[Vector2] = []
	for i in range(route.size() - 1, 0, -1):
		var a := _x(route[i - 1])
		var b := _x(route[i])
		var region := Vector2(minf(a, b), maxf(a, b))
		if region.x < 38 or region.y > 1362 or region.y - region.x < 67:
			continue
		var intersects := false
		for previous in regions:
			if previous.y > region.x + 1 and previous.x < region.y - 1:
				intersects = true
		if intersects:
			continue
		regions.append(region)
		_arc(a, b, route[i] - route[i - 1], i == route.size() - 1)
	var point := Vector2(_x(route.back()), FLOOR_Y - 13)
	if not dragging and _motion < 1 and state.trail.size() > 1 and state.trail[-2] == _takeoff:
		point = _curve(_x(_takeoff), point.x, _motion)
	draw_texture_rect(STAR, Rect2(point - Vector2.ONE * 32, Vector2.ONE * 64), false)


func _curve(a: float, b: float, t: float) -> Vector2:
	return Vector2(lerpf(a, b, t), FLOOR_Y - 13 - sin(PI * t) * 55)


func _arc(a: float, b: float, delta_value: int, latest: bool) -> void:
	var hue := GOLD if latest else SKY
	var path := PackedVector2Array()
	for i in 33:
		path.append(_curve(a, b, i / 32.0))
	draw_polyline(path, hue, 4 if latest else 3, true)
	var pos := _curve(a, b, 0.67)
	var direction := (_curve(a, b, 0.685) - pos).normalized()
	var tip := pos + direction * 9
	var tail := pos - direction * 7
	var wing := direction.rotated(PI / 2) * 9
	draw_colored_polygon(PackedVector2Array([tip, tail + wing, tail - wing]), hue)
	var sign_str := "+" if delta_value > 0 else "−"
	var width := minf(230, absf(a - b) - 8)
	words(sign_str + str(absi(delta_value)), Rect2((a + b - width) / 2, 114, width, 42), 28, hue)
