extends Node3D
## Pip's boots can float up a ledge when the player walks straight into it.
## Friends fly, so even a village with no continuous path is a safe playground.
signal sound(key: String)
signal words(text: String)
signal welcome(cell: Vector3i)
signal trail_complete

const District = preload("res://haven/district.gd")
const Choreography = preload("res://haven/choreography.gd")
const StarTrail = preload("res://haven/star_trail.gd")
const Plot = preload("res://haven/settlement.gd")
const Build = preload("res://haven/craft.gd")
const Pip = preload("res://world/pip.gd")
const Friend = preload("res://world/companion.gd")
const Kit = preload("res://world/kit.gd")
const Walk = preload("res://world/controls.gd")
const U := Plot.SIDE
const LIMIT := U * 5.56
const ZERO := Vector3.ZERO
const Y := Vector3.UP
const X := Vector3.RIGHT
const F := Vector3.BACK
const FLAT := Vector3(1, 0, 1)
const SPEED := 7.18
const RISE := 10.76
const G := 19.9
const HUGS := [
	"Sprig found a cosy spot for a tiny seed.",
	"Pepper wants to try the tallest jump!",
	"Flurry loves the snow on a white roof.",
	"Widget is planning a new gadget.",
	"Crumb brought a cookie to share.",
	"Whistle is looking for a railway.",
	"Echo copies your footsteps. Tap, tap!",
	"Amethyst thinks the lights look magical.",
	"Pipette is practising a friendly roar.",
	"Splash is looking for a little pond.",
	"Cog wants to see the mill turn.",
	"Skipper has folded another paper boat.",
	"Quill has a new story about this place.",
	"Blot is painting with purple ink.",
	"Cosmo found a star shaped like Pip!",
	"Ember likes warm light by the campfire.",
	"Glint would love a shiny blue window.",
	"Luna wants to see the island at night.",
]
const FAVOURITES := [
	"pine",
	"spring",
	"roof",
	"rocket",
	"cottage",
	"path",
	"gate",
	"lamp",
	"tent",
	"pond",
	"windmill",
	"fountain",
	"apple",
	"flowers",
	"scope",
	"fire",
	"window",
	"stage",
]
const TOYS := {
	"spring": "The spring sends Pip into the sky!",
	"fountain": "The fountain goes all the way up!",
	"windmill": "Look at the sails spin!",
	"pinwheel": "Whoosh! There goes the spinner.",
	"stage": "Everyone to the dance floor!",
	"rocket": "Three, two, one… lift off!",
	"carousel": "Hold on tight for a twirl!",
	"scope": "I can see the Aurora Gate!",
	"lamp": "A light for our friends to follow.",
	"fire": "Time to toast a marshmallow!",
	"apple": "There are apples for everyone.",
	"pond": "Look for a pink flower in the pond.",
}

enum Fetch { POCKET, AIM, FLY, FETCH, RETURN }
var plot: Plot
var district: District
var k := Kit.new()
var pilot := Pip.new()
var routine := Choreography.new()
var trail := StarTrail.new()
var friends: Array[Friend] = []
var residents: Array[String] = ["pip", "bit"]
var lead: Friend
var route: Array[Dictionary] = []
var greeter: Friend
var hello := 0.
var dance := 0.
var celebrating := 0.
var shadow: Node3D
var landing: Node3D
var ball: Node3D
var runner: Node3D
var fetch := Fetch.POCKET
var ball_speed := ZERO
var bounces := 0
var age := 0.
var target := ZERO
var velocity := ZERO
var rising := 0.
var grounded := true
var hopping := false
var held := false
var active := false
var walking := false
var assist := true
var quiet := false
var spring := District.OFF
var pressing := District.OFF
var requested := District.OFF
var walking_to := false
var beat := 0.
var yaw := 0.
var bit_visiting := 0.


func setup(area: District, config: Dictionary) -> void:
	district = area
	plot = area.plot
	quiet = config.get("reduced", false)
	assist = config.get("assist", true)
	k.opaque.shader = Build.TOY
	add_child(pilot)
	pilot.assemble(k, quiet, config.get("outfit", {}))
	pilot.bit.top_level = true
	add_child(routine)
	routine.setup(k, quiet)
	add_child(trail)
	shadow = k.node(self)
	k.shadow(ZERO, .994, .63, .621)
	k.shadow(ZERO, .441, .294, .46)
	k.flush(shadow)
	landing = k.node(self)
	k.ring(Y * .056, .491, .049, Kit.ICE, ZERO, .91)
	k.ring(Y * .061, .286, .034, Kit.WHITE, ZERO, .978)
	k.flush(landing)
	landing.visible = false
	ball = k.node(self)
	k.ball(ZERO, .322, Build.R, .182, 18)
	k.ring(ZERO, .292, .05, Build.H, Build.FACE, .967)
	k.ring(ZERO, .312, .031, Build.W, ZERO, .967)
	k.paw(F * .318, .745, Kit.WHITE, .91)
	k.flush(ball)
	ball.visible = false
	for id in config.get("friends", []):
		var num: int = Friend.IDS.find(id)
		if num < 0 or id in residents:
			continue
		residents.append(id)
		var pet := Friend.new()
		pet.configure(id, quiet)
		add_child(pet)
		pet.k.opaque.shader = Build.TOY
		if id == config.get("selected_friend"):
			lead = pet
		friends.append(pet)
		route.append({"next": ZERO, "wait": 0., "round": 0, "home_call": 0.})
	spawn()
	active = true


func spawn() -> void:
	var start := Vector3i(0, 0, 4)
	var best := INF
	for x in range(-5, 6):
		for z in range(-5, 6):
			var test := Vector3i(x, 0, z)
			var score: float = absi(x) + absi(z - 3) + maxi(0, plot.highest(test) + 1) * 4.
			if score < best:
				best = score
				start = test
	pilot.position = Plot.point(start)
	pilot.position.y = support(pilot.position, 0.)
	pilot.rotation.y = .239
	pilot.bit.global_position = pilot.position + Vector3(1.13, 1.66, -.422)
	rising = 0.
	grounded = true
	cancel()
	for i in friends.size():
		var p := wander(i)
		friends[i].position = p
		route[i].next = p


func cancel() -> void:
	bit_visiting = 0.
	spring = District.OFF
	requested = District.OFF
	walking_to = false
	hopping = false
	held = false
	landing.visible = false
	velocity = ZERO
	fetch = Fetch.POCKET
	ball.visible = false
	hello = 0.
	dance = 0.


func visit(on_foot: bool) -> void:
	walking = on_foot
	cancel()
	routine.stage(plot, k, on_foot)
	trail.stage(plot, k, on_foot, quiet)
	if not on_foot:
		spawn()
	else:
		if routine.floor_id >= 0:
			pilot.position = Plot.point(Vector3i(0, 0, 1))
		pilot.position.y = support(pilot.position, pilot.position.y)
		pilot.rotation.y = yaw if routine.floor_id >= 0 else PI + yaw


func bounded(p: Vector3) -> Vector3:
	return Vector3(clampf(p.x, -LIMIT, LIMIT), 0., clampf(p.z, -LIMIT, LIMIT))


func top(p: Vector3) -> float:
	var cell := Plot.column(p)
	cell.y = plot.highest(cell)
	if cell.y < 0:
		return 0.
	return cell.y * U + District.elevation(plot.cells[cell][0])


func support(p: Vector3, feet: float) -> float:
	var cell := Plot.column(p)
	var local := p - Plot.point(cell)
	var result := 0.
	for y in Plot.LEVELS:
		var base := y * U
		if base > maxf(result, feet) + 2.12:
			break
		cell.y = y
		if not plot.cells.has(cell):
			continue
		var piece: Array = plot.cells[cell]
		if piece[0] == "gate" and feet < base + .1:
			var dx := absf(local.x if piece[2] % 2 == 0 else local.z)
			if dx < .31 * U:
				continue
		if piece[0] == "deck" and base + .72 * U > maxf(result, feet) + 2.13:
			continue
		# Props are smaller than their cells. Walk around their base.
		if piece[0] in ["pine", "apple", "lamp", "fire", "pinwheel", "scope", "flowers"]:
			if local.x * local.x + local.z * local.z > U * U * .115:
				continue
		result = maxf(result, base + District.elevation(piece[0]))
	return result


func jump(pressed := true) -> void:
	held = pressed
	if pressed and grounded:
		hopping = true


func tap(screen: Vector2, lens: Camera3D) -> void:
	if not walking:
		return
	var spot := bounded(district.ground(screen, lens))
	var hit := district.first_hit(screen, lens)
	if hit != District.OFF:
		spot = Plot.point(hit) * FLAT
	if fetch == Fetch.AIM:
		throw_ball(spot)
		return
	var index := trail.pick(screen, lens)
	if index >= 0:
		follow_star(index)
		return
	var sign := district.sign_at(screen, lens)
	if sign != District.OFF:
		welcome.emit(sign)
		return
	var radius := get_viewport().get_visible_rect().size.y * .062
	var nearest: Friend
	for pet in friends:
		if lens.is_position_behind(pet.position):
			continue
		var dist := screen.distance_to(lens.unproject_position(pet.position))
		if dist < radius:
			nearest = pet
			radius = dist
	if nearest:
		say_hi(nearest)
		return
	if lens.unproject_position(pilot.bit.global_position).distance_to(screen) < radius:
		dance_party()
		return
	if plot.house_at(hit):
		welcome.emit(hit)
		return
	target = spot
	requested = hit
	landing.position = target + Y * (top(target) + .063)
	walking_to = true
	landing.visible = true


func follow_star(index := -1) -> void:
	if not walking or trail.spots.is_empty():
		return
	if trail.finished():
		spawn()
		trail.stage(plot, k, true, quiet)
		sound.emit("ready")
		return
	if index < 0:
		index = trail.next_index()
	if index < 0:
		return
	target = trail.spots[index] * FLAT
	landing.position = trail.spots[index] + Y * .082
	landing.show()
	walking_to = true
	requested = District.OFF
	if fetch == Fetch.AIM:
		fetch = Fetch.POCKET


func use() -> void:
	if fetch == Fetch.AIM:
		throw_ball(bounded(pilot.position + Vector3(0, 0, 8.9).rotated(Y, pilot.rotation.y)))
		return
	var cell := Plot.column(pilot.position)
	cell.y = plot.highest(cell)
	if cell.y >= 0 and plot.cells[cell][0] in TOYS:
		activate(cell)
		return
	var near := 3.25
	var address := District.OFF
	for at: Vector3i in plot.cells:
		if not plot.house_at(at):
			continue
		var distance := ((pilot.position - Plot.point(at)) * FLAT).length()
		if distance < near:
			near = distance
			address = at
	if address != District.OFF:
		welcome.emit(address)
		return
	if not trail.key.is_empty():
		follow_star()
		return
	if not friends.is_empty():
		var closest := friends[0]
		for pet in friends:
			if pet.position.distance_to(pilot.position) < closest.position.distance_to(pilot.position):
				closest = pet
		say_hi(closest)
	else:
		dance_party()


func activate(at: Vector3i) -> void:
	if not plot.cells.has(at):
		return
	var kind: String = plot.cells[at][0]
	if not kind in TOYS:
		return
	district.toy = at
	district.toy_age = 0.
	match kind:
		"spring":
			if grounded:
				_spring(at)
		"stage":
			dance_party()
			return
		"rocket":
			sound.emit("boost")
		_:
			sound.emit("ready")
	words.emit(TOYS[kind])


func say_hi(pet: Friend) -> void:
	if fetch in [Fetch.FLY, Fetch.FETCH, Fetch.RETURN]:
		return
	greeter = pet
	hello = 2.58
	sound.emit("ready")
	words.emit(HUGS[pet.index])


func dance_party(choice := -1, replay := false) -> void:
	hello = 0.
	bit_visiting = 0.
	walking_to = false
	velocity = ZERO
	landing.hide()
	dance = Choreography.LENGTH
	sound.emit("win")
	words.emit(routine.start(choice, replay))


func invite() -> void:
	if fetch == Fetch.AIM:
		throw_ball(bounded(pilot.position + Vector3(0, 0, 9.3).rotated(Y, pilot.rotation.y)))
	elif fetch == Fetch.POCKET:
		fetch = Fetch.AIM
		words.emit("Tap the grass or press Throw.")
	else:
		fetch = Fetch.POCKET
		ball.visible = false
		words.emit("Ball back in your pocket!")


func throw_ball(destination: Vector3) -> void:
	runner = lead if lead else friends[int(beat) % friends.size()] if not friends.is_empty() else pilot.bit
	var start := pilot.position + Y * 1.35
	var delta := destination - start * FLAT
	if delta.length_squared() < 3.:
		var dir := Vector3(-1., 0., -.43) if start.x > 0 else Vector3(1., 0., -.43)
		destination = bounded(start + dir * 6.)
		delta = destination - start * FLAT
	var dist := delta.length()
	var duration := clampf(dist * .095, .76, 1.41)
	var end_y := top(destination) + .32
	ball.position = start
	ball.visible = true
	ball_speed = delta / duration + Y * ((end_y - start.y) / duration + .5 * G * duration)
	bounces = 0
	age = 0.
	hello = 0.
	fetch = Fetch.FLY
	sound.emit("jump")
	words.emit("Catch, " + (runner.species.capitalize() if runner is Friend else "Bit") + "!")


func _play(dt: float) -> void:
	if fetch not in [Fetch.FLY, Fetch.FETCH, Fetch.RETURN]:
		return
	age += dt
	ball.rotation.y += 5. * dt
	if fetch == Fetch.FLY:
		ball_speed.y -= G * dt
		ball.position += ball_speed * dt
		if absf(ball.position.x) > LIMIT:
			ball_speed.x = -ball_speed.x * .52
		if absf(ball.position.z) > LIMIT:
			ball_speed.z = -ball_speed.z * .52
		ball.position = bounded(ball.position) + Y * ball.position.y
		var floor_y := support(ball.position, ball.position.y - .28) + .32
		if ball.position.y <= floor_y and ball_speed.y < 0.:
			ball.position.y = floor_y
			bounces += 1
			ball_speed.y = absf(ball_speed.y) * .413
			ball_speed *= Vector3(.32, 1., .32)
			if bounces == 1:
				sound.emit("land")
			if bounces >= 2:
				fetch = Fetch.FETCH
		if age > 2.65:
			fetch = Fetch.FETCH
	elif fetch == Fetch.FETCH and runner.global_position.distance_to(ball.position) < 1.17:
		fetch = Fetch.RETURN
		sound.emit("place")
	if fetch == Fetch.RETURN:
		ball.position = runner.global_position - Y * .447
		if runner.global_position.distance_to(pilot.position + Y * 1.32) < 1.46:
			ball.visible = false
			fetch = Fetch.POCKET
			celebrating = .73
			sound.emit("win")
			words.emit("Great catch! Ready for another throw?")


func _spring(cell: Vector3i) -> void:
	spring = cell
	rising = 16.48
	grounded = false
	sound.emit("spring")


func move(dt: float, direction: Vector2, glide: bool) -> void:
	if not walking:
		return
	var position_now := pilot.position * FLAT
	var wish := Vector3(direction.x, 0, direction.y).rotated(Y, yaw)
	if wish.length_squared() > .025:
		walking_to = false
		landing.visible = false
	elif walking_to:
		var delta := target - position_now
		if delta.length_squared() < .097:
			walking_to = false
			landing.visible = false
			velocity = ZERO
			activate(requested)
		else:
			wish = delta.normalized()
	velocity = velocity.move_toward(wish * SPEED, (47. if grounded else 34.) * dt)
	if velocity.length_squared() > .16:
		pilot.rotation.y = lerp_angle(pilot.rotation.y, atan2(velocity.x, velocity.z), 1. - exp(-dt * 13.4))
	var foot := pilot.position.y
	var next := bounded(position_now + velocity * dt)
	var step := support(next, foot)
	var climb := step - foot > .49
	if climb:
		if walking_to or assist or glide:
			rising = maxf(rising, clampf((step - foot) * 8., 4.4, 11.06))
		next = position_now
		step = support(position_now, foot)
	if hopping and grounded:
		rising = RISE
		sound.emit("jump")
	hopping = false
	rising -= G * dt
	if glide and rising < 0.:
		rising = maxf(-2.87, rising)
	foot += rising * dt
	if foot <= step:
		if not grounded and rising < -3.1:
			pilot.bounce = .086
			sound.emit("land")
		rising = 0.
		grounded = true
		foot = step
	else:
		grounded = false
	pilot.position = next + Y * foot
	var slot := Plot.column(next)
	slot.y = plot.highest(slot)
	if slot != spring:
		spring = District.OFF
	if slot.y >= 0 and grounded and plot.cells[slot][0] == "spring" and slot != spring:
		_spring(slot)
	if dance > 0. and wish.length_squared() > .1:
		dance = 0.
	if grounded and trail.collect(pilot.position):
		sound.emit("win" if trail.finished() else "secret")
		if trail.finished():
			celebrating = 1.52
			trail_complete.emit()
	_play(dt)


func wander(i: int) -> Vector3:
	var pet := friends[i]
	var state := route[i]
	var n: float = state.round
	var angle := i * 2.39 + n * 1.857 + .631
	var range_x := 5.8 + fmod(i * 1.91 + n * 2.75, 6.1)
	var p := Vector3(sin(angle), 0, cos(angle)) * range_x
	if int(n) % 2 == 0 and plot.housed(pet.species):
		p = porch(plot.homes[pet.species])
	elif int(n) % 2 == 1:
		for at: Vector3i in plot.cells:
			if plot.cells[at][0] == FAVOURITES[pet.index]:
				p = bounded(Plot.point(at) + F * 1.13)
				break
	state.round += 1
	state.wait = 3.71 + fmod(i * 1.86 + n * 3.13, 3.8)
	return p + Y * (top(p) + 1.23)


func porch(at: Vector3i) -> Vector3:
	return bounded(Plot.point(at) + F.rotated(Y, plot.cells[at][2] * PI * .5) * 1.76)


func move_in(id: String) -> void:
	celebrating = 1.35
	if id == "pip":
		target = porch(plot.homes[id])
		walking_to = true
		requested = District.OFF
		return
	if id == "bit":
		bit_visiting = 2.65
		return
	for i in friends.size():
		if friends[i].species == id:
			var front := porch(plot.homes[id])
			route[i].next = front + Y * (top(front) + 1.18)
			route[i].wait = 6.
			route[i].home_call = 5.
			return


func _fetch_target() -> Vector3:
	if fetch == Fetch.RETURN:
		return pilot.position + Vector3(.659, 1.438, 0)
	return ball.position + Y * .448


func animate(t: float, dt: float, night: float, camera: Camera3D, glide: bool) -> void:
	if not active:
		return
	yaw = camera.rotation.y
	beat = t
	k.opaque.set_shader_parameter("night", night * .54)
	hello = maxf(0., hello - dt)
	dance = maxf(0., dance - dt)
	celebrating = maxf(0., celebrating - dt)
	if not walking:
		pilot.rotation.y = yaw + .19
		pilot.position.y = support(pilot.position, 0.)
	var p := pilot.position
	var floor_y := support(p, p.y)
	shadow.position = p * FLAT + Y * (floor_y + .063)
	shadow.scale = Vector3.ONE * maxf(.46, 1. - (p.y - floor_y) * .104)
	var gliding := not grounded and (glide or (rising > 0. and not hopping))
	var happy := dance > 0. or celebrating > 0.
	pilot.wave = 1. if hello > 0. and not quiet else 0.
	pilot.pose(t, dt, velocity.length(), gliding, not grounded, rising, happy)
	routine.pose(pilot, dance, yaw)
	trail.animate(t, camera)
	var fetch_live := fetch in [Fetch.FLY, Fetch.FETCH, Fetch.RETURN]
	var robot_fetch := fetch_live and runner == pilot.bit
	var robot_spot := p + Vector3(1.241, 1.62 + .092 * sin(t * 3.), .14).rotated(Y, yaw)
	bit_visiting = maxf(0., bit_visiting - dt)
	if bit_visiting > 0. and plot.housed("bit"):
		var door := porch(plot.homes["bit"])
		robot_spot = door + Y * (top(door) + 1.15 + .097 * sin(t * 3.))
	pilot.bit.global_rotation = Vector3(0, yaw - .32, .084 * sin(t * 4.))
	if dance > 0. and not robot_fetch:
		robot_spot = p + routine.duet(pilot.bit, yaw)
	if robot_fetch:
		pilot.bit.global_position = pilot.bit.global_position.move_toward(_fetch_target(), dt * 12.23)
	else:
		pilot.bit.global_position = pilot.bit.global_position.lerp(robot_spot, 1. - exp(-dt * 7.9))
	for i in friends.size():
		var pet := friends[i]
		var state := route[i]
		state.wait -= dt
		state.home_call = maxf(0., state.home_call - dt)
		if state.wait <= 0.:
			state.next = wander(i)
		var dest: Vector3 = state.next
		var speed := 8. if state.home_call > 0. else 2.46
		if pet == lead and walking and state.home_call <= 0.:
			dest = p + Vector3(-1.4, 1.13, -.17).rotated(Y, yaw)
			speed = 8.68
		if dance > 0.:
			var angle := i * TAU / friends.size() + t * 1.69
			var radius := 3.64 if friends.size() <= 10 or i % 2 == 0 else 6.204
			dest = bounded(p + Vector3(cos(angle), 0, sin(angle)) * radius)
			dest.y = maxf(p.y, top(dest)) + 1.376 + .43 * sin(t * 6. + i)
			speed = 7.6
		if hello > 0. and pet == greeter:
			dest = p + Vector3(-1.48, 1.62, .01).rotated(Y, yaw)
			speed = 11.2
		if fetch_live and pet == runner:
			dest = _fetch_target()
			speed = 12.32
		pet.position = pet.position.move_toward(dest, dt * speed)
		pet.rotation.y = yaw + .126 * sin(t * 2. + i)
		pet.rotation.x = -.24
		if dance > 0. and not quiet:
			pet.rotation.y += dance * 4.
		var size := .934 if walking else 1.18
		if hello > 0. and pet == greeter:
			size += .43
		pet.scale = Vector3.ONE * size
