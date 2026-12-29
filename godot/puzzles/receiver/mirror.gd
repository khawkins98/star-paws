extends "res://puzzles/receiver/paint.gd"


## An ice mirror from Mirror Vale, swivelled on two brass pins.
func _draw() -> void:
	glow_floor(206)
	box(Rect2(40, 183, 224, 25), 11, INK)
	box(Rect2(44, 187, 216, 16), 7, BLUE)
	box(Rect2(48, 187, 208, 8), 4, SHELL)
	for side: int in [-1, 1]:
		var pin := Vector2(152 + side * 96, 101)
		var foot := Vector2(152 + side * 78, 180)
		line(pin, foot, INK, 28)
		line(pin, foot, BLUE, 20)
		line(pin + Vector2(-4, 0), foot + Vector2(-4, 0), SKY, 6)
		line(pin, Vector2(152, 101), INK, 12)
		line(pin, Vector2(152, 101), BRASS, 6)
		dot(pin, 17, INK)
		dot(pin, 13, YELLOW)
		bolt(pin, 8)
		glint(Vector2(152 + side * 89, 47), 7 + pulse * 5, MILK)
		glint(Vector2(152 + side * 110, 63), 4, CYAN)
	# The rim turns first. The reflection sweeps across the inside.
	var tilt := (lift - .5) * .24
	var lens := Vector2(152, 96)
	draw_set_transform(lens, tilt, Vector2(1. - pulse * .21, 1))
	oval(ZERO, 72, 86, INK)
	oval(ZERO, 68, 82, BRASS)
	oval(Vector2(0, -3), 65, 78, YELLOW)
	oval(ZERO, 58, 72, INK)
	oval(ZERO, 54, 68, BLUE)
	oval(Vector2(5, -4), 45, 60, SKY)
	poly([-51, 1, -45, -31, 17, -62, 36, -47], CYAN)
	poly([-48, 20, -50, 13, 39, -37, 44, -31], CYAN)
	poly([-31, 47, 45, -8, 46, 22, 0, 62], Color("b1f8ff"))
	var mark := Vector2(17 - 34 * lift, -2)
	dot(mark, 29, Color(DARK, .66))
	halo(mark, 43, CYAN)
	for i in 6:
		var arm := Vector2.UP.rotated(i * TAU / 6)
		line(mark, mark + arm * 23, MILK, 4)
		for side: int in [-1, 1]:
			line(mark + arm * 11, mark + arm * 11 + arm.rotated(side * .82) * 9, CYAN, 3)
	dot(mark, 4, MILK)
	glint(Vector2(-41, -48), 11 + pulse * 5, MILK)
	glint(Vector2(36, 54), 8, CYAN)
