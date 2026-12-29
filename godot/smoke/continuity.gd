extends SceneTree

## Regression for family handoff. Run with godot --headless -s res://smoke/continuity.gd
const Game := preload("res://game/game.tscn")
const Pilot := preload("res://game/pilot.gd")
var checks := 0
var failed := 0
var profile := "user://family-test-%s.json" % OS.get_process_id()
var game: Node


func _initialize() -> void:
	exercise.call_deferred()


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL. " + label)


func _new() -> void:
	if game:
		game.queue_free()
		await process_frame
	game = Game.instantiate()
	game.pilot.path = profile
	root.add_child(game)
	await process_frame


func _profile() -> Pilot:
	var snapshot := Pilot.new()
	snapshot.path = profile
	snapshot.resume()
	return snapshot


func exercise() -> void:
	await _new()
	var pilot: Pilot = game.pilot
	for item: Dictionary in pilot.atlas.items:
		if not item.reading:
			_check(item.tool in game.TOOLS, item.skill + " has an assigned model")
	for id: int in [90, 147]:
		_check(game._tool_for(pilot.atlas.items[id]) == 4, "times tables open groups")
	_check(game._tool_for(pilot.atlas.items[151]) == 2, "hour question opens clock")
	_check(game._tool_for(pilot.atlas.items[51]) == 1, "fares open coins")
	pilot.counts["0"] = 1
	pilot.start(0)
	pilot.set_phase("flight")
	game._friend("sprig")
	pilot.sparks = 65
	pilot.run.earned = 65
	pilot.set_phase("walk")
	game._resume_story()
	await process_frame
	game.world.open()
	var board: Control = game.station
	_check(board.cue == 4, "voice example is kept despite earlier practice")
	pilot.counts.clear()
	board.roster[1].pressed.emit()
	_check(
		board.helped and not board.done and _profile().run.support == Pilot.RETRY,
		"retry clue persisted separately"
	)
	game._go("home")
	await _new()
	_check(game.pilot.companion == "sprig", "relaunch keeps Sprig")
	game._go("play")
	await process_frame
	board = game.station
	_check(
		board.helped and board.id == 0 and board.model.count == 2,
		"waiting at the same example after relaunch"
	)
	board.roster[0].pressed.emit()
	_check(game.pilot.sparks == 68 and _profile().run.at == 1, "success saved before next")
	var solved: Dictionary = game.pilot.logbook[0].duplicate()
	for action: String in ["draw", "tools"]:
		game._assist(action)
		_check(game.overlay != "", "post-solve tools remain available")
		game._dismiss()
	var saved := _profile()
	_check(saved.logbook[0] == solved and solved.support == Pilot.RETRY, "preserve assisted result")
	_check(saved.run.support == 0 and not saved.run.help, "no support leaked into next bookmark")
	game._go("home")
	await _new()
	game._go("play")
	_check(game.world.stage == 1 and not paused, "mid-animation exit keeps unlock")
	game.world.open()
	board = game.station
	_check(game.support == 0 and not board.helped, "fresh attempt after using tools in a review")
	board._support(board.q.hint, true)
	game._assist("tools")
	var mat: Control = game.tool_view.current
	_check(mat.state.mats.size() == 3 and mat.state.mats[0] == 2, "groups match question")
	mat._activate("mat0")
	var expected: int = mat.state.mats[0]
	game._tools(2)
	game._dismiss()
	game._assist("tools")
	_check(game.tool_view.current.state.mats[0] == expected and expected == 3, "tool survives tabs and close")
	game._dismiss()
	board.roster[0].pressed.emit()
	var entry: Dictionary = game.pilot.logbook[1]
	_check(
		entry.support == (Pilot.REQUESTED | Pilot.MATHS_TOOL),
		"requested clue and opened tool have separate flags"
	)
	game._go("home")
	await _new()
	game._go("play")
	game.world.open()
	board = game.station
	board.model.tap(int(board.model.count) - 1)
	board.charge.pressed.emit()
	_check(game.pilot.run.phase == "reward", "trip reward")
	var reward: int = game.pilot.run.earned
	_check(reward == 74, "mission reward includes all three wins")
	game._go("adult")
	await process_frame
	var before := FileAccess.get_file_as_string(profile)
	var summary: Array = game.pilot.logbook.duplicate(true)
	game.journal._card(2, 0)
	_check(
		(
			root.gui_get_focus_owner() != null
			and root.gui_get_focus_owner().accessibility_name.begins_with("Demo")
		),
		"grown-up preview with action"
	)
	root.gui_get_focus_owner().pressed.emit()
	board = game.station
	_check(game.demo and game.seed_index == 1 and board.model.count == 5, "demo gets new material")
	board._charge()
	board.model.tap(4)
	board._charge()
	board.onward.emit()
	await process_frame
	await process_frame
	_check(game.screen == "summary", "demo summary")
	_check(game.pilot.logbook == summary and game.pilot.sparks == 74, "demo cannot inflate rewards or log")
	_check(FileAccess.get_file_as_string(profile) == before, "unchanged save")
	game._practice([2] as Array[int])
	board = game.station
	_check(not game.demo and game.seed_index == 1, "child gets the same example after the demo")
	board.model.tap(4)
	board.charge.pressed.emit()
	_check(game.pilot.logbook.size() == 4 and game.pilot.sparks == 77, "child practice counted once")
	_check(_profile().run.earned == 74, "outside practice leaves flight reward alone")
	game._go("home")
	await _new()
	game._go("play")
	_check(game.screen == "reward" and game.pilot.run.earned == 74, "reward display after relaunch")
	game._go("home")
	_check(_profile().run.phase == "brief", "going home after the award bookmarks the next mission")
	pilot = game.pilot
	pilot.store()
	# Exercise a cut-off write without touching player data.
	var file := FileAccess.open(profile, FileAccess.WRITE)
	file.store_string("{")
	file.close()
	var restored := _profile()
	_check(
		restored.companion == "sprig" and restored.sparks == 77, "restore from backup after truncated write"
	)
	restored.store()
	_check(_profile().run.at == 3, "rewrite recovered checkpoint")
	restored.start(5)
	restored.run.at = 16
	restored.solve(151, 0, false, true)
	restored.set_phase("task")
	_check(restored.run.seed == 1, "another flash after practice")
	restored.solve(151, 1, false, false)
	restored.solve(152, 3, false, true)
	restored = _profile()
	restored.set_phase("task")
	_check(restored.run.seed == 1, "one flash across two stations despite practice and restart")
	var future := Pilot.read_file(profile)
	future.version = 99
	file = FileAccess.open(profile, FileAccess.WRITE)
	file.store_string(JSON.stringify(future))
	file.close()
	restored = _profile()
	restored.store()
	_check(
		not restored.can_write and Pilot.read_file(profile).version == 99, "future checkpoint is preserved"
	)
	game.queue_free()
	await process_frame
	# --fixed-fps can finish a simulated second before one audio mix.
	# Let the asynchronous output driver dispose its stopped playbacks.
	OS.delay_msec(180)
	await create_timer(.3).timeout
	for ext: String in ["", ".new", ".bak"]:
		if FileAccess.file_exists(profile + ext):
			DirAccess.remove_absolute(profile + ext)
	print("CONTINUITY ", checks, " checks, ", failed, " failures.")
	quit(1 if failed else 0)
