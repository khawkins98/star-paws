extends "res://puzzles/receiver/paint.gd"


## A brass bell on a sprung bracket.
func _draw() -> void:
	glow_floor(207, 85)
	for side: int in [-1, 1]:
		var dir := .0 if side > 0 else PI
		for i in 2:
			var r := 97 + i * 16 + beat * 10
			arc(CORE, r, dir - .42, dir + .42, CYAN.lerp(MILK, pulse), 6 - i)
		glint(Vector2(152 + side * 96, 53), 6 + pulse * 5, YELLOW)
	var sway := sin(beat * PI * 6) * .27 * pulse
	draw_set_transform(Vector2(152, 39), sway + .08 * (lift - .5))
	# Pendulum lags the shell by half a swing.
	var pendulum := Vector2.UP.rotated(PI - .34 * sin(beat * PI * 6 - 1) * pulse) * 128
	line(Vector2(0, 63), pendulum, DARK, 10)
	dot(pendulum, 22, INK)
	dot(pendulum, 18, BRASS)
	dot(pendulum + Vector2(-2, 3), 13, YELLOW)
	dot(pendulum + Vector2(-7, 7), 4, MILK)
	# Brass crown, flared bell and lip.
	dot(ZERO, 24, INK)
	dot(ZERO, 20, BRASS)
	arc(ZERO, 17, 2.65, 5.25, YELLOW, 6)
	dot(ZERO, 10, DARK)
	dot(Vector2(0, 63), 58, INK)
	poly([-58, 63, 58, 63, 65, 99, 81, 118, -81, 118, -65, 99], INK)
	dot(Vector2(0, 63), 53, BRASS)
	poly([-53, 63, 53, 63, 59, 99, 74, 120, -74, 120, -59, 99], BRASS)
	dot(Vector2(-6, 60), 48, YELLOW)
	poly([-54, 59, 39, 59, 38, 95, 52, 115, -67, 115, -59, 99], YELLOW)
	poly([-35, 95, 18, 95, 25, 110, -39, 110], Color("ffe77f"))
	arc(Vector2(-2, 60), 40, 3.55, 4.27, MILK, 8)
	dot(Vector2(-41, 52), 4, MILK)
	bolt(Vector2(-42, 87))
	bolt(Vector2(42, 87))
	box(Rect2(-80, 108, 160, 29), 11, INK)
	box(Rect2(-77, 111, 154, 21), 8, BRASS)
	box(Rect2(-77, 111, 154, 11), 6, YELLOW)
	line(Vector2(-69, 115), Vector2(-27, 115), MILK, 4)
	# Speaker grille.
	dot(Vector2(0, 73), 31, BRASS)
	dot(Vector2(0, 71), 29, INK)
	arc(Vector2(0, 71), 25, 3.1, 5.6, NIGHT, 3)
	for j in 5:
		var x := (j - 2) * 8
		var amount := 5. + 10. * absf(sin(beat * PI * 8 + j * 1.1))
		line(Vector2(x, 71 - amount), Vector2(x, 71 + amount), CYAN, 4)
