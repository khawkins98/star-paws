extends SceneTree
## Pass an existing directory after -- on a rendered run to save the real
## station, starting models, intermediate changes and results for inspection.

const Game := preload("res://game/game.tscn")
const Pilot := preload("res://game/pilot.gd")
const UI := preload("res://ui/kit.gd")
const Guide := preload("res://puzzles/pip/guide.gd")
const Instrument := preload("res://workbench/instrument.gd")
const Change := preload("res://puzzles/pip/change.gd")
const Gap := preload("res://puzzles/pip/gap.gd")
const CASES := [
	27,
	28,
	30,
	31,
	32,
	33,
	34,
	35,
	38,
	41,
	42,
	43,
	44,
	45,
	47,
	48,
	50,
	51,
	53,
	82,
	86,
	89,
	92,
	94,
	98,
	101,
	102,
	103,
	104,
	105,
	106,
	107,
	139,
	140,
	143,
	145,
	149,
	151,
	152,
	158,
	159
]
const EDGE_EXAMPLES := {
	27: 6,
	35: 56,
	44: 2,
	45: 1,
	47: 59,
	51: 3,
	92: 6,
	98: 59,
	101: 50,
	102: 5,
	104: 11,
	151: 3,
	106: 34,
	139: 6,
	140: 4,
	145: 5,
	149: 20,
	152: 3,
	159: 55
}

var game: Node
var failures := 0
var stations := 0
var count := 0
var where := ""
var shots := ""


func _initialize() -> void:
	exercise.call_deferred()


func _check(condition: bool, rule: String) -> void:
	if not condition:
		failures += 1
		if failures < 20:
			printerr("FAIL. ", where, " ", rule)


# Work forward using only moves the learner has. Read the key afterwards.
func _next(board: Instrument) -> String:
	if board is Change:
		for i in range(5, -1, -1):
			if board.price + board._total() + Change.VALUES[i] <= board.paid:
				return "give%d" % i
	if board is Gap and board.state.joined:
		for i in range(board._steps - 1, -1, -1):
			if board.state.value + Gap.JUMPS[i] <= board.upper:
				return "hop%d" % i
	return board.first


func _variants(bank: Dictionary) -> void:
	for id in bank.items.size():
		var item: Dictionary = bank.items[id]
		for v in item.variants.size():
			var q: Dictionary = item.variants[v]
			var model := Guide.match_card(id, q.text)
			where = "Card %d variant %d" % [id, v]
			_check((model != null) == (id in CASES), "unexpected model selection")
			if not model:
				continue
			_check(not item.reading and not q.get("order", false), "only direct maths choices")
			var board := Guide.build(model, id, q)
			board.reduced = true
			board.state = board.fresh()
			board._sync()
			var opening := board.state.duplicate(true)
			_check(not board.complete(), "first move already done")
			for _move in 20:
				var active := _next(board)
				_check(board.spots.has(active) and board.spots[active].visible, "missing action " + active)
				board._activate(active)
				if board.complete():
					break
			_check(board.complete(), "no route through model")
			_check(board.result() == q.choices[0], "model %s vs key %s" % [board.result(), q.choices[0]])
			if board is Guide.ReadClock:
				_check(board.state.minutes == q.visual.minute, "clock lands on the original time")
				for value in [15, 30, 45]:
					var caption: String = board._caption(value)
					var until := "%d min until %d:00" % [60 - value, int(q.visual.hour) % 12 + 1]
					_check(caption.ends_with(until), "countdown names the next hour")
					var width := UI.BOLD.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 29).x
					_check(width <= Guide.ReadClock.CAPTION.size.x, "clock caption too long " + caption)
				board._activate("step")
				_check(board.state.minutes == 60 and board.result() == q.choices[0], "compare the next hour")
				board._activate("undo")
				_check(board.complete() and board.state.minutes == q.visual.minute, "undo comparison")
			board._activate("undo")
			_check(not board.complete(), "last move can be undone")
			board._activate("reset")
			_check(opening == board.state, "reset restores story quantities")
			board.free()
			count += 1
	_check(count >= 1953, "expected every supported variant")
	_check(Guide.match_card(50, "A different story with 123.") == null, "unfamiliar template")


func _joy(index: JoyButton) -> void:
	var joy := InputEventJoypadButton.new()
	joy.button_index = index
	joy.pressed = true
	root.push_input(joy, true)
	joy.pressed = false
	root.push_input(joy, true)


func _gesture(board: Instrument, start: String, finish: Vector2) -> void:
	var down := InputEventMouseButton.new()
	down.position = board.global_position + board.area(start).get_center()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	root.push_input(down, true)
	var move := InputEventMouseMotion.new()
	move.position = board.global_position + finish
	move.button_mask = MOUSE_BUTTON_MASK_LEFT
	move.relative = move.position - down.position
	root.push_input(move, true)
	down.position = move.position
	down.pressed = false
	root.push_input(down, true)


func _move_pieces(id: int, board: Instrument) -> void:
	var copy := board.state.duplicate(true)
	match id:
		32:
			_gesture(board, "pile2", board.area("pile1").get_center())
			_check(board.state.digits == [2, 4, 0], "ten ones drag to tens")
		50:
			_gesture(board, "give4", Vector2(704, -80))
			_check(board.state == copy, "dropping a coin outside the tray cancels it")
			_gesture(board, "give4", Vector2(704, 134))
			_check(board.result() == "22p", "coin drag")
		53:
			_gesture(board, "face", board.area("face").get_center())
			_check(board.result() == "8:00", "tap clock to cross the hour")
		98:
			_gesture(board, "tray2", board.area("tray2").get_center())
			_check(board.state.filled == [0, 2], "fill a different tray")
		107:
			_gesture(board, "pool", board.area("next").get_center())
			_check(board.result() == "1", "move a group")
		_:
			return
	_check(board.history.size() == 2, "one gesture, one move")
	board._activate("undo")
	_check(board.state == copy, "one undo restores the prior model")


func _keyboard(code: Key) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.pressed = true
	root.push_input(key, true)
	key.pressed = false
	root.push_input(key, true)


func _reachable(start: Control, stop: Control) -> bool:
	var queue: Array[Control] = [start]
	var seen: Array[Control] = []
	while queue:
		var control: Control = queue.pop_back()
		seen.append(control)
		for side in [SIDE_BOTTOM, SIDE_TOP, SIDE_LEFT, SIDE_RIGHT]:
			var neighbor := control.find_valid_focus_neighbor(side)
			if neighbor == stop:
				return true
			if neighbor and not seen.has(neighbor) and not queue.has(neighbor):
				queue.append(neighbor)
	return false


func _capture(title: String) -> void:
	if not shots:
		return
	await RenderingServer.frame_post_draw
	var filename := shots.path_join("%s-%s.png" % [where, title])
	_check(root.get_texture().get_image().save_png(filename) == OK, "save " + filename)


func _legibility(item: Label, minimum: int) -> void:
	_check(item.get_rendered_font_size() >= minimum, "too small " + item.text)
	_check(item.get_line_count() <= item.get_visible_line_count(), "clipped text " + item.text)


func _station(id: int) -> void:
	stations += 1
	where = "%03d" % id
	var chosen: Array[int] = [id]
	game._practice(chosen, true)
	await process_frame
	var station: Control = game.station
	var order: Array = station.numbers.duplicate()
	_check(station.try_with_pip and station.try_with_pip.is_visible_in_tree(), "guide offered at the start")
	_check(
		station.pip_guide == null and not station.helped and not game.support, "unopened guide is unassisted"
	)
	_check(station.roster[0].theme_type_variation == &"BlueDeck", "offering a model gives no answer clue")
	if id == 50:
		await _capture("ready")
		station.try_with_pip.pressed.emit()
		_check(
			station.helped and game.support == (Pilot.REQUESTED | Pilot.GUIDED),
			"voluntary model before a choice"
		)
		_joy(JOY_BUTTON_B)
		_check(station.hints == 0 and not station.done and station.main.visible, "first hint stays available")
	if id in [45, 50]:
		station._choose(1)
		_check((game.support & Pilot.RETRY) != 0, "first miss")
	else:
		for hint: Button in station.footer.find_children("*", "Button", true, false):
			if hint.accessibility_name == "Hint":
				UI.focus(hint)
				_keyboard(KEY_ENTER)
				break
		_check(station.hints == 1 and game.support == Pilot.REQUESTED, "hint remains a separate choice")
	await process_frame
	_legibility(station.tips, 22)
	await _capture("hint")
	_check(
		_reachable(root.gui_get_focus_owner(), station.try_with_pip) or station.try_with_pip.has_focus(),
		"guide reachable from hint"
	)
	UI.focus(station.try_with_pip)
	_joy(JOY_BUTTON_A)
	await process_frame
	var guide: Guide = station.pip_guide
	_check(guide and guide.visible and not station.main.visible, "guide opens")
	var expected := Pilot.REQUESTED | Pilot.GUIDED
	if id in [45, 50]:
		expected |= Pilot.RETRY
	_check(game.support == expected, "guided help distinguished from a text hint")
	if not guide:
		return
	var board := guide.board
	if id == 145:
		station.set_listening(false, true)
		_check(guide.listen.visible, "device reader available in model")
		station.set_listening(false, false)
		_check(not guide.listen.visible, "reader follows settings")
	if id == 51:
		var batches := board.state.duplicate(true)
		board._activate("extra")
		_check(batches == board.state and board.note, "early bike fee keeps the ticket order")
	_legibility(guide.prompt, 25)
	_legibility(guide.ask, 26)
	_check(board.can_process() and board.reduced, "paused and reduced")
	_check(board.spots[board.first].has_focus(), "focus in guide")
	_check(_reachable(root.gui_get_focus_owner(), guide.close), "D-pad can return")
	await _capture("start")
	_joy(JOY_BUTTON_A)
	_check(board.history.size() == 1, "one press is one move")
	await process_frame
	await _capture("step")
	_check(root.gui_get_focus_owner() != null, "focus survives first move")
	_move_pieces(id, board)
	var draft := board.state.duplicate(true)
	_joy(JOY_BUTTON_START)
	_check(game.overlay == "pause", "start opens pause")
	_joy(JOY_BUTTON_B)
	_check(game.overlay == "" and guide.visible, "close pause first")
	_joy(JOY_BUTTON_B)
	_check(game.overlay == "" and station.main.visible and not guide.visible, "B returns to puzzle")
	_check(not station.done and order == station.numbers, "preserve choices")
	if id == 50:
		_check(station.roster[1].disabled and not station.roster[0].disabled, "preserve missed choice")
		game._assist("draw")
		_joy(JOY_BUTTON_B)
		game._assist("tools")
		_joy(JOY_BUTTON_B)
		_check(game.support == (Pilot.DRAWING | Pilot.MATHS_TOOL | expected), "other help remains available")
	station.try_with_pip.pressed.emit()
	_check(guide.visible and board.state == draft, "resume working")
	board._activate("undo")
	_check(board.history.is_empty(), "undo")
	if id == 50:
		board._activate("give5")
		board._activate("give5")
		_check(board.history.size() == 1 and not board.note.is_empty(), "overshoot keeps change")
		board._activate("undo")
	if id == 107:
		_keyboard(KEY_ESCAPE)
		_check(game.overlay == "" and station.main.visible, "keyboard returns")
		UI.focus(station.try_with_pip)
		_keyboard(KEY_SPACE)
		_check(guide.visible, "keyboard reopens")
	if id == 53:
		board._activate("hour")
		_check(board.state.time == 8 * 60, "bridge to 8 o’clock")
		board._activate("undo")
	for i in 20:
		board._activate(_next(board))
		if i == 2 and not board.complete():
			await _capture("middle")
		if i == 5 and board is Guide.ReadClock:
			await _capture("half")
		if board.complete():
			break
	await _capture("complete")
	_check(board.result() == station.q.choices[0] and not station.done, "leave the answer to the player")
	if board is Guide.ReadClock:
		await process_frame
		_check(board.moving.time == board.puzzle.time, "clock hands match")
		_joy(JOY_BUTTON_A)
		await process_frame
		_check(board.state.minutes == 60, "watch short hand arrive")
		_check(board.result() == station.q.choices[0], "comparison keeps the answer")
		await _capture("next-hour")
		_joy(JOY_BUTTON_A)
		_check(board.state.minutes == board.minute, "go back to the puzzle time")
		board._activate("match")
		_check(board.state.minutes == 0 and not board.complete(), "rewind")
		board.reduced = false
		board._activate("match")
		await create_timer(1.7).timeout
		_check(board.moving.time == board.puzzle.time, "animated movement ends in sync")
		board.reduced = true
	if id == 50:
		board.reduced = false
		board._activate("reset")
		board._activate("give1")
		await process_frame
		_check(board.result() == "2p", "coin motion never delays the count")
		board._activate("undo")
		board._activate("undo")
		board.reduced = true
	guide.close.pressed.emit()
	_check(station.main.visible and order == station.numbers, "return voluntarily")
	station._support(station.q.hint, true)
	await process_frame
	_legibility(station.tips, 22)
	_check(station.roster[0].theme_type_variation == &"VioletDeck", "more help still available")
	if id in [103, 145]:
		await _capture("second")
	station._choose(0)
	_check(station.done and station.helped and game.pilot.logbook.is_empty(), "demo remains unscored")


func exercise() -> void:
	if OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		shots = OS.get_cmdline_user_args()[0]
	game = Game.instantiate()
	game.pilot.path = "user://pip-%d.json" % OS.get_process_id()
	game.pilot.can_write = false
	game.pilot.options.reduced = true
	root.add_child(game)
	await process_frame
	UI.reduced = true
	UI.pad = true
	if not shots:
		_variants(game.pilot.atlas)
	for id in CASES:
		if "--clock" in OS.get_cmdline_user_args() and id not in [45, 102, 151]:
			continue
		if "--edges" in OS.get_cmdline_user_args():
			if not id in EDGE_EXAMPLES:
				continue
			game.pilot.counts[str(id)] = EDGE_EXAMPLES[id]
		if shots or id in [32, 45, 50, 51, 53, 98, 102, 103, 107, 145, 151, 158]:
			await _station(id)
	game.queue_free()
	await process_frame
	# A fixed-rate test clock can race ahead of the actual audio mixer.
	OS.delay_msec(200)
	await process_frame
	print(
		(
			"Try with Pip. %d jobs covered, %d answer keys, %d in-game runs, %d failures."
			% [CASES.size(), count, stations, failures]
		)
	)
	quit(1 if failures else 0)
