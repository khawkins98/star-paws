extends SceneTree

## Exercise the complete game. Only this process's test profile is ever saved.
## -- --realtime uses real flights, saved-state round trips and guided travel.
## -- --shots=/some/existing/directory captures milestones if rendering is on.
## -- --return-trip tries the last variation at each station. Reduced motion,
## a workshop build, unassisted steering and sentence repairs are enabled.
const Game := preload("res://game/game.tscn")
const Pilot := preload("res://game/pilot.gd")
var game: Node
var file := "user://campaign-%s.json" % OS.get_process_id()
var realtime := false
var return_trip := false
var preset_count := 0
var shots := ""
var limit := 6
var elapsed := 0
var count := 0
var completed := 0
var first := 0
var failures := 0


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--realtime":
			realtime = true
		if arg == "--return-trip":
			return_trip = true
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
		if arg.begins_with("--chapters="):
			limit = clampi(arg.trim_prefix("--chapters=").to_int(), 1, 6)
	exercise.call_deferred()


func _check(ok: bool, label: String) -> void:
	count += 1
	if not ok:
		failures += 1
		printerr("FAIL at step ", completed, ". ", label)
		if failures >= 4:
			quit(1)


func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	root.push_input(event, true)
	event.pressed = false
	root.push_input(event, true)


func _wait(seconds: float) -> void:
	if realtime:
		await create_timer(seconds).timeout
	else:
		await process_frame


func _snap(name: String) -> void:
	if shots and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var art := root.get_texture().get_image()
		_check(art.save_jpg(shots.path_join(name + ".jpg"), .88) == OK, "save " + name)


func _read_back() -> void:
	var snapshot := Pilot.new()
	snapshot.path = file
	snapshot.resume()
	_check(snapshot.saved and snapshot.active == game.pilot.active, "checkpoint active")
	_check(snapshot.sparks == game.pilot.sparks, "spark balance")
	_check(snapshot.run.phase == game.pilot.run.phase, "phase restored")
	_check(snapshot.run.at == game.pilot.run.at, "station saved")
	_check(snapshot.run.help == game.pilot.run.help, "hint persisted")
	_check(snapshot.logbook.size() == mini(80, completed), "history length")
	_check(snapshot.counts.size() == (preset_count if return_trip else completed), "unique station count")
	if return_trip:
		_check(
			snapshot.options.reduced and not snapshot.options.assist and snapshot.ship == game.pilot.ship,
			"workshop and settings persisted"
		)


func _line() -> void:
	await _wait(0.65)
	if game.screen == "story":
		await _snap("story-%03d" % completed + game.pilot.run.phase)
	if realtime:
		var wait := 5.4
		if game.sound.voice.playing:
			wait = game.sound.voice.stream.get_length()
		await _wait(wait)
	else:
		game.intro_time = -1000
	_check(root.gui_get_focus_owner() != null, "a story action is focused")
	_key(KEY_ENTER)
	await process_frame


func _board(id: int) -> void:
	var start := Time.get_ticks_msec()
	var step := id % 3
	_check(game.screen == "walk", "on the island")
	_check(game.world.stage == step and game.pilot.run.at == id % 27, "stage in sync")
	await _wait(1.0)
	if step == 0:
		await _snap("island-%03d" % id)
	_key(KEY_E)
	while not game.station and Time.get_ticks_msec() - start < 33000:
		await process_frame
	_check(game.station != null, "guide reaches console")
	if not game.station:
		quit(1)
		return
	var board: Control = game.station
	_check(board.id == id and paused and not game.world.can_process(), "puzzle opens, gameplay frozen")
	_check(game.hud.greeting == null, "landing directions give way to the puzzle")
	await _wait(1.8)
	await _snap("task-%03d" % id)
	var q: Dictionary = board.q
	if return_trip:
		var variants: Array = game.pilot.atlas.items[id].variants
		_check(game.seed_index == variants.size() - 1, "last example loaded")
	if realtime:
		await _wait(3.0 + minf(4.0, q.text.length() / 32.0))
	if step == 0:
		_key(KEY_ESCAPE)
		_check(game.overlay == "pause", "pause during puzzle")
		_key(KEY_ESCAPE)
		_check(game.overlay == "" and paused and game.station == board, "return to puzzle")
	if step == 1 and not board.reading:
		game._assist("tools")
		_check(game.overlay == "tools" and game.tool_view.current != null, "tool available")
		await _wait(1.1)
		_key(KEY_ESCAPE)
	if id % 6 == 0:
		board._support(q.hint)
		await _wait(2.1)
		_check(game.pilot.run.help, "hint offered")
	var mode: String = q.get("visual", {}).get("mode", "")
	match mode:
		"build", "pack":
			for i in int(q.visual.count):
				board._change(1)
				await _wait(.31)
			board.charge.pressed.emit()
		"fix":
			board.roster[int(q.visual.fault)].pressed.emit()
		_:
			if board.order:
				if return_trip:
					for i in q.choices.size():
						board.roster[q.choices.size() - 1 - i].pressed.emit()
						await _wait(.58)
					_check(
						board.repairing and not board.done and game.pilot.run.help, "sentence repair invited"
					)
					await _wait(1.7)
					await _snap("repair-%03d" % id)
					for i in q.choices.size():
						if board.done:
							break
						board.roster[board._gap()].pressed.emit()
						await _wait(.69)
				else:
					for i in q.choices.size():
						board.roster[i].pressed.emit()
						await _wait(.38)
			else:
				if id % 5 == 1:
					board.roster[1].pressed.emit()
					await _wait(2.1)
					_check(not board.done and game.pilot.run.at == id % 27, "a guess keeps the puzzle active")
				board.roster[0].pressed.emit()
	completed += 1
	_check(board.done, "the puzzle was accepted")
	_check(game.pilot.run.at == id % 27 + 1, "saved before celebration")
	await _wait(0.6)
	if step == 2:
		await _snap("win-%03d" % id)
	if step == 1:
		_read_back()
	await _wait(2.7)
	_key(KEY_ENTER)
	await process_frame
	await process_frame
	_check(not paused and not game.station, "returns to island")
	await _wait(.6)


func _landing_directions(episode: int) -> void:
	var cue := 64 if episode == 0 else 65
	var voice: AudioStreamPlayer = game.sound.voice
	_check(voice.playing and voice.stream.resource_path.ends_with("/%d.mp3" % cue), "Pip explains landing")
	_check((game.world.approach == 0.) == return_trip, "reduced motion skips the camera move")
	_key(KEY_ESCAPE)
	_check(not voice.playing, "pause stops landing voice")
	game.pilot.options.voice = false
	game._apply()
	game._welcome()
	_check(not paused and not voice.playing and game.hud.greeting != null, "silent replay keeps captions")
	game.pilot.options.voice = true
	game._apply()
	game._pause_menu()
	for btn: Button in game.modal.find_children("*", "Button", true, false):
		if btn.accessibility_name == "Replay Pip":
			btn.pressed.emit()
			break
	_check(not paused and voice.playing and game.pilot.run.phase == "walk", "replay on foot")
	if episode == 0 and not realtime:
		var island: Node = game.world
		island.step_towards(island.cam.unproject_position(island.geo.secret_points[0]))
		_check(not voice.playing and not game.hud.greeting, "crystal tap interrupts voice and caption together")
		_check(game.hud.bubble.visible and "bonus sparks" in game.hud.tip.text, "crystal tap shows its hint")
		game._pause_menu()
		game._welcome()
		_check(voice.playing and game.hud.greeting != null, "replay after discovering the crystal")


func _route(episode: int, n: int) -> void:
	var index := 27 * episode + n * 3
	if n % 3 == 0:
		_check(game.screen == "story", "opening scene")
		await _line()
	_check(game.screen == "brief", "mission text")
	if return_trip:
		var selector: Array[Node] = game.pages.find_children("*", "Button", true, false)
		var gadget := n % 3
		for btn: Button in selector:
			if btn.accessibility_name.begins_with(preload("res://flight/gadget.gd").NAMES[gadget] + ". "):
				btn.pressed.emit()
				break
		_check(game.pilot.gadget == gadget, "loadout saved")
		await _wait(.75)
		await _snap("launch-%03d" % index)
	await _line()
	_check(game.screen == "flight" and game.run_index == index, "loaded correct flight")
	if return_trip:
		_check(game.world.hardware.type == n % 3, "gadget on ship")
		_check(not game.world.ship.badge.is_empty(), "signal patch")
	await _wait(.6)
	if n == 0:
		_key(KEY_ESCAPE)
		_check(game.overlay == "pause" and paused, "pause during flight")
		await _wait(.5)
		_key(KEY_ESCAPE)
		_check(not paused and game.overlay == "", "return to flight")
	var craft: Node3D = game.world.ship
	var expected_island: Node3D
	var began := Time.get_ticks_msec()
	if realtime:
		await _wait(4.5)
		_key(KEY_SPACE)
		await _wait(2.4)
		await _snap("flight-%03d" % index)
		var pulses := 1
		while game.screen == "flight" and Time.get_ticks_msec() - began < 145000:
			if game.world.elapsed > 7 + pulses * 6:
				_key(KEY_SPACE)
				pulses += 1
			await process_frame
	else:
		# Exercise a completed build, a mid-flight skip and an immediate skip.
		for step in [10, 4, 0][n % 3]:
			game.world.progress.emit(.25 + .07 * step)
		expected_island = game._destination
		if n % 3 == 2:
			_check(expected_island == null, "immediate skip starts without a prepared island")
		if index == 0:
			game.world.progress.emit(.93)
			_check("Skygrove" in game.hud.tip.text and "Sunny" in game.hud.tip.text, "flight names the rescue")
		game._land(game.world)
		await process_frame
	_check(game.screen == "walk", "landed")
	if not realtime and n % 3 != 2:
		_check(is_instance_valid(expected_island) and game.world == expected_island, "used the prepared island")
	_check(is_instance_valid(craft) and craft.get_parent() == game.world, "parked the flight ship")
	_check((game.hud.greeting != null) == (n == 0), "directions only on the first flight of each adventure")
	if n == 0:
		_landing_directions(episode)
	for j in 3:
		await _board(index + j)
	var landing := Time.get_ticks_msec()
	while game.screen == "walk" and Time.get_ticks_msec() - landing < 17000:
		await process_frame
	if n % 3 == 2:
		_check(game.screen == "story" and game.pilot.run.phase == "close", "chapter outro")
		await _line()
	_check(game.screen == "reward", "reward reached")
	await _wait(1.6)
	await _snap("reward-%03d" % index)
	_read_back()
	print(
		"Trip ",
		1 + n + 9 * episode,
		" complete. ",
		completed,
		" stations. ",
		game.pilot.sparks,
		" sparks. ",
		count,
		" checks. ",
		failures,
		" failures. ",
		(Time.get_ticks_msec() - first) / 1000,
		"s. FPS ",
		Engine.get_frames_per_second(),
		". Nodes ",
		get_node_count(),
		". Orphans ",
		Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
		". Bytes ",
		OS.get_static_memory_usage()
	)
	await _wait(1.6)
	_key(KEY_ENTER)
	await process_frame
	if n == 8:
		_check(game.pilot.completed(episode) and game.screen == "map", "back at star map")


func exercise() -> void:
	first = Time.get_ticks_msec()
	game = Game.instantiate()
	game.pilot.path = file
	root.add_child(game)
	await _wait(.6)
	_check(game.screen == "home" and game.pilot.active < 0, "clean profile")
	if return_trip:
		var pilot: Pilot = game.pilot
		pilot.options.reduced = true
		pilot.options.assist = false
		pilot.ship = preload("res://hangar/blueprint.gd").PLANS[7]
		pilot.paint = 3
		var outfit := preload("res://locker/wardrobe.gd").new()
		outfit.hat = 4
		outfit.tone = 3
		outfit.stamp(3)
		pilot.outfit = outfit.save()
		game._apply()
		for i in limit:
			pilot.progress[i].replays = 1
		for i in 27 * limit:
			pilot.counts[str(i)] = pilot.atlas.items[i].variants.size() - 1
		preset_count = pilot.counts.size()
		pilot.store()
	await _snap("opening")
	for e in limit:
		if e == 0:
			_key(KEY_ENTER)
		else:
			game._go("episode", e)
			await _wait(1.1)
			_key(KEY_ENTER)
		await process_frame
		for i in 9:
			await _route(e, i)
	_read_back()
	_check(completed == 27 * limit, "all stations recorded")
	await preload("res://smoke/teardown.gd").close(game)
	for ext: String in ["", ".new", ".bak"]:
		if FileAccess.file_exists(file + ext):
			DirAccess.remove_absolute(file + ext)
	print("CAMPAIGN ", completed, " stations. ", count, " checks. Failures: ", failures)
	quit(1 if failures else 0)
