extends "res://puzzles/receiver/paint.gd"


## Flick's family photo is described in the story. The camera has a
## focusing lens and a mechanical shutter button, with no flash.
func _draw() -> void:
	glow_floor(194, 114)
	# Top controls. The shutter button springs back up.
	var shutter := Vector2(68, 56 + 8 * pulse)
	box(Rect2(shutter.x - 20, shutter.y - 16, 40, 28), 7, INK)
	box(Rect2(shutter.x - 16, shutter.y - 12, 32, 20), 5, BRASS)
	box(Rect2(shutter.x - 16, shutter.y - 12, 32, 10), 4, YELLOW)
	box(Rect2(113, 28, 92, 55), 11, INK)
	box(Rect2(117, 33, 84, 53), 9, SKY)
	box(Rect2(117, 39, 84, 44), 7, BLUE)
	box(Rect2(129, 43, 60, 28), 6, INK)
	box(Rect2(133, 47, 52, 18), 4, NIGHT)
	line(Vector2(142, 59), Vector2(149, 52), CYAN, 4)
	line(Vector2(155, 59), Vector2(162, 52), CYAN, 4)
	# Rounded case with a soft grip and a little framing window.
	box(Rect2(32, 59, 240, 133), 23, INK)
	box(Rect2(37, 64, 230, 124), 19, NIGHT)
	box(Rect2(37, 63, 230, 118), 19, SKY)
	box(Rect2(37, 69, 230, 106), 16, BLUE)
	box(Rect2(32, 59, 67, 133), 17, INK)
	box(Rect2(37, 64, 57, 123), 14, Color("12878b"))
	box(Rect2(37, 64, 57, 114), 14, CYAN)
	box(Rect2(37, 70, 51, 106), 12, Color("14baa8"))
	line(Vector2(48, 89), Vector2(48, 122), CYAN, 6)
	box(Rect2(219, 78, 41, 31), 7, INK)
	box(Rect2(224, 83, 31, 20), 4, MILK)
	box(Rect2(224, 83, 16, 20), 4, SHELL)
	# Lens ring and the reflection sliding across the glass.
	var center := Vector2(156, 127)
	draw_set_transform(center, 0, Vector2.ONE * (1. + .085 * pulse))
	dot(ZERO, 65, INK)
	dot(ZERO, 60, BRASS)
	dot(Vector2(0, -2), 58, YELLOW)
	dot(ZERO, 52, INK)
	dot(ZERO, 47, Color("283d8a"))
	dot(ZERO, 40, Color("06194b"))
	dot(ZERO, 32 - 17 * lift, Color("265add"))
	dot(ZERO, 21 - 13 * lift, INK)
	oval(Vector2(-15 + 27 * lift, -18), 19, 10, Color("67edff"))
	oval(Vector2(-18 + 27 * lift, -20), 13, 6, MILK)
	arc(ZERO, 34, .55, 1.56, SKY, 5)
	arc(ZERO, 56, .45 + 1.6 * lift, 1.21 + 1.6 * lift, MILK, 4)
