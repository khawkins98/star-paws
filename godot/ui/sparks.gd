extends Control

## A local drawing layer. Stars use the same coordinate system as the HUD.
var points := PackedVector2Array()
var speeds := PackedVector2Array()
var life := 0.0
var burst := false
var colours := [Color("82ffed"), Color("ffd33f"), Color("ffffff"), Color("f79f57"), Color("a7b3ff")]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 84 if burst else 48:
		if burst:
			var start := 0 if i % 2 == 0 else 1600
			points.append(Vector2(start, randf_range(550, 830)))
			speeds.append(Vector2(randf_range(70, 810) * (1 if start == 0 else -1), -randf_range(440, 1200)))
		else:
			points.append(Vector2(randf() * 1600, randf() * 900))
			speeds.append(Vector2(randf_range(0.55, 1.8), randf_range(2, 7)))


func _process(delta: float) -> void:
	life += delta
	if burst and life >= 2.4:
		queue_free()
	else:
		queue_redraw()


func _draw() -> void:
	for i in points.size():
		var ink: Color = colours[i % colours.size()]
		if burst:
			var pos := points[i] + speeds[i] * life + Vector2(0, 510 * life * life)
			ink.a = clampf((2.3 - life) * 2, 0, 1)
			draw_set_transform(pos, life * 5 + i)
			draw_rect(Rect2(-5, -10 * sin(i + life * 3), 10, 16 * absf(sin(i + life * 3))), ink)
		else:
			var glow := sin(life * speeds[i].x + i * 4.2) * .48 + .52
			draw_set_transform(points[i] + Vector2(4, 6) * glow, 0)
			ink.a = glow * 0.9
			var r := speeds[i].y * glow
			draw_circle(Vector2.ZERO, r * .42, ink, true, -1, true)
			if r > 3.0:
				draw_line(Vector2(-r, 0), Vector2(r, 0), ink, 1.4, true)
				draw_line(Vector2(0, -r), Vector2(0, r), ink, 1.5, true)
