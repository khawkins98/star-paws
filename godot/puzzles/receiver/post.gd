extends "res://puzzles/receiver/paint.gd"


## Sealed reports on Wick's pneumatic mail tray. A tap launches the
## envelope on a short hop. All the clues stay inside the passage.
func _draw() -> void:
	glow_floor(206)
	# Compressed-air jets.
	box(Rect2(48, 148, 208, 55), 19, INK)
	box(Rect2(53, 153, 198, 45), 16, NIGHT)
	box(Rect2(53, 148, 198, 42), 16, BLUE)
	oval(Vector2(152, 147), 104, 21, INK)
	oval(Vector2(152, 147), 98, 17, SKY)
	oval(Vector2(152, 147), 86, 10, INK)
	for x in [69, 235]:
		bolt(Vector2(x, 175))
	# Vent slots stay dark. Status lights could suggest an all-clear.
	for i in 11:
		var x := 92 + i * 12
		line(Vector2(x, 174), Vector2(x - 3, 183), SKY, 6)
		line(Vector2(x, 172), Vector2(x - 3, 181), INK, 6)
	# Air streams converge beneath the paper.
	for side: int in [-1, 1]:
		var start := Vector2(152 + side * 64, 137)
		var rise := 22 + 15 * lift + 26 * pulse
		for i in 2:
			var p := start + Vector2(-side * 13 * i, 6 * i)
			line(p, p + Vector2(side * 7, -rise + 5 * i), CYAN, 4)
		glint(Vector2(152 + side * 116, 90 - 36 * pulse), 8 + pulse * 5, YELLOW)
		glint(Vector2(152 + side * 103, 76 - 36 * pulse), 4, MILK)
	# Folded paper, edge stitching and a wax seal.
	var hop := 4 * beat * (1. - beat)
	var center := Vector2(152, 84 - 10 * lift - 15 * hop)
	draw_set_transform(center, .18 * (lift - .5) + .07 * sin(beat * TAU) * pulse)
	box(Rect2(-88, -49, 176, 98), 12, INK)
	box(Rect2(-84, -44, 168, 88), 8, SHELL)
	poly([-81, 39, 0, -12, 81, 39], Color("899ac6"))
	poly([-74, 40, 0, -5, 74, 40], MILK)
	poly([-82, -36, 82, -36, 0, 26], Color("899ac6"))
	poly([-81, -40, 81, -40, 0, 17], MILK)
	for i in 10:
		var x := i * 15 - 72
		line(Vector2(x, -36), Vector2(x + 6, -36), BLUE if i % 2 else CHERRY, 4)
	var seal := Vector2(0, 8)
	dot(seal, 21, INK)
	dot(seal, 18, Color("be2c59"))
	dot(seal - Vector2(0, 2), 15, CHERRY)
	arc(seal, 11, 3.8, 4.8, MILK, 3)
	glint(seal, 9, YELLOW)
