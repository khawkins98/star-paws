extends SceneTree

## Verify conservation using the geometry and an independent count of pieces.
const Game := preload("res://game/game.tscn")
const Pilot := preload("res://game/pilot.gd")
const Guide := preload("res://puzzles/pip/guide.gd")
const Strips := preload("res://workbench/fractions.gd")
const UI := preload("res://ui/kit.gd")

var game: Node
var checks := 0
var failures := 0
var shots := ""


func _initialize() -> void:
	exercise.call_deferred()


func _check(ok: bool, rule: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures < 20:
			printerr("FAIL. ", rule)


func _capture(label: String) -> void:
	if shots and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var file := shots.path_join(label + ".jpg")
		_check(root.get_texture().get_image().save_jpg(file, .95) == OK, "saved " + label)


func _check_step(board: Control, n: int, d: int) -> void:
	var f: Dictionary = board.state.fold
	var next_count: int = f.all
	_check(f.top * d == n * next_count, "fixed marker")
	_check(f.top > 0 and f.top < f.all, "proper fraction")
	var follows: bool = f.chain.size() > 1
	var last_join := true
	for smaller in range(1, f.top):
		if smaller * f.all % f.top == 0:
			last_join = false
	var both: bool = f.by > 1 and not follows and last_join
	for phase in (2 if both else 1):
		f = board.state.fold
		var all_blocks: bool = follows or phase == 1
		_check(not f.shown and f.ask_all == all_blocks, "ask for the right quantity")
		var digits: Array = board._digits(f, false)
		_check(digits.count("?") == 1 and digits[int(all_blocks)] == "?", "one unknown")
		if all_blocks:
			_check(digits[0] == str(f.top), "filled count known when counting whole")
		elif both:
			_check(digits[1].is_empty(), "keep the next answer hidden")
		var target: int = f.all if all_blocks else f.top
		_check(f.options.count(target) == 1, "unique answer")
		_check(f.options.min() >= 0 and f.options.max() <= (f.d if all_blocks else f.all), "plausible counts")
		if all_blocks:
			_check(f.top in f.options, "test the common filled-only interpretation of the whole")
		for option in f.options:
			_check(f.options.count(option) == 1, "different choices")
		var j: int = f.options.find(target)
		board._activate("pick%d" % ((j + 1) % 3))
		_check(f.marks and not f.shown, "miss shows the new groups without leaving")
		for i in f.all:
			_check(board._numbered(f, false, i) == (i < target), "mark the requested blocks")
		_check(board.accessibility_description.ends_with(str(target)), "speak every numbered block")
		board._activate("marks")
		_check(not f.marks, "can hide the count")
		var previous: Dictionary = f.duplicate(true)
		board._activate("pick%d" % j)
		_check(f.shown == (not both or phase == 1), "only reveal after final check")
		_check(not f.marks, "ask for a fresh count")
		board._activate("undo")
		_check(board.state.fold == previous, "undo restores the exact question")
		board._activate("pick%d" % j)
	f = board.state.fold
	_check(f.shown and board._digits(f, false) == [str(f.top), str(f.all)], "both numbers revealed")


func _workshop() -> void:
	var bench := Strips.new()
	bench.size = Vector2(1400, 528)
	bench.reduced = true
	root.add_child(bench)
	for d in range(2, 13):
		for n in range(1, d):
			var row: Array = []
			for i in d:
				row.append((i + 1) % d < n)
			bench.restore({"state": {"rows": [row, [true, false]]}})
			var before := bench.state.duplicate(true)
			bench._activate("fold0")
			for step in 4:
				var f: Dictionary = bench.state.fold
				_check_step(bench, n, d)
				f = bench.state.fold
				var another := false
				for a in range(1, f.top):
					if a * f.all % f.top == 0:
						another = true
				if f.by == 1:
					_check(f.n * 2 == f.top and f.d * 2 == f.all, "double the number of pieces")
				else:
					_check(f.n == f.top * f.by and f.d == f.all * f.by, "divide both counts")
				if not another or f.by == 1:
					break
				bench._activate("again")
			bench._activate("leave")
			_check(bench.state == before, "scattered pieces survived")
			bench._activate("undo")
			_check(bench.folding(), "undo returns to regrouping")
			bench._activate("reset")
			_check(not bench.folding(), "reset clears the copy")
	bench.free()


func _all_lights() -> void:
	var bank: Dictionary = game.pilot.atlas
	for id in Guide.Lights.CARDS:
		for q: Dictionary in bank.items[id].variants:
			var board := Guide.build(Guide.Lights, id, q)
			board.size = Vector2(1400, 528)
			board.reduced = true
			root.add_child(board)
			board.show_solution()
			_check(board.complete() and board.result() == q.choices[0], "review matches key")
			var chosen: int = board.state.chosen.size()
			_check_step(board, chosen, int(q.visual.total))
			board._activate("leave")
			_check(board.result() == q.choices[0], "back to the same chosen lights")
			board.free()


func _tap(title: String) -> void:
	for btn: Button in root.find_children("*", "Button", true, false):
		if btn.accessibility_name == title and btn.is_visible_in_tree() and not btn.disabled:
			btn.pressed.emit()
			return
	_check(false, "button absent " + title)


func _pick(board: Control, answer: int) -> void:
	var i: int = board.state.fold.options.find(answer)
	_check(i >= 0, "requested choice exists")
	if i < 0:
		return
	var spot: BaseButton = board.spots["pick%d" % i]
	spot.grab_focus()
	var key := InputEventKey.new()
	key.keycode = KEY_ENTER
	for pressed in [true, false]:
		key.pressed = pressed
		root.push_input(key, true)
	await process_frame
	_check(root.gui_get_focus_owner() != null, "focus survives prediction")


func _single() -> void:
	var ids: Array[int] = [95]
	# Ask for sixths explicitly, independent of the preceding guided play log.
	game._practice(ids, true, false, false, false, 1)
	await process_frame
	var station: Control = game.station
	station._choose(0)
	station.review.pressed.emit()
	await process_frame
	var board: Control = station.pip_guide.board
	var f: Dictionary = board.state.fold
	_check(f.n == 3 and f.d == 6 and f.by == 3, "thirds of both counts")
	await _capture("sixths")
	await _pick(board, 1)
	_check(not f.shown and f.ask_all and not f.marks, "after one filled, predict all")
	await _capture("sixths-all")
	await _pick(board, 1)
	_check(f.marks and not f.shown, "including only filled gives count support")
	await _capture("sixths-help")
	await _pick(board, 2)
	_check(f.shown and f.chain == ["3/6", "1/2"], "both checks lead to the same amount")
	await _capture("sixths-result")
	board._activate("undo")
	_check(board.state.fold.ask_all and not board.state.fold.shown, "undo back into second check")
	board._activate("leave")
	_check(board.complete() and not board.folding(), "leave during second count")
	board._activate("undo")
	_check(board.folding() and board.state.fold.ask_all, "resume second count")
	station.pip_guide.close.pressed.emit()


func _shade() -> void:
	var ids: Array[int] = [141]
	game.pilot.counts["141"] = 2
	game._practice(ids, true)
	await process_frame
	var station: Control = game.station
	station._choose(0)
	station.review.pressed.emit()
	await process_frame
	var board: Control = station.pip_guide.board
	var f: Dictionary = board.state.fold
	_check(f.n == 4 and f.d == 6 and f.by == 2, "model the dark panels")
	await _capture("shade")
	await _pick(board, 2)
	board._activate("marks")
	await _capture("shade-all")
	await _pick(board, 3)
	_check(f.shown and f.chain == ["4/6", "2/3"], "two out of three panels")
	await _capture("shade-result")


func _menu() -> void:
	var bookmark: Dictionary = game.pilot.run.duplicate(true)
	_tap("Quick play")
	await process_frame
	await _capture("quick")
	_tap("Build with Pip")
	await process_frame
	await _capture("build")
	var titles := {
		95: "Simplify fractions", 43: "Share a tray", 53: "Cross the hour",
		70: "Missing letters", 75: "One or many?", 111: "Sound-alikes"
	}
	if "--fractions" in OS.get_cmdline_user_args():
		titles = {95: titles[95]}
	for id in titles:
		_tap(titles[id])
		await process_frame
		var station: Control = game.station
		_check(station.id == id and not station.main.visible, "go straight to the model")
		var guide: Control = station.pip_guide
		_check(guide.visible and guide.close.accessibility_name == "Show puzzle", "puzzle is available")
		_check(game.support == (Pilot.REQUESTED | Pilot.GUIDED), "count support once")
		_check(not station.done and not guide.board.complete(), "no automatic solution")
		await _capture("first-%d" % id)
		if id == 95:
			var board: Control = guide.board
			_check(board.total == 8 and board.start_lit == 1, "start with eighths")
			for i in 8:
				board._activate("cell%d" % i)
			for i in [3, 5, 6]:
				board._activate("cell%d" % i)
			var original: Dictionary = board.state.duplicate(true)
			await _capture("scattered")
			board._activate("simplify")
			await _capture("pairs")
			_check_step(board, 4, 8)
			await _capture("quarters")
			board._activate("again")
			await _capture("whole")
			board._activate("marks")
			await _capture("whole-numbered")
			board._activate("marks")
			_check_step(board, 4, 8)
			_check(board.state.fold.chain == ["4/8", "2/4", "1/2"], "two joins")
			await _capture("half")
			board._activate("leave")
			_check(board.state == original, "preserve non-adjacent lights")
		guide.close.pressed.emit()
		await process_frame
		_check(station.main.visible and not station.done, "back to live choices")
		if id == 95 or id == 43:
			station.diagram_tap.pressed.emit()
			_check(guide.visible, "tapping the diagram opens the model")
			guide.close.pressed.emit()
		await _capture("question-%d" % id)
		station._choose(0)
		await process_frame
		await _capture("answer-%d" % id)
		var total: int = game.pilot.logbook.size()
		var earned: int = game.pilot.sparks
		if id != 43 and id != 53:
			station.review.pressed.emit()
			await process_frame
			_check(station.pip_guide.board.complete(), "review is solved")
			await _capture("review-%d" % id)
			station.pip_guide.close.pressed.emit()
			_check(root.gui_get_focus_owner() == station.next, "return to finish")
			_check(total == game.pilot.logbook.size() and game.pilot.sparks == earned, "no second reward")
		station.next.pressed.emit()
		await process_frame
		_tap("Build with Pip")
		await process_frame
		_check(game.screen == "build", "return to menu")
	_check(game.pilot.run == bookmark, "unchanged adventure")
	_check(game.pilot.logbook.size() == titles.size(), "one attempt per mission")
	_tap("Simplify fractions")
	var last := int(game.seed_index)
	game.station.pip_guide.close.pressed.emit()
	game.station._choose(0)
	game.station.next.pressed.emit()
	await process_frame
	_tap("Try another")
	_check(game.station.main.visible and not game.station.pip_guide and not game.support, "fresh and independent")
	_check(last != game.seed_index, "different quantities on replay")
	for id in [111, 43]:
		game._practice([id] as Array[int], false, false, false, true)
		game.station.pip_guide.close.pressed.emit()
		game.station._choose(0)
		game.station.next.pressed.emit()
		await process_frame
		_tap("Try another")
		_check(game.station.main.visible and not game.support, "independent next example")
		_check(game.station.q.choices[0] == ("sea" if id == 111 else "5"), "contrast meanings and counts")


func exercise() -> void:
	for arg in OS.get_cmdline_user_args():
		if not arg.begins_with("--"):
			shots = arg
	game = Game.instantiate()
	game.pilot.path = "user://visual-%d.json" % OS.get_process_id()
	game.pilot.can_write = false
	root.add_child(game)
	await process_frame
	game.pilot.options.reduced = true
	game._apply()
	_workshop()
	_all_lights()
	await _menu()
	await _single()
	await _shade()
	game.queue_free()
	await process_frame
	OS.delay_msec(200)
	await process_frame
	print("Regrouping and guided start. %d checks, %d failures." % [checks, failures])
	quit(1 if failures else 0)
