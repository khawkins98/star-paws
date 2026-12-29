extends "res://puzzles/receiver/paint.gd"


## An orrery in the Starlight Archive. The little satellite crosses
## behind the globe on the far side of the tilted ring.
func _moon(point: Vector2) -> void:
	dot(point, 17, INK)
	dot(point, 14, BLUE)
	dot(point + Vector2(-2, -2), 12, CYAN)
	dot(point + Vector2(-5, -6), 5, MILK)
	halo(point, 27, CYAN)


func _draw() -> void:
	glow_floor(207, 85)
	glint(Vector2(50, 49), 7 + 3 * pulse, CYAN)
	glint(Vector2(69, 23), 4, MILK)
	glint(Vector2(260, 157), 5, CYAN)
	glint(Vector2(243, 175), 10 + 5 * pulse, MILK)
	# Pedestal and graduated vertical arc.
	box(Rect2(130, 152, 44, 52), 8, INK)
	box(Rect2(135, 154, 34, 44), 8, BRASS)
	box(Rect2(141, 155, 12, 43), 4, YELLOW)
	box(Rect2(82, 185, 140, 24), 9, INK)
	box(Rect2(86, 189, 132, 15), 6, BRASS)
	box(Rect2(90, 189, 124, 8), 4, YELLOW)
	draw_set_transform(Vector2(152, 97), -.43)
	arc(ZERO, 80, -1.7, 1.76, INK, 17)
	arc(ZERO, 80, -1.7, 1.76, BRASS, 10)
	arc(ZERO, 77, -1.7, 1.76, YELLOW, 5)
	for i in 11:
		var ray := Vector2.RIGHT.rotated(-1.3 + i * .26)
		line(ray * 77, ray * 83, INK, 2)
	line(Vector2(0, -85), Vector2(0, 85), YELLOW, 7)
	var phase := lift * PI * 1.6 - .42
	var satellite := Vector2(-110 * cos(phase), 35 * sin(phase))
	draw_ellipse_arc(ZERO, 110, 35, PI, TAU, 48, YELLOW, 7, true)
	if satellite.y < 0:
		_moon(satellite)
	# Polar ice, equatorial storms and a crescent of shade.
	dot(ZERO, 68, INK)
	dot(ZERO, 63, Color("d63270"))
	dot(Vector2(-4, -5), 56, Color("ff6846"))
	poly([-53, -32, -22, -48, 32, -51, 44, -43, 12, -40, -15, -35], Color("ffad3f"))
	poly([-61, -8, -25, -23, 54, -26, 58, -16, -25, -9, -57, 8], Color("ffbb39"))
	oval(Vector2(-13, -16), 18, 9, YELLOW)
	oval(Vector2(-13, -16), 8, 4, BRASS)
	arc(ZERO, 56, 3.8, 4.52, MILK, 6)
	dot(Vector2(-49, -24), 3, MILK)
	draw_ellipse_arc(ZERO, 110, 35, 0, PI, 48, INK, 15, true)
	draw_ellipse_arc(ZERO, 110, 35, 0, PI, 48, BRASS, 9, true)
	draw_ellipse_arc(ZERO, 110, 32, 0, PI, 48, YELLOW, 5, true)
	if satellite.y >= 0:
		_moon(satellite)
