extends "res://workbench/regroup.gd"
## Count the whole once, then look for the requested part. The original
## valve and lampshade keep the same pattern as the station diagram.
## Only the half job lets the player switch the lights on and off.

const CARDS := {93: 0, 95: 1, 141: 0}
const HEADING := "Build a fraction"
const HALF := 95
const SHADE := 141
const ROW := Rect2(52, 124, 864, 168)
const BRASS := Color("fb9946")
const DUSK := Color("204183")
const GLASS := Color("ffdc52")

var job := 0
var total := 0
var start_lit := 0
var part := ""
var _split := 0.0
var _wheel := 0.0
var _transfer := -1
var _top := false


func prepare(card: int, n: Array[int], _text: String) -> void:
	job = card
	total = n[0]
	start_lit = n[1]
	part = "panels" if job == SHADE else "sections" if job == HALF else "parts"


func _initial() -> Dictionary:
	return {"counted": [], "chosen": [0] if job == HALF else [], "compare": false}


func _whole() -> bool:
	return state.counted.size() == total


func _lit(i: int) -> bool:
	return i in state.chosen if job == HALF else i < start_lit


func _bright() -> int:
	return state.chosen.size() if job == HALF else start_lit


func complete() -> bool:
	if not _whole():
		return false
	if job == HALF:
		return 2 * _bright() == total
	return state.chosen.size() == (total - start_lit if job == SHADE else start_lit)


func result() -> String:
	return "%d/%d" % [state.chosen.size(), total] if complete() else ""


func advance_focus() -> void:
	# Move on during the whole-row count. On the second pass the player
	# decides which lights to mark, without a moving highlight as a clue.
	if not _whole():
		for i: int in state.counted:
			if spots["cell%d" % i].has_focus():
				focus_first()
				return


func _cell(i: int) -> Rect2:
	var step := ROW.size.x / total
	return Rect2(ROW.position.x + step * i + 5, ROW.position.y, step - 10, ROW.size.y)


func _description(i: int) -> String:
	var description := "%d. " % (i + 1) + ("Lit." if _lit(i) else "Dark.")
	if not _whole():
		return description + (" Counted." if i in state.counted else " Count this one.")
	if job == HALF:
		if i == 0:
			return description + " Bit’s first light."
		return description + (" Tap to darken." if _lit(i) else " Tap to light.")
	return description + (" Marked." if i in state.chosen else " Tap to mark.")


func _button() -> String:
	if complete():
		return "Back to row" if state.compare else "Compare"
	if not _whole():
		return "Count one"
	if job == HALF:
		return "Turn one off" if 2 * _bright() > total else "Turn one on"
	return "Mark one"


func _layout() -> void:
	if folding():
		fold_layout()
		return
	first = "assist"
	if complete():
		spot("assist", Rect2(993, 257, 377, 66), _button())
		spot("simplify", Rect2(993, 335, 377, 71), _fold_name())
	else:
		spot("assist", Rect2(993, 310, 377, 89), _button())
	if not complete():
		for i in total:
			var id := "cell%d" % i
			spot(id, _cell(i), _description(i), true)
			if first == "assist" and not _whole() and i not in state.counted:
				first = id
	if not _whole():
		help = "Count the whole row for the bottom number. You can drag."
	elif complete():
		if state.compare:
			help = (
				"Each sun has a moon! Can you see the two equal halves?"
				if job == HALF
				else "Why do both rows count for the bottom number?"
			)
		else:
			help = "Compare the sets or find another name for your fraction."
	elif job == SHADE:
		help = "The dark panels block light. Count those for the top number."
	elif job == HALF:
		if _bright() * 2 > total:
			help = "More lit than dark. How many do you need to switch off?"
		else:
			help = "Bit’s light counts as 1. Aim for as many suns as moons."
	else:
		help = "Only the lit parts count towards the top number."
	accessibility_live = AccessibilityServer.LIVE_POLITE
	accessibility_description = (
		_instruction().trim_suffix("!") + ". " + _progress() + ". " + (note if note else help)
	)
	if not _whole() or _top != complete() or state.compare:
		_transfer = -1
	if reduced or not complete():
		_split = float(state.compare)
		if reduced:
			_wheel = 0.0
	elif _split != float(state.compare):
		set_process(true)


func _press(id: String, _at: Vector2) -> String:
	if folding():
		return fold_press(id)
	if id == "simplify" and complete():
		_show_copy()
		return "trade"
	if complete():
		state.compare = not state.compare
		return "trade"
	if id == "assist":
		for i in total:
			if not _whole():
				if not i in state.counted:
					return _mark(i, i)
			elif job == HALF:
				if i > 0 and _lit(i) == (_bright() * 2 > total):
					return _mark(i, i)
			elif i not in state.chosen and _lit(i) == (job != SHADE):
				return _mark(i, i)
		return "click"
	var i := int(id[-1])
	return _mark(i, i)


func _fold_name() -> String:
	return "Simplify" if factor(state.chosen.size(), total) > 1 else "Split the pieces"


func _show_copy() -> void:
	var dark := job == SHADE
	start_fold(state.chosen.size(), total, "blue" if dark else "gold", "Back to lights", MIST if dark else GOLD)
	note = "The blue strip shows the dark panels together." if dark else "The gold strip shows the lights together."


func show_solution() -> void:
	# A solved example starts a new history without carrying over a missed tap.
	history.clear()
	state = _initial()
	_split = 0.0
	_wheel = 0.0
	_transfer = -1
	state.counted.assign(range(total))
	var number := total / 2 if job == HALF else start_lit
	state.chosen.assign(range(number, total) if job == SHADE else range(number))
	_show_copy()
	_sync()


func _target(at: Vector2) -> int:
	# Accept a fingertip finishing a little past the last pane of glass.
	if not ROW.grow(22).has_point(at):
		return -1
	return clampi(floori((at.x - ROW.position.x) * total / ROW.size.x), 0, total - 1)


func _drop(id: String, at: Vector2) -> String:
	var last := _target(at)
	return _mark(int(id[-1]), last) if last >= 0 else ""


func _ghost(id: String) -> void:
	var last := _target(live)
	if last < 0:
		return
	var source := int(id[-1])
	var direction := 1 if last >= source else -1
	var n: int = state.counted.size()
	for i in range(source, last + direction, direction):
		if _whole() and job != HALF and _lit(i) == (job == SHADE):
			break
		panel(_cell(i).grow(2), Color(MINT, .1), MINT, 18, 5)
		if not _whole() and i not in state.counted:
			n += 1
			_stamp(_cell(i), n)


# The action is chosen once at the start of the sweep. Crossing the last
# uncounted part must never also begin the second step of the problem.
func _mark(source: int, last: int) -> String:
	var counting := not _whole()
	var switch_on := source == 0 or not _lit(source)
	var direction := 1 if last >= source else -1
	var changed := -1
	for i in range(source, last + direction, direction):
		if counting:
			if not i in state.counted:
				state.counted.append(i)
				changed = i
		elif job == HALF:
			if not i or _lit(i) == switch_on:
				continue
			if switch_on:
				state.chosen.append(i)
			else:
				state.chosen.erase(i)
			changed = i
		elif _lit(i) == (job != SHADE):
			if not i in state.chosen:
				state.chosen.append(i)
				changed = i
		else:
			note = (
				"That one lets light through. Look for a dark panel."
				if job == SHADE
				else "That part is dark. Look for one that shines."
			)
			break
	if changed < 0:
		if note.is_empty():
			if job == HALF and not counting:
				note = "Bit’s light stays on. Try another section."
			else:
				note = "We counted this one already. Try an unmarked one."
		return "click"
	if complete():
		note = ""
	if not reduced:
		_transfer = -1
		if complete() or (counting and _whole()):
			_top = not counting
			_transfer = changed
		_wheel = 1.0
		set_process(true)
	return "trade" if complete() or (counting and _whole()) else "place"


func _process(delta: float) -> void:
	super(delta)
	var target := float(state.compare)
	if _split != target or _wheel > 0:
		_split = move_toward(_split, target, delta * 2.4) if not reduced else target
		_wheel = maxf(0, _wheel - delta * 1.85) if not reduced else 0.0
		set_process(true)
		queue_redraw()


func _instruction() -> String:
	if not _whole():
		return "Tap every %s once" % part.left(-1)
	if complete():
		if state.compare:
			return "Both rows make one whole"
		if job == HALF:
			return "%s is half the valve!" % result()
		return (
			"%s of the %s is %s"
			% [result(), "shade" if job == SHADE else "valve", "dark" if job == SHADE else "lit"]
		)
	if job == HALF:
		if _bright() * 2 > total:
			return "Tap a lit section to turn it off"
		return "Tap to light half the sections"
	return "Tap just the dark panels" if job == SHADE else "Tap just the lit parts"


func _progress() -> String:
	if not _whole():
		return "%d counted" % state.counted.size()
	if complete():
		return "%d lit + %d dark = %d %s" % [_bright(), total - _bright(), total, part]
	if job == HALF:
		return "%d lit      •      %d dark" % [_bright(), total - _bright()]
	return "%d in all      •      %d marked" % [total, state.chosen.size()]


func _compare_offset() -> float:
	# Centre both rows as one group so their first pair always lines up.
	var columns := maxi(_bright(), total - _bright())
	return (7 - columns) * 46


func _window_rect(i: int, column: int, t: float) -> Rect2:
	# Separate vertically before sliding sideways. Even midway through
	# sorting, no light should ever hide a second one.
	var cell := _cell(i)
	var stack := smoothstep(0, .45, t)
	var slide := smoothstep(.45, 1, t)
	var centre := cell.get_center()
	centre.y = lerpf(centre.y, 164 if _lit(i) else 256, stack)
	centre.x = lerpf(centre.x, _compare_offset() + 288 + 92 * column, slide)
	var dimensions := cell.size.lerp(Vector2(82, 82), stack)
	return Rect2(centre - dimensions * .5, dimensions)


func _paint() -> void:
	if folding():
		fold_paint()
		return
	panel(Rect2(7, 6, 953, 416), WELL, MINT if complete() else TRIM, 24)
	words(_instruction(), Rect2(85, 9, 798, 70), 40, MINT if complete() else WHITE)
	_machine()
	var lit := 0
	var dark := 0
	for i in total:
		var lit_now := _lit(i)
		_window(i, _window_rect(i, lit if lit_now else dark, _split), lit_now)
		if lit_now:
			lit += 1
		else:
			dark += 1
	if _split == 1:
		var left := _compare_offset() + 63
		words("%d lit" % lit, Rect2(left, 123, 166, 82), 37, GOLD)
		words("%d dark" % dark, Rect2(left, 215, 166, 82), 37, ICE)
	words(_progress(), Rect2(64, 340, 841, 73), 37, MINT if complete() else ICE)
	_meter()
	if _transfer >= 0 and _wheel > 0 and not reduced:
		_transfer_count()


func _transfer_count() -> void:
	# Send the last count to its place in the fraction. The number in the
	# meter changes immediately so a quick second tap never has to wait.
	var source := _cell(_transfer).get_center()
	var target := Vector2(1060, 129 if _top else 235)
	var t := smoothstep(0, 1, 1 - _wheel)
	var p := source.bezier_interpolate(source + Vector2.UP * 118, target + Vector2(-81, -20), target, t)
	# Fade before the meter, so the two digits never look like one number.
	var alpha := smoothstep(74, 129, p.distance_to(target))
	if alpha < 1:
		draw_circle(target, 42, Color(MINT, (1 - alpha) * _wheel), true, -1, true)
	var amount := str(state.chosen.size()) if _top else str(total)
	draw_circle(p, 40, Color(MINT, .24 * alpha), true, -1, true)
	draw_circle(p, 32, Color(INK, alpha), true, -1, true)
	draw_circle(p, 30, Color(MINT, alpha), false, 4, true)
	words(amount, Rect2(p - Vector2(29, 30), Vector2(58, 60)), 40, Color(WHITE, alpha))


func _machine() -> void:
	var colour := BRASS if job == SHADE else SKY
	var dark := Color("81402e") if job == SHADE else TRIM
	if job != SHADE:
		for x in [16, 916]:
			panel(Rect2(x, 160, 36, 96), BLUE, SKY, 9)
			panel(Rect2(x + 2, 170, 32, 16), SKY, Color.TRANSPARENT, 4)
			panel(Rect2(x + 2, 233, 32, 16), TRIM, Color.TRANSPARENT, 4)
	panel(Rect2(31, 98, 906, 223), dark, colour, 29, 4)
	panel(Rect2(55, 102, 858, 7), Color(colour, .38), Color.TRANSPARENT, 3)
	panel(Rect2(42, 110, 884, 199), INK, SHADOW, 23, 3)
	for x in [85, 883]:
		for y in [101, 316]:
			var centre := Vector2(x, y)
			draw_circle(centre, 10, dark, true, -1, true)
			draw_circle(centre, 7, ICE, true, -1, true)
			draw_line(centre - Vector2(3, 3), centre + Vector2(3, 3), INK, 3, true)
	if job == SHADE:
		for x in [55, 913]:
			draw_line(Vector2(x, 70), Vector2(x, 99), BRASS, 8)
			draw_circle(Vector2(x, 69), 13, GOLD, false, 6, true)
		icon("Lamp", Rect2(461, 298, 46, 46), GOLD)
	else:
		var centre := Vector2(484, 317)
		draw_circle(centre, 28, INK, true, -1, true)
		draw_circle(centre, 23, colour, false, 5, true)
		for i in 5:
			var outer := centre + Vector2.UP.rotated(TAU * (i + _wheel) / 5) * 24
			draw_line(centre, outer, colour, 5, true)
			draw_circle(outer, 5, WHITE, true, -1, true)
		token(centre, 9)


func _window(i: int, rect: Rect2, lit: bool) -> void:
	var metal := BRASS if lit else BLUE
	var hue := GLASS if lit else DUSK
	var ink := Color("71411f") if lit else ICE
	panel(rect, metal.darkened(.32), GOLD if lit else Color("598ddd"), 17, 3)
	var face := rect.grow_individual(-4, -4, -4, -11)
	panel(face, hue, Color.TRANSPARENT, 13)
	panel(
		Rect2(face.position, Vector2(face.size.x, face.size.y * .42)),
		Color(WHITE, .18 if lit else .07),
		Color.TRANSPARENT,
		12
	)
	var index: int = state.chosen.find(i) if _whole() else state.counted.find(i)
	var mark := index >= 0 and _split == 0
	var p := face.get_center()
	if mark or not complete():
		p.y -= 30
	var side := 52 if rect.size.y > 112 else 43
	icon("Sun" if lit else "Moon", Rect2(p - Vector2.ONE * side * .5, Vector2.ONE * side), ink)
	if mark:
		_stamp(rect, index + 1)
	elif not complete():
		draw_circle(Vector2(p.x, rect.end.y - 47), 24, Color(ink, .53), false, 3, true)


func _stamp(rect: Rect2, n: int) -> void:
	var centre := Vector2(rect.get_center().x, rect.end.y - 47)
	draw_circle(centre, 28, INK, true, -1, true)
	draw_circle(centre, 27, MINT, false, 4, true)
	words(str(n), Rect2(centre - Vector2(28, 29), Vector2(56, 58)), 36, WHITE)


func _meter() -> void:
	panel(Rect2(976, 6, 417, 416), WELL, TRIM, 24)
	var top := str(state.chosen.size()) if complete() or (job == HALF and _whole()) else "?"
	var bottom := str(total) if _whole() else "?"
	var name_top := ("Dark " if job == SHADE else "Lit ") + part
	var numeral := MINT if complete() else GOLD if _whole() and job != SHADE else ICE
	words("Your fraction" if complete() else "So far", Rect2(989, 15, 390, 59), 37)
	var h := 82 if complete() else 106
	panel(Rect2(995, 78, 375, h * 2), DECK, TRIM, 21)
	words(top, Rect2(1005, 76, 111, h), 70, numeral)
	words(bottom, Rect2(1005, 76 + h, 111, h), 70, MINT if _whole() else ICE)
	draw_line(Vector2(1013, 77 + h), Vector2(1108, 77 + h), WHITE, 6, true)
	words(name_top, Rect2(1130, 76, 223, h), 33, numeral, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	words(
		"All " + part,
		Rect2(1130, 76 + h, 223, h),
		33,
		MINT if _whole() else ICE,
		BOLD,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	key("assist", _button(), BLUE, 32, "Repeat" if complete() else "Hand")
	if complete():
		key("simplify", _fold_name(), SEA, 32, "Equal")
