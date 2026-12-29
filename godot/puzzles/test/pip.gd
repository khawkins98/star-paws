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
	52,
	53,
	82,
	85,
	86,
	89,
	92,
	93,
	94,
	95,
	96,
	98,
	99,
	101,
	102,
	103,
	104,
	105,
	106,
	107,
	139,
	140,
	141,
	143,
	145,
	149,
	151,
	152,
	156,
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
	93: 7,
	95: 2,
	98: 59,
	101: 50,
	102: 5,
	104: 11,
	151: 3,
	106: 34,
	139: 6,
	140: 4,
	141: 5,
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
	if board.first == "compare_parts":
		return "split%d" % board.groups
	if board is Guide.Lights:
		return "assist"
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
			if board is Guide.Lights:
				_lights(board, q.visual)
				_check(board.state == opening and board.history.is_empty(), "independent rerun")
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
	_check(count >= 2273, "expected every supported variant")
	_check(Guide.match_card(50, "A different story with 123.") == null, "unfamiliar template")


func _lights(board: Guide.Lights, visual: Dictionary) -> void:
	_check(board.total == visual.total and board.start_lit == visual.lit, "match station diagram")
	_check(board.result().is_empty(), "no answer on entry")
	var last := board.total - 1
	for i in range(last, -1, -1):
		var id := "cell%d" % i
		var cell := board.area(id)
		_check(cell.size == board.area("cell0").size, "equal parts")
		_check(cell.size.x >= 90 and cell.size.y >= 120, "large tap area")
		_check(board._lit(i) == (i < visual.lit), "follow the original light pattern")
		board._activate(id)
		if i == last:
			board._activate(id)
			_check(not board.note.is_empty() and board.history.size() == 1, "no double counting")
		_check(board.state.counted.size() == board.total - i, "each panel counted once")
	_check(board._whole() and not board.complete(), "counting the whole leaves a second move")
	var counted := board.state.duplicate(true)
	var half := board.job == Guide.Lights.HALF
	var shade := board.job == Guide.Lights.SHADE
	board._activate("cell0" if half or shade else "cell%d" % last)
	_check(board.state == counted and not board.note.is_empty(), "address a mix-up and keep the count")
	if half:
		_check(board._bright() == 1 and board.help.contains("1"), "include the original light")
		# A completely lit valve can be corrected one section at a time.
		board._commit("cell0", board.area("cell%d" % last).get_center(), true)
		_check(board._bright() == board.total and not board.complete(), "half can overshoot")
		board._activate("assist")
		_check(board._bright() == board.total - 1, "help shows how to reduce")
		board._activate("undo")
		board._activate("undo")
		_check(board.state == counted, "undo entire sweep")
	for i in range(last, -1, -1):
		if half and i <= last / 2:
			continue
		if not half and shade == board._lit(i):
			continue
		board._activate("cell%d" % i)
		if board.complete():
			break
	_check(board.complete(), "solve in reverse order")
	if half:
		_check(board._bright() * 2 == board.total and board._lit(0), "match both sets")
	var answer := board.result()
	board._activate("assist")
	_check(board._split == 1.0 and board.result() == answer, "still check keeps answer")
	for frame in 21:
		var columns := [0, 0]
		var cells: Array[Rect2] = []
		for i in board.total:
			var row := int(board._lit(i))
			var rect := board._window_rect(i, columns[row], frame / 20.)
			_check(Rect2(42, 110, 884, 199).encloses(rect), "panel remains inside the frame")
			if half and frame == 20:
				var pair := board._window_rect(0, columns[row], 1)
				_check(rect.get_center().x == pair.get_center().x, "each sun aligned with a moon")
			columns[row] += 1
			for previous in cells:
				_check(not rect.intersects(previous), "lights stay countable during comparison")
			cells.append(rect)
		_check(columns[1] == board._bright() and columns[0] + columns[1] == board.total, "both rows")
	board._activate("undo")
	_check(board._split == 0.0, "still check reversible")
	for _undo in board.history.size():
		board._activate("undo")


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
		93, 95, 141:
			var last := "cell%d" % (board.total - 1)
			_gesture(board, last, Vector2(704, -80))
			_check(board.state == copy, "aborted swipe leaves the count alone")
			_gesture(board, last, board.area("cell0").get_center())
			_check(board._whole() and not board.complete(), "one swipe ends at the whole")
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


func _fraction_controls(board: Guide.Lights) -> void:
	board.reduced = false
	var last := board.total - 1
	board.focus_first()
	for i in board.total:
		_check(board.spots["cell%d" % i].has_focus(), "focus reaches the next panel")
		_joy(JOY_BUTTON_A)
		await process_frame
	_check(board._whole() and not board.complete(), "repeated pad count stops at the whole")
	_check(board._transfer == last and not board._top, "whole goes to the bottom number")
	await create_timer(.18).timeout
	await _capture("bottom")
	_joy(JOY_BUTTON_DPAD_LEFT)
	_check(board.spots["cell%d" % (last - 1)].has_focus(), "choose the next panel manually")
	for _undo in board.history.size():
		board._activate("undo")
	var end := board.ROW.end + Vector2(17, -76)
	_gesture(board, "cell0", end)
	_check(board._whole() and board.history.size() == 1, "allow a little finger travel")
	var first := 0
	var stop := board.start_lit - 1
	if board.job == Guide.Lights.HALF:
		_gesture(board, "cell1", end)
		_check(board._bright() == board.total and board.help.contains("off"), "guide through overshoot")
		await _capture("full")
		first = last
		stop = board.total / 2
	elif board.job == Guide.Lights.SHADE:
		first = board.start_lit
		stop = last
	_gesture(board, "cell%d" % first, board.area("cell%d" % stop).get_center())
	_check(board.complete() and board._transfer == stop and board._top, "swipe the chosen parts")
	await create_timer(.2).timeout
	await _capture("top")
	# Both directions can be interrupted. Undoing back into an active task
	# always puts the windows exactly over their original hit areas.
	_gesture(board, "assist", board.area("assist").get_center())
	await create_timer(.17).timeout
	await _capture("sorting")
	board._activate("undo")
	board._activate("undo")
	_check(board._split == 0 and not board.complete(), "undo during animation")
	for _undo in board.history.size():
		board._activate("undo")
	board.reduced = true
	_keyboard(KEY_RIGHT)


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
	if board is Guide.Lights:
		await _fraction_controls(board)
	for i in 20:
		board._activate(_next(board))
		if i == 2 and not board.complete():
			await _capture("middle")
		if board is Guide.Lights and i == board.total - 1:
			await _capture("counted")
		if i == 5 and board is Guide.ReadClock:
			await _capture("half")
		if board.complete():
			break
	await _capture("complete")
	_check(board.result() == station.q.choices[0] and not station.done, "leave the answer to the player")
	if board is Guide.Lights:
		await process_frame
		_check(guide.close.has_focus(), "route back after completing fraction")
		_check(_reachable(guide.close, board.spots[board.first]), "D-pad can compare")
		board.reduced = false
		_gesture(board, board.first, board.area(board.first).get_center())
		await create_timer(.61).timeout
		_check(board._split == 1.0 and board.complete(), "fraction comparison settles")
		await _capture("compare")
		board.reduced = true
		board._activate("undo")
		_check(board._split == 0.0 and board.complete(), "undo comparison")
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
		if "--fractions" in OS.get_cmdline_user_args() and id not in Guide.Lights.CARDS:
			continue
		if "--clock" in OS.get_cmdline_user_args() and id not in [45, 102, 151]:
			continue
		if "--edges" in OS.get_cmdline_user_args():
			if not id in EDGE_EXAMPLES:
				continue
			game.pilot.counts[str(id)] = EDGE_EXAMPLES[id]
		if shots or id in [32, 45, 50, 51, 53, 93, 95, 98, 102, 103, 107, 141, 145, 151, 158]:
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
