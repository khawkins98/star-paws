extends Node3D
## Draw the rails and place both carriages on the very same curve.
signal arrived
signal boarding(number: int, station: String)
signal sound(key: String)
const Batch := preload("res://flight/batch.gd")
const Route := preload("res://rail/route.gd")
const EngineCar := preload("res://rail/locomotive.gd")
const Valley := preload("res://rail/valley.gd")
const Y := Vector3.UP
const Z := Vector3.ZERO
const PIXELS := 114.
const VERTICAL := 96.
const MID := Vector2(585, 455)
const MAP := Vector3((800. - MID.x) / PIXELS, 0, (450. - MID.y) / VERTICAL)
const LIFT := .129
const SIDE := .167
const RADIUS := .447
const MAX_SPEED := 2.45
const ACCEL := 2.8

var plan: Route
var valley := Valley.new()
var engine := EngineCar.new()
var car := EngineCar.new()
var riders := preload("res://rail/passengers.gd").new()
var eye := Camera3D.new()
var ledge := MeshInstance3D.new()
var line := Curve3D.new()
var elapsed := 0.
var total := 0.
var speed := 0.
var t := 0.
var dist := 0.
var riding := false
var train_view := false
var quiet := false
var stopped := false
var last_chime := 0
var aim := 0.
var home := LIGHT
const LIGHT := Color("bdedff")


static func screen(p: Vector2i) -> Vector2:
	return MID + Vector2(p.x - 4., p.y - 2.5) * Vector2(PIXELS, VERTICAL)


static func grid(p: Vector2) -> Vector2i:
	return Vector2i(((p - MID) / Vector2(PIXELS, VERTICAL) + Vector2(4.5, 3.)).floor())


func setup(game: Route, still: bool) -> void:
	quiet = still
	plan = game
	add_child(valley)
	valley.make(plan)
	add_child(eye)
	eye.current = true
	eye.near = .055
	eye.far = 64.
	overhead()
	add_child(ledge)
	ledge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(engine)
	add_child(car)
	engine.build(false, plan.topic == 3)
	car.build(true, plan.topic == 3, 0x1b50c6)
	add_child(riders)
	riders.setup(plan, eye, car, still)
	lay()


func overhead() -> void:
	train_view = false
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.size = 900. / PIXELS
	var pitch := asin(VERTICAL / PIXELS)
	eye.position = MAP + Vector3(0, sin(pitch), cos(pitch)) * 14.
	eye.look_at(MAP)


func follow() -> void:
	if quiet or not riding:
		return
	train_view = true
	eye.projection = Camera3D.PROJECTION_PERSPECTIVE
	eye.fov = 52
	_follow(0, true)


func _follow(delta: float, snap := false) -> void:
	var ahead := _sample(dist + .4) - _sample(dist - .4)
	var target := atan2(-ahead.z, ahead.x)
	aim = target if snap else lerp_angle(aim, target, 1. - exp(-3.3 * delta))
	var away := Vector3(-2.51, 1.643, 1.452).rotated(Y, aim)
	var focal := engine.position + Vector3(0, .348, 0)
	eye.position = focal + away
	eye.look_at(focal + Vector3(.69, 0, 0).rotated(Y, aim))


func _sample(s: float) -> Vector3:
	return line.sample_baked(clampf(s, 0., total), true)


func _pose(node: EngineCar, where: float) -> void:
	node.position = _sample(where)
	var ahead := _sample(where + .118) - _sample(where - .118)
	if ahead.length_squared() < .00001:
		ahead = Vector3.RIGHT
	var heading := atan2(-ahead.z, ahead.x)
	node.rotation.y = heading
	var soon := _sample(where + .36) - node.position
	var lean := 0.
	if soon.length_squared() > .0001:
		lean = clampf(angle_difference(heading, atan2(-soon.z, soon.x)) * speed * .105, -.095, .095)
	node.animate(t, where, speed, lean, quiet)


func _process(delta: float) -> void:
	t += minf(.14, delta)
	if not quiet:
		valley.animate(t)
	if riding:
		_drive(minf(delta, .12))
	else:
		engine.animate(t, dist, 0., 0., quiet)
		if not quiet:
			riders.pose(t, 0., false)


func drive(close_up: bool) -> void:
	if total < .1 or riding:
		return
	elapsed = 0.
	dist = 0.
	last_chime = 0
	riding = true
	stopped = false
	speed = 0.
	_pose(engine, 0)
	car.visible = false
	if close_up:
		follow()
	sound.emit("whistle")


func _drive(dt: float) -> void:
	elapsed += dt
	var next := riders.marks[riders.seated] if riders.pending() else total
	var left := maxf(0, next - dist)
	var target := minf(MAX_SPEED, sqrt(left * 2. * ACCEL))
	speed = move_toward(speed, target, dt * ACCEL)
	dist = minf(next, dist + speed * dt)
	if next - dist < .005:
		dist = next
		speed = 0.
		if riders.pending():
			if is_zero_approx(riders.hop):
				var i := riders.seated
				boarding.emit(i + 1, Route.label(plan.stops[i]))
				sound.emit("secret")
			riders.advance(dt)
		elif not stopped:
			stopped = true
			elapsed = 0.
	_pose(engine, dist)
	if int(dist * 1.63) > last_chime:
		last_chime = int(dist * 1.63)
		sound.emit("rail")
	if dist > .96:
		car.visible = true
		_pose(car, dist - .946)
		var a := engine.position
		var b := car.position
		car.position += (b - a).normalized() * maxf(0., .9 - a.distance_to(b))
	if train_view:
		_follow(dt)
	riders.pose(t, dist, true)
	if stopped and elapsed > .58:
		riding = false
		overhead()
		arrived.emit()


func reset() -> void:
	dist = 0.
	riding = false
	stopped = false
	speed = 0.
	car.visible = false
	overhead()
	_pose(engine, 0.)
	riders.reset(line, plan.next, LIFT)


func lay() -> void:
	line.clear_points()
	line.bake_interval = .044
	line.up_vector_enabled = false
	for i in plan.path.size():
		var p := Valley.center(plan.path[i]) + Y * LIFT
		if i == 0 or i == plan.path.size() - 1:
			line.add_point(p)
			continue
		var start := Valley.center(plan.path[i - 1]) + Y * LIFT
		var end := Valley.center(plan.path[i + 1]) + Y * LIFT
		var before := p - start
		var after := end - p
		if before == after:
			line.add_point(p)
			continue
		# Cubic quarter arc. This keeps the wheelbase and ties on the bend.
		var l := before * RADIUS
		var r := after * RADIUS
		line.add_point(p - l, Z, l * .55228475)
		line.add_point(p + r, -r * .55228475, Z)
	total = line.get_baked_length()
	_tracks()
	reset()


func _tracks() -> void:
	var model := Batch.new(1)
	if total < .01:
		var p := Valley.center(plan.path[0])
		_tie(model, p)
		_tie(model, p + Vector3.RIGHT * .31)
		_tie(model, p + Vector3.LEFT * .31)
		for s in [-1, 1]:
			var mid := p + Vector3(0, .092, s * SIDE)
			model.box(0x5d5d8e, mid, Vector3(.992, .056, .055))
			model.box(0xe4f6ff, mid + Y * .031, Vector3(.992, .016, .051))
	else:
		var ties := maxi(2, roundi(total / .249))
		for i in ties + 1:
			var s := total * float(i) / ties
			var dir := _sample(s + .064) - _sample(s - .064)
			_tie(model, _sample(s) - Y * LIFT, atan2(-dir.z, dir.x))
		var count := ceili(total / .108)
		var previous := [Z, Z]
		for i in count + 1:
			var s := total * float(i) / count
			var p := _sample(s) - Y * .04
			var forward := (_sample(s + .044) - _sample(s - .044)).normalized()
			var normal := forward.cross(Y) * SIDE
			for side in 2:
				var p2 := p + normal * (side * 2 - 1)
				if i:
					model.bar(0x575485, previous[side], p2, .039, .14, 5)
					model.bar(0xf5ebff, previous[side] + Y * .025, p2 + Y * .025, .019, .41, 5)
				previous[side] = p2
	ledge.mesh = model.mesh(valley.base_mat)


func _tie(model: Batch, p: Vector3, heading := 0.) -> void:
	var rot := Vector3(0, heading, 0)
	model.box(0x653052, p + Y * .028, Vector3(.14, .056, .563), rot, .1)
	model.box(0xb56343, p + Y * .057, Vector3(.124, .016, .557), rot, .04)
	for side in [-1, 1]:
		var pin := Vector3(0, .071, .239 * side).rotated(Y, heading)
		model.box(0xffbf35, p + pin, Vector3(.058, .034, .048), rot, .28)
