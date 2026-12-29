extends SceneTree

## Exercise every play through the game's normal signals. Add -- --matinee
## to let every cue, stage direction, automatic page turn and bow run in
## real time. --shots=/existing/folder captures the first run for each friend.
## Add --curtains to see both endings with every verb and recorded line once
## per pair of shows. Without it, test every combination of all three choices.
const Game := preload("res://game/game.tscn")
const Pilot := preload("res://game/pilot.gd")
const UI := preload("res://ui/kit.gd")
const Scripts := preload("res://theatre/scripts.gd")
const Blocking := preload("res://theatre/blocking.gd")
const Reel := preload("res://theatre/reel.gd")
const Friend := preload("res://world/companion.gd")
var shots := ""
var live := false
var curtains := false
var checks := 0
var failures := 0
var game: Node
var screen: Control
var start := 0
var profile := "user://plays-%d.json" % OS.get_process_id()
var shortest := 99
var covered: Dictionary = {}


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--matinee":
			live = true
		if arg == "--curtains":
			curtains = true
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
	run.call_deferred()


func _check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL at ", checks, " ", what)
		if failures >= 8:
			quit(1)


func _key(k: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = k
	event.physical_keycode = k
	event.pressed = true
	root.push_input(event, true)
	event.pressed = false
	root.push_input(event, true)


func _press(label: String) -> void:
	for button: Button in game.pages.find_children("*", "Button", true, false):
		if button.is_visible_in_tree() and button.accessibility_name == label:
			button.pressed.emit()
			return
	_check(false, "button " + label)


func _snapshot(label: String) -> void:
	if not shots or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	_check(
		root.get_texture().get_image().save_jpg(shots.path_join(label + ".jpg"), .90) == OK, "shot " + label
	)


func _text() -> void:
	for line: Label in screen.find_children("*", "Label", true, false):
		if not line.is_visible_in_tree() or not line.text:
			continue
		var px := line.get_rendered_font_size()
		shortest = mini(shortest, px)
		_check(
			px >= 23 and line.get_line_count() <= line.get_visible_line_count(),
			"fits at %d px - " % px + line.text
		)


func _profile() -> Pilot:
	var read := Pilot.new()
	read.path = profile
	read.resume()
	return read


func _show(i: int, branch: int) -> void:
	var choices: Array[int] = []
	var title: String = Scripts.PLAYS[i][0]
	if screen.mode == "end":
		_press("Change lines")
	_check(screen.mode == "lines" and screen.step == 0, "open " + title)
	for j in 3:
		var bit := (branch >> j) & 1
		choices.append(bit)
		var verb := Scripts.action(i, j, bit)
		_check(verb in [Blocking.LEADS, Blocking.TOYS, Blocking.DUETS][j], "unrecognised verb " + verb)
		covered[verb] = true
		await process_frame
		_text()
		if live:
			await create_timer(.48).timeout
		if curtains:
			_press("Try " + Scripts.PLAYS[i][j + 2][1 + 2 * bit])
			_check(screen.stage.cue == verb and screen.reel.picks.size() == j, "spoken preview " + verb)
			if live:
				var preview: AudioStream = game.sound.voice.stream
				if preview:
					await create_timer(preview.get_length() + .15).timeout
		_press(Scripts.PLAYS[i][j + 2][1 + 2 * bit])
		_check(screen.stage.cue == verb and screen.reel.picks == choices, title + " " + verb)
		if live:
			await create_timer(1.34).timeout
		if branch == 0:
			if not live:
				screen.stage.elapsed = .38
				screen.stage._pose()
			await _snapshot("%02d-pick-%d" % [i, j])
		if live:
			await create_timer(.95).timeout
	await process_frame
	_text()
	_check(screen.mode == "end" and screen.saved_ok, "save " + title)
	if live and curtains:
		if screen.last_line_in > 0.:
			await create_timer(screen.last_line_in + .25).timeout
		_check(screen.stage.cue == "curtain" and screen.stage.ending == choices[2], "ending after choosing")
		await create_timer(maxf(2.2, screen.line_seconds)).timeout
		await _snapshot("%02d-finish-%d" % [i, choices[2]])
	_check(_profile().plays[str(i)].picks == choices, "restored choice " + title)
	var lines := Scripts.script(i, choices)
	_check(lines.size() == 5 and not "_".is_subsequence_of("".join(lines)), "complete text")
	if branch == 0:
		_press("Draw a trick")
		_key(KEY_UP)
		_key(KEY_RIGHT)
		_key(KEY_DOWN)
		_key(KEY_RIGHT)
		_check(screen.reel.dots.size() == 4, "keyboard trail")
		_key(KEY_ENTER)
		_check(root.gui_get_focus_owner().accessibility_name == "Save & watch", "focus after drawing")
		_press("Save & watch")
		_check(_profile().plays[str(i)].trail.size() == 8, "saved trick")
	else:
		_press("Watch my play")
	_check(screen.mode == "movie" and screen.beat == 0, "begins with opening")
	if not UI.reduced:
		_press("Pause")
		_check(not screen.running, "stop show")
		_press("Play")
	else:
		_check(not screen.running, "less motion manual play")
	for n in 6:
		_check(screen.beat == n, "show beat " + str(n))
		if n < 5:
			_check(screen.reading.text == lines[n], "rendered line " + str(n))
		if n > 0 and n < 4:
			_check(screen.stage.cue == Scripts.action(i, n - 1, choices[n - 1]), "replay action")
		if n == 4:
			_check(screen.stage.cue == "curtain" and screen.stage.ending == choices[2], "replay ending")
		await process_frame
		_text()
		if live:
			var end := Time.get_ticks_msec() + 12000
			while screen.beat == n and screen.mode == "movie" and Time.get_ticks_msec() < end:
				await create_timer(.13).timeout
			_check(screen.beat != n or screen.mode == "end", "automatic turn")
		else:
			if n == 2:
				_press("Previous")
				_check(screen.beat == 1, "previous line")
				_press("Next")
			_press("Next")
	_check(screen.mode == "end", "finished " + title)


func _versions(i: int, count: int) -> void:
	var original := _profile().plays[str(i)] as Dictionary
	_check(screen.reel.versions.size() == count, "all versions kept")
	_press("New ending")
	_check(screen.step == 2 and screen.reel.picks == [1, 1], "keep opening and middle")
	var other: String = Scripts.PLAYS[i][4][1]
	_check(root.gui_get_focus_owner().accessibility_name == other, "offer the other ending")
	_press("Try " + other)
	_press("Cancel")
	_check(screen.mode == "end" and screen.reel.picks == [1, 1, 1], "cancel preview")
	_check(_profile().plays[str(i)] == original, "preview never writes to the shelf")
	_press("New ending")
	_press(other)
	_check(screen.reel.picks == [1, 1, 0] and screen.reel.dots.size() == 4, "new ending and old trick")
	_press("Draw a trick")
	_press("Clear")
	_press("Save & watch")
	_press("Finish")
	_key(KEY_UP)
	_check(root.gui_get_focus_owner().accessibility_name == "My plays", "reach my plays")
	_key(KEY_ENTER)
	await process_frame
	_check(screen.mode == "shelf", "see shelf")
	_text()
	if shots and not live:
		await create_timer(.48).timeout
		await _snapshot("%02d-shelf" % i)
	_key(KEY_RIGHT)
	_key(KEY_ENTER)
	_check(screen.mode == "movie" and screen.reel.picks == [1, 1, 1], "watch previous script")
	_check(screen.reel.dots.size() == 4, "restore first trick")
	_press("Finish")
	var after := Reel.new(i, _profile().plays[str(i)])
	_check(after.versions.size() == maxi(count, 3), "unique versions after relaunch")
	_check(after.picks == [1, 1, 1] and after.dots == screen.reel.dots, "saved selection")
	after.recall(1)
	_check(after.picks == [1, 1, 0] and after.dots.is_empty(), "separate trick after relaunch")
	_press("My plays")
	game._escape()
	_check(screen.mode == "end", "back to current version")


func run() -> void:
	start = Time.get_ticks_msec()
	game = Game.instantiate()
	root.add_child(game)
	game.pilot = Pilot.new()
	game.pilot.path = profile
	game._apply()
	game._go("crew")
	await process_frame
	_press("Make a play")
	screen = game.pages.get_child(0)
	_check(game.screen == "theatre" and screen.id == 0, "from first crew member")
	_press("Try tiptoed")
	_check(screen.stage.cue == "creep" and screen.step == 0 and screen.reel.picks.is_empty(), "rehearsal")
	_press("tiptoed")
	_press("Undo")
	_check(screen.step == 0 and game.pilot.plays.is_empty(), "undo and no premature save")
	game._escape()
	_check(game.screen == "crew" and game.pages.get_child(0).index == 0, "crew return")
	game.pilot.start(0)
	game.pilot.run.phase = "reward"
	game.pilot.run.at = 3
	game._deck("reward")
	_press("Make a play")
	_check(game.screen == "theatre", "from award")
	game._escape()
	_check(game.screen == "reward" and game.pilot.run.phase == "reward", "award return")
	var branches := [0, 7] if curtains else range(8)
	for i in Friend.IDS.size():
		if i > 0:
			game._go("crew")
		game.pilot.options.reduced = not live and i % 2 == 1
		game._apply()
		game._theatre(i)
		screen = game.pages.get_child(0)
		await process_frame
		if live:
			await create_timer(.5).timeout
		await _snapshot("%02d-opening" % i)
		var names: Dictionary = {}
		for j in branches:
			await _show(i, j)
			var story: String = " ".join(Scripts.script(i, screen.reel.picks))
			names[story] = true
		_check(names.size() == branches.size(), "all scripts unique for " + Friend.IDS[i])
		if not live:
			await _versions(i, branches.size())
		_press("Draw a trick")
		_press("Clear")
		_press("Cancel")
		_check(screen.reel.dots.size() == 4, "cancel restores path")
		_press("Change lines")
		_press(Scripts.PLAYS[i][2][1])
		game._escape()
		await process_frame
		_check(_profile().plays[str(i)].picks == [1, 1, 1], "unfinished draft doesn't replace show")
		if i > 0:
			_check(game.screen == "crew" and game.pages.get_child(0).index == i, "same crew member")
		print(
			"Theatre ",
			i + 1,
			" of 18. ",
			(i + 1) * branches.size(),
			" shows. ",
			checks,
			" checks, ",
			failures,
			" failures. ",
			(Time.get_ticks_msec() - start) / 1000,
			"s. FPS ",
			Engine.get_frames_per_second(),
			". Nodes ",
			get_node_count(),
			". Orphans ",
			Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
			". Bytes ",
			OS.get_static_memory_usage()
		)
	var restored := _profile()
	_check(
		restored.plays.size() == 18 and restored.sparks == 0 and restored.logbook.is_empty(),
		"18 saved, no quiz records"
	)
	_check(restored.run.at == 3 and restored.run.phase == "reward", "bookmark")
	_check(
		covered.size() == Blocking.LEADS.size() + Blocking.TOYS.size() + Blocking.DUETS.size(),
		"every stage direction performed"
	)
	_check(
		(
			Reel
			. valid(
				{"-1": {}, "15": {"picks": [false, "3", 21]}, "0": {"picks": [0, 1]}, "1": {"picks": "bad"}}
			)
			. is_empty()
		),
		"malformed data"
	)
	var long_trick := Reel.new(0)
	var old_save := {"picks": [1, 0, 1], "trail": [435, 303]}
	_check(Reel.new(0, old_save).write() == old_save, "legacy show survives import")
	old_save.versions = [
		{"picks": [1, 0, 1], "trail": []},
		{"picks": [1, 4, 0]},
		{"picks": [0, 1, 0], "trail": [333, 0], "versions": [{"picks": [0, 1, 1]}]},
		null,
		"bad"
	]
	var imported := Reel.new(0, old_save)
	_check(
		imported.versions.size() == 2 and imported.dots[0] == Vector2(435, 303),
		"keep distinct valid versions"
	)
	_check(imported.versions[1].trail == [333, 225], "constrain restored drawing")
	var cookie := Node3D.new()
	Blocking.apply(cookie, 1, "teeter", .12, false)
	_check(cookie.rotation.z < -.5 and cookie.position.x > Blocking.RIGHT.x + .4, "teeter right")
	Blocking.apply(cookie, 1, "teeter", .35, false)
	_check(cookie.rotation.z > .5 and cookie.position.x < Blocking.RIGHT.x - .4, "teeter left")
	Blocking.apply(cookie, 1, "teeter", 1., false)
	_check(cookie.position.is_equal_approx(Blocking.RIGHT), "balanced on edge")
	cookie.free()
	for i in 160:
		long_trick.add_dot(Vector2(350. + i * 14., 320. + sin(i) * 155.))
	_check(
		long_trick.dots.size() == Reel.CAPACITY and long_trick.position(1.).x == Reel.HIGH.x,
		"bounded trail reaches end"
	)
	game.queue_free()
	await process_frame
	OS.delay_msec(190)
	await create_timer(.3).timeout
	for ext: String in ["", ".new", ".bak"]:
		if FileAccess.file_exists(profile + ext):
			DirAccess.remove_absolute(profile + ext)
	print(
		"THEATRE ",
		branches.size() * 18,
		" plays, minimum font ",
		shortest,
		" px, ",
		checks,
		" checks, ",
		failures,
		" failures"
	)
	quit(1 if failures else 0)
