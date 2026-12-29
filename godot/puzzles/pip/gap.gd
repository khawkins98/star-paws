extends "res://workbench/line.gd"
## Anchor the line to the amounts in the story. Jump sizes stay independent
## of the printed scale, so one tiny last jump always works.

const CARDS := {33: 2, 48: 2, 82: 2, 101: 2, 143: 3, 145: 3, 158: 3}
const HEADING := "Find the missing part"
const JUMPS := [1, 5, 10, 50, 100]
const STRIPS := {
	"amber": Color("ffaf4b"),
	"silver": Color("b0c1db"),
	"blue": Color("6ebbff"),
	"pink": Color("ff98c8"),
	"gold": GOLD,
	"purple": VIOLET,
	"green": MINT
}

var lower := 0
var upper := 0
var lead := 0
var join := 0
var label := ""
var unit := ""
var _intro := ""
var _strip: Color
var _scale := 1
var _origin := 0
var _steps := 0


func prepare(card: int, n: Array[int], text: String) -> void:
	match card:
		33, 82, 143:
			lower = n[1]
			upper = n[0]
			label = "Clicks" if card == 143 else "To add"
		48, 101, 145:
			unit = " cm"
			lower = n[1]
			upper = n[0] * 100
			label = "Final piece" if card == 145 else "Length left"
			_intro = "%d m = %d cm" % [n[0], upper]
			if card == 145:
				lead = n[1]
				join = n[2]
				lower += join
				_strip = SKY
				for colour: String in STRIPS:
					if text.contains("The %s strip" % colour):
						_strip = STRIPS[colour]
		158:
			lead = n[1]
			join = n[2]
			lower = lead + join
			upper = n[0]
			label = "More moths"
	for step in [1, 2, 5, 10, 25, 50]:
		_scale = step
		# Give landmark numbers (like 150) a tick even for an odd target.
		_origin = lower - lower % _scale
		if _origin + (TICKS - 1) * _scale >= upper:
			break
	_steps = 5 if upper - lower > 100 else 4 if upper - lower >= 50 else 3


func _initial() -> Dictionary:
	return {
		"value": lower,
		"start": lower,
		"unit": _scale,
		"left": _origin,
		"trail": [lower],
		"hops": 0,
		"joined": join == 0
	}


func _reset() -> Dictionary:
	return _initial()


func complete() -> bool:
	return state.value == upper


func result() -> String:
	return str(state.value - lower) + unit


func _layout() -> void:
	if not state.joined:
		first = "join"
		spot(first, Rect2(474, 312, 452, 102), "Join the two parts")
		help = "Join the two parts we have. That’s where we start counting."
		return
	first = "hop0"
	var width := 798.0 / _steps
	for i in _steps:
		spot("hop%d" % i, Rect2(7 + width * i, 325, width - 14, 95), "Jump %d%s" % [JUMPS[i], unit])
	if complete():
		help = "Check your jumps. %d + %d = %d. You reached the target!" % [lower, upper - lower, upper]
	elif state.value % 10 and state.value + 10 - (state.value % 10) < upper:
		help = "Try jumping to %d%s first. Then try tens." % [state.value + 10 - (state.value % 10), unit]
	else:
		help = "Jump up to %d%s. The distance is the part we need." % [upper, unit]


func _press(id: String, _at_point: Vector2) -> String:
	if complete():
		note = "You’ve reached the target. Try your answer or undo a jump."
		return "click"
	if id == "join":
		state.joined = true
		return "trade"
	var step: int = JUMPS[int(id[-1])]
	if step + state.value > upper:
		note = (
			"That lands at %d%s. Try a smaller jump to reach %d%s." % [state.value + step, unit, upper, unit]
		)
		return "click"
	_land(state.value + step)
	return "trade" if complete() else "place"


func _paint() -> void:
	if not state.joined:
		_join_picture()
		return
	var prompt := _intro if _intro else "Start at %d" % lower
	if join:
		prompt = "%d + %d = %d%s" % [lead, join, lower, unit]
	panel(Rect2(7, 5, 445, 83), WELL, TRIM)
	words(prompt, Rect2(24, 6, 411, 80), 39, ICE)
	panel(Rect2(469, 5, 462, 83), DECK, TRIM)
	words("Now at %d%s" % [state.value, unit], Rect2(485, 6, 429, 80), 39, GOLD)
	panel(Rect2(948, 5, 445, 83), WELL, TRIM)
	words("Target %d%s" % [upper, unit], Rect2(962, 6, 419, 80), 39, MINT)
	panel(CHART, WELL, TRIM, 24)
	draw_line(Vector2(LEFT, FLOOR_Y), Vector2(LEFT + (TICKS - 1) * SPACING, FLOOR_Y), ICE, 4)
	draw_line(Vector2(_x(lower), FLOOR_Y), Vector2(_x(state.value), FLOOR_Y), MINT, 7, true)
	for i in TICKS:
		var tick := _at(i)
		var x := _x(tick)
		var hue := MINT if tick == upper else GOLD if tick == state.value else ICE if tick > upper else WHITE
		draw_line(Vector2(x, FLOOR_Y - 9), Vector2(x, FLOOR_Y + 14), hue, 4)
		words(str(tick), Rect2(x - 49, 246, 98, 55), 33, hue)
		if i < TICKS - 1:
			var parts := _scale if _scale <= 10 else 5
			for j in range(1, parts):
				var u := x + SPACING * j / parts
				draw_line(Vector2(u, FLOOR_Y), Vector2(u, FLOOR_Y + 8), ICE, 2)
	draw_line(Vector2(_x(upper), FLOOR_Y - 43), Vector2(_x(upper), FLOOR_Y + 12), MINT, 4)
	icon("Flag", Rect2(_x(upper) - 7, FLOOR_Y - 80, 51, 51), MINT)
	token(Vector2(_x(lower), FLOOR_Y), 9, SKY)
	_trail()
	for i in _steps:
		var step: int = JUMPS[i]
		var colour := BLUE if step + state.value <= upper else OFF
		key("hop%d" % i, "+%d" % step, colour, 38)
	panel(Rect2(811, 325, 582, 95), DECK, MINT if complete() else TRIM)
	words(label if complete() else "Jump total", Rect2(832, 325, 247, 95), 34, ICE, BOLD)
	words(result(), Rect2(1096, 325, 277, 95), 51, MINT)


func _join_picture() -> void:
	var target := "Target %d%s" % [upper, unit] if not _intro else _intro
	words(target, Rect2(10, 10, 1380, 76), 43, MINT)
	var start_x := 66
	var scale_x := 1268.0 / upper
	panel(Rect2(start_x - 8, 105, 1284, 161), WELL, TRIM)
	var left := Rect2(start_x, 113, lead * scale_x, 145)
	var right := Rect2(left.end.x, 113, join * scale_x, 145)
	var length := not unit.is_empty()
	panel(left.grow(-3), _strip if length else BLUE, ICE, 15, 3)
	panel(right.grow(-3), WHITE if length else PURPLE, ICE, 15, 3)
	words(str(lead) + unit, left.grow(-9), 46, INK if length else WHITE)
	words(str(join) + unit, right.grow(-9), 46, INK if length else WHITE)
	draw_line(Vector2(1334, 96), Vector2(1334, 276), MINT, 5)
	key(first, "Join both parts", BLUE, 41, "Plus")
