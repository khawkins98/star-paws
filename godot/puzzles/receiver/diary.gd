extends "res://puzzles/receiver/paint.gd"


## A portable logbook. Four corners at the spine and edge of the
## turning page stay on the same semicircle as the leaf flips.
func _draw() -> void:
	glow_floor(198, 107)
	var cover := BLUE if id < 108 else Color("8c4ed1")
	var marker := Color("fb5176")
	draw_set_transform(Vector2(152, 115))
	box(Rect2(-131, -63, 262, 142), 16, INK)
	box(Rect2(-127, -59, 254, 133), 12, cover)
	box(Rect2(-21, -47, 42, 128), 19, INK)
	box(Rect2(-17, -44, 34, 120), 16, cover.darkened(.2))
	for side: int in [-1, 1]:
		draw_set_transform(Vector2(152, 115), 0, Vector2(side, 1))
		poly([0, -51, 28, -67, 114, -67, 114, 60, 22, 60, 0, 66], INK)
		poly([2, -51, 26, -67, 111, -65, 111, 56, 22, 56, 2, 63], SHELL)
		poly([2, -52, 27, -71, 109, -71, 109, 48, 25, 48, 2, 54], MILK)
		poly([2, -52, 27, -71, 15, -52, 15, 51, 2, 54], Color("f0d7b6"))
		line(Vector2(26, -28), Vector2(95, -28), cover, 5)
		for j in 4:
			var change := int(alternate) if beat > .55 else int(not alternate)
			var stop := 91 - ((j + 1 + change) * 7 % 21) if side > 0 else 85 - ((j + change) * 13 % 15)
			line(Vector2(27, -11 + j * 14), Vector2(stop, -11 + j * 14), Color("7480a7"), 4)
		if side > 0:
			glint(Vector2(49, -51), 12, BRASS)
			glint(Vector2(67, -57), 6, YELLOW)
			glint(Vector2(80, -45), 7, BRASS)
		else:
			poly([61, -71, 84, -71, 84, -36, 72, -46, 61, -36], marker)
			line(Vector2(66, -64), Vector2(66, -53), Color("ffc79d"), 3)
	draw_set_transform(Vector2(152, 115))
	# Project a rigid rotating leaf, letting the loose corner bow.
	var angle := lift * PI
	var x := 106 * cos(angle)
	var y := 30 * sin(angle)
	if absf(x) > 2 and pulse > .001:
		var paper := MILK.lerp(Color("ffdea3"), sin(angle))
		poly([0, -50, x * .26, -70 - y * .26, x, -70 - y, x, 48 - y, x * .22, 48 - y * .22, 0, 54], paper)
		line(Vector2(x, -70 - y), Vector2(x, 48 - y), Color("f5c678"), 3)
		for j in 4:
			line(
				Vector2(x * .26, -11 + j * 14 - y * .26),
				Vector2(x * .85, -11 + j * 14 - y * .85),
				Color("8a8ca4"),
				3
			)
	# A gold clasp tracks the side now open.
	var tag := Vector2(73 - lift * 146, 65)
	box(Rect2(tag - Vector2(14, 12), Vector2(28, 24)), 5, INK)
	box(Rect2(tag - Vector2(11, 9), Vector2(22, 18)), 4, YELLOW)
	dot(tag, 5, BRASS)
