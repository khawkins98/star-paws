extends "res://workbench/regroup.gd"
## Each row owns an equal length, however many pieces it is divided into.

const NAMES := [
	"",
	"whole",
	"half",
	"third",
	"quarter",
	"fifth",
	"sixth",
	"seventh",
	"eighth",
	"ninth",
	"tenth",
	"eleventh",
	"twelfth"
]
const ROWS := ["Top", "Bottom"]
const HUES := [SKY, GOLD]
const STRIP := 875.0
const LEFT := 283.0
const HEIGHT := 128.0

var _preview: Array = []


func _initial() -> Dictionary:
	return {"rows": [[true, false], [true, true, false, false]]}


func _reset() -> Dictionary:
	return {"rows": [[false, false], [false, false, false, false]]}


func _name(n: int, d: int) -> String:
	var name_in: String = NAMES[d]
	if n != 1:
		name_in = "halves" if d == 2 else name_in + "s"
	return "%d %s" % [n, name_in]


func _layout() -> void:
	if folding():
		fold_layout()
		return
	first = "tile0_0"
	help = "Tap a piece to fill or empty it. Sweep along a strip to change more."
	for r in 2:
		var y := 6 + r * 237
		var row: Array = state.rows[r]
		var count := row.size()
		var width := STRIP / count
		var filled := row.count(true)
		if filled > 0 and filled < count:
			spot("fold%d" % r, Rect2(20 + 1165 * r, 188, 192, 52), _label(r))
		spot("less%d" % r, Rect2(21, y + 85, 106, 77), ROWS[r] + " strip. Make fewer parts.")
		spot("more%d" % r, Rect2(136, y + 85, 106, 77), ROWS[r] + " strip. Make more parts.")
		for i in count:
			var id := "tile%d_%d" % [r, i]
			var label := (
				"%s, %s. %s piece %d." % [ROWS[r], _name(1, count), "Empty" if row[i] else "Fill", i + 1]
			)
			spot(id, Rect2(LEFT + i * width, y + 25, width, HEIGHT), label, true)


func _press(id: String, _at: Vector2) -> String:
	if folding():
		return fold_press(id)
	if id.begins_with("fold"):
		var which := int(id[-1])
		var selected: Array = state.rows[which]
		start_fold(selected.count(true), selected.size(), "blue" if which == 0 else "gold", "Back to strips", HUES[which])
		note = "We lined up a copy of the filled pieces. The amount stays the same."
		return "trade"
	if id.begins_with("tile"):
		var r := int(id[4])
		var i := int(id.get_slice("_", 1))
		state.rows[r][i] = not state.rows[r][i]
		return "place"
	var index := int(id[-1])
	var row: Array = state.rows[index]
	var count := row.size() + (1 if id.begins_with("more") else -1)
	if count > 12 or count < 2:
		note = "Each strip can have from 2 to 12 equal parts."
		return "click"
	# Changing the cut keeps the number of filled pieces where possible.
	var filled := mini(count, row.count(true))
	row.resize(count)
	for j in count:
		row[j] = j < filled
	note = "%s strip now has %d equal parts. %d filled." % [ROWS[index], count, filled]
	return "trade"


func _label(row: int) -> String:
	var tiles: Array = state.rows[row]
	var action := "Simplify" if factor(tiles.count(true), tiles.size()) > 1 else "Split"
	return action + " " + ROWS[row].to_lower()


func _slide(id: String) -> void:
	_preview = state.rows.duplicate(true)
	var r := int(id[4])
	var i := int(id.get_slice("_", 1))
	var row: Array = _preview[r]
	var j := clampi(floori((live.x - LEFT) * row.size() / STRIP), 0, row.size() - 1)
	var fill: bool = not row[i]
	for k in range(mini(i, j), maxi(i, j) + 1):
		row[k] = fill


func _drop(id: String, at: Vector2) -> String:
	if absf(at.y - area(id).get_center().y) > HEIGHT * 0.85:
		return ""
	state.rows = _preview
	return "place"


func _paint() -> void:
	if folding():
		fold_paint()
		return
	var rows: Array = _preview if dragging else state.rows
	for r in 2:
		var row: Array = rows[r]
		var count := row.size()
		var filled := row.count(true)
		var y := 6 + r * 237
		var hue: Color = HUES[r]
		panel(Rect2(7, y, 248, 179), DECK, TRIM, 24)
		words("%d parts" % count, Rect2(15, y + 5, 230, 72), 40, hue)
		key("less%d" % r, "", OFF, 29, "Minus")
		key("more%d" % r, "", BLUE, 29, "Plus")
		panel(Rect2(265, y, 911, 179), WELL, TRIM, 24)
		panel(Rect2(LEFT - 5, y + 20, STRIP + 10, HEIGHT + 10), INK, hue.darkened(0.35), 16)
		for j in count:
			var rect := area("tile%d_%d" % [r, j]).grow(-3)
			var active: bool = row[j]
			panel(rect, hue.darkened(0.6) if active else DECK, hue if active else TRIM, 12)
			var face := rect.grow(-2.0)
			face.size.y -= 7
			if active:
				panel(face, hue, Color.TRANSPARENT, 10)
				draw_line(
					face.position + Vector2(9, 2),
					face.position + Vector2(face.size.x - 9, 2),
					Color(WHITE, 0.75),
					3
				)
			_fraction(face.get_center(), 1, count, INK if active else ICE, 32)
		panel(Rect2(1186, y, 207, 179), WELL, TRIM, 24)
		_fraction(Vector2(1289, y + 65), filled, count, hue, 45)
		words(_name(filled, count), Rect2(1198, y + 120, 183, 47), 26, WHITE, BOLD)
	var cmp: int = rows[0].count(true) * rows[1].size() - rows[1].count(true) * rows[0].size()
	var tag := "Both strips have the same amount filled"
	if cmp != 0:
		tag = "More of the %s strip is filled" % ("top" if cmp > 0 else "bottom")
	for r in 2:
		if "fold%d" % r in _valid:
			key("fold%d" % r, _label(r), SEA, 23)
	words(tag, Rect2(250, 185, 692, 58), 29, MINT if not cmp else HUES[0 if cmp > 0 else 1])
	var comparison := (
		"%d/%d  %s  %d/%d"
		% [
			rows[0].count(true),
			rows[0].size(),
			"=" if not cmp else ">" if cmp > 0 else "<",
			rows[1].count(true),
			rows[1].size()
		]
	)
	words(comparison, Rect2(948, 185, 213, 58), 28, MINT)


func _fraction(centre: Vector2, n: int, d: int, colour: Color, font_size: int) -> void:
	var w := 2.0 * font_size
	var v := Vector2(w, font_size)
	words(str(n), Rect2(centre - v * Vector2(0.5, 1.1), v), font_size, colour)
	draw_line(centre - Vector2.RIGHT * font_size * 0.72, centre + Vector2.RIGHT * font_size * 0.72, colour, 3)
	words(str(d), Rect2(centre - v * Vector2(0.5, -0.10), v), font_size, colour)
