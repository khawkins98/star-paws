extends "res://puzzles/receiver/paint.gd"


## A cassette with a continuous strip of tape. Wind it back and forth.
func _draw() -> void:
	glow_floor(194)
	draw_set_transform(CORE, -.07 + .14 * lift)
	box(Rect2(-123, -73, 246, 157), 16, INK)
	box(Rect2(-118, -69, 236, 147), 13, NIGHT)
	box(Rect2(-118, -69, 236, 140), 13, SKY)
	box(Rect2(-118, -63, 236, 135), 12, BLUE)
	box(Rect2(-99, -55, 198, 94), 9, INK)
	box(Rect2(-96, -52, 192, 87), 7, MILK)
	for i in 3:
		var stripe: Color = [YELLOW, BRASS, CHERRY][i]
		draw_rect(Rect2(-96, 1 + i * 10, 192, 11), stripe)
	for x in [-107, 107]:
		for y in [-53, 60]:
			bolt(Vector2(x, y))
	line(Vector2(-74, -41), Vector2(7, -41), NIGHT, 5)
	line(Vector2(15, -41), Vector2(30, -41), NIGHT, 5)
	glint(Vector2(66, -40), 8, CHERRY)
	glint(Vector2(78, -36), 5, BRASS)
	box(Rect2(-85, -28, 170, 54), 24, INK)
	box(Rect2(-35, -16, 70, 30), 7, NIGHT)
	for side: int in [-1, 1]:
		var reel := Vector2(side * 59, -1)
		dot(reel, 25, INK)
		dot(reel, 21, SHELL)
		dot(reel, 15, DARK)
		for j in 6:
			var ray := Vector2.RIGHT.rotated(j * TAU / 6 + lift * 4.4)
			line(reel + ray * 10, reel + ray * 17, MILK, 5)
	line(Vector2(-31, 0), Vector2(31, 0), SHELL, 2)
	var mark := -21 + lift * 42
	line(Vector2(mark, -9), Vector2(mark, 9), CYAN, 5)
	poly([-72, 73, -62, 43, 62, 43, 72, 73], INK)
	poly([-67, 70, -58, 47, 58, 47, 67, 70], NIGHT)
	for x in [-48, -25, 25, 48]:
		dot(Vector2(x, 59), 6, INK)
		dot(Vector2(x, 59), 3, SKY)
