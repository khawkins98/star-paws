extends Control

## A souvenir of each letter, drawn at two scales. The same picture appears
## on the postmark and in the book, so a reader can find a story by sight.
const PAINT := [
	"1046ba",
	"bb2148",
	"3348bc",
	"562cad",
	"bf3259",
	"16617d",
	"175575",
	"611daa",
	"991f62",
	"07529f",
	"2a30b2",
	"7a217b",
	"254796",
	"3e2e8c",
	"195378",
	"841680",
	"135aa7",
	"271777"
]
const GOLD := Color("ffcd35")
const PINK := Color("ff6678")
const ROSE := Color("d92f4b")
const BLUE := Color("61dbff")
const LEAF := Color("4decb7")
const CREAM := Color("fffae5")
const INK := Color("152054")
const WHITE := Color.WHITE
const O := Vector2.ZERO
var page := 0
var inked := false
var reply := -1


func attach(parent: Control, centre: Vector2, width: float, index: int, earned: bool, lean: float) -> void:
	page = index
	inked = earned
	parent.add_child(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = centre
	rotation = lean
	scale = Vector2.ONE * (width / 140.)


func _draw() -> void:
	# Punch the holes out of the silhouette so the backing shows through.
	var paper := PackedVector2Array()
	for i in 4:
		var along := Vector2.RIGHT.rotated(.5 * PI * i)
		var rise := along.rotated(PI * .5)
		var count := 14 if i % 2 == 0 else 12
		var start := -along * count * 5. - rise * (60. if i % 2 == 0 else 70.)
		paper.append(start)
		for j in count:
			for k in 5:
				paper.append(start + along * (j * 10. + 5.) - (along * 3.1).rotated(-PI * k / 4.))
	draw_set_transform(Vector2(0, 4))
	draw_colored_polygon(paper, Color("07052766"))
	draw_set_transform(O)
	draw_colored_polygon(paper, CREAM if inked else Color("ccdcf9"))
	var colour := Color(PAINT[page]) if inked else Color("446093")
	draw_rect(Rect2(-61, -51, 122, 102), colour)
	dot(0, 0, 45, colour.lightened(.14))
	draw_arc(O, 45, 0, TAU, 60, Color("ffffff55"), 1.8, true)
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			star(sx * 49, sy * 37, 6 if sx == sy else 4, CREAM, 4)
	if inked:
		_picture()
	else:
		draw_rect(Rect2(-37, -24, 74, 48), WHITE)
		lines([-36, -22, 0, 5, 36, -22], colour, 4.)
		dot(0, 6, 9, GOLD)


func dot(x: float, y: float, radius: float, colour: Color) -> void:
	draw_circle(Vector2(x, y), radius, colour, true, -1, true)


func lines(points: Array, colour: Color, width := 5.) -> void:
	var path := PackedVector2Array()
	for i in range(0, points.size(), 2):
		var p := Vector2(points[i], points[i + 1])
		path.append(p)
		dot(p.x, p.y, width / 2., colour)
	draw_polyline(path, colour, width, true)


func tile(points: Array, colour: Color) -> void:
	var path := PackedVector2Array()
	for i in range(0, points.size(), 2):
		path.append(Vector2(points[i], points[i + 1]))
	draw_colored_polygon(path, colour)
	draw_polyline(path, colour, 2., true)


func star(x: float, y: float, r: float, colour: Color, tips := 5) -> void:
	var path := PackedVector2Array()
	for i in 2 * tips:
		var v := Vector2(x, y) + Vector2.UP.rotated(i * PI / tips) * r * (.5 if i % 2 else 1.)
		path.append(v)
		dot(v.x, v.y, 1.4, colour)
	draw_colored_polygon(path, colour)


func _picture() -> void:
	match page:
		0:
			lines([0, 18, 0, 35], GOLD, 12)
			tile([-33, 26, 0, -13, 33, 26], Color("00b797"))
			tile([-26, 7, 0, -25, 26, 7], LEAF)
			tile([-19, -10, 0, -34, 19, -10], Color("b1ffd6"))
			star(0, -32, 11, GOLD)
		1:
			dot(0, -30, 10, CREAM)
			dot(0, 25, 10, CREAM)
			dot(0, -5, 24, GOLD)
			tile([-23, -6, 23, -6, 24, 7, 33, 19, -33, 19, -24, 7], GOLD)
			lines([-32, 19, 32, 19], CREAM, 5)
			lines([-16, 3, -15, -10, -10, -15], WHITE, 5)
		2:
			for i in 6:
				draw_set_transform(O, i * PI / 3.)
				lines([0, 0, 0, -37], WHITE)
				lines([-10, -27, 0, -18, 10, -27], BLUE)
			dot(0, 0, 10, BLUE)
			dot(0, 0, 5, WHITE)
		3:
			for i in [-1, 1]:
				star(i * 29, 13, 16, CREAM)
			star(0, -11, 29, GOLD)
			dot(-5, -10, 2.7, INK)
			dot(5, -10, 2.7, INK)
		4:
			lines([8, 24, 23, 34, 32, 29, 38, 33], CREAM, 4)
			dot(-3, -3, 31, PINK)
			for i in 3:
				var p := i * 7
				lines([-30, -12 + p, -19, -25 + p, -5, -31 + p, 5, -32 + p], CREAM, 3)
				lines([20, -20 + p, 6, -13 + p, -8, -2 + p, -18, 10 + p], ROSE, 4)
				lines([25, -10 + p, 17, 3 + p, 6, 12 + p], CREAM, 3)
		5:
			draw_set_transform(O, -.27)
			draw_rect(Rect2(-40, -24, 80, 48), GOLD)
			for x in [-40, 40]:
				dot(x, 0, 9, Color(PAINT[page]).lightened(.14))
			star(-8, 0, 17, ROSE)
			for y in range(-18, 20, 9):
				dot(18, y, 2, INK)
		6:
			lines([-22, -16, 11, -36], WHITE, 4)
			dot(11, -36, 5, GOLD)
			draw_rect(Rect2(-36, -17, 72, 48), PINK)
			dot(-13, 7, 18, INK)
			dot(-13, 7, 11, BLUE)
			dot(-13, 7, 6, INK)
			dot(20, 15, 7, CREAM)
			lines([12, -5, 26, -5], WHITE, 5)
		7:
			lines([-16, 17, -16, -20, 24, -29, 24, 9], GOLD, 7)
			lines([-16, -9, 24, -18], GOLD)
			dot(-24, 20, 12, CREAM)
			dot(16, 11, 12, CREAM)
		8:
			lines([-25, 32, 23, -26], GOLD)
			tile(
				[
					-15,
					9,
					-14,
					-13,
					-5,
					-25,
					11,
					-23,
					6,
					-31,
					30,
					-35,
					27,
					-11,
					16,
					-12,
					22,
					-4,
					6,
					11,
					-10,
					14
				],
				BLUE
			)
			lines([-15, 17, 20, -24], WHITE, 4)
		9:
			if reply == 1:
				tile([23, 0, 38, -8, 29, 14], BLUE)
				dot(2, 7, 23, WHITE)
				dot(-15, -11, 18, WHITE)
				dot(-19, -14, 4, INK)
				tile([-31, -11, -42, -6, -30, -3], GOLD)
				dot(10, 6, 13, BLUE)
				lines([4, 3, 14, 1], CREAM, 3)
				return
			for s in [-1, 1]:
				for i in 3:
					lines([s * 19, 5 + i * 6, s * 31, 8 + i * 7, s * (36 - i * 4), 5 + i * 11], PINK, 4)
				lines([s * 12, 6, s * 33, -11], PINK, 7)
				dot(s * 34, -19, 11, PINK)
				tile([s * 26, -31, s * 36, -18, s * 38, -32], Color(PAINT[page]).lightened(.14))
			dot(0, 5, 23, PINK)
			for s in [-1, 1]:
				dot(s * 10, -10, 9, WHITE)
				dot(s * 9, -9, 4, INK)
			draw_arc(Vector2(0, 6), 7, .15, 3., 10, INK, 3, true)
		10:
			for p in [Vector3(-11, 10, 25), Vector3(19, -22, 14), Vector3(-24, -28, 8)]:
				dot(p.x, p.y, p.z, BLUE)
				dot(p.x, p.y, p.z * .85, Color("2381e1"))
				dot(p.x - p.z * .35, p.y - p.z * .4, p.z * .22, WHITE)
		11:
			for x in [-12, 8]:
				lines([x, -17, x + 5, -26, x, -35], CREAM, 4)
			dot(25, 6, 15, GOLD)
			dot(25, 6, 9, Color(PAINT[page]).lightened(.14))
			tile([-29, -7, 22, -7, 17, 24, 9, 31, -16, 31, -23, 24], PINK)
			lines([-28, -7, 21, -7], CREAM)
			star(-4, 11, 10, CREAM)
		12:
			tile([-37, 0, -14, 8, -20, 21], BLUE)
			dot(-3, 4, 25, GOLD)
			dot(11, -11, 20, GOLD)
			dot(-11, 9, 15, Color("ff821e"))
			tile([30, -15, 41, -10, 29, -5], PINK)
			dot(17, -15, 5, INK)
			dot(18, -16, 1.8, WHITE)
		13:
			lines([-30, 17, -30, -7, 22, -7], LEAF, 13)
			tile([12, -29, 37, -7, 12, 14], LEAF)
			lines([-31, 32, 30, 32], WHITE, 4)
		14:
			draw_rect(Rect2(-24, -22, 48, 55), PINK)
			draw_rect(Rect2(-28, -31, 56, 14), GOLD)
			draw_rect(Rect2(-24, -9, 48, 32), CREAM)
			dot(0, 7, 10, ROSE)
			lines([0, 2, 6, -4], LEAF, 4)
		15:
			if reply == 0:
				dot(0, -1, 29, PINK)
				draw_rect(Rect2(-29, 0, 58, 18), PINK)
				lines([-29, 17, 29, 17], CREAM, 12)
				star(0, -6, 11, CREAM)
				dot(0, -33, 8, GOLD)
			else:
				lines([10, -21, 10, 5, -14, 21, -22, 21], PINK, 29)
				lines([-4, -26, 24, -26], WHITE, 10)
				star(11, 2, 10, CREAM)
		16:
			lines([-6, 11, -18, 35], GOLD, 10)
			dot(6, -8, 29, GOLD)
			dot(6, -8, 23, BLUE)
			lines([-7, -5, 10, -22], WHITE)
			lines([-2, 5, 19, -16], WHITE)
		17:
			star(0, 1, 39, GOLD)
			for i in 5:
				var tip := Vector2.UP.rotated(i * TAU / 5.) * 34.
				dot(tip.x, tip.y, 8, PINK)
				dot(tip.x - 2, tip.y - 3, 2, CREAM)
			dot(-8, -2, 3.8, INK)
			dot(8, -2, 3.8, INK)
			draw_arc(Vector2(0, 3), 5, .15, 3., 10, INK, 2.8, true)
