extends Control
## Animated VU bars, with a reflection and a slow sweep on the tuner dial.

const UI := preload("res://ui/kit.gd")

var fraction := 0.0
var sent := false
var reduced := false
var time := 0.0
var dial := false


func _ready() -> void:
	set_process(not reduced)


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	if dial:
		_dial()
		return
	var count := 35
	var gap := size.x / count
	for i in count:
		var x := gap * (i + 0.5)
		var wave := sin(time * 4.0 + i * 0.44) * cos(i * 0.21 - time * 2.0)
		var height := 1.8 + (0.25 + 0.75 * fraction) * absf(wave) * size.y * 0.43
		var hue := UI.GOLD if sent else UI.MINT if i < count * fraction else Color("588bce")
		var c := Vector2(x, size.y * 0.5)
		draw_line(c - Vector2.UP * height, c + Vector2.UP * height, hue, gap * 0.55, true)


func _dial() -> void:
	var low := 13.0
	var high := size.x - 13
	for i in 41:
		var x := lerpf(low, high, i / 40.0)
		var major := i % 5 == 0
		var a := Vector2(x, 8)
		var b := Vector2(x, 32 if major else 20)
		draw_line(a, b, UI.MINT if i <= 40 * fraction else Color("4a74b0"), 3 if major else 2, true)
	var needle := lerpf(low, high, fraction)
	if not reduced and not sent:
		needle += sin(time * 3.2) * 2.0
	draw_line(Vector2(needle, 2), Vector2(needle, 37), UI.GOLD, 4)
	draw_circle(Vector2(needle, 37), 6, UI.GOLD, true, -1, true)
