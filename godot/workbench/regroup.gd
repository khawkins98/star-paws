extends "res://workbench/instrument.gd"
## A second view of a child's fraction. Keep the actual tiles intact, even
## if the child lit scattered windows. The strips use a left-packed copy.
const TRACK_X := 53.0
const LENGTH := 752.0
const FOLD_RECT := Rect2(7, 6, 949, 418)
const MIST := Color("acd8ff")
const UI := preload("res://ui/kit.gd")


func focus_first() -> void:
	if folding():
		UI.focus(spots[first])
	else:
		super()


static func factor(n: int, d: int) -> int:
	# Use the smallest shared factor. 4/8 goes via 2/4, one change at a time.
	for i in range(2, n + 1):
		if not n % i and not d % i:
			return i
	return 1


func folding() -> bool:
	return state.has("fold")


# Use the child's current strip. Never announce the next answer during a count.
func fold_cue(event: String) -> String:
	var f: Dictionary = state.fold
	if event == "click" and not note.is_empty():
		return "fold-retry"
	if f.shown:
		if f.chain == ["4/8", "2/4", "1/2"]:
			return "fold-half"
		return "fold-split" if f.by == 1 else "fold-join"
	return "fold-all" if f.ask_all else "fold-filled"


func start_fold(n: int, d: int, subject: String, back: String, tint := GOLD) -> void:
	state.fold = {
		"n": n, "d": d, "subject": subject, "back": back, "tint": tint,
		"chain": ["%d/%d" % [n, d]], "shown": false, "marks": false,
	}
	_cut(n, d)


func _cut(n: int, d: int) -> void:
	var f: Dictionary = state.fold
	f.n = n
	f.d = d
	f.shown = false
	f.marks = false
	var k := factor(n, d)
	f.by = k
	f.top = n / k if k > 1 else n * 2
	f.all = d / k if k > 1 else d * 2
	# Ask for the filled blocks first. If this join reaches simplest form
	# immediately, hold the total back until the first count is understood.
	# In a chain, switch to the count of ALL blocks on the next join.
	f.ask_all = f.chain.size() > 1
	f.two_counts = k > 1 and not f.ask_all and factor(f.top, f.all) == 1
	_options(f)


func _options(f: Dictionary) -> void:
	if f.ask_all:
		# Compare the whole with the filled count and either the unfilled
		# count or the number of pieces before the join.
		var unfilled: int = f.all - f.top
		var other: int = f.d if unfilled == f.top or randf() < .5 else unfilled
		f.options = [f.top, f.all, other]
	else:
		var low := maxi(0, mini(f.top - randi_range(0, 2), f.all - 2))
		f.options = [low, low + 1, low + 2]
	f.options.shuffle()


func _task() -> String:
	var f: Dictionary = state.fold
	if f.by == 1:
		return "Split each part in two"
	if f.by == 2:
		return "Join the parts in pairs"
	return "Make groups of %d" % f.by


func _action_name() -> String:
	var f: Dictionary = state.fold
	if f.by == 1:
		return "Join them back"
	if factor(f.top, f.all) > 1:
		return "Group again"
	return "Split them up"


func fold_layout() -> void:
	var f: Dictionary = state.fold
	spot("leave", Rect2(995, 333, 374, 70), f.back)
	if f.shown:
		first = "again"
		spot(first, Rect2(995, 244, 374, 74), _action_name())
		help = "Groups of %d make bigger blocks. The filled length stays the same." % f.by
		if f.by == 1:
			help = "Twice as many blocks, each half as big. Same filled length."
	else:
		first = "pick1"
		for j in 3:
			var amount := str(f.options[j])
			var blocks := " block" if f.options[j] == 1 else " blocks"
			var which := " in all" if f.ask_all else " filled"
			spot("pick%d" % j, Rect2(993 + 130 * j, 138, 116, 87), amount + blocks + which)
		spot("marks", Rect2(995, 247, 374, 68), _count_label(f))
		help = (
			"Count every new block, even the ones without a dot."
			if f.ask_all
			else "Count just the new blocks with a dot."
		)
		if f.marks:
			help = "Count across both colours to the end." if f.ask_all else "Count just the numbered blocks."
	accessibility_live = AccessibilityServer.LIVE_POLITE
	accessibility_description = (
		"%d of %d. " % [f.n, f.d] + _task() + ". "
		+ (_summary(f) if f.shown else " ".join(_question(f))) + " " + help
	)
	if f.marks:
		var count := PackedStringArray()
		for i in (f.all if f.ask_all else f.top):
			count.append(str(i + 1))
		accessibility_description += " " + ", ".join(count)
	if is_inside_tree():
		_refocus.call_deferred()


func _refocus() -> void:
	if not is_visible_in_tree() or not folding():
		return
	var current := get_viewport().gui_get_focus_owner()
	if not current or (current in spots.values() and not current.visible):
		focus_first()


func fold_press(id: String) -> String:
	var f: Dictionary = state.fold
	if id == "leave":
		state.erase("fold")
	elif id == "marks":
		f.marks = not f.marks
	elif id == "again":
		if f.shown:
			f.chain = ["%d/%d" % [f.top, f.all]] if factor(f.top, f.all) == 1 or f.by == 1 else f.chain
			_cut(f.top, f.all)
	elif id.begins_with("pick"):
		if f.shown:
			return ""
		var target: int = f.all if f.ask_all else f.top
		if f.options[int(id[-1])] != target:
			f.marks = true
			note = (
				"Count the whole lower strip. Include the empty blocks too."
				if f.ask_all
				else "Count only the numbered blocks on the lower strip."
			)
			return "click"
		if f.two_counts and not f.ask_all:
			f.ask_all = true
			f.marks = false
			_options(f)
			return "place"
		f.shown = true
		f.marks = false
		f.chain.append("%d/%d" % [f.top, f.all])
	return "trade"


func _question(f: Dictionary) -> Array:
	if f.ask_all:
		return ["How many blocks are", "in the whole lower strip?"]
	return ["How many filled blocks", "are in the lower strip?"]


func _count_label(f: Dictionary) -> String:
	if f.marks:
		return "Hide numbers"
	return "Count all blocks" if f.ask_all else "Count filled blocks"


func _summary(f: Dictionary) -> String:
	if not f.shown:
		if f.ask_all:
			return "The bottom number counts every block."
		return "The top number counts the filled blocks."
	var units := "block" if f.top == 1 else "blocks"
	var colour := "pale blue" if f.tint == MIST else str(f.subject)
	var statement := "%d %s %s out of %d." % [f.top, colour, units, f.all]
	if factor(f.top, f.all) == 1:
		return statement + " %d/%d is the simplest form." % [f.top, f.all]
	return statement + " The marker stays put."


func fold_paint() -> void:
	var f: Dictionary = state.fold
	panel(FOLD_RECT, WELL, MINT if f.shown else TRIM, 24)
	var line := "  =  ".join(f.chain) if f.shown else _task()
	words(line, Rect2(24, 5, 914, 66), 40, MINT if f.shown else WHITE)
	_strip(79, f.n, f.d, f, true)
	_strip(251, f.top, f.all, f, false)
	# Both strips share the same scale and exactly the same endpoint.
	var mark: float = TRACK_X + LENGTH * float(f.n) / f.d
	var start := Vector2(TRACK_X, 206)
	draw_line(start, start + Vector2(LENGTH, 0), ICE, 4)
	for i in 2:
		var x := TRACK_X + i * LENGTH
		draw_line(Vector2(x, 196), Vector2(x, 216), ICE, 4)
		words(str(i), Rect2(x - 25, 211, 50, 37), 25, ICE, BOLD)
	draw_line(Vector2(mark, 165), Vector2(mark, 250), MINT, 5, true)
	draw_circle(Vector2(mark, 206), 14, INK, true, -1, true)
	draw_circle(Vector2(mark, 206), 10, MINT, true, -1, true)
	words(_summary(f), Rect2(34, 351, 892, 62), 31, ICE, BOLD)
	panel(Rect2(972, 6, 421, 418), WELL, TRIM, 24)
	if f.shown:
		var op: String = "× 2" if f.by == 1 else "÷ %d" % f.by
		words("Same amount", Rect2(989, 11, 385, 63), 36, MINT)
		_math(78, "Filled", f.n, op, f.top, f.tint)
		_math(156, "All", f.d, op, f.all, WHITE)
		key("again", _action_name(), SEA, 30, "Repeat")
	else:
		var question := _question(f)
		words(question[0], Rect2(983, 12, 400, 55), 32, WHITE if f.ask_all else f.tint)
		words(question[1], Rect2(983, 60, 400, 53), 31)
		for j in 3:
			key("pick%d" % j, str(f.options[j]), BLUE, 43)
		key("marks", _count_label(f), SEA, 28, "Hand")
	key("leave", f.back, OFF, 28, "ArrowLeft")


func _math(y: float, name_in: String, old: int, op: String, value: int, tint: Color) -> void:
	panel(Rect2(995, y, 374, 68), DECK, TRIM, 16)
	words(name_in, Rect2(1002, y, 88, 68), 28, tint)
	words(str(old), Rect2(1096, y, 62, 68), 41, tint)
	panel(Rect2(1159, y + 7, 86, 54), INK, SEA, 12)
	words(op, Rect2(1164, y, 76, 68), 36, MINT, BOLD)
	words("=", Rect2(1252, y, 42, 68), 35, ICE, BOLD)
	words(str(value), Rect2(1295, y, 68, 68), 41, tint)


func _digits(f: Dictionary, original: bool) -> Array:
	if original:
		return [str(f.n), str(f.d)]
	if f.shown:
		return [str(f.top), str(f.all)]
	if f.ask_all:
		return [str(f.top), "?"]
	return ["?", "" if f.two_counts else str(f.all)]


func _numbered(f: Dictionary, original: bool, index: int) -> bool:
	return not original and f.marks and (f.ask_all or index < f.top)


func _strip(y: int, n: int, d: int, f: Dictionary, original: bool) -> void:
	var width := LENGTH / d
	var tint: Color = f.tint
	panel(Rect2(TRACK_X - 4, y - 4, LENGTH + 8, 96), INK, TRIM, 12)
	for i in d:
		var x := TRACK_X + width * i
		var cell := Rect2(x, y, width, 88).grow(-2.0)
		var fill := tint if i < n else DECK
		panel(cell, fill, fill.lightened(.23) if i < n else Color("6094cf"), 8)
		if not original and not f.shown and not f.marks and f.by > 1:
			for j in range(1, f.by):
				var seam: float = x + width * j / f.by
				draw_dashed_line(Vector2(seam, y + 7), Vector2(seam, y + 81),
						Color(INK if i < n else ICE, .32), 2, 6)
		if _numbered(f, original, i):
			words(str(i + 1), cell, 36, INK if i < n else WHITE)
		elif i < n:
			draw_circle(cell.get_center(), minf(8, width * .18), INK, true, -1, true)
	var digits := _digits(f, original)
	words(digits[0], Rect2(819, y - 10, 121, 51), 44, tint)
	draw_line(Vector2(837, y + 44), Vector2(921, y + 44), WHITE, 4)
	if digits[1] == "":
		icon("LockKeyhole", Rect2(862, y + 53, 34, 34), ICE)
	else:
		words(digits[1], Rect2(819, y + 47, 121, 51), 44)
