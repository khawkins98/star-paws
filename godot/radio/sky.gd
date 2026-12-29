extends Control
## Free celebration. The named buttons and a tap anywhere in the sky both launch shells.

signal burst

const COLOURS := [Color("ffdb58"), Color("ff82bc"), Color("65fff8"), Color("bd9bff")]
const LIFE := 2.8
const RISE := 0.47

var reduced := false
var shape := 0
var displays: Array[Dictionary] = []
var serial := 0


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = CURSOR_CROSS
	set_process(false)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		launch(shape, event.position)
		accept_event()


func launch(kind: int, to: Vector2 = Vector2.ZERO, silent: bool = false) -> void:
	shape = kind
	if to == Vector2.ZERO:
		to = Vector2(size.x * [0.50, 0.26, 0.74, 0.38, 0.63][serial % 5], 161 + 95 * (serial % 3))
	to.x = clampf(to.x, 145, size.x - 145)
	to.y = clampf(to.y, 136, size.y - 145)
	var points := _shape(kind)
	var initial: float = RISE + 0.92 if reduced else 0.0
	(
		displays
		. append(
			{
				"age": initial,
				"to": to,
				"from": Vector2(to.x + sin(serial * 5.3) * 112, size.y + 20),
				"kind": kind,
				"points": points,
				"quiet": silent,
			}
		)
	)
	if displays.size() > 6:
		displays.pop_front()
	serial += 1
	if reduced and not silent:
		burst.emit()
	queue_redraw()
	set_process(not reduced)


func _shape(kind: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	const N := 80
	for j in N:
		var ratio := float(j) / N
		var angle := TAU * ratio
		match kind:
			0:
				var tip := floori(ratio * 10)
				var a := Vector2.UP.rotated(TAU * tip / 10) * (1.0 if tip % 2 == 0 else 0.49)
				var b := Vector2.UP.rotated(TAU * (tip + 1) / 10) * (0.49 if tip % 2 == 0 else 1.0)
				pts.append(a.lerp(b, ratio * 10 - tip))
			1:
				var x := sin(angle)
				var y := 13 * cos(angle) - 5 * cos(2 * angle) - 2 * cos(3 * angle) - cos(4 * angle)
				pts.append(Vector2(x * x * x, -y / 17))
			2:
				if j < 32:
					pts.append(Vector2(0, 0.36) + Vector2.UP.rotated(TAU * j / 32.0) * Vector2(0.52, 0.43))
				else:
					var toe := floori((j - 32) / 12.0)
					var centre := Vector2((toe - 1.5) * 0.47, -0.29 if toe in [0, 3] else -0.62)
					pts.append(centre + Vector2.UP.rotated(TAU * j / 12.0) * Vector2(0.16, 0.21))
			3:
				pts.append(Vector2.UP.rotated(angle * 2.5) * (0.12 + ratio * 0.88))
	return pts


func _process(delta: float) -> void:
	for i in range(displays.size() - 1, -1, -1):
		var shell := displays[i]
		var age: float = shell.age
		if age < RISE and age + delta >= RISE and not shell.quiet:
			burst.emit()
		shell.age += delta
		if shell.age >= LIFE:
			displays.remove_at(i)
	queue_redraw()
	set_process(not displays.is_empty())


func _draw() -> void:
	for shell in displays:
		var age: float = shell.age
		var colour: Color = COLOURS[shell.kind]
		var centre: Vector2 = shell.to
		if age < RISE:
			var start: Vector2 = shell.from
			var u := clampf(age / RISE, 0, 1)
			var head := start.lerp(centre, 1 - (1 - u) * (1 - u))
			var tail := start.lerp(head, 0.74)
			draw_line(tail, head, Color(colour, 0.42), 4, true)
			draw_circle(head, 11, Color(colour, 0.36), true, -1, true)
			draw_circle(head, 5, Color.WHITE, true, -1, true)
			continue
		var t := age - RISE
		var fade := clampf((LIFE - age) / 0.83, 0.0, 1.0)
		var distance := 133.0 * (1.0 - exp(-t * 4.4))
		var fall := Vector2.DOWN * t * t * 11.0
		if t < 0.56:
			draw_circle(centre, 68 * (1 - t), Color(colour, 0.40 * (1 - t / 0.56)), true, -1, true)
		var j := 0
		for point: Vector2 in shell.points:
			var p := centre + point * distance + fall
			var tail := p - point * 11 * exp(-2 * t) - Vector2.DOWN * t * 3.2
			var glimmer := fade * (0.82 + 0.18 * cos(12 * t + j * 2.3))
			draw_line(tail, p, Color(colour, glimmer * 0.67), 3, true)
			draw_circle(p, 9.0, Color(colour, 0.22 * glimmer), true, -1, true)
			draw_circle(p, 4.3, Color(colour, glimmer), true, -1, true)
			draw_circle(p, 2.0, Color(Color.WHITE, fade), true, -1, true)
			j += 1
