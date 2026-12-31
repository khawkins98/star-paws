extends "res://puzzles/test/voice_driver.gd"
## Reach every station's lessons with actual keyboard and controller input.
## Check playback on the same Crew player as the cast and the spelling guides.

const Pilot := preload("res://game/pilot.gd")
const TUTORIALS := {0: 4, 9: 8, 18: 10}
const ROLES := ["ask", "help", "example"]
var station: Control


func _initialize() -> void:
	exercise.call_deferred()


func _entry() -> void:
	if not TUTORIALS.has(station.id):
		_heard("read" if station.charge else "ask")
		return
	var cue := "res://assets/audio/pip/%d.mp3" % TUTORIALS[station.id]
	_check(voice.playing and voice.stream and voice.stream.resource_path == cue, "timed pod count " + cue)
	if station.id == 0:
		_check(absf(voice.stream.get_length() - 7.79) < .1, "bridge tutorial starts at the pods")
		_check(absf(station.model.demo - 4.2) < .1, "first pod lights on the spoken two")


func _station(id: int) -> void:
	game._practice([id] as Array[int], true, false, false, false, 0)
	await process_frame
	station = game.station
	_check(station.heading.get_rendered_font_size() >= 28, "station title %d" % id)
	_check(not station.feedback, "no hint or explanation before an attempt")
	_entry()
	_play(station.again, true)
	_entry()
	_check(station.read_text != null, "full reading offered at station %d" % id)
	if not station.read_text:
		return
	if station.charge:
		_check(station.read_text.accessibility_name == "Stop reading", "target narration can be stopped")
		_play(station.read_text, false)
		_check(not voice.playing, "stop the target without restarting it")
	_play(station.read_text, false)
	_heard("read")
	_check(station.read_text.accessibility_name == "Stop reading", "stop control")
	_check(not station.helped and not game.support, "listen without marking assisted")
	_play(station.example, false)
	await process_frame
	_heard("example")
	_check(station.read_text.accessibility_name == "Read to me", "example stops the reading")
	_check(station.helped and not station.hints and game.support == Pilot.REQUESTED, "first hint stays available")
	if not station.lesson:
		return
	for role: String in ROLES:
		_play(station.lesson.buttons[role], true)
		_heard(role)
		_check(station.lesson.active == role, "highlight the spoken line")
		var line: Label = station.lesson.transcripts[role]
		_check(not line.text.is_empty() and line.text == station.q.audio[role + "_text"], "read along " + role)
		_check(
			line.get_rendered_font_size() >= 26 and line.get_line_count() <= line.get_visible_line_count(),
			"legible " + line.text
		)
	_press(JOY_BUTTON_B)
	_check(station.example.has_focus() and not voice.playing, "close example and stop voice")
	station._support(station.q.hint, true)
	if station.tips.text == station.q.hint:
		_check(station.feedback != null, "speaker for the visible hint %d" % id)
		if station.feedback:
			_heard("hint")
			_play(station.feedback, true)
			_check(not voice.playing and station.hints == 1, "stop the hint without advancing")
	else:
		_check(not station.feedback, "custom prompts have no mismatched recording")
		_heard("help")
	if station.try_with_pip:
		_play(station.try_with_pip, true)
		if not station.pip_guide:
			return
		_play(station.pip_guide.listen, false)
		_heard("read" if station.q.audio.get("read") else "ask")
		_press(JOY_BUTTON_B)
		_check(not voice.playing and station.main.visible, "return from guide stops voice")


func _recovery() -> void:
	game._practice([111] as Array[int], true, false, false, false, 0)
	await process_frame
	station = game.station
	_tap(station.again)
	await _toggle("Crew voices on")
	_check(not station.again.visible and root.gui_get_focus_owner() != null, "focus survives hiding replay")
	_tap(station.example)
	var lesson: Control = station.lesson
	_check(not voice.playing and lesson.transcripts.example.is_visible_in_tree(), "silent worked example")
	_check(not lesson.buttons.help.visible, "silent clues")
	await _toggle("Crew voices off")
	_tap(lesson.buttons.help)
	_heard("help")
	await _toggle("All sound on")
	_check(lesson.close.has_focus() and not lesson.buttons.help.visible, "focus survives hiding the clue speaker")
	await _toggle("All sound off")
	_tap(lesson.buttons.example)
	_heard("example")
	_tap(lesson.close)
	_tap(station.roster[1])
	_heard("help")
	_check(station.hints == 1 and not station.done and (game.support & Pilot.RETRY) != 0, "a miss gives a clue")
	_check(station.feedback and station.feedback.accessibility_name == "Read hint", "offer the exact printed hint")
	if not station.feedback:
		return
	var before: int = game.support
	_play(station.feedback, true)
	_heard("hint")
	_check(station.tips.text == station.q.hint and station.feedback.accessibility_name == "Stop reading", "follow hint")
	_tap(station.read_text)
	_heard("read")
	_tap(station.feedback)
	_heard("hint")
	_check(game.support == before and not station.done, "switch voices without changing progress")
	_tap(station.try_with_pip)
	var guide: Control = station.pip_guide
	_check(not voice.playing and guide.listen.accessibility_name == "Question", "guide names the original prompt")
	_tap(guide.listen)
	_heard("read" if station.q.audio.get("read") else "ask")
	_tap(guide.board.spots.sound0)
	_check(voice.stream.resource_path.begins_with("res://assets/audio/words/"), "switch to spelling")
	_tap(guide.listen)
	_heard("read" if station.q.audio.get("read") else "ask")
	_check(guide.board.aloud.is_empty(), "instruction stops letter highlights")
	_tap(guide.close)
	_tap(station.again)
	_tap(station.roster[0])
	_check(station.done and not voice.playing, "answer cuts off instruction")
	_check(not station.again.visible and not station.example.visible, "solved card retires the lesson")
	_check(station.feedback and station.feedback.accessibility_name == "Read explanation", "a spoken answer check")
	_play(station.feedback, false)
	_heard("why")
	_check(station.tips.text == station.q.why, "read the printed explanation")
	_tap(station.feedback)
	_check(not voice.playing, "stop the explanation")
	_tap(station.feedback)
	_heard("why")
	_check(station.read_text.accessibility_name == "Read it back", "read a solved spelling on the answer card")
	_play(station.read_text, true)
	_heard("completed")
	_tap(station.review)
	_check(not voice.playing and guide.listen.visible, "the completed line can be replayed")
	_tap(guide.listen)
	_heard("completed")
	_tap(guide.board.spots.both)
	_check(not voice.playing and not guide.listen.visible, "the writing task covers the word")
	_press(JOY_BUTTON_B)
	_check(station.next.has_focus(), "leave without reopening the lesson")


func _spelling_help() -> void:
	for id: int in [70, 75, 111]:
		game._practice([id] as Array[int], true, false, false, false, 0)
		await process_frame
		station = game.station
		if id == 75:
			station._support(station.q.hint, true)
		else:
			_tap(station.roster[1])
		var more: Button
		for button: Button in station.footer.find_children("*", "Button", true, false):
			if button.accessibility_name == "More help":
				more = button
		_play(more, true)
		_check(station.pip_guide and station.pip_guide.visible, "offer the builder first")
		_check(station.roster[0].theme_type_variation == &"BlueDeck", "practice before a reveal")
		_press(JOY_BUTTON_B)
		_tap(more)
		_check(station.roster[0].theme_type_variation == &"VioletDeck", "keep a further rescue available")


func _folding() -> void:
	game._practice([95] as Array[int], true, false, false, false, 2)
	await process_frame
	station = game.station
	_tap(station.roster[0])
	_tap(station.review)
	var guide: Control = station.pip_guide
	var board: Control = guide.board
	var strip: Dictionary = board.state.fold
	_check(guide.listen.accessibility_name == "Model step", "replay the model step, not the original prompt")
	_heard_clip("fold-filled")
	_tap(board.spots["pick%d" % ((strip.options.find(2) + 1) % 3)])
	_heard_clip("fold-retry")
	_check(not strip.shown and strip.marks, "retry gives a count without revealing the answer")
	_tap(guide.listen)
	_heard_clip("fold-filled")
	_tap(board.spots["pick%d" % strip.options.find(2)])
	_heard_clip("fold-join")
	_tap(board.spots.again)
	_heard_clip("fold-all")
	_tap(board.spots["pick%d" % strip.options.find(2)])
	_check(strip.chain == ["4/8", "2/4", "1/2"], "each strip keeps the amount")
	_heard_clip("fold-half")
	_tap(board.spots.again)
	_heard_clip("fold-filled")
	_tap(board.spots["pick%d" % strip.options.find(2)])
	_heard_clip("fold-split")
	_tap(board.spots.leave)
	_check(not voice.playing and not guide.listen.visible, "return to lights ends the strip explanation")
	_press(JOY_BUTTON_B)
	_check(not voice.playing and station.done and not station.helped, "a review preserves the independent win")


func _automatic() -> void:
	_check(not game.pilot.options.automatic_reading, "automatic reading is opt-in")
	await _toggle("Automatic reading off")
	for id: int in [0, 9, 18, 94, 111]:
		game._practice([id] as Array[int], true, false, false, false, 0)
		await process_frame
		station = game.station
		if TUTORIALS.has(id):
			_entry()
			game._practice([id] as Array[int], true, false, false, false, 1)
			await process_frame
			station = game.station
			_heard("read")
			_check(station.model.demo > 0, "automatic reading keeps the pod animation")
			continue
		if not station.read_text:
			_check(false, "automatic reading needs the complete question")
			return
		_heard("read")
		var button: Button = station.read_text
		_check(button.get_node("Caption").text == "Stop reading", "clear stop label")
		_tap(button)
		_check(not voice.playing and button.accessibility_name == "Read to me", "stop the long reading")
		_tap(button)
		_heard("read")
		_tap(station.again)
		_heard("ask")
		_check(not station.helped and not game.support, "read and stop without a penalty")
		_tap(station.try_with_pip)
		var listen: Button = station.pip_guide.listen
		_tap(listen)
		_heard("read")
		_check(listen.accessibility_name == "Stop reading", "stop while following a model")
		_tap(listen)
		_check(not voice.playing and listen.accessibility_name == "Question", "guide stops the reading")
		if id == 111:
			var builder: Control = station.pip_guide.board
			_tap(builder.spots["pick%d" % builder.options.find(builder.word)])
			_check(not voice.playing and listen.accessibility_name == "Question", "one step keeps the gap")
			_tap(builder.spots["pick%d" % builder.spellings.find(builder.word)])
			_heard("completed")
			_tap(listen)
			_check(not voice.playing and listen.accessibility_name == "Read it back", "stop the completed line")
			_tap(station.pip_guide.close)
			_tap(button)
			_heard("read")
			_tap(station.try_with_pip)
			_heard("completed")
		_tap(station.pip_guide.close)
		_tap(station.roster[1])
		_heard("hint")
		_check(station.read_text.accessibility_name == "Read to me", "hint and question controls are separate")
		_tap(station.roster[0])
		_heard("why")
		_check(station.next.has_focus(), "explanation does not block moving on")
		if id == 111:
			_tap(station.review)
			_heard("completed")
			_tap(station.pip_guide.close)
			_check(not voice.playing and station.next.has_focus(), "leave the completed sentence")
		_tap(station.next)
		_check(not voice.playing, "next stops the explanation")
		await process_frame
	game._practice([111] as Array[int], true, false, false, false, 0)
	await process_frame
	station = game.station
	_tap(station.roster[1])
	_heard("hint")
	await _toggle("All sound on")
	_check(not voice.playing and not station.feedback.visible, "mute the printed hint")
	await _toggle("All sound off")
	_tap(station.roster[2])
	_check(not station.feedback, "a second visual rescue retires the first hint")
	_tap(station.read_text)
	await _toggle("All sound on")
	_check(not station.read_text.visible and not voice.playing, "mute during reading")
	await _toggle("All sound off")
	_check(station.read_text.accessibility_name == "Read to me", "no stale playback state")
	_tap(station.read_text)
	await _toggle("Automatic reading on")
	_check(not game.pilot.options.automatic_reading and not voice.playing, "return to manual reading")


func _interruption() -> void:
	game._practice([0] as Array[int], true, false, false, false, 0)
	await process_frame
	station = game.station
	_tap(station.example)
	station.model._process(10)
	_check(station.model.lit == 0, "no counting behind the worked example")
	_press(JOY_BUTTON_B)
	_press(JOY_BUTTON_START)
	station.model._process(10)
	_check(game.overlay == "pause" and station.model.lit == 0, "pause freezes a delayed count")
	_press(JOY_BUTTON_B)
	station.model._process(10)
	_check(station.model.lit == 1, "the count resumes on the visible puzzle")
	game._practice([31] as Array[int], true, false, false, false, 0)
	await process_frame
	station = game.station
	_tap(station.try_with_pip)
	var board: Control = station.pip_guide.board
	_tap(board.spots[board.first])
	_press(JOY_BUTTON_START)
	await process_frame
	_check(game.overlay == "pause" and not voice.playing, "pause cancels a pending stock instruction")
	_press(JOY_BUTTON_B)


func _natural_end() -> void:
	game._practice([1] as Array[int], true, false, false, false, 0)
	await process_frame
	station = game.station
	if not station.read_text:
		return
	_tap(station.read_text)
	_heard("read")
	# The mixer advances in real time even when the game uses fixed steps.
	var until := Time.get_ticks_msec() + 15000
	while voice.playing and Time.get_ticks_msec() < until:
		OS.delay_msec(15)
		await process_frame
	await process_frame
	_check(not voice.playing and station.read_text.accessibility_name == "Read to me", "natural end")
	_tap(station.read_text)
	_heard("read")
	game._go("quick")
	_check(not voice.playing, "changing screens stops the question")


func exercise() -> void:
	game = Game.instantiate()
	game.pilot.path = "user://examples-%d.json" % OS.get_process_id()
	game.pilot.can_write = false
	game.pilot.options.reduced = true
	root.add_child(game)
	voice = game.sound.voice
	for id in game.pilot.atlas.items.size():
		await _station(id)
	await _recovery()
	await _spelling_help()
	await _folding()
	await _interruption()
	await _automatic()
	await _natural_end()
	await preload("res://smoke/teardown.gd").close(game)
	print("Lesson voices. %d checks, %d failures." % [checks, failed])
	quit(1 if failed else 0)
