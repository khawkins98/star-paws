extends RefCounted

## A single instanced mesh spans the entire route. No particles are spawned
## or tracked per frame. Animation time is supplied by the island, not the
## shader clock, so pausing or leaving a puzzle never advances the weather.
enum Kind { LEAF, FIREFLY, SNOW, BUBBLE, PAPER, MOTH }
const TYPES := [
	Kind.LEAF,
	Kind.FIREFLY,
	Kind.SNOW,
	Kind.PAPER,
	Kind.BUBBLE,
	Kind.PAPER,
	Kind.FIREFLY,
	Kind.FIREFLY,
	Kind.SNOW,
	Kind.BUBBLE,
	Kind.BUBBLE,
	Kind.FIREFLY,
	Kind.LEAF,
	Kind.PAPER,
	Kind.PAPER,
	Kind.FIREFLY,
	Kind.SNOW,
	Kind.MOTH,
]
const SHADER := preload("res://world/weather.gdshader")

var material: ShaderMaterial


func build(host: Node3D, area: int, reduced: bool, lite: bool) -> void:
	if reduced:
		return
	var kind: int = TYPES[area]
	var snow := kind == Kind.SNOW
	var density := 300 if snow else 162 if kind == Kind.FIREFLY else 112
	var random := RandomNumberGenerator.new()
	random.seed = 24678 + area
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = roundi(density * (.67 if lite else 1.))
	mm.custom_aabb = AABB(Vector3(-20., -2., -81.), Vector3(40., 16., 101.))
	for i in mm.instance_count:
		var side := 1. if i % 2 else -1.
		var x := random.randf_range(0. if snow else 3.8, 15.) * side
		var point := Vector3(x, 0., random.randf_range(-74., 13.))
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, point))
		mm.set_instance_custom_data(i, Color(random.randf(), random.randf(), random.randf(), random.randf()))
	var batch := MultiMeshInstance3D.new()
	batch.multimesh = mm
	material = ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("effect", kind)
	material.set_shader_parameter("ink", area == 13)
	batch.material_override = material
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	host.add_child(batch)


func tick(elapsed: float) -> void:
	if material:
		material.set_shader_parameter("time", elapsed)
