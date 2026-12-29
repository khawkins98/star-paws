extends "res://workbench/blocks.gd"
## Store the actual blocks, including ten loose ones before an exchange.
## Keep incoming and outgoing loads separate on a two-step delivery.

const CARDS := {27: 3, 28: 2, 30: 2, 31: 2, 32: 2, 34: 3, 35: 3}
const HEADING := "Build the number"

var stock := 0
var loads: Array[int] = []
var tags: Array[String] = []
var bay := false
static var _steps: Dictionary = {}


func step_recording() -> String:
	if _steps.is_empty():
		_steps = JSON.parse_string(FileAccess.get_file_as_string("res://data/steps.json"))
	if complete():
		return _steps.check
	if _trade():
		return _steps.trade
	var i := int(first[-1])
	var unit: String = NAMES[i].to_lower().trim_suffix("s")
	return _steps["%d-%s" % [_amount(i), unit]]


func prepare(card: int, n: Array[int], _text: String) -> void:
	bay = card == 27
	stock = 0 if bay else n[0]
	match card:
		27:
			loads = [100 * n[0] + 10 * n[1] + n[2]]
			tags = ["Bay label"]
		34, 35:
			loads = [n[1], -n[2]]
			tags.assign(["Shuttle", "Shop"] if card == 34 else ["Other stall", "Packed"])
		_:
			loads = [-n[1] if card == 31 else n[1]]
			tags = ["Lift" if card == 31 else "Delivery"]


func _initial() -> Dictionary:
	return {
		"digits": [floori(stock / 100.0), floori(stock / 10.0) % 10, stock % 10],
		"remaining": loads[0],
		"stage": 0
	}


func _reset() -> Dictionary:
	return _initial()


func _trade() -> bool:
	return state.digits[2] == 10


func complete() -> bool:
	return state.remaining == 0 and not _trade()


func result() -> String:
	return str(_total())


func _amount(i: int) -> int:
	if _trade():
		return 0
	var left := absi(state.remaining)
	var count := floori(float(left) / VALUE[i]) % 10
	if i == 2 and state.remaining > 0:
		# Pause at the next ten so the player can trade before adding more.
		count = mini(count, 10 - state.digits[2])
	return count * signi(state.remaining)


func _caption(i: int) -> String:
	var count := _amount(i)
	if count == 0:
		return "Keep"
	var units: String = NAMES[i].to_lower()
	if absi(count) == 1:
		units = units.trim_suffix("s")
	return "%s %d %s" % ["+" if count > 0 else "−", absi(count), units]


func _layout() -> void:
	first = "trade"
	for i in 3:
		var id := "slot%d" % i
		if _amount(i) and first == "trade":
			first = id
		var title: String = _caption(i) + " in " + NAMES[i]
		spot(id, Rect2(15 + i * 326, 333, 294, 80), title)
		spot("pile%d" % i, Rect2(14 + i * 326, 77, 296, 244), title, i == 2 and _trade(), false)
	spot("trade", Rect2(1007, 313, 369, 86), "Swap 10 ones for 1 ten")
	if complete():
		help = "Check the hundreds, tens and ones. What total do they make?"
	elif _trade():
		help = "Drag the ten ones to Tens or use the swap button."
	elif bay:
		help = "Pick a tray to add the blocks on the label."
	elif state.digits[1] >= 10:
		help = "Keep the tens loose. You can take packed bundles straight out."
	elif state.remaining < 0:
		help = "Take away the lit amounts. Start with the one in gold."
	elif state.remaining % 10 + state.digits[2] >= 10:
		first = "slot2"
		help = "Start with the ones. Fill a ten, swap it, then add the rest."
	else:
		help = "Each long block is ten. The little cubes are ones."


func _press(id: String, _at: Vector2) -> String:
	if complete():
		note = "The load is ready. Try your answer or undo a step."
		return "click"
	if _trade():
		if id != "trade":
			note = "Make space by swapping 10 loose ones for 1 ten."
			return "click"
		_swap(2, 1)
		return "trade"
	if id == "trade":
		note = "We can swap when there are ten loose ones."
		return "click"
	var i := int(id[-1])
	var count := _amount(i)
	if count == 0:
		note = "That tray can stay as it is. Try a lit button."
		return "click"
	state.digits[i] += count
	state.remaining -= count * VALUE[i]
	if state.remaining == 0 and state.stage + 1 < loads.size():
		state.stage += 1
		state.remaining = loads[state.stage]
	return "trade" if complete() else "place"


func _drop(id: String, at: Vector2) -> String:
	if id == "pile2" and (area("pile1").has_point(at) or area("trade").has_point(at)):
		return _press("trade", at)
	return ""


func _ghost(_id: String) -> void:
	panel(area("pile1"), Color(SKY, 0.1), SKY, 17, 3)
	_block(live, 1, 16, SKY)


func _paint() -> void:
	for i in 3:
		var x := 7 + i * 326
		var hue: Color = HUES[i]
		var count: int = state.digits[i]
		panel(Rect2(x, 6, 310, 416), DECK, TRIM, 24)
		words(NAMES[i], Rect2(x + 16, 8, 193, 67), 34, hue, TITLE, HORIZONTAL_ALIGNMENT_LEFT)
		panel(Rect2(x + 212, 17, 85, 49), WELL, TRIM, 16)
		words(str(count), Rect2(x + 218, 16, 73, 49), 36)
		var tray := area("pile%d" % i)
		panel(tray, INK, hue.darkened(0.55), 17)
		if count:
			_pile(i, tray, count, hue)
		else:
			words("Empty", tray, 31, ICE, BOLD)
		var amount := _amount(i)
		var style := OFF if not amount else PURPLE if amount < 0 else BLUE
		key("slot%d" % i, _caption(i), style, 32)
	panel(Rect2(990, 6, 403, 416), WELL, TRIM, 24)
	words("Total", Rect2(1003, 6, 132, 96), 32, ICE)
	words(result(), Rect2(1134, 6, 239, 96), 65, MINT if complete() else GOLD)
	var d: Array = state.digits
	words("%d + %d + %d" % [100 * d[0], 10 * d[1], d[2]], Rect2(1006, 97, 372, 52), 35, WHITE, BOLD)
	panel(Rect2(1006, 169, 370, 125), DECK, TRIM)
	words(tags[state.stage], Rect2(1020, 174, 343, 49), 30, ICE, BOLD)
	var label := "Ready" if complete() else "Swap now" if _trade() else "Place the blocks"
	if not complete() and not _trade() and not bay:
		label = "%d to %s" % [absi(state.remaining), "add" if state.remaining > 0 else "take away"]
	words(label, Rect2(1016, 215, 351, 74), 39, MINT)
	key("trade", "10 ones  →  1 ten", BLUE if _trade() else OFF, 32)
	# Keyboard focus can move to Question. Keep a second, persistent
	# pointer on the suggested move even while a child listens.
	if not complete():
		panel(area(first).grow(2), Color.TRANSPARENT, GOLD, 15, 3)
