extends "res://puzzles/receiver/paint.gd"


## A drawing on Wick's bench in Sunforge. Later the real lantern
## comes along to the gate. There is no light puzzle in this window.
func _plan() -> void:
	box(Rect2(29, 18, 246, 190), 16, INK)
	box(Rect2(33, 22, 238, 182), 12, BLUE)
	box(Rect2(39, 28, 226, 170), 8, NIGHT)
	for i in 12:
		var x := 51 + i * 18
		draw_line(Vector2(x, 30), Vector2(x, 196), BLUE, 1, true)
	for j in 9:
		var y := 42 + j * 18
		draw_line(Vector2(41, y), Vector2(264, y), BLUE, 1, true)
	for x in [45, 259]:
		bolt(Vector2(x, 34))
		bolt(Vector2(x, 192))
	# Projected edges and a detachable roof.
	arc(Vector2(152, 71 - lift * 15), 14, PI, TAU, MILK, 3)
	draw_set_transform(Vector2(152, 85 - lift * 15))
	draw_polyline(
		PackedVector2Array(
			[Vector2(-46, 0), Vector2(-19, -18), Vector2(19, -18), Vector2(46, 0), Vector2(-46, 0)]
		),
		MILK,
		3,
		true
	)
	draw_set_transform(ZERO)
	for side: int in [-1, 1]:
		line(Vector2(152 + side * 40, 90), Vector2(152 + side * 35, 149), CYAN, 4)
		line(Vector2(152 + side * 11, 94), Vector2(152 + side * 11, 145), SKY, 2)
	draw_rect(Rect2(110, 153 + lift * 11, 84, 12), MILK, false, 3, true)
	glint(Vector2(152, 120), 18, YELLOW)
	for x in [74, 230]:
		line(Vector2(x, 67), Vector2(x, 149), SHELL, 2)
		for y in [67, 149]:
			line(Vector2(x - 8, y), Vector2(x + 8, y), SHELL, 2)
	for j in 3:
		var y := 91 + j * 17
		draw_dashed_line(Vector2(74, y), Vector2(105, y), SKY, 2, 4, true, true)
		draw_dashed_line(Vector2(199, y), Vector2(230, y), SKY, 2, 4, true, true)


func _moth(body: Vector2) -> void:
	for side: int in [-1, 1]:
		var flutter := pulse * sin(beat * TAU * 4) * .52
		draw_set_transform(body, side * flutter, Vector2(side, 1))
		line(Vector2(2, -7), Vector2(7, -14), CYAN, 2)
		oval(Vector2(11, 7), 10, 7, Color("934be3"))
		oval(Vector2(15, -3), 13, 10, Color("e5a1ff"))
		oval(Vector2(17, -4), 6, 4, Color("a74dda"))
	draw_set_transform(body)
	oval(Vector2.ZERO, 5, 11, INK)
	dot(Vector2(0, -6), 6, INK)
	dot(Vector2(-2, -7), 2, CYAN)
	dot(Vector2(2, -7), 2, CYAN)
	draw_set_transform(ZERO)


func _draw() -> void:
	glow_floor(206, 96)
	if id in [135, 138]:
		_plan()
		return
	var light := YELLOW.lerp(Color("ff94af"), lift)
	halo(CORE, 111, light, .53)
	# Handle, glass and copper frame.
	arc(Vector2(152, 59), 37, PI, TAU, INK, 16)
	arc(Vector2(152, 59), 37, PI, TAU, YELLOW, 8)
	poly([85, 85, 219, 85, 207, 181, 97, 181], INK)
	poly([93, 85, 211, 85, 200, 181, 104, 181], BRASS)
	poly([102, 85, 202, 85, 192, 181, 112, 181], light)
	poly([119, 94, 188, 94, 180, 167, 128, 167], Color(MILK, .62))
	poly([71, 90, 121, 45, 183, 45, 233, 90], INK)
	poly([83, 86, 123, 50, 181, 50, 221, 86], BLUE)
	poly([114, 84, 132, 49, 159, 49, 146, 84], SKY)
	box(Rect2(71, 81, 162, 20), 9, INK)
	box(Rect2(75, 84, 154, 12), 6, BRASS)
	line(Vector2(83, 87), Vector2(219, 87), YELLOW, 5)
	box(Rect2(85, 170, 134, 40), 16, INK)
	box(Rect2(89, 174, 126, 31), 13, BLUE)
	box(Rect2(89, 174, 126, 13), 5, SKY)
	line(Vector2(105, 193), Vector2(198, 193), NIGHT, 5)
	bolt(Vector2(108, 192))
	bolt(Vector2(196, 192))
	glint(Vector2(152, 135), 31 + 6 * pulse, BRASS)
	glint(Vector2(152, 135), 24 + 6 * pulse, MILK)
	glint(Vector2(236, 156), 7 + pulse * 5, MILK)
	glint(Vector2(69, 44), 6 + pulse * 5, YELLOW)
	_moth(Vector2(53, 125 - pulse * 29))
