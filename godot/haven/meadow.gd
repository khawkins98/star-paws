extends Node3D

## A floating garden with a tide pool, waterfalls and a luminous survey grid.
const Build = preload("res://haven/craft.gd")
const Plot = preload("res://haven/settlement.gd")
const Kit = preload("res://world/kit.gd")
const UI = preload("res://ui/kit.gd")
const SkyArt = preload("res://world/sky.gdshader")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.ZERO
const F := Vector3.BACK
const HALF := PI * .5

var model := Build.new()
var k: Kit = model.k
var sky := ShaderMaterial.new()
var ground := ShaderMaterial.new()
var moons: Array[Node3D] = []
var medals: Node3D
var dock_lights := -1
var night := 0.
var lining := 1.
var beach: Node3D


func form(dark: bool) -> void:
	k.rng.seed = 4017
	_sky()
	_layers()
	_shore()
	_moons()
	light(1. if dark else 0.)


func _sky() -> void:
	sky.shader = SkyArt
	sky.render_priority = 122
	sky.set_shader_parameter("sign_x", 1.)
	var quad := QuadMesh.new()
	quad.size = Vector2(2., 2.)
	var bg := MeshInstance3D.new()
	bg.mesh = quad
	bg.material_override = sky
	bg.extra_cull_margin = 380.
	bg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bg)


func light(value: float) -> void:
	night = value
	k.opaque.set_shader_parameter("night", night)
	sky.set_shader_parameter("night", night)
	ground.set_shader_parameter("night", night)
	var keys := ["zenith", "day", "mist", "sea", "planet", "band"]
	var sunshine := ["1d2d88", "4789ea", "95e4f2", "7973df", "fff2a1", "ff6b74"]
	var moonlight := ["080b39", "133576", "69429e", "123672", "81f9f8", "9f83ff"]
	for i in 6:
		var color := Color(sunshine[i]).lerp(Color(moonlight[i]), night)
		sky.set_shader_parameter(keys[i], Vector3(color.r, color.g, color.b))


func _layers() -> void:
	var meadow := CylinderMesh.new()
	meadow.height = .15
	meadow.top_radius = 20.12
	meadow.bottom_radius = 20.14
	meadow.radial_segments = 84
	meadow.rings = 0
	ground.shader = preload("res://haven/meadow.gdshader")
	ground.set_shader_parameter("side", Plot.SIDE)
	var green := MeshInstance3D.new()
	green.mesh = meadow
	green.position = -Y * .076
	green.material_override = ground
	green.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(green)
	k.pipe(-Y * .51, .86, 20.06, Color("2a95b5"), 20.14, Z, 0., 72)
	k.pipe(-Y * 1.29, .87, 19.39, Color("325589"), 20.18, Z, 0., 72)
	k.pipe(-Y * 1.742, .194, 19.51, Kit.HONEY, 19.62, Z, .467, 72)
	k.pipe(-Y * 5.78, 8.26, 9.42, Color("51397a"), 19.41, Z, 0., 18)
	k.ring(-Y * .23, 20.086, .16, Kit.ICE, Z, .671, 76)
	for i in 29:
		var a := i * TAU / 29.
		var dir := model.dir(a)
		var dist := 17.36 + k.rng.randf() * 1.08
		var point := dir * dist
		var height := k.rng.randf_range(3., 8.77)
		k.pipe(
			point - Y * (1.9 + height * .5),
			height,
			.772,
			Color("665597").lightened(k.rng.randf() * .16),
			1.53,
			Vector3(.1 * sin(a), .25 * i, .1 * cos(a)),
			0.,
			6
		)
		if i % 6 == 1:
			var start := dir * 19.68 - Y * .07
			var end := dir * 20.55 - Y * 13.
			k.rod(start, end, 1.34, Color("38c9ff"), .741, .33, 9)
			k.rod(start + dir * .82, end + dir * .54, .64, Color("8cfaff"), .274, .87, 8)
			k.rod(start + dir * 1.16, end + dir * .685, .17, Color.WHITE, .05, .97, 7)
	k.flush(self)


func _shore() -> void:
	beach = k.node(self)
	var props := 55 if k.lite else 76
	for i in props:
		var a := i * TAU / props + .106
		var dir := model.dir(a)
		var spot := dir * k.rng.randf_range(15.27, 17.87)
		if maxf(absf(spot.x), absf(spot.z)) < 14.17:
			continue
		if absf(spot.x) < 3.54 and spot.z > 12.:
			continue
		if i % 4 == 0:
			var scale := k.rng.randf_range(1.44, 2.38)
			if absf(spot.z) < 8. or spot.z < 0.:
				scale *= 1.33
			model.add(["pine" if i % 3 else "apple", 1, i % 4], model.transform(spot, i % 4, scale))
		elif i % 4 == 1:
			boulder(spot, k.rng.randf_range(.68, 1.41), i % 3)
		elif i % 4 == 2:
			model.add(["flowers", 3 if i % 3 else 0, 0], model.transform(spot, 0, 1.64))
		else:
			k.shadow(spot + Y * .036, 1.41, .7, .42)
			for j in 3:
				var p := spot + model.dir(2.1 * j) * .4
				k.orb(p + Y * .284, Vector3(.51, .481, .471), Color("19aa73").lightened(j * .08), Z, 0., 9)
				if j % 2 == 0:
					k.ball(p + Y * .712, .132, Kit.LEMON, .551, 7)
	for i in 27 if k.lite else 94:
		var angle := k.rng.randf_range(0., TAU)
		var p := model.dir(angle) * k.rng.randf_range(14.03, 18.57)
		if maxf(absf(p.x), absf(p.z)) < 13.75:
			continue
		if absf(p.x) < 3.19 and p.z > 12.:
			continue
		for j in 3:
			k.rod(p, p + model.dir(2.06 * j) * .12 + Y * (.13 + .036 * j), .059, Color("b1ef81"), .004, 0., 4)
	model.flush(beach)
	# Two welcoming lamps and a broad dock outside the counting grid.
	var dock := k.node(self, F * 16.63)
	for j in 6:
		model.box(F * (.744 * j - 1.42), Vector3(5.71, .192, .721), Build.OAK.lightened((j % 3) * .039))
	for x: float in [-1., 1.]:
		model.add(["lamp", 0, 0], model.transform(Vector3(x * 2.35, .116, -1.37), 0, 1.93))
	k.origin = Transform3D(Basis(X, -HALF), Y * .126)
	k.paw(Z, 3.8, Kit.WHITE, .829)
	k.origin = Transform3D.IDENTITY
	k.flush(dock)
	medals = k.node(dock, F * 1.677)


func celebrate(total: int) -> void:
	if total == dock_lights:
		return
	dock_lights = total
	UI.clear(medals)
	for i in 8:
		var point := X * ((i - 3.5) * .686) + Y * .143
		k.pipe(point, .119, .296, Kit.DARK, -1., Z, .28, 12)
		if i < total:
			k.ring(point + Y * .053, .261, .033, Kit.HONEY, Z, .92, 12)
			for j in 5:
				var tip := point + model.dir(TAU * j / 5. - HALF) * .252
				k.rod(point + Y * .103, tip + Y * .106, .127, Kit.LEMON, .015, .94, 6)
		else:
			k.pipe(point + Y * .046, .054, .21, Color("4776ad"), -1., Z, .34, 12)
	k.flush(medals)


func boulder(p: Vector3, s: float, pattern: int) -> void:
	k.shadow(p + Y * .038, s * 1.28, s * .97, .46)
	k.orb(p + Y * s * .29, Vector3(.864, .684, .813) * s, Color("8184bc"), Vector3(.073, .486, .148), 0., 7)
	for i in 3:
		var a := model.dir(i * 1.982 + pattern)
		var start := p + a * .48 * s
		var top := start + (Y + a * .15) * s * (.848 + .211 * i)
		var c := Color("39edff") if i != pattern else Color("ffa5f6")
		k.rod(start, top, .147 * s, c, .243 * s, .421, 5)
		k.rod(top, top + Y * s * .325, s * .243, c.lightened(.42), .002, .7, 5)


func _moons() -> void:
	for i in 12:
		var dir := model.dir(TAU * (i + .33) / 12.)
		var p := dir * k.rng.randf_range(27.5, 35.)
		p.y = k.rng.randf_range(-10., -5.)
		var island := k.node(self, p)
		var s := k.rng.randf_range(.57, 1.28)
		island.scale = Vector3.ONE * s
		k.pipe(-Y * 2.317, 4.466, .951, Color("7860a9"), 3.64, Z, 0., 8)
		k.pipe(-Y * .212, .484, 3.692, Color("1ea593"), 3.966, Z, 0., 9)
		k.pipe(-Y * .049, .258, 3.913, Color("a4dd86"), 3.94, Z, 0., 9)
		boulder(X * 1.113, 1.01 + .15 * (i % 3), i % 3)
		match i % 4:
			0:
				model.add(["apple", 1, 0], model.transform(-X * 1.3, 0, 2.38))
			1:
				model.add(["lamp", 4, 0], model.transform(-X * 1.25, 0, 2.32))
			2:
				model.add(["pine", 1, 0], model.transform(-X * 1.3, 0, 2.83))
			3:
				model.add(["windmill", 3, 0], model.transform(-X * 1.3, 0, 2.92))
		k.flush(island)
		moons.append(island)
	for i in 16 if k.lite else 39:
		var dir := model.dir(k.rng.randf_range(.0, TAU))
		var p := dir * k.rng.randf_range(22., 44.) - Y * k.rng.randf_range(15., 25.)
		var s := k.rng.randf_range(.82, 1.29)
		k.orb(p, Vector3(5.1, 1.76, 3.8) * s, Color("d9dfff"), Z, .14, 9)
		k.orb(p - X * 2.7 * s, Vector3(2.42, 2.01, 2.66) * s, Color("e3e7ff"), Z, .14, 9)
		k.orb(p + Y * .77 * s, Vector3(3.21, 2.35, 3.1) * s, Color("f7fbff"), Z, .17, 14)
	k.flush(self)


func animate(t: float, camera: Camera3D, visiting: bool, level: int, hero := Z) -> void:
	k.opaque.set_shader_parameter("cutaway", visiting)
	if visiting:
		k.opaque.set_shader_parameter("focus", hero + Y * 1.03)
	sky.set_shader_parameter("time", t)
	sky.set_shader_parameter("drift", Vector2(sin(camera.rotation.y) * .055, 0.))
	ground.set_shader_parameter("elapsed", t)
	var grid := .07 if visiting else .51 if level > 0 else 1.
	if lining != grid:
		lining = grid
		ground.set_shader_parameter("lining", grid)
	for i in moons.size():
		var tile := moons[i]
		var behind := camera.global_transform.basis.z.dot(tile.position)
		tile.visible = behind < 3. and absf(behind) < 34.
		tile.rotation.z = .034 * cos(t * .62 + i * 2.4)
