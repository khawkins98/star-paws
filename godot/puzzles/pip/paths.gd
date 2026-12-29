extends "res://workbench/instrument.gd"
## Follow the quantities in the story. The same forward control can trace a
## journey, visit a counting mark, measure the next piece or fill one strip.

const CARDS := {52: 3, 85: 4, 96: 4, 99: 4, 156: 3}
const HEADING := "Build it step by step"
const TRIP := 52
const KNOTS := 85
const STRIPS := 96
const ROPE := 99
const MOTHS := 156
const LEGS := ["Wait", "Ride", "Walk"]
const TINTS := [SKY, GOLD, MINT]
const RULER_START := 55.0
const CM := 4.26
const LEDGE := Rect2(25, 328, 914, 76)

var job := 0
var facts: Array[int] = []
var parts := ""
var _caption := ""
var _status := ""
var _value := ""
var _prompt := ""
var _picture := ""


func prepare(card: int, n: Array[int], text: String) -> void:
	job = card
	facts = n
	if job == STRIPS:
		parts = text.get_slice("strips of ", 1).get_slice(",", 0)


func _initial() -> Dictionary:
	return {"step": 0, "picked": [], "check": false, "extra": 0}


func _time_taken() -> int:
	var minutes := 0
	for i in state.step:
		minutes += facts[i]
	return minutes


func _jump() -> int:
	return facts[1] - facts[0]


func _mark(i: int) -> int:
	# Leave the last knot as an independent check on the missing mark.
	if i == 3:
		return facts[2] + _jump()
	return facts[3] if i == 4 else facts[i]


func _length() -> int:
	return facts[3] + state.extra


func complete() -> bool:
	match job:
		TRIP:
			return state.step == 3
		KNOTS, MOTHS:
			return state.step == 2 + _jump()
		STRIPS:
			return state.picked.size() == facts[0]
		ROPE:
			return state.step > 0 and state.extra == facts[1]
	return false


func result() -> String:
	if not complete():
		return ""
	match job:
		TRIP:
			return "%d min" % _time_taken()
		KNOTS, MOTHS:
			return str(_mark(3))
		STRIPS:
			return "%d × %d" % [facts[0], facts[1]]
		ROPE:
			return "%d cm" % _length()
	return ""


func _layout() -> void:
	first = "next"
	match job:
		TRIP:
			_plan_trip()
		KNOTS, MOTHS:
			_plan_jumps()
		STRIPS:
			_plan_strips()
		ROPE:
			_plan_rope()
	if complete():
		_caption = "Show steps" if state.check else "Check it"
		_picture = "ListRestart" if state.check else "CircleCheck"
	spot(first, Rect2(995, 305, 376, 93), _caption)
	accessibility_live = AccessibilityServer.LIVE_POLITE
	accessibility_description = "%s. %s. %s. %s" % [_status, _value, _prompt, note if note else help]


func _press(id: String, _at: Vector2) -> String:
	if job == STRIPS and id != first:
		var strip := int(id[-1])
		if strip in state.picked:
			state.picked.erase(strip)
			state.check = false
			return "undo"
		state.picked.append(strip)
	elif complete():
		state.check = not state.check
		return "click"
	elif job == ROPE:
		if state.step == 0:
			state.step = 1
		else:
			state.extra += clampi(facts[1] - state.extra, -10, 10)
	elif job == STRIPS:
		for i in facts[0]:
			if i not in state.picked:
				state.picked.append(i)
				break
	elif job == TRIP and id != first and int(id[-1]) != state.step:
		note = (
			"That part is on the line. Undo to take it back."
			if int(id[-1]) < state.step
			else "Follow the trip in order. Try %s next." % LEGS[state.step]
		)
		return "click"
	else:
		state.step += 1
	return "trade" if complete() else "place"


func _paint() -> void:
	panel(Rect2(7, 6, 950, 416), WELL, TRIM, 24)
	panel(Rect2(974, 6, 419, 416), DECK, TRIM, 24)
	match job:
		TRIP:
			_draw_trip()
		KNOTS, MOTHS:
			_draw_jumps()
		STRIPS:
			_draw_strips()
		ROPE:
			_draw_rope()
	var measuring := _measuring()
	var value := "%d cm" % (facts[3] + _extension(live)) if measuring else _value
	var prompt := _prompt
	if measuring:
		prompt = "Fits!" if _extension(live) == facts[1] else "Pull the green end"
	words("Length" if measuring else _status, Rect2(995, 20, 376, 63), 36, ICE, BOLD)
	words(value, Rect2(995, 74, 376, 112), 69, MINT if complete() and not measuring else GOLD)
	panel(Rect2(995, 195, 376, 89), WELL, TRIM, 18)
	words(prompt, Rect2(1011, 197, 344, 83), 35, WHITE, BOLD)
	if measuring:
		key(first, "Let go to set", OFF, 37, "Hand")
	else:
		key(first, _caption, SEA if complete() else BLUE, 37, _picture)


func _line(text: String, hue := WHITE) -> void:
	panel(LEDGE, DECK, TRIM, 18)
	words(text, LEDGE.grow(-8), 38, hue)


# Each centimetre and each minute have a common scale across all variants.
# The scale is deliberately longer than the unknown total.
func _scale(units: int, major: int, stride: float, left: float, y: float, upto: int) -> void:
	var right := left + units * stride
	draw_line(Vector2(left, y), Vector2(right, y), ICE, 4)
	for i in units + 1:
		var big := i % major == 0
		var height := 24 if big else 15 if i % 5 == 0 else 8
		var x := left + i * stride
		var hue := WHITE if i <= upto else Color("94b6ed")
		draw_line(Vector2(x, y), Vector2(x, y + height), hue, 3 if big else 1.5)
		if big:
			words(str(i), Rect2(x - 34, y + 23, 68, 43), 28, hue, BOLD)


func _plan_trip() -> void:
	var step: int = state.step
	for i in 3:
		spot("leg%d" % i, Rect2(27 + 308 * i, 26, 293, 97), "%s %d minutes" % [LEGS[i], facts[i]])
	_status = "Whole trip" if complete() else "Time so far"
	_value = "%d min" % _time_taken()
	_picture = "ArrowRight"
	if complete():
		_prompt = "All 3 parts"
		if _time_taken() >= 60:
			var over := _time_taken() - 60
			_prompt = "1 hour + %d min" % over if over else "1 hour"
		if state.check:
			_prompt = "%d min to walk" % facts[2]
			help = "The marker shows when the ride ends. We still need the walk."
		else:
			help = "Would the passengers reach the market if we skipped the walk?"
	else:
		_prompt = "%d min + %d min" % [_time_taken(), facts[step]]
		_caption = LEGS[step] + " %d min" % facts[step]
		help = [
			"Start at 0. Waiting counts towards the trip too.",
			"Start the ride where the wait ended. Which mark will it reach?",
			"Keep the ride and the wait. Count on one minute per little tick."
		][step]


func _draw_trip() -> void:
	const STRIDE := 13.0
	const ORIGIN := 54.0
	var elapsed := 0
	var terms := PackedStringArray()
	for i in 3:
		var id := "leg%d" % i
		var label := "%s %d min" % [LEGS[i], facts[i]]
		var fill := SEA if state.step > i else BLUE if state.step == i else OFF
		key(id, label, fill, 31, ["Clock", "Ticket", "Footprints"][i])
		var b := area(id)
		panel(Rect2(b.position.x + 19, b.end.y - 14, b.size.x - 38, 6), TINTS[i], Color.TRANSPARENT, 3)
		if state.step > i:
			var start := ORIGIN + elapsed * STRIDE
			var width := facts[i] * STRIDE
			var outline: bool = state.check and i == 2
			var bar := Rect2(start, 188, width, 41)
			panel(bar, DECK if outline else TINTS[i], MINT if outline else INK, 5)
			var glyph := Rect2(start + width * .5 - 16, 192, 32, 32)
			icon(["Clock", "Ticket", "Footprints"][i], glyph, MINT if outline else INK)
			elapsed += facts[i]
			terms.append(str(facts[i]))
	var marker := elapsed - facts[2] if state.check else elapsed
	_scale(65, 10, STRIDE, ORIGIN, 231, marker)
	var x := ORIGIN + STRIDE * marker
	draw_line(Vector2(x, 166), Vector2(x, 235), WHITE, 4)
	token(Vector2(x, 231), 7, GOLD)
	var badge := Rect2(clampf(x - 55, 14, 834), 132, 110, 47)
	panel(badge, GOLD, INK, 15)
	words("%d min" % marker, badge, 27, INK)
	if state.check:
		_line("%d − %d = %d min before the walk" % [elapsed, facts[2], elapsed - facts[2]], MINT)
	elif terms.size() < 2:
		_line("One small step on the line is one minute.", ICE)
	else:
		_line("%s = %d min" % [" + ".join(terms), elapsed])


func _plan_rope() -> void:
	var extra: int = facts[1]
	var left := facts[3] + extra - _length()
	_picture = "Ruler"
	_status = "Whole rope" if complete() else "Measured so far"
	_value = "1 m" if state.step == 0 else "%d cm" % _length()
	spot("rope", Rect2(15, 15, 934, 305), "Measure the next piece of rope", state.step > 0, false)
	if state.step == 0:
		_prompt = "1 m = ? cm"
		_caption = "Switch to cm"
		help = "Tap the rope. Its length stays the same when you change units."
	elif complete():
		_prompt = "1 m and %d cm" % extra
		help = "Can you find the metre mark where the extra piece starts?"
	elif left < 0:
		_prompt = "%d cm to take off" % -left
		_caption = "Trim %d cm" % mini(10, -left)
		help = "A little long. Pull it back until the extra piece is %d cm." % extra
	else:
		_prompt = "%d cm still to add" % left
		_caption = "Add %d cm" % mini(10, left)
		help = (
			"Pull the green end or count on in tens from the metre mark."
			if left >= 10
			else "Each tiny mark is 1 cm. Pull the green end or tap Add."
		)


func _measuring() -> bool:
	return dragging and hold == "rope" and area("rope").grow(16).has_point(live)


func _extension(at: Vector2) -> int:
	# At desk size a single centimetre is only three pixels. Give the
	# target notch a little grip and show the snapped position before release.
	var distance := clampi(roundi((at.x - RULER_START) / CM) - facts[3], 0, 100)
	return facts[1] if absi(distance - facts[1]) <= 2 else distance


func _drop(id: String, at: Vector2) -> String:
	if id != "rope" or not area(id).grow(16).has_point(at):
		return ""
	state.extra = _extension(at)
	state.check = false
	return "trade" if complete() else "place"


func _draw_rope() -> void:
	const ORIGIN := RULER_START
	const STRIDE := CM
	var end := ORIGIN + 100 * STRIDE
	var moving := _measuring()
	var extra: int = _extension(live) if moving else state.extra
	var length := facts[3] + extra
	var last := ORIGIN + length * STRIDE
	var y := 164.0
	draw_line(Vector2(ORIGIN, 100), Vector2(last, 100), ICE, 4)
	for x: float in [ORIGIN, end, last]:
		draw_line(Vector2(x, 89), Vector2(x, 132), ICE, 4)
	words("1 metre", Rect2(ORIGIN, 21, end - ORIGIN, 76), 39, SKY)
	if extra:
		var bracket := Rect2(end + 10, 21, 265, 76)
		words("+ %d cm" % extra, bracket, 36, GOLD, TITLE, HORIZONTAL_ALIGNMENT_LEFT)
	_strand(ORIGIN, end, y, SKY)
	if extra:
		_strand(end, last, y, GOLD)
	draw_line(Vector2(end, y - 36), Vector2(end, y + 36), WHITE, 4)
	token(Vector2(last, y), 20, MINT)
	icon("Move" if state.step else "Hand", Rect2(last - 14, y - 14, 28, 28), INK)
	if state.step:
		_scale(200, 20, STRIDE, ORIGIN, 204, length)
	else:
		_scale(2, 1, STRIDE * 100, ORIGIN, 204, 1)
	words("metres" if not state.step else "centimetres", Rect2(48, 271, 868, 44), 27, ICE, BOLD)
	if moving:
		_line("Extra piece   •   %d cm out of %d cm" % [extra, facts[1]], GOLD)
	elif not state.step:
		_line("One whole metre, then %d cm more" % facts[1], ICE)
	elif state.check:
		_line("%d cm − %d cm = 100 cm = 1 m" % [length, extra], MINT)
	elif extra:
		_line("100 cm + %d cm = %d cm" % [extra, length])
	else:
		_line("1 m = 100 cm", SKY)

func _strand(start: float, end: float, y: float, hue: Color) -> void:
	draw_rect(Rect2(start, y - 22, end - start, 44), hue.darkened(0.35))
	draw_rect(Rect2(start, y - 19, end - start, 34), hue)
	var x := start + 3
	while x + 12 < end:
		draw_line(Vector2(x, y + 17), Vector2(x + 11, y - 20), hue.darkened(.25), 5, true)
		x += CM * 4


# The first two jumps establish a pattern. Build the missing one a unit at
# a time. The end of the rope lets the player check one jump further on.
func _plan_jumps() -> void:
	var start := facts[2]
	var built := maxi(0, state.step - 2)
	_picture = "ArrowRight"
	spot("track", Rect2(27, 24, 910, 284), "Move along the marks", false, false)
	if complete():
		_status = "Missing knot" if job == KNOTS else "New total"
		_value = result()
		_prompt = "Jump of %d" % _jump()
		help = (
			"Check the last knot. Does one more jump reach %d?" % facts[3]
			if job == KNOTS
			else "Try taking the last group away. Does the counter go back to %d?" % start
		)
	elif state.step < 2:
		var step: int = state.step
		_status = "Find the jump" if step == 0 else "Same jump?"
		_value = "%d to %d" % [facts[step], facts[step + 1]]
		_prompt = "How many more?"
		_caption = "See the jump" if not step else "Next jump"
		help = (
			"Compare the first two marks. Count on from %d." % facts[0]
			if not step
			else "Look at the second gap. Does the same jump fit here?"
		)
	else:
		_status = "Count on"
		_value = str(start + built)
		_prompt = "%d of %d steps" % [built, _jump()]
		_caption = "Add 1"
		help = (
			"Tap once for each step between the knots. Stop after %d." % _jump()
			if job == KNOTS
			else "Tap to let the moths in one by one. A group has %d." % _jump()
		)


func _moth(at: Vector2, colour: Color) -> void:
	for offset in [-1, 1]:
		var edge := at + Vector2(6 * offset, -2)
		draw_circle(edge, 5.2, colour, true, -1, true)
		draw_circle(at + Vector2(4 * offset, 4), 3.8, colour, true, -1, true)
	draw_line(at + Vector2.UP * 5, at + Vector2.DOWN * 7, GOLD, 4, true)


func _draw_jumps() -> void:
	var stride := 768.0 / facts.size()
	var filled := clampi(state.step - 2, 0, _jump())
	var x := 98.0
	for i in facts.size():
		var seen: bool = state.step > i if i < 2 else complete() if i == 2 else state.check
		var amount := _jump() if seen else filled if i == 2 else 0
		var filling: bool = i == 2 and state.step >= 2
		var reverse: bool = job == MOTHS and i == 2 and state.check
		var shade := VIOLET if reverse else MINT if seen else GOLD
		var path := PackedVector2Array()
		# Six subdivisions per unit. A partly built jump covers only the
		# distance counted so far, even for an eight-moth group.
		for p in 6 * _jump() + 1:
			var u := p / (6.0 * _jump())
			path.append(Vector2(x + u * stride, 189 - 4 * u * (1 - u) * 86))
		draw_polyline(path, TRIM, 5, true)
		if amount > 0:
			draw_polyline(path.slice(0, 6 * amount + 1), shade, 6, true)
		if seen or filling:
			var middle := x + stride * .5
			var jump_label := ("−" if reverse else "+") + str(_jump())
			words(jump_label, Rect2(middle - 60, 27, 120, 71), 42, shade)
			_steps(x, stride, amount, reverse)
			if reverse:
				icon("ArrowLeft", Rect2(middle - 25, 115, 50, 50), VIOLET)
		else:
			draw_line(Vector2(x, 207), Vector2(x + stride, 207), TRIM, 4)
		x += stride
	for i in facts.size() + 1:
		x = 98 + stride * i
		var hidden := i == 3 and not complete()
		var value := "?" if hidden else str(_mark(i))
		var highlight: bool = i == 3 or state.check and i == (4 if job == KNOTS else 2)
		var colour := MINT if highlight and complete() else GOLD if highlight else WHITE
		draw_line(Vector2(x, 190), Vector2(x, 228), colour, 5, true)
		var pin := Rect2(x - 57, 238, 114, 66)
		panel(pin, DECK, colour if highlight else TRIM, 15, 3)
		words(value, pin, 42, colour)
	if state.check:
		if job == KNOTS:
			_line("%d + %d = %d   •   Last knot" % [_mark(3), _jump(), facts[3]], MINT)
		else:
			_line("%d − %d = %d   •   Back one group" % [_mark(3), _jump(), facts[2]], MINT)
	elif state.step == 0:
		var label := "Equal groups of moths arrive." if job == MOTHS else "Follow the marks to the right."
		_line(label, ICE)
	else:
		var from := mini(2, state.step - 1)
		var add := filled if from == 2 else _jump()
		_line("%d + %d = %d" % [facts[from], add, facts[from] + add])


func _steps(x: float, width: float, n: int, reverse: bool) -> void:
	var unit := width / _jump()
	for j in _jump():
		var at := Vector2(x + (j + .5) * unit, 207)
		var box := Rect2(at.x - unit / 2 + 2, 189, unit - 4, 36)
		panel(box, DECK, TRIM if j < n else ICE, 5, 1)
		if j < n:
			if job == MOTHS:
				_moth(at, VIOLET if reverse else SKY)
			else:
				token(at, 10, GOLD)


func _plan_strips() -> void:
	var n: int = state.picked.size()
	var width := minf(146, 898.0 / facts[0])
	var start := 482.0 - width * .5 * facts[0]
	for i in facts[0]:
		var tap := "Remove" if i in state.picked else "Count"
		var label := "%s strip %d with %d %s" % [tap, i + 1, facts[1], parts]
		spot("strip%d" % i, Rect2(start + i * width + 5, 65, width - 10, 248), label)
	_status = "Total %s" % parts if complete() else "Counted so far"
	_value = str(n * facts[1])
	_prompt = "%d of %d strips" % [n, facts[0]]
	_caption = "Fill one strip"
	_picture = "Plus"
	help = (
		"Check Bit’s sum. Does it count eight for every strip?"
		if complete()
		else "Tap any strip to count it. Tap it again to take the whole strip off."
	)


func _part(at: Vector2, on: bool) -> void:
	if not on:
		draw_circle(at, 10, TRIM, true, -1, true)
		draw_circle(at, 9, ICE, false, 2, true)
		return
	match parts:
		"rings":
			draw_circle(at, 9, GOLD, false, 5, true)
		"cogs":
			icon("Cog", Rect2(at - Vector2.ONE * 12, Vector2.ONE * 24), GOLD)
		"hooks":
			draw_line(at + Vector2(7, -10), at + Vector2(7, 3), GOLD, 4, true)
			draw_arc(at + Vector2(0, 3), 7, 0, PI, 12, GOLD, 4, true)
		"springs":
			for j in [-1, 0, 1]:
				draw_line(at + Vector2(-9, j * 7 + 2), at + Vector2(9, j * 7 - 2), GOLD, 4, true)
		"pins":
			draw_line(at + Vector2(0, -4), at + Vector2(0, 10), ICE, 4, true)
			token(at + Vector2(0, -4), 7, GOLD)
		"bolts":
			icon("Bolt", Rect2(at - Vector2.ONE * 12, Vector2.ONE * 24), GOLD)
		_:
			# Slanted paper clips stay distinct from the numerals alongside.
			var clip := PackedVector2Array()
			for p: Vector2 in [
				Vector2(-9, 2), Vector2(2, -9), Vector2(7, -9), Vector2(10, -6),
				Vector2(10, -2), Vector2(-1, 9), Vector2(-6, 9), Vector2(-8, 7),
				Vector2(-8, 4), Vector2(2, -6)
			]:
				clip.append(at + p)
			draw_polyline(clip, GOLD, 3, true)


func _draw_strips() -> void:
	var strip_label := "%d strips   •   %d %s on each" % [facts[0], facts[1], parts]
	words(strip_label, Rect2(35, 7, 888, 50), 32, ICE)
	for i in facts[0]:
		var picked: bool = i in state.picked
		var rect := area("strip%d" % i)
		panel(rect, SEA if picked else DECK, MINT if picked else TRIM, 17, 3)
		var x := rect.get_center().x
		draw_line(Vector2(rect.position.x + 8, 189), Vector2(rect.end.x - 8, 189), TRIM, 3)
		for j in facts[1]:
			_part(Vector2(x, 87 + j * 28 + (8 if j >= 4 else 0)), picked)
	var n: int = state.picked.size()
	if state.check:
		var guess := "Bit added %d + %d = %d." % [n, facts[1], n + facts[1]]
		_line("%s We need %s = %d." % [guess, result(), n * facts[1]])
	elif n == 1:
		_line("One strip has %d %s." % [facts[1], parts])
	elif n:
		var terms := PackedStringArray()
		for i in n:
			terms.append(str(facts[1]))
		var sum := "%s = %d" % [" + ".join(terms), n * facts[1]]
		if complete():
			_line("%s = %s" % [result(), sum], MINT)
		else:
			_line(sum)
	else:
		_line("How many times will we add %d?" % facts[1], ICE)
