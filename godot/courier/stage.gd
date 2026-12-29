extends Control

## Orthographic workbench. Its 3D models and the input targets project
## onto the same 1600 × 900 canvas, including while the beam is moving.
signal landed
signal arrived

const UI = preload("res://ui/kit.gd")
const Order = preload("res://courier/order.gd")
const Models = preload("res://courier/models.gd")
const Scenery = preload("res://courier/scenery.gd")
const Nori = preload("res://courier/nori.gd")
const PIVOT := Vector2(800, 494)
const ARM := 403.0
const REST := Vector2(351, 211)
const COSINE := cos(Scenery.TILT)

var reduced := false
var order: Order
var loadout: String
var centres: Array[Vector2] = []
var totals := Vector2i.ZERO
var held := -1
var hover := -1
var hover_side := -1
var help := Vector2i(-1, -1)
var angle := 0.0
var sent := false

var _poster := SubViewport.new()
var _sky: ShaderMaterial
var _view := SubViewport.new()
var _world := Node3D.new()
var _overlay: Control
var _pilot: Node3D
var _rocker: Node3D
var _needle: Node3D
var _pans: Array[Node3D] = []
var _crates: Array[Node3D] = []
var _dock: Node3D
var _docks: Dictionary[int,Node3D] = {}
var _stock: Dictionary[int,Node3D] = {}
var _whale := Nori.new()
var _planet: Node3D
var _picnic := preload("res://courier/picnic.gd").new()
var _turn := 0.0
var _clock := 0.0
var _aim := REST
var _boom := REST
var _speed := Vector2.ZERO
var _drop := -1
var _start := Vector2.ZERO
var _travel := 0.0
var _duration := 0.0
var _flash := 0.0
var _flash_at := Vector2.ZERO
var _launch := -1.0
var _awake := 0.0
var _wiggle := 0.
var _near := 0.


func build(config: Dictionary) -> void:
	reduced = config.get("reduced", false)
	# The skyline, clouds and distant post offices are one
	# cached illustration. Only the moving toys need a new 3D pass.
	_poster.size = Vector2i(1600, 900)
	_poster.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_poster)
	_sky = Scenery.gradient(_poster)
	var vista := SubViewport.new()
	_camera(vista, Vector2i(1280, 720), false)
	var scene := Node3D.new()
	vista.add_child(scene)
	Scenery.distant(scene)
	UI.texture(self, UI.SCREEN, _poster.get_texture(), false)
	UI.texture(self, UI.SCREEN, vista.get_texture(), false)
	var renderer := RenderingServer.get_video_adapter_name().to_lower()
	var software := (
		renderer.contains("llvmpipe") or renderer.contains("swiftshader") or renderer.contains("softpipe")
	)
	_camera(_view, Vector2i(1280, 720) if software else Vector2i(1440, 810), not software)
	_view.add_child(_world)
	UI.texture(self, UI.SCREEN, _view.get_texture(), false)
	_overlay = UI.view(self)
	_overlay.draw.connect(_draw_overlay)
	_world.add_child(_whale)
	_whale.quilt.stitch()
	_planet = Scenery.planet(_world)
	_world.add_child(_picnic)
	_rocker = Models.rocker(_world)
	_rocker.position = Scenery.point(PIVOT, 0)
	Models.pedestal(_world).position = _rocker.position
	_needle = Models.needle(_world)
	_needle.position = _rocker.position
	for side in [1, 2]:
		_pans.append(Models.pan(_world, side))
	_pilot = Models.pilot(_world, config)


func _camera(view: SubViewport, pixels: Vector2i, aa: bool) -> void:
	view.own_world_3d = true
	view.transparent_bg = true
	view.size = pixels
	if aa:
		view.msaa_3d = Viewport.MSAA_2X
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(view)
	var camera := Camera3D.new()
	camera.set_orthogonal(9.0, .1, 78)
	camera.position = Vector3(0, sin(Scenery.TILT), cos(Scenery.TILT)) * 24.0
	camera.rotation.x = -Scenery.TILT
	camera.current = true
	view.add_child(camera)


func setup(job: Order, board: String, delivered := false) -> void:
	_wiggle = 0.
	order = job
	loadout = board
	sent = delivered
	held = -1
	_drop = -1
	hover = -1
	hover_side = -1
	help = Vector2i(-1, -1)
	_flash = 0
	_launch = -1.0
	_awake = 1 if delivered and order.index == Order.JOURNEY - 1 else 0
	_boom = REST
	_speed = Vector2.ZERO
	_turn = 0
	_totals()
	angle = _equilibrium()
	var count := order.weights.size()
	_outfit(count)
	_picnic.prepare(0 if job.sandbox else job.index + 1)
	centres.clear()
	for i in count:
		centres.append(_target(i))
	var palette := clampi(floori(order.index / 6.0), 0, 3)
	if order.mystery:
		palette = floori(order.toy / 4.0) + 1
	elif order.sandbox:
		palette = order.index - Order.JOURNEY
	Scenery.tint(_sky, palette)
	_poster.render_target_update_mode = SubViewport.UPDATE_ONCE
	_sky.set_shader_parameter("starlight", _awake)
	_update(0)


# Retain the six painted crates, one lockbox and a dock per length.
# Changing the tray capacity no longer rebuilds the existing cargo.
func _outfit(count: int) -> void:
	var length := count - int(order.mystery)
	if _dock:
		_dock.hide()
	if not _docks.has(length):
		_docks[length] = Models.dock(_world, length)
		_docks[length].position = Scenery.point(Vector2(800, 838), 2.52)
	_dock = _docks[length]
	_dock.show()
	for item in _crates:
		item.hide()
	_crates.clear()
	for i in count:
		var id := -1 if order.mystery and i == 0 else i
		if not _stock.has(id):
			_stock[id] = Models.lockbox(_world) if id < 0 else Models.crate(_world, i)
		_crates.append(_stock[id])


func _totals() -> void:
	totals = Vector2i.ZERO if sent else order.totals(loadout, maxi(held, _drop))


func _equilibrium() -> float:
	var delta: float = (totals.x - totals.y) / (100.0 if order.grams else 1.0)
	return atan(delta * .66) * .105


func _swing(dt: float) -> void:
	# Two equal arms, a torsion spring and a viscous damper. Mechanical
	# stops limit travel under large loads. Only integer masses determine
	# success, never the transient angle as the needle swings past zero.
	var target := _equilibrium()
	if reduced:
		angle = target
		return
	var unit := 100.0 if order.grams else 1.0
	var inertia := 1.0 + minf(.86, .033 * (totals.x + totals.y) / unit)
	var torque := 177.0 * target * cos(angle)
	_turn += (torque - 177.0 * angle - 17.5 * _turn) / inertia * dt
	angle += _turn * dt
	if absf(angle) > .156:
		angle = clampf(angle, -.156, .156)
		_turn *= -.23
	if absf(angle - target) < .00014 and absf(_turn) < .001:
		angle = target
		_turn = 0


func pan(side: int) -> Vector2:
	var s := 1.0 if side == 2 else -1.0
	return PIVOT + Vector2(s * ARM * cos(angle), -(s * ARM * sin(angle) + 76.8) * COSINE)


func tray(i: int) -> Vector2:
	var start := 1 if order.mystery else 0
	return Vector2(800 + 212 * (i - (order.weights.size() - 1 + start) * .5), 780)


func _target(i: int) -> Vector2:
	var mark := loadout[i]
	if mark == ".":
		return tray(i)
	var rank := 0
	var count := 0
	for j in loadout.length():
		if loadout[j] == mark and j != held:
			count += 1
			if j < i:
				rank += 1
	return pan(Order.MARKS.find(mark)) + Vector2((rank - (count - 1) * .5) * 149, -49)


func pick(p: Vector2) -> int:
	for i in centres.size():
		if i != held and (centres[i] - p).abs().x <= 72 and absf(centres[i].y - p.y) <= 65:
			return i
	return -1


func destination(p: Vector2) -> int:
	if p.y >= 687:
		return 0
	if p.y < 112 or p.y > 612:
		return -1
	if p.x < 728:
		return 1
	return 2 if p.x > 872 else -1


func holding(i: int) -> void:
	if _drop >= 0:
		centres[_drop] = _target(_drop)
		_drop = -1
	held = i
	hover = -1
	hover_side = -1
	# A tap parks the magnet next to the pans. Both totals and the
	# comparison dial stay visible while the pilot thinks.
	_aim = Vector2(1482, 360) if centres[i].x >= 800 else Vector2(113, 360)
	_totals()
	_update(0)


func drag(p: Vector2) -> void:
	_aim = Vector2(clampf(p.x, 134, 1484), clampf(p.y - 53, 247, 797))
	hover_side = destination(p)


func lower(board: String, i: int) -> void:
	held = -1
	hover_side = -1
	hover = -1
	loadout = board
	help = Vector2i(-1, -1)
	_start = centres[i]
	_travel = 0.0
	_duration = clampf(.17 + _start.distance_to(_target(i)) * .00036, .24, .53) if not reduced else .075
	_drop = i
	_totals()
	_update(0)


func moving() -> bool:
	return _drop >= 0


func launch() -> void:
	_launch = 0
	_flash = 0
	_drop = -1
	hover = -1
	hover_side = -1
	help = Vector2i(-1, -1)
	_update(0)


func _physics_process(dt: float) -> void:
	if not order or not is_visible_in_tree():
		return
	if reduced and held < 0 and _drop < 0 and _launch < 0 and _flash <= 0:
		return
	_update(dt)


func _update(dt: float) -> void:
	if not reduced:
		_clock += dt
	_swing(dt)
	_rocker.rotation.z = angle
	_needle.rotation.z = angle * 3.47
	for side in 2:
		_pans[side].position = Scenery.point(pan(side + 1), 0)
	if _launch >= 0:
		_launch += dt / (.22 if reduced else 2.68 if order.index == Order.JOURNEY - 1 else 1.46)
		if _launch >= 1:
			_launch = -1
			sent = true
			_totals()
			if order.index == Order.JOURNEY - 1:
				_awake = 1
				_sky.set_shader_parameter("starlight", 1.0)
				_poster.render_target_update_mode = SubViewport.UPDATE_ONCE
			arrived.emit()
	_flash = maxf(0, _flash - dt * 2.52)
	for i in centres.size():
		_move(i, dt)
	_fly(dt)
	_delivery(dt)
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	_overlay.queue_redraw()


func _delivery(dt: float) -> void:
	var feast := order.index == Order.JOURNEY - 1
	var flight := -1. if reduced else _launch
	if not reduced and not sent:
		_awake = move_toward(_awake, float(feast and flight > .43), dt * 1.6)
	var smile := sin(PI * flight) if flight > 0. else 0.
	var gift := 0 if order.sandbox else order.index + int(sent or flight >= .62)
	var settle := sin(PI * smoothstep(.62, 1., flight))
	_whale.pose(_clock, _awake, smile, reduced, gift, settle)
	_near = 1. if sent else smoothstep(.34, .95, flight)
	# Make room for the winged lift as Nori wakes. Leave the beam,
	# the level dial and the mass labels in their original positions.
	var x := 770. - 38. * _near - 48. * _awake
	var y := 231. + 13. * _near + 17. * _awake + 4. * sin(_clock * 1.762)
	_whale.position = Scenery.point(Vector2(x, y), -4.4)
	_whale.scale = Vector3.ONE * (.827 + .111 * _near + .128 * _awake)
	_planet.visible = gift < 7
	_picnic.pose(gift, _clock, _near, flight, feast, _whale.to_global(Nori.MOUTH))


func redraw() -> void:
	_overlay.queue_redraw()


func peek() -> void:
	if not reduced:
		_wiggle = 1.


func _move(i: int, dt: float) -> void:
	var crate := _crates[i]
	var where := loadout[i]
	var p := centres[i]
	var q := _target(i)
	var z := 2.52 if where == "." else 0.0
	var scale_factor := 1.0
	crate.visible = not sent or where == "."
	crate.rotation.z = 0.0
	if order.mystery and i == 0 and _wiggle > 0.:
		_wiggle = maxf(0., _wiggle - 2.2 * dt)
		crate.rotation.z = .143 * sin(TAU * 2 * _wiggle) * _wiggle
	if i == held:
		z = 4.2
		var goal := _aim + Vector2(0, 3 * sin(_clock * 4.62))
		p = goal if reduced else p.lerp(goal, 1 - exp(-20.0 * dt))
		if not reduced:
			crate.rotation.z = clampf((p.x - goal.x) * .00047, -.078, .078)
	elif i == _drop:
		z = 3.85
		_travel += dt
		var t := clampf(_travel / _duration, 0, 1)
		if not reduced:
			var arc := minf(124, 29 + _start.distance_to(q) * .144)
			p = Vector2(
				lerpf(_start.x, q.x, smoothstep(0, 1, t)), lerpf(_start.y, q.y, t * t) - sin(t * PI) * arc
			)
		else:
			p = q
		if t >= 1:
			_drop = -1
			p = q
			z = 2.52 if where == "." else 0.0
			_totals()
			_flash_at = q
			_flash = 1.0
			if not reduced:
				_turn += .287 if where == "L" else -.287 if where == "R" else 0.0
			landed.emit()
	elif _launch >= 0 and where != ".":
		var t := smoothstep(.0, .502 if order.index == Order.JOURNEY - 1 else .968, _launch)
		if not reduced:
			var dest := (
				Vector2(827, 220)
				if order.index < 6 or order.index == Order.JOURNEY - 1
				else Vector2(1268, 220)
			)
			p = q.lerp(dest, t) + Vector2(0, -131 * sin(PI * t))
			scale_factor = maxf(.001, 1.0 - t)
			crate.rotation.z = .33 * sin(PI * t)
			z = 2.4
		crate.visible = t < .98
	elif reduced or absf(p.x - q.x) < .31:
		p = q
	else:
		p = p.lerp(q, 1 - exp(-15 * dt))
	centres[i] = p
	crate.position = Scenery.point(p, z)
	crate.scale = Vector3.ONE * scale_factor


func _fly(dt: float) -> void:
	var aim := REST + Vector2(9 * sin(_clock * .629), 6 * sin(_clock * 2.64))
	if held >= 0:
		aim = _aim - Vector2(0, 149)
	elif _drop >= 0:
		var target := _target(_drop)
		aim = Vector2(target.x, minf(target.y - 144, 412))
	aim.x = clampf(aim.x, 109, 1521)
	aim.y = clampf(aim.y, 157, 610)
	var facing := PI if aim.x < 245 else 0.0
	if reduced:
		_boom = aim
		_pilot.rotation.y = facing
	else:
		_pilot.rotation.y = lerpf(_pilot.rotation.y, facing, 1 - exp(-14 * dt))
		var accel := (aim - _boom) * 319.0 - 29.0 * _speed
		_speed = (_speed + accel * dt).limit_length(2640)
		_boom += _speed * dt
		_pilot.rotation.z = clampf(-_speed.x * .000059, -.132, .132)
	_pilot.position = Scenery.point(_boom, 4.35)


func _caption(p: Vector2, value: String, px: int, colour: Color, w: float) -> void:
	_overlay.draw_string(
		UI.TITLE, p + Vector2(-w * .5, px * .334), value, HORIZONTAL_ALIGNMENT_CENTER, w, px, colour
	)


func _draw_overlay() -> void:
	if not order:
		return
	for x in [] if sent and _awake > .9 else [98, 1502]:
		var origin := Vector2(x - 60, 762)
		_overlay.draw_style_box(
			UI.shape(UI.NAVY, UI.GOLD if held >= 0 else UI.LINE, 17), Rect2(origin, Vector2(120, 58))
		)
		_caption(origin + Vector2(60, 29), "Dock", 30, UI.GOLD if held >= 0 else UI.PALE, 112)
	if _awake < .5:
		for i in 3:
			var p := Vector2(557 - _near * 71 - i * 22, 211 - i * 29 + sin(_clock * 1.5 - i) * 4)
			var px := 20 + i * 6
			_overlay.draw_string_outline(
				UI.TITLE, p, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, px, 5, Color("584c9c")
			)
			_overlay.draw_string(UI.TITLE, p, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color.WHITE)
	if _launch >= 0 or sent:
		_twinkle()
	for side in [1, 2]:
		var centre := pan(side)
		var total := totals.x if side == 1 else totals.y
		var text := "?" if order.mystery and side == 1 else order.units(total)
		_caption(centre + Vector2(0, 47), text, 37 if text.length() < 7 else 34, Color.WHITE, 217)
		if held >= 0 and (hover_side == side or help.y == side) and (side != 1 or not order.mystery):
			_indicator(centre + Vector2(-246, -92), Vector2(492, 154))
	var equal := totals.x == totals.y
	var sign_mark := "=" if equal else ">" if totals.x > totals.y else "<"
	_caption(PIVOT + Vector2(0, 16), sign_mark, 71, UI.MINT if equal else UI.GOLD, 99)
	if held >= 0:
		var p := _boom + Vector2(0, 62 + 5 * cos(_pilot.rotation.y))
		var q := centres[held] - Vector2(0, 57)
		if p.distance_to(q) >= 207:
			for i in 14:
				var pos := p.lerp(q, i / 14.0)
				_overlay.draw_circle(pos, 3, Color("79f6ffa8"))
		else:
			for s in [-1, 1]:
				_overlay.draw_line(p + Vector2(s * 22, 0), q + Vector2(s * 17, 0), Color("46ebffaa"), 8, true)
				_overlay.draw_line(p + Vector2(s * 22, 0), q + Vector2(s * 17, 0), Color("f4f9ff"), 3, true)
		if hover_side == 0 or help.y == 0:
			_indicator(tray(held) - Vector2(78, 66), Vector2(156, 132))
	for i in centres.size():
		if not _crates[i].visible:
			continue
		var pos := centres[i]
		var mass := order.label(i)
		if _launch >= 0 and loadout[i] != ".":
			if _crates[i].scale.x > .11:
				_overlay.draw_set_transform(pos, -_crates[i].rotation.z, Vector2.ONE * _crates[i].scale.x)
				_caption(Vector2(0, 13), mass, 32 if mass.length() < 6 else 28, UI.INK, 120)
				_overlay.draw_set_transform(Vector2.ZERO)
		else:
			_caption(
				pos + Vector2(0, 13),
				mass,
				44 if mass == "?" else 32 if mass.length() < 6 else 28,
				UI.INK,
				120
			)
		if i == held or i == hover or i == help.x:
			_indicator(pos - Vector2(72, 66), Vector2(144, 132))
			if i == help.x and held < 0:
				_arrow(pos - Vector2(0, 88))
	if _flash > 0 and not reduced:
		for i in 13:
			var a := i * TAU / 13
			var p := _flash_at + Vector2.from_angle(a) * (143 - _flash * 66)
			_star(p, 9 * _flash, Color(UI.GOLD if i % 2 else UI.MINT, _flash))


func _indicator(corner: Vector2, extent: Vector2) -> void:
	var ink := Color("fff58f")
	for side: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2.ONE]:
		var p := corner + side * extent
		var a := p + Vector2(28 * (1 - 2 * side.x), 0)
		var b := p + Vector2(0, 28 * (1 - 2 * side.y))
		_overlay.draw_polyline([a, p, b], Color("212761"), 9, true)
		_overlay.draw_polyline([a, p, b], ink, 5, true)


func _arrow(centre: Vector2) -> void:
	var p := centre + Vector2(0, sin(_clock * 5) * 4)
	var path := PackedVector2Array([p + Vector2(-15, -9), p + Vector2(0, 5), p + Vector2(15, -9)])
	_overlay.draw_polyline(path, UI.INK, 13, true)
	_overlay.draw_polyline(path, UI.GOLD, 8, true)


func _star(p: Vector2, r: float, ink: Color) -> void:
	var shape := PackedVector2Array()
	for i in 8:
		shape.append(p + Vector2.from_angle(i * PI * .25) * r * (.33 if i % 2 else 1.0))
	_overlay.draw_colored_polygon(shape, ink)


func _twinkle() -> void:
	if reduced and not sent:
		return
	var t := 1.0 if sent else _launch
	if t < .24:
		return
	var phase := minf(1, (t - .24) * 1.6)
	for i in 84 if _awake > .25 else 24:
		var a := i * 2.39
		var p := Vector2(766, 213) + Vector2(cos(a), sin(a) * .35) * phase * (300 + ((i * 37) % 418))
		if _awake < .25 and order.index >= 6 and order.index < Order.JOURNEY - 1:
			p = Vector2(1269, 222) + Vector2(cos(a), sin(a) * .476) * phase * (218 + (i * 37) % 201)
		if p.distance_to(Vector2(766, 213)) < 185 and t < .69:
			continue
		if _awake < .5 and p.distance_to(Vector2(466, 183)) < 73:
			continue
		var r := 8 + 4 * sin(i * 7 + _clock * 3.6)
		_star(p, r, UI.GOLD if i % 2 else Color.WHITE)
