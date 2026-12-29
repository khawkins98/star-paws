extends Node3D

## A self-contained, no-fail flight. The host owns the HUD, pause, magnet
## cooldown and sounds. It may discard this node at any point in a journey.
signal spark(value: int)
signal boost
signal progress(value: float)
signal finished
signal event(kind: String)

const Route = preload("res://flight/route.gd")
const Ship = preload("res://flight/ship.gd")
const Scenery = preload("res://flight/scenery.gd")
const Rewards = preload("res://flight/rewards.gd")
const Effects = preload("res://flight/effects.gd")
const Gadget := preload("res://flight/gadget.gd")
var hardware := Gadget.new()
const Batch = preload("res://flight/batch.gd")
const MAGNET_TIME := 4.0
const SPIN_TIME := 0.81
const DIRECTIONS: Dictionary[StringName, Vector2] = {
	&"flight_left": Vector2.LEFT,
	&"flight_right": Vector2.RIGHT,
	&"flight_up": Vector2.UP,
	&"flight_down": Vector2.DOWN,
}
const DEFAULTS := {
	&"flight_left": [KEY_LEFT, KEY_A, JOY_BUTTON_DPAD_LEFT],
	&"flight_right": [KEY_RIGHT, KEY_D, JOY_BUTTON_DPAD_RIGHT],
	&"flight_up": [KEY_UP, KEY_W, JOY_BUTTON_DPAD_UP],
	&"flight_down": [KEY_DOWN, KEY_S, JOY_BUTTON_DPAD_DOWN],
}
var route: Route
var ship := Ship.new()
var camera := Camera3D.new()
var scenery := Scenery.new()
var rewards := Rewards.new()
var effects := Effects.new()
var elapsed := 0.0
var distance := 0.0
var velocity := Vector2.ZERO
var lane := Vector2.ZERO
var _target := Vector2.ZERO
var _held: Dictionary[int, Vector2] = {}
var _actions: Array[StringName] = []
var _stick := Vector2.ZERO
var _touch := -1
var _finger := Vector2.ZERO
var _drag_start := Vector2.ZERO
var _last_input := -10.0
var _last_spark := -10.0
var _activated := -10.0
var _charge := 0.0
var _thrust := 0.0
var _zoom := 0.0
var _ending := 0.0
var _next_fork := 0
var _chosen := -1
var _friends: Array[MeshInstance3D] = []
var _met := PackedFloat32Array()
var _done := false
var _starting_resolution := 1.0
var _measure_seconds := 0.0
var _frames := 0
var _adapt := true


func configure(config: Dictionary) -> void:
	route = Route.new(config)
	hardware.choose(clampi(int(config.get("gadget", 0)), 0, 2), route.reduced)
	ship.in_flight = true
	ship.configure(config)


func _ready() -> void:
	if not route:
		configure({})
	_install_controls()
	_starting_resolution = get_viewport().scaling_3d_scale
	_adapt = DisplayServer.get_name() != "headless"
	scenery.configure(route)
	add_child(scenery)
	add_child(ship)
	add_child(hardware)
	camera.far = 176
	camera.near = 0.17
	add_child(camera)
	camera.current = true
	rewards.configure(self, route)
	effects.configure(route)
	add_child(effects)
	_pose()
	scenery.update(0)
	_pickups(0)
	_draw_effects(0)


func _exit_tree() -> void:
	for action in _actions:
		InputMap.erase_action(action)
	_actions.clear()
	if is_instance_valid(get_viewport()):
		get_viewport().scaling_3d_scale = _starting_resolution


func _install_controls() -> void:
	# Leave project-defined mappings alone. Defaults exist only for this flight.
	for action in DIRECTIONS:
		if InputMap.has_action(action):
			continue
		_actions.append(action)
		InputMap.add_action(action, 0.18)
		var defaults: Array = DEFAULTS[action]
		var arrow := InputEventKey.new()
		arrow.keycode = defaults[0]
		InputMap.action_add_event(action, arrow)
		var letter := InputEventKey.new()
		letter.physical_keycode = defaults[1]
		InputMap.action_add_event(action, letter)
		var pad := InputEventJoypadButton.new()
		pad.device = -1
		pad.button_index = defaults[2]
		InputMap.action_add_event(action, pad)
		var stick := InputEventJoypadMotion.new()
		stick.device = -1
		stick.axis = JOY_AXIS_LEFT_X if DIRECTIONS[action].x else JOY_AXIS_LEFT_Y
		stick.axis_value = DIRECTIONS[action].x + DIRECTIONS[action].y
		InputMap.action_add_event(action, stick)
	Input.joy_connection_changed.connect(_controller_changed)


func _controller_changed(_device: int, connected: bool) -> void:
	if not connected:
		_reset_input()


func _reset_input() -> void:
	_held.clear()
	_stick = Vector2.ZERO
	_touch = -1
	_target = lane
	velocity = Vector2.ZERO


func _notification(what: int) -> void:
	if (
		what
		in [
			NOTIFICATION_PAUSED,
			NOTIFICATION_UNPAUSED,
			NOTIFICATION_APPLICATION_FOCUS_OUT,
			NOTIFICATION_WM_WINDOW_FOCUS_OUT
		]
	):
		_reset_input()


func magnet() -> void:
	if _done or _ending > 0 or not is_inside_tree() or get_tree().paused:
		return
	if elapsed - _activated < MAGNET_TIME:
		return
	_activated = elapsed
	event.emit(Gadget.FX[hardware.type])


func _input(e: InputEvent) -> void:
	if _done or _ending > 0 or get_tree().paused:
		return
	if e is InputEventKey or e is InputEventJoypadButton or e is InputEventJoypadMotion:
		if e is InputEventKey and not e.physical_keycode:
			e.physical_keycode = e.keycode
		if e is InputEventKey and e.pressed and (e.alt_pressed or e.ctrl_pressed or e.meta_pressed):
			return
		for action in DIRECTIONS:
			if not e.is_action(action):
				continue
			var direction := DIRECTIONS[action]
			if e is InputEventJoypadMotion:
				# Update the complete axis, including its return to neutral.
				if direction.x:
					_stick.x = e.axis_value
				else:
					_stick.y = e.axis_value
			elif e is InputEventKey:
				if not e.echo:
					_direction(e.physical_keycode if e.physical_keycode else e.keycode, direction, e.pressed)
			else:
				_direction(-1 - e.button_index, direction, e.pressed)
			# Flight owns steering. Do not let the same direction move HUD focus.
			get_viewport().set_input_as_handled()
			return
	elif e is InputEventScreenTouch and not e.pressed and e.index == _touch:
		_touch = -1
		if (
			not e.canceled
			and (e.position - _finger).length() < get_viewport().get_visible_rect().size.y * 0.026
		):
			_point(e.position, true)
	elif e is InputEventScreenDrag and e.index == _touch:
		var delta: Vector2 = (e.position - _finger) / get_viewport().get_visible_rect().size
		_target = _drag_start + delta * Route.LIMITS * Vector2(4.0, -4.58)
		_target = _target.clamp(-Route.LIMITS, Route.LIMITS)
		_last_input = elapsed


func _unhandled_input(e: InputEvent) -> void:
	if _done or _ending > 0 or get_tree().paused or e.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if e is InputEventScreenTouch and e.pressed and _touch < 0:
		_touch = e.index
		_finger = e.position
		_drag_start = _target
	elif e is InputEventMouseMotion and _touch < 0:
		_point(e.position, false)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and _touch < 0:
		_point(e.position, true)


func _point(pos: Vector2, tap: bool) -> void:
	_last_input = elapsed
	var size := get_viewport().get_visible_rect().size
	if tap:
		# A tap can aim directly at a visible reward, even with no drag.
		var best := INF
		var chosen: Route.Target = null
		for item in route.targets:
			if (
				item.collected
				or not item.node.visible
				or item.distance < distance
				or item.distance > distance + 61
			):
				continue
			var screen := camera.unproject_position(item.node.global_position)
			var radius := size.y * (0.068 if item.kind == Route.STAR else 0.121)
			var gap := screen.distance_to(pos)
			if gap < radius and gap < best:
				chosen = item
				best = gap
		if chosen:
			_target = chosen.lane
			return
	var f := pos / size
	var relative := Vector2((f.x - 0.5) * 3.58, (0.57 - f.y) * 4.19)
	_target = relative.clamp(-Vector2.ONE, Vector2.ONE) * Route.LIMITS


func _direction(key: int, vector: Vector2, pressed: bool) -> void:
	if pressed and not _held.has(key):
		_held[key] = vector
		# Register brief taps even when the display is running slowly.
		_nudge(vector, 0.056)
	elif not pressed:
		_held.erase(key)


func _nudge(vector: Vector2, dt: float) -> void:
	_target += vector * Vector2(11.9, -8.39) * dt
	_target = _target.clamp(-Route.LIMITS, Route.LIMITS)
	_last_input = elapsed


func _assist_target() -> Vector2:
	for item in route.targets:
		if item.collected or item.distance < distance + 4.0:
			continue
		if item.fork >= 0:
			# Idle flight alternates the two possible routes at forks.
			if item.fork % 2 == 1 and item.kind == Route.BUDDY:
				continue
			return item.lane
		return item.lane * 0.79
	return Vector2.ZERO


func _steer(dt: float) -> void:
	var direction := Vector2.ZERO
	for key in _held:
		direction += _held[key]
	var strength := clampf((_stick.length() - 0.18) / 0.82, 0, 1)
	direction += _stick.normalized() * strength
	if direction.length_squared() > 0.0001:
		_nudge(direction.clamp(-Vector2.ONE, Vector2.ONE), dt)
	elif route.assist and elapsed - _last_input > 1.92 and _touch < 0:
		_target = _target.lerp(_assist_target(), 1.0 - exp(-dt * 2.39))
	if distance > Route.LENGTH - 10:
		_target = Vector2.ZERO
	# Bounded spring substeps keep fast flicks, banking and low frame rates stable.
	var remaining := dt
	while remaining > 0.0:
		var h := minf(1.0 / 120.0, remaining)
		velocity += ((_target - lane) * 132.0 - 20.1 * velocity) * h
		lane += velocity * h
		remaining -= h


func _roll() -> float:
	if route.reduced or hardware.type != Gadget.MAGNET or elapsed - _activated >= SPIN_TIME:
		return 0.0
	return TAU * smoothstep(0, SPIN_TIME, elapsed - _activated)


func _pose() -> void:
	var origin := route.center(distance)
	var tangent := (route.center(distance + 16) - origin) / 16
	var yaw := -atan(tangent.x)
	var roll := 0.0 if route.reduced else clampf(-velocity.x * 0.041, -0.554, 0.554)
	var pitch := 0.0 if route.reduced else clampf(velocity.y * 0.019, -0.21, 0.29)
	var barrel := _roll()
	var rise := 0.0 if route.reduced else sin(elapsed * 3.5) * 0.064 + sin(barrel / 2) * 0.76
	var launch := 0.0 if route.reduced else pow(smoothstep(0.65, 1.94, _ending), 2.0)
	ship.position = origin + Vector3(lane.x, lane.y + rise + launch * 5.7, -launch * 22)
	ship.rotation = Vector3(0.079 + pitch + tangent.y + launch * 0.21, yaw + roll * 0.39, roll + barrel)
	var follow := Vector3(sin(yaw) * 8.64, 2.95 - tangent.y * 5.1, cos(yaw) * 8.64)
	camera.position = origin + follow + Vector3(lane.x * 0.26, lane.y * (0.58 if lane.y < 0 else 0.44), 0)
	camera.rotation = Vector3(-0.112 + tangent.y * 0.85, yaw, roll * 0.068)
	camera.fov = 60.0 if route.reduced else 60.0 + _zoom * 5.14 + launch * 8.0
	hardware.advance(ship, elapsed, _charge)


func _collect(item: Route.Target) -> void:
	item.collected = true
	item.node.hide()
	if item.fork >= 0:
		_chosen = item.fork
		route.choose(item)
	if item.kind == Route.BOOST:
		_thrust = 1.28
		boost.emit()
	elif item.kind == Route.BUDDY:
		var companion := Batch.put(self, rewards.companions[item.fork], ship.position, 0.59)
		_friends.append(companion)
		_met.append(elapsed)
		spark.emit(3)
		event.emit("buddy")
	else:
		_last_spark = elapsed
		spark.emit(2 if hardware.type == Gadget.BOTS and elapsed - _activated < MAGNET_TIME else 1)
	effects.burst(ship.position, item.kind)


func _pickups(previous: float) -> void:
	if _next_fork < route.junctions.size() and route.junctions[_next_fork] - distance <= 54:
		_next_fork += 1
		event.emit("fork")
	for item in route.targets:
		var dz := item.distance - distance
		var node := item.node
		if item.collected or dz > 94.0 or (dz < -1.0 and previous > item.distance):
			if node.visible:
				node.hide()
			continue
		if not item.lane.is_equal_approx(item.destination):
			item.lane = item.lane.lerp(item.destination, 1.0 - exp(-(distance - previous) * 0.41))
		var gap := lane.distance_to(item.lane)
		var is_star := item.kind == Route.STAR
		var reach := 2.71 if is_star else 3.42
		if route.assist:
			reach += 0.38
		var active := elapsed - _activated < MAGNET_TIME
		if is_star and hardware.type == Gadget.BOTS and active:
			reach += 2.76
		var auto_pull := (
			is_star and ((active and hardware.type == Gadget.MAGNET) or elapsed - _last_spark > 3.65)
		)
		var can_reach := (auto_pull or gap < reach) and (item.fork < 0 or item.fork != _chosen)
		if dz < 0.62 and can_reach:
			_collect(item)
			continue
		node.visible = true
		var p := route.center(item.distance) + Vector3(item.lane.x, item.lane.y, 0)
		if is_star:
			var near := pow(clampf(1.0 - dz / 7.2, 0, 1), 2.0) if gap < reach else 0.0
			var pull := pow(clampf(1.0 - dz / 29, 0, 1), 1.46)
			var charge := maxf(_charge if hardware.type == Gadget.MAGNET else .0, 0.87 if auto_pull else 0.0)
			var weight := lerpf(near, pull, charge)
			if hardware.type == Gadget.BOTS and active and gap < reach and absf(item.lane.x - lane.x) > 1.49:
				var drone := hardware.models[int(item.lane.x > lane.x)]
				p = p.lerp(drone.position, pow(clampf(1. - dz / 14., 0., 1.), 1.8))
				weight = 0.
			p.x = lerpf(p.x, ship.position.x, weight)
			p.y = lerpf(p.y, ship.position.y, weight)
		node.position = p
		var fade := smoothstep(94.0, 63.0, dz) * smoothstep(-1.0, 0.0, dz)
		if is_star:
			var size := fade * (0.794 + maxf(0, dz) * 0.013)
			node.scale = Vector3.ONE * maxf(0.001, size)
			if not route.reduced:
				node.rotation = Vector3(
					0, sin(elapsed * 3 + item.distance) * 0.53, cos(elapsed * 2.8 + item.distance) * 0.14
				)
		else:
			node.scale = Vector3.ONE * maxf(0.001, fade)
			if not route.reduced:
				node.rotation.z = 0.059 * sin(elapsed * 2.93)


func _formation() -> void:
	for i in _friends.size():
		var friend := _friends[i]
		var age := elapsed - _met[i]
		var joining := distance > Route.LENGTH - 29
		if not joining and age > 3.1:
			friend.hide()
			continue
		friend.show()
		var side := -1 if i % 2 == 0 else 1
		var rank := floori(i / 2.0)
		var boost_out := smoothstep(2.51, 3.1, age) if not joining else 0.0
		var fade := smoothstep(0, 0.26, age) * (1.0 - boost_out)
		if joining:
			fade = maxf(fade if age < 3.1 else 0.0, smoothstep(Route.LENGTH - 29, Route.LENGTH - 7, distance))
		var offset := Vector3(side * (2.99 + 1.79 * rank), 0.18 + 0.63 * rank, -0.79 - 0.88 * rank)
		if not route.reduced:
			offset.y += sin(elapsed * 3.74 + 1.32 * i) * 0.17 + boost_out * 2.81
			offset.z -= boost_out * 4.6
			friend.rotation.z = sin(elapsed * 2.81 + i) * 0.14
		friend.position = ship.position + Basis(Vector3.UP, camera.rotation.y) * offset
		friend.rotation.y = camera.rotation.y - side * 0.27
		friend.scale = Vector3.ONE * maxf(0.001, 0.579 * fade)


func _draw_effects(dt: float) -> void:
	effects.draw_frame(
		dt,
		ship,
		camera,
		elapsed,
		distance,
		velocity,
		_thrust,
		_charge,
		elapsed - _activated,
		_ending,
		hardware
	)


func _adapt_resolution(dt: float) -> void:
	if not _adapt or elapsed < 0.8:
		return
	_frames += 1
	_measure_seconds += dt
	if _measure_seconds < 1.45:
		return
	var fps := _frames / _measure_seconds
	var viewport := get_viewport()
	var scale_3d := viewport.scaling_3d_scale
	if fps < 25:
		scenery.low_detail = true
	elif fps > 52:
		scenery.low_detail = false
	if fps < 22 and scale_3d > 0.72:
		viewport.scaling_3d_scale = maxf(0.72, scale_3d - 0.16)
	elif fps > 55 and scale_3d < _starting_resolution:
		viewport.scaling_3d_scale = minf(_starting_resolution, scale_3d + 0.14)
	_frames = 0
	_measure_seconds = 0.0


func _process(delta: float) -> void:
	if _done:
		return
	var dt := minf(delta, 0.2)
	_adapt_resolution(dt)
	var previous := distance
	elapsed += dt
	_charge = move_toward(_charge, 1.0 if elapsed - _activated < MAGNET_TIME else 0.0, dt * 4.73)
	_thrust = maxf(0, _thrust - dt)
	if hardware.type == Gadget.TURBO:
		_thrust = maxf(_thrust, 1.22 * _charge)
	_zoom = lerpf(_zoom, _thrust, 1 - exp(-dt * 12.0))
	var speed := Route.SPEED * (1.0 + _thrust * (0.19 if route.reduced else 0.52))
	distance += speed * dt
	if distance >= Route.LENGTH:
		if previous < Route.LENGTH:
			event.emit("arrival")
			for side: int in [-1, 1]:
				var p := route.center(distance + 7) + Vector3(side * 6.92, 4.81, 0)
				effects.burst(p, Route.BUDDY if side > 0 else Route.BOOST)
		_ending += dt
	_steer(dt)
	_pose()
	scenery.update(distance)
	_pickups(previous)
	_formation()
	_draw_effects(dt)
	progress.emit(minf(1.0, distance / Route.LENGTH))
	if _ending > (0.74 if route.reduced else 1.88):
		_done = true
		finished.emit()
