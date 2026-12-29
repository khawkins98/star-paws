extends "res://workbench/instrument.gd"

const NAMES := ["Hundreds", "Tens", "Ones"]
const DIR := ["10 ones  →  1 ten", "1 ten  →  10 ones", "10 tens  →  1 hundred", "1 hundred  →  10 tens"]
const FROM := [2, 1, 1, 0]
const TO := [1, 2, 0, 1]
const HUES := [VIOLET, SKY, GOLD]
const VALUE := [100, 10, 1]


func _initial() -> Dictionary:
	return {"digits": [1, 2, 10]}


func _reset() -> Dictionary:
	return {"digits": [0, 0, 0]}


func _layout() -> void:
	first = "more2"
	help = "Tap + to add blocks. Drag blocks to the next tray to swap."
	for i in 3:
		var x := 7 + i * 326
		var units: String = NAMES[i].to_lower()
		spot("pile%d" % i, Rect2(x + 7, 77, 296, 251), "%s %s. Tap to add." % [state.digits[i], units], true)
		spot("less%d" % i, Rect2(x + 8, 340, 140, 72), "Take away %d" % VALUE[i], true)
		spot("more%d" % i, Rect2(x + 162, 340, 140, 72), "Add %d" % VALUE[i], true)
	for i in 4:
		spot("swap%d" % i, Rect2(1001, 127 + 73 * i, 382, 66), DIR[i].replace("→", "for"))
	var row := ["less0", "more0", "less1", "more1", "less2", "more2", "swap3"]
	for i in range(1, row.size()):
		var prev := spots[row[i - 1]]
		var next := spots[row[i]]
		prev.focus_neighbor_right = prev.get_path_to(next)
		next.focus_neighbor_left = next.get_path_to(prev)


func _total() -> int:
	return state.digits[0] * 100 + state.digits[1] * 10 + state.digits[2]


func _press(id: String, _at: Vector2) -> String:
	var i := int(id[-1])
	match id.left(4):
		"pile", "more":
			state.digits[i] += 1
		"less":
			if state.digits[i] == 0:
				note = "Try adding some %s with + first." % NAMES[i].to_lower()
				return "click"
			state.digits[i] -= 1
		"swap":
			return _swap(FROM[i], TO[i])
	return "place"


func _swap(src: int, dest: int) -> String:
	var cost := 10 if src > dest else 1
	if state.digits[src] < cost:
		note = (
			"A swap needs %d %s. Try + to build up this tray."
			% [cost, NAMES[src].to_lower() if cost == 10 else ("ten" if src == 1 else "hundred")]
		)
		return "click"
	state.digits[src] -= cost
	state.digits[dest] += 1 if cost == 10 else 10
	note = "Same total, different blocks. Both ways make %d." % _total()
	return "trade"


func _drop(id: String, at: Vector2) -> String:
	var src := int(id[-1])
	for i in 3:
		if area("pile%d" % i).grow(6).has_point(at):
			if id.begins_with("pile"):
				if absi(src - i) == 1:
					return _swap(src, i)
				if src != i:
					note = "Stop at the tens tray on the way."
					return "click"
			elif src == i:
				return _press(id, at)
	if id.begins_with("pile") and area("less%d" % src).has_point(at):
		return _press("less%d" % src, at)
	return ""


func _paint() -> void:
	for i in 3:
		var x := 7 + i * 326
		var count: int = state.digits[i]
		var hue: Color = HUES[i]
		panel(Rect2(x, 6, 310, 416), DECK, TRIM, 24)
		words(NAMES[i], Rect2(x + 17, 8, 184, 67), 34, hue, TITLE, HORIZONTAL_ALIGNMENT_LEFT)
		panel(Rect2(x + 212, 17, 85, 49), WELL, TRIM, 16)
		words(str(count), Rect2(x + 218, 16, 73, 49), 36)
		var tray := area("pile%d" % i)
		panel(tray, INK, hue.darkened(0.55), 17)
		_pile(i, tray, count, hue)
		key("less%d" % i, str(VALUE[i]), OFF, 28, "Minus")
		key("more%d" % i, str(VALUE[i]), BLUE, 28, "Plus")
	panel(Rect2(990, 6, 403, 416), WELL, TRIM, 24)
	words("Total", Rect2(1011, 11, 120, 71), 32, ICE)
	words(str(_total()), Rect2(1134, 8, 247, 72), 60, GOLD)
	var d: Array = state.digits
	words("%d + %d + %d" % [100 * d[0], 10 * d[1], d[2]], Rect2(1016, 77, 347, 44), 27, WHITE, BOLD)
	for i in 4:
		var can: bool = state.digits[FROM[i]] >= (10 if FROM[i] > TO[i] else 1)
		var id := "swap%d" % i
		key(id, "", (SEA if i < 2 else PURPLE) if can else OFF)
		var rect := area(id)
		var split: PackedStringArray = DIR[i].split("  →  ")
		var y := rect.position.y - 2
		words(split[0], Rect2(1010, y, 153, 66), 28)
		icon("ArrowRight", Rect2(1174, y + 15, 36, 36), GOLD if can else ICE)
		words(split[1], Rect2(1220, y, 153, 66), 28)


func _pile(i: int, tray: Rect2, count: int, hue: Color) -> void:
	if count == 0:
		_block(tray.get_center() - Vector2(0, 15), i, [9.0, 10.0, 34.0][i], hue.darkened(0.6))
		words("Tap to add", Rect2(tray.position + Vector2(0, 180), Vector2(296, 54)), 24, ICE, BOLD)
		return
	# Keep every block countable. For very large sets, show full bundles above the loose blocks.
	var shown := count
	if count > 20:
		var extra := 10 * floori((count - 1) / 10.0)
		shown = count - extra
		var heading := Rect2(tray.position + Vector2(8, 7), Vector2(280, 40))
		panel(heading, DECK, TRIM, 12)
		words("%d packed + %d loose" % [extra, shown], heading.grow(-4), 22, hue, BOLD)
		tray.position.y += 47
		tray.size.y -= 47
	if i == 2:
		var step := minf(51, (tray.size.y - 21) / 4.0)
		for n in shown:
			var row := floori(n / 5.0)
			var pos := tray.position + Vector2(40 + (n % 5) * 54, 41 + row * step + (row / 2) * 8)
			_block(pos, i, 36, hue)
		return
	var cols := (2 if shown <= 4 else 4) if i == 0 else mini(shown, 10)
	if i == 0 and shown > 12:
		cols = 5
	var rows := ceili(float(shown) / cols)
	var gap := minf((tray.size.x - 16) / cols, 135 if i == 0 else 41)
	var step_y := (tray.size.y - 14) / rows
	var cell := minf(17, minf(gap * (0.088 if i == 0 else 0.65), step_y * 0.089))
	for n in shown:
		var row := floori(float(n) / cols)
		var occupants := mini(cols, shown - row * cols)
		var pos := (
			tray.get_center()
			+ Vector2((n % cols - (occupants - 1) * 0.5) * gap, (row - (rows - 1) * 0.5) * step_y)
		)
		_block(pos, i, cell, hue)


func _block(pos: Vector2, kind: int, cell: float, hue: Color) -> void:
	var shape := Vector2(10 if kind == 0 else 1, 1 if kind == 2 else 10)
	var rect := Rect2(pos - shape * cell * 0.5, shape * cell)
	var depth := clampf(cell * 0.27, 2.0, 7.0)
	var base := rect
	base.size.y += depth
	panel(base, hue.darkened(0.58), Color.TRANSPARENT, 3)
	panel(rect, hue, hue.lightened(0.6), 3, 1)
	for r in range(1, int(shape.y)):
		var p := rect.position + Vector2(0, r * cell)
		draw_line(p, p + Vector2.RIGHT * rect.size.x, hue.darkened(0.54), 1.4)
	for c in range(1, int(shape.x)):
		var p := rect.position + Vector2(c * cell, 0)
		draw_line(p, p + Vector2.DOWN * rect.size.y, hue.darkened(0.54), 1.4)
	draw_line(
		rect.position + Vector2(2, 2), rect.position + Vector2(rect.size.x - 2, 2), Color(WHITE, 0.68), 2
	)


func _ghost(id: String) -> void:
	var i := int(id[-1])
	var moving := id.begins_with("pile")
	for j in 3:
		if (moving and absi(i - j) == 1) or (not moving and i == j):
			panel(area("pile%d" % j), Color(SKY, 0.14), SKY, 17, 3)
	_block(live, i, [8, 10, 36][i], HUES[i])
