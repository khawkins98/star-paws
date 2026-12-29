extends SceneTree
## Run headless for the model and key tests, then on a display to include touch emulation.

const Bench = preload("res://workbench/workbench.gd")

var bench := Bench.new()
var failures := 0
var checks := 0
var events: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAILED: ", label)


func _run() -> void:
	root.size = Vector2i(1600, 900)
	bench.position = Vector2(100, 200)
	bench.configure("blocks", true)
	bench.sound.connect(_sound)
	root.add_child(bench)
	await process_frame
	await process_frame
	for tool in Bench.TOOLS:
		bench.configure(tool, true)
		await process_frame
		_verify_controls(tool)
		# Undo must return the entire model to its previous value in one gesture.
		var old := bench.current.state.duplicate(true)
		_tap("reset")
		_check(bench.current.history.size() == 1, "%s reset commits once" % tool)
		_tap("undo")
		_check(
			bench.current.state == old and bench.current.history.is_empty(), "%s reset is reversible" % tool
		)
		if tool == "blocks":
			_blocks()
		elif tool == "coins":
			_coins()
		elif tool == "clock":
			_clock()
		elif tool == "fractions":
			_fractions()
		elif tool == "groups":
			_groups()
		elif tool == "line":
			_line()
		await process_frame
	bench.configure("blocks", false)
	await process_frame
	_keyboard()
	if DisplayServer.get_name() != "headless":
		await _touch()
	for event in ["click", "place", "undo", "clear", "trade"]:
		_check(events.has(event), "sound event " + event)
	print("Workbench checks: ", checks, ", failures: ", failures)
	quit(1 if failures else 0)


func _verify_controls(tool: String) -> void:
	_check(bench.size == Vector2(1400, 528), tool + " correct size")
	bench.focus_first()
	_check(bench.current.spots[bench.current.first].has_focus(), tool + " receives keyboard focus")
	for id in bench.current.spots:
		var b: BaseButton = bench.current.spots[id]
		if not b.visible:
			continue
		_check(not b.accessibility_name.is_empty(), tool + " label for " + id)
		_check(b.size.x >= 44 and b.size.y >= 44, tool + " target " + id)
		_check(Rect2(Vector2.ZERO, bench.size).encloses(b.get_rect()), tool + " bounds for " + id)
	# Count controls reachable by arrows alone from the default, excluding pointer-only faces.
	var queue: Array[Control] = [bench.current.spots[bench.current.first]]
	var visited: Array[Control] = []
	while queue:
		var c: Control = queue.pop_back()
		visited.append(c)
		for side in [SIDE_BOTTOM, SIDE_TOP, SIDE_LEFT, SIDE_RIGHT]:
			var neighbor := c.find_valid_focus_neighbor(side)
			if neighbor and not visited.has(neighbor) and not queue.has(neighbor):
				queue.append(neighbor)
	for child in bench.current.spots.values():
		if child.visible and child.focus_mode == Control.FOCUS_ALL:
			_check(visited.has(child), "%s D-pad reaches %s" % [tool, child.name])


func _sound(event: String) -> void:
	events.append(event)


func _centre(id: String) -> Vector2:
	return bench.current.area(id).get_center()


func _pointer(local: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	event.position = local + bench.position
	event.global_position = event.position
	root.push_input(event, true)


func _drag(source: Vector2, trail: Array[Vector2]) -> void:
	_pointer(source, true)
	var last := source
	for to in trail:
		var move := InputEventMouseMotion.new()
		move.button_mask = MOUSE_BUTTON_MASK_LEFT
		move.position = to + bench.position
		move.global_position = move.position
		move.relative = to - last
		last = to
		root.push_input(move, true)
	_pointer(last, false)


func _tap(id: String) -> void:
	_pointer(_centre(id), true)
	_pointer(_centre(id), false)


func _blocks() -> void:
	_drag(_centre("pile2"), [_centre("pile1")])
	_check(bench.current.state.digits == [1, 3, 0], "drag trades ten ones into a ten")
	_tap("swap1")
	_check(bench.current.state.digits == [1, 2, 10], "break ten into ones")
	_tap("swap3")
	_check(bench.current.state.digits == [0, 12, 10], "break hundred into tens")
	_tap("swap2")
	_check(bench.current.state.digits == [1, 2, 10], "ten tens make a hundred")
	_tap("reset")
	_drag(_centre("more2"), [_centre("pile2")])
	_tap("more0")
	_tap("less1")
	_check(bench.current.state.digits == [1, 0, 1], "empty trays cannot go negative")
	_tap("swap0")
	_check(bench.current.state.digits == [1, 0, 1], "short swap keeps every block")
	_tap("undo")
	_check(bench.current.state.digits == [0, 0, 1], "undo ignores no-ops")


func _coins() -> void:
	_tap("reset")
	for i in 7:
		_drag(_centre("coin%d" % i), [_centre("stack%d" % (6 - i))])
	_check(bench.current.state.counts == [1, 1, 1, 1, 1, 1, 1], "all UK values sort into matching stacks")
	_drag(_centre("stack6"), [_centre("coin2")])
	_check(bench.current.state.counts == [1, 1, 1, 1, 1, 1, 0], "return a £1 coin")
	_tap("split")
	_check(bench.current.state.counts == [1, 1, 1, 2, 3, 0, 0], "50p makes 20p, 20p and 10p")
	_tap("fewer")
	_check(bench.current.state.counts == [1, 1, 1, 1, 1, 1, 0], "use fewest coins")
	_tap("stack2")
	_check(bench.current.state.counts[2] == 0, "tap removes one coin")
	# Independent dynamic-programming check against the greedy exchange, 0p to £5.
	var values := [1, 2, 5, 10, 20, 50, 100]
	var best: Array[int] = [0]
	for amount in range(1, 501):
		var optimal := amount
		for coin in values:
			if amount >= coin:
				optimal = mini(optimal, best[amount - coin] + 1)
		best.append(optimal)
		bench.current.state.counts = [amount, 0, 0, 0, 0, 0, 0]
		bench.current._press("fewer", Vector2.ZERO)
		var total := 0
		var number := 0
		for i in 7:
			total += values[i] * bench.current.state.counts[i]
			number += bench.current.state.counts[i]
		_check(total == amount and number == optimal, "optimal exchange %dp" % amount)


func _clock() -> void:
	var centre := _centre("dial")
	_check(centre == Vector2(231, 214), "dial alignment")
	_tap("plus1")
	_check(bench.current.state.time == 615, "advance five minutes")
	_tap("mark")
	_tap("minus0")
	_check(bench.current.state.time == 555 and bench.current.state.mark == 615, "set stopwatch")
	var east := centre + Vector2.RIGHT * 149
	var south := centre + Vector2.DOWN * 149
	var west := centre + Vector2.LEFT * 149
	var north := centre + Vector2.UP * 149
	_drag(east, [south, west, north, east])
	_check(bench.current.state.time == 615, "one full minute-hand turn advances one hour")
	_drag(east, [north, west, south, east])
	_check(bench.current.state.time == 555, "reverse crosses twelve")
	_drag(
		centre + Vector2.UP.rotated(TAU * 555 / 720) * 90, [centre + Vector2.UP.rotated(TAU * 615 / 720) * 90]
	)
	_check(bench.current.state.time == 615, "hour drag preserves minutes")
	_pointer(south, true)
	_pointer(south, false)
	_check(bench.current.state.time == 630, "tap outside for 30 minutes")
	_tap("ampm")
	_tap("mode")
	_check(bench.current.state.time == 1350 and bench.current.state.military, "10.30 pm to 22.30")
	_tap("undo")
	_check(
		not bench.current.state.military and bench.current.state.time == 1350, "24 hour switch is reversible"
	)


func _fractions() -> void:
	_drag(_centre("tile1_3"), [_centre("tile1_1")])
	_check(bench.current.state.rows[1] == [true, true, true, true], "drag fills a continuous run")
	_tap("undo")
	_check(bench.current.state.rows[1] == [true, true, false, false], "undo fraction sweep in one step")
	_drag(_centre("tile1_0"), [_centre("tile1_2")])
	_check(bench.current.state.rows[1].count(true) == 0, "sweep empty")
	for i in 12:
		_tap("more0")
		_verify_controls("fractions %d" % bench.current.state.rows[0].size())
	_check(bench.current.state.rows[0].size() == 12, "twelfths")
	_verify_controls("fractions twelfths")
	_tap("tile0_11")
	_check(bench.current.state.rows[0][11], "last twelfth toggles")
	for i in 12:
		_tap("less0")
	_check(bench.current.state.rows[0] == [true, true], "back to halves")
	_verify_controls("fractions halves")


func _groups() -> void:
	_drag(_centre("spare"), [_centre("mat3")])
	_drag(_centre("mat1"), [_centre("mat0")])
	_check(bench.current.state.mats == [3, 2, 2, 2] and bench.current.state.spare == 3, "transfer stars")
	_tap("share")
	_check(
		bench.current.state.mats == [3, 3, 3, 3] and bench.current.state.spare == 0, "share twelve equally"
	)
	_tap("deal")
	_tap("more")
	_tap("share")
	_check(
		bench.current.state.mats == [3, 3, 3, 3, 3] and bench.current.state.spare == 1,
		"share sixteen with a remainder"
	)
	_tap("fewer")
	_check(bench.current.state.spare == 4, "removing a mat returns its stars")
	_tap("gather")
	_check(bench.current.state.spare == 16, "gather all")
	for i in 9:
		_tap("more")
		_verify_controls("groups %d" % bench.current.state.mats.size())
	_tap("share")
	_check(
		bench.current.state.mats.count(1) == 12 and bench.current.state.spare == 4, "share across twelve mats"
	)
	_verify_controls("groups twelve")
	for i in 12:
		_tap("fewer")
		_verify_controls("groups %d" % bench.current.state.mats.size())
	_check(bench.current.state.mats.size() == 1 and bench.current.state.spare == 15, "last mat")
	_verify_controls("groups one")


func _line() -> void:
	_drag(_centre("tick3"), [_centre("tick8")])
	_check(bench.current.state.value == 24 and bench.current.state.hops == 4, "drag along line")
	_tap("flag")
	_tap("step8")
	_tap("forward")
	_check(bench.current.state.start == 24 and bench.current.state.value == 32, "change scale and start")
	_tap("reset")
	_tap("back")
	_check(bench.current.state.value == -1 and bench.current.state.left <= -1, "cross zero")
	_tap("step100")
	for i in 35:
		_tap("forward")
	_check(
		(
			bench.current.state.value == 3499
			and bench.current.state.left <= 3499
			and bench.current.state.left + 1200 >= 3499
		),
		"scroll beyond original marks"
	)


func _keyboard() -> void:
	bench.focus_first()
	var enter := InputEventKey.new()
	enter.keycode = KEY_ENTER
	enter.pressed = true
	root.push_input(enter, true)
	enter.pressed = false
	root.push_input(enter, true)
	_check(bench.current.state.digits == [1, 2, 11], "keyboard Enter activates once")
	var left := InputEventKey.new()
	left.keycode = KEY_LEFT
	left.pressed = true
	root.push_input(left, true)
	left.pressed = false
	root.push_input(left, true)
	_check(bench.current.spots.less2.has_focus(), "keyboard Left moves focus")
	var joy := InputEventJoypadButton.new()
	joy.button_index = JOY_BUTTON_A
	joy.pressed = true
	root.push_input(joy, true)
	joy.pressed = false
	root.push_input(joy, true)
	_check(bench.current.state.digits == [1, 2, 10], "controller A activates once")
	joy.button_index = JOY_BUTTON_DPAD_RIGHT
	joy.pressed = true
	root.push_input(joy, true)
	joy.pressed = false
	root.push_input(joy, true)
	_check(bench.current.spots.more2.has_focus(), "D-pad right moves focus")


func _touch() -> void:
	bench.configure("coins", true)
	await process_frame
	var tap := InputEventScreenTouch.new()
	tap.index = 0
	tap.position = _centre("coin6") + bench.position
	tap.pressed = true
	Input.parse_input_event(tap)
	Input.flush_buffered_events()
	await process_frame
	tap.pressed = false
	Input.parse_input_event(tap)
	Input.flush_buffered_events()
	await process_frame
	_check(bench.current.state.counts[6] == 1, "touch tap adds a coin once")
	tap.pressed = true
	Input.parse_input_event(tap)
	Input.flush_buffered_events()
	await process_frame
	var drag := InputEventScreenDrag.new()
	drag.index = 0
	drag.position = _centre("stack1") + bench.position
	drag.relative = drag.position - tap.position
	Input.parse_input_event(drag)
	Input.flush_buffered_events()
	await process_frame
	tap.position = drag.position
	tap.pressed = false
	Input.parse_input_event(tap)
	Input.flush_buffered_events()
	await process_frame
	_check(bench.current.state.counts[6] == 2, "touch drag across trays adds only the dragged coin")
	_check(bench.current.state.counts[1] == 2, "touch drag leaves target stack alone")
