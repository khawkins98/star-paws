extends Node3D
## A short, forgiving floating-island platformer. The host owns the question UI.
signal requested
signal spark(id: String, value: int)
signal event(kind: String)
signal finished
signal hint(text: String)
signal nearby(enabled: bool)
signal friend_found(id: String)
signal letter

const Kit = preload("res://world/kit.gd")
const Biome = preload("res://world/biome.gd")
const Ground = preload("res://world/ground.gd")
const Pip = preload("res://world/pip.gd")
const Courier := preload("res://sky/mallow.gd")
const Landmarks = preload("res://world/attractions.gd")
const Discovery = preload("res://world/discovery.gd")
const Relay = preload("res://world/relay.gd")
const Finale = preload("res://world/finale.gd")
const Friend = preload("res://world/companion.gd")
const Walk = preload("res://world/controls.gd")
const Beacons = preload("res://world/beacons.gd")
const UI = preload("res://ui/kit.gd")
const Y = Vector3.UP
const Z = Vector3.ZERO
const SPEED = 6.94
const USE = 2.92
const STOP = 2.14
const UP = 7.65
const SPRING_SPEED = 12.52
const GRAVITY = 19.8
const JUMP_BUFFER = .143
const WALK_RADIUS = 9.77
const PLAYER_RADIUS = .32
const PATH_WIDTH = Ground.WIDTH - PLAYER_RADIUS
const WARM = Color("ffe8a3")

var quality := preload("res://game/render_scale.gd").new()
var k: Kit
var b := Biome.new()
var geo := Ground.new()
var landmarks := Landmarks.new()
var relay := Relay.new()
var finale := Finale.new()
var items := Beacons.new()
var pilot: Pip
var travelling: Friend
var courier: Courier
var post_opened := false
var hidden_friend: Friend
var invitation: Node3D
var friend_spot := Vector3.ZERO
var friend_jump := 0.
var at_pad := false
var clearing := -1
var config := {}
var stage := 0
var active := false
var is_near := false
var autopilot := false
var pending := false
var flyby := false
var target := Vector3.ZERO
var pointing := false
var aim_from := Vector2.ZERO
var last_target := 0.
var assist := true
var free_walk := false
var first_trip := false
var invited_at := -1
var reduced := false
var won := false
var approach := 0.
var landing := 0.
var burst := 0
var clock := 0.
var marker_delay := 0.
var jump_buffer := 0.
var boosted := 0.
var surface_y := .11
var vertical := 0.
var body_y := .11
var speed := Vector3.ZERO
var glide_down := false
var flight_hold := false
var jump_held := false
var air_route := false
var in_wind := false
var idle := 0.
var last_tip := ""
var toss_tip := ""
var last_bridge := -1
var extension := 0.
var cam: Camera3D
var shade: Node3D
var anim_time := 0.
var collected_ids: Array = []
var _built := 0


func configure(cfg: Dictionary) -> void:
	config = cfg
	stage = clampi(int(cfg.get("stage", 0)), 0, 2)
	assist = cfg.get("assist", true)
	free_walk = cfg.get("free", false)
	reduced = cfg.get("reduced", false)
	collected_ids = Array(cfg.get("collected", [])).duplicate()


# Build off the scene tree. Camera, input and gameplay only start on landing.
func prepare_step() -> bool:
	match _built:
		0:
			var fps := Engine.get_frames_per_second() if OS.has_feature("web") else 0.
			k = preload("res://world/assembly.gd").new(quality.light_island(fps))
			b.setup(k, self, config)
			geo.layout(k, b, self)
		1, 2, 3:
			var i := _built - 1
			geo.floor_isle(i)
			if i > 0:
				geo.bridge(i - 1)
		4:
			geo.distant_world()
			for i in 2:
				geo.expand(i, 1. if i < stage else 0.)
		5:
			items.build(k, b, geo, self, collected_ids)
		6:
			landmarks.setup(k, b, geo, self, stage)
		7:
			pilot = Pip.new()
			add_child(pilot)
			pilot.assemble(k, reduced, config.get("outfit", {}))
		8:
			courier = Courier.new()
			add_child(courier)
			courier.build()
		_:
			return false
	_built += 1
	return true


func _ready() -> void:
	Walk.install()
	quality.begin(get_viewport())
	cam = Camera3D.new()
	cam.fov = 58.
	cam.near = .12
	cam.far = 114.
	add_child(cam)
	cam.make_current()
	# A skip, a saved walk or free exploration can arrive at any build step.
	while prepare_step():
		pass
	first_trip = not free_walk and b.id == 0 and b.leg == 0
	items.change(stage)
	pilot.position = Vector3(0, .11, 5.1) if stage == 0 else geo.goals[stage - 1] + Vector3(0, 0, -1.55)
	if config.get("at_console", false):
		pilot.position = geo.goals[stage] + Vector3.BACK * STOP
		is_near = true
	surface_y = ground_y(pilot.position)
	body_y = surface_y
	pilot.position.y = body_y
	pilot.rotation.y = PI
	pilot.bit.top_level = true
	pilot.bit.global_position = pilot.position + Vector3(1.11, 1.65, -.42)
	relay.setup(landmarks, items, pilot.bit)
	finale.setup(landmarks)
	shade = k.node(self)
	k.shadow(Z, .796, .489, .59)
	k.shadow(Vector3(0, 0, .048), .339, .229, .46)
	k.flush(shade)
	_welcome()
	follow(0., true)
	present(0.)
	active = true
	intro.call_deferred()


func intro() -> void:
	if is_inside_tree() and not pending and not won:
		nearby.emit(is_near)
		route_hint()


func route_hint() -> void:
	var action := "Press X" if UI.controller else "Tap “Use station”"
	if first_trip:
		var goal: String = ["light the bridge", "charge the engine", "launch our rocket"][stage]
		var start := action if is_near else "Solve the gold paw puzzle"
		tell("%s to %s." % [start, goal])
	elif is_near:
		tell(action + (" to finish the trip." if stage == 2 else " to raise a bridge."))
	elif stage > 0 and not autopilot and pilot.position.z > geo.centres[stage - 1].z - 9.:
		tell("Hold A to glide through the blue rings!" if UI.controller else "Tap a blue ring to glide!")
	elif free_walk:
		tell("Follow the sparks to the gold paw.")
	elif stage == 2:
		tell("Solve the last gold paw puzzle to finish the trip.")
	else:
		tell("Solve the gold paw puzzle to raise a bridge.")


func idle_hint() -> void:
	# Give the landing narration and each new goal time to be heard.
	# Offer one diversion per station. All toys work from the start.
	var narrated := not free_walk and b.zone == 0 and b.leg == 0 and stage == 0
	var wait := 14. if narrated else 7.
	if idle < wait:
		return
	if idle >= wait + 5.:
		tell("Press X to reach the gold paw." if UI.controller else "Choose Guide me to reach the gold paw.")
		return
	if invited_at == stage:
		return
	invited_at = stage
	match stage:
		0:
			if hidden_friend and invitation.visible:
				bark("Go to the pink heart to add a friend to your crew!", 5.)
		1:
			var i := relay.nearest(pilot.position, stage)
			if relay.catches == 0 and relay.in_view(cam, i):
				bark(Discovery.invite(landmarks.scenes[i], b.episode), 5.)
		2:
			if not post_opened:
				var mail := "Press RB" if UI.controller else "Tap the blue whale or press M"
				bark(mail + " to read sky mail.", 5.)


func tell(text: String) -> void:
	if text != last_tip:
		last_tip = text
		hint.emit(text)


func _notification(what: int) -> void:
	# A touch release can land on the pause overlay or another window.
	# Don't keep the jump button or a pointer drag latched after returning.
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		jump_held = false
		pointing = false


func _unhandled_input(e: InputEvent) -> void:
	if not active or pending or won:
		return
	var captured := false
	if e.is_action_pressed(Walk.USE):
		interact()
		captured = true
	elif e.is_action_pressed(Walk.JUMP):
		jump()
		captured = true
	elif e.is_action_pressed(Walk.PLAY):
		inspect(relay.nearest(pilot.position, stage))
		captured = true
	elif e.is_action_pressed(Walk.POST):
		read_mail()
		captured = true
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		pointing = e.pressed
		if e.pressed:
			step_towards(e.position)
			aim_from = e.position
		captured = true
	elif e is InputEventMouseMotion and pointing:
		if not (e.button_mask & MOUSE_BUTTON_MASK_LEFT):
			pointing = false
		elif aim_from.distance_to(e.position) > 13.:
			step_towards(e.position, false)
			aim_from = e.position
			captured = true
	if captured and is_inside_tree():
		get_viewport().set_input_as_handled()


func jump() -> void:
	if not active or pending or won:
		return
	if body_y > surface_y + .2:
		flight_hold = true
	else:
		jump_buffer = JUMP_BUFFER


## Wire a touch button's down/up signals here. A second tap in mid-air is
## also supported by jump(), which latches the glider until landing.
func set_jump_held(pressed: bool) -> void:
	if not pressed:
		jump_held = false
		return
	if not active or pending or won or jump_held:
		return
	jump_held = true
	if body_y <= surface_y + .2:
		jump()


func interact() -> void:
	if not active or pending or won:
		return
	if pilot.position.distance_to(geo.goals[stage]) <= USE + .12:
		open()
	else:
		guide()


func guide(by_air := false) -> void:
	if not active or pending or won:
		return
	if is_near:
		if not by_air:
			open()
		return
	autopilot = true
	air_route = by_air
	flyby = true
	target = geo.goals[stage]
	items.ping.visible = false
	tell("Sail through the rings!" if by_air else "Bit is leading the way!")


func step_towards(screen: Vector2, first := true) -> void:
	var goal := geo.goals[stage]
	var view := get_viewport().get_visible_rect().size
	if first:
		# A toy crossing the gold paw gets the whole gesture, including
		# any finger movement as the player follows it through the air.
		if relay.touches_parcel(cam, screen, view.y):
			pointing = false
			inspect(relay.tossing)
			return
		var pad := _spring_target(screen, view.y)
		if pad >= 0:
			_walk_to(geo.pads[pad])
			if items.pickups.has("prism-%d" % pad):
				event.emit("crystal")
				bark("Bounce up to the crystal for bonus sparks!", 3.)
			return
		var gold := cam.unproject_position(goal + Y * 2.2)
		var radius := gold.distance_to(cam.unproject_position(goal + Y * 2.2 + Vector3.RIGHT * .75))
		var badge_score := screen.distance_to(gold) / maxf(view.y * .027, radius)
		# From the previous bank, the next friend is only a few pixels
		# from the rings and gold paw. Compare all three tap targets.
		var meet := false
		if hidden_friend and invitation.visible and not cam.is_position_behind(hidden_friend.position):
			var face := cam.unproject_position(hidden_friend.position)
			var heart := cam.unproject_position(invitation.position + Y * 2.15)
			var at := Geometry2D.get_closest_point_to_segment(screen, face, heart)
			var reach := clampf(1.19 * face.distance_to(heart), view.y * .045, view.y * .089)
			var score := screen.distance_to(at) / reach
			if score < minf(1., badge_score):
				meet = true
				badge_score = score
		# Compare the clearing and its floating sparks with any ring in front.
		# Projecting a spark onto the floor can send Pip well past the pickup.
		var destination := Vector3.INF
		for i in mini(stage + 1, geo.clearings.size()):
			var spots := [geo.clearings[i]]
			for j in 3:
				var key := "grove-%d-%d" % [i, j]
				if items.pickups.has(key):
					spots.append(items.pickups[key].node.global_position)
			for spot: Vector3 in spots:
				if cam.is_position_behind(spot):
					continue
				var score := screen.distance_to(cam.unproject_position(spot)) / (view.y * .035)
				if score < minf(1., badge_score):
					badge_score = score
					destination = spot
		if items.ring_touch(screen, cam, badge_score):
			guide(true)
			return
		if destination.is_finite():
			_walk_to(clamp_safe(destination))
			return
		if meet:
			_walk_to(friend_spot)
			return
	if first and not cam.is_position_behind(goal):
		var a := cam.unproject_position(goal + Y * .34)
		var z := cam.unproject_position(goal + Y * 3.48)
		var radius := maxf((a - z).length() * .46, view.y * .067)
		if screen.distance_to(Geometry2D.get_closest_point_to_segment(screen, a, z)) < radius:
			guide()
			return
	if first:
		var craft := relay.touched(cam, screen, view.y, stage)
		if craft >= 0:
			pointing = false
			inspect(craft)
			return
		if courier.near_tap(cam, screen):
			read_mail()
			return
	var ray := cam.project_ray_normal(screen)
	var from := cam.project_ray_origin(screen)
	var p := from + ray * (from.y / -minf(-.03, ray.y))
	p.y = 0.
	# Aim a little beyond the horizon to continue guiding a character along
	# a bridge. A tap near a pad should still land exactly in its centre.
	if p.z < goal.z - 2.6 and pilot.position.z > goal.z:
		p = goal
	_walk_to(clamp_safe(p))


func read_mail() -> void:
	if not active or pending or won:
		return
	pointing = false
	post_opened = true
	if not reduced:
		courier.greet()
	letter.emit()


func inspect(index: int) -> void:
	var reaction := relay.inspect(index, stage, pilot.position)
	if not reaction.is_empty():
		if relay.catches == 0 and relay.passes == 1:
			var play: String = "Press Y" if UI.controller else "Tap the " + Discovery.TOYS[b.episode]
			reaction = "I’ll catch it! %s to pass again." % play
		toss_tip = reaction
		bark(reaction, 3.8)
		event.emit("clear")


func bark(line: String, duration: float) -> void:
	tell(line)
	marker_delay = duration


func _spring_target(screen: Vector2, height: float) -> int:
	# A crystal can be much larger than its pad as the camera moves. Test
	# the actual floating geometry before projecting a tap onto the floor.
	var best := 1.
	var chosen := -1
	for i in stage + 1:
		var pad := geo.pads[i] + Y * .244
		if not cam.is_position_behind(pad) and cam.position.z - pad.z > .81:
			var mid := cam.unproject_position(pad)
			var width := mid.distance_to(cam.unproject_position(pad + Vector3.RIGHT * 1.14))
			var delta := (mid - screen) * Vector2(1., 1.24)
			var score := delta.length() / maxf(height * .075, width)
			if score < best:
				best = score
				chosen = i
		var code := "prism-%d" % i
		if items.pickups.has(code):
			var gem: Vector3 = items.pickups[code].node.global_position
			if cam.is_position_behind(gem) or cam.position.z - gem.z < .81:
				continue
			var mid := cam.unproject_position(gem)
			var radius: float = items.pickups[code].node.scale.y * .87
			var width := mid.distance_to(cam.unproject_position(gem + Y * radius))
			var score := mid.distance_to(screen) / maxf(height * .078, width)
			if score < best:
				best = score
				chosen = i
	return chosen


func _walk_to(p: Vector3) -> void:
	target = p
	autopilot = true
	flyby = false
	air_route = false
	items.ping.position = target + Y * (ground_y(target) + .015)
	items.ping.visible = true
	last_target = clock


func open() -> void:
	if pending or won:
		return
	pending = true
	autopilot = false
	pointing = false
	items.ping.visible = false
	speed = Z
	jump_buffer = 0.
	jump_held = false
	air_route = false
	in_wind = false
	if free_walk:
		solve()
	else:
		requested.emit()


func solve() -> void:
	if won or not active:
		return
	pending = false
	var position_earned := geo.goals[stage]
	var outcome := relay.power(stage)
	if first_trip and stage == 1:
		outcome = "The engine’s fan is spinning!"
	items.spray(position_earned + Y * 1.93, 14, Kit.LEMON)
	is_near = false
	nearby.emit(false)
	stage += 1
	items.change(stage)
	landmarks.stage_change(stage)
	_wander()
	autopilot = false
	pointing = false
	idle = 0.
	if stage >= 3:
		won = true
		speed = Z
		glide_down = false
		event.emit("portal")
		tell(outcome)
	else:
		last_bridge = stage - 1
		extension = 0.
		event.emit("bridge")
		bark(outcome + " Bridge ready!", 2.15)


func ground_y(p: Vector3) -> float:
	var place := p * Vector3(1, 0, 1)
	if place.distance_squared_to(Vector3(0, 0, 5.1)) < 2.31:
		return .116
	for pad in geo.pads:
		if pad.distance_squared_to(place) < 1.02:
			return .305
	return .012


func clamp_safe(v: Vector3) -> Vector3:
	var p := v * Vector3(1, 0, 1)
	var result := p
	var best := INF
	for i in mini(3, stage + 1):
		var centre := geo.centres[i]
		var local := (p - centre) / geo.lawn_scale
		var q := centre + local.limit_length(WALK_RADIUS) * geo.lawn_scale
		var d := q.distance_squared_to(p)
		if d < best:
			result = q
			best = d
		if i > 0:
			var prev := geo.centres[i - 1]
			var ratio := 1.
			if i - 1 == last_bridge:
				ratio = smoothstep(.0, .784, extension)
			var end := centre if ratio >= 1. else prev.lerp(centre, .301 + .4 * ratio)
			var bridge := Geometry3D.get_closest_point_to_segment(p, prev, end)
			var loc := bridge + (p - bridge).limit_length(PATH_WIDTH)
			d = loc.distance_squared_to(p)
			if d < best:
				result = loc
				best = d
	for i in mini(3, stage + 1):
		var delta := result - geo.goals[i]
		var radius := 1.08 if i == stage else .931
		if delta.length_squared() < radius * radius and body_y < .82:
			if delta.length_squared() < .0001:
				delta = Vector3.BACK
			result = geo.goals[i] + delta.normalized() * radius
	return result


func path_move(p: Vector3, destination: Vector3) -> Vector3:
	var delta := destination - p
	if delta.length_squared() < .00001:
		return Z
	var forward := delta.z < 0.
	for count in mini(2, stage):
		var i := count if forward else mini(2, stage) - 1 - count
		var here := geo.centres[i if forward else i + 1]
		var there := geo.centres[i + 1 if forward else i]
		var route := (there - here).normalized()
		var along := (p - here).dot(route)
		if (destination - here).dot(route) < 9.36 or along > 20.15:
			continue
		var wm := here + route * clampf(along + 3.33, 9.37, 21.9)
		if (destination - here).dot(route) < (wm - here).dot(route):
			wm = destination
		delta = wm - p
		break
	# Glide around the previous machine instead of steering into its core.
	for goal in geo.goals:
		var toward := goal - p
		if toward.length_squared() > 6.25 or toward.dot(delta) < .01:
			continue
		var straight := delta.normalized()
		var side := straight.cross(Y)
		var clearance := toward.dot(side)
		if absf(clearance) < 1.16 and delta.length() > toward.length():
			delta = straight * .63 + side * (1.21 - absf(clearance)) * (-1. if clearance > 0. else 1.) * 1.76
	return delta.normalized()


# Small discoveries off the rescue route. A jump inside the mushroom ring
# gets the same lift as a spring pad. Walking through never takes control.
func _explore(p: Vector3) -> void:
	var index := clampi(roundi(-p.z / Ground.SPACING), 0, 2)
	var centre := geo.clearings[index]
	var inside := p.distance_squared_to(centre) < (3.1 if index == 0 else 1.7)
	if inside and clearing != index:
		if index == 0:
			items.spray(p + Y * .1, 10, Kit.ICE)
			event.emit("land")
		elif index == 2:
			items.spray(centre + Y * .5, 11, Color("cda4ff"))
			event.emit("secret")
	clearing = index if inside else -1


func process_move(dt: float, movement: Vector2, held: bool) -> void:
	var p := pilot.position * Vector3(1., 0., 1.)
	var moving := movement.length_squared() > .01
	var wish := Vector3(movement.x, 0, movement.y)
	var goal := geo.goals[stage]
	if moving:
		autopilot = false
		air_route = false
		items.ping.visible = false
		if assist and movement.y < -.65 and absf(movement.x) < .12:
			# Holding a single forward input is enough to reach the next
			# problem. Leave a little room so Pip can see the gold paw.
			if p.distance_squared_to(goal) < STOP * STOP:
				wish = Z
				speed = Z
			elif p.z > goal.z + .44:
				wish = path_move(p, goal)
	elif autopilot:
		var close := p.distance_to(target)
		var stop := 2.64 if air_route else STOP if flyby else .275
		if close < stop:
			var start_task := flyby and not air_route
			autopilot = false
			air_route = false
			flyby = false
			speed = Z
			items.ping.visible = false
			if start_task:
				open()
				return
		else:
			wish = path_move(p, target)
	if items.ping.visible and clock - last_target > 1.3:
		items.ping.visible = false
	var on_floor := body_y <= surface_y + .038
	var accel := 52. if on_floor else 27.
	speed = speed.move_toward(wish * SPEED, dt * accel)
	var next := clamp_safe(p + speed * dt)
	var motion := (next - p) / dt
	if motion.length_squared() < .002 and autopilot and not flyby:
		autopilot = false
	if speed.length_squared() > .14:
		idle = 0.
		pilot.rotation.y = lerp_angle(pilot.rotation.y, atan2(speed.x, speed.z), 1. - exp(-dt * 13.8))
	else:
		idle += dt
		if idle > 2.95 and not is_near and not reduced:
			pilot.rotation.y = lerp_angle(pilot.rotation.y, .24, 1. - exp(-dt * 4.1))
	surface_y = ground_y(next)
	if surface_y < .28:
		at_pad = false
	if on_floor and not at_pad and boosted <= 0. and surface_y > .28:
		at_pad = true
		body_y = surface_y
		vertical = SPRING_SPEED
		boosted = 1.61
		flight_hold = false
		jump_buffer = 0.
		event.emit("spring")
		items.spray(next + Y * .36, 12, Kit.ICE)
	if not geo.clearings.is_empty() and on_floor:
		_explore(next)
	if on_floor and jump_buffer > 0.:
		var spring := clearing == 1
		vertical = SPRING_SPEED if spring else UP
		if spring:
			items.spray(next + Y * .3, 10, b.bloom)
		jump_buffer = 0.
		flight_hold = false
		event.emit("spring" if spring else "jump")
	jump_buffer -= dt
	boosted -= dt
	# The wind only catches an intentional jump or tap on a winged ring.
	# Land movement and steering stay available beneath and inside the updraft.
	var wind := (held or flight_hold or air_route or in_wind or vertical > 1.) and geo.over_span(next, stage)
	if wind and not in_wind:
		items.spray(next + Y * (body_y + .31), 13, Kit.ICE)
	in_wind = wind
	var sail := wind or ((held or flight_hold) and body_y > surface_y + .226 and vertical < 0.)
	if sail and not glide_down:
		event.emit("glide")
	glide_down = sail
	if wind:
		var draft := clampf((3.11 - body_y) * 6.35, -4.22, 10.48)
		vertical = move_toward(vertical, draft, dt * 68.)
	else:
		vertical -= GRAVITY * dt
		if sail:
			vertical = maxf(-2.31, vertical)
	body_y += vertical * dt
	if body_y <= surface_y:
		if vertical < -2. and not on_floor:
			pilot.bounce = .098
			event.emit("land")
			items.spray(next + Y * .078, 3, WARM)
		vertical = 0.
		body_y = surface_y
		flight_hold = false
	pilot.position = next + Y * body_y
	var distance := next.distance_to(goal)
	if distance <= USE and not is_near and body_y < 1.6:
		is_near = true
		nearby.emit(true)
		event.emit("ready")
		route_hint()
	elif (distance > USE + .24 or body_y > 1.95) and is_near:
		is_near = false
		nearby.emit(false)
		route_hint()


func _physics_process(dt: float) -> void:
	if not active or pending:
		return
	var elapsed := minf(.2, dt)
	clock += elapsed
	anim_time = 0. if reduced else clock
	if won:
		landing += elapsed
		body_y = move_toward(body_y, surface_y, elapsed * 6.)
		pilot.position.y = body_y
		pilot.rotation.y = lerp_angle(pilot.rotation.y, -.224 * geo.opposite, 1. - exp(-elapsed * 9.3))
		if burst < 3 and landing > .48 + .59 * burst:
			var source := landmarks.prop_rows[2].global_position
			for x: float in [-1., 1.]:
				items.spray(source + Vector3(x * 2.7, .66 + .6 * burst, 1.08), 19, b.accent)
			burst += 1
		if landing > (.94 if reduced else 2.36):
			active = false
			finished.emit()
			return
	else:
		if last_bridge >= 0:
			extension += elapsed * (4. if reduced else 1.)
			geo.expand(last_bridge, extension)
			if extension >= 1.:
				geo.expand(last_bridge, 1.)
				last_bridge = -1
		var movement := Input.get_vector(Walk.LEFT, Walk.RIGHT, Walk.UP, Walk.DOWN)
		var held := jump_held or Input.is_action_pressed(Walk.JUMP)
		process_move(elapsed, movement, held)
		if pending or won:
			return
		_rescue()
		if not autopilot and not is_near:
			var found := relay.approached(pilot.position, stage)
			if found >= 0:
				inspect(found)
		var gifts := items.collect(pilot.position + Y * .868, stage, in_wind)
		for gift in gifts:
			spark.emit(gift[0], gift[1])
			if gift[1] > 1:
				event.emit("secret")
				tell("Secret crystal! Five extra sparks.")
				marker_delay = 2.2
		if marker_delay > 0.:
			marker_delay -= elapsed
			if marker_delay <= 0.:
				route_hint()
		if not is_near and not autopilot and marker_delay <= 0.:
			idle_hint()


func _process(dt: float) -> void:
	if not active or pending:
		return
	quality.update(get_viewport(), dt)
	follow(dt)
	present(dt)


func _exit_tree() -> void:
	quality.restore(get_viewport())


# Start just behind the craft the player flew, then settle into the walking view.
func touch_down(ship: Node3D) -> void:
	ship.reparent(self, false)
	ship.position = Vector3(-2.7, .85, 11.1)
	ship.rotation = Vector3(0., 1.22, 0.)
	ship.scale = Vector3.ONE * .84
	if not reduced:
		approach = 1.
		follow(0., true)


func follow(dt: float, instant := false) -> void:
	var boost := maxf(0., body_y - .2)
	var blend := 1. if instant else 1. - exp(-dt * 11.)
	var offset := Vector3(0, 4.27, 5.94)
	var closest := clampi(roundi(-pilot.position.z / Ground.SPACING), 0, 2)
	var centre := geo.centres[closest]
	var beyond := centre.z - pilot.position.z
	# Ease back over the last few metres of each island. The player can
	# still see the local spring pad, badge and off-route friend together.
	var wide := smoothstep(-2.2, 1.43, beyond) * (1. - smoothstep(6.7, 11.8, beyond))
	if won:
		wide *= 1. - smoothstep(0., 1.11, landing)
	offset.x += clampf((centre.x - pilot.position.x) * .46, -2.36, 2.36) * wide
	offset.y += 1.17 * wide
	offset.z += 2.87 * wide
	if won and not reduced:
		var kf := smoothstep(.04, 1.68, landing)
		var focus := landmarks.prop_rows[2].global_position
		offset.x = clampf((focus.x - pilot.position.x) * .47, -3., 3.) * kf
		offset.y += .72 * kf
		offset.z += clampf(focus.z - pilot.position.z + 7.61, .91, 4.01) * kf
	approach = maxf(0., approach - dt / 2.2)
	var descent := smoothstep(0., 1., approach)
	offset += Vector3(-1.5, 4.1, 8.7) * descent
	var wanted := pilot.position + offset
	wanted.y = offset.y + boost * .67
	cam.position = cam.position.lerp(wanted, blend)
	var yaw := 0.
	if stage < 3 and not reduced:
		yaw = clampf((pilot.position.x - geo.goals[stage].x) * .016, -.097, .097) * (1. - wide)
	cam.rotation.y = lerp_angle(cam.rotation.y, yaw, blend * .61)
	var tilt := -.353 - .15 * descent + .028 * boost + .057 * smoothstep(.02, 1.43, landing)
	if in_wind and not reduced:
		tilt += .018
	cam.rotation.x = lerpf(cam.rotation.x, tilt, blend)
	b.update_camera(cam, anim_time)
	geo.tick(anim_time, cam, pilot.position)


func present(dt: float) -> void:
	var p := pilot.position
	courier.cruise(p, anim_time, dt, geo.opposite, reduced, won)
	var height := body_y - surface_y
	pilot.wave = (
		0.
		if reduced or won or is_near
		else smoothstep(3.55, 3.98, idle) * (1. - smoothstep(5.35, 5.74, idle))
	)
	pilot.pose(anim_time, dt, speed.length(), glide_down, height > .09, vertical, won)
	var spot := (
		p
		+ Vector3(
			1.09 + .13 * sin(anim_time * 1.7),
			1.653 + .422 * relay.wave + .111 * sin(anim_time * 3.),
			-.42 - .31 * sin(anim_time)
		)
	)
	pilot.bit.global_position = pilot.bit.global_position.lerp(spot, 1. - exp(-9.8 * dt))
	pilot.bit.global_rotation = Vector3(
		.06, -.55 + .136 * sin(anim_time * 2.), .07 * sin(anim_time * 4.) + .368 * relay.wave
	)
	shade.position = Vector3(p.x, surface_y + .038, p.z)
	shade.scale = Vector3.ONE * maxf(.42, 1. - height * .121)
	items.tick(dt, anim_time, cam, p)
	landmarks.tick(dt, anim_time, cam, p)
	if won:
		finale.tick(landing, cam)
	var chime := relay.tick(dt)
	if not chime.is_empty():
		event.emit(chime)
		# Confirm every catch while leaving newer directions and rewards alone.
		if chime == "trade" and last_tip == toss_tip:
			bark(Discovery.caught(b.episode, relay.passes), 3.1)
	_friends(dt)


func _new_friend(id: String) -> Friend:
	var node := Friend.new()
	node.configure(id, reduced)
	add_child(node)
	return node


func _welcome() -> void:
	var friends: Array = config.get("friends", [])
	var active_id: String = config.get("selected_friend", "")
	var visitor: String = Friend.IDS[b.id]
	if active_id in friends and active_id in Friend.IDS:
		travelling = _new_friend(active_id)
		travelling.position = pilot.position + Vector3(-1.126, 1.261, -.217)
	if visitor in friends:
		return
	hidden_friend = _new_friend(visitor)
	invitation = k.node(self)
	_wander()
	hidden_friend.position = friend_spot + Y * 1.181
	# A floating heart identifies a friend at a distance.
	for x: float in [-1., 1.]:
		k.orb(
			Vector3(x * .089, 2.117, 0), Vector3(.099, .139, .064), Friend.R, Vector3(0, 0, -x * .441), .618
		)
	k.rod(Y * 1.87, Y * 2.085, .003, Friend.R, .162, .721, 5)
	k.halo(Y * 2.074, .44, .44, Friend.R, .34)
	k.shadow(Y * .056, 1., .559, .633)
	k.ring(Y * .056, .891, .029, Friend.R, Vector3.ZERO, .714)
	k.flush(invitation)


func _wander() -> void:
	if not hidden_friend or stage >= 3:
		return
	var x := signf(geo.goals[stage].x - geo.centres[stage].x)
	friend_spot = geo.centres[stage] + Vector3(x * 4.572, 0, .397)
	invitation.position = friend_spot
	invitation.visible = false


func _rescue() -> void:
	if not hidden_friend or not invitation.visible:
		return
	if pilot.position.distance_squared_to(friend_spot) > 2.49:
		return
	if travelling:
		travelling.queue_free()
	travelling = hidden_friend
	hidden_friend = null
	invitation.queue_free()
	invitation = null
	friend_jump = 1.
	friend_found.emit(travelling.species)
	items.spray(travelling.position, 16, Friend.R)
	event.emit("secret")
	tell(travelling.species.capitalize() + " joined the crew!")
	marker_delay = 2.8


func _friends(dt: float) -> void:
	if hidden_friend:
		var spot := friend_spot + Y * 1.181
		hidden_friend.position = hidden_friend.position.move_toward(spot, dt * 19.)
		var d := hidden_friend.position.distance_to(spot)
		invitation.visible = d < .5
		hidden_friend.rotation.y = (
			.09 * sin(anim_time * 2.) - signf(friend_spot.x - geo.centres[mini(2, stage)].x) * .266
		)
		hidden_friend.rotation.x = -.114
	if travelling:
		friend_jump = maxf(0., friend_jump - dt * 1.37)
		var wave := sin(anim_time * 2.)
		var celebration := sin(friend_jump * PI)
		var spot := (
			pilot.position
			+ Vector3(-1.243 - .114 * wave, 1.292 + .112 * wave + .66 * celebration, -.264 + .15 * wave)
		)
		travelling.position = travelling.position.lerp(spot, 1. - exp(-dt * 7.7))
		travelling.rotation.y = .411 + friend_jump * TAU
		travelling.scale = Vector3.ONE * (.64 + .41 * celebration)
