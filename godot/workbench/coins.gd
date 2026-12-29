extends "res://workbench/instrument.gd"
## Store integer pence throughout. Stacks have one target each, even if they overlap.

const VALUES := [1, 2, 5, 10, 20, 50, 100]
const FACES := ["1p", "2p", "5p", "10p", "20p", "50p", "£1"]
const SIZES := [0.79, 0.96, 0.74, 0.94, 0.86, 1.0, 0.94]
const COPPER := Color("ea955b")
const SILVER := Color("c6d9eb")
const BRASS := Color("fac658")
const TRAY := Rect2(7, 6, 966, 280)


func _initial() -> Dictionary:
	return {"counts": [1, 2, 0, 2, 1, 1, 0]}


func _reset() -> Dictionary:
	return {"counts": [0, 0, 0, 0, 0, 0, 0]}


func _layout() -> void:
	first = "coin0"
	help = "Tap or drag a coin into the purse. Tap a stack to take one out."
	for i in VALUES.size():
		var x := 17 + 136 * i
		spot("coin%d" % i, Rect2(x, 299, 128, 123), "Add " + FACES[i], true)
		spot(
			"stack%d" % i,
			Rect2(x, 14, 128, 264),
			"%d coins worth %s each. Take out one." % [state.counts[i], FACES[i]],
			true
		)
	spot("fewer", Rect2(1003, 244, 374, 78), "Swap for the fewest coins")
	spot("split", Rect2(1003, 333, 374, 78), "Split the biggest coin")


func _total() -> int:
	var total := 0
	for i in VALUES.size():
		total += state.counts[i] * VALUES[i]
	return total


func _change(pence: int, max_index: int) -> void:
	for i in range(max_index, -1, -1):
		@warning_ignore("integer_division")
		state.counts[i] += pence / VALUES[i]
		pence %= VALUES[i]


func _press(id: String, _at: Vector2) -> String:
	if id == "fewer":
		var previous := _total()
		var old: Array = state.counts.duplicate()
		state = _reset()
		_change(previous, 6)
		if old == state.counts:
			note = "Try adding some smaller coins to swap."
			return "click"
		note = "Fewer coins, same amount. You still have %dp." % previous
		return "trade"
	if id == "split":
		for i in range(6, 0, -1):
			if state.counts[i] > 0:
				state.counts[i] -= 1
				_change(VALUES[i], i - 1)
				note = "You swapped %s for smaller coins worth %dp in all." % [FACES[i], VALUES[i]]
				return "trade"
		note = "Try adding a coin worth more than 1p to split it."
		return "click"
	var index := int(id[-1])
	if id.begins_with("coin"):
		state.counts[index] += 1
	elif state.counts[index] > 0:
		state.counts[index] -= 1
	else:
		note = "Drop a %s coin in the purse to start this stack." % FACES[index]
		return "click"
	return "place"


func _drop(id: String, at: Vector2) -> String:
	if id.begins_with("coin") and TRAY.has_point(at):
		return _press(id, at)
	if id.begins_with("stack") and Rect2(7, 293, 966, 137).has_point(at):
		return _press(id, at)
	return ""


func _paint() -> void:
	panel(TRAY, INK, TRIM, 24)
	for i in VALUES.size():
		var stack := "stack%d" % i
		var field := area(stack)
		var count: int = state.counts[i]
		panel(field, DECK if count else WELL, TRIM if count else WELL, 17)
		var c := field.get_center().x
		if count:
			# Show every coin up to ten. Larger stacks become a labelled bundle.
			if count > 10:
				_coin(i, Vector2(c, 96), 49 * SIZES[i])
				words("%dp" % (count * VALUES[i]), Rect2(c - 58, 160, 116, 46), 24, ICE)
			else:
				var cols := 2 if count > 4 else 1
				var rows := ceili(float(count) / cols)
				var gap := minf(94.0, 204.0 / rows)
				var radius: float = SIZES[i] * minf(gap * 0.54, 43 if cols == 1 else 29)
				for j in count:
					var row := floori(float(j) / cols)
					var dx := 0 if cols == 1 else -29 if j % 2 == 0 else 29
					var pos := Vector2(c + dx, 117 + (row - (rows - 1) / 2.0) * gap)
					_coin(i, pos, radius)
		else:
			draw_arc(Vector2(c, 118), 40 * SIZES[i], 0, TAU, 48, TRIM, 3, true)
			words(FACES[i], Rect2(c - 48, 86, 96, 64), 27, ICE)
		var badge := Rect2(c - 55, 229, 110, 42)
		panel(badge, INK, TRIM, 13)
		words("× %d" % count, badge.grow(-3), 28, GOLD if count else ICE)
		var id := "coin%d" % i
		key(id, "", BLUE)
		var face := area(id)
		_coin(i, face.get_center() + Vector2(-4, 0), 46 * SIZES[i])
		draw_circle(face.position + Vector2(102, 24), 17, WELL, true, -1, true)
		icon("Plus", Rect2(face.position + Vector2(89, 11), Vector2(26, 26)), SKY)
	var total := _total()
	panel(Rect2(988, 6, 405, 416), WELL, TRIM, 24)
	words("In your purse", Rect2(999, 13, 385, 54), 32, ICE)
	@warning_ignore("integer_division")
	words("£%d.%02d" % [total / 100, total % 100], Rect2(1009, 60, 364, 99), 85, GOLD)
	var label := "%d %s" % [total, "penny" if total == 1 else "pence"]
	panel(Rect2(1011, 165, 357, 65), DECK, TRIM)
	words(label, Rect2(1021, 165, 337, 65), 36, WHITE)
	key("fewer", "Use fewer coins", SEA, 30, "Repeat")
	key("split", "Split biggest coin", PURPLE, 30)


# Coin edges follow the distinctive round, seven-sided and twelve-sided silhouettes.
func _rim(pos: Vector2, radius: float, sides: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in sides:
		var a := Vector2.UP.rotated(TAU * i / sides)
		pts.append(pos + a * radius)
		if sides == 7:
			pts.append(pos + a.rotated(PI / 7) * radius * 0.94)
	return pts


func _metal(pts: PackedVector2Array, colour: Color, pos: Vector2, radius: float) -> void:
	var colours := PackedColorArray()
	for p in pts:
		var t := ((p - pos) / radius).dot(Vector2(0.65, 0.75))
		colours.append(colour.lightened(0.5 * absf(t)) if t < 0 else colour.darkened(0.28 * t))
	draw_polygon(pts, colours)


func _coin(i: int, pos: Vector2, radius: float) -> void:
	var tint := COPPER if i < 2 else BRASS if i == 6 else SILVER
	var sides := 7 if i == 4 or i == 5 else 12 if i == 6 else 48
	var ink := Color("60280f") if i < 2 else Color("273856")
	var pts := _rim(pos, radius, sides)
	draw_colored_polygon(_rim(pos + Vector2.DOWN * 6, radius, sides), SHADOW)
	draw_colored_polygon(_rim(pos + Vector2.DOWN * 4, radius, sides), tint.darkened(0.62))
	_metal(pts, tint, pos, radius)
	pts.append(pts[0])
	draw_polyline(pts, tint.lightened(0.55), 2, true)
	var inner := radius * (0.72 if i == 6 else 0.83)
	if i == 6:
		tint = SILVER
		sides = 48
	var inset := _rim(pos, inner, sides)
	_metal(inset, tint.lightened(0.12), pos, radius)
	inset.append(inset[0])
	draw_polyline(inset, tint.darkened(0.47), 1.5, true)
	# Minted paw print and faint milling.
	for j in 17:
		var mark := pos + Vector2.RIGHT.rotated(TAU * j / 17) * radius * 0.905
		draw_circle(mark, 0.9, Color(ink, 0.3), true, -1, true)
	var paw_size := radius * 0.45
	icon("PawPrint", Rect2(pos + Vector2(-paw_size * 0.5, -0.65 * radius), Vector2.ONE * paw_size), ink)
	var label := Rect2(pos + Vector2(-0.74, -0.26) * radius, Vector2(1.48, 0.88) * radius)
	var size_px := roundi(radius * 0.7)
	words(FACES[i], Rect2(label.position + Vector2.DOWN * 1.5, label.size), size_px, Color(WHITE, 0.84))
	words(FACES[i], label, size_px, ink)


func _ghost(id: String) -> void:
	var i := int(id[-1])
	if id.begins_with("stack"):
		if state.counts[i] <= 0:
			return
		panel(Rect2(10, 297, 960, 128), Color(SKY, 0.1), SKY, 20)
	else:
		panel(TRAY, Color(SKY, 0.08), SKY, 24, 3)
		panel(area("stack%d" % i), Color(SKY, 0.12), SKY, 18)
	_coin(i, live, 45 * SIZES[i])
