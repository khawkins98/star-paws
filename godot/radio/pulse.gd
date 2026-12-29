extends Control
## A short signal travels from the physical socket into the matching part of the display.

const UI := preload("res://ui/kit.gd")

var start := Vector2.ZERO
var finish := Vector2.ZERO
var duration := 0.32
var age := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	age += delta
	if age >= duration + 0.14:
		queue_free()
	else:
		queue_redraw()


func _draw() -> void:
	for i in 12:
		var ratio := (age - 0.009 * i) / duration
		if ratio < 0 or ratio > 1:
			continue
		var point := start.bezier_interpolate(
			start + Vector2.UP * 47, finish + Vector2.DOWN * 43, finish, ratio
		)
		var strength := 1.0 - i / 12.0
		draw_circle(point, 13 * strength, Color(UI.MINT, 0.25), true, -1, true)
		draw_circle(point, 5 * strength, UI.GOLD if i <= 2 else UI.MINT, true, -1, true)
	if age >= duration:
		var u := clampf((age - duration) / 0.14, 0, 1)
		draw_arc(finish, 6 + 23 * u, 0, TAU, 24, Color(UI.GOLD, 1 - u), 3, true)
