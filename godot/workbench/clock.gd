extends "res://workbench/instrument.gd"
## Keep time unwrapped for the stopwatch. Only the two displays wrap at midnight.

const CENTRE := Vector2(231, 214)
const FACES := ["12", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11"]
const HOURS := [
	"twelve", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven"
]
const STEP := [60, 5, 1]
const UNITS := ["1 hour", "5 minutes", "1 minute"]

var _minutes := true
var _turns := 0.0
var _last := Vector2.UP


func _initial() -> Dictionary:
	return {"time": 610, "mark": 610, "military": false}


func _reset() -> Dictionary:
	return {"time": 0, "mark": 0, "military": false}


func _layout() -> void:
	first = "plus1"
	help = "Drag a hand. Tap an inside number for hours, outside for minutes."
	spot("dial", Rect2(21, 5, 420, 418), "Move the hands", true, false)
	spot("mode", Rect2(491, 319, 222, 82), "Switch between 12 and 24 hours")
	spot("ampm", Rect2(727, 319, 222, 82), "Switch am and pm")
	for i in 3:
		var y := 18 + 90 * i
		spot("minus%d" % i, Rect2(994, y, 92, 75), "Take away " + UNITS[i])
		spot("plus%d" % i, Rect2(1288, y, 92, 75), "Add " + UNITS[i])
	spot("mark", Rect2(994, 313, 386, 87), "Mark this time as the start")


func _time_string(t: int) -> String:
	var day_time := posmod(t, 1440)
	var hour := floori(day_time / 60.0)
	if state.military:
		return "%02d:%02d" % [hour, day_time % 60]
	return "%s:%02d" % [FACES[hour % 12], day_time % 60]


func _spoken(t: int) -> String:
	var m := posmod(t, 60)
	var hour := posmod(floori(t / 60.0), 12)
	if m == 0:
		return HOURS[hour] + " o’clock"
	if m == 30:
		return "half past " + HOURS[hour]
	var gap := mini(m, 60 - m)
	var amount := "%d minutes" % gap
	if gap == 1:
		amount = "one minute"
	if gap == 15:
		amount = "quarter"
	if m <= 30:
		return amount + " past " + HOURS[hour]
	return amount + " to " + HOURS[(hour + 1) % 12]


func _elapsed(delta_mins: int) -> String:
	if not delta_mins:
		return "Start time"
	var n := absi(delta_mins)
	var hours := floori(n / 60.0)
	var minutes := n % 60
	var text := "%d h " % hours if hours else ""
	if minutes:
		text += "%d min " % minutes
	return text + ("later" if delta_mins > 0 else "earlier")


func _press(id: String, at: Vector2) -> String:
	match id:
		"dial":
			var v := at - CENTRE
			if v.length() <= 30 or v.length() > 213:
				return ""
			var fraction := Vector2.UP.angle_to(v) / TAU
			if v.length() >= 139:
				state.time += posmod(roundi(fraction * 60), 60) - posmod(state.time, 60)
			else:
				var hour := posmod(roundi(fraction * 12), 12)
				state.time += 60 * (hour - posmod(floori(state.time / 60.0), 12))
		"ampm":
			state.time += 720 if posmod(state.time, 1440) < 720 else -720
		"mode":
			state.military = not state.military
			return "click"
		"mark":
			state.mark = state.time
			note = "Move the hands to see how much time passes."
		_:
			state.time += STEP[int(id[-1])] * (1 if id.begins_with("plus") else -1)
	return "place"


func _direction(t: int, minutes: bool) -> Vector2:
	var period := 60 if minutes else 720
	return Vector2.UP.rotated(TAU * posmod(t, period) / float(period))


func _start(_id: String) -> void:
	_last = origin - CENTRE
	_turns = 0.0
	var from_long := _last.distance_to(
		Geometry2D.get_closest_point_to_segment(_last, Vector2.ZERO, _direction(state.time, true) * 152)
	)
	var from_short := _last.distance_to(
		Geometry2D.get_closest_point_to_segment(_last, Vector2.ZERO, _direction(state.time, false) * 98)
	)
	# Even when the hands overlap, their two ends remain individually draggable.
	if minf(from_long, from_short) < 22:
		_minutes = from_long < from_short - 2 or _last.length() > 112
	else:
		_minutes = _last.length() >= 139


func _slide(_id: String) -> void:
	var v := live - CENTRE
	if v.length() > 26:
		_turns += _last.angle_to(v) / TAU
		_last = v


func _preview() -> int:
	return state.time + (roundi(_turns * 60) if _minutes else 60 * roundi(_turns * 12))


func _drop(_id: String, at: Vector2) -> String:
	if at.distance_to(CENTRE) > 267:
		return ""
	state.time = _preview()
	return "place"


func _paint() -> void:
	var t: int = _preview() if dragging else state.time
	_dial(t)
	panel(Rect2(467, 6, 506, 416), WELL, TRIM, 24)
	var ampm := "am" if posmod(t, 1440) < 720 else "pm"
	panel(Rect2(486, 23, 469, 183), INK, TRIM, 19)
	words(_time_string(t), Rect2(500, 24, 440 if state.military else 367, 124), 115, WHITE)
	if not state.military:
		words(ampm, Rect2(859, 56, 83, 73), 45, ICE)
	words(_spoken(t), Rect2(503, 144, 433, 54), 33, GOLD, BOLD)
	var stamp := _time_string(state.mark)
	if not state.military:
		stamp += " am" if posmod(state.mark, 1440) < 720 else " pm"
	words("From " + stamp, Rect2(490, 209, 458, 42), 25, ICE, BOLD)
	words(_elapsed(t - state.mark), Rect2(490, 247, 458, 54), 39, MINT)
	key("mode", "Show 12 h" if state.military else "Show 24 h", PURPLE)
	key("ampm", "Switch to " + ("pm" if ampm == "am" else "am"), BLUE)
	panel(Rect2(982, 6, 411, 416), DECK, TRIM, 24)
	for i in 3:
		key("minus%d" % i, "", OFF, 28, "Minus")
		key("plus%d" % i, "", BLUE, 28, "Plus")
		words(UNITS[i], Rect2(1096, 16 + 90 * i, 182, 75), 33, GOLD if i == 0 else SKY)
	key("mark", "Set start time", SEA, 32, "Flag")


func _dial(t: int) -> void:
	draw_circle(CENTRE + Vector2.DOWN * 3, 210, SHADOW, true, -1, true)
	draw_circle(CENTRE, 209, BLUE, true, -1, true)
	draw_circle(CENTRE, 205, SKY, false, 3, true)
	draw_circle(CENTRE, 200, WELL, true, -1, true)
	draw_circle(CENTRE, 139, DECK, true, -1, true)
	draw_circle(CENTRE, 95, WELL, true, -1, true)
	draw_arc(CENTRE, 201, -2.8, -1.2, 64, Color(WHITE, 0.45), 3, true)
	for i in 60:
		var v := Vector2.UP.rotated(TAU * i / 60.0)
		var numbered := i % 5 == 0
		draw_line(
			CENTRE + v * (141 if numbered else 147),
			CENTRE + v * 157,
			WHITE if numbered else ICE,
			4 if numbered else 2,
			true
		)
		if numbered:
			words("%02d" % i, Rect2(CENTRE + v * 179 - Vector2(22, 18), Vector2(44, 36)), 24, SKY)
	var short := _direction(t, false)
	var long := _direction(t, true)
	_hand(long, 151, SKY, 8)
	# Hour numerals always stay readable, including when both hands point at twelve.
	for index in 12:
		var v := Vector2.UP.rotated(TAU * index / 12)
		var pos := CENTRE + v * 118
		var text: String = FACES[index]
		if absf(v.angle_to(long)) < 0.26:
			var baseline := pos + Vector2(-24, (TITLE.get_ascent(35) - TITLE.get_descent(35)) / 2)
			draw_string_outline(TITLE, baseline.round(), text, HORIZONTAL_ALIGNMENT_CENTER, 49, 35, 7, INK)
		words(text, Rect2(pos - Vector2(24, 24), Vector2(48, 48)), 35, GOLD)
	_hand(short, 90, GOLD, 12)
	draw_circle(CENTRE, 19, INK, true, -1, true)
	token(CENTRE, 13, WHITE)
	if dragging:
		var pos := CENTRE + (long * 148 if _minutes else short * 91)
		draw_arc(pos, 21, 0, TAU, 48, WHITE, 3, true)


func _hand(v: Vector2, length: float, hue: Color, width: float) -> void:
	var tip := CENTRE + v * length
	var p := CENTRE - v * 23
	draw_line(p, tip, INK, width + 6, true)
	draw_line(p, tip, hue, width, true)
	draw_circle(tip, width + 2, INK, true, -1, true)
	token(tip, width, hue)
