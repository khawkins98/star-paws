extends RefCounted

## Authoritative game state. Rows grow down and letters grow right.
const Tickets := preload("res://rail/tickets.gd")
const COLS := "ABCDEFGHI"
const HEIGHT := 6
const BAD := Vector2i(-1, -1)

var level := 0
var row: Array
var path: Array[Vector2i] = []
var trees: Array[Vector2i] = []
var stops: Array[Vector2i] = []
var proof: Array[Vector2i] = []
var limit := 0
var mode := 0
var unit := 1
var next := 0
var snag := BAD
var exit: Vector2i
var total := 0
var topic := 0
var records: Dictionary = {}
var medals: Array[int] = []
var visited: Array[int] = []
var present := false
var undo_stack: Array[String] = []
var redo_stack: Array[String] = []
var notice := ""


static func cell(code: String) -> Vector2i:
	if code.length() != 2 or code[1] not in "123456":
		return BAD
	return Vector2i(COLS.find(code[0]), int(code[1]) - 1)


static func label(p: Vector2i) -> String:
	return COLS[p.x] + str(p.y + 1)


static func valid(p: Vector2i) -> bool:
	return p.x >= 0 and p.x < 9 and p.y >= 0 and p.y < HEIGHT


static func read(value: String) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for code in value.split(" ", false):
		result.append(cell(code))
	return result


static func encode(track: Array[Vector2i]) -> String:
	var keys: PackedStringArray = []
	for p in track:
		keys.append(label(p))
	return " ".join(keys)


static func expand(turning_points: String) -> Array[Vector2i]:
	var keys := read(turning_points)
	var result: Array[Vector2i] = [keys[0]]
	for i in range(1, keys.size()):
		var offset := keys[i] - keys[i - 1]
		assert(offset.x == 0 or offset.y == 0)
		for j in absi(offset.x) + absi(offset.y):
			result.append(keys[i - 1] + offset.sign() * (j + 1))
	return result


func restore(state: Dictionary) -> void:
	var index := 0
	records.clear()
	medals.clear()
	visited.clear()
	present = false
	if state.get("version") == 1:
		if state.get("level") is float or state.get("level") is int:
			index = clampi(int(state.level), 0, Tickets.TOY)
		for key: String in ["medals", "visited"]:
			if state.get(key) is Array:
				for value in state[key]:
					var list: Array[int] = medals if key == "medals" else visited
					if (
						(value is float or value is int)
						and int(value) >= 0
						and int(value) < (24 if key == "medals" else 4)
						and not int(value) in list
					):
						list.append(int(value))
		if state.get("tracks") is Dictionary:
			for i in Tickets.TOY + 1:
				var entry: Variant = state.tracks.get(str(i))
				if entry is String and entry.length() <= 162:
					records[str(i)] = entry
		present = state.get("present") == true and 23 in medals
	select(index)


func save() -> Dictionary:
	return {
		"version": 1,
		"tracks": records.duplicate(),
		"medals": medals.duplicate(),
		"level": level,
		"visited": visited.duplicate(),
		"present": present
	}


func select(index: int) -> void:
	level = clampi(index, 0, Tickets.TOY)
	topic = floori(level / 6.0)
	row = Tickets.ROWS[level]
	proof = expand(row[4])
	exit = proof.back()
	trees = read(row[5])
	stops = read(row[6])
	mode = row[7]
	unit = row[8]
	limit = row[4].count(" ") - 1 if mode == Tickets.TURNS else (proof.size() - 1) * unit
	undo_stack.clear()
	redo_stack.clear()
	_apply(records.get(str(level), ""))


func _apply(code: String) -> void:
	path = [proof[0]]
	var unpacked := read(code)
	if not unpacked.is_empty() and unpacked.front() == path[0]:
		for i in range(1, unpacked.size()):
			if not can_add(unpacked[i]):
				break
			path.append(unpacked[i])
	_calc()


func can_add(point: Vector2i) -> bool:
	return (
		valid(point)
		and (level == Tickets.TOY or path.back() != exit)
		and Vector2i(path.back()).distance_squared_to(point) == 1
		and not point in path
		and not point in trees
	)


func complete() -> bool:
	return (
		level != Tickets.TOY
		and path.back() == exit
		and next == stops.size()
		and (mode == Tickets.MARKS or total == limit)
	)


func award() -> int:
	if not complete() or level in medals:
		return 0
	medals.append(level)
	return 5


func _calc() -> void:
	next = 0
	snag = BAD
	total = 0
	for i in range(1, path.size()):
		if next < stops.size():
			if path[i] == stops[next]:
				next += 1
			elif path[i] in stops and snag == BAD:
				snag = path[i]
		if mode == Tickets.TURNS:
			if i > 1 and path[i] - path[i - 1] != path[i - 1] - path[i - 2]:
				total += 1
		else:
			total += unit
	notice = ""
	records[str(level)] = encode(path)


func _commit(before: String) -> bool:
	if before == encode(path):
		return false
	undo_stack.append(before)
	if undo_stack.size() > 80:
		undo_stack.pop_front()
	redo_stack.clear()
	_calc()
	return true


func extend(point: Vector2i, drag := false) -> bool:
	if not valid(point) or point == path.back():
		return false
	var before := encode(path)
	if point in path:
		if drag and point != path[-2]:
			return false
		path.resize(path.find(point) + 1)
		return _commit(before)
	if path.back() == exit and level != Tickets.TOY:
		notice = "You’re at the flag. Try Ride or undo a piece."
		return false
	var delta := point - Vector2i(path.back())
	if delta.x and delta.y:
		notice = "First go across or up and down. Tap the bend first."
		return false
	while path.back() != point:
		var step := Vector2i(path.back()) + delta.sign()
		if not can_add(step):
			break
		path.append(step)
	if not _commit(before):
		notice = "That square is busy. Turn on a clear square or undo."
		return false
	return true


func undo() -> bool:
	if path.size() < 2 and undo_stack.is_empty():
		return false
	redo_stack.append(encode(path))
	if undo_stack.is_empty():
		path.pop_back()
		_calc()
	else:
		_apply(undo_stack.pop_back())
	return true


func redo() -> bool:
	if redo_stack.is_empty():
		return false
	undo_stack.append(encode(path))
	_apply(redo_stack.pop_back())
	return true


func clear() -> void:
	var before := encode(path)
	path.resize(1)
	_commit(before)


func report() -> String:
	if notice:
		return notice
	if level == Tickets.TOY:
		return (
			"Keep building or take a test ride."
			if path.size() > 1
			else "Tap a neighbour of the train to start."
		)
	if complete():
		return "Track ready! Take Flick for a ride."
	if snag != BAD:
		return "Pick up %s before %s. Tap an earlier track to shorten it." % [label(stops[next]), label(snag)]
	if mode != Tickets.MARKS and total > limit:
		var amount := total - limit
		return "Over by %d %s. Try a shorter route or ask for help." % [amount, _measure(amount)]
	if path.back() == exit:
		if next < stops.size():
			return "We’ll need %s on our way. Tap an earlier track to change it." % label(stops[next])
		var amount := limit - total
		return "We need %d more %s. Try a detour or ask for help." % [amount, _measure(amount)]
	for dir: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if can_add(Vector2i(path.back()) + dir):
			if next < stops.size() and topic > 0:
				return (
					"Find %s. Look below %s on row %d."
					% [label(stops[next]), COLS[stops[next].x], stops[next].y + 1]
				)
			if mode == Tickets.SCALE:
				if path.size() == 2:
					return "1 step × %d km = %d km" % [unit, total]
				return "%d steps × %d km = %d km" % [path.size() - 1, unit, total]
			if mode == Tickets.TURNS:
				return "Count one quarter turn for each bend."
			if level == 0 and path.size() == 1:
				return "Tap B3 or try the flag for a whole line."
			return "Tap in a straight line. Turn at the end of your track."
	return "A dead end! Undo a piece or tap an earlier track."


func _measure(amount: int) -> String:
	if mode == Tickets.SCALE:
		return "km"
	return "turn" if amount == 1 else "turns"


## Show the longest common part, then offer a single reversible alteration.
func next_move() -> Vector2i:
	if complete():
		return BAD
	var keep := 1
	while keep < mini(proof.size(), path.size()) and path[keep] == proof[keep]:
		keep += 1
	if keep < path.size():
		return proof[keep - 1]
	return proof[keep] if keep < proof.size() else BAD


func coaching() -> String:
	var step := next_move()
	if step == BAD:
		return report()
	if step in path:
		return "One way starts back at %s. Tap the ring to keep the track up to there." % label(step)
	return "Try %s next. You can tap the ring or use Add piece." % label(step)
