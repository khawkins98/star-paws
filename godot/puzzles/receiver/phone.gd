extends "res://puzzles/receiver/paint.gd"

## Flick's line home. A tap spins the dial and rocks the handset.
## There are no letters, faces or family emblems on the phone.
const JADE := Color("158b85")
const MINT := Color("26cfac")


func _draw() -> void:
	glow_floor(202)
	# A spring cord curls behind the case.
	var wire := PackedVector2Array()
	for i in 121:
		var t := i / 120.
		var turn := t * TAU * 7
		wire.append(
			Vector2(
				50 - 21 * sin(t * PI) + 8 * cos(turn), 75 + 109 * t + 7 * sin(turn) - pulse * 14 * (1. - t)
			)
		)
	draw_polyline(wire, INK, 10, true)
	draw_polyline(wire, Color("d9b2ff"), 4, true)
	# Bakelite shell and a brass rotary dial.
	draw_set_transform(Vector2(152, 143))
	poly([-107, 34, -65, -57, 65, -57, 107, 34, 107, 56, -107, 56], INK)
	poly([-102, 35, -61, -52, 61, -52, 102, 35, 102, 51, -102, 51], JADE)
	poly([-99, 31, -55, -52, 55, -52, 99, 31], MINT)
	line(Vector2(-63, -24), Vector2(-83, 18), CYAN, 6)
	box(Rect2(-111, 32, 222, 27), 11, INK)
	box(Rect2(-106, 36, 212, 15), 6, JADE)
	line(Vector2(-96, 39), Vector2(96, 39), CYAN, 4)
	dot(ZERO, 52, INK)
	dot(ZERO, 47, BRASS)
	dot(Vector2(0, -2), 45, YELLOW)
	var angle := lift * .28 + pulse * 2.7
	for i in 10:
		var pos := Vector2.DOWN.rotated(i * .54 + angle) * 34.
		dot(pos, 8, BRASS)
		dot(pos - Vector2(0, 1.8), 6.5, INK)
	dot(ZERO, 21, INK)
	dot(ZERO, 17, MILK)
	arc(ZERO, 11, angle - 2, angle + 1.6, JADE, 5)
	line(Vector2(27, 27), Vector2(44, 40), INK, 10)
	line(Vector2(27, 27), Vector2(44, 40), SHELL, 5)
	# The handset rocks in its cradle.
	var angle_grip := sin(beat * PI * 7) * pulse * .118
	var handle := Vector2(152, 68 - 17 * pulse)
	draw_set_transform(handle, angle_grip)
	box(Rect2(-110, -37, 220, 57), 27, INK)
	box(Rect2(-105, -32, 210, 47), 23, JADE)
	box(Rect2(-105, -32, 210, 39), 21, MINT)
	line(Vector2(-72, -24), Vector2(43, -24), CYAN, 6)
	line(Vector2(53, -24), Vector2(66, -24), MILK, 6)
	for side: int in [-1, 1]:
		draw_set_transform(handle + Vector2(83 * side, 2).rotated(angle_grip), angle_grip + side * .33)
		box(Rect2(-25, -15, 50, 53), 15, INK)
		box(Rect2(-21, -20, 42, 49), 15, JADE)
		box(Rect2(-21, -20, 34, 43), 13, MINT)
		box(Rect2(-36, 11, 72, 25), 10, INK)
		box(Rect2(-31, 15, 62, 15), 6, JADE)
		line(Vector2(-25, 18), Vector2(25, 18), CYAN, 4)
