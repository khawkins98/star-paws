extends MultiMeshInstance3D

## A fixed pool draws all the speed streaks, ribbons, flares and glitter in
## one pass. Each quad is either a billboard or a strip between two sockets.
const Batch = preload("res://flight/batch.gd")
const Ship = preload("res://flight/ship.gd")
const Gadget = preload("res://flight/gadget.gd")
const Route = preload("res://flight/route.gd")
const PARTICLES = preload("res://flight/sparks.gdshader")
const LIMIT := 512
const GLOW := 0.0
const GLINT := 0.3
const STRIP := 0.65
const DOT := 1.0


class Flare:
	var p: Vector3
	var v: Vector3
	var color: int
	var life: float


var _rng := RandomNumberGenerator.new()
var _route: Route
var _camera: Camera3D
var _flares: Array[Flare] = []
var _dust := PackedVector4Array()
var _count := 0


func configure(route: Route) -> void:
	_route = route
	_rng.seed = route.seed_value
	var material := ShaderMaterial.new()
	material.shader = PARTICLES
	var plane := QuadMesh.new()
	plane.size = Vector2.ONE
	plane.material = material
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	multimesh.mesh = plane
	multimesh.instance_count = LIMIT
	multimesh.visible_instance_count = 0
	multimesh.custom_aabb = AABB(Vector3(-80, -80, -950), Vector3(160, 160, 1030))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 38 if route.reduced else 98:
		_dust.append(
			Vector4(
				_rng.randf_range(-18, 18),
				_rng.randf_range(-9, 9),
				_rng.randf() * 48,
				_rng.randf_range(0.019, 0.067)
			)
		)


func _put(p: Vector3, axes: Basis, ink: int, opacity: float, kind: float, taper := 1.0) -> void:
	if _count >= LIMIT or opacity < 0.003:
		return
	multimesh.set_instance_transform(_count, Transform3D(axes, p))
	multimesh.set_instance_color(_count, Batch.tint(ink, opacity))
	multimesh.set_instance_custom_data(_count, Color(kind, taper, 0, 1))
	_count += 1


func _sprite(p: Vector3, r: float, ink: int, opacity: float, kind := GLOW) -> void:
	_put(p, _camera.basis.scaled_local(Vector3(2 * r, 2 * r, 1.0)), ink, opacity, kind)


func _line(a: Vector3, b: Vector3, width: float, tint: int, alpha: float, taper := 1.0) -> void:
	var v := b - a
	var side := v.cross(_camera.position - a).normalized() * width
	var basis := Basis(side * 2, v, _camera.basis.z)
	_put((a + b) * 0.5, basis, tint, alpha, STRIP, taper)


func burst(p: Vector3, kind: int) -> void:
	if _route.reduced:
		return
	var count := 18 if kind == Route.STAR else 36
	for i in count:
		if _flares.size() >= 116:
			return
		var flare := Flare.new()
		var a := i * 2.39996
		var speed := _rng.randf_range(3.21, 10.15)
		flare.p = p
		flare.v = Vector3(sin(a) * speed, cos(a) * speed, _rng.randf() * 6 - 15.7)
		flare.color = 0xfffcf4 if i % 2 else (0x4efffe if kind == Route.BOOST else 0xffcf21)
		flare.life = 1.0
		_flares.append(flare)


func _sparkles(dt: float, time: float, distance: float, thrust: float) -> void:
	for i in range(_flares.size() - 1, -1, -1):
		var flare := _flares[i]
		flare.life -= dt * 1.59
		if flare.life <= 0:
			_flares.remove_at(i)
			continue
		flare.p += flare.v * dt
		_sprite(flare.p, 0.73 * flare.life, flare.color, 0.62)
		_sprite(flare.p, 0.429 * flare.life, flare.color, 1, GLINT)
	var origin := _route.center(distance)
	for mote in _dust:
		var depth := fposmod(mote.z + distance, 48) - 42
		var p := origin + Vector3(mote.x, mote.y, depth)
		var opacity := clampf(1 + depth / 42, 0.12, 0.9)
		_sprite(p, mote.w, 0xedffff, opacity, DOT)
		if not _route.reduced and depth > -11 and absf(p.x - _camera.position.x) > 3.1:
			_line(p, p + Vector3.BACK * (1.47 + thrust * 2.82), 0.023, 0xdfffff, opacity, 0.22)
	for item in _route.targets:
		if not item.node.visible:
			continue
		var p := item.node.position
		var s := item.node.scale.x
		if item.kind == Route.STAR:
			_sprite(p - Vector3.BACK * 0.26, 2.77 * s, 0xffcb25, 0.88)
			_sprite(p + Vector3(0.51, 0.59, 0.162) * s, 0.325 * s, 0xffffff, minf(1, s), GLINT)
		else:
			var ink := 0x61ffef if item.kind == Route.BOOST else 0xffce14
			for i in 8:
				var a := TAU * i / 8 + (0.0 if _route.reduced else time)
				_sprite(p + Vector3(sin(a) * 3.11, cos(a) * 3.11, 0.44) * s, 1.57 * s, ink, 0.71 * s)


func _magnetic(ship: Ship, age: float, charge: float) -> void:
	var p := ship.position
	_sprite(p + Vector3.FORWARD * 0.7, 3.54, 0xffcd28, charge * 0.82)
	if _route.reduced:
		return
	for i in 28:
		var f := fposmod(age * 0.838 + i * 0.38197, 1)
		var a := i * 2.39996 + f * 1.743
		var r := 1.6 + (1 - f) * (1 - f) * (1.26 + (i % 3) * 0.61)
		var q := p + Vector3(cos(a) * r, sin(a) * r * 0.69, 0)
		var alpha := sin(f * PI) * charge
		_sprite(q, 0.357, 0xffad00, alpha * 0.76)
		_sprite(q, 0.123 + (i % 4) * 0.056, 0xffdd38 if i % 3 else 0xffffea, alpha, GLINT)


func _engines(ship: Ship, velocity: Vector2, thrust: float, charge: float, age: float, ending: float) -> void:
	var power := 0.0 if _route.reduced else thrust + minf(1.0, ending) * 1.71
	var active := charge > 0.04
	for side: int in [-1, 1]:
		var socket := Ship.SOCKET * Vector3(side, 1, 1)
		var start := ship.transform * socket
		var exhaust := Vector3(-velocity.x * 0.072, -0.83 - velocity.y * 0.052, 3.91 + power)
		var color := 0xffad0c if active else 0x00baff
		var core := 0xffffb1 if active else 0xcaffff
		if age < 1.17 and not _route.reduced:
			# Analytic history, so a barrel roll draws continuous curves even
			# when the display skips a few of the faster angles.
			var previous := start
			for i in range(1, 21):
				var t := i / 20.0
				var lag := TAU * (smoothstep(0, 0.81, age - 0.218 * t) - smoothstep(0, 0.81, age))
				var p := ship.transform * socket.rotated(Vector3.BACK, lag)
				p += exhaust * t
				var fade := 1.0 - t * t
				_sprite(p, 0.49 - 0.17 * t, color, fade)
				_sprite(p, 0.301 - 0.18 * t, core, fade)
				_line(previous, p, 0.127, core, fade)
				previous = p
		else:
			_line(start, start + exhaust, 0.395, color, 1, 0.42)
			_line(start, start + exhaust, 0.185, core, 1, 0.27)
		_sprite(start + Vector3.BACK * 0.18, 0.734 + power * 0.153, 0xffdf36 if active else 0x00eaff, 0.94)
		_sprite(start + Vector3.BACK * 0.141, 0.206, 0xffffff, 1, DOT)


func _streaks(gadget: Gadget, time: float, intensity: float) -> void:
	for m in gadget.models:
		var at := m.transform * Vector3(0, 0, .4)
		_sprite(at, .64, 0x4feaff, intensity)
		if _route.reduced:
			continue
		for i in 6:
			var tint: int = Gadget.PALETTE[i]
			var p := at + Vector3((i - 2.5) * .064, 0, 0)
			for j in 8:
				var phase := (j + 1) / 8.
				var next := (
					at
					+ Vector3(
						(i - 2.5) * (.064 + .104 * phase),
						-phase * .74 + .136 * phase * sin(time * 6. - phase * 4.),
						phase * 3.71
					)
				)
				_line(p, next, .084 + .065 * phase, tint, intensity, 1.)
				p = next


func _signal(gadget: Gadget, time: float, intensity: float) -> void:
	for m in gadget.models:
		_sprite(m.position + Vector3.FORWARD * .43, 1.07, 0x36f8ff, intensity)
		if _route.reduced:
			continue
		for i in 10:
			var p := (
				m.position
				+ Vector3(.58 * cos(.2 * PI * i + time * 3.), .53 * sin(.2 * PI * i + time * 3.), 0)
			)
			_sprite(p, .079, 0x91ffdb, intensity, GLINT)


func draw_frame(
	dt: float,
	ship: Ship,
	camera: Camera3D,
	time: float,
	distance: float,
	velocity: Vector2,
	thrust: float,
	charge: float,
	age: float,
	ending: float,
	hardware: Gadget
) -> void:
	_camera = camera
	_count = 0
	_sparkles(dt, time, distance, thrust)
	if charge > 0:
		match hardware.type:
			Gadget.TURBO:
				_streaks(hardware, time, charge)
			Gadget.BOTS:
				_signal(hardware, time, charge)
			_:
				_magnetic(ship, age, charge)
	var magnetic := hardware.type == Gadget.MAGNET
	_engines(ship, velocity, thrust, charge if magnetic else 0., age if magnetic else 3., ending)
	multimesh.visible_instance_count = _count
