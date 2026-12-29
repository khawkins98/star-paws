extends "res://puzzles/receiver/paint.gd"

## Original word pictures. Each has a 300 × 160 drawing area and a text
## equivalent underneath. The picture never intercepts the tile's tap.
const GREEN := Color("71e893")
const TEAL := Color("1dac92")
const CORAL := Color("ff8353")
const ORANGE := Color("ca4c28")
const BLUSH := Color("ffc5a4")
const LILAC := Color("be9aff")
const BERRY := Color("8141cd")
const BROWN := Color("8c3d31")
const STROKE := 5.0
const TITLE := preload("res://assets/fonts/title.ttf")
var subject := ""


func _draw() -> void:
	var p := size * .5
	draw_set_transform(p)
	halo(ZERO, 90, SKY, .12)
	match subject:
		"hear":
			_bell(Vector2(-93, 1))
			for i in 3:
				arc(Vector2(-76, 0), 30 + 13 * i, -.58, .58, YELLOW, 5)
			dot(Vector2(51, -14), 52, INK)
			dot(Vector2(43, 41), 29, INK)
			dot(Vector2(51, -14), 46, CORAL)
			dot(Vector2(43, 41), 24, CORAL)
			dot(Vector2(50, -17), 43, BLUSH)
			line(Vector2(64, 4), Vector2(43, 42), BLUSH, 34)
			arc(Vector2(52, -15), 28, -3.1, 1.25, ORANGE, 9)
			line(Vector2(61, 11), Vector2(46, 31), ORANGE, 9)
			arc(Vector2(34, 3), 14, -1.6, 1.35, ORANGE, 8)
			arc(Vector2(51, -14), 38, -2.52, -1.25, MILK, 4)
		"here", "there":
			poly([-110, 62, -69, -10, 77, -10, 113, 62], INK)
			poly([-101, 57, -65, -6, 72, -6, 105, 57], GREEN)
			line(Vector2(-71, 28), Vector2(42, 28), MILK, 15)
			line(Vector2(43, 28), Vector2(66, 55), MILK, 15)
			for i in 4:
				dot(Vector2(-72 + i * 16, 28), 4, BERRY)
			if subject == "here":
				oval(Vector2(4, 30), 27, 11, TEAL)
				poly([-29, -12, 4, 36, 37, -12], INK)
				dot(Vector2(4, -29), 39, INK)
				poly([-22, -13, 4, 25, 30, -13], CHERRY)
				dot(Vector2(4, -29), 34, CHERRY)
				dot(Vector2(4, -29), 19, MILK)
				dot(Vector2(4, -29), 11, BERRY)
			else:
				line(Vector2(47, -59), Vector2(47, 20), INK, 13)
				line(Vector2(47, -59), Vector2(47, 20), CHERRY, 7)
				poly([49, -59, 108, -41, 49, -22], INK)
				poly([51, -54, 96, -41, 51, -28], CHERRY)
				draw_set_transform(p + Vector2(-32, -26), -.25, Vector2(.51, .51))
				_arrow()
		"their", "they’re":
			# The same markings on each pilot and ship show ownership.
			for i in 3:
				var tint: Color = [CORAL, GREEN, LILAC][i]
				var x := (i - 1) * 90
				var y := 8 if subject == "they’re" else -36
				draw_set_transform(p + Vector2(x, y), 0, Vector2(.54, .54))
				_puppy(tint)
				if subject == "their":
					draw_set_transform(p + Vector2(x, 45), 0, Vector2(.45, .45))
					_saucer(tint)
				else:
					glint(Vector2(1, -93), 18, YELLOW)
		"see":
			for s: int in [-1, 1]:
				var c := Vector2(49 * s, 4)
				dot(c, 50, INK)
				dot(c, 44, MILK)
				c.x += 8
				dot(c, 31, SKY)
				dot(c, 23, INK)
				dot(c - Vector2(7, 10), 10, MILK)
				dot(c + Vector2(11, 7), 5, CYAN)
				arc(Vector2(54 * s, 9), 72, -1.98, -1.27, YELLOW, 8)
		"sea":
			dot(Vector2(58, -29), 33, YELLOW)
			glint(Vector2(-74, -27), 15, MILK)
			for i in 3:
				var tint: Color = [SKY, BLUE, CYAN][i]
				for j in 45:
					var v := Vector2(-113 + 5 * j, 2 + 24 * i + 9 * sin(j * .44 + i * 1.1))
					dot(v, 8, tint)
		"pear":
			_pear()
		"pair":
			for s: int in [-1, 1]:
				draw_set_transform(p + Vector2(s * 62, 2), 0, Vector2(s, .96))
				box(Rect2(-40, -63, 60, 117), 14, INK)
				box(Rect2(-40, 0, 96, 60), 22, INK)
				box(Rect2(-34, -58, 48, 105), 9, CORAL)
				box(Rect2(-34, 6, 84, 45), 16, CORAL)
				box(Rect2(-36, 36, 88, 17), 9, YELLOW)
				box(Rect2(-34, -52, 48, 15), 6, YELLOW)
				line(Vector2(-21, -22), Vector2(-21, -3), MILK, 5)
		"pare":
			draw_set_transform(p + Vector2(-30, 7), 0, Vector2(.8, .8))
			_pear()
			arc(Vector2(36, 8), 38, -1.45, 1.30, MILK, 12)
			arc(Vector2(82, -11), 19, .6, 3.8, GREEN, 11)
			arc(Vector2(100, 27), 24, -1.73, 1.3, GREEN, 11)
		"night", "quiet":
			_moon()
			if subject == "quiet":
				_label("z", Vector2(22, 0), 31)
				_label("z", Vector2(49, -22), 41)
				_label("z", Vector2(84, -44), 51)
			else:
				glint(Vector2(68, -19), 23)
				glint(Vector2(94, 16), 10, YELLOW)
				glint(Vector2(-103, -40), 12)
		"knight":
			oval(Vector2(54, -38), 55, 26, CHERRY)
			box(Rect2(-13, -69, 36, 45), 15, CHERRY)
			dot(Vector2(0, -6), 60, INK)
			dot(Vector2(0, -6), 54, SHELL)
			box(Rect2(-53, -25, 106, 92), 16, INK)
			box(Rect2(-47, 2, 94, 58), 12, SKY)
			arc(Vector2(0, -7), 44, -2.62, -1.57, MILK, 6)
			for i in 5:
				line(Vector2(i * 15 - 30, 15), Vector2(i * 15 - 30, 45), INK, 6)
			line(Vector2(-47, -3), Vector2(47, -3), MILK, 6)
		"for":
			for box_rect in [Rect2(-68, -13, 136, 82), Rect2(-80, -35, 160, 40)]:
				box(box_rect, 10, INK)
				box(box_rect.grow(-5), 6, CHERRY)
			box(Rect2(-12, -30, 24, 95), 3, YELLOW)
			for s: int in [-1, 1]:
				oval(Vector2(s * 24, -49), 29, 19, YELLOW)
				oval(Vector2(s * 26, -50), 15, 9, ORANGE)
			_heart(Vector2(0, 29), .72)
		"one", "two", "four":
			var n := {"one": 1, "two": 2, "four": 4}.get(subject) as int
			for i in n:
				var x := (i % 2 * 2 - 1) * 53 if n > 1 else 0
				var y := (i / 2 * 2 - 1) * 37 if n > 2 else 0
				_star(Vector2(x, y), 32 if n == 4 else 52)
		"too":
			for i in 2:
				draw_set_transform(p + Vector2(i * 150 - 75, 0), 0, Vector2(.78, .78))
				_puppy(GREEN)
				box(Rect2(-49, -79, 98, 36), 15, CHERRY)
				box(Rect2(-61, -57, 122, 16), 8, YELLOW)
			draw_set_transform(p)
			line(Vector2(0, -16), Vector2(0, 16), MILK, 9)
			line(Vector2(-16, 0), Vector2(16, 0), MILK, 9)
		"to":
			draw_set_transform(p + Vector2(76, -17), 0, Vector2(.66, .66))
			_moon()
			draw_set_transform(p + Vector2(-87, 25), 0, Vector2(.49, .49))
			_saucer(LILAC)
			draw_set_transform(p + Vector2(-15, 3), -.4, Vector2(.37, .37))
			_arrow()
		"weak":
			box(Rect2(97, -21, 25, 42), 10, INK)
			box(Rect2(-110, -51, 222, 102), 18, INK)
			box(Rect2(-104, -45, 210, 90), 13, SHELL)
			box(Rect2(-95, -36, 192, 72), 8, INK)
			box(Rect2(-89, -30, 24, 60), 4, CHERRY)
			for i in 3:
				line(Vector2(-38 + i * 45, -25), Vector2(-38 + i * 45, 25), NIGHT, 5)
		"week":
			box(Rect2(-136, -59, 272, 124), 14, INK)
			box(Rect2(-130, -52, 260, 111), 10, SHELL)
			box(Rect2(-130, -52, 260, 36), 10, CHERRY)
			for i in 7:
				var x := 36 * (i - 3)
				line(Vector2(x, -68), Vector2(x, -39), INK, 10)
				box(Rect2(x - 16, -9, 32, 55), 7, BLUE if i < 5 else BERRY)
				_label(str(i + 1), Vector2(x, 18), 28)
		"write":
			box(Rect2(-79, -60, 115, 130), 11, INK)
			box(Rect2(-74, -54, 105, 118), 7, MILK)
			for i in 3:
				line(Vector2(-57, -29 + i * 24), Vector2(11 - i * 13, -29 + i * 24), NIGHT, 6)
			poly([-10, 52, 15, 0, 76, -65, 111, -32, 45, 33], INK)
			poly([3, 40, 19, 6, 41, 27], BLUSH)
			poly([20, 1, 77, -57, 102, -32, 45, 26], YELLOW)
			line(Vector2(37, 6), Vector2(77, -35), MILK, 5)
		"right":
			_arrow()
		"rite":
			box(Rect2(-25, -4, 50, 66), 10, MILK)
			line(Vector2(-54, 62), Vector2(54, 62), YELLOW, 11)
			line(Vector2(0, -17), Vector2(0, -2), INK, 6)
			oval(Vector2(0, -32), 20, 22, CORAL)
			poly([-19, -35, 2, -69, 18, -33], CORAL)
			oval(Vector2(0, -27), 10, 12, YELLOW)
			for s: int in [-1, 1]:
				glint(Vector2(s * 60, 20), 12)
				glint(Vector2(s * 45, -21), 8, YELLOW)
		"won":
			for s: int in [-1, 1]:
				arc(Vector2(s * 50, -24), 30, 0, TAU, YELLOW, 12)
			box(Rect2(-14, 21, 28, 46), 7, BRASS)
			dot(Vector2(0, -18), 52, BRASS)
			dot(Vector2(0, -23), 51, YELLOW)
			box(Rect2(-54, -61, 108, 44), 11, YELLOW)
			line(Vector2(-53, -57), Vector2(53, -57), MILK, 9)
			box(Rect2(-43, 47, 86, 20), 7, BRASS)
			_label("1", Vector2(0, -15), 53, INK)
		"new":
			box(Rect2(-69, -56, 138, 121), 18, INK)
			box(Rect2(-64, -51, 128, 111), 13, SKY)
			box(Rect2(-55, -42, 110, 93), 12, BLUE)
			line(Vector2(-35, 14), Vector2(8, -27), SKY, 10)
			line(Vector2(-23, 32), Vector2(-6, 16), SKY, 8)
			glint(Vector2(58, -42), 37)
			glint(Vector2(-76, 23), 20, YELLOW)
		"knew":
			box(Rect2(-108, -56, 216, 104), 17, INK)
			box(Rect2(-102, -50, 204, 92), 14, MILK)
			poly([-68, 38, -80, 70, -32, 38], MILK)
			_label("2 + 3 = 5", Vector2(0, -3), 38, INK)
		"through", "hole":
			for s: int in [-1, 1]:
				var y := 0 if s == 1 else 22
				draw_set_transform(p + Vector2(s * 47, y), 0, Vector2(s, 1))
				poly([-22, -57, 46, -46, 61, 23, 9, 51, -27, 34], BERRY)
				poly([-22, -57, 46, -46, 6, -23, -27, 34], LILAC)
				poly([6, -23, 46, -46, 61, 23], SKY)
			if subject == "hole":
				draw_set_transform(p)
				oval(ZERO, 75, 64, BERRY)
				oval(ZERO, 55, 50, INK)
				arc(Vector2(0, 0), 55, .5, 2.4, LILAC, 7)
			else:
				draw_set_transform(p, PI * .5, Vector2(.70, .40))
				_arrow()
		"threw":
			arc(Vector2(-11, 46), 101, -PI, -.48, SHELL, 5)
			dot(Vector2(93, 20), 35, INK)
			dot(Vector2(93, 20), 30, CORAL)
			arc(Vector2(54, 17), 51, -.47, .56, YELLOW, 8)
			dot(Vector2(82, 6), 6, MILK)
		"whole", "piece":
			if subject == "whole":
				dot(ZERO, 71, INK)
				dot(ZERO, 66, BRASS)
				dot(ZERO, 58, BLUSH)
				for i in 8:
					var v := Vector2.UP.rotated(i * TAU / 8)
					line(ZERO, v * 58, BROWN, 3)
					dot(v.rotated(PI / 8) * 42, 10, CHERRY)
			else:
				poly([-77, 34, 48, -55, 62, 18, 53, 60, -77, 59], INK)
				poly([-69, 34, 43, -46, 56, 17, 50, 54, -69, 54], BRASS)
				poly([-67, 34, 43, -45, 49, 34], BLUSH)
				dot(Vector2(15, -3), 15, CHERRY)
		"peace":
			_puppy(CORAL, true)
			_label("z", Vector2(76, -24), 34)
			_label("z", Vector2(108, -46), 45)
		"whisper":
			_puppy(CORAL)
			for i in 3:
				arc(Vector2(34, 26), 41 + i * 18, -.54, .35, CYAN, 5)
		"gentle":
			_heart(Vector2(-28, 3), 1.6)
			glint(Vector2(65, -37), 21)
			glint(Vector2(94, -13), 11, YELLOW)
		"softly":
			_puppy(CORAL, true)
			line(Vector2(92, -48), Vector2(92, -4), YELLOW, 7)
			line(Vector2(95, -48), Vector2(113, -39), YELLOW, 8)
			oval(Vector2(81, -1), 15, 12, YELLOW)
		"puppy":
			_puppy(CORAL)
		"puppies":
			for s: int in [-1, 1]:
				draw_set_transform(p + Vector2(s * 71, 0), 0, Vector2(.90, .90))
				_puppy(CORAL if s == 1 else LILAC)


func _heart(pos: Vector2, factor: float) -> void:
	poly([pos.x - 30 * factor, pos.y, pos.x + 30 * factor, pos.y, pos.x, pos.y + 32 * factor], CHERRY)
	for s: int in [-1, 1]:
		dot(pos + Vector2(s * 14, -6) * factor, 18 * factor, CHERRY)
	dot(pos + Vector2(-15, -12) * factor, 5 * factor, MILK)


func _bell(c: Vector2) -> void:
	dot(c - Vector2(0, 36), 11, BRASS)
	dot(c + Vector2(0, 26), 14, BRASS)
	dot(c - Vector2(0, 7), 28, YELLOW)
	box(Rect2(c - Vector2(28, 7), Vector2(56, 30)), 6, YELLOW)
	line(c - Vector2(34, -18), c + Vector2(34, 18), BRASS, 11)
	line(c - Vector2(15, 9), c - Vector2(15, -5), MILK, 6)


func _arrow() -> void:
	poly([-106, -20, 28, -20, 28, -63, 110, 0, 28, 63, 28, 20, -106, 20], INK)
	poly([-99, -14, 34, -14, 34, -51, 99, 0, 34, 51, 34, 14, -99, 14], YELLOW)
	line(Vector2(-89, -6), Vector2(39, -6), MILK, 5)


func _pear() -> void:
	line(Vector2(4, -21), Vector2(-9, -70), BROWN, 9)
	oval(Vector2(17, -55), 24, 11, GREEN)
	dot(Vector2(0, 19), 51, INK)
	dot(Vector2(0, -15), 35, INK)
	dot(Vector2(0, 19), 46, TEAL)
	dot(Vector2(0, -14), 30, GREEN)
	dot(Vector2(-3, 15), 42, GREEN)
	arc(Vector2(0, 15), 33, 3, 4, MILK, 6)
	dot(Vector2(19, 31), 4, TEAL)


func _moon() -> void:
	dot(Vector2(-28, 0), 61, YELLOW)
	dot(Vector2(-7, -16), 45, NIGHT)
	glint(Vector2(-94, -17), 9)


func _star(c: Vector2, radius: float) -> void:
	var points := PackedVector2Array()
	for i in 10:
		var ratio := 1.0 if i % 2 == 0 else .5
		points.append(c + Vector2.UP.rotated(i * PI / 5) * radius * ratio)
	_fill(points, YELLOW)
	glint(c, 10)


func _puppy(tint: Color, eyes_closed := false) -> void:
	for s: int in [-1, 1]:
		oval(Vector2(50 * s, -9), 24, 44, INK)
		oval(Vector2(50 * s, -9), 19, 39, BROWN)
	dot(ZERO, 61, INK)
	dot(ZERO, 56, tint)
	oval(Vector2(0, 30), 37, 24, MILK)
	oval(Vector2(0, 16), 12, 9, INK)
	for s: int in [-1, 1]:
		var eye := Vector2(25 * s, 0)
		if eyes_closed:
			arc(eye - Vector2(0, 3), 11, .24, 2.9, INK, 5)
		else:
			dot(eye, 11, INK)
			dot(eye - Vector2(3, 3), 4, MILK)
		arc(Vector2(9 * s, 25), 9, 0, PI, INK, 4)


func _saucer(tint: Color) -> void:
	dot(Vector2(0, -11), 43, INK)
	dot(Vector2(0, -11), 38, SKY)
	oval(Vector2(0, 6), 75, 31, INK)
	oval(Vector2(0, 6), 69, 25, tint)
	for i in 3:
		dot(Vector2(i * 36 - 36, 4), 9, MILK)


func _label(text: String, p: Vector2, px: int, color := MILK) -> void:
	var w := TITLE.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string(TITLE, p + Vector2(-.5 * w, px * .32), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)
