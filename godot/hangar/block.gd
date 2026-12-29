extends Control

## Tactile studs distinguish paint, pearl, ice and gold without relying on hue.
const UI = preload("res://ui/kit.gd")
const STROKE := Color("10234e")
const PEARL := Color("eff6ff")
const BLUE := Color("00ddea")
const GOLD := Color("ffbf16")

var ink := Color("ff721b")
var code := 0
var socket := -1
var paired := false
var glint := false
var palette := false


func _shape(rect: Rect2, fill: Color, edge: Color, radius: int, width: int) -> void:
	draw_style_box(UI.shape(fill, edge, radius, width), rect)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, size / 64)
	if palette:
		_drop()
	elif socket >= 0:
		_fixed()
	elif not code:
		_shape(
			Rect2(1, 1, 62, 62),
			Color("27478a") if paired else Color("10265c"),
			Color("729bea") if paired else Color("284985"),
			14,
			2
		)
		draw_circle(Vector2(32, 32), 4, Color("4871b8"), true, -1, true)
	else:
		_brick()
	if glint:
		_shape(Rect2(-1, -1, 66, 66), Color.TRANSPARENT, Color("fff087"), 16, 4)


func _drop() -> void:
	var p := Vector2(32, 32)
	draw_circle(p + Vector2.DOWN * 3, 29, ink.darkened(0.52), true, -1, true)
	draw_circle(p, 29, ink.lightened(0.51), true, -1, true)
	draw_circle(p, 26, ink, true, -1, true)
	draw_arc(p, 20, 0.27, 1.56, 20, ink.darkened(0.14), 5, true)
	draw_arc(p, 19, 3.54, 4.52, 19, Color("ffffffac"), 5.9, true)
	draw_circle(p + Vector2(3, -19), 3, Color.WHITE, true, -1, true)


func _brick() -> void:
	var c: Color = [STROKE, ink, PEARL, BLUE, GOLD][code]
	if paired:
		c = c.lightened(0.23)
	_shape(Rect2(1, 4, 62, 59), c.darkened(0.44), STROKE, 14, 1)
	_shape(Rect2(1, 0, 62, 56), c, c.lightened(0.51), 14, 2)
	var p := Vector2(32, 26)
	draw_circle(p + Vector2.DOWN * 4, 17, c.darkened(0.36), true, -1, true)
	draw_circle(p, 17, c.lightened(0.58), true, -1, true)
	draw_circle(p + Vector2.DOWN * 1.1, 14.8, c.lightened(0.06), true, -1, true)
	if code == 4:
		var sparkle := PackedVector2Array()
		for i in 8:
			var a := i * TAU / 8
			sparkle.append(p + Vector2(cos(a), sin(a)) * (13 if i % 2 == 0 else 6))
		draw_colored_polygon(sparkle, Color.WHITE)
	elif code == 3:
		draw_polyline(
			[
				Vector2(31, 13),
				Vector2(22, 28),
				Vector2(33, 28),
				Vector2(29, 40),
				Vector2(43, 23),
				Vector2(32, 23),
				Vector2(35, 13)
			],
			Color.WHITE,
			3.8,
			true
		)
	elif code == 2:
		draw_circle(p, 9, Color("a4bfdc"), false, 3, true)
	else:
		draw_arc(p, 10, 3.56, 4.56, 10, Color("ffffff9a"), 3, true)


func _fixed() -> void:
	_shape(Rect2(1, 0, 62, 63), Color("1c3772"), Color("3d609e"), 12, 2)
	if socket == 36 or socket == 40:
		_shape(Rect2(7, 4, 50, 53), PEARL, STROKE, 10, 3)
		_shape(Rect2(5, 16, 54, 17), ink, STROKE, 5, 2)
		_shape(Rect2(9, 36, 46, 22), STROKE, Color("7098cf"), 7, 2)
		_shape(Rect2(14, 42, 36, 15), BLUE, Color("b1ffff"), 6, 2)
		return
	var row := floori(socket / 7.0)
	_shape(Rect2(10, -6 if row > 0 else 5, 44, 68 if row == 5 else 72), PEARL, STROKE, 8, 2)
	_shape(Rect2(15, -3 if row > 0 else 9, 34, 61 if row == 5 else 68), ink, Color.TRANSPARENT, 6, 0)
	if row == 0:
		draw_colored_polygon([Vector2(32, 15), Vector2(20, 40), Vector2(32, 34), Vector2(44, 40)], Color.WHITE)
	elif row in [1, 2]:
		_shape(Rect2(6, 0 if row == 1 else -8, 52, 69), STROKE, PEARL, 15, 2)
		_shape(
			Rect2(11, 5 if row == 1 else -6, 42, 60),
			Color("0c7dcc") if row == 1 else Color("0d55ab"),
			Color("26caff"),
			11,
			2
		)
		draw_line(Vector2(19, 15), Vector2(19, 35), Color("d8ffff"), 4, true)
	elif row == 5:
		draw_circle(Vector2(32, 31), 19, STROKE, true, -1, true)
		draw_circle(Vector2(32, 36), 7, PEARL, true, -1, true)
		for j in range(-1, 2):
			draw_circle(Vector2(32 + j * 8, 22 + absi(j) * 4), 3.7, PEARL, true, -1, true)
	else:
		draw_line(Vector2(32, -3), Vector2(32, 67), Color("fffba9"), 3, true)
