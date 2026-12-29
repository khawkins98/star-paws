extends SceneTree

## Exercise the same spelling buttons, voice bus and settings as Quick play.
## The mixer follows real time even when the rest of the test uses --fixed-fps.
const Game := preload("res://game/game.tscn")
const Spelling := preload("res://puzzles/pip/spelling.gd")
const DIRECTIONS := [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]
const PAD := [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN]
const KEYS := [KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN]
var game: Node
var board: Spelling
var voice: AudioStreamPlayer
var crew: int
var checks := 0
var failed := 0


func _initialize() -> void:
	exercise.call_deferred()


func _check(ok: bool, rule: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL. ", rule)


func _tap(control: Control) -> void:
	_check(control.is_visible_in_tree(), "visible " + control.accessibility_name)
	var event := InputEventMouseButton.new()
	event.position = control.get_global_rect().get_center()
	event.button_index = MOUSE_BUTTON_LEFT
	for down: bool in [true, false]:
		event.pressed = down
		root.push_input(event, true)


func _press(code: int, pad := true) -> void:
	var event: InputEvent
	if pad:
		event = InputEventJoypadButton.new()
		event.button_index = code
	else:
		event = InputEventKey.new()
		event.keycode = code
	for down: bool in [true, false]:
		event.pressed = down
		root.push_input(event, true)


# Find a directional route through the actual layout, then drive it with
# keys or pad events. No direct focus assignment or button signal emission.
func _play(target: BaseButton, pad: bool) -> void:
	var start := root.gui_get_focus_owner()
	var paths := {start: []}
	var queue := [start]
	while not queue.is_empty() and not paths.has(target):
		var current: Control = queue.pop_front()
		if not current:
			continue
		for side: Side in DIRECTIONS:
			var next := current.find_valid_focus_neighbor(side)
			if next and not paths.has(next):
				paths[next] = paths[current] + [side]
				queue.append(next)
	_check(paths.has(target), "directional route to " + target.accessibility_name)
	if not paths.has(target):
		for item: Control in paths:
			printerr("Reachable: ", item.accessibility_name if item else "(none)", " ", paths[item])
		return
	for side: int in paths[target]:
		_press(PAD[side] if pad else KEYS[side], pad)
	_check(target.has_focus(), "focus reaches " + target.accessibility_name)
	if target.has_focus():
		_press(JOY_BUTTON_A if pad else KEY_ENTER, pad)


func _playing(word: String) -> void:
	var path := "res://assets/audio/words/%s.mp3" % word.replace("’", "")
	_check(voice.playing and voice.stream and voice.stream.resource_path == path, "play " + word)
	_check(board.aloud == word and board.player == voice, "follow " + word)
	_check(board.letter_index == -1, "start before the first letter of " + word)


func _open(id: int, variant: int) -> void:
	game._practice([id] as Array[int], false, false, false, false, variant)
	await process_frame
	_tap(game.station.try_with_pip)
	await process_frame
	board = game.station.pip_guide.board


func _catalogue() -> void:
	var heard: Dictionary[String, bool] = {}
	for id: int in [58, 78, 111, 148]:
		for i in game.pilot.atlas.items[id].variants.size():
			await _open(id, i)
			for j in board.options.size():
				var word: String = board.options[j]
				var button := board.spots["sound%d" % j]
				_check(button.accessibility_name == "Spell " + word, "identify " + word)
				if id == 78 and i == 0:
					_play(button, true)
				else:
					_tap(button)
				_playing(word)
				_check(board.state.step == 0 and not board.complete(), "listen without choosing " + word)
				heard[word] = true
			_tap(game.station.pip_guide.close)
			_check(not voice.playing and board.aloud.is_empty(), "leaving stops the word")
	for word: String in Spelling.Words.MEANING:
		_check(heard.has(word), "a playable button for " + word)


func _toggle(label: String) -> void:
	_press(JOY_BUTTON_START)
	await process_frame
	_check(game.overlay == "pause" and not voice.playing, "pause interrupts speech")
	for caption: String in ["Settings", label]:
		var found := false
		for btn: Button in game.modal.find_children("*", "Button", true, false):
			if btn.is_visible_in_tree() and btn.accessibility_name == caption:
				_tap(btn)
				found = true
				break
		_check(found, "find " + caption)
		await process_frame
	_press(JOY_BUTTON_B)
	_press(JOY_BUTTON_B)
	await process_frame
	_check(game.overlay.is_empty(), "return to the lesson")


func _wait_for_letter() -> void:
	var limit := Time.get_ticks_msec() + 5500
	while voice.playing and board.letter_index < 0 and Time.get_ticks_msec() < limit:
		OS.delay_msec(8)
		await process_frame
	_check(board.letter_index == 0 and voice.playing, "interrupt while the first letter is lit")


func _listen() -> void:
	var indices: Array[int] = []
	var peak := -200.0
	var limit := Time.get_ticks_msec() + 9000
	while voice.playing and Time.get_ticks_msec() < limit:
		peak = maxf(peak, AudioServer.get_bus_peak_volume_left_db(crew, 0))
		if board.letter_index >= 0 and not indices.has(board.letter_index):
			indices.append(board.letter_index)
		OS.delay_msec(8)
		await process_frame
	await process_frame
	_check(peak > -50.0, "signal on Crew bus")
	_check(indices == [0, 1, 2], "three letters lit in order, got " + str(indices))
	_check(not voice.playing and board.aloud.is_empty() and board.letter_index == -1, "natural end")


func _replay() -> void:
	await _open(111, 0)
	var first := board.spots.sound0
	var second := board.spots.sound1
	_play(first, false)
	_playing(board.options[0])
	_play(second, true)
	_playing(board.options[1])
	await _wait_for_letter()
	await _toggle("All sound on")
	_check(AudioServer.is_bus_mute(crew) and not first.visible and not second.visible, "mute")
	_check(board.aloud.is_empty() and board.letter_index == -1, "cancel highlights")
	var current := root.gui_get_focus_owner()
	_check(current and current.is_visible_in_tree(), "focus remains available after hiding Spell")
	await _toggle("All sound off")
	_check(not AudioServer.is_bus_mute(crew) and first.visible and second.visible, "unmute")
	_tap(second)
	_playing(board.options[1])
	await _listen()
	_check(board.state.step == 0 and not game.station.done, "leave the puzzle for the player")
	_tap(game.station.pip_guide.close)
	_tap(game.station.roster[0])
	await process_frame
	_check(game.station.done, "correct answer")
	_tap(game.station.review)
	await process_frame
	await _toggle("Crew voices on")
	_check(AudioServer.is_bus_mute(crew) and not first.visible, "disable spelling during review")
	await _toggle("Crew voices off")
	_check(not AudioServer.is_bus_mute(crew) and first.visible, "restore spelling during review")
	_play(first, true)
	_playing(board.options[0])
	_press(JOY_BUTTON_B)
	_check(not voice.playing and game.station.next.has_focus(), "back stops playback and restores focus")


func exercise() -> void:
	game = Game.instantiate()
	game.pilot.path = "user://words-%s.json" % OS.get_process_id()
	game.pilot.can_write = false
	game.pilot.options.reduced = true
	root.add_child(game)
	voice = game.sound.voice
	crew = AudioServer.get_bus_index("Crew")
	await _replay()
	await _catalogue()
	game.queue_free()
	await process_frame
	OS.delay_msec(200)
	await process_frame
	print("Word voices. %d checks, %d failures." % [checks, failed])
	quit(1 if failed else 0)
