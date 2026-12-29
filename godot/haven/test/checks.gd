extends SceneTree
## Deterministic play, drawing, persistence and project checks.
## From the Godot directory run godot --headless --script res://haven/test/checks.gd

const Village = preload("res://haven/haven.tscn")
const Haven = preload("res://haven/haven.gd")
const Plot = preload("res://haven/settlement.gd")
const UI = preload("res://ui/kit.gd")
const Friend = preload("res://world/companion.gd")
const BRICK := ["brick", 0, 0]
const P := Vector3i.ZERO
const Y := Vector3i.UP
const U := Plot.SIDE
const TICK := 1. / 60.
const COUNTS := {
	"walk": 6, "party": 12, "twins": 6, "gate": 7, "mirror": 6, "steps": 10, "picnic": 12, "dance": 9
}

var errors := 0
var checks := 0
var w: Haven
var spoken: Array[int] = []
var lessons: Array[String] = []
var saves: Array[Dictionary] = []
var prizes: Array[int] = []
var shots := ""


func _initialize() -> void:
	go.call_deferred()


func check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		printerr("CHECK ", checks, " FAILED   ", detail)
		errors += 1


func encoded(data: Dictionary) -> Dictionary:
	return JSON.parse_string(JSON.stringify(data))


func transactions() -> void:
	var model := Plot.new()
	model.read(
		{
			"current": false,
			"dark": [],
			"earned": [null, 23, "party", "party", "unknown"],
			"plots":
			{
				"home":
				{
					"cells":
					[
						[0, 0, 0, BRICK],
						[10, 1, 1, BRICK],
						[0., 1.2, 0., BRICK],
						[0, 2, 0, [false, 0, 0]],
						[1, 1, 2, ["brick", 4, -1]],
						[]
					],
					"undo": [[[0, 0, 0, [], BRICK]], "unknown", []],
					"redo": false
				}
			}
		}
	)
	check(model.cells == {P: BRICK} and model.earned == ["party"], "Only valid records loaded")
	check(model.history(false) and model.cells.is_empty(), "History survives partial damage")
	model.read(encoded(model.snapshot()))
	check(model.cells.is_empty() and model.history(true), "An emptied village stays empty after reload")
	var saved := model.snapshot()
	for z in 6:
		model.brush(Vector3i(0, 0, z), ["pond", 2, 3])
	check(model.close_stroke() and model.brushes.size() == 2, "Drag grouped into one transaction")
	check(model.history(false) and model.cells == {P: BRICK}, "Undo the entire stroke in one go")
	check(model.history(true) and model.cells.size() == 6, "Recover the entire stroke")
	check(model.history(false) and not model.close_stroke(), "No empty transactions")
	model.brush(P, ["gate", 3, 1])
	model.close_stroke()
	check(not model.history(true), "Changing an undone plot clears redo for that plot")
	check(
		saved.plots.home.cells[0][3] == BRICK and saved.plots.home.undo.size() == 1,
		"Snapshot stays independent"
	)
	for i in 55:
		model.brush(P, ["path", i % 6, 0])
		model.close_stroke()
	for i in Plot.HISTORY:
		model.history(false)
	check(not model.history(false) and model.future.size() == Plot.HISTORY, "Bounded history")
	model.read(encoded(model.snapshot()))
	for i in Plot.HISTORY:
		model.history(true)
	check(model.cells[P] == ["path", 0, 0], "Redo history loads in order")
	check(not model.brush(Vector3i(0, 6, 0), BRICK), "No layer above six")
	check(not model.brush(Vector3i(0, 2, 6), BRICK), "No building off the island")
	model.brush(P, ["roof", 1, 3])
	model.brush(Y, ["cottage", 3, 2])
	model.close_stroke()
	check(
		model.invite("flurry", P) and not model.invite("unknown", P), "A friend can move into a custom house"
	)
	check(model.invite("sprig", Y) and model.invite("sprig", P), "A friend can move house")
	check(not model.housed("flurry") and model.who_lives_at(Y) == "", "One place per friend")
	model.brush(P, [])
	model.close_stroke()
	check(not model.housed("sprig"), "Removing a house removes its sign")
	model.read(encoded(model.snapshot()))
	check(
		model.history(false) and model.who_lives_at(P) == "sprig", "Undo restores the room and its resident"
	)


func curricula() -> void:
	var model := Plot.new()
	model.read({})
	var original := model.cells.duplicate(true)
	check(model.plans.size() == COUNTS.size(), "Complete set of play requests")
	for key: String in COUNTS:
		model.visit(key)
		var plan := model.plan()
		check(plan.targets.size() == COUNTS[key] and not model.recognise(), key + " seeded and unfinished")
		for at in plan.targets:
			model.brush(at, plan.piece(at))
		model.close_stroke()
		check(plan.missing(model.cells).is_empty(), key + " target model satisfies its rules")
		for at in plan.clear_cells:
			model.brush(at, BRICK)
			check(not model.recognise(), key + " required space is clear")
			model.brush(at, [])
		for at in plan.targets:
			var piece := plan.piece(at)
			piece[1] = (piece[1] + 1) % 6
			model.brush(at, piece)
			check(plan.missing(model.cells).is_empty() == (plan.targets[at][1] < 0), key + " colours")
			model.brush(at, plan.piece(at))
		check(model.recognise() and not model.recognise(), key + " awards once")
		model.history(false)
		model.read(encoded(model.snapshot()))
		check(
			model.current == key and model.history(true) and not model.recognise(), key + " cannot earn twice"
		)
	model.visit("home")
	check(model.cells == original and model.earned.size() == 8, "The home plot was preserved")


func mount(config: Dictionary) -> void:
	w = Village.instantiate()
	w.configure(config)
	w.speech.connect(func(cue: int) -> void: spoken.append(cue))
	w.narrated.connect(func(key: String) -> void: lessons.append(key))
	w.changed.connect(func(data: Dictionary) -> void: saves.append(data))
	w.reward.connect(func(amount: int) -> void: prizes.append(amount))
	root.add_child(w)
	await process_frame
	w.set_process(false)
	w.set_physics_process(false)


func tick(frames := 1) -> void:
	for i in frames:
		w._physics_process(TICK)
		w._process(TICK)
		w.hud._process(TICK)


func snap(name: String) -> void:
	if shots.is_empty():
		return
	for i in 3:
		await process_frame
	root.get_texture().get_image().save_png(shots.path_join("haven-" + name + ".png"))


func mouse(point: Vector2, down: bool) -> void:
	var action := InputEventMouseButton.new()
	action.position = point
	action.global_position = point
	action.button_index = MOUSE_BUTTON_LEFT
	action.pressed = down
	root.push_input(action, true)


func tap(point: Vector2) -> void:
	mouse(point, true)
	mouse(point, false)
	tick(2)


func key(code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		root.push_input(event, true)
	tick(2)


func touch(point: Vector2, destination := Vector2.ZERO) -> void:
	for down: bool in [true, false]:
		if not down and destination != Vector2.ZERO:
			var motion := InputEventScreenDrag.new()
			motion.index = 0
			motion.position = root.get_final_transform() * destination
			motion.relative = motion.position - root.get_final_transform() * point
			motion.window_id = root.get_window_id()
			Input.parse_input_event(motion)
			Input.flush_buffered_events()
			await process_frame
			point = destination
		var event := InputEventScreenTouch.new()
		event.position = root.get_final_transform() * point
		event.index = 0
		event.window_id = root.get_window_id()
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await process_frame
	tick(2)


func controller(code: JoyButton) -> void:
	for down: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = code
		event.pressed = down
		root.push_input(event, true)
	tick(2)


func spot(cell: Vector3i, above := 0.) -> Vector2:
	return w.lens.unproject_position(Plot.point(cell) + Vector3.UP * above)


func drag(start: Vector2, end: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = end
	motion.global_position = end
	motion.relative = end - start
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(motion, true)
	tick()


func tray() -> void:
	tap(Vector2(102, 825))
	var cottage := w.hud.pickers[1].get_global_rect().get_center()
	var target := Vector3i(2, 0, 0)
	var end := spot(target)
	var before := saves.size()
	mouse(cottage, true)
	drag(cottage, Vector2(341, 520))
	check(w.hud.held_piece.visible, "A lifted cottage follows the pointer outside the grid")
	drag(Vector2(341, 520), end)
	check(w.district.preview.visible and w.district.focus == target, "A dragged cottage snaps to its site")
	check(not w.plot.cells.has(target) and w.value()[0] == "cottage", "Preview is not built until release")
	await snap("carry")
	mouse(end, false)
	tick(2)
	check(w.district.dropping == null, "Gentle motion places the cottage without a bounce")
	check(w.plot.cells.get(target) == ["cottage", 3, 0], "Drop cottage directly from Homes")
	check(saves.size() == before + 1 and not w.hud.held_piece.visible, "One drop makes one saved edit")
	key(KEY_Z)
	tap(Vector2(1352, 731))
	tap(Vector2(1343, 810))
	mouse(cottage, true)
	drag(cottage, end)
	key(KEY_ESCAPE)
	mouse(end, false)
	check(not w.plot.cells.has(target), "Cancel a drag without dropping")
	mouse(cottage, true)
	drag(cottage, end)
	mouse(end, false)
	check(w.plot.cells.get(target) == ["cottage", 2, 1], "Drags preserve the chosen paint and turn")
	key(KEY_Z)
	mouse(cottage, true)
	drag(cottage, end)
	mouse(Vector2(302, 162), false)
	check(not w.plot.cells.has(target) and not w.carried, "Release outside the meadow cancels placement")
	var mill := w.hud.pickers[5].get_global_rect().get_center()
	mouse(mill, true)
	drag(mill, end)
	mouse(end, false)
	check(not w.plot.cells.has(target) and "45" in w.hud.current_notice, "Locked pieces explain their price")
	await touch(cottage, end)
	check(w.plot.cells.get(target) == ["cottage", 2, 1], "Screen drag places the painted cottage")
	key(KEY_Z)
	tap(Vector2(112, 741))


func build() -> void:
	check(w.hud.modal == "welcome" and spoken == [62], "New player hears the village welcome")
	await snap("welcome")
	tap(Vector2(1430, 64))
	tap(Vector2(1333, 733))
	check(spoken == [62, 62, 0] and w.hud.modal == "" and saves.size() == 1, "Replay voice, start, save")
	await snap("start")
	await tray()
	tap(Vector2(269, 819))
	tap(Vector2(1112, 793))
	check(
		w.hud.choice == 18 and w.hud.coins == 0 and "160" in w.hud.current_notice,
		"Locked ride shows the milestone, free spring remains available"
	)
	tap(Vector2(112, 741))
	check(w.hud.choice == 0, "Build tab restores bricks")
	await touch(spot(Vector3i(2, 0, 0)))
	check(w.plot.cells.has(Vector3i(2, 0, 0)), "Emulated screen touch builds a block")
	if w.plot.cells.has(Vector3i(2, 0, 0)):
		await touch(Vector2(75, 168))
		check(not w.plot.cells.has(Vector3i(2, 0, 0)), "Touch toolbar undo")
	var base := spot(P)
	tap(base)
	check(w.plot.cells.has(P), "Tap meadow to place")
	tap(spot(Y))
	check(w.plot.cells.has(Y), "Tap top face for a stack")
	tap(Vector2(100, 251))
	tap(spot(Y * 2))
	check(not w.plot.cells.has(Y) and w.plot.cells.has(P), "Erase top only")
	tap(Vector2(71, 165))
	check(w.plot.cells.has(Y), "Undo erasing a block")
	tap(Vector2(175, 168))
	check(not w.plot.cells.has(Y), "Redo erasing a block")
	key(KEY_ESCAPE)
	check(not w.hud.erase, "Escape puts away eraser")
	tap(Vector2(693, 788))
	tap(Vector2(1352, 731))
	tap(Vector2(1343, 810))
	check(w.value() == ["path", 2, 1], "Select, paint and turn")
	var start := spot(Vector3i(-2, 0, 2))
	var end := spot(Vector3i(2, 0, 2))
	var count := saves.size()
	mouse(start, true)
	var drag := InputEventMouseMotion.new()
	drag.position = end
	drag.relative = end - start
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(drag, true)
	mouse(end, false)
	for x in range(-2, 3):
		check(w.plot.cells.get(Vector3i(x, 0, 2)) == ["path", 2, 1], "Continuous paint at column " + str(x))
	check(saves.size() == count + 1, "One saved transaction per stroke")
	controller(JOY_BUTTON_Y)
	check(not w.plot.cells.has(Vector3i(1, 0, 2)), "Controller undo reverses full stroke")
	key(KEY_Y)
	check(w.plot.cells.has(Vector3i(1, 0, 2)), "Keyboard redo restores full stroke")
	for i in 4:
		key(KEY_E)
		check(w.lens.side == (i + 1) % 4, "Camera turns one side")
		var sample := Vector3i(Vector3(1, 0, 1).rotated(Vector3.UP, w.lens.side * PI * .5).round())
		tap(spot(sample))
		check(w.plot.cells.has(sample), "First visible cell at rotation " + str(i))
		key(KEY_Z)
	tap(Vector2(165, 412))
	tap(Vector2(165, 412))
	tap(Vector2(165, 412))
	var span := Vector3i(2, 2, -1)
	tap(spot(span))
	check(w.plot.cells.has(span), "Build on the chosen layer above empty air")
	tap(Vector2(119, 350))
	check(w.hud.level == -1, "Return to auto stack")
	key(KEY_A)
	var moved := w.cursor
	controller(JOY_BUTTON_X)
	check(w.plot.cells.has(Vector3i(moved.x, 0, moved.z)), "Controller builds at keyboard cursor")
	tap(Vector2(1249, 55))
	check(w.plot.dark and w.meadow.night == 1., "Reduced motion reaches night without flashing")
	await snap("built")
	tap(Vector2(1333, 52))
	check(w.hud.modal == "help" and not w.district.visible, "Help pauses rendering underneath")
	var before := w.plot.cells.size()
	tap(spot(P))
	check(before == w.plot.cells.size(), "Cannot paint through help")
	key(KEY_ESCAPE)
	check(w.hud.modal == "" and w.district.visible, "Close help")
	tap(Vector2(1249, 55))


func projects() -> void:
	var original := w.plot.cells.duplicate(true)
	tap(Vector2(480, 53))
	check(w.hud.modal == "projects", "Project shelf opens")
	await snap("projects")
	tap(Vector2(1347, 321))
	check(w.plot.current == "gate", "Pick Moon gate")
	check(lessons.back() == "haven-gate", "Moon gate instructions")
	tap(Vector2(1428, 573))
	check(w.district.revealed and w.hud.toast.visible, "Hint reveals model")
	check(lessons.back() == "haven-gate-help", "Moon gate hint")
	tap(Vector2(1428, 623))
	check(w.plot.cells.size() == 3, "A single demonstrated move")
	await snap("guide")
	for at in w.plot.plan().missing(w.plot.cells):
		tap(spot(at, .09))
	check(
		prizes == [10] and w.plot.plan().missing(w.plot.cells).is_empty(),
		"Solve raised arch using the on-screen markers"
	)
	await snap("gate")
	key(KEY_Z)
	key(KEY_Y)
	check(prizes == [10], "Redo keeps one award")
	key(KEY_Z)
	# The bridge spans empty air. Clicking a controller button should use
	# the marked layer and leave the opening clear.
	key(KEY_A)
	key(KEY_D)
	controller(JOY_BUTTON_X)
	check(w.plot.cells.has(Y * 2) and not w.plot.cells.has(P), "Controller respects a raised guide")
	tap(Vector2(1463, 59))
	check(w.hud.visiting, "Visit the finished project")
	check(spot(Y * 3).y > 112., "The whole gate fits below the HUD")
	await snap("visit")
	var people := w.visitors
	people.target = Vector3(0, 0, -4.)
	people.walking_to = true
	tick(200)
	check(people.pilot.position.z < -3.4 and people.pilot.position.y < .001, "Pip fits through the opening")
	key(KEY_ESCAPE)
	tap(Vector2(490, 55))
	tap(Vector2(1421, 56))
	check(w.plot.current == "home" and w.plot.cells == original, "Return to saved village from a project")
	w.control("project", 0)
	check(w.hud.book.style == [2, 0, 0], "A selected path previews its actual paint")
	w.control("tone", 3)
	var next := Vector3i(-1, 0, 0)
	tap(spot(next))
	check("first pair" in w.hud.current_notice, "A wrong tile points back to the pattern")
	check(lessons.back() == "haven-walk-help", "Hear the colour pattern")
	tap(Vector2(1228, 740))
	tap(spot(next, .151 * U))
	check(
		w.plot.cells[next] == ["path", 0, 0] and not w.hud.toast.visible,
		"Repaint directly to correct the tile"
	)
	for i in 8:
		var before := lessons.size()
		w.control("project", i)
		var plan := w.plot.plan()
		if plan.missing(w.plot.cells).is_empty():
			check(lessons.size() == before, "A completed project skips the instructions")
		else:
			check(lessons.back() == "haven-" + plan.key, "Speak " + plan.title)
			w.control("hint")
			check(lessons.back() == "haven-" + plan.key + "-help", "Speak the model for " + plan.title)
		for j in 17:
			if plan.missing(w.plot.cells).is_empty():
				break
			w.control("example")
		check(plan.missing(w.plot.cells).is_empty(), plan.title + " always has an available next move")
		await process_frame
	check(
		w.hud.coins == 80 and prizes.size() == 8 and w.plot.earned.size() == 8,
		"All eight projects complete and awarded once"
	)
	check(w.meadow.dock_lights == 8, "The dock records all eight completed projects")
	for recording in lessons:
		check(ResourceLoader.exists("res://assets/audio/lessons/%s.mp3" % recording), recording)
	w.control("project", 0)
	check(w.value() == ["path", 2, 0], "A completed path reopens with its matching tool")
	w.control("project", -1)
	w.control("group", 2)
	w.control("slot", 5)
	check(w.hud.choice == 17 and w.hud.coins == 80, "Mill milestone reached with no spending")
	w.control("group", 3)
	w.control("slot", 3)
	check(w.hud.choice == 21, "Rocket unlocked")
	w.control("slot", 4)
	check(w.hud.choice == 21 and w.hud.coins == 80, "Next milestone keeps current toy")


func excursion(with_friends: bool) -> void:
	var people := w.visitors
	w.control("mode")

	tick(90)
	var origin := people.pilot.position
	key(KEY_SPACE)
	tick(20)
	check(people.pilot.position.y > origin.y + 1., "Jump boots lift Pip")
	tick(120)
	tap(Vector2(799, 816))
	check(people.fetch == people.Fetch.AIM, "Fetch button invites a throw")
	tap(spot(Vector3i(-2, 0, -2)))
	check(people.fetch == people.Fetch.FLY, "Throw from a meadow tap")
	if with_friends:
		check(people.runner == people.lead, "Chosen companion leads the game")
	else:
		check(people.runner == people.pilot.bit, "Before rescue Bit can play")
	tick(480)
	check(people.fetch == people.Fetch.POCKET and not people.ball.visible, "Ball returns to Pip")
	if with_friends:
		tap(w.lens.unproject_position(people.lead.position))
		check(people.hello > 0. and people.greeter == people.lead, "Greet a nearby friend")
	tap(Vector2(1008, 814))
	check(people.dance > 0., "Dance with the crew")
	check(people.routine.style == people.Choreography.Move.SHUFFLE, "Free play starts with the moon shuffle")
	tick(70)
	await snap("friends" if with_friends else "bit")
	w.control("mode")


func dances(still: bool) -> void:
	var people := w.visitors
	var routine := people.routine
	w.control("project", 1)
	w.control("mode")
	tick(61)
	check(routine.lights.size() == 3 and routine.lit == 0, "Party lights wait for a dance")
	check(w.hud.studio.visible and w.hud.replay.disabled, "Studio waits for Pip’s first move")
	var messages: Array[String] = []
	for move in 4:
		if move == 1:
			key(KEY_B)
		else:
			tap(Vector2(1008, 814))
		tick(18)
		check(routine.style == move, "Party floor offers move %d" % move)
		check(not messages.has(w.hud.current_notice), "Each dance has a new call")
		messages.append(w.hud.current_notice)
		if move == 0:
			check(routine.lit == (3 if still else 1), "First row appears immediately")
			tick(76)
			check(routine.lit == (3 if still else 2), "Two rows of four")
			tick(74)
			check(routine.lit == 3 and "12 lights" in w.hud.prompt.text, "Three rows of four")
		if not still:
			await snap("move%d" % move)
	tick(310)
	check(people.dance == 0. and not routine.halo.visible, "Dancing fades to idle")
	check(absf(people.pilot.torso.position.x) < .001, "Pip comes back to the middle")
	var pattern := [3, 0, 3, 1]
	for move in pattern:
		tap(w.hud.dance_keys[move].get_global_rect().get_center())
		check(routine.style == move, "A named move starts instantly")
	check(
		not w.hud.replay.disabled and routine.moves == pattern, "The last four moves are available to replay"
	)
	tap(w.hud.replay.get_global_rect().get_center())
	for slot in 4:
		if slot:
			tick(72)
		else:
			tick(17)
		check(routine.style == pattern[slot] and w.hud.on_beat == slot, "Move %d plays in order" % slot)
		if slot == 2 and not still:
			await snap("replay")
	tick(80)
	check(w.hud.on_beat == -1 and not routine.replaying, "Replay ends without changing the order")
	w.control("project", 7)
	w.control("mode")
	tick(51)
	key(KEY_B)
	tick(95)
	check(routine.style == people.Choreography.Move.SPIN, "Star dance has its own move")
	check(routine.moves == [2], "Star dance starts a fresh sequence")
	check(routine.lit == 2 and "5 blue and 4 pink" in w.hud.prompt.text, "Checkerboard counts by colour")
	if not still:
		await snap("checker")
	w.control("mode")
	check(routine.lights.is_empty() and not routine.halo.visible, "No party effect obscures the builder")
	w.control("project", -1)


func trails() -> void:
	var people := w.visitors
	var trail := people.trail
	var totals := [6, 0, 2, 3, 3, 4, 4, 0]
	var hue := w.plot.dark
	var paid := prizes.size()
	for i in [0, 2, 3, 4, 5, 6]:
		w.control("project", i)
		if i == 6 and not w.plot.dark:
			w.control("light")
		w.control("mode")
		tick(54)
		var title := w.plot.plan().title
		check(trail.spots.size() == totals[i] and trail.count == 0, title + " has the right number of stars")
		check(w.hud.trail.visible, title + " has a guide")
		for side in 4:
			for marker in trail.stars:
				var pos := w.lens.unproject_position(marker.position)
				check(
					Rect2(261, 128, 1104, 622).has_point(pos),
					title + " star clear of controls at " + str(pos)
				)
			w.control("orbit", 1)
			tick(54)
		await snap(trail.key + "-trail")
		for launch in totals[i]:
			if trail.finished():
				break
			var current := trail.count
			var next := trail.next_index()
			if next < 0:
				break
			if launch == 0 and i in [0, 3]:
				tap(w.lens.unproject_position(trail.stars[next].position))
			elif launch % 2:
				key(KEY_G)
			else:
				tap(w.hud.lead.get_global_rect().get_center())
			check(people.walking_to, title + " responds to the star or guide")
			for j in 34:
				tick(12)
				if not people.walking_to and people.grounded:
					break
			check(
				trail.count > current,
				title + " reaches star %d at %s from %s" % [next, trail.spots[next], people.pilot.position]
			)
			if trail.count <= current:
				break
		tick(29)
		check(trail.finished() and trail.finale.visible, title + " reveals its surprise")
		check(w.hud.lead.accessibility_name == "Again", title + " offers a replay")
		for prize in trail.prizes:
			check(prize.visible, title + " reveals each part")
		await snap(trail.key + "-lit")
		tap(w.hud.lead.get_global_rect().get_center())
		check(trail.count == 0 and not trail.finale.visible, title + " restarts the trail")
		w.control("mode")
		check(trail.spots.is_empty(), title + " clears the trail in build mode")
		await process_frame
	if w.plot.dark != hue:
		w.control("light")
	w.control("project", -1)
	check(prizes.size() == paid, "Optional walks leave currency alone")


func residents(with_friends: bool) -> void:
	var at := Vector3i(1, 0, 0)
	w.control("group", 2)
	w.control("slot", 1)
	tap(spot(at))
	check(w.plot.house_at(at), "Build a home")
	key(KEY_V)
	tick(74)
	var point := spot(at, 1.)
	tap(point)
	check(w.hud.modal == "house", "Tap a home in the 3D world")
	if w.hud.modal != "house":
		key(KEY_V)
		return
	var index := 2 if with_friends else 1
	var id := "sprig" if with_friends else "bit"
	await snap("house-full" if with_friends else "house")
	tap(w.hud.guest_cards[index].get_global_rect().get_center())
	check(w.plot.who_lives_at(at) == id and w.district.plaques.has(at), "Choose " + id + " and hang a sign")
	tick(185)
	await snap("move-friend" if with_friends else "move-bit")
	key(KEY_V)
	var restored := Plot.new()
	restored.read(encoded(saves.back()))
	check(restored.who_lives_at(at) == id, "Saved home has a resident")
	restored.visit("party")
	check(restored.homes.is_empty(), "Residents belong to this island only")
	restored.visit("home")
	check(restored.who_lives_at(at) == id, "Resident reappears after a project")


func dense() -> void:
	var before := Time.get_ticks_msec()
	var model := w.plot
	w.control("group", 3)
	w.control("slot", 3)
	w.stroke_at(Vector3i(2, 0, 0))
	w.end_stroke()
	var stamp := w.district.dropping
	var origin := Plot.point(Vector3i(2, 0, 0))
	check(stamp != null and stamp.position.y > origin.y, "New rocket drops into position")
	tick(23)
	check(stamp and stamp.position == origin and stamp.scale == Vector3.ONE, "Rocket settles on the tile")
	w.control("undo")
	for y in Plot.LEVELS:
		for x in range(-5, 6):
			for z in range(-5, 6):
				model.brush(Vector3i(x, y, z), ["brick", posmod(x + z + y, 6), 0])
		w.end_stroke()
		await process_frame
	check(model.cells.size() == 726, "All six layers can be filled")
	check(
		not Plot.valid(model.site(P, -1, false, "brick")),
		"At the ceiling a new brick cannot overwrite anything"
	)
	check(w.district.solids.get_child_count() < 9, "Shared batches for a full plot")
	var saved := Plot.new()
	saved.read(encoded(saves.back()))
	check(saved.cells == model.cells, "All cells survive a JSON round trip")
	controller(JOY_BUTTON_RIGHT_STICK)
	tick(40)
	check(
		w.hud.visiting and w.visitors.pilot.position.y >= Plot.LEVELS * U - .03,
		"Visit stands above a full plot"
	)
	controller(JOY_BUTTON_LEFT_STICK)
	tick(20)
	check(w.visitors.pilot.position.y > Plot.LEVELS * U + 1., "Controller jump")
	tick(120)
	controller(JOY_BUTTON_RIGHT_STICK)
	for turn in 6:
		w.control("undo")
		await process_frame
	check(w.plot.cells.size() < 80, "Repeated undo restores the village")
	for x in range(-5, 6):
		for z in range(-5, 6):
			w.plot.brush(Vector3i(x, 0, z), ["rocket", 4, 1])
	w.end_stroke()
	check(w.district.animated.size() == 36, "Bounded number of moving toys")
	await process_frame
	w.control("undo")
	check(w.district.animated.is_empty(), "Moving parts leave with the toys")
	print("Dense construction exercise took ", Time.get_ticks_msec() - before, " ms including scene frames")


func go() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		shots = args[0]
	UI.reduced = true
	transactions()
	curricula()
	await mount({"can_hear": true, "reduced": true, "assist": true})
	await build()
	await projects()
	await dances(true)
	await excursion(false)
	await residents(false)
	var saved := saves.back() as Dictionary
	var first := w.plot.cells.duplicate(true)
	w.queue_free()
	await process_frame
	spoken.clear()
	UI.reduced = false
	await mount({"data": encoded(saved), "sparks": 80, "assist": false, "outfit": {"tone": 3, "hat": 4}})
	check(w.visitors.pilot.hat.get_child_count() > 0, "Pip wears the selected hat on the island")
	await dances(false)
	await trails()
	w.queue_free()
	await process_frame
	await mount(
		{
			"data": encoded(saved),
			"friends": Friend.IDS,
			"selected_friend": "luna",
			"sparks": 80,
			"can_hear": false,
			"assist": false
		}
	)
	check(
		w.hud.modal == "" and spoken.is_empty() and w.plot.cells == first,
		"Continue without repeating the welcome"
	)
	check(w.plot.brushes.size() > 0 and w.plot.earned.size() == 8, "Resume edit history and awards")
	await excursion(true)
	await residents(true)
	await dense()
	w.queue_free()
	await process_frame
	print("Star Haven checked ", checks, " outcomes with ", errors, " failures.")
	quit(1 if errors else 0)
