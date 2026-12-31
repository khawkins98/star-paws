extends SceneTree
## Deterministic exercise of the actual walk controller, routes and pause contract.
## Run with godot --headless --path godot --script res://world/test/traversal.gd

const Island = preload("res://world/island.gd")
const Controls = preload("res://world/controls.gd")
const Friend = preload("res://world/companion.gd")
const Discovery = preload("res://world/discovery.gd")
const Scene = preload("res://world/island.tscn")
const DT = 1. / 60.
const TIMEOUT = 60 * 12

var world: Island
var failures := 0
var checks := 0
var events: Array[String] = []
var sparks: Dictionary = {}
var friends: Array[String] = []
var finishes := 0
var questions := 0


func _initialize() -> void:
	exercise.call_deferred()


func expect(ok: bool, message: String) -> void:
	checks += 1
	if ok:
		return
	failures += 1
	printerr(
		(
			"%s leg %d station %d from %s. %s"
			% [world.b.title, world.b.leg, world.stage, world.pilot.position, message]
		)
	)


func prepare(id: int, leg: int, cfg := {}) -> void:
	world = Scene.instantiate()
	cfg["episode"] = floori(id / 3.)
	cfg["zone"] = id % 3
	cfg["leg"] = leg
	world.configure(cfg)
	root.add_child(world)
	world.set_process(false)
	world.set_physics_process(false)
	questions = 0
	finishes = 0
	events.clear()
	sparks.clear()
	friends.clear()
	world.event.connect(func(kind: String): events.append(kind))
	world.spark.connect(
		func(code: String, value: int):
			expect(not sparks.has(code), "Spark paid twice")
			sparks[code] = value
	)
	world.requested.connect(func(): questions += 1)
	world.friend_found.connect(func(code: String): friends.append(code))
	world.finished.connect(func(): finishes += 1)


func release() -> void:
	world.queue_free()
	await process_frame


func step(tick: int) -> void:
	world._physics_process(DT)
	if tick % 4 == 0:
		world._process(DT * 4.)


func advance(frames: int) -> void:
	for tick in frames:
		step(tick)


func travel() -> void:
	for tick in TIMEOUT:
		step(tick)
		if world.pending or world.won or (world.is_near and not world.autopilot):
			return


func landmark_pose(station: int) -> Array:
	# Compare the actual moving parts at the same idle animation time,
	# so a bobbing prop alone cannot count as a solved station.
	var pose := []
	world.landmarks.tick(0., 0., world.cam, world.pilot.position)
	for entry in world.landmarks.moving:
		if entry.stage == station:
			var part: Node3D = entry.node
			pose.append([part.visible, part.transform])
	return pose


func walk_legs() -> void:
	for id in 18:
		var lineups := []
		for leg in 3:
			var free := leg == 1
			prepare(id, leg, {"assist": leg != 2, "free": free, "reduced": id % 2 == 0})
			var settings := world.landmarks.scenes
			expect(settings not in lineups and settings.size() == 3, "Reused story set")
			lineups.append(settings)
			for scene in settings:
				expect(
					Discovery.REACTIONS.has(scene) and Discovery.NAMES.has(scene),
					"Missing toy detail for " + scene
				)
			expect(("rescue" in settings) == (id < 3 and leg == 2), "Early baby star reveal")
			expect(("family" in settings) == (id == 8 and leg == 2), "Early family reveal")
			expect(("boat" in settings) == (id == 11 and leg == 2), "Early paper boat reveal")
			world.step_towards(world.cam.unproject_position(world.relay.focus(0)))
			expect(world.last_tip.contains("catch"), "First throw did not explain catch")
			advance(26)
			expect(world.relay.tossing == 0, "Opening toy ignored a tap")
			expect(world.relay.parcel.visible, "Toy did not appear")
			if world.reduced:
				expect(
					world.relay.parcel.position.is_equal_approx(world.pilot.bit.global_position + Vector3.UP),
					"Reduced motion should hand the toy straight to Bit"
				)
			advance(86)
			expect(world.relay.catches == 1 and not world.relay.parcel.visible, "Bit missed the toy")
			expect(world.last_tip == Discovery.caught(world.b.episode, 1), "First catch lacked feedback")
			expect(sparks.is_empty() and not world.autopilot, "Catch had side effects")
			for station in 3:
				var waiting := landmark_pose(station)
				# Exercise HUD, keyboard interaction from a distance, and a tap
				# directly on the diegetic badge.
				match leg:
					0:
						world.guide()
					1:
						world.interact()
					2:
						var badge := world.geo.goals[station] + Vector3.UP * 2.2
						world.step_towards(world.cam.unproject_position(badge))
				for tick in TIMEOUT:
					step(tick)
					if world.pending or world.stage != station:
						break
				if free:
					expect(questions == 0, "Exploration opened a puzzle")
				else:
					expect(world.pending, "Station never reached")
					if not world.pending:
						break
					expect(questions == station + 1, "Wrong number of questions")
					var start := world.pilot.position
					world.jump()
					world.interact()
					advance(10)
					expect(world.pilot.position == start, "Pilot moved behind the question")
					world.solve()
				expect(world.stage == station + 1, "Wrong station after solving")
				if world.stage != station + 1:
					break
				expect(world.relay.pulse.visible != world.reduced, "Pulse ignored motion settings")
				advance(37)
				expect(
					not world.relay.pulse.visible and world.relay.arc.visible_instance_count == 0,
					"Light stayed on"
				)
				advance(53)
				expect(is_equal_approx(world.landmarks.elapsed[station], 1.), "Scenery did not react")
				expect(landmark_pose(station) != waiting, "Missing visible change for " + settings[station])
				expect(world.landmarks.prop_rows[station].visible, "Restored landmark is hidden")
				if station < 2:
					var prop := world.relay.focus(station)
					world.step_towards(world.cam.unproject_position(prop))
					expect(world.relay.tossing == station, "Restored toy no longer responds")
			if id % 3 == 2 and leg == 2:
				expect(world.finale.batch.visible_instance_count > 0, "End-of-book sky show missing")
			else:
				expect(world.finale.episode == -1, "Sky show started before finale")
			advance(210)
			expect(finishes == 1, "Leg failed to finish exactly once")
			expect(events.count("portal") == 1, "No celebration")
			expect(events.count("bridge") == 2, "Wrong number of bridge openings")
			expect(sparks.size() >= 10, "Trail did not reward automatic navigation")
			await release()


func exploration() -> void:
	for id in [0, 3, 10, 14, 17]:
		for leg in 3:
			prepare(id, leg)
			var mark := world.cam.unproject_position(world.friend_spot + Vector3.UP * 2.)
			world.step_towards(mark)
			advance(190)
			expect(friends == [Friend.IDS[id]], "Heart tap did not recruit a friend")
			world.step_towards(world.cam.unproject_position(world.geo.secret_points[0]))
			expect(world.last_tip.contains("bonus sparks"), "Crystal tap did not explain the jump")
			advance(300)
			expect(events.count("spring") == 1, "Standing on a pad should only launch once")
			expect(sparks.get("prism-0", 0) == 5, "Pad failed to award the crystal")
			world.jump()
			Input.action_press(Controls.JUMP)
			advance(36)
			Input.action_release(Controls.JUMP)
			expect("glide" in events, "Jump and hold did not open the glider")
			advance(100)
			expect(is_zero_approx(world.vertical), "Did not land safely")
			world.set_jump_held(true)
			advance(36)
			expect(world.glide_down, "Holding a touch button did not open the glider")
			world.set_jump_held(false)
			advance(100)
			expect(not world.glide_down and not world.jump_held, "Touch button stayed pressed")
			Input.action_press(Controls.UP)
			advance(180)
			Input.action_release(Controls.UP)
			expect(world.is_near, "Forward assist missed the first badge")
			world.interact()
			travel()
			expect(world.pending, "Station unavailable after exploring")
			world.solve()
			advance(56)
			var ring := world.geo.ring_lines[0][0]
			world.step_towards(world.cam.unproject_position(ring))
			expect(world.air_route, "Ring tap did not start an assisted glide")
			travel()
			expect(world.is_near, "Gliding did not land near the next station")
			advance(90)
			expect(not world.pending and questions == 1, "The winged ring skipped exploration")
			expect(world.stage == 1 and world.is_near, "Gliding failed to leave Use station available")
			world.interact()
			expect(world.pending, "Could not choose the puzzle after gliding")
			for j in 3:
				expect(sparks.get("sky-1-%d" % j, 0) == 1, "Gliding missed a ring")
			expect(not world.in_wind, "Finished with updraft still on")
			await release()
			var species: String = Friend.IDS[id]
			prepare(
				id,
				leg,
				{
					"stage": 2,
					"collected": ["prism-0", "trail-2-2"],
					"friends": [species],
					"selected_friend": species,
				}
			)
			expect(world.hidden_friend == null, "Duplicate friend on a return visit")
			expect(world.travelling.species == species, "Companion missing on return")
			expect(not world.items.pickups.has("prism-0"), "Spent crystal respawned")
			world.guide()
			travel()
			expect(not sparks.has("trail-2-2"), "Resumed game paid for a spent spark")
			expect(world.pending, "Resume did not reach the third station")
			await release()


func clear_view() -> void:
	# Check the actual raised silhouettes against the camera-to-body line,
	# separately from the visibility calculation in Ground.sight().
	var eye := world.cam.position
	var feet := world.pilot.position
	var origin := Vector2(feet.x, feet.z)
	var axis := Vector2(eye.x, eye.z) - origin
	for shape in world.geo.obstacles:
		var point: Vector3 = shape.root
		var delta := Vector2(point.x, point.z) - origin
		var amount := delta.dot(axis) / axis.length_squared()
		if amount < 0. or amount > 1.:
			continue
		if delta.distance_to(axis * amount) > float(shape.radius) + .34:
			continue
		var top: float = shape.node.position.y + shape.height
		var low := lerpf(feet.y + .08, eye.y, amount)
		expect(not shape.node.visible or top < low, "A tree or rock covers Pip")


func bonus_trip() -> void:
	var view := root.get_visible_rect().size
	var safe := Rect2(Vector2(.043, .142) * view, Vector2(.914, .69) * view)
	for id in 2:
		for leg in 3:
			prepare(id, leg, {"stage": 1, "at_console": true, "reduced": id == 1})
			world.open()
			world.solve()
			advance(75)
			var cam := world.cam
			var secret := world.geo.secret_points[1]
			var pad := world.geo.pads[1]
			var prize := cam.unproject_position(secret)
			expect(safe.has_point(prize), "Second crystal outside the safe area after solving at %s" % prize)
			expect(safe.has_point(cam.unproject_position(pad)), "Second pad outside the safe area")
			world.step_towards(prize)
			expect(world.target.is_equal_approx(pad), "Tapping a purple crystal missed its spring pad")
			# Walk along the ridge past the pine that hid Pip on the earlier
			# Skygrove approach. Check both the pine and its neighbouring rocks.
			var side := signf(pad.x - world.geo.centres[1].x)
			for j in 6:
				var p := world.geo.centres[1] + Vector3(8.26 * side, 0., -.61 - 1.11 * j)
				world.pilot.position = world.clamp_safe(p) + Vector3.UP * .012
				world.autopilot = false
				world.follow(0., true)
				advance(18)
				clear_view()
			var p := world.geo.centres[1] + Vector3(8.26 * side, 0., -3.81)
			world.pilot.position = world.clamp_safe(p) + Vector3.UP * .012
			world.follow(0., true)
			advance(21)
			var actual: Vector3 = world.items.pickups["prism-1"].node.global_position
			var ring_edge := cam.unproject_position(actual + Vector3.RIGHT * .594 * side)
			expect(safe.has_point(ring_edge), "Crystal not visible near the pine")
			world.step_towards(ring_edge)
			expect(world.target.is_equal_approx(pad), "Tapping the crystal's outer halo missed")
			advance(196)
			expect(sparks.get("prism-1", 0) == 5, "Crystal not collected after edge tap")
			expect(not world.pending, "A crystal tap opened an unintended question")
			await release()


func sky_routes() -> void:
	# All six geometry variants, both crossings, every ring and the centre
	# of the station behind them. A ring trip must be safe in free play too.
	var size := root.get_visible_rect().size
	var safe := Rect2(size * Vector2(.036, .131), size * Vector2(.928, .71))
	for id in 2:
		for leg in 3:
			prepare(id, leg, {"at_console": true, "free": true, "reduced": id == 1})
			for i in 2:
				world.interact()
				advance(80)
				expect(world.stage == i + 1, "Did not open the next bridge in exploration")
				var goal := world.geo.goals[i + 1] + Vector3.UP * 2.2
				var aim := world.cam.unproject_position(goal)
				world.step_towards(aim)
				expect(world.autopilot and not world.air_route, "Gold badge confused with a ring")
				for ring in world.geo.ring_lines[i]:
					var centre := world.cam.unproject_position(ring)
					world.step_towards(centre)
					expect(world.air_route, "Ring confused with a gold badge")
				travel()
				advance(96)
				expect(world.is_near, "Ring trip failed to offer Use station")
				expect(
					world.stage == i + 1 and not world.pending, "Exploration automatically solved a station"
				)
				if world.stage != i + 1:
					break
				var prize := world.cam.unproject_position(world.geo.secret_points[i + 1])
				expect(safe.has_point(prize), "Crystal outside the view after gliding at %s" % prize)
				for j in 3:
					expect(sparks.get("sky-%d-%d" % [i + 1, j], 0) == 1, "Winged spark not received")
			await release()


func send_key(code: Key, down: bool) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.pressed = down
	Input.parse_input_event(key)
	Input.flush_buffered_events()


func pad_button(code: JoyButton, down: bool) -> void:
	var button := InputEventJoypadButton.new()
	button.device = 2
	button.button_index = code
	button.pressed = down
	Input.parse_input_event(button)
	Input.flush_buffered_events()


func input_bindings() -> void:
	prepare(3, 0)
	send_key(KEY_F, true)
	send_key(KEY_F, false)
	advance(36)
	expect(world.relay.tossing == 0 and world.relay.age > .5, "F did not launch a catch")
	pad_button(JOY_BUTTON_Y, true)
	pad_button(JOY_BUTTON_Y, false)
	expect(world.relay.age < .1 and world.relay.catches == 0, "Pad did not volley")
	expect(world.last_tip.contains("Pass 2"), "Second pass not announced")
	advance(40)
	var toss := world.cam.unproject_position(world.relay.parcel.position)
	world.step_towards(toss)
	expect(world.relay.age < .1 and not world.autopilot, "Tap missed the flying parcel")
	advance(109)
	expect(world.relay.catches == 1, "Bit did not catch after a volley")
	expect(world.last_tip.contains("3 passes"), "No result after a volley")
	send_key(KEY_F, true)
	send_key(KEY_F, false)
	expect(world.relay.passes == 1, "A fresh catch carried over old passes")
	world.bark("Newer reward", 3.)
	advance(109)
	expect(world.last_tip == "Newer reward", "Catch hid a newer message")
	send_key(KEY_W, true)
	advance(40)
	send_key(KEY_W, false)
	expect(world.pilot.position.z < 2., "Physical W input did not move")
	send_key(KEY_SPACE, true)
	advance(36)
	expect(world.glide_down, "Space did not glide")
	send_key(KEY_SPACE, false)
	advance(138)
	send_key(KEY_E, true)
	send_key(KEY_E, false)
	travel()
	expect(world.pending, "E did not open the question")
	world.solve()
	pad_button(JOY_BUTTON_A, true)
	advance(36)
	expect(world.glide_down, "Pad jump did not open the glider")
	pad_button(JOY_BUTTON_A, false)
	pad_button(JOY_BUTTON_X, true)
	pad_button(JOY_BUTTON_X, false)
	travel()
	expect(world.pending, "Pad interact did not reach the next station")
	world.solve()
	world.set_jump_held(true)
	paused = true
	expect(not world.jump_held, "Touch input stayed latched on pause")
	paused = false
	await release()


func letter_over_station() -> void:
	prepare(6, 0, {"stage": 1})
	advance(450)
	expect(world.last_tip.contains("Bit a letter"), "Letter invitation omitted the recipient or toy")
	await release()
	# The toy is playable even before Bit introduces it.
	prepare(6, 0)
	world.step_towards(world.cam.unproject_position(world.relay.focus(0)))
	advance(80)
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	tap.position = world.cam.unproject_position(world.relay.parcel.position)
	advance(8)  # The finger lands a little behind the moving letter.
	var badge := world.cam.unproject_position(world.geo.goals[0] + Vector3.UP * 2.2)
	expect(
		not world.relay.touches_parcel(world.cam, badge, root.get_visible_rect().size.y),
		"The letter blocks the exposed gold paw"
	)
	world._unhandled_input(tap)
	expect(world.relay.passes == 2, "The gold station intercepted a pass")
	expect(not world.autopilot and not world.pointing, "Following a letter started a walk")
	advance(110)
	expect(world.relay.catches == 1 and not world.pending, "Playing catch opened a question")
	world.step_towards(tap.position)
	expect(world.autopilot and world.flyby, "The same tap should reach the station after the catch")
	await release()


func first_landing() -> void:
	prepare(0, 0)
	world.intro()
	var goals := ["bridge", "engine", "rocket"]
	var activities := ["pink heart", "Bit a comet", "sky mail"]
	for i in 3:
		advance(720 if i == 0 else 300)
		expect(world.last_tip.contains("gold paw") and world.last_tip.contains(goals[i]), "Lost the mission")
		expect(world.items.badges[i].is_visible_in_tree(), "Missing gold paw")
		for later in range(i + 1, 3):
			expect(not world.items.markers[later].visible, "Future station shown before its bridge")
		advance(150)
		expect(world.last_tip.contains(activities[i]), "Missing invitation to " + activities[i])
		advance(330)
		expect(world.last_tip.contains("gold paw"), "Invitation did not return to the route")
		expect(questions == i and world.stage == i, "Idle hint changed progress")
		world.interact()
		travel()
		expect(world.pending, "Guide me failed after an invitation")
		world.solve()
		expect(goals[i] in world.last_tip.to_lower(), "Missing result of the gold paw puzzle")
	await release()
	prepare(0, 0, {"free": true})
	world.intro()
	expect(not world.last_tip.contains("puzzle"), "Free exploration promised a puzzle")
	await release()


func approach_on_foot() -> void:
	prepare(4, 0)
	var place := world.landmarks.prop_rows[0].position
	world._walk_to(place)
	travel()
	expect(world.relay.catches == 1, "Walking over to the toy should start one catch")
	expect(not world.pending and world.stage == 0 and questions == 0, "Looking at a toy opens a puzzle")
	await release()


func skygrove() -> void:
	for i in 3:
		prepare(0, 0, {"stage": i})
		var centre := world.geo.centres[i]
		expect(world.clamp_safe(centre + Vector3.RIGHT * 18.).x > centre.x + 13., "East edge closed")
		expect(world.clamp_safe(centre + Vector3.LEFT * 18.).x < centre.x - 13., "West edge closed")
		for j in 3:
			var code := "grove-%d-%d" % [i, j]
			world.pilot.position = centre + Vector3(0, 0, 5.1)
			world.follow(0., true)
			advance(48)
			var target: Vector3 = world.items.pickups[code].node.global_position
			var tap := world.cam.unproject_position(target)
			expect(root.get_visible_rect().has_point(tap), "Spark outside the view")
			world.step_towards(tap)
			advance(350)
			expect(sparks.get(code, 0) == 1, "Missed a clearing spark")
			clear_view()
		events.clear()
		world.step_towards(world.cam.unproject_position(world.geo.clearings[i]))
		advance(80)
		expect(world.clearing == i, "Clearing is not reachable")
		if i == 1:
			expect(world.vertical == 0., "Walking through the mushrooms forced a jump")
			world.jump()
			advance(24)
			expect(world.body_y > 3. and "spring" in events, "The mushroom ring did not boost a jump")
			advance(90)
		else:
			var cue := "land" if i == 0 else "secret"
			expect(events.count(cue) == 1, "The clearing should respond once per visit")
		expect(not world.pending and not questions, "Exploring started a puzzle")
		world.guide()
		travel()
		expect(world.pending and questions == 1, "Could not return from a clearing")
		await release()
	prepare(0, 2, {"stage": 1})
	advance(40)
	world.step_towards(world.cam.unproject_position(world.geo.clearings[1]))
	advance(350)
	expect(world.clearing == 1, "A nearby glide ring intercepted a tap on the mushrooms")
	await release()
	prepare(0, 0, {"collected": ["grove-0-1"]})
	expect(not world.items.pickups.has("grove-0-1"), "A collected clearing spark returned")
	await release()


func navigation() -> void:
	# Exercise every edge of both mirrored layouts. Route geometry depends on
	# the leg and mirror sign, so these two locations cover all six shapes.
	for id in 2:
		for leg in 3:
			prepare(id, leg, {"stage": 2})
			for station in 3:
				world.stage = station
				for start in station + 1:
					for sample in 24:
						var angle := TAU * sample / 24.
						var edge := Vector3(cos(angle), 0, sin(angle)) * 9.62 * world.geo.lawn_scale
						var p := world.geo.centres[start] + edge
						world.pilot.position = p
						world.vertical = 0.
						world.body_y = 0.
						world.surface_y = .012
						world.pending = false
						world.is_near = false
						world.guide()
						for tick in TIMEOUT:
							world.process_move(DT, Vector2.ZERO, false)
							if world.pending:
								break
						expect(world.pending, "Guide could not recover from the edge at %s" % p)
			await release()


func exercise() -> void:
	await skygrove()
	await first_landing()
	await input_bindings()
	await letter_over_station()
	await approach_on_foot()
	await bonus_trip()
	await sky_routes()
	await walk_legs()
	await exploration()
	await navigation()
	for station in 3:
		prepare(4, station, {"stage": station, "at_console": true})
		expect(world.is_near, "Did not resume at the console")
		for i in station:
			expect(world.landmarks.elapsed[i] == 1., "Earlier station lost power")
		expect(world.landmarks.elapsed[station] == 0., "Upcoming machine already active")
		world.open()
		expect(world.pending and questions == 1, "Resumed question did not open")
		world.solve()
		expect(world.stage == station + 1, "Resumed question did not advance")
		await release()
	print("Island traversal across all 54 routes, %d checks, %d failures." % [checks, failures])
	quit(1 if failures else 0)
