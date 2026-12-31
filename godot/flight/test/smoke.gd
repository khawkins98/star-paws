extends SceneTree

## Exercise the same scene the campaign uses, including a very slow display,
## rapid input, pause, touch, free routes, assist and reduced motion.
const Flight = preload("res://flight/flight.gd")
const Route = preload("res://flight/route.gd")
const EXAMPLE := "000100000212000011100031113041212140101010"
var total: int
var boosts: int
var events: Array[String]
var progress: float
var finishes: int
var errors := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, message: String) -> void:
	if not ok:
		errors += 1
		push_error(message)


func _progress(value: float) -> void:
	_check(value >= progress and value <= 1.0, "progress must be monotone")
	progress = value


func _controls(play: Flight) -> void:
	var press := InputEventKey.new()
	press.keycode = KEY_RIGHT
	press.pressed = true
	play._input(press)
	play._process(0.1)
	_check(play.lane.x > 0, "keyboard motion")
	paused = true
	_check(play._held.is_empty(), "pause clears held keys")
	play.magnet()
	_check(not events.has("magnet"), "magnet stays off while paused")
	paused = false
	press.keycode = KEY_A
	press.physical_keycode = KEY_A
	play._input(press)
	_check(not play._held.is_empty(), "WASD motion")
	press.pressed = false
	play._input(press)
	_check(play._held.is_empty(), "WASD release")
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_DPAD_LEFT
	pad.pressed = true
	play._input(pad)
	_check(not play._held.is_empty(), "d-pad motion")
	play._controller_changed(0, false)
	_check(play._held.is_empty(), "disconnect clears steering")
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_Y
	stick.axis_value = -0.81
	play._input(stick)
	play._process(0.1)
	_check(play.lane.y > 0, "analog motion")
	stick.axis_value = 0.0
	play._input(stick)
	_check(play._stick == Vector2.ZERO, "analog neutral")
	stick.axis_value = 0.61
	play._input(stick)
	play.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(play._stick == Vector2.ZERO, "focus loss clears stick")
	var tap := InputEventScreenTouch.new()
	tap.index = 3
	tap.position = Vector2(640, 690)
	tap.pressed = true
	play._unhandled_input(tap)
	var drag := InputEventScreenDrag.new()
	drag.index = 3
	drag.position = Vector2(200, 460)
	play._input(drag)
	play._process(0.18)
	_check(play.lane.x < 0 and play.lane.y > 0, "touch drag")
	tap.position = drag.position
	tap.pressed = false
	play._input(tap)
	_check(play._touch == -1, "release touch")
	var move := InputEventMouseMotion.new()
	move.position = Vector2(1460, 900)
	play._unhandled_input(move)
	play._process(0.19)
	_check(play.lane.x > 0 and play.lane.y < 0, "mouse")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	var star := play.route.targets[0]
	click.position = play.camera.unproject_position(star.node.global_position)
	play._unhandled_input(click)
	_check(play._target.is_equal_approx(star.lane), "click a reward")


func _render_scale() -> void:
	var quality := preload("res://game/render_scale.gd").new()
	var original := root.scaling_3d_scale
	_check(quality.light_island(12.), "a slow browser can resume on a lightweight island")
	_check(not quality.light_island(0.) and not quality.light_island(60.), "unknown or fast browser")
	quality._enabled = true
	quality.begin(root)
	for i in 40:
		quality.update(root, .1)
	_check(quality.light_island(60.) and quality.scale < 1., "slow flight guides landing detail")
	quality.restore(root)
	_check(is_equal_approx(root.scaling_3d_scale, original), "leaving flight restores the viewport")
	quality.begin(root)
	_check(root.scaling_3d_scale < original, "island starts at the measured scale")
	for i in 400:
		quality.update(root, 1. / 60.)
	_check(not quality.light_island(12.) and quality.scale == 1., "fast frames restore full detail")
	quality.restore(root)


func _run() -> void:
	_render_scale()
	var max_duration := 0.0
	var min_duration := INF
	var combos := {}
	var prior := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	var binding := InputMap.has_action(&"flight_up")
	for episode in 6:
		for zone in 3:
			for leg in 3:
				var route := Route.new({"episode": episode, "zone": zone, "leg": leg})
				_check(route.targets.size() == 43 and route.junctions.size() == 3, "campaign target count")
				_check(not combos.has(route.seed_value), "unique course seed")
				combos[route.seed_value] = true
				for item in route.targets:
					_check(
						item.lane.abs().x <= Route.LIMITS.x and item.lane.abs().y <= Route.LIMITS.y,
						"target inside corridor"
					)
	var free_course := Route.new({"free": true, "seed": 97})
	for gate in free_course.targets:
		if gate.fork == 0 and gate.kind == Route.BUDDY:
			free_course.choose(gate)
	var changed := 0
	for item in free_course.targets:
		if not item.destination.is_equal_approx(item.lane):
			changed += 1
	_check(changed == 4, "choosing a gate changes the next four targets")
	for i in 18:
		total = 0
		boosts = 0
		events = []
		progress = 0
		finishes = 0
		var reduced := i % 3 == 2
		var free_flight := i % 3 == 1
		var assist := i % 4 != 3
		var play := Flight.new()
		play.configure(
			{
				"episode": floori(i / 3.),
				"zone": i % 3,
				"leg": i % 3,
				"paint": i % 5,
				"free": free_flight,
				"seed": 132 + i,
				"reduced": reduced,
				"assist": assist,
				"ship": EXAMPLE if i % 2 else ""
			}
		)
		play.progress.connect(_progress)
		play.spark.connect(func(value: int): total += value)
		play.boost.connect(func(): boosts += 1)
		play.event.connect(func(kind: String): events.append(kind))
		play.finished.connect(func(): finishes += 1)
		root.add_child(play)
		play.set_process(false)
		if i == 0:
			_controls(play)
		var frames := 0
		while finishes == 0 and play.elapsed < 46:
			if frames == 30:
				play.magnet()
				play.magnet()
			if frames == 34:
				_check(is_zero_approx(play._roll()) == reduced, "reduced motion disables roll")
			play._process(0.18 if i % 2 else 0.071)
			_check(play.ship.position.is_finite() and play.camera.position.is_finite(), "finite positions")
			_check(play.effects.multimesh.visible_instance_count <= 512, "particle limit")
			frames += 1
		play._process(0.14)
		_check(finishes == 1 and progress == 1.0, "finish exactly once")
		_check(play.elapsed >= 35.0 and play.elapsed < 45.0, "target duration")
		_check(total >= 6, "easy wins")
		_check(events.count("fork") == (5 if free_flight else 3), "fork cues")
		_check(events.count("magnet") == 1, "one magnet activation")
		_check(events.count("arrival") == 1, "arrival cue")
		if assist:
			_check(events.count("buddy") >= 1 and boosts >= 1, "idle assist reaches both types of hoop")
		min_duration = minf(min_duration, play.elapsed)
		max_duration = maxf(max_duration, play.elapsed)
		print("Zone ", i, " • ", total, " sparks • ", boosts, " boosts • ", events.count("buddy"), " buddies")
		play.free()
		await process_frame
		_check(InputMap.has_action(&"flight_up") == binding, "leave project controls intact")
		_check(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) <= prior, "no orphan nodes")
	print(
		"54 route checks, 18 journeys • ",
		snappedf(min_duration, .01),
		"–",
		snappedf(max_duration, .01),
		" s • ",
		errors,
		" errors"
	)
	quit(1 if errors else 0)
