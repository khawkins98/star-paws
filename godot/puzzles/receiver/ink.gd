extends "res://puzzles/receiver/paint.gd"


## A quill dips into the Ink River supply.
func _draw() -> void:
	glow_floor(199, 99)
	var base := Vector2(129, 113)
	var dip := smoothstep(.0, .31, beat) - smoothstep(.31, .77, beat)
	var angle := .78 + lift * .3
	var purple := Color("923dfe")
	# Faceted bottle and gold neck.
	draw_set_transform(base)
	poly([-39, -6, 39, -6, 71, 22, 63, 79, 44, 90, -44, 90, -63, 79, -71, 22], INK)
	poly([-37, -4, 37, -4, 65, 21, 59, 76, 41, 85, -41, 85, -59, 76, -65, 21], SKY)
	poly([-47, 22, 47, 22, 43, 78, -43, 78], BLUE)
	poly([-35, 4, 35, 4, 47, 22, -47, 22], SHELL)
	poly([-61, 29, 60, 29, 54, 71, 39, 81, -39, 81, -54, 71], NIGHT)
	poly([-44, 29, 44, 29, 39, 77, -39, 77], Color("5520ac"))
	box(Rect2(-42, 29, 84, 36), 6, purple)
	oval(Vector2(0, 29), 60, 7, Color("9f62ff"))
	oval(Vector2(0, 29), 44, 4, Color("6d27e1"))
	line(Vector2(-54, 21), Vector2(-38, 9), MILK, 5)
	line(Vector2(-54, 37), Vector2(-51, 54), CYAN, 4)
	glint(Vector2(0, 55), 15, MILK)
	glint(Vector2(16, 45), 6, YELLOW)
	box(Rect2(-43, -22, 86, 24), 6, INK)
	box(Rect2(-40, -18, 80, 17), 4, BRASS)
	oval(Vector2(0, -17), 42, 11, INK)
	oval(Vector2(0, -17), 39, 8, YELLOW)
	oval(Vector2(0, -17), 32, 6, NIGHT)
	oval(Vector2(0, -15), 29, 4, purple)
	# The nib passes behind the front rim, which masks its tip.
	draw_set_transform(base + Vector2(-1, -18 + 6 * dip), angle, Vector2(.97, .77))
	line(Vector2(0, 0), Vector2(0, -92), INK, 9)
	line(Vector2(0, 0), Vector2(0, -92), YELLOW, 5)
	poly(
		[
			0,
			-36,
			-23,
			-58,
			-26,
			-108,
			-16,
			-98,
			-21,
			-123,
			-5,
			-148,
			11,
			-139,
			22,
			-125,
			27,
			-85,
			16,
			-89,
			24,
			-71,
			17,
			-53
		],
		INK
	)
	poly(
		[
			0,
			-40,
			-19,
			-60,
			-22,
			-99,
			-10,
			-89,
			-17,
			-122,
			-1,
			-141,
			14,
			-129,
			22,
			-91,
			10,
			-97,
			20,
			-72,
			13,
			-56
		],
		CYAN
	)
	poly([0, -40, 0, -141, 14, -129, 22, -91, 10, -97, 20, -72, 13, -56], Color("13b2c6"))
	line(Vector2(0, -32), Vector2(0, -124), MILK, 4)
	line(Vector2(-8, -114), Vector2(-4, -127), MILK, 3)
	draw_set_transform(base)
	draw_ellipse_arc(Vector2(0, -17), 36, 8, 0, PI, 35, YELLOW, 5, true)
	if beat > .28 and beat < .97:
		var t := (beat - .28) / .69
		for j in 5:
			var side := 1 if j % 2 else -1
			var p := Vector2(side * (35 + 14 * j) * t, -17 - (31 + j * 6) * 4 * t * (1 - t))
			dot(p, 8 * (1 - t), purple)
			dot(p - Vector2(2, 2), 3 * (1 - t), SHELL)
