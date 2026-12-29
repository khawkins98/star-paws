extends "res://workbench/instrument.gd"
## Keep every ticket where the child last saw it. The station still owns
## the sorting, including any pieces already placed before requesting help.

const CARDS := {
	5: 0, 14: 0, 23: 0, 29: 0, 37: 0, 46: 0, 49: 0, 83: 0, 88: 0, 97: 0, 100: 0, 146: 0
}
const HEADING := "Compare side by side"
const Dial := preload("res://puzzles/model.gd")
const Blocks := preload("res://workbench/blocks.gd")
const PLACE := [100, 10, 1]
const FIRST := "step"
const JUMP := "all"
const GAP := Color("ff94ce")

enum Kind { PODS, PLACE_VALUE, PRODUCT, TRAINS, LENGTH }


class Ticket:
	var label: String
	var value: int
	var rows := 0
	var each := 0
	var extra := 0
	var metres := false

	func _init(text: String) -> void:
		label = text


var kind: Kind
var job := 0
var tags: Array[Ticket] = []
var unit := ""
var last := 0
var rows := 0
var whole_metres := 0
var first_hour := 0
var _headline := ""
var _main_action := ""
var _symbol := ""
var _prior := -1
var _motion := 1.0


func prepare_order(card: int, question: Dictionary, order: Array[int]) -> void:
	job = card
	match card:
		5, 14, 23:
			kind = Kind.PODS
			unit = "cells"
		29, 83:
			kind = Kind.PLACE_VALUE
		37, 88, 97:
			kind = Kind.PRODUCT
			unit = {37: "treats", 88: "shells", 97: "cogs"}[card]
		46:
			kind = Kind.TRAINS
			first_hour = 24
		49, 100, 146:
			kind = Kind.LENGTH
	# All maths comes from visible ticket quantities, never the answer order.
	for i in order:
		var ticket := Ticket.new(question.choices[i])
		tags.append(ticket)
		match kind:
			Kind.PLACE_VALUE:
				ticket.value = int(ticket.label)
				last = ticket.label.length() - 1
			Kind.TRAINS:
				var clock := ticket.label.split(":")
				first_hour = mini(first_hour, int(clock[0]))
				ticket.value = 60 * int(clock[0]) + int(clock[1])
				last = 2
			Kind.LENGTH:
				var parts := ticket.label.split(" ")
				ticket.metres = parts[1] == "m"
				if ticket.metres:
					whole_metres = int(parts[0])
					last = whole_metres
				ticket.value = int(parts[0]) * (100 if ticket.metres else 1)
			Kind.PODS:
				ticket.each = String(question.text).to_int()
				ticket.value = int(ticket.label)
				ticket.rows = ticket.value / ticket.each
				rows = maxi(rows, ticket.rows)
				last = rows
			Kind.PRODUCT:
				var factors := ticket.label.split(" ")
				ticket.rows = int(factors[0])
				ticket.each = int(factors[2])
				ticket.extra = int(factors[4]) if factors.size() > 3 else 0
				ticket.value = ticket.rows * ticket.each + ticket.extra
				rows = maxi(rows, ticket.rows)
				last = rows + int(job == 97)


func _initial() -> Dictionary:
	return {"step": 0, "compare": false, "pair": []}


func complete() -> bool:
	return state.step == last


func _ready() -> void:
	super()
	if kind == Kind.TRAINS:
		for i in tags.size():
			var clock := Dial.new()
			clock.mouse_filter = MOUSE_FILTER_IGNORE
			clock.size = Vector2(230, 230)
			clock.scale = Vector2.ONE * 158.0 / 230.0
			clock.position = Vector2(_ticket(i).position.x + 14, 104)
			add_child(clock)
			var value := tags[i].value
			clock.show_model({"kind": "clock", "hour": value / 60, "minute": value % 60})
			clock.help = true


func _ticket(i: int) -> Rect2:
	var span := 1400.0 / tags.size()
	return Rect2(7 + span * i, 93, span - 14, 180 if kind == Kind.TRAINS else 331)


func _layout() -> void:
	first = FIRST
	match kind:
		Kind.PODS, Kind.PRODUCT:
			_load_tip()
		Kind.PLACE_VALUE:
			_place_tip()
		Kind.TRAINS:
			_train_tip()
		Kind.LENGTH:
			_tape_tip()
	spot(FIRST, Rect2(1039, 6, 354, 72), _main_action)
	if kind in [Kind.PODS, Kind.PRODUCT] and rows - state.step > 1:
		spot(JUMP, Rect2(785, 6, 236, 72), "Fill all rows")
	accessibility_live = AccessibilityServer.LIVE_POLITE
	var reports := PackedStringArray()
	for i in tags.size():
		var tag := tags[i]
		var description := tag.label
		match kind:
			Kind.PODS, Kind.PRODUCT:
				description += ". " + _load_total(tag)
			Kind.LENGTH:
				description += ". " + _tape_total(tag)
			Kind.TRAINS:
				description += ". " + _train_total(tag)
			Kind.PLACE_VALUE:
				description += ". " + _digit_caption(tag)
		reports.append(description)
		if complete():
			var action := "Take out of comparison. " if i in state.pair else "Compare. "
			spot("ticket%d" % i, _ticket(i), action + description)
		else:
			# A tap on the picture is equivalent to the main button. One
			# keyboard target still operates the whole row of pictures.
			spot("picture%d" % i, _ticket(i), _main_action, false, false)
	if complete():
		if state.pair.size() == 1:
			help = "Pick another card to compare with %s." % tags[state.pair[0]].label
			first = "ticket%d" % ((state.pair[0] + 1) % tags.size())
		elif state.pair.size() == 2:
			_compare_pair()
	accessibility_description = ". ".join([_headline, ". ".join(reports), help])


func _press(id: String, _at: Vector2) -> String:
	_prior = state.step
	if id.begins_with("ticket"):
		var index := int(id[-1])
		if index in state.pair:
			state.pair.erase(index)
			return "undo"
		if state.pair.size() == 2:
			state.pair.pop_front()
		state.pair.append(index)
		return "place"
	if complete():
		if kind == Kind.PODS:
			state = _initial()
			return "undo"
		state.compare = not state.compare
		if kind == Kind.TRAINS:
			state.pair.clear()
	elif id == JUMP:
		state.step = rows
	else:
		state.step += 1
	if not reduced:
		_motion = 0.0
		set_process(true)
	return "trade" if complete() else "place"


func _progress() -> float:
	if reduced or state.step <= _prior:
		return 1.0
	return smoothstep(0, 1, _motion)


func _process(delta: float) -> void:
	super(delta)
	if _motion < 1:
		_motion = 1.0 if reduced else minf(_motion + delta * 2.4, 1)
		queue_redraw()
		set_process(true)


func _paint() -> void:
	var fast := JUMP in _valid
	var width := 760 if fast else 1014
	panel(Rect2(7, 6, width, 72), DECK, TRIM, 20)
	icon(_symbol, Rect2(26, 19, 46, 46), MINT if complete() else SKY)
	var zoom: bool = kind == Kind.LENGTH and state.pair.size() == 2
	var available := 440 if zoom else width - 94
	words(_headline, Rect2(90, 6, available, 72), 34, WHITE, TITLE, HORIZONTAL_ALIGNMENT_LEFT)
	if zoom:
		_zoom()
	if fast:
		key(JUMP, "Fill all rows", OFF, 29)
	key(FIRST, _main_action, SEA if complete() else BLUE, 32, "Repeat" if complete() else "Hand")
	for i in tags.size():
		var card := _ticket(i)
		var x := card.get_center().x
		var selected: bool = i in state.pair
		panel(card, DECK if selected else WELL, MINT if complete() else TRIM, 24)
		if selected:
			panel(card, Color.TRANSPARENT, GOLD, 24, 5)
			icon("Eye", Rect2(card.end.x - 49, 103, 34, 34), GOLD)
		match kind:
			Kind.PLACE_VALUE:
				_place(tags[i], x)
			Kind.TRAINS:
				_train(i, x)
			Kind.LENGTH:
				_tape(tags[i], x)
			Kind.PODS, Kind.PRODUCT:
				_load(tags[i], x)
	if kind == Kind.TRAINS:
		_rail()


func _total_plate(x: float, copy: String, done: bool) -> void:
	var w := 299 if tags.size() == 4 else 397
	var r := Rect2(x - w * .5, 358, w, 53)
	panel(r, Color("104369") if done else DECK, SEA if done else TRIM, 16)
	words(copy, r.grow(-3), 34, MINT if done else ICE)


# A comparison always concerns the two cards the player picked. It never
# rearranges any card or places it into the station's answer row.
func _compare_pair() -> void:
	var a := tags[state.pair[0]]
	var b := tags[state.pair[1]]
	var small := a if a.value < b.value else b
	var big := b if a.value < b.value else a
	var gap := big.value - small.value
	match kind:
		Kind.PODS:
			var pods := big.rows - small.rows
			_headline = "%d + %d = %d cells" % [small.value, gap, big.value]
			help = "Count the extra pods. Each one adds %d cells." % small.each
			if pods == 1:
				help = "Just one pod apart. How many cells are in that pod?"
		Kind.PRODUCT:
			_headline = "%d + %d = %d %s" % [small.value, gap, big.value, unit]
			help = (
				"Match up the two sets. How many pieces have no partner?"
				if state.compare
				else "Try rows of ten. Will the difference still be %d?" % gap
			)
		Kind.LENGTH:
			_headline = "%d cm + %d cm = %d cm" % [small.value, gap, big.value]
			help = "The pink gap is magnified. Each little step is 1 cm."
		Kind.TRAINS:
			_headline = "From %s to %s is %d min." % [small.label, big.label, gap]
			help = "Count %d jumps of 5 minutes along the line." % (gap / 5)
			if gap == 5:
				help = "The two times are one jump apart. Each jump is 5 minutes."
		Kind.PLACE_VALUE:
			var col := _deciding_place()
			_headline = "Compare the %s in %d and %d." % [
				Blocks.NAMES[col].to_lower(), small.value, big.value
			]
			help = (
				"Start with the first digit. Which one is smaller?"
				if col == 2 - last
				else "Earlier digits match. Which digit is smaller here?"
			)


func _deciding_place() -> int:
	for col in range(2 - last, 3):
		if _digit(tags[state.pair[0]], col) != _digit(tags[state.pair[1]], col):
			return col
	return 2


func _partner_value(tag: Ticket) -> int:
	# Return this ticket's own value unless comparing two distinct cards.
	if state.pair.size() == 2:
		var a := tags[state.pair[0]]
		var b := tags[state.pair[1]]
		if tag == a:
			return b.value
		if tag == b:
			return a.value
	return tag.value


# ---- Equal groups and the loose cogs ------------------------------------------

func _load_tip() -> void:
	_symbol = "BatteryCharging" if kind == Kind.PODS else "Cog" if job == 97 else "Box"
	if complete():
		if kind == Kind.PODS:
			_headline = "One more pod gives %d more cells." % tags[0].each
			_main_action = "Count again"
			help = "Tap two cards. How many pods apart are they?"
		else:
			_headline = "Same totals, new rows of ten" if state.compare else "How do the totals compare?"
			_main_action = "Original groups" if state.compare else "Line up in tens"
			help = (
				"A full row holds ten. Tap two cards to compare."
				if state.compare
				else "Tap two cards to compare, or line them up in tens."
			)
	elif state.step == rows:
		_headline = "Each tag gets its loose cogs just once."
		_main_action = "Add loose cogs"
		help = "The rows are full. Add the number after + to each tag that has one."
	elif kind == Kind.PODS:
		_headline = "Each row is one pod."
		_main_action = "+ %d cells" % tags[0].each
		help = "Charge one pod on each card. Say the next total before you tap."
	else:
		_headline = "One group fills one row."
		_main_action = "Fill one row"
		help = "The first number tells us how many rows. How many in each row?"


func _loaded(tag: Ticket) -> int:
	return mini(state.step, tag.rows) * tag.each + (tag.extra if complete() else 0)


func _full(tag: Ticket) -> bool:
	return state.step >= tag.rows and (not tag.extra or complete())


func _load_total(tag: Ticket) -> String:
	var n := _loaded(tag)
	if _full(tag):
		return "%d %s" % [n, unit]
	if tag.extra and state.step >= tag.rows:
		return "%d + %d loose" % [n, tag.extra]
	if not n:
		return "%d rows of %d" % [tag.rows, tag.each] if tag.rows > 1 else "1 row of %d" % tag.each
	return "%d so far" % n


func _load(tag: Ticket, x: float) -> void:
	words(tag.label, Rect2(x - 151, 94, 302, 58), 43)
	var tens: bool = state.compare
	var slots := 3 if tens else rows + int(job == 97)
	var pitch := minf(61, 198.0 / slots)
	var step := minf(36, pitch - 5)
	var radius := step * .40
	var filled := _loaded(tag)
	var match_end := _partner_value(tag) if tens or kind == Kind.PODS else tag.value
	var top := 251 - (slots - 1) * pitch * .5
	var cols := 10 if tens else tag.each
	var shelf := ceili(float(tag.value) / 10) if tens else tag.rows
	for row in shelf:
		var y := top + row * pitch
		var edge := SEA if row * cols < filled else TRIM
		var start := x - step * cols * .5
		panel(
			Rect2(start - 7, y - pitch * .45, step * cols + 14, pitch * .90),
			DECK if row * cols < filled else INK, edge, 9
		)
		for col in cols:
			var p := Vector2(start + step * (col + .5), y)
			var index := row * cols + col
			if index < filled:
				var grow := 1.0 if tens or row < _prior else lerpf(.55, 1, _progress())
				token(p, radius * grow, GOLD if index < tag.each * tag.rows else SKY)
				if index >= match_end:
					draw_circle(p, radius + 1.7, GAP, false, 2.8, true)
			else:
				draw_circle(p, radius, TRIM, true, -1, true)
				draw_circle(p, radius * .70, INK, true, -1, true)
	if tag.extra and not tens:
		var y := top + rows * pitch
		words("+", Rect2(x - 80, y - 18, 46, 36), 31, SKY, BOLD)
		for col in tag.extra:
			var p := Vector2(x + (col - (tag.extra - 1) * .5) * step, y)
			if complete():
				token(p, radius, SKY)
			else:
				draw_circle(p, radius, SKY, false, 2, true)
	_total_plate(x, _load_total(tag), _full(tag))


# ---- Look from the greatest place towards the ones ----------------------------

func _place_tip() -> void:
	_symbol = "Blocks"
	var start := 2 - last
	var column: int = start + state.step
	if complete():
		if state.compare:
			_headline = "The first different digit decides."
			_main_action = "Show all"
			help = "Tap two cards. Which digit decides their order?"
		else:
			_headline = "Use the ones only if all earlier digits match."
			_main_action = "Check ties"
			help = "Tap two cards to see which digits decide their order."
	elif column == 0:
		_headline = "Look at the hundreds first."
		_main_action = "Show tens"
		help = "Which two bays have the same number of hundred blocks?"
	else:
		_headline = "Compare tens first." if start == 1 else "Check tens where the hundreds match."
		_main_action = "Show ones"
		help = (
			"One long block is ten. Which numbers share the same tens?"
			if start == 1
			else "Which of the matching bays has fewer tens?"
		)


func _digit(tag: Ticket, column: int) -> int:
	return floori(float(tag.value) / PLACE[column]) % 10


func _needed(tag: Ticket, column: int) -> bool:
	# A lower place can only change a comparison when the entire prefix ties.
	var larger: int = PLACE[column] * 10
	for other in tags:
		if other != tag and other.value / larger == tag.value / larger:
			return true
	return false


func _digit_caption(tag: Ticket) -> String:
	var summands := PackedStringArray()
	for col in range(2 - last, 3):
		if col - (2 - last) > state.step:
			break
		if not state.compare or _needed(tag, col):
			summands.append(str(_digit(tag, col) * PLACE[col]))
	if state.compare:
		return "Check " + " + ".join(summands)
	if state.step == 0:
		var col := 2 - last
		var units: String = Blocks.NAMES[col].to_lower()
		var amount := _digit(tag, col)
		return "%d %s" % [amount, units.trim_suffix("s") if amount == 1 else units]
	return " + ".join(summands)


func _place(tag: Ticket, x: float) -> void:
	for col in range(2 - last, 3):
		var offset := col - (2 - last)
		var digit := _digit(tag, col)
		var current: bool = offset == state.step and not state.compare
		if state.pair.size() == 2:
			current = col == _deciding_place() and tags.find(tag) in state.pair
		var active: bool = offset <= state.step and (not state.compare or _needed(tag, col))
		var hue: Color = Blocks.HUES[col]
		var rect := Rect2(x + (offset - last * .5) * 55 - 24, 104, 48, 62)
		if current:
			panel(rect, hue, WHITE, 13)
		words(
			str(digit), rect, 46, INK if current else hue if active else ICE
		)
		var xpos: float = x + ([-74, 124, 201] if last == 2 else [0, -57, 91])[col]
		var width: int = ([282, 102, 40] if last == 2 else [0, 164, 112])[col]
		if not active:
			# Preserve the original value. Omit only blocks we do not need to compare.
			if not state.compare:
				panel(Rect2(xpos - width * .5, 180, width, 164), INK, TRIM, 14)
				words("?", Rect2(xpos - 26, 227, 52, 65), 43, ICE)
			continue
		var r := Rect2(xpos - width * .5, 180, width, 164)
		panel(r, DECK, hue.darkened(.32), 14)
		if digit == 0:
			words("0", r, 35, hue)
		else:
			_blocks(r, digit, col, hue)
	_total_plate(x, _digit_caption(tag), complete())


func _blocks(r: Rect2, amount: int, column: int, hue: Color) -> void:
	# Keep the unit square the same size in all columns, even with 8 flats.
	var cell := 6.4 if last == 2 else 10.6
	var dims := Vector2(10 if column == 0 else 1, 1 if column == 2 else 10) * cell
	var columns := 4 if column == 0 else 2 if column == 2 else 9
	var width := dims.x + (6 if column == 2 or last == 1 else 4)
	var height := dims.y + (7 if column == 0 else 12)
	for n in amount:
		var y := n / columns
		var occupancy := mini(columns, amount - columns * y)
		var centre := r.get_center()
		centre.x += (n % columns - (occupancy - 1) * .5) * width
		centre.y += (y - (ceili(float(amount) / columns) - 1) * .5) * height
		var body := Rect2(centre - dims * .5, dims)
		panel(body, hue, Color.TRANSPARENT, 2)
		if column <= 1:
			for i in range(1, 10):
				var top := body.position + Vector2.DOWN * body.size.y * i / 10
				draw_line(top, top + Vector2.RIGHT * body.size.x, hue.darkened(.50), 1.65, true)
				if column == 0:
					var left := body.position + Vector2.RIGHT * body.size.x * i / 10
					draw_line(left, left + Vector2.DOWN * body.size.y, hue.darkened(.50), 1.65, true)


# ---- Read the hour before comparing the minutes ------------------------------

func _train_tip() -> void:
	_symbol = "Clock3"
	if state.step == 0:
		_headline = "Read the hours first. Which two match?"
		_main_action = "Check hours"
		help = "Find each hour to the left of the dots. Find that hour on the line."
	elif not complete() or state.compare:
		_headline = "Which train leaves before %d o’clock?" % (first_hour + 1)
		_main_action = "Add minutes"
		help = "Count on from each hour. Each small step along the line is 5 minutes."
		if state.compare:
			help = "Tap two cards to count how many jumps apart they are."
	else:
		_headline = "Earlier times are further left."
		_main_action = "Check hours"
		help = "Tap two cards to count how many jumps apart they are."


func _train_total(tag: Ticket) -> String:
	var hour := tag.value / 60
	var minutes := tag.value % 60
	if not state.step:
		return "Hour?"
	if not complete() or state.compare:
		return "Start at %d:00" % hour
	return "%d min past %d" % [minutes, hour] if minutes else "On the hour"


func _stamp(i: int, point: Vector2) -> void:
	draw_circle(point, 21, INK, true, -1, true)
	draw_circle(point, 18, GOLD if i in state.pair else WHITE, true, -1, true)
	words("ABC"[i], Rect2(point.x - 16, point.y - 20, 32, 40), 27, INK)


func _train(i: int, x: float) -> void:
	var tag := tags[i]
	_stamp(i, Vector2(x - 15, 163))
	var hue := VIOLET if tag.value / 60 == first_hour else SKY
	var hour := Rect2(x + 24, 124, 52, 73)
	if state.step:
		panel(hour, hue, Color.TRANSPARENT, 12)
	words(str(tag.value / 60), hour, 55, INK if state.step else WHITE)
	words(":%02d" % (tag.value % 60), Rect2(x + 68, 124, 110, 73), 55, WHITE)
	words(_train_total(tag), Rect2(x - 39, 203, 249, 50), 29, ICE, BOLD)


func _rail() -> void:
	panel(Rect2(7, 286, 1386, 138), WELL, TRIM, 24)
	for half in 2:
		var hue := (VIOLET if half == 0 else SKY) if state.step else TRIM
		panel(Rect2(100 + half * 600, 324, 600, 13), hue, Color.TRANSPARENT, 3)
	for i in 25:
		var x := 100 + 50 * i
		var full := i % 12 == 0
		draw_line(Vector2(x, 320), Vector2(x, 353 if full else 343), ICE, 4)
		if full:
			words("%d:00" % (first_hour + i / 12), Rect2(x - 73, 356, 146, 56), 37)
	if state.pair.size() == 2:
		var x1 := 100 + (tags[state.pair[0]].value - first_hour * 60) * 10
		var x2 := 100 + (tags[state.pair[1]].value - first_hour * 60) * 10
		for x in range(mini(x1, x2), maxi(x1, x2), 50):
			draw_arc(Vector2(x + 25, 318), 25, -PI, 0, 20, GOLD, 3, true)
	if complete() and (not state.compare or state.pair.size() == 2):
		for i in tags.size():
			_stamp(i, Vector2(100 + (tags[i].value - first_hour * 60) * 10, 330))


# ---- Compare lengths from a shared zero --------------------------------------

func _tape_tip() -> void:
	_symbol = "Ruler"
	if state.compare:
		_headline = "Compare each end with the %d m mark." % whole_metres
		_main_action = "Show lengths"
		help = "Tap any two cards to measure the gap between their ends."
	elif complete():
		_headline = "%d m = %d cm. Now compare in centimetres." % [whole_metres, whole_metres * 100]
		_main_action = "Check gaps"
		help = "Tap two cards. How far apart are their ends?"
	else:
		_headline = "Start at zero. Each metre is 100 cm."
		_main_action = "Count 1 m"
		help = "Look for the tape marked in metres. Tap to count in hundreds."


func _tape_total(tag: Ticket) -> String:
	if state.compare:
		var gap := tag.value - 100 * whole_metres
		if gap:
			return "%d cm %s" % [absi(gap), "longer" if gap > 0 else "shorter"]
		return "%d cm" % tag.value
	if tag.metres and not complete():
		return "%d cm so far" % (100 * state.step) if state.step else "? cm"
	return "%d cm" % tag.value


# Two ends can be just 2 cm apart on a tape over 3 m tall. Keep the whole
# tape in place and show only the intervening centimetres under the lens.
func _zoom() -> void:
	var a := tags[state.pair[0]].value
	var b := tags[state.pair[1]].value
	var start := mini(a, b)
	var gap := absi(b - a)
	panel(Rect2(535, 11, 476, 62), INK, GAP, 20)
	icon("Search", Rect2(547, 21, 41, 41), GAP)
	words(str(start), Rect2(591, 18, 68, 46), 29)
	words(str(start + gap), Rect2(934, 18, 68, 46), 29)
	draw_line(Vector2(663, 55), Vector2(930, 55), GAP, 4)
	for cm in gap + 1:
		var x := 663 + cm * 267.0 / gap
		var major := cm == 0 or cm == gap
		var h := 30 if major else 23 if (cm + start) % 5 == 0 else 13
		draw_line(Vector2(x, 55), Vector2(x, 55 - h), WHITE, 3 if major else 1.7, true)


func _tape(tag: Ticket, x: float) -> void:
	words(tag.label, Rect2(x - 150, 94, 300, 58), 43)
	var unit_y := 194.0 / (whole_metres + .5)
	var baseline := 347
	var bar_width := 74
	var height := tag.value * unit_y / 100.0
	for metre in range(whole_metres + 1):
		var y := baseline - metre * unit_y
		var hue := GOLD if state.compare and metre == whole_metres else TRIM
		draw_line(Vector2(x - 139, y), Vector2(x + 139, y), hue, 2)
		words(
			"%d m" % metre if metre else "0",
			Rect2(x - 147, y - 33, 99, 32),
			25, GOLD if hue == GOLD else ICE, BOLD
		)
		if metre and (not tag.metres or metre <= state.step):
			words("%d cm" % (100 * metre), Rect2(x + 47, y - 33, 110, 32), 25, ICE, BOLD)
	var rect := Rect2(x - bar_width / 2, baseline - height, bar_width, height)
	panel(rect, DECK if tag.metres else SKY, ICE, 3)
	if tag.metres and state.step:
		var active := unit_y * lerpf(state.step - 1, state.step, _progress())
		panel(Rect2(rect.position.x, baseline - active, bar_width, active), GOLD, WHITE, 3)
	for d in range(10, tag.value, 10):
		var y := baseline - d * unit_y / 100.0
		var width := bar_width if d % 100 == 0 else 28 if d % 50 == 0 else 14
		var hue := ICE if tag.metres and d > state.step * 100 else INK
		draw_line(Vector2(rect.position.x, y), Vector2(rect.position.x + width, y), hue, 2)
	var gap := tag.value - _partner_value(tag)
	if gap > 0:
		var band := Rect2(rect.position, Vector2(bar_width, unit_y * gap / 100.0))
		draw_rect(band, GAP)
	else:
		draw_line(rect.position, rect.position + Vector2.RIGHT * bar_width, WHITE, 4)
	_total_plate(x, _tape_total(tag), complete())
