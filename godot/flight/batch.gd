extends RefCounted

## A small indexed mesh builder. Angles are in radians, box sizes are full
## extents and spheres take radii. Shape faces use explicit normals so bevels
## and painted seams render consistently on mobile and desktop GPUs.
const PAINT = preload("res://flight/paint.gdshader")
const Z_AXIS := Vector3(PI / 2, 0, 0)
const ONE := Vector3.ONE

# 0 is the full preview mesh, 1 preserves rounded silhouettes in flight
# and 2 is the low-poly version for small or distant objects.
var detail: int
var points := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var indices := PackedInt32Array()


func _init(level := 0) -> void:
	detail = level


static func material(haze := 0xa2deff, dusk := 0.0, fog := 1.0, polished := false) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = PAINT
	var color := tint(haze)
	mat.set_shader_parameter("horizon", Vector3(color.r, color.g, color.b))
	mat.set_shader_parameter("dusk", dusk)
	mat.set_shader_parameter("fog", fog)
	mat.set_shader_parameter("polished", polished)
	mat.set_shader_parameter("gloss", 0.29 if polished else 0.095)
	return mat


static func tint(ink: int, glow := 0.0) -> Color:
	var color := Color.hex((ink << 8) | 255)
	color.a = glow
	return color


func mesh(mat: Material) -> ArrayMesh:
	var result := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	result.surface_set_material(0, mat)
	return result


static func put(parent: Node3D, model: Mesh, p := Vector3.ZERO, size := 1.0) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = model
	part.position = p
	part.scale = Vector3.ONE * size
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part


func vertex(p: Vector3, n: Vector3, c: Color) -> void:
	points.append(p)
	normals.append(n)
	colors.append(c)


func triangle(a: int, b: int, c: int) -> void:
	indices.append(a)
	indices.append(b)
	indices.append(c)


func quad(a: int, b: int, c: int, d: int) -> void:
	triangle(a, b, d)
	triangle(d, b, c)


func panel(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	var start := points.size()
	var n := (b - a).cross(d - a).normalized()
	vertex(a, n, color)
	vertex(b, n, color)
	vertex(c, n, color)
	vertex(d, n, color)
	quad(start, start + 1, start + 2, start + 3)


## Extrude a convex silhouette from a local X/Y plane towards Z. The bevel
## joins the outline to a smaller inset on each face.
func plate(
	ink: int,
	outline: PackedVector2Array,
	p: Vector3,
	thickness: float,
	r := Vector3.ZERO,
	bevel := 0.0,
	glow := 0.0,
	top_ink := -1
) -> void:
	var c := tint(ink, glow)
	var m := Basis.from_euler(r)
	var axis := m.z
	var count := outline.size()
	var center := Vector2.ZERO
	var low := INF
	var high := -INF
	for a in outline:
		center += a
		low = minf(low, a.y)
		high = maxf(high, a.y)
	center /= count
	var wall := PackedVector3Array()
	var cap := PackedVector3Array()
	var paint := PackedColorArray()
	for a in outline:
		var outer := m * Vector3(a.x, a.y, 0)
		var inset := (center - a).normalized() * bevel
		wall.append(outer)
		cap.append(outer + m * Vector3(inset.x, inset.y, 0))
		paint.append(c if top_ink < 0 else c.lerp(tint(top_ink, glow), inverse_lerp(low, high, a.y)))
	var h := thickness * 0.5
	var mid := maxf(h - bevel, 0.0)
	for side in [-1.0, 1.0]:
		var dir: Vector3 = side * axis
		var start := points.size()
		for i in count:
			vertex(p + cap[i] + h * dir, dir, paint[i])
		for i in range(1, count - 1):
			triangle(start, start + i, start + i + 1)
	for i in count:
		var j := (i + 1) % count
		var n := (wall[j] - wall[i]).cross(axis).normalized()
		if n.dot(wall[i] - m * Vector3(center.x, center.y, 0)) < 0.0:
			n = -n
		var start := points.size()
		for side in [-1.0, 1.0]:
			var dir: Vector3 = side * axis
			vertex(p + wall[i] + mid * dir, n, paint[i])
			vertex(p + wall[j] + mid * dir, n, paint[j])
		quad(start, start + 1, start + 3, start + 2)
		if bevel > 0.0:
			for side in [-1.0, 1.0]:
				var dir: Vector3 = side * axis
				var slope := (n + dir).normalized()
				start = points.size()
				vertex(p + wall[i] + mid * dir, slope, paint[i])
				vertex(p + wall[j] + mid * dir, slope, paint[j])
				vertex(p + cap[i] + h * dir, slope, paint[i])
				vertex(p + cap[j] + h * dir, slope, paint[j])
				quad(start, start + 1, start + 3, start + 2)


func box(ink: int, p: Vector3, size: Vector3, r := Vector3.ZERO, glow := 0.0, bevel := 0.0) -> void:
	var h := size * 0.5
	if bevel > 0:
		var x := h.x
		var z := h.z
		var b := minf(h.y * 0.9, bevel)
		var shape := PackedVector2Array(
			[
				Vector2(-x + b, -z),
				Vector2(x - b, -z),
				Vector2(x, -z + b),
				Vector2(x, z - b),
				Vector2(x - b, z),
				Vector2(-x + b, z),
				Vector2(-x, z - b),
				Vector2(-x, -z + b)
			]
		)
		plate(ink, shape, p, size.y, (Basis.from_euler(r) * Basis.from_euler(Z_AXIS)).get_euler(), b, glow)
		return
	var color := tint(ink, glow)
	var m := Basis.from_euler(r).scaled_local(h)
	for i in 3:
		var v := m[(i + 1) % 3]
		var w := m[(i + 2) % 3]
		for s in [-1.0, 1.0]:
			var u: Vector3 = m[i] * s
			var a := p + u
			var t: Vector3 = v * s
			panel(a - t - w, a + t - w, a + t + w, a - t + w, color)


## Ellipsoid patches also make paint bands following the contour of a hull.
func orb(
	ink: int,
	p: Vector3,
	radius: Vector3,
	r := Vector3.ZERO,
	glow := 0.0,
	sides := 9,
	steps := 5,
	from_lat := 0.0,
	to_lat := PI,
	azimuth := 0.0,
	arc := TAU,
	top_ink := -1
) -> void:
	if detail == 2:
		sides = mini(6, sides)
		steps = mini(3, steps)
	elif detail == 1:
		sides = maxi(4, roundi(sides * 0.68))
		steps = maxi(mini(steps, 3), roundi(steps * 0.68))
	var m := Basis.from_euler(r)
	var color := tint(ink, glow)
	var start := points.size()
	for j in steps + 1:
		var t := float(j) / steps
		var lat := lerpf(from_lat, to_lat, t)
		var c := color if top_ink < 0 else tint(top_ink, glow).lerp(color, t)
		for i in sides + 1:
			var a := azimuth + arc * i / sides
			var u := Vector3(cos(a) * sin(lat), cos(lat), sin(a) * sin(lat))
			vertex(p + m * (u * radius), m * (u / radius).normalized(), c)
			if i and j:
				var k := start + j * (sides + 1) + i
				if j > 1 or from_lat > 0:
					triangle(k - sides - 2, k - sides - 1, k - 1)
				if j < steps or to_lat < PI:
					triangle(k - 1, k - sides - 1, k)


## A circular frustum centred at p, with optional smoothing for machined parts.
func tube(
	ink: int,
	p: Vector3,
	lower: float,
	upper: float,
	length: float,
	r := Vector3.ZERO,
	glow := 0.0,
	sides := 8,
	smooth := false,
	caps := true,
	top_ink := -1,
	phase := 0.0
) -> void:
	if detail == 2:
		sides = mini(6, sides)
	elif detail == 1 and sides > 8:
		sides = maxi(8, roundi(0.61 * sides))
	var m := Basis.from_euler(r)
	var c := tint(ink, glow)
	var t := c if top_ink < 0 else tint(top_ink, glow)
	var bottom := p - m.y * length * 0.5
	var top := p + m.y * length * 0.5
	var start := points.size()
	for i in sides + 1:
		var angle := phase + TAU * i / sides
		var axis := m * Vector3(cos(angle), 0, sin(angle))
		var a := bottom + axis * lower
		var b := top + axis * upper
		if smooth:
			var n := (axis * length + m.y * (lower - upper)).normalized()
			vertex(a, n, c)
			vertex(b, n, t)
			if i:
				var k := start + 2 * i
				quad(k - 2, k - 1, k + 1, k)
		elif i < sides:
			var next := angle + TAU / sides
			var w := m * Vector3(cos(next), 0, sin(next))
			var n := ((axis + w).normalized() * length + m.y * (lower - upper)).normalized()
			var k := points.size()
			vertex(a, n, c)
			vertex(b, n, t)
			vertex(top + w * upper, n, t)
			vertex(bottom + w * lower, n, c)
			if lower > 0.0:
				triangle(k, k + 1, k + 3)
			if upper > 0.0:
				triangle(k + 3, k + 1, k + 2)
	if not caps:
		return
	start = points.size()
	for i in sides:
		var a := phase + TAU * i / sides
		var u := m * Vector3(cos(a), 0, sin(a))
		vertex(bottom + u * lower, -m.y, c)
		vertex(top + u * upper, m.y, t)
		if i >= 2:
			if lower > 0.0:
				triangle(start, start + 2 * i, start + 2 * i - 2)
			if upper > 0.0:
				triangle(start + 1, start + 2 * i + 1, start + 2 * i - 1)


func bar(ink: int, a: Vector3, b: Vector3, radius: float, glow := 0.0, sides := 6) -> void:
	var direction := b - a
	var r := Quaternion(Vector3.UP, direction.normalized()).get_euler()
	tube(ink, (a + b) * 0.5, radius, radius, direction.length(), r, glow, sides)


## Rings face the viewer (+Z) by default. Arcs start on local +X.
func ring(
	ink: int,
	p: Vector3,
	radius: float,
	width: float,
	r := Vector3.ZERO,
	glow := 0.0,
	sides := 32,
	depth := 6,
	arc := TAU
) -> void:
	if detail > 0:
		sides = mini(12, sides) if detail == 2 else maxi(4, roundi(sides * 0.71))
		depth = mini(4, depth)
	var m := Basis.from_euler(r)
	var c := tint(ink, glow)
	var start := points.size()
	for i in sides + 1:
		var a := i * arc / sides
		var u := m * Vector3(cos(a), sin(a), 0)
		for j in depth + 1:
			var b := TAU * j / depth
			var n := u * cos(b) + m.z * sin(b)
			vertex(p + u * radius + n * width, n, c)
			if i and j:
				var k := start + i * (depth + 1) + j
				quad(k - depth - 2, k - depth - 1, k, k - 1)
