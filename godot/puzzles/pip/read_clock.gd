extends "res://workbench/instrument.gd"
## Compare the station face with a second copy, initially on the hour.
## The magnified interval tracks the same short hand all the way to the next hour.

const Dial := preload("res://puzzles/model.gd")
const CARDS := {45: 0, 102: 0, 151: 0}
const HEADING := "Follow the short hand"
const TARGET := Vector2(188, 236)
const MOVING := Vector2(559, 236)
const RADIUS := 155.0
const CAPTION := Rect2(769, 236, 605, 60)
const STEP := "step"

var hour := 0
var minute := 0
var following := 0
var puzzle: Dial
var moving: Dial
var _from := 0
var _to := 0
var _motion := 1.0


func prepare(_card: int, n: Array[int], _text: String) -> void:
	hour = n[0]
	minute = n[1]
	following = hour % 12 + 1


func _initial() -> Dictionary:
	return {"minutes": 0, "matched": -1}


func _ready() -> void:
	super()
	puzzle = _face(TARGET, minute)
	moving = _face(MOVING, 0)


func _face(at: Vector2, mins: int) -> Dial:
	var dial := Dial.new()
	dial.mouse_filter = MOUSE_FILTER_IGNORE
	dial.size = Vector2(230, 230)
	dial.scale = Vector2.ONE * RADIUS / 115.0
	dial.position = at - Vector2.ONE * RADIUS
	add_child(dial)
	dial.show_model({"kind": "clock", "hour": hour, "minute": mins})
	dial.help = true
	return dial


func complete() -> bool:
	return state.matched >= 0


func _stamp(minutes: int) -> String:
	return "%d:%02d" % [following if minutes == 60 else hour, minutes % 60]


func result() -> String:
	return _stamp(state.matched) if complete() else ""


func _step_title() -> String:
	if state.minutes == 60:
		return "Back to " + result()
	if complete():
		return "See " + _stamp(60)
	return "+ 5 min" if minute else "Check hands"


func _layout() -> void:
	first = STEP
	spot(STEP, Rect2(777, 309, 282, 91), _step_title())
	spot("match", Rect2(1078, 309, 293, 91), "Rewind" if complete() else "Show me")
	spot("hands", Rect2(MOVING - Vector2.ONE * RADIUS, Vector2.ONE * RADIUS * 2), _step_title(), false, false)
	if state.minutes == 60:
		help = "Now the short hand reaches %d. The puzzle clock was earlier." % following
	elif complete():
		if minute == 0:
			help = "The long hand points to 12. It’s exactly %d o’clock." % hour
		else:
			help = "The hour stays %d until the short hand reaches %d." % [hour, following]
	elif minute == 0:
		help = "Do the hands match? Look where the long hand points."
	elif state.minutes == 0:
		help = "Start at %s. Tap + 5 min until the clocks match." % _stamp(0)
	else:
		help = "Keep going. Watch how slowly the short hand moves."


func _press(id: String, _at: Vector2) -> String:
	_from = state.minutes
	if id == "match" and complete():
		state = _initial()
	elif complete():
		state.minutes = minute if state.minutes == 60 else 60
	else:
		state.minutes = minute if id == "match" else mini(minute, state.minutes + 5)
		if state.minutes == minute:
			state.matched = state.minutes
	_to = state.minutes
	_motion = 1.0
	if not reduced and _to != _from:
		_motion = 0.0
		set_process(true)
	return "trade" if complete() else "place"


func _process(delta: float) -> void:
	super(delta)
	if _motion < 1:
		var duration := clampf(absf(_to - _from) * 0.037, 0.26, 1.5)
		_motion = minf(1, _motion + delta / duration)
		set_process(true)
		queue_redraw()


func _paint() -> void:
	var position_on_clock: int = state.minutes
	if _motion < 1 and _to == state.minutes and not reduced:
		position_on_clock = roundi(lerpf(_from, _to, _motion))
	if moving.time != hour * 60 + position_on_clock:
		moving.time = hour * 60 + position_on_clock
		moving.queue_redraw()
	var matched := complete() and position_on_clock == minute
	var later := position_on_clock == 60
	var frame := MINT if matched else TRIM
	panel(Rect2(7, 6, 362, 416), WELL, frame, 24)
	panel(Rect2(378, 6, 362, 416), DECK, frame, 24)
	var goal := "Puzzle  " + result() if complete() and position_on_clock >= minute else "Puzzle clock"
	words(goal, Rect2(19, 10, 338, 58), 34, MINT if complete() else ICE)
	words("Your clock", Rect2(390, 10, 338, 58), 34, GOLD)
	if position_on_clock:
		var stop := TAU * position_on_clock / 60.0 - PI / 2
		draw_arc(MOVING, RADIUS + 8, -PI / 2, stop, 120, GOLD, 6, true)
	panel(Rect2(750, 6, 643, 416), WELL, TRIM, 24)
	var status := "Your time"
	if matched:
		status = "Clocks match"
	elif later:
		status = "Next hour"
	words(status, Rect2(776, 13, 312, 93), 38, MINT if matched else ICE)
	var readout := "%d:??" % hour if minute == 0 and not complete() else _stamp(position_on_clock)
	words(readout, Rect2(1088, 10, 289, 99), 72, GOLD)
	_progress(position_on_clock)
	words(_caption(position_on_clock), CAPTION, 34, WHITE, BOLD)
	key(STEP, _step_title(), BLUE, 35, "Clock")
	key(
		"match",
		"Rewind" if complete() else "Show me",
		OFF if complete() else SEA,
		34,
		"RotateCcw" if complete() else "Play"
	)


func _caption(value: int) -> String:
	if value == 60:
		return "The short hand has reached %d." % following
	if value == 59:
		return "1 minute until %s" % _stamp(60)
	if value == 45:
		return "Quarter to %d  ·  15 min until %s" % [following, _stamp(60)]
	if value == 30:
		return "Half past %d  ·  30 min until %s" % [hour, _stamp(60)]
	if value == 15:
		return "Quarter past %d  ·  45 min until %s" % [hour, _stamp(60)]
	if value == 0:
		return "The short hand points to %d." % hour
	return "%d minutes until %s" % [60 - value, _stamp(60)]


func _progress(value: int) -> void:
	var frame := Rect2(769, 108, 605, 129)
	panel(frame, DECK, TRIM, 19)
	words("Short hand    ·    5 min per step", Rect2(799, 114, 546, 46), 29, ICE, BOLD)
	var left := Vector2(868, 189)
	var right := Vector2(1276, 189)
	var point := left.lerp(right, float(value) / 60)
	draw_line(left, right, TRIM, 12, true)
	draw_line(left, point, GOLD, 12, true)
	for i in 13:
		var p := left.lerp(right, i / 12.0)
		draw_circle(p, 9 if i % 3 == 0 else 6, ICE if 5 * i > value else GOLD, true, -1, true)
	words(str(hour), Rect2(780, 146, 77, 80), 50, GOLD if value < 60 else ICE)
	words(str(following), Rect2(1285, 146, 77, 80), 50, GOLD if value == 60 else ICE)
	draw_circle(point, 21, INK, true, -1, true)
	token(point, 16, GOLD)
