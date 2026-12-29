extends Control
## A six-part picture comes through one strip at a time. No text is obscured by the signal.

const UI := preload("res://ui/kit.gd")
const BIT := preload("res://assets/art/bit.webp")
const ORDER := [2, 0, 4, 1, 5, 3]
const DARK := Color("061641")
const BRASS := Color("ee8c28")
const GOLD := Color("ffdf67")
const IVORY := Color("fff7c0")
const ICE := Color("c9f0ff")
const STEEL := Color("6587be")
const HOT := Color("ff479a")
const C := Vector2(180, 103)
const BANDS := 6

var channel := 0
var restored := 1
var reduced := false
var progress := 0.0


func _ready() -> void:
	progress = 1.0 if reduced else 0.0
	set_process(not reduced)


func _process(delta: float) -> void:
	progress = minf(1, progress + delta / 0.64)
	queue_redraw()
	if progress == 1:
		set_process(false)


func _draw() -> void:
	for i in range(1, 18):
		draw_line(Vector2(i * 20, 7), Vector2(i * 20, 199), Color("143364"), 1)
	for i in range(1, 10):
		draw_line(Vector2(5, i * 20), Vector2(355, i * 20), Color("143364"), 1)
	for i in 12:
		draw_circle(C, 104 - 7 * i, Color(UI.MINT, 0.02), true, -1, true)
	match channel:
		0:
			_parcel()
		1:
			_bell()
		2:
			_ears()
		3:
			_paw()
		4:
			draw_texture_rect(BIT, Rect2(68, -9, 224, 224), false)
		5:
			_heart()
	for n in BANDS:
		var reveal := 1.0 if n + 1 < restored else progress if n + 1 == restored else 0.0
		if reveal == 1:
			continue
		var left: float = 60.0 + ORDER[n] * 40.0
		var y := 202.0 * reveal
		draw_rect(Rect2(left, y, 40, 204 - y), DARK)
		var bar := left + 4
		for j in 17:
			var row := 6.0 + j * 12.0
			if row >= y:
				var light := (n + j * 7) % 4
				draw_rect(Rect2(bar, row, 32, 8), Color("174272").lightened(0.04 * light))
		if reveal > 0:
			draw_line(Vector2(left - 2, y), Vector2(left + 42, y), UI.MINT, 4)
	for side: int in [-1, 1]:
		var x := 180.0 + side * 150
		for i in 6:
			var lit := i < restored
			var dot := Vector2(x, 164 - 24 * i)
			if lit:
				draw_circle(dot, 10, Color(UI.MINT, 0.15), true, -1, true)
			draw_circle(dot, 5.2, UI.MINT if lit else STEEL, true, -1, true)
		for y in [22, 185]:
			var p := Vector2(x, y)
			draw_line(p, p + Vector2(-side * 18, 0), ICE, 3)
			draw_line(p, p + Vector2(0, 12 if y == 22 else -12), ICE, 3)


func _parcel() -> void:
	draw_style_box(UI.shape(BRASS, IVORY, 12), Rect2(103, 65, 154, 119))
	draw_style_box(UI.shape(GOLD, IVORY, 8), Rect2(95, 49, 170, 45))
	draw_rect(Rect2(108, 99, 144, 9), Color("a54426"))
	draw_rect(Rect2(166, 51, 28, 132), Color("9b2357"))
	draw_rect(Rect2(171, 50, 20, 132), HOT)
	for side: int in [-1, 1]:
		var knot := Vector2(180 + 17 * side, 35)
		draw_arc(knot, 17, 0, TAU, 40, HOT, 12, true)
		draw_arc(knot, 22, PI, TAU, 24, Color("ffadc9"), 3, true)
	for x in [125, 234]:
		draw_circle(Vector2(x, 161), 7, IVORY, true, -1, true)


func _bell() -> void:
	draw_arc(Vector2(180, 39), 19, 0, TAU, 32, GOLD, 10, true)
	draw_circle(Vector2(180, 161), 21, BRASS, true, -1, true)
	var pts := PackedVector2Array([Vector2(103, 152), Vector2(120, 130), Vector2(127, 89)])
	for i in 33:
		pts.append(Vector2(180, 90) + Vector2.LEFT.rotated(PI * i / 32.0) * 53)
	pts.append(Vector2(241, 130))
	pts.append(Vector2(257, 152))
	draw_colored_polygon(pts, GOLD)
	draw_polyline(pts, IVORY, 4, true)
	draw_arc(Vector2(180, 90), 39, PI + 0.2, PI + 1.2, 16, IVORY, 10, true)
	draw_style_box(UI.shape(BRASS, IVORY, 11), Rect2(98, 141, 164, 23))
	for side: int in [-1, 1]:
		for i in 2:
			var a := PI if side < 0 else 0.0
			draw_arc(C + Vector2(40 * side, -20), 44 + i * 11, a - 0.37, a + 0.37, 18, UI.MINT, 4, true)


func _ears() -> void:
	for side: int in [-1, 1]:
		var tip := C + Vector2(94 * side, -82)
		var a := C + Vector2(16 * side, 12)
		var b := C + Vector2(90 * side, 54)
		var shape := PackedVector2Array([tip, a, b])
		draw_colored_polygon(shape, ICE)
		shape.append(tip)
		draw_polyline(shape, Color.WHITE, 5, true)
		draw_colored_polygon(PackedVector2Array([tip.lerp(a, 0.27), a, b, tip.lerp(b, 0.23)]), STEEL)
		draw_line(tip.lerp(a, 0.47), tip.lerp(b, 0.43), GOLD, 13, true)
		draw_line(a, b, Color.WHITE, 12, true)
		draw_line(a + Vector2.DOWN * 11, b + Vector2.DOWN * 11, UI.MINT, 8, true)
		draw_line(a + Vector2.DOWN * 19, b + Vector2.DOWN * 19, STEEL, 6, true)


func _paw() -> void:
	var toes := [Vector2(101, 80), Vector2(150, 44), Vector2(210, 44), Vector2(259, 80)]
	for toe: Vector2 in toes:
		draw_circle(toe, 22, STEEL, true, -1, true)
		draw_circle(toe + Vector2.UP * 4, 18, ICE, true, -1, true)
		draw_circle(toe + Vector2(-5, -12), 5, Color.WHITE, true, -1, true)
	for i in 3:
		var pos := [Vector2(143, 145), Vector2(180, 120), Vector2(217, 145)][i] as Vector2
		draw_circle(pos, 37, STEEL, true, -1, true)
	for i in 3:
		var pos := [Vector2(143, 139), Vector2(180, 114), Vector2(217, 139)][i] as Vector2
		draw_circle(pos, 33, ICE, true, -1, true)
	for i in 3:
		var pin := Vector2(144 + i * 36, 143 if i != 1 else 112)
		draw_circle(pin, 7, STEEL, true, -1, true)
		draw_line(pin - Vector2(3, 3), pin + Vector2(3, 3), DARK, 2, true)


func _heart() -> void:
	var shape := PackedVector2Array()
	for i in 80:
		var angle := TAU * i / 80.0
		var x := sin(angle)
		var y := 13 * cos(angle) - 5 * cos(2 * angle) - 2 * cos(3 * angle) - cos(4 * angle)
		shape.append(C + Vector2(x * x * x * 90, -y * 5.2 - 8))
	draw_colored_polygon(shape, HOT)
	shape.append(shape[0])
	draw_polyline(shape, Color("ffc2db"), 4, true)
	for i in 5:
		var pos := C + Vector2.UP.rotated(TAU * i / 5.0) * 49
		draw_line(pos - Vector2.UP * 9, pos + Vector2.UP * 9, IVORY, 4, true)
		draw_line(pos - Vector2.RIGHT * 9, pos + Vector2.RIGHT * 9, IVORY, 4, true)
