extends "res://puzzles/test/voice_driver.gd"

## Exercise the same spelling buttons, voice bus and settings as Quick play.
## The mixer follows real time even when the rest of the test uses --fixed-fps.
const Spelling := preload("res://puzzles/pip/spelling.gd")
var board: Spelling
var crew: int


func _initialize() -> void:
	exercise.call_deferred()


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


func _blend(pad := false) -> void:
	var spot: BaseButton = board.spots.get("blend")
	_check(spot != null and spot.is_visible_in_tree(), "sound out " + board.word)
	if not spot:
		return
	var before := board.snapshot()
	if pad:
		_play(spot, true)
	else:
		_tap(spot)
	_heard("blend")
	_check(board.snapshot() == before, "listen without a move")


func _catalogue() -> void:
	var heard: Dictionary[String, bool] = {}
	for id: int in Spelling.CARDS:
		for i in game.pilot.atlas.items[id].variants.size():
			await _open(id, i)
			_blend(i == 0)
			for j in board.options.size() if board._sounds_alike() else 0:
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
			if id == Spelling.PLURAL:
				_tap(board.spots.lift)
			else:
				var correct: int = (
					board.options.find(board.word) if board._sounds_alike()
					else board.options[0].find(board._target())
				)
				_tap(board.spots["pick%d" % correct])
			_check(board.state.step == 1, "the next part of " + board.word)
			_blend()
			var choices: Array = board.spellings if board._sounds_alike() else board.options[1]
			var target := board.word if board._sounds_alike() else board._target()
			var other := (choices.find(target) + 1) % choices.size()
			_tap(board.spots["pick%d" % other])
			_check(not board.complete() and not board.note.is_empty(), "a missed letter leaves the builder open")
			if board.word in ["see", "sea"]:
				_check(game.station.q.audio.get("contrast") == "tip-" + board.word, "eyes and salt water differ")
			_heard("contrast" if game.station.q.audio.has("contrast") else "blend")
			var guide: Control = game.station.pip_guide
			_check(guide.listen.accessibility_name == "Question", "no filled line before the word is built")
			_tap(board.spots["pick%d" % choices.find(target)])
			await process_frame
			_check(board.complete() and not game.station.done, "build without scoring")
			_check(guide.prompt.text == board.message.replace("___", board.answer), "the sentence matches the spelling")
			_check(guide.listen.accessibility_name == "Read it back", "read the filled line")
			_play(guide.listen, true)
			_heard("completed")
			_tap(board.spots.undo)
			_check(not voice.playing and guide.listen.accessibility_name == "Question", "undo restores the gap")
			_tap(game.station.pip_guide.close)
			_check(not voice.playing and board.aloud.is_empty(), "leaving stops the word")
	for word: String in Spelling.Words.MEANING:
		_check(heard.has(word), "a playable button for " + word)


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
	_check(not board.spots.blend.visible, "mute the blend too")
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
	_check(not board.spots.blend.visible, "disable the blend during review")
	await _toggle("Crew voices off")
	_check(not AudioServer.is_bus_mute(crew) and first.visible, "restore spelling during review")
	_blend(true)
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
