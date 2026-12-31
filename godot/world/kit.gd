extends RefCounted

## Batch simple shapes in local coordinates. Shader colours are already in display space.
const Plastic = preload("res://world/material.gdshader")
const Blur = preload("res://world/shadow.gdshader")
const WHITE = Color("fff5d5")
const SKIN = Color("ff7422")
const DARK = Color("101b41")
const STEEL = Color("384f7c")
const SNOW = Color("eef4ff")
const BLUE = Color("1d60cc")
const ICE = Color("68ffff")
const HONEY = Color("ffae1b")
const LEMON = Color("fff475")
const INK = Color("0d0e25")
const Z = Vector3.ZERO
const HALF = PI / 2.0

var lite := false
var rng := RandomNumberGenerator.new()
var library := {}
var opaque := ShaderMaterial.new()
var soft := ShaderMaterial.new()
var groups := {}
var origin := Transform3D.IDENTITY


func _init(low_detail := false) -> void:
	var device := RenderingServer.get_video_adapter_name().to_lower()
	lite = low_detail or "llvmpipe" in device or "swiftshader" in device or "software" in device
	opaque.shader = preload("res://world/matte.gdshader") if lite else Plastic
	soft.shader = Blur
	soft.render_priority = -4
	lighting(Color("bfe9ff"), 0.)


func lighting(mist: Color, night: float) -> void:
	opaque.set_shader_parameter("mist", Vector3(mist.r, mist.g, mist.b))
	opaque.set_shader_parameter("night", night)
	opaque.set_shader_parameter("bounce", Vector3(.58, .65, .82).lerp(Vector3(.48, .52, .79), night))
	opaque.set_shader_parameter("sunlight", Vector3(1.11, 1.055, .99).lerp(Vector3(.94, .97, 1.12), night))


func node(host: Node3D, at: Vector3 = Z) -> Node3D:
	var n := Node3D.new()
	host.add_child(n)
	n.position = at
	return n


func flush(host: Node3D) -> void:
	for key in groups:
		var items: Array = groups[key]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = library[key]
		mm.instance_count = items.size() >> 1
		for i in mm.instance_count:
			mm.set_instance_transform(i, items[i * 2])
			mm.set_instance_custom_data(i, items[i * 2 + 1])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = soft if key is String and key == "shadow" else opaque
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		host.add_child(mi)
	groups.clear()


func add(key, point: Vector3, scale: Vector3, color: Color, glow: float, rot) -> void:
	if not groups.has(key):
		groups[key] = []
	var list: Array = groups[key]
	var basis: Basis = rot if rot is Basis else Basis.from_euler(rot)
	list.append(origin * Transform3D(basis.scaled_local(scale), point))
	list.append(Color(color.r, color.g, color.b, glow))


func orb(point: Vector3, radii: Vector3, c: Color, rot = Z, glow := 0., q := 14) -> void:
	if lite:
		q = 5 if q <= 9 else 9 if q < 17 else 15
	if not library.has(q):
		var mesh := SphereMesh.new()
		mesh.radius = 1.
		mesh.height = 2.
		mesh.radial_segments = q
		mesh.rings = int(q * .6)
		library[q] = mesh
	add(q, point, radii, c, glow, rot)


func ball(point: Vector3, r: float, c: Color, glow := 0., q := 12) -> void:
	orb(point, Vector3.ONE * r, c, Z, glow, q)


func block(point: Vector3, dimensions: Vector3, c: Color, rot = Z, glow := 0.) -> void:
	if not library.has("box"):
		library.box = BoxMesh.new()
	add("box", point, dimensions, c, glow, rot)


func pipe(
	point: Vector3, h: float, base: float, c: Color, top: float = -1., rot = Z, glow := 0., q := 12
) -> void:
	if lite and q < 16:
		q = mini(q, 8)
	var ratio := 1. if top < 0 else snappedf(top / base, .05)
	var key := Vector2(q, ratio)
	if not library.has(key):
		var mesh := CylinderMesh.new()
		mesh.radial_segments = q
		mesh.rings = 0
		mesh.height = 1.
		mesh.bottom_radius = 1.
		mesh.top_radius = ratio
		library[key] = mesh
	add(key, point, Vector3(base, h, base), c, glow, rot)


func rod(p: Vector3, to: Vector3, r: float, c: Color, tip: float = -1., glow := 0., q := 10) -> void:
	var v := to - p
	if v.length_squared() < .000001:
		return
	pipe((p + to) * .5, v.length(), r, c, tip, Basis(Quaternion(Vector3.UP, v.normalized())), glow, q)


func ring(p: Vector3, r: float, w: float, c: Color, rot = Z, glow := 0., q := 32) -> void:
	var ratio := maxf(.018, snappedf(w / r, .04 if lite else .01))
	var key := Vector2(-q, ratio)
	if not library.has(key):
		var mesh := TorusMesh.new()
		mesh.rings = mini(20, q) if lite else q
		mesh.ring_segments = 5 if lite else 8
		mesh.inner_radius = 1. - ratio
		mesh.outer_radius = 1. + ratio
		library[key] = mesh
	add(key, p, Vector3.ONE * r, c, glow, rot)


func shadow(point: Vector3, rx: float, rz: float, strength := .54, c := Color("28104e")) -> void:
	if not library.has("shadow"):
		var mesh := PlaneMesh.new()
		mesh.size = Vector2(2., 2.)
		library.shadow = mesh
	add("shadow", point, Vector3(rx, 1., rz), c, strength, Z)


func halo(point: Vector3, rx: float, ry: float, c: Color, strength := .68) -> void:
	if not library.has("shadow"):
		var mesh := PlaneMesh.new()
		mesh.size = Vector2(2., 2.)
		library.shadow = mesh
	add("shadow", point, Vector3(rx, 1., ry), c, strength, Vector3(HALF, 0, 0))


func paw(p: Vector3, s: float, c: Color, glow := .5) -> void:
	for sign_x in [-1., 1.]:
		var x: float = sign_x
		orb(
			p + Vector3(x * .054, .14, 0) * s, Vector3(.042, .065, .016) * s, c, Vector3(0, 0, -x * .22), glow
		)
		orb(
			p + Vector3(x * .145, .072, 0) * s,
			Vector3(.039, .057, .016) * s,
			c,
			Vector3(0, 0, -x * .46),
			glow
		)
	orb(p + Vector3(0, -.046, 0) * s, Vector3(.123, .092, .019) * s, c, Z, glow)
