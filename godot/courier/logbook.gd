extends RefCounted

const Order = preload("res://courier/order.gd")

var active := 0
var preset := 0
var sandbox := false
var receipt := false
var completed: Array[int] = []
var opened: Array[int] = []
var boards := {}
## A replay may change the board. The latest actual delivery is separate.
var sent := {}
var hints := {}
var assisted: Array[int] = []
var mystery := false
var box := 0
var versions := {}
var discoveries: Array[int] = []
var unwrapped: Array[int] = []
## Keep the evidence for each parcel, using layouts so only attainable
## comparisons can appear in the book after a profile is restored.
var lighter := {}
var heavier := {}
## Keep one successful balance per toy, separate from a new packing.
## Rebuild the mass labels from the checked layouts for adult review.
var _weighings := {}
var _cargo_hints := {}
var weighings: Dictionary:
	get:
		var result := {}
		for key: String in _weighings:
			result[key] = weighing(int(key))
		return result


func _init(data: Variant) -> void:
	if not data is Dictionary:
		return
	active = _number(data.get("active"), Order.JOURNEY, 0)
	preset = _number(data.get("preset"), Order.SETS, 0)
	sandbox = data.get("sandbox") is bool and data.sandbox
	_read_ids(data.get("completed"), completed, Order.JOURNEY)
	_read_ids(data.get("opened"), opened, 4)
	_read_ids(data.get("assisted"), assisted, Order.JOURNEY)
	if data.get("boards") is Dictionary:
		for i in Order.LENGTH:
			var board: Variant = data.boards.get(str(i))
			if board is String and Order.new(i).valid(board):
				boards[str(i)] = board
	if data.get("receipt") is bool and data.receipt and active in completed:
		receipt = Order.new(active).matches(layout(active))
		if receipt:
			sent[str(active)] = layout(active)
	for id in completed:
		var key := str(id)
		if data.get("sent") is Dictionary:
			var last: Variant = data.sent.get(key)
			var order := Order.new(id)
			if order.valid(last) and order.matches(last):
				sent[key] = last
		if data.get("hints") is Dictionary and data.hints.get(key) is bool:
			hints[key] = data.hints[key]
	mystery = sandbox and data.get("mystery") is bool and data.mystery
	box = _number(data.get("box"), Order.Mystery.SIZE, 0)
	_read_ids(data.get("discoveries"), discoveries, Order.Mystery.SIZE)
	var opened_ids: Array[int] = []
	_read_ids(data.get("unwrapped"), opened_ids, Order.Mystery.SIZE)
	for toy in discoveries:
		var key := str(toy)
		if data.get("versions") is Dictionary:
			var version := _number(data.versions.get(key), Order.Mystery.PACKINGS, 0)
			if version:
				versions[key] = version
		var id := _crate(toy)
		if toy in opened_ids and Order.new(id).matches(layout(id)):
			unwrapped.append(toy)
	for toy in Order.Mystery.SIZE:
		for key: String in ["lighter", "heavier"]:
			if data.get(key) is Dictionary and data[key].has(str(toy)):
				var trial: Variant = data[key][str(toy)]
				if trial is String:
					observe(Order.new(_crate(toy)), trial)
		_read_weighing(data, toy)


static func _number(value: Variant, exclusive: int, fallback: int) -> int:
	if value is float or value is int:
		if value >= 0 and value < exclusive and value == floor(value):
			return int(value)
	return fallback


static func _read_ids(list: Variant, into: Array[int], limit: int) -> void:
	if list is Array:
		for entry: Variant in list:
			var id := _number(entry, limit, -1)
			if id >= 0 and id not in into:
				into.append(id)


func current() -> int:
	if mystery:
		return _crate(box)
	return Order.JOURNEY + preset if sandbox else active


func layout(index: int) -> String:
	if boards.has(str(index)):
		return boards[str(index)]
	return Order.new(index).base


func _crate(toy: int) -> int:
	return Order.SECRET + toy + Order.Mystery.SIZE * int(versions.get(str(toy), 0))


func _read_weighing(data: Dictionary, toy: int) -> void:
	var key := str(toy)
	var id := _crate(toy)
	if toy not in unwrapped:
		var pending: Variant = data.get("cargo_hints")
		if pending is Dictionary:
			if pending.has(key):
				_cargo_hints[key] = true if pending[key] is bool and pending[key] else null
		elif boards.has(str(id)) or lighter.has(key) or heavier.has(key) or (mystery and toy == box):
			# A partially played legacy board has no hint history.
			_cargo_hints[key] = null
	if toy not in discoveries:
		return
	if toy in unwrapped:
		# The open board was checked against its packing even for an old save.
		_record(toy, layout(id), null)
	var last: Variant = data.weighings.get(key) if data.get("weighings") is Dictionary else null
	if not last is Dictionary:
		return
	var packing := _number(last.get("packing"), Order.Mystery.PACKINGS, -1)
	if packing < 0:
		return
	var order := Order.new(Order.SECRET + toy + Order.Mystery.SIZE * packing)
	if not last.get("board") is String or not order.matches(last.board):
		return
	if toy in unwrapped and (id != order.index or last.board != layout(id)):
		return
	var proof: Dictionary = _weighings.get(key, {"packing": packing, "board": last.board})
	proof.hint = last.hint if last.get("hint") is bool else null
	for bound: String in ["lower", "upper"]:
		if proof.has(bound):
			continue
		var trial: Variant = last.get(bound)
		if order.valid(trial):
			var total := order.totals(trial).y
			if (
				(bound == "lower" and total > 0 and total < order.target)
				or (bound == "upper" and total > order.target)
			):
				proof[bound] = trial
	_weighings[key] = proof


func _record(toy: int, board: String, hint: Variant) -> void:
	var key := str(toy)
	var proof := {"packing": versions.get(key, 0), "board": board, "hint": hint}
	if lighter.has(key):
		proof.lower = lighter[key]
	if heavier.has(key):
		proof.upper = heavier[key]
	_weighings[key] = proof


## Comparisons and target share a unit. Zero means no trial on that side.
## Preserve the labels the pilot saw, including kg on a scale reading grams.
func weighing(toy: int) -> Dictionary:
	if not _weighings.has(str(toy)):
		return {}
	var proof: Dictionary = _weighings[str(toy)]
	var order := Order.new(Order.SECRET + toy + Order.Mystery.SIZE * int(proof.packing))
	var loads: Array[String] = []
	for i in order.weights.size():
		if proof.board[i] == "R":
			loads.append(order.label(i))
	return {
		"target": order.target,
		"grams": order.grams,
		"loads": loads,
		"lower": order.totals(proof.lower).y if proof.has("lower") else 0,
		"upper": order.totals(proof.upper).y if proof.has("upper") else 0,
		"hint": proof.hint,
	}


func request_hint(order: Order) -> bool:
	if order.mystery:
		var key := str(order.toy)
		if _cargo_hints.get(key) == true:
			return false
		_cargo_hints[key] = true
		return true
	if order.sandbox or order.index in assisted:
		return false
	assisted.append(order.index)
	return true


func unwrap() -> bool:
	if not mystery or box in unwrapped:
		return false
	var id := _crate(box)
	var board := layout(id)
	if not Order.new(id).matches(board):
		return false
	unwrapped.append(box)
	if box not in discoveries:
		discoveries.append(box)
	_record(box, board, _cargo_hints.get(str(box), false))
	_cargo_hints.erase(str(box))
	return true


func repack() -> void:
	if box not in unwrapped:
		return
	unwrapped.erase(box)
	lighter.erase(str(box))
	heavier.erase(str(box))
	boards.erase(str(_crate(box)))
	var index := (int(versions.get(str(box), 0)) + 1) % Order.Mystery.PACKINGS
	if index:
		versions[str(box)] = index
	else:
		versions.erase(str(box))


func observe(order: Order, trial: String) -> bool:
	if not order.mystery or not order.valid(trial) or order.index != _crate(order.toy):
		return false
	var key := str(order.toy)
	var right := order.totals(trial).y
	if right <= 0 or right == order.target:
		return false
	var records := lighter if right < order.target else heavier
	if records.has(key):
		var old := order.totals(records[key]).y
		if absi(old - order.target) <= absi(right - order.target):
			return false
	records[key] = trial
	return true


func clues(order: Order) -> String:
	var hints_found := PackedStringArray()
	var key := str(order.toy)
	if lighter.has(key):
		hints_found.append("Over " + order.units(order.totals(lighter[key]).y))
	if heavier.has(key):
		hints_found.append("Under " + order.units(order.totals(heavier[key]).y))
	if hints_found.is_empty():
		return order.goal()
	return "Your clues   •   " + "   •   ".join(hints_found)


func next_box() -> int:
	for step in range(1, Order.Mystery.SIZE + 1):
		var candidate := (box + step) % Order.Mystery.SIZE
		if candidate not in discoveries:
			return candidate
	return box


func deliver(board: String) -> void:
	receipt = true
	if active not in completed:
		completed.append(active)
	sent[str(active)] = board
	hints[str(active)] = active in assisted
	assisted.erase(active)


func snapshot() -> Dictionary:
	return {
		"active": active,
		"preset": preset,
		"sandbox": sandbox,
		"receipt": receipt,
		"completed": completed.duplicate(),
		"opened": opened.duplicate(),
		"boards": boards.duplicate(),
		"sent": sent.duplicate(),
		"hints": hints.duplicate(),
		"assisted": assisted.duplicate(),
		"mystery": mystery,
		"box": box,
		"versions": versions.duplicate(),
		"discoveries": discoveries.duplicate(),
		"unwrapped": unwrapped.duplicate(),
		"lighter": lighter.duplicate(),
		"heavier": heavier.duplicate(),
		"cargo_hints": _cargo_hints.duplicate(),
		"weighings": _weighings.duplicate(true),
	}
