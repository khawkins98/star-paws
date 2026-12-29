extends Control

## Shared drawing kit for the little objects in the left window. Only draw
## while a part is moving, then stay still so the reader can concentrate.
const UI := preload("res://ui/kit.gd")
const INK := Color("041339")
const DARK := Color("102b66")
const NIGHT := Color("1c4689")
const BLUE := Color("3370e2")
const SKY := Color("6dc7ff")
const CYAN := Color("67fff1")
const MILK := Color("fff7ec")
const YELLOW := Color("ffdb58")
const BRASS := Color("e78224")
const CHERRY := Color("fc4371")
const SHELL := Color("cbdfff")
const CORE := Vector2(152, 113)
const ZERO := Vector2.ZERO

var id := -1
var reduced := false
var beat := 1.0
var lift := 0.0
var pulse := 0.0
var alternate := false
var sfx := "place"
var _before := 0.0
var _rate := 1.0
var _styles: Dictionary[Color, Dictionary] = {}


func _ready() -> void:
	focus_mode = FOCUS_NONE
	mouse_filter = MOUSE_FILTER_IGNORE
	set_process(false)


func _process(delta: float) -> void:
	beat = minf(beat + delta * _rate, 1.0)
	lift = lerpf(_before, float(alternate), smoothstep(.0, .64, beat))
	pulse = sin(PI * beat) if beat < 1.0 else 0.0
	if beat >= 1.0:
		set_process(false)
	queue_redraw()


func play(duration: float = .85) -> void:
	_before = lift
	_rate = 1.0 / duration
	beat = 1.0 if reduced else 0.0
	set_process(not reduced)
	_process(0.0)


func tap() -> void:
	alternate = not alternate
	play()


func settle() -> void:
	beat = 1.0
	_process(0.0)


func box(area: Rect2, radius: int, fill: Color) -> void:
	if not _styles.has(fill):
		_styles[fill] = {}
	var curves: Dictionary = _styles[fill]
	if not curves.has(radius):
		var style := StyleBoxFlat.new()
		style.bg_color = fill
		style.set_corner_radius_all(radius)
		curves[radius] = style
	draw_style_box(curves[radius], area)


func line(start: Vector2, finish: Vector2, color: Color, width: float = 3.0) -> void:
	draw_line(start, finish, color, width, true)
	dot(start, width * .5, color)
	dot(finish, width * .5, color)


func dot(p: Vector2, r: float, color: Color) -> void:
	draw_circle(p, r, color, true, -1.0, true)


func oval(p: Vector2, w: float, h: float, color: Color) -> void:
	draw_ellipse(p, w, h, color, true, -1.0, true)


func arc(p: Vector2, r: float, a: float, b: float, color: Color, width: float = 3.0) -> void:
	draw_arc(p, r, a, b, 32, color, width, true)


func halo(p: Vector2, r: float, color: Color, intensity: float = .22) -> void:
	for i in 7:
		dot(p, r * (1.0 - i * .12), Color(color, intensity * (.14 + .07 * i)))


func poly(coords: Array, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(0, coords.size(), 2):
		points.append(Vector2(coords[i], coords[i + 1]))
	_fill(points, color)


func glint(center: Vector2, r: float, color: Color = MILK) -> void:
	var rays := PackedVector2Array()
	for i in 8:
		var len := r * (.23 if i % 2 else 1.)
		rays.append(center + Vector2.UP.rotated(i * PI / 4) * len)
	_fill(rays, color)


func _fill(points: PackedVector2Array, color: Color) -> void:
	draw_colored_polygon(points, color)
	if color.a == 1.0:
		points.append(points[0])
		draw_polyline(points, color, 1.0, true)


func bolt(p: Vector2, radius: float = 6.0) -> void:
	dot(p, radius + 1, INK)
	dot(p, radius, SKY)
	dot(p + Vector2(0, -1), radius * .85, MILK)
	line(p - Vector2(.42, .42) * radius, p + Vector2(.42, .42) * radius, NIGHT, radius * .36)


func glow_floor(y: float, width: float = 103.0) -> void:
	halo(CORE, 112, SKY, .13)
	oval(Vector2(152, y), width, 12, Color(INK, .53))
	oval(Vector2(152, y), width * .71, 7, Color(INK, .67))
