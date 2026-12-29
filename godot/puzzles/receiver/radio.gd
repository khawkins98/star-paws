extends "res://puzzles/receiver/paint.gd"


## The aerial pivots and a waveform travels across the display.
func _draw() -> void:
	glow_floor(202)
	var housing := Color("9b60e3") if id >= 72 else BLUE
	var trim := housing.lightened(.44)
	# Motorised aerial and receiver dish.
	draw_set_transform(Vector2(95, 99), -.49 + .98 * lift)
	line(ZERO, Vector2(0, -29), INK, 19)
	line(ZERO, Vector2(0, -29), SKY, 11)
	oval(Vector2(0, -39), 56, 31, INK)
	oval(Vector2(0, -41), 51, 29, trim)
	oval(Vector2(0, -45), 52, 25, BLUE)
	oval(Vector2(0, -49), 56, 20, INK)
	oval(Vector2(0, -49), 52, 16, MILK)
	oval(Vector2(0, -47), 46, 13, SKY)
	oval(Vector2(0, -45), 39, 9, NIGHT)
	line(Vector2(0, -44), Vector2(0, -73), INK, 9)
	line(Vector2(0, -44), Vector2(0, -73), MILK, 4)
	var tip := Vector2(0, -73)
	halo(tip, 23, YELLOW)
	dot(tip, 13, INK)
	dot(tip, 10, BRASS)
	dot(tip + Vector2(0, -2), 8, YELLOW)
	dot(tip + Vector2(-3, -4), 3, MILK)
	draw_set_transform(ZERO)
	for i in 3:
		var start := Vector2(193, 75)
		var radius := 20 + i * 18 + pulse * 10
		arc(start, radius, -1.47, -.23, CYAN, 7)
	dot(Vector2(193, 75), 6, CYAN)
	# Cabinet.
	box(Rect2(37, 84, 230, 121), 27, INK)
	box(Rect2(42, 88, 220, 110), 23, housing.darkened(.27))
	box(Rect2(42, 88, 220, 103), 23, trim)
	box(Rect2(42, 93, 220, 98), 21, housing)
	for x in [55, 249]:
		bolt(Vector2(x, 106))
		bolt(Vector2(x, 176))
	box(Rect2(66, 104, 121, 75), 16, INK)
	box(Rect2(70, 108, 113, 67), 13, SKY)
	box(Rect2(73, 111, 107, 61), 10, INK)
	for j in 5:
		var x := 86 + j * 20
		draw_line(Vector2(x, 116), Vector2(x, 166), NIGHT, 1)
	for y in [126, 142, 158]:
		draw_line(Vector2(75, y), Vector2(178, y), NIGHT, 1)
	var path := PackedVector2Array()
	for i in 51:
		var x := 77 + i * 2
		var w := i * .31 - lift * 3.2 - beat * TAU
		var y := sin(w) * (8. + 14. * pow(sin(w * .59), 2))
		path.append(Vector2(x, 142 + y))
	draw_polyline(path, CYAN, 4, true)
	# Knob and signal meter.
	var knob := Vector2(218, 132)
	dot(knob + Vector2(0, 4), 29, DARK)
	dot(knob, 28, INK)
	dot(knob, 24, BRASS)
	dot(knob + Vector2(-1, -3), 21, YELLOW)
	arc(knob, 18, 3.5, 4.44, MILK, 4)
	line(knob, knob + Vector2.UP.rotated(lift * 2.95 - 1.3) * 18, DARK, 5)
	box(Rect2(196, 166, 45, 11), 5, DARK)
	for i in 4:
		dot(Vector2(203 + i * 10, 171), 3, MILK if i < 2 else CYAN)
