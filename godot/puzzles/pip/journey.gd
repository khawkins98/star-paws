extends "res://workbench/clock.gd"
## Follow the actual route. Each chip in a leg represents five minutes.
## Use the workshop's two-ring dial so the same hands mean the same thing.

const CARDS := {47: 3, 53: 4, 103: 4, 104: 3, 152: 4}
const HEADING := "Follow the long hand"

var start := 0
var minutes: Array[int] = []
var legs: Array[String] = []
var elapsed := false
var _turn := 1.0
var _before := 0
var _after := 0


func prepare(card: int, n: Array[int], _text: String) -> void:
	start = n[0] * 60 + n[1]
	elapsed = card == 103
	match card:
		47:
			legs = ["Ride"]
			minutes = [n[2]]
		53:
			legs = ["Ride", "Walk"]
			minutes = [n[2], n[3]]
		103:
			legs = ["Beam"]
			minutes = [n[2] * 60 + n[3] - start]
		104:
			legs = ["Turn"]
			minutes = [n[2]]
		152:
			legs = ["Wait", "Turn"]
			minutes = [n[2], n[3]]


func _initial() -> Dictionary:
	return {"time": start, "military": false}


func _reset() -> Dictionary:
	return _initial()


func _end(leg: int) -> int:
	return start + minutes[0] + (minutes[1] if leg else 0)


func _leg() -> int:
	return int(legs.size() > 1 and state.time >= _end(0))


func _left() -> int:
	return _end(_leg()) - state.time


func complete() -> bool:
	return _left() == 0


func result() -> String:
	return "%d min" % (state.time - start) if elapsed else _time_string(state.time)


func _layout() -> void:
	first = "tick"
	spot(first, Rect2(994, 303, 377, 97), "Move on five minutes")
	spot("face", Rect2(21, 5, 420, 418), "Move the hands five minutes", false, false)
	var hour: int = 60 - state.time % 60
	if hour <= _left():
		spot("hour", Rect2(994, 202, 377, 80), "Jump to " + _time_string(state.time + hour))
	if complete():
		help = (
			"Check your minutes. Count five for each lit circle."
			if elapsed
			else "All the steps are lit. What time do the hands show?"
		)
	elif elapsed:
		help = "Stop at %s. How many five-minute jumps did that take?" % _time_string(_end(0))
	elif state.time > start and state.time % 60 == 0:
		help = "New hour! The minutes start again at 00. Keep counting."
	elif _leg() and state.time == _end(0):
		help = "%s finished at %s. Now add the %s." % [legs[0], _time_string(state.time), legs[1].to_lower()]
	elif hour <= _left():
		help = "%d minutes to the next hour. Try five at a time." % hour
	else:
		help = "Tap the clock to move five minutes. Watch both hands."


func _press(id: String, _at: Vector2) -> String:
	if complete():
		note = "Trip complete. Try your answer or undo a step."
		return "click"
	var amount: int = 60 - state.time % 60 if id == "hour" else 5
	if amount > _left():
		note = "This part ends before the hour. Try +5 minutes."
		return "click"
	_before = state.time
	state.time += amount
	_after = state.time
	if not reduced:
		_turn = 0.0
		set_process(true)
	return "trade" if complete() or state.time % 60 == 0 else "place"


func _process(delta: float) -> void:
	super(delta)
	if _turn < 1:
		_turn = minf(1, _turn + delta * 3.8)
		queue_redraw()
		set_process(true)


func _paint() -> void:
	var t: int = state.time
	if _turn < 1 and _after == t:
		t = roundi(lerpf(_before, _after, _turn))
	_dial(t)
	if t > start:
		var a := TAU * (start % 60) / 60.0 - PI / 2
		draw_arc(CENTRE, 199, a, a + TAU * (t - start) / 60.0, 120, MINT, 6, true)
		token(CENTRE + Vector2.RIGHT.rotated(a) * 199, 7, MINT)
	panel(Rect2(467, 6, 482, 416), WELL, TRIM, 24)
	words("Start", Rect2(481, 18, 194, 44), 30, ICE, BOLD)
	words("Now", Rect2(741, 18, 194, 44), 30, GOLD, BOLD)
	words(_time_string(start), Rect2(481, 56, 194, 89), 65)
	icon("ArrowRight", Rect2(684, 76, 48, 48), SKY)
	words(_time_string(state.time), Rect2(741, 56, 194, 89), 65, GOLD)
	for i in legs.size():
		var from := start if i == 0 else _end(0)
		var taken := clampi(state.time - from, 0, minutes[i])
		var y := 158 + 124 * i
		var hue := MINT if i == 0 else VIOLET
		panel(Rect2(483, y, 450, 113), DECK, hue.darkened(0.35), 16)
		words(legs[i], Rect2(504, y + 6, 115, 49), 32, hue, TITLE, HORIZONTAL_ALIGNMENT_LEFT)
		var total := "%d of %d min" % [taken, minutes[i]]
		if elapsed:
			total = "Stop at " + _time_string(_end(0))
		words(total, Rect2(620, y + 6, 291, 49), 31, WHITE, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		var count := roundi(minutes[i] / 5.0)
		var gap := minf(48, 412.0 / count)
		for j in count:
			var p := Vector2(504 + gap * (j + 0.5), y + 78)
			# The endpoint is unknown on elapsed jobs, so reveal only the moves made.
			if taken >= (j + 1) * 5:
				token(p, 14, hue)
			elif not elapsed:
				draw_circle(p, 13, ICE, false, 2, true)
	if legs.size() == 1:
		var stamp := "+ %d min" % (state.time - start)
		words(stamp, Rect2(480, 284, 456, 111), 67, MINT)
	panel(Rect2(974, 6, 419, 416), DECK, TRIM, 24)
	var line := "Each circle" if legs.size() == 1 else "Time so far"
	var message := "5 minutes" if legs.size() == 1 else "+ %d min" % (state.time - start)
	if complete():
		line = "Time taken" if elapsed else "Finish time"
		message = result()
	words(line, Rect2(996, 21, 374, 54), 34, ICE, BOLD)
	words(message, Rect2(996, 68, 374, 113), 63, MINT if complete() else GOLD)
	var hour: int = 60 - state.time % 60
	if hour <= _left():
		key("hour", "To " + _time_string(state.time + hour), SEA, 33, "Clock")
	else:
		var check := "1 hour = 60 min" if not elapsed else "Count in fives"
		if complete() and legs.size() > 1:
			check = "%d + %d = %d min" % [minutes[0], minutes[1], state.time - start]
		words(check, Rect2(995, 202, 375, 80), 32, ICE, BOLD)
	key(first, "+ 5 min", OFF if complete() else BLUE, 43, "ArrowRight")
