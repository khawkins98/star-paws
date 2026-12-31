extends Control

## A local drawing layer. Stars use the same coordinate system as the HUD.
var points := PackedVector2Array()
var speeds := PackedVector2Array()
var life := 0.0
var burst := false
var glow_texture: GradientTexture2D
var colours := [Color("82ffed"), Color("ffd33f"), Color("ffffff"), Color("f79f57"), Color("a7b3ff")]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Batch the tiny stars as tinted quads. Tessellating an antialiased circle
	# for each dot cost more triangles than the whole menu underneath.
	if not burst:
		glow_texture = GradientTexture2D.new()
		glow_texture.width = 16
		glow_texture.height = 16
		glow_texture.fill = GradientTexture2D.FILL_RADIAL
		glow_texture.fill_from = Vector2(.5, .5)
		glow_texture.fill_to = Vector2(1., .5)
		glow_texture.gradient = Gradient.new()
		glow_texture.gradient.offsets = PackedFloat32Array([0., .6, 1.])
		glow_texture.gradient.colors = PackedColorArray([Color.WHITE, Color.WHITE, Color(1., 1., 1., 0.)])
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
			var centre := points[i] + Vector2(4, 6) * glow
			ink.a = glow * 0.9
			var r := speeds[i].y * glow
			var radius := Vector2.ONE * r * .53
			draw_texture_rect(glow_texture, Rect2(centre - radius, radius * 2.), false, ink)
			if r > 3.0:
				var ray := Vector2(r, .9)
				draw_texture_rect(glow_texture, Rect2(centre - ray, ray * 2.), false, ink)
				ray = Vector2(.9, r)
				draw_texture_rect(glow_texture, Rect2(centre - ray, ray * 2.), false, ink)
