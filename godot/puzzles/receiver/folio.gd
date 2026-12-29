extends "res://puzzles/receiver/paint.gd"


## A little flying book from the canopy. Its paper wings pivot on the spine.
func _wing(side: int, joint: Vector2, fold: float) -> void:
	draw_set_transform(joint, side * fold, Vector2(side, 1))
	# Feathers overlap at the shoulder and fan out at the tips.
	for i in 3:
		var tip := Vector2(49 + 14 * i, 30 - 28 * i)
		line(Vector2(17, 0), tip, INK, 30)
	for i in 3:
		var tip := Vector2(49 + 14 * i, 30 - 28 * i)
		line(Vector2(17, 0), tip, SHELL, 22)
		line(Vector2(17, -4), tip - Vector2(1, 4), MILK, 14)
	if id == 111 and side < 0:
		dot(Vector2(65, -22), 6, Color("8663bd"))
	draw_set_transform(ZERO)


func _draw() -> void:
	glow_floor(205, 83)
	var flutter := pulse * sin(beat * TAU * 3)
	var centre := CORE + Vector2(0, -6 - 20 * pulse + 5 * flutter)
	for side: int in [-1, 1]:
		var angle := .24 - lift * .7 + flutter * .42
		_wing(side, centre + Vector2(side * 51, 3), angle)
		glint(Vector2(152 + side * 87, 45 - side * 9), 8 + 6 * pulse, YELLOW)
		glint(Vector2(152 + side * 114, 170 + side * 9), 4 + 6 * pulse, CYAN)
	draw_set_transform(centre, .14 * (lift - .5))
	# Book block, ribbon and bindings.
	box(Rect2(-63, -66, 126, 139), 14, INK)
	box(Rect2(-56, -58, 115, 126), 9, Color("5860dc"))
	box(Rect2(-59, -60, 113, 122), 10, SHELL)
	line(Vector2(-44, 57), Vector2(45, 57), MILK, 3)
	poly([18, 48, 38, 48, 38, 82, 28, 75, 18, 82], CHERRY)
	box(Rect2(-63, -73, 126, 129), 14, INK)
	box(Rect2(-59, -69, 118, 121), 11, Color("12a69e"))
	box(Rect2(-54, -65, 107, 113), 10, Color("1bdab8"))
	box(Rect2(-43, -58, 90, 100), 6, Color("07878b"))
	box(Rect2(-40, -55, 84, 94), 4, Color("0bb59d"))
	box(Rect2(-59, -69, 17, 121), 7, NIGHT)
	line(Vector2(-54, -62), Vector2(-54, 42), BLUE, 5)
	for y in [-53, 30]:
		box(Rect2(-59, y, 16, 10), 3, YELLOW)
	poly([25, -67, 57, -67, 57, -35], YELLOW)
	poly([25, 49, 57, 49, 57, 17], YELLOW)
	glint(Vector2(3, -38), 12, MILK)
	# A blink in the middle of the hop.
	for side: int in [-1, 1]:
		var eye := Vector2(3 + side * 20, -8)
		if beat > .39 and beat < .55:
			arc(eye, 8, PI, TAU, INK, 4)
		else:
			oval(eye, 8, 11, INK)
			dot(eye + Vector2(-2, -4), 3, MILK)
		oval(eye + Vector2(side * 6, 15), 8, 4, Color("ff96ac"))
	arc(Vector2(3, 3), 9, .23, PI - .23, INK, 4)
