extends "res://workbench/instrument.gd"
## Model three distinct questions with the same trays. How many in each,
## how many full groups, or how many altogether?

const CARDS := {
	38: 2,
	41: 2,
	42: 1,
	43: 1,
	44: 3,
	51: 3,
	86: 2,
	89: 2,
	92: 2,
	94: 1,
	98: 3,
	105: 3,
	106: 3,
	107: 3,
	139: 2,
	140: 3,
	149: 3,
	159: 2
}
const HEADING := "Build equal groups"
const EXTRA := Rect2(24, 321, 935, 84)
const NAMES := {
	38: "Table",
	41: "Visitor",
	42: "Half",
	43: "Quarter",
	44: "Tray",
	51: "Ticket",
	86: "Hook",
	89: "Basket",
	92: "Turn",
	94: "Quarter",
	98: "Tray",
	105: "Row",
	106: "Line",
	107: "Bag",
	139: "Burner",
	140: "Side",
	149: "Box",
	159: "Section"
}
const ONCE := {44: "Serve", 51: "Bike", 98: "Bent", 106: "Anchor", 140: "Handle"}
const SHARE_NAMES := {42: "Band", 43: "Train crew", 94: "Pump", 159: "New arrivals"}
enum Kind { SHARE, PACK, COUNT }

var kind := Kind.COUNT
var groups := 0
var each := 0
var loose := 0
var name_tag := ""
var unit := ""
var last := ""
var share := ""


func prepare(card: int, n: Array[int], _text: String) -> void:
	name_tag = NAMES[card]
	unit = "p" if card == 51 else ""
	last = ONCE.get(card, "")
	share = SHARE_NAMES.get(card, "")
	match card:
		38, 41, 42, 43, 89, 94, 139, 159:
			kind = Kind.SHARE
			var total := n[0]
			if card in [41, 139]:
				total = n[1]
				groups = n[0]
			elif card == 42:
				groups = 2
			elif card in [43, 94]:
				groups = 4
			else:
				groups = n[1]
			each = roundi(float(total) / groups)
		86, 92, 107, 149:
			kind = Kind.PACK
			each = n[-1]
			loose = n[1] if n.size() == 3 else 0
			groups = roundi(float(n[0] - loose) / each)
		_:
			groups = n[1] if card == 140 else n[0]
			each = n[0] if card == 140 else n[2] if card == 105 else n[1]
			if card != 105:
				loose = n[2] * (-1 if card in [44, 98] else 1)


func _initial() -> Dictionary:
	return {"filled": [], "dealt": 0, "extra": loose == 0}


func _full() -> bool:
	return state.dealt == each if kind == Kind.SHARE else state.filled.size() == groups


func complete() -> bool:
	return _full() and state.extra


func _subtotal() -> int:
	return groups * state.dealt if kind == Kind.SHARE else state.filled.size() * each


func result() -> String:
	match kind:
		Kind.SHARE:
			return str(state.dealt)
		Kind.PACK:
			return str(state.filled.size())
	return str(_subtotal() + (loose if state.extra else 0)) + unit


func _template(i: int) -> Rect2:
	var count := 9 if kind == Kind.PACK else groups
	var cols := 2 if count in [2, 4] else 3
	var rows := ceili(float(count) / cols)
	var w := (654.0 if kind == Kind.PACK else 948.0) / cols
	var h := (294.0 if kind == Kind.COUNT and loose > 0 else 394.0) / rows
	var row := floori(float(i) / cols)
	var on_row := mini(cols, count - row * cols)
	var x := (639 if kind == Kind.PACK else 492) + (i % cols - on_row * 0.5) * w
	return Rect2(x + 6, 22 + row * h, w - 12, h - 12)


func _action() -> String:
	if kind == Kind.SHARE:
		return "1 to each"
	if kind == Kind.PACK and not state.extra:
		return "Set aside %d" % loose
	if _full() and not state.extra:
		var sign_str := "+" if loose > 0 else "−"
		return "%s   %s%d%s" % [last, sign_str, absi(loose), unit]
	return "+ 1 " + name_tag.to_lower()


func _layout() -> void:
	first = "build"
	spot(first, Rect2(1011, 298, 362, 103), _action() if not complete() else "Groups complete")
	if kind != Kind.PACK:
		for i in groups:
			var description := "Give one to each" if kind == Kind.SHARE else "Fill this group"
			spot("tray%d" % i, _template(i), "%s %d. %s." % [name_tag, i + 1, description])
		if loose > 0:
			spot("extra", EXTRA, "%s. Add %d%s once." % [last, loose, unit])
	elif not _full() and state.extra:
		spot("pool", Rect2(24, 23, 277, 380), "Move a group of %d" % each, true, false)
		spot("next", _template(state.filled.size()), "Use one more group", false, false)
	elif not state.extra:
		spot("loose", Rect2(55, 144, 867, 225), _action(), false, false)
	if complete():
		match kind:
			Kind.SHARE:
				help = "All shared out. Count just one group to check."
				if share:
					help = "Count the gold share. That one goes to the %s." % share.to_lower()
			Kind.PACK:
				help = "All pieces matched. Count the full groups."
			_:
				if loose < 0:
					help = "Put the crossed pieces back to check. Are all the trays full?"
				elif loose > 0:
					help = "Check your groups. Did you count the %s just once?" % last.to_lower()
				else:
					help = "All the rows are full. Can you see two fours in each eight?"
	elif kind == Kind.SHARE:
		help = "One round gives one to every group. Keep the shares equal."
		if share:
			help = "Deal one to each group. The gold tray is one equal share."
	elif kind == Kind.PACK:
		if state.extra:
			help = "Tap or drag %d at a time. Count the full groups you make." % each
		else:
			help = "Set the loose pieces aside. We only need groups for the rest."
	elif _full():
		help = "The groups are full. Apply the last change just once."
	else:
		help = "Tap each %s to fill it with %d%s." % [name_tag.to_lower(), each, unit]
		if unit:
			help += " Each dot is 1p."
		elif loose:
			help += " Save the last step."


func _press(id: String, _at: Vector2) -> String:
	if complete():
		note = "Everything fits. Try your answer or undo a step."
		return "click"
	if kind == Kind.SHARE:
		state.dealt += 1
	elif kind == Kind.PACK and not state.extra:
		state.extra = true
	elif _full():
		if id != first and id != "extra":
			note = "The groups are full. Tap “%s” to finish." % _action()
			return "click"
		state.extra = true
	elif id == "extra":
		note = "Save that step. Fill each %s first." % name_tag.to_lower()
		return "click"
	else:
		if id.begins_with("tray"):
			var index := int(id[-1])
			if index in state.filled:
				note = "That one is full. Try an empty one."
				return "click"
			state.filled.append(index)
		else:
			for i in groups:
				if i not in state.filled:
					state.filled.append(i)
					break
	return "trade" if complete() else "place"


func _drop(id: String, at: Vector2) -> String:
	if id == "pool" and area("next").grow(14).has_point(at):
		return _press(first, at)
	return ""


func _ghost(_id: String) -> void:
	panel(area("next"), Color(SKY, 0.15), SKY, 16, 3)
	var columns := mini(4, each)
	for i in each:
		var row := floori(float(i) / columns)
		token(live + Vector2(i % columns - (columns - 1) * 0.5, row) * 32, 13, MINT)


func _paint() -> void:
	panel(Rect2(7, 6, 970, 416), WELL, TRIM, 24)
	if kind == Kind.PACK:
		if not state.extra:
			var total := groups * each + loose
			words("%d in all" % total, Rect2(22, 32, 937, 91), 58)
			words("%d already loose" % loose, Rect2(22, 145, 937, 71), 42, MINT)
			for i in loose:
				token(Vector2(492 + (i - (loose - 1) * 0.5) * 85, 291), 32, MINT)
		else:
			_pool()
			for i in state.filled.size():
				_tray(i)
			if not _full():
				_tray(state.filled.size())
	else:
		for i in groups:
			_tray(i)
		if loose > 0:
			_once()
	_side()


func _once() -> void:
	panel(EXTRA, DECK, VIOLET if _full() else TRIM, 18)
	words(last, Rect2(42, 321, 183, 84), 34, VIOLET)
	for i in loose:
		var point := Vector2(513 + (i - (loose - 1) * 0.5) * 48, 362)
		if state.extra:
			token(point, 18, VIOLET)
		else:
			draw_circle(point, 18, VIOLET, false, 2, true)
	words("+%d%s" % [loose, unit], Rect2(799, 321, 144, 84), 38, VIOLET)


func _pool() -> void:
	var left := groups * each - _subtotal()
	var box := Rect2(24, 23, 277, 380)
	panel(box, INK, TRIM, 18)
	words("%d left" % left, Rect2(34, 33, 257, 59), 36, MINT, BOLD)
	if not left:
		icon("Check", Rect2(108, 188, 109, 109), MINT)
		return
	var columns := each if each >= 4 else 6
	var spacing := minf(54, minf(255.0 / columns, 291.0 / ceili(float(groups * each) / columns)))
	for i in left:
		var row := floori(float(i) / columns)
		var p := Vector2(
			box.get_center().x + (i % columns - (columns - 1) * 0.5) * spacing, 100 + (row + 0.5) * spacing
		)
		var moving := dragging and hold == "pool" and i >= left - each
		if not moving:
			token(p, spacing * 0.37, MINT if i >= left - each else GOLD)


func _tray(i: int) -> void:
	var box := _template(i)
	var full: bool = i in state.filled
	var count: int = state.dealt if kind == Kind.SHARE else each
	var hue := MINT if full or state.dealt else SKY
	var special := not share.is_empty() and i == 0
	if special:
		hue = GOLD
	if kind == Kind.SHARE:
		full = true
	var crossed := 0
	if loose < 0 and state.extra and i == groups - 1:
		crossed = -loose
	panel(box, Color("433568") if special else DECK, GOLD if special else hue.darkened(0.35), 16, 3)
	var centre := box.get_center()
	var title := share if special else "%s %d" % [name_tag, i + 1]
	var inset := 72 if kind == Kind.PACK else 98
	var frame := Rect2(box.position + Vector2(16, 6), Vector2(box.size.x - inset - 26, 42))
	words(title, frame, 27, hue, TITLE, HORIZONTAL_ALIGNMENT_LEFT)
	var badge := Rect2(box.end.x - inset, box.position.y + 7, inset - 14, 40)
	panel(badge, GOLD if special else MINT if full else BLUE, hue, 12)
	var total := str(count - crossed) + unit if full else "+" + str(each) + unit
	words(total, badge.grow(-1), 27, INK if full else WHITE)
	centre.y += 22
	if not count:
		icon("Plus", Rect2(centre - Vector2.ONE * 17, Vector2.ONE * 34), SKY)
		return
	var rows := 1 if count <= 4 else 2
	var cols := ceili(float(count) / rows)
	var spacing := minf(75, minf((box.size.x - 25) / cols, (box.size.y - 54) / rows))
	var radius := spacing * 0.38
	for j in count:
		var row := floori(float(j) / cols)
		var on_row := mini(cols, count - cols * row)
		var p := centre + Vector2(j % cols - (on_row - 1) * 0.5, row - (rows - 1) * 0.5) * spacing
		if not full:
			draw_circle(p, radius, SKY, false, 2.5, true)
		elif j >= count - crossed:
			draw_circle(p, radius, ICE, false, 2, true)
			draw_line(p + Vector2(-1, 1) * radius, p + Vector2(1, -1) * radius, ICE, 3, true)
		else:
			token(p, radius, SKY if share and not special else GOLD)


func _side() -> void:
	panel(Rect2(991, 6, 402, 416), DECK, TRIM, 24)
	var line := "Total so far"
	var expression := "%d × %d%s" % [state.filled.size(), each, unit]
	if kind == Kind.SHARE:
		line = "In each"
		expression = "%d left to share" % (groups * each - _subtotal())
	elif kind == Kind.PACK:
		line = "Full groups"
		expression = "%d of %d used" % [_subtotal(), groups * each]
		if loose and not state.extra:
			expression = "%d − %d = ?" % [groups * each + loose, loose]
		elif loose and state.filled.is_empty():
			expression = "%d − %d = %d" % [groups * each + loose, loose, groups * each]
	elif _full() and loose:
		expression = "%d%s %s %d%s" % [_subtotal(), unit, "+" if loose > 0 else "−", absi(loose), unit]
		line = "Groups only" if not complete() else "In all"
	if complete() and kind != Kind.COUNT:
		expression = "%d × %d = %d" % [groups, each, groups * each]
		if loose:
			expression = "%d × %d + %d = %d" % [groups, each, loose, groups * each + loose]
	words(line, Rect2(1002, 14, 380, 65), 34, ICE, BOLD)
	words(result(), Rect2(1002, 68, 380, 103), 78, MINT if complete() else GOLD)
	panel(Rect2(1010, 187, 364, 87), WELL, TRIM)
	words(expression, Rect2(1022, 187, 340, 87), 36)
	if complete():
		key(first, "All done", OFF, 40, "Check")
	else:
		key(first, _action(), PURPLE if _full() else BLUE, 37)
