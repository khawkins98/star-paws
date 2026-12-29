extends "res://workbench/coins.gd"
## Find the gap between a fare and a pound. Any combination of coins may work.

const CARDS := {50: 2}
const HEADING := "Count up to a pound"
const RETURN_TRAY := Rect2(7, 6, 953, 249)
const RECEIPT := Rect2(982, 6, 411, 416)

var price := 0
var paid := 0
var _last_coin := -1


func prepare(_card: int, n: Array[int], _text: String) -> void:
	price = n[0]
	paid = n[1] * 100


func _initial() -> Dictionary:
	return _reset()


func complete() -> bool:
	return price + _total() == paid


func result() -> String:
	return "%dp" % _total()


func _layout() -> void:
	first = "give1"
	for i in 6:
		spot("give%d" % i, Rect2(14 + i * 158, 279, 147, 140), "Give back " + FACES[i], true)
	var current := price + _total()
	if complete():
		help = "A perfect pound. How much did you give back in coins?"
	elif current % 5:
		help = (
			"Tap or drag coins to count up from %dp. Try reaching %dp first."
			% [current, current + 5 - current % 5]
		)
	else:
		help = "Your coins plus the ticket must make 100p. Try a bigger coin."


func _press(id: String, _at: Vector2) -> String:
	var i := int(id[-1])
	var current := price + _total()
	if complete():
		note = "That makes £1 already. Try your answer or undo a coin."
		return "click"
	if current + VALUES[i] > paid:
		note = "%dp + %s goes past %dp. Try a smaller coin." % [current, FACES[i], paid]
		return "click"
	state.counts[i] += 1
	_last_coin = i
	return "trade" if complete() else "place"


func _drop(id: String, at: Vector2) -> String:
	if RETURN_TRAY.has_point(at) or RECEIPT.has_point(at):
		return _press(id, at)
	return ""


func _ghost(id: String) -> void:
	_coin(int(id[-1]), live, 45)


func _paint() -> void:
	var change := _total()
	var sum := price + change
	panel(RETURN_TRAY, WELL, TRIM, 24)
	words("Coins to give back", Rect2(25, 16, 917, 52), 35, MINT)
	for i in 6:
		var c := area("give%d" % i).get_center()
		var count: int = state.counts[i]
		var tray := Rect2(c.x - 71, 76, 142, 165)
		panel(tray, DECK, MINT if count else TRIM, 16)
		if count:
			var coin_at := Vector2(c.x, 138)
			if i == _last_coin and _pulse > 0 and not reduced:
				coin_at = coin_at.lerp(_pulse_pos, _pulse * _pulse)
			_coin(i, coin_at, 45 * SIZES[i])
			words("× %d" % count, Rect2(c.x - 59, 182, 118, 52), 35, WHITE)
		else:
			draw_arc(Vector2(c.x, 138), 41 * SIZES[i], 0, TAU, 48, TRIM, 3, true)
			words(FACES[i], Rect2(c.x - 59, 110, 118, 58), 30, ICE)
		key("give%d" % i, "", BLUE if sum + VALUES[i] <= paid else OFF)
		_coin(i, c - Vector2(5, 1), 54 * SIZES[i])
		var add := c + Vector2(46, -44)
		draw_circle(add, 20, WELL, true, -1, true)
		icon("Plus", Rect2(add - Vector2.ONE * 16, Vector2.ONE * 32), SKY)
	panel(RECEIPT, DECK, TRIM, 24)
	words("Ticket", Rect2(995, 15, 195, 79), 33, ICE)
	words("%dp" % price, Rect2(1186, 15, 182, 79), 51, WHITE)
	words("Change", Rect2(995, 97, 195, 79), 33, MINT)
	words("+ %dp" % change, Rect2(1186, 97, 182, 79), 46, MINT)
	var x := 1009
	var width := 356.0
	var y := 204
	panel(Rect2(x - 4, y - 4, width + 8, 46), INK, TRIM, 10)
	draw_rect(Rect2(x, y, width * price / paid, 38), ICE)
	draw_rect(Rect2(x + width * price / paid, y, width * change / paid, 38), MINT)
	for j in range(1, 10):
		var pos := Vector2(x + width * j / 10, y)
		draw_line(pos, pos + Vector2.DOWN * 38, Color(INK, 0.78), 2)
	words("%dp" % sum, Rect2(997, 251, 379, 97), 70, GOLD)
	words("£1  =  100p", Rect2(997, 345, 379, 61), 39, ICE)
