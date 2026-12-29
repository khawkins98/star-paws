extends "res://puzzles/receiver/paint.gd"


## Side view of Bit's hand torch. Keep the beam steady over a single
## subject so the player gets no directions from a moving trail.
func _crystal(x: float, y: float, angle: float, length: float, shade: Color) -> void:
	draw_set_transform(Vector2(x, y), angle, Vector2.ONE * length)
	poly([-18, 0, -18, -65, -1, -92, 18, -65, 18, 0], INK)
	poly([-14, -2, -14, -65, 13, -65, 13, -2], shade)
	poly([-13, -65, -1, -85, 14, -65], MILK)
	poly([0, -84, -14, -65, 0, -55], shade.lightened(.48))
	poly([0, -55, 14, -65, 14, -2, 5, -2], shade.darkened(.29))
	line(Vector2(-9, -54), Vector2(-9, -28), Color(MILK, .77), 3)


func _forest() -> void:
	for i in 12:
		var t := i * 5.1
		var point := Vector2(151 + sin(t) * 123, 111 + cos(t + 1) * 83)
		dot(point, 2.4, CYAN)
		halo(point, 13, CYAN)
	for i in 12:
		var x := 34 + i * 21
		draw_set_transform(Vector2(x, 171), .92 * sin(2.1 * i))
		var y := 46.0 + 25.0 * cos(i * 3.)
		var tone := Color("12908f") if i % 2 == 0 else Color("236192")
		poly([0, 5, -18, -12, -12, -y, 3, -y - 5, 14, -29, 12, -16], tone)
		poly([0, 5, 3, -y - 5, 14, -29, 12, -16], tone.darkened(.28))
		line(Vector2(0, 0), Vector2(1, -y * .76), Color("175576"), 3)


func _paw() -> void:
	var shadow := Color("2c2b36")
	oval(Vector2(-110, 7), 20, 15, shadow)
	oval(Vector2(-123, 14), 12, 9, shadow)
	oval(Vector2(-97, 14), 12, 9, shadow)
	for i in 5:
		var point := Vector2(-110, 5) + Vector2.UP.rotated((i - 2) * .54) * 30.
		oval(point, 6.6, 8.7, shadow)


func _draw() -> void:
	var cave := id >= 63
	halo(CORE, 111, SKY, .13)
	if cave:
		_crystal(199, 175, .42, 1.58, Color("5244c6"))
		_crystal(180, 167, -.15, 1.72, Color("3878dd"))
		_crystal(65, 171, -.54, .88, Color("6657d5"))
		_crystal(117, 166, .18, 1.29, Color("289cb2"))
	else:
		_forest()
	draw_set_transform(ZERO)
	oval(Vector2(151, 177), 116, 20, Color(INK, .64))
	var aim := .36 + .14 * lift + sin(beat * TAU) * .065 * pulse
	draw_set_transform(Vector2(186, 134), aim)
	var lens := CYAN if cave else Color("fafaff")
	poly([-122, -46, 2, -24, 2, 24, -122, 46], Color(lens, .28))
	poly([-115, -21, 2, -9, 2, 9, -115, 21], Color(lens, .28))
	var spot := Vector2(-110, 0)
	halo(spot, 73, lens, .5)
	dot(spot, 47, Color(lens, .64))
	arc(spot, 47, 0, TAU, MILK, 1.8)
	draw_set_transform(Vector2(186, 134), .43)
	if id == 54:
		# The first mission asks for the colour and shape inside the heel.
		# Keep the print in the text. Show Bit's scanning brackets.
		for i in 4:
			var corner := Vector2(22, 22).rotated(i * PI * .5)
			line(spot + corner, spot + Vector2(corner.x * .42, corner.y), INK, 4)
			line(spot + corner, spot + Vector2(corner.x, corner.y * .42), INK, 4)
		var scan := Vector2(0, -14 + lift * 28)
		line(spot + scan - Vector2(18, 0), spot + scan + Vector2(18, 0), NIGHT, 5)
	elif not cave:
		_paw()
	else:
		poly([-132, 28, -139, 1, -127, -27, -100, -31, -80, -11, -92, 20], Color("2d3bb6"))
		poly([-132, 28, -139, 1, -111, -3, -92, 20], Color("4165e2"))
		poly([-127, -27, -100, -31, -111, -3, -139, 1], Color("9ad4ff"))
		poly([-100, -31, -80, -11, -111, -3], MILK)
	# Ribbed barrel and rocker switch.
	draw_set_transform(Vector2(186, 134), aim)
	box(Rect2(15, -19, 84, 38), 12, INK)
	box(Rect2(17, -15, 78, 30), 9, NIGHT)
	box(Rect2(19, -15, 74, 16), 6, BLUE)
	for x in [57, 67, 77]:
		line(Vector2(x, -12), Vector2(x, 11), DARK, 5)
		line(Vector2(x - 2, -10), Vector2(x - 2, 1), SKY, 2)
	box(Rect2(82, -17, 13, 34), 6, BRASS)
	box(Rect2(82, -14, 13, 16), 4, YELLOW)
	box(Rect2(23, -24, 27, 15), 5, INK)
	box(Rect2(25 + 6 * lift, -22, 17, 10), 4, CHERRY)
	poly([-8, -32, 7, -32, 30, -21, 30, 21, 7, 32, -8, 32], INK)
	poly([-5, -27, 6, -27, 25, -18, 25, 18, 6, 27, -5, 27], BRASS)
	poly([-4, -27, 6, -27, 25, -18, 25, 5, 4, 8, -4, 8], YELLOW)
	line(Vector2(3, -22), Vector2(19, -15), MILK, 4)
	oval(Vector2(-7, 0), 10, 31, INK)
	oval(Vector2(-9, 0), 8, 27, lens)
	oval(Vector2(-12, 0), 4, 23, Color.WHITE)
