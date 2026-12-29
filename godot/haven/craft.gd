extends RefCounted

## All models use a single cell centred on the origin. A cached set of
## transforms feeds the village, catalogue thumbnails and placement previews.
const Kit = preload("res://world/kit.gd")
const Plot = preload("res://haven/settlement.gd")
const TOY = preload("res://haven/toy.gdshader")
const PREVIEW = preload("res://haven/preview.gdshader")
const Y := Vector3.UP
const X := Vector3.RIGHT
const F := Vector3.BACK
const Z := Vector3.ZERO
const HALF := PI * .5
const FACE := Vector3(HALF, 0., 0.)
const D := Color("152155")
const S := Color("43548c")
const W := Color("fff3dc")
const C := Color("7cffff")
const H := Color("ffb11a")
const L := Color("fff690")
const R := Color("fe3951")
const ROSE := Color("ff74cd")
const WOOD := Color("864748")
const OAK := Color("e18445")
const LEAF := Color("159867")
const WATER := Color("2583e6")
const STEEL := Color("7b91cc")
const MOTION := ["windmill", "pinwheel", "fountain", "fire", "stage", "rocket", "carousel"]

var k := Kit.new()
var parts: Dictionary = {}
var transparent := ShaderMaterial.new()


func _init() -> void:
	k.opaque.shader = TOY
	k.library["round"] = _rounded_box()
	transparent.shader = PREVIEW
	transparent.render_priority = 3


func _face(vertices: PackedVector3Array, indices: PackedInt32Array, corners: Array) -> void:
	var a: int = corners[0]
	for k in range(1, corners.size() - 1):
		var b: int = corners[k]
		var c: int = corners[k + 1]
		var normal := (vertices[b] - vertices[a]).cross(vertices[c] - vertices[a])
		var reverse := normal.dot(vertices[a]) > 0.
		indices.append(a)
		indices.append(c if reverse else b)
		indices.append(b if reverse else c)


func _rounded_box() -> ArrayMesh:
	# Three points per corner yield six faces, twelve bevels and eight
	# triangle caps. Shared normals smooth the bevels under a moving sun.
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	for i in 8:
		var corner := Vector3(1 if i & 1 else -1, 1 if i & 2 else -1, 1 if i & 4 else -1)
		for axis in 3:
			var n := Z
			n[axis] = corner[axis]
			vertices.append(corner * .43 + n * .07)
			normals.append(n)
		var base := i * 3
		_face(vertices, indices, [base, base + 1, base + 2])
	for axis in 3:
		var bit := 1 << axis
		var b := (axis + 1) % 3
		var c := (axis + 2) % 3
		for side: int in [0, bit]:
			var a := side * 3 + axis
			var x := (1 << b) * 3
			var y := (1 << c) * 3
			_face(vertices, indices, [a, a + x, a + x + y, a + y])
		for i in 8:
			if i & bit:
				continue
			var left := i * 3
			var right := (i + bit) * 3
			_face(vertices, indices, [left + b, right + b, right + c, left + c])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func box(p: Vector3, dims: Vector3, c: Color, rot := Z, glow := 0.) -> void:
	if k.lite and dims.length_squared() < .46:
		k.block(p, dims, c, rot, glow)
	else:
		k.add("round", p, dims, c, glow, rot)


func paint(value: int) -> Color:
	return Color(Plot.COLOURS[value])


func dir(a: float) -> Vector3:
	return Vector3(cos(a), 0, sin(a))


func transform(at: Vector3, turn: int, unit: float = Plot.SIDE) -> Transform3D:
	return Transform3D(Basis(Y, turn * HALF).scaled_local(Vector3.ONE * unit), at)


func groups(kind: String, tone: int, animated := false) -> Dictionary:
	var code := kind + str(tone) + ("+" if animated else "")
	if not parts.has(code):
		var pending := k.groups
		k.groups = {}
		var origin := k.origin
		k.origin = Transform3D.IDENTITY
		if animated:
			motion(kind, paint(tone))
		else:
			shape(kind, paint(tone))
		parts[code] = k.groups
		k.groups = pending
		k.origin = origin
	return parts[code]


func add(piece: Array, where: Transform3D, still := true) -> void:
	var shape_data := groups(piece[0], piece[1])
	_merge(shape_data, where)
	if still and piece[0] in MOTION:
		add_motion(piece, where)


func add_motion(piece: Array, where: Transform3D) -> void:
	_merge(groups(piece[0], piece[1], true), where * Transform3D(Basis.IDENTITY, pivot(piece[0])))


func _merge(data: Dictionary, where: Transform3D) -> void:
	for key in data:
		var list: Array = data[key]
		var out: Array = k.groups.get_or_add(key, [])
		for i in range(0, list.size(), 2):
			out.append(where * list[i])
			out.append(list[i + 1])


func flush(parent: Node3D, ghost := false) -> void:
	if not ghost:
		k.flush(parent)
		return
	k.groups.erase("shadow")
	var normal := k.opaque
	k.opaque = transparent
	k.flush(parent)
	k.opaque = normal


func shape(kind: String, c: Color) -> void:
	match kind:
		"brick":
			box(Y * .496, Vector3(.994, .983, .994), c)
			box(Y * .971, Vector3(.843, .058, .843), c.lightened(.096))
			for x: float in [-1., 1.]:
				for z: float in [-1., 1.]:
					k.pipe(Vector3(.223 * x, .995, .223 * z), .036, .096, c.lightened(.224), .088, Z, .054, 8)
		"timber":
			for j in 3:
				box(Y * (.176 + j * .324), Vector3(.987, .306, .974), OAK.lightened(j * .063))
			for x: float in [-1., 1.]:
				box(X * .343 * x + Y * .494, Vector3(.118, .994, .996), c)
				for y: float in [.154, .822]:
					k.pipe(Vector3(x * .341, y, .505), .026, .041, D, -1., FACE)
		"path":
			box(Y * .054, Vector3(.989, .11, .989), c.darkened(.17))
			box(Y * .113, Vector3(.953, .074, .953), c.lightened(.12))
			box(Y * .143, Vector3(.727, .021, .727), c)
			for i in 4:
				k.ball(Y * .151 + dir(.785 + HALF * i) * .533, .026, W, .28, 6)
		"window":
			box(Y * .5, Vector3(.981, .99, .97), c)
			for x: float in [-1., 1.]:
				box(Y * .49 + F * .477 * x, Vector3(.728, .719, .047), W)
				box(Y * .499 + F * .499 * x, Vector3(.612, .596, .027), Color("2e67ce"))
				for j in 2:
					k.block(Y * .499 + F * .52 * x, Vector3(.65, .044, .03), W, F * HALF * j)
				k.block(Vector3(-.183, .714, .518 * x), Vector3(.124, .032, .02), C, Z, .83)
		"roof":
			roof(Y * .016, c, .893)
		"deck":
			box(Y * .821, Vector3(.98, .192, .98), D)
			for j in 4:
				box(Y * .943 + F * (j - 1.5) * .242, Vector3(.99, .112, .23), c.lightened(.042 * j))
			for x: float in [-1., 1.]:
				k.block(Y * .849 + X * .486 * x, Vector3(.032, .069, .891), C, Z, .93)
		"pine":
			k.rod(Z, Y * .998, .114, WOOD, .074)
			for j in 3:
				var p := Y * (.269 + j * .26)
				var hue := c.lerp(LEAF, .4).lightened(.068 * j)
				k.rod(p, p + Y * .635, .478 - .084 * j, hue, .008, 0., 8)
				k.rod(p + Y * .16, p + Y * .667, .364 - .062 * j, hue.lightened(.16), .004, 0., 8)
			k.ball(Y * 1.41, .066, H, .5, 8)
		"apple":
			k.rod(Z, Y * .824, .137, WOOD, .092)
			for i in 5:
				var a := TAU * i / 5.
				var p := Y * (.633 + .06 * (i % 2)) + dir(a) * .239
				k.rod(Y * .29, p, .054, WOOD, .028)
				k.ball(p, .264, c.lerp(LEAF, .43).lightened(.04 * i), 0., 10)
				k.ball(p + dir(a) * .228 - Y * .108, .087, R, .15, 9)
			k.ball(Y * .877, .315, c.lerp(LEAF, .14), 0., 11)
		"flowers":
			box(Y * .111, Vector3(.842, .203, .616), WOOD)
			box(Y * .213, Vector3(.892, .116, .673), OAK)
			for i in 5:
				var a := TAU * i / 5.
				var p := dir(a) * .241 * Vector3(1.22, 0, .68)
				var flower := Y * (.438 + .137 * (i % 3)) + p
				k.rod(p, flower, .03, LEAF)
				k.orb(flower - Y * .119, Vector3(.148, .084, .085), LEAF, F * a, 0., 8)
				for j in 5:
					var petal := dir(TAU * j / 5.)
					k.ball(flower + Vector3(petal.x, petal.z, .0) * .087, .069, c if i % 2 else W, .13, 7)
				k.ball(flower + F * .043, .063, H, .62, 8)
		"pond", "fountain":
			k.pipe(Y * .086, .142, .491, STEEL, .445, Z, 0., 16)
			k.pipe(Y * .166, .052, .408, c.lerp(WATER, .681), -1., Z, .41, 18)
			for i in 10:
				k.ball(Y * .13 + dir(i * TAU / 10.) * .441, .101, STEEL.lightened(.071 * (i % 3)), 0., 6)
			if kind == "pond":
				for i in 3:
					var leaf := Y * .196 + dir(i * 2.) * .233
					k.pipe(leaf, .026, .097, LEAF)
					if i == 1:
						k.ball(leaf + Y * .058, .059, ROSE)
			else:
				k.pipe(Y * .292, .352, .121, STEEL, .092)
				k.pipe(Y * .476, .163, .119, W, .242)
				k.pipe(Y * .578, .063, .229, WATER)
		"lamp":
			k.pipe(Y * .088, .176, .24, D, .167)
			k.pipe(Y * .504, .772, .069, WOOD, .051)
			k.pipe(Y * .833, .084, .214, H)
			box(Y * .994, Vector3(.296, .321, .29), c.lightened(.48), Z, .87)
			k.pipe(Y * 1.22, .19, .246, c, .046, Z, .1, 6)
			k.ball(Y * 1.337, .047, H)
			for i in 4:
				k.pipe(Y + dir(TAU * i / 4. + .785) * .2, .324, .022, WOOD)
			k.halo(Y, .58, .58, c, .39)
		"tent":
			box(Y * .088, Vector3(.973, .13, .846), OAK)
			for x: float in [-1., 1.]:
				box(X * x * .246 + Y * .487, Vector3(.123, .918, .859), c, F * .542 * x)
				k.rod(Vector3(.443 * x, .104, .417), Vector3(0, .866, .417), .044, W)
				k.rod(Vector3(.25 * x, .124, .417), Vector3(0, .658, .418), .046, H)
			k.rod(Y * .106 + F * .387, Y * .77 + F * .387, .263, D, .014, 0., 4)
			flag(Y * .79, c)
		"cottage":
			box(Y * .349, Vector3(.821, .655, .76), W)
			box(Y * .124, Vector3(.884, .141, .789), OAK)
			door(F * .394 - X * .127, c)
			k.pipe(Vector3(.229, .407, .4), .088, .118, H, -1., FACE, .59)
			k.ring(Vector3(.229, .407, .449), .119, .022, WOOD, FACE)
			box(Vector3(.247, .948, -.182), Vector3(.116, .273, .142), WOOD)
			roof(Y * .621, c, .578)
		"tower":
			k.pipe(Y * .463, .926, .383, Color("d4d7ee"), .34, Z, 0., 9)
			k.pipe(Y * .859, .238, .354, c, .463, Z, 0., 9)
			for i in 7:
				var p := dir(i * TAU / 7.) * .363
				box(p + Y * 1.022, Vector3(.174, .132, .169), W)
			k.pipe(Y * 1.184, .394, .329, c, .035, Z, 0., 9)
			door(F * .349, WOOD)
			flag(Y * 1.301, c)
		"gate":
			for x: float in [-1., 1.]:
				box(X * .426 * x + Y * .476, Vector3(.145, .931, .395), c)
				box(X * .426 * x + Y * .113, Vector3(.171, .216, .451), D)
			box(Y * 1.024, Vector3(.989, .219, .493), c)
			box(Y * 1.151, Vector3(.993, .095, .535), W)
			k.paw(F * .257 + Y * 1.016, .631, H, .72)
		"fire":
			for i in 9:
				k.ball(Y * .114 + dir(i * TAU / 9.) * .376, .103, STEEL, 0., 7)
			for i in 3:
				var axis := dir(PI * i / 3.)
				k.rod(Y * .176 - axis * .284, Y * .176 + axis * .284, .094, WOOD)
		"windmill":
			k.pipe(Y * .521, 1.042, .361, W, .258, Z, 0., 9)
			k.pipe(Y * 1.162, .317, .394, c, .089, Z, 0., 9)
			door(F * .322, c)
		"spring":
			k.pipe(Y * .088, .166, .491, D, .467, Z, .05, 12)
			k.pipe(Y * .22, .109, .466, c, .429)
			k.ring(Y * .276, .378, .034, W, Z, .73, 16)
			for x: float in [-1., 1.]:
				k.rod(Vector3(0, .298, -.142), Vector3(.207 * x, .298, .117), .041, D)
		"pinwheel":
			k.pipe(Y * .086, .172, .181, c, .133)
			k.pipe(Y * .584, 1.113, .047, W)
		"stage":
			k.pipe(Y * .097, .192, .478, D)
			k.ring(Y * .21, .439, .039, c, Z, .84, 20)
			for x: float in [-1., 1.]:
				box(Y * .301 + X * x * .317 - F * .315, Vector3(.214, .555, .183), D)
				k.ball(Vector3(x * .317, .389, -.228), .078, c, .42)
		"rocket":
			k.pipe(Y * .08, .16, .434, D, .472)
			k.ring(Y * .16, .39, .032, c, Z, .97)
		"scope":
			for i in 3:
				k.rod(dir(TAU * i / 3.) * .331, Y * .526, .044, WOOD)
			k.ball(Y * .526, .091, H)
			k.rod(Vector3(-.268, .416, .03), Vector3(.269, .966, .05), .096, c, .14)
			k.rod(Vector3(.262, .959, .05), Vector3(.347, 1.041, .055), .171, D)
			k.ball(Vector3(.323, 1.013, .051), .134, C, .74)
		"carousel":
			k.pipe(Y * .113, .225, .48, OAK, .481)
			k.pipe(Y * .507, .943, .055, WOOD)
			k.pipe(Y * .973, .239, .497, c, .068, Z, 0., 10)
			k.ring(Y * .86, .462, .033, H, Z, .42)
			k.ball(Y * 1.113, .062, H)
	if kind not in Plot.STACK and kind != "path":
		k.shadow(Y * .019, .702, .522, .492)


func roof(p: Vector3, c: Color, h: float) -> void:
	k.pipe(p + Y * h * .5, h, .681, c, .097, Vector3(0, PI * .25, 0), 0., 4)
	box(p + Y * .048, Vector3(.986, .099, .986), c.darkened(.142))


func door(p: Vector3, c: Color) -> void:
	box(p + Y * .25, Vector3(.25, .448, .057), WOOD)
	box(p + Y * .22 + F * .032, Vector3(.192, .42, .046), c)
	k.ball(p + Vector3(.049, .217, .063), .023, H, .71)
	box(p + Y * .038 + F * .066, Vector3(.281, .076, .147), W)


func flag(p: Vector3, c: Color) -> void:
	k.rod(p, p + Y * .346, .021, WOOD)
	k.block(p + Vector3(.098, .273, 0), Vector3(.198, .139, .034), c.lightened(.14))
	k.paw(p + Vector3(.088, .251, .02), .413, W, .71)


func pivot(kind: String) -> Vector3:
	match kind:
		"windmill":
			return Vector3(0, .876, .397)
		"pinwheel":
			return Vector3(0, .962, .103)
		"fountain":
			return Y * .623
		"fire":
			return Y * .183
		"stage":
			return Y * .238
		"rocket":
			return Y * .172
		_:
			return Z


func motion(kind: String, c: Color) -> void:
	match kind:
		"windmill", "pinwheel":
			var radius := .504 if kind == "windmill" else .435
			for i in 4:
				var dir2 := Vector3(cos(HALF * i), sin(HALF * i), 0)
				k.rod(Z, dir2 * radius, .026, WOOD)
				k.block(
					dir2 * radius * .651,
					Vector3(.333, .114, .044),
					W if i % 2 == 0 else c,
					F * (HALF * i + .16)
				)
			k.ball(F * .064, .106, H)
		"fountain":
			for i in 6:
				var p := dir(i * TAU / 6.) * .159
				k.rod(Z, p + Y * .312, .029, C, .021, .9)
				k.ball(p + Y * .329, .055, C, .813, 7)
			k.ball(Y * .41, .084, W, .89)
		"fire":
			for i in 5:
				var p := dir(i * 1.29) * .113
				k.rod(p, p + Y * (.293 + .123 * (i % 3)), .132, R if i % 2 else H, .007, .81, 6)
			k.halo(Y * .259, .617, .522, H, .43)
			k.rod(Y * .131, Y * .713, .123, L, .007, 1.)
		"stage":
			for i in 6:
				k.pipe(dir(i * TAU / 6.) * .244, .046, .09, [H, C, c][i % 3], -1., Z, 1., 6)
			k.pipe(Y * .024, .017, .108, W)
		"rocket":
			k.pipe(Y * .45, .674, .19, W, .169)
			k.pipe(Y * .924, .304, .181, c, .009)
			k.pipe(F * .177 + Y * .583, .051, .095, WATER, -1., FACE)
			k.ring(F * .218 + Y * .583, .091, .022, H, FACE)
			for i in 4:
				k.rod(dir(i * HALF) * .252, Y * .382, .096, c, .077)
			k.pipe(Y * .085, .113, .109, D)
		"carousel":
			for i in 4:
				var p := dir(i * HALF) * .291
				k.pipe(p + Y * .532, .689, .022, W)
				k.ball(p + Y * .469, .106, [c, H, C, R][i], .146)
				k.paw(p + Y * .452 + F * .106, .441, W, .67)
