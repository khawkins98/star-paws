extends SceneTree

## Exercise the same station and guide used in story and practice. For an
## illustrated run, append -- /path/to/existing/directory with a display.
const UI := preload("res://ui/kit.gd")
const Station := preload("res://puzzles/station.tscn")
const Spelling := preload("res://puzzles/pip/spelling.gd")

# Independently check the recovered line, including capitals, punctuation
# and where the gaps belong. A new story variation needs a new check.
const READ_BACK := {
	58:
	[
		"I can hear a bell.",
		"We are here at the tower.",
		"Stand right here on the star.",
		"Now I hear a tiny sneeze between the beeps!"
	],
	70:
	[
		"I can whisper to the caller.",
		"Keep the tuba quiet.",
		"Try a gentle hello.",
		"Sing softly to the caller."
	],
	75:
	[
		"One family, two families.",
		"One baby, two babies.",
		"Pip needs three copies to reach the whole valley.",
		"Three cities have called us back."
	],
	78:
	[
		"Their ships are waiting for directions.",
		"They’re waiting for us.",
		"Over there, beside the red pole!",
		"Look at their flags."
	],
	111:
	[
		"Can I see your wing?",
		"Bit offers it a juicy pear from the fruit bowl.",
		"Read to me at night.",
		"I brought this for you.",
		"Come down! There’s room for you here.",
		"Can I have one too?",
		"It feels so weak.",
		"You can write your answer on my sleeve."
	],
	148:
	[
		"Aim the light across the sea.",
		"Turn the mirror to the right.",
		"How many beams? Just one.",
		"Fit the new panel.",
		"Guide the beam through the gap.",
		"Aim for the hole in the rock.",
		"Can we have some peace and quiet while I aim?"
	]
}

var count := 0
var checks := 0
var failed := 0
var shots := ""
var tag := ""


func _initialize() -> void:
	if OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		shots = OS.get_cmdline_user_args()[0]
	_run.call_deferred()


func _check(rule: bool, message: String) -> void:
	checks += 1
	if not rule:
		failed += 1
		printerr("FAIL. ", tag, " ", message)


func _capture(name_in: String) -> void:
	if shots:
		await RenderingServer.frame_post_draw
		var path := shots.path_join("%s-%s.jpg" % [tag, name_in])
		_check(root.get_texture().get_image().save_jpg(path, .95) == OK, "capture " + name_in)


func _tap(control: Control, drop := Vector2.ZERO) -> void:
	var mouse := InputEventMouseButton.new()
	mouse.position = control.get_global_rect().get_center()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	root.push_input(mouse, true)
	if not drop.is_zero_approx():
		var move := InputEventMouseMotion.new()
		move.relative = drop - mouse.position
		move.position = drop
		move.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(move, true)
		mouse.position = drop
	mouse.pressed = false
	root.push_input(mouse, true)


func _legibility(text: String, space: float, px: int) -> void:
	var width := UI.BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	_check(width <= space, "enough room at %d px for %s" % [px, text])


func _try(board: Spelling) -> void:
	var q := board.answer
	var plurality := board.job == 75
	var dial := board.job == 70
	if plurality:
		_check(board._stem()[-1] in ["b", "p", "t", "l"], "consonant before y")
		_tap(board.spots.lift)
		_check(board.state.step == 1, "tap to remove y")
		await _capture("lift")
	if dial:
		var joined := "".join(board.label.parts)
		_check(("sof" if q == "softly" else "") + joined == q, "chunks rebuild correct spelling")
	if not dial and not plurality:
		_check(board.options.size() in [2, 3], "contrast choices")
		for i in board.options.size():
			var choice: String = board.options[i]
			_check(board.pictures[i].subject == choice, "meaning belongs to picture")
			_legibility(Spelling.Words.MEANING[choice][0], board._card(i).size.x - 26, 26)
	_tap(board.spots.clue)
	_check(board.state.clue and not board.complete(), "reveal without solving")
	await _capture("example")
	_tap(board.spots.clue)
	_check(not board.state.clue, "cover again")
	for attempt in 2:
		var phase: int = board.state.step
		var options := board.spellings if board._sounds_alike() and phase == 1 else board.options
		var goal := q.to_lower()
		if dial or plurality:
			options = options[phase]
			goal = board._target()
			if dial:
				var example: String = board.label.models[phase]
				if phase == 1 or q == "softly":
					_check(example.ends_with(goal), "same ending on model")
				else:
					_check(example.begins_with(goal), "same start on model")
		var slot := options.find(goal)
		_check(slot >= 0 and options.count(goal) == 1, "one possible match")
		if slot < 0:
			return
		for i in options.size():
			if i == slot:
				continue
			_tap(board.spots["pick%d" % i])
			_check(board.state.step == phase, "support without placing a wrong tile")
			_check(board.state.clue != board._sounds_alike(), "no automatic spelling reveal")
			_check(board.note != "" and board.result() == "", "no automatic solution")
			_legibility(board.note, 861, 22)
		await _capture("contrast%d" % phase)
		var button := board.spots["pick%d" % slot]
		if attempt == 1:
			_tap(button, board.global_position + Vector2(1020, 144))
		else:
			_tap(button)
		if board._sounds_alike() and not phase:
			_check(not board.complete() and not board.result(), "meaning alone cannot complete a spelling")
			if board.word in ["see", "sea"]:
				_check(board._chunk("see") == "ee" and board._chunk("sea") == "ea", "recall ee or ea")
			for j in board.pictures.size():
				_check(board.pictures[j].visible == (board.options[j] == board.word), "one meaning remains")
		if board.complete():
			break
		await _capture("placed")
	_check(board.complete() and board.result() == q, "finish by choosing the missing part")
	_legibility(board.help, 861, 22)
	_legibility(board.message.replace("___", q), 922 if dial or plurality else 1324, 28)
	await _capture("read")
	_tap(board.spots.undo)
	_check(not board.complete(), "undo completion")
	_tap(board.spots.reset)
	_check(board.state == board.fresh(), "fresh start")
	_tap(board.spots.undo)
	_check(board.state != board.fresh(), "restore draft before reset")


func _station(bank: Dictionary, id: int, index: int) -> void:
	tag = "%d-%d" % [id, index]
	count += 1
	var station := Station.instantiate()
	station.theme = UI.theme()
	root.add_child(station)
	station.setup(bank, id, index, false, false, 0, 1, true)
	await process_frame
	var order: Array = station.numbers.duplicate()
	_check(station.try_with_pip.accessibility_name == "Build word", "visible support")
	var has_clue: bool = station.q.has("evidence")
	_check((station.find_clues != null) == has_clue, "passage clues remain available")
	if index == 0:
		await _capture("station")
	if has_clue:
		station.reading_passage._toggle(0)
		_tap(station.find_clues)
		_check(station.reading_passage.showing, "open clues")
	_tap(station.roster[1])
	_check(station.mistakes == [1], "try an alternative")
	await process_frame
	if index == 0:
		await _capture("miss")
	_tap(station.try_with_pip)
	await process_frame
	var guide = station.pip_guide
	_check(guide and guide.visible and not station.main.visible, "enter from station after retry")
	if not guide:
		station.free()
		return
	var board: Spelling = guide.board
	var sides := board.options.duplicate(true)
	_check(board.message.replace("___", board.answer) == READ_BACK[id][index], "sentence in context")
	_check(board.result().is_empty() and not board.complete(), "independent decision")
	_check(guide.prompt.get_line_count() <= guide.prompt.get_visible_line_count(), "prompt fits")
	_check(guide.prompt.get_rendered_font_size() >= 22, "readable prompt")
	_check(guide.ask.get_rendered_font_size() >= 22, "readable instruction")
	await _capture("start")
	await _try(board)
	var state := board.snapshot()
	_tap(guide.close)
	_check(station.main.visible and not station.done and station.helped, "leave with the job open")
	_check(station.mistakes == [1] and station.roster[1].disabled, "prior choice stays put")
	_check(station.numbers == order, "no reshuffle")
	if has_clue:
		var paper: RichTextLabel = station.reading_passage
		_check(paper.inked == [0] and paper.showing, "keep own marks and Pip’s")
	_tap(station.try_with_pip)
	_check(guide.visible and board.snapshot() == state, "restore after leaving")
	_tap(guide.close)
	_tap(station.roster[0])
	_check(station.done, "only player selection completes the puzzle")
	await process_frame
	if index == 0:
		await _capture("success")
	await _review(station)
	_check(guide == station.pip_guide and board.options == sides, "stable positions on review")
	station.queue_free()
	await process_frame


func _review(station: Control) -> void:
	var assisted: bool = station.helped
	_tap(station.review)
	await process_frame
	var guide = station.pip_guide
	_check(guide and guide.visible, "See why opens")
	if not guide:
		return
	var board: Spelling = guide.board
	_check(board.complete() and board.result() == station.q.choices[0], "review exact answer")
	_check("___" not in guide.prompt.text, "review filled sentence")
	_check(guide.prompt.get_line_count() <= guide.prompt.get_visible_line_count(), "review fits")
	_check(guide.prompt.get_rendered_font_size() >= 22, "readable review")
	_check(guide.close.has_focus(), "focus on exit")
	if not assisted:
		await _capture("why")
	if board.word in ["see", "sea"]:
		await _paired(board, guide)
	_tap(board.spots.reset)
	_check(not board.complete() and station.done, "review can replay with no effect on result")
	_tap(guide.close)
	_check(station.helped == assisted and station.done, "review never counts as help")
	_check(station.next.has_focus(), "focus returns to next")


func _paired(board: Spelling, guide: Control) -> void:
	var order := "seesea" if board.word == "see" else "seasee"
	var restored: String = guide.prompt.text
	_tap(board.spots.both)
	await process_frame
	_check(guide.prompt.text != restored and not board.complete(), "fresh line hides both spellings")
	_check(not board.pictures[0].visible and not board.pictures[1].visible, "no picture matching")
	await _capture("both")
	for c in order.left(3):
		_tap(board.spots["add_" + c])
	_check(board.state.draft == order.left(3), "first word by tapping")
	for c in order.left(3):
		_tap(board.spots["add_" + c])
	_check(board.state.draft == order.left(5) and not board.complete(), "keep the correct part")
	await _capture("both-help")
	_key(KEY_BACKSPACE)
	_check(board.state.draft == order.left(4), "undo one letter")
	_key(KEY_E)
	_key(KEY_A if order[-1] == "a" else KEY_E)
	_check(board.written() and board.complete(), "both words by keyboard")
	await _capture("both-done")
	_tap(board.spots.switch)
	for c in order.right(3) + order.left(3):
		_tap(board.spots["add_" + c])
	_check(board.written(), "another context in reverse order")
	_tap(board.spots.pictures)
	_check(guide.prompt.text == restored and not board.writing(), "return to review")


func _independent(bank: Dictionary, id: int) -> void:
	tag = "%d-0" % id
	var station := Station.instantiate()
	station.theme = UI.theme()
	root.add_child(station)
	station.setup(bank, id, 0, false, false, 0, 1, true)
	await process_frame
	_tap(station.roster[0])
	_check(not station.helped and station.done, "independent success")
	await _review(station)
	station.queue_free()
	await process_frame


func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	for pressed: bool in [true, false]:
		event.pressed = pressed
		root.push_input(event, true)


# Start a model before seeing the puzzle. Exercise real focus transitions
# with the keyboard while the letters are still moving.
func _keyboard(bank: Dictionary, id: int) -> void:
	tag = "%d-keys" % id
	UI.pad = true
	var station := Station.instantiate()
	station.theme = UI.theme()
	root.add_child(station)
	station.setup(bank, id, 0, false, false, 0, 1, true)
	station.model_first()
	await process_frame
	var guide = station.pip_guide
	var board: Spelling = guide.board
	board.reduced = false
	_check(board.spots[board.first].has_focus(), "focus on first piece")
	if id == 75:
		_key(KEY_ENTER)
		await process_frame
		_check(board.state.step == 1 and board.spots.pick0.has_focus(), "next tile after lifting y")
	for step in 2:
		var homophone := board._sounds_alike()
		var tiles: Array = board.options if homophone else board.options[board.state.step]
		if homophone and board.state.step == 1:
			tiles = board.spellings
		var slot := tiles.find(board.word if homophone else board._target())
		for i in 2:
			_key(KEY_LEFT)
		for i in slot:
			_key(KEY_RIGHT)
		_check(board.spots["pick%d" % slot].has_focus(), "reach tile with arrow keys")
		_key(KEY_ENTER)
		await process_frame
		if board.complete():
			break
	_check(board.complete() and guide.close.has_focus(), "ready to return")
	_key(KEY_ENTER)
	await process_frame
	_check(station.main.visible and not station.done, "still choose a word on the puzzle")
	station.queue_free()
	await process_frame
	UI.pad = false


func _run() -> void:
	UI.reduced = true
	for choice: String in Spelling.Words.MEANING:
		var cues: Array = Spelling.letter_starts[choice]
		var clip: AudioStream = load("res://assets/audio/words/%s.mp3" % choice.replace("’", ""))
		_check(cues.size() == choice.length(), "every letter spoken in " + choice)
		var previous := 0.0
		for time: float in cues:
			_check(time > previous and time < clip.get_length(), "cue within recording " + choice)
			previous = time
	var bank: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/atlas.json"))
	for id: int in Spelling.CARDS:
		var cards: Array = bank.items[id].variants
		_check(READ_BACK[id].size() == cards.size(), "check every variation")
		for i in cards.size():
			await _station(bank, id, i)
		await _independent(bank, id)
		await _keyboard(bank, id)
	print("Spelling workshop. %d cards, %d checks, %d failures." % [count, checks, failed])
	quit(1 if failed else 0)
