extends MeshInstance3D

const SKY = preload("res://flight/sky.gdshader")
const Batch = preload("res://flight/batch.gd")
const Biome = preload("res://flight/biome.gd")
const Route = preload("res://flight/route.gd")
const PARALLAX = preload("res://flight/parallax.gdshader")


func configure(route: Route, palette: Biome) -> void:
	var plane := QuadMesh.new()
	plane.size = Vector2(2, 2)
	mesh = plane
	extra_cull_margin = 2000.0
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var canvas := SubViewport.new()
	canvas.disable_3d = true
	canvas.size = Vector2i(2048, 1120)
	canvas.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(canvas)
	var fill := ColorRect.new()
	fill.size = canvas.size
	var mat := ShaderMaterial.new()
	mat.shader = SKY
	for key in ["zenith", "sky", "horizon", "cloud", "planet", "bands", "aurora"]:
		var ink := Batch.tint(palette.get(key))
		mat.set_shader_parameter(key, Vector3(ink.r, ink.g, ink.b))
	var side := 1.0 if route.leg != 1 else -1.0
	var radius := 0.145 if route.episode != 1 else 0.176
	mat.set_shader_parameter("gas_giant", Vector3(side * 0.398, 0.203, radius))
	mat.set_shader_parameter("tilt", -side * (0.27 + route.zone * 0.063))
	mat.set_shader_parameter("dusk", palette.dusk)
	var noise := FastNoiseLite.new()
	noise.seed = route.seed_value
	noise.frequency = 0.045
	noise.fractal_octaves = 4
	var image := noise.get_seamless_image(256, 256)
	image.generate_mipmaps()
	mat.set_shader_parameter("grain", ImageTexture.create_from_image(image))
	fill.material = mat
	canvas.add_child(fill)
	var backdrop := ShaderMaterial.new()
	backdrop.shader = PARALLAX
	backdrop.render_priority = -128
	backdrop.set_shader_parameter("map", canvas.get_texture())
	plane.material = backdrop
