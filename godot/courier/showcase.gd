extends SubViewport

## A single transparent pass serves the whole toy shelf, or a close-up
## with an articulated lid, turntable and wind-up trick.
const Toy := preload("res://courier/clockwork.gd")
const Models := preload("res://courier/models.gd")
const B := preload("res://flight/batch.gd")
const UI := preload("res://ui/kit.gd")

var reduced := false
var _scene := Node3D.new()
var _star: Toy
var _case: Node3D
var _lid: Node3D
var _lights: Node3D
var _troupe: Array[Toy] = []
var _homes: Array[Vector3] = []
var _age := 0.
var _spin := 0.
var _trick := 1
var _winding := 0.


func setup(surface: Control, rect: Rect2, still: bool) -> void:
	reduced = still
	transparent_bg = true
	own_world_3d = true
	size = Vector2i(rect.size)
	msaa_3d = Viewport.MSAA_2X
	render_target_update_mode = UPDATE_ONCE
	surface.add_child(self)
	add_child(_scene)
	var camera := Camera3D.new()
	add_child(camera)
	camera.set_orthogonal(size.y * .01, .1, 80)
	camera.position = Vector3(0, 0, 24)
	camera.current = true
	UI.texture(surface, rect, get_texture(), false)


func exhibit(id: int, centre: Vector2, height: float) -> void:
	var figure := Toy.new()
	add_child(figure)
	figure.build(id, true)
	var pos := Vector3((centre.x - size.x * .5) * .01, (size.y * .5 - centre.y) * .01, 0)
	figure.position = pos
	figure.scale = Vector3.ONE * height * .004
	figure.rotation = Vector3(-.092, -.234, .049)
	figure.pose(0., 0.)
	_troupe.append(figure)
	_homes.append(pos)


func unbox(id: int, fresh: bool) -> void:
	_age = 0. if fresh and not reduced else 2.
	# Chrome plinth with a ring of tiny illuminated studs.
	var b := B.new()
	b.tube(Models.DARK, Vector3.ZERO, 1.596, 1.53, .157, Vector3.ZERO, .38, 48, true)
	b.tube(Models.VIOLET, Vector3(0, .15, 0), 1.524, 1.401, .197, Vector3.ZERO, .34, 48, true)
	b.tube(Models.ACQUA, Vector3(0, .242, 0), 1.435, 1.421, .044, Vector3.ZERO, .88, 48, true)
	b.tube(Models.MID, Vector3(0, .293, 0), 1.381, 1.337, .068, Vector3.ZERO, .34, 48, true)
	for j in 35:
		var a := TAU * j / 35.
		b.orb(Models.LEMON, Vector3(1.48 * sin(a), .141, 1.48 * cos(a)), Vector3.ONE * .031, Vector3.ZERO, .9)
	var plinth := Models.put(_scene, b)
	plinth.position = Vector3(0, -1.872, 0)
	plinth.rotation.x = .27
	var shadow := B.new()
	shadow.orb(0x223975, Vector3(0, .334, 0), Vector3(.986, .011, .64), Vector3.ZERO, .84, 30, 6)
	Models.put(plinth, shadow)
	_case = Models.lockbox(_scene)
	_lid = _case.get_child(0)
	var gems := B.new()
	for i in 12:
		var angle := TAU * i / 12
		var point := Vector3(sin(angle), cos(angle), -.27) * (1.721 if i % 2 else 1.916)
		var ink := Models.LEMON if i % 2 else Models.ACQUA
		for j in 2:
			gems.orb(ink, point, Vector3(.034, .12, .028), Vector3(0, 0, j * PI * .5), .88)
	_lights = Models.put(_scene, gems)
	_star = Toy.new()
	add_child(_star)
	_star.build(id, false)
	_feature(0.)


func wind() -> void:
	_trick = (_trick + 1) % 3
	_spin = 1.
	_age = maxf(_age, 1.42)
	if not reduced:
		return
	if _star:
		_pose(_star, _trick)
		_lights.rotation.z = .24 * _trick
	else:
		for i in _troupe.size():
			_pose(_troupe[i], (_trick + i) % 3)
	render_target_update_mode = UPDATE_ONCE


func _pose(figure: Toy, trick: int) -> void:
	figure.rotation.y = [-.52, .48, .0][trick]
	figure.pose(trick + 1., .75)


func _process(delta: float) -> void:
	if reduced:
		return
	var dt := minf(delta, .11)
	_age += dt
	var winding := _spin > 0.
	_spin = maxf(0., _spin - dt * .437)
	if _star:
		_feature(dt)
		render_target_update_mode = UPDATE_ONCE
	elif winding:
		var phase := 1. - _spin
		for i in _troupe.size():
			var toy := _troupe[i]
			var dance := clampf((phase - i * .029) * 1.59, 0., 1.)
			var beat := sin(dance * TAU)
			toy.position = _homes[i] + Vector3.UP * absf(beat) * .167
			toy.rotation.z = .049 + beat * .348
			toy.rotation.y = -.234 + TAU * smoothstep(0., 1., dance)
			toy.pose(dance * 4., absf(beat))
		render_target_update_mode = UPDATE_ONCE


func _feature(dt: float) -> void:
	var spring := smoothstep(.47, 1.185, _age)
	var open := smoothstep(.367, .825, _age)
	var tremble := sin(_age * 36.) * .071 * (1. - open)
	_case.visible = spring < .97
	_case.position = Vector3(0, -.606 - spring * .468, .36)
	_case.rotation = Vector3(.182, .262 * sin(_age * 6.), tremble)
	_case.scale = Vector3.ONE * maxf(.001, 1.993 * (1. - spring))
	_lid.position = Vector3(.87 * open, 1.18 * open, 0)
	_lid.rotation.z = -open * 1.153
	_lid.visible = open < .94
	var clock := 0. if reduced else _age
	var power := 0. if reduced else sin(PI * _spin)
	_winding += dt * (1. + power * 5.)
	var yaw := -.23 + .254 * sin(clock * 1.14) - (1. - spring) * TAU
	var hop := .076 * sin(clock * 2.7) + sin(spring * PI)
	var lean := .058 * sin(clock * 1.83)
	if power > 0.:
		var beat := sin(TAU * 3. * _spin)
		match _trick:
			0:
				lean += TAU * smoothstep(0., 1., 1. - _spin)
				hop += .371 * power
			1:
				yaw += TAU * 2. * smoothstep(0., 1., 1. - _spin)
				hop += absf(beat) * power * .39
			2:
				lean += beat * .411 * power
				hop += absf(beat) * power * .44
	_star.position = Vector3(0, -.103 + hop - .628 * (1. - spring), .243)
	_star.scale = Vector3.ONE * maxf(.001, 1.337 * spring)
	_star.rotation = Vector3(-.071, yaw, lean)
	_star.pose(_winding, power)
	_lights.visible = spring > .2
	_lights.position.y = .22
	_lights.rotation.z = clock * .187 + _winding * .12
	_lights.scale = Vector3.ONE * (.93 + .065 * sin(clock * 3.53) + .094 * power)
