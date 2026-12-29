extends "res://puzzles/receiver/paint.gd"

## The passage gives different directions or emblems in each version.
## The scan always lights every destination together, including distractors.
const LEGENDS := [
	[["Echo Woods", "pine"], ["Echo Caves", "cave"], ["Moon Caves", "moon"]],
	[["Echo Falls", "north"], ["Ice Caves", "east"], ["Echo Caves", "south"]],
	[["Echo Caves", "shell"], ["Echo Bay", "nut"], ["Ice Caves", "leaf"]],
	[["Echo Hill", "moon"], ["Echo Caves", "key"], ["Star Caves", "sun"]]
]
const PINS := [Vector2(45, 43), Vector2(260, 113), Vector2(45, 183)]
const LABEL_SIZE := 26
const LABEL_WIDTH := 167
var legend: Array


func read_map(passage: String) -> void:
	var index := 0
	if passage.contains("Echo Falls"):
		index = 1
	elif passage.contains("Echo Bay"):
		index = 2
	elif passage.contains("Echo Hill"):
		index = 3
	legend = LEGENDS[index]
	var names := PackedStringArray()
	for pair: Array in legend:
		names.append("%s, %s" % pair)
	accessibility_name = "Map. " + ". ".join(names)


func _icon(key: String) -> void:
	match key:
		"north", "east", "south":
			var angle := 0.0 if key == "north" else PI * .5 if key == "east" else PI
			var tip := Vector2.UP.rotated(angle) * 14
			line(-tip, tip, MILK, 6)
			for side: int in [-1, 1]:
				line(tip, tip - tip.rotated(side * .77), YELLOW, 6)
		"pine":
			line(Vector2(0, 8), Vector2(0, 15), YELLOW, 6)
			poly([-16, 10, -8, 0, -12, 0, 0, -17, 12, 0, 8, 0, 16, 10], CYAN)
			poly([0, -17, 12, 0, 8, 0, 16, 10, 0, 10], Color("1bbf9d"))
		"cave":
			poly([-18, 11, -14, -2, -4, -12, 6, -13, 15, -5, 18, 11], Color("9ab7fa"))
			poly([-14, -2, -4, -12, 6, -13, 15, -5, 8, -7, 4, -4, -4, -7], MILK)
			poly([-9, 11, -8, 2, -2, -4, 5, -2, 9, 3, 11, 11], INK)
		"moon":
			dot(Vector2(-1, 0), 15, MILK)
			dot(Vector2(5, -5), 13, INK)
			glint(Vector2(9, -6), 6, YELLOW)
		"sun":
			for i in 8:
				var p := Vector2.UP.rotated(i * TAU / 8)
				line(p * 13, p * 17, YELLOW, 3)
			dot(ZERO, 9, YELLOW)
		"shell":
			for i in range(-2, 3):
				var top := Vector2(0, 10) + Vector2.UP.rotated(i * .29) * (22 - absi(i) * 2)
				line(Vector2(0, 10), top, Color("ffadc0"), 10)
			for i in range(-2, 2):
				var vec := Vector2.UP.rotated((i + .5) * .29)
				line(Vector2(0, 9) + vec * 4, Vector2(0, 9) + vec * 17, Color("b4346a"), 1.8)
			line(Vector2(-5, 13), Vector2(5, 13), MILK, 4)
		"nut":
			line(Vector2(0, -10), Vector2(5, -16), YELLOW, 5)
			oval(Vector2(0, 2), 11, 13, BRASS)
			poly([-5, 11, 5, 11, 0, 17], BRASS)
			oval(Vector2(0, -6), 14, 6, Color("ffbb3c"))
			line(Vector2(-11, -4), Vector2(11, -4), YELLOW, 6)
			line(Vector2(-6, 1), Vector2(-5, 6), MILK, 3)
		"leaf":
			poly([-9, 10, -13, 2, -10, -6, 1, -11, 15, -14, 13, 1, 7, 9, 0, 13], CYAN)
			line(Vector2(-13, 15), Vector2(7, -6), Color("187868"), 3)
			line(Vector2(-1, 2), Vector2(-1, -6), Color("187868"), 2)
		"key":
			arc(Vector2(8, -8), 7, 0, TAU, YELLOW, 5)
			line(Vector2(3, -3), Vector2(-13, 13), YELLOW, 5)
			for i in [8, 13]:
				line(Vector2(-i, i), Vector2(-i + 5, i + 5), YELLOW, 4)


func _draw() -> void:
	box(Rect2(7, 6, 290, 214), 21, Color("051c49"))
	box(Rect2(10, 9, 284, 208), 19, Color("0a6587"))
	# Small archipelagos are visible beyond the route. No geographic
	# feature indicates a preferred destination.
	for i in 10:
		var step := 23 + i * 28
		draw_line(Vector2(step, 17), Vector2(step, 209), Color("32829a"), 1, true)
	for j in 7:
		var step := 29 + j * 28
		draw_line(Vector2(16, step), Vector2(287, step), Color("32829a"), 1, true)
	for p: Vector2 in [Vector2(265, 34), Vector2(35, 115), Vector2(266, 187)]:
		for d: int in [0, 1]:
			var q := p + Vector2(-14 if not d else 8, -3 if not d else 4)
			dot(q, 17, Color("46c7c1"))
			dot(q, 14, Color("208986"))
			dot(q + Vector2(-2, -3), 11, Color("4bbfa6"))
	var route := CYAN.lerp(YELLOW, lift)
	for i in 2:
		var path := 82 + i * 66
		draw_dashed_line(Vector2(45, path), Vector2(260, path), route, 3, 6, true, true)
		draw_line(PINS[i], Vector2(PINS[i].x, path), route, 3, true)
		draw_line(PINS[i + 1], Vector2(PINS[i + 1].x, path), route, 3, true)
	for i in 3:
		var pin: Vector2 = PINS[i]
		var x := 63 if i == 1 else 74
		# Keep the edge of the scan behind the letters as it expands.
		if pulse > .01:
			arc(pin, 26 + beat * 15, 0, TAU, Color(MILK, pulse), 4)
		box(Rect2(x - 5, pin.y - 21, LABEL_WIDTH + 10, 43), 13, Color("072853"))
		draw_string(
			UI.BOLD,
			Vector2(x, pin.y + 9),
			legend[i][0],
			HORIZONTAL_ALIGNMENT_CENTER,
			LABEL_WIDTH,
			LABEL_SIZE,
			MILK
		)
		dot(pin, 29, INK)
		dot(pin, 26, route)
		dot(pin, 22, INK)
		draw_set_transform(pin)
		_icon(legend[i][1])
		draw_set_transform(ZERO)
