extends SceneTree
## --headless --audio-driver Dummy --script res://radio/test/suite.gd
## Run again on a 1600 × 900 display to include native emulated touch.

const Radio := preload("res://radio/radio.gd")
const Book := preload("res://radio/messages.gd")
const Repairs := preload("res://radio/repair.gd")
const Answers := preload("res://radio/test/answers.gd")
const UI := preload("res://ui/kit.gd")

var checks := 0
var failures := 0
var radio: Radio
var changes: Array[Dictionary] = []
var rewards: Array[int] = []
var speech: Array[int] = []
var lessons: Array[String] = []
var spells: Array[String] = []
var sounds: Array[String] = []
var left := false


func _initialize() -> void:
	_run.call_deferred()


func _check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		if failures < 40:
			printerr("FAILED: ", label)


func _run() -> void:
	root.size = Vector2i(1600, 900)
	UI.reduced = true
	_bank()
	_invalid_saves()
	_diagnostics()
	await _open({})
	_check(speech == [51], "Dock chief speaks on entry")
	_click("Tune in")
	await process_frame
	_check(radio.game.stage == "edit", "starts on a real click")
	_inputs()
	await process_frame
	if DisplayServer.get_name() != "headless":
		await _touch()
	await _journey()
	radio.queue_free()
	await process_frame
	print("Word Works checks: ", checks, ", failures: ", failures)
	quit(1 if failures else 0)


func _bank() -> void:
	_check(Answers.KEY.size() == Book.TOTAL, "all messages have an independent key")
	var state := Repairs.new()
	for i in Book.TOTAL:
		for trip in 2:
			var id := "job %d replay %d" % [i, trip]
			var key: String = Answers.KEY[i][trip]
			state.restore({"version": 1, "index": i, "trip": trip, "stage": "edit"})
			var task := state.task
			_check(task == Book.job(i, trip), id + " stable shuffle")
			_check(task.answer.size() in [2, 3, 4], id + " size")
			_check(task.pieces.size() in [2, 3, 4, 5], id + " rack")
			_check(task.pieces.slice(0, task.answer.size()) != task.answer, id + " mixed pieces")
			_check(task.frame.count("|") == task.answer.size(), id + " correct number of slots")
			_check(
				task.goal.length() <= 105 and task.model.length() <= 110 and task.clue.length() <= 115,
				id + " reading load"
			)
			_check(task.result.length() <= 120 and task.result.length() > 15, id + " feedback")
			_check(Book.message(task, task.answer) == key, id + " adult key")
			_check(Answers.KEY[i][0] != Answers.KEY[i][1], id + " replay changes the answer")
			for part in task.pieces:
				_check(
					part and part == part.strip_edges() and task.pieces.count(part) == 1,
					id + " unique pieces"
				)
			_check(_solutions(state, [], key) == 1, id + " exactly one arrangement for the final copy")
			_check(state.send() == 0, id + " no reward for an empty board")
			# Deliberately submit a wrong combination. Keep every correct part in place.
			for j in task.answer.size():
				state.put(task.answer[j], j)
			if not task.stem.is_empty():
				for tile in task.pieces:
					if state.compatible(tile, 0) and tile != task.answer[0]:
						state.put(tile, 0)
						break
			else:
				state.put(task.answer[0], 1)
			var before := state.filled.duplicate()
			_check(state.send() == 0 and state.help, id + " gentle recovery")
			for j in before.size():
				_check(
					state.filled[j] == (before[j] if before[j] == task.answer[j] else ""),
					id + " preserves correct parts"
				)
			state.undo()
			_check(state.filled == before, id + " recovery is undoable")
			for j in task.answer.size():
				state.assist()
			_check(state.sentence() == key, id + " Bit can fit all the pieces")
			_check(state.send() == (3 if i % 6 == 5 else 1), id + " reward")
			_check(state.send() == 0, id + " no double award")
			var copy := Repairs.new()
			copy.restore(JSON.parse_string(JSON.stringify(state.snapshot())))
			_check(copy.stage == "sent" and copy.sentence() == key and copy.send() == 0, id + " sent reload")


func _solutions(state: Repairs, order: Array, target: String) -> int:
	if order.size() == state.task.answer.size():
		return 1 if Book.message(state.task, order) == target else 0
	var count := 0
	for part in state.task.pieces:
		if not part in order and state.compatible(part, order.size()):
			count += _solutions(state, order + [part], target)
	return count


func _invalid_saves() -> void:
	var model := Repairs.new()
	for bad in [null, 99999999, [], "bad", {}, -15]:
		model.restore({"version": 1, "stage": bad, "index": bad, "pieces": bad, "trip": bad, "help": bad})
		_check(model.stage in ["story", "edit"], "bad phase")
		_check(model.index >= 0 and model.index < 36 and model.trip >= 0, "safe indices")
	model.restore({"version": 1, "index": 0, "stage": "edit", "pieces": ["un", "un"]})
	_check(model.filled == ["un", ""], "duplicate pieces skipped")
	model.restore({"version": 1, "index": 12, "stage": "edit", "pieces": ["ing", "Drop e"]})
	_check(model.filled == ["", ""], "invalid spelling slots skipped")


func _diagnostics() -> void:
	var model := Repairs.new()
	for example in [
		[14, 0, "Keep one p", "ing", "Taping"],
		[14, 1, "Keep one p", "ing", "Hoping"],
		[10, 0, "help", "full", "Full"],
		[9, 0, "strong", "er", "Stronger"],
		[26, 0, ",", "?", "comma"],
		[0, 0, "re", "lock", "Relock"],
	]:
		model.restore({"version": 1, "index": example[0], "trip": example[1], "stage": "edit"})
		model.put(example[2])
		model.put(example[3])
		_check(model.send() == 0 and model.feedback.contains(example[4]), "diagnoses " + example[4])
		_check(model.feedback.length() <= 115 and model.help, "short clue and access to Bit")
		model.assist()
		_check(model.filled == model.task.answer, "one-piece correction")


func _open(saved: Dictionary, reduced := true) -> void:
	if is_instance_valid(radio):
		radio.queue_free()
		await process_frame
	radio = Radio.new()
	radio.configure({"data": saved, "reduced": reduced, "can_save": true})
	radio.changed.connect(func(data: Dictionary) -> void: changes.append(data))
	radio.reward.connect(func(amount: int) -> void: rewards.append(amount))
	radio.speech.connect(func(cue: int) -> void: speech.append(cue))
	radio.narrated.connect(func(key: String) -> void: lessons.append(key))
	radio.spelling.connect(func(word: String) -> void: spells.append(word))
	radio.sound.connect(func(key: String) -> void: sounds.append(key))
	radio.back.connect(func() -> void: left = true)
	root.add_child(radio)
	await process_frame


func _point(id: String) -> Vector2:
	for child in radio.get_children():
		if child is Button and child.accessibility_name == id:
			return child.get_global_rect().get_center()
	_check(false, "button exists " + id)
	return Vector2.ZERO


func _click(id: String) -> void:
	_tap(_point(id))


func _tap(at: Vector2) -> void:
	_pointer(at, true)
	_pointer(at, false)


func _pointer(point: Vector2, held: bool) -> void:
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = held
	press.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	press.position = point
	press.global_position = point
	root.push_input(press, true)


func _drag(from: Vector2, to: Vector2) -> void:
	_pointer(from, true)
	var move := InputEventMouseMotion.new()
	move.button_mask = MOUSE_BUTTON_MASK_LEFT
	move.position = to
	move.global_position = to
	move.relative = to - from
	root.push_input(move, true)
	_pointer(to, false)


func _key(code: Key) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.pressed = true
	root.push_input(key, true)
	key.pressed = false
	root.push_input(key, true)


func _piece(text: String) -> Vector2:
	var i: int = radio.game.task.pieces.find(text)
	return radio.rack[i].get_global_rect().get_center()


func _socket(i: int) -> Vector2:
	return radio.sockets[i].get_global_rect().get_center()


func _inputs() -> void:
	_drag(_piece("lock"), _socket(1))
	_check(radio.game.filled == ["", "lock"], "drag to second socket")
	_drag(_piece("re"), radio.preview.global_position + radio.preview.marks[0].get_center())
	_check(radio.game.filled == ["re", "lock"], "drag straight to the message")
	_drag(_socket(1), _socket(0))
	_check(radio.game.filled == ["lock", "re"], "swap sockets")
	_click("Undo")
	_check(radio.game.filled == ["re", "lock"], "undo swap")
	_click("Send message")
	_check(lessons.back() == "radio-first-help", "a mixed-up word gets a spoken strategy")
	_check(
		radio.game.filled == ["", "lock"] and rewards.is_empty(), "failed transmission keeps the right piece"
	)
	_click("Bit fits one piece")
	_check(radio.game.filled == ["un", "lock"], "Bit fits exactly one")
	_tap(radio.preview.global_position + radio.preview.marks[0].get_center())
	_check(radio.game.filled == ["", "lock"], "tap an existing part of the message")
	_drag(_socket(1), _piece("lock"))
	_check(radio.game.filled == ["", ""], "return a tile to the rack")
	_tap(_socket(0))
	radio.rack[0].grab_focus()
	_key(KEY_RIGHT)
	_check(radio.rack[1].has_focus(), "keyboard right through the rack")
	_key(KEY_ENTER)
	_check(radio.game.filled[0] == radio.game.task.pieces[1], "keyboard activate once")
	var joy := InputEventJoypadButton.new()
	joy.button_index = JOY_BUTTON_A
	if not InputMap.action_has_event("ui_accept", joy):
		InputMap.action_add_event("ui_accept", joy)
	radio.rack[2].grab_focus()
	joy.pressed = true
	root.push_input(joy, true)
	joy.pressed = false
	root.push_input(joy, true)
	_check(radio.game.filled[1] == radio.game.task.pieces[2], "mapped controller activate once")
	_click("Back")
	_check(left, "back signal")


func _touch() -> void:
	await _open({"version": 1, "stage": "edit", "index": 12})
	var finger := InputEventScreenTouch.new()
	finger.position = _piece("ing")
	finger.pressed = true
	Input.parse_input_event(finger)
	Input.flush_buffered_events()
	await process_frame
	finger.pressed = false
	Input.parse_input_event(finger)
	Input.flush_buffered_events()
	await process_frame
	_check(radio.game.filled == ["", "ing"], "touch suffix snaps to the end once")
	finger.pressed = true
	finger.position = _piece("Drop e")
	Input.parse_input_event(finger)
	Input.flush_buffered_events()
	await process_frame
	var drag := InputEventScreenDrag.new()
	drag.position = _socket(1)
	drag.relative = drag.position - finger.position
	Input.parse_input_event(drag)
	Input.flush_buffered_events()
	await process_frame
	finger.position = drag.position
	finger.pressed = false
	Input.parse_input_event(finger)
	Input.flush_buffered_events()
	await process_frame
	_check(
		radio.game.sentence() == "Bit is making a paper roll.",
		"touch spelling tool snaps to the valid socket"
	)


func _layout(id: String) -> void:
	var buttons: Array[Control] = []
	for child in radio.get_children():
		if child is Button and child.focus_mode == Control.FOCUS_ALL:
			buttons.append(child)
			_check(not child.accessibility_name.is_empty(), id + " named button")
			_check(UI.SCREEN.encloses(child.get_global_rect()), id + " button on screen")
			_check(child.size.x >= 44 and child.size.y >= 44, id + " target size")
		if child is Label:
			_check(child.get_visible_line_count() >= child.get_line_count(), id + " readable: " + child.text)
	var focused := root.gui_get_focus_owner()
	if not focused:
		_check(false, id + " keyboard focus")
		return
	var pending: Array[Control] = [focused]
	var seen: Array[Control] = []
	while pending:
		var c: Control = pending.pop_back()
		seen.append(c)
		for side in [SIDE_BOTTOM, SIDE_TOP, SIDE_LEFT, SIDE_RIGHT]:
			var neighbor := c.find_valid_focus_neighbor(side)
			if neighbor and not neighbor in seen and not neighbor in pending:
				pending.append(neighbor)
	for child in buttons:
		_check(child in seen, id + " reachable: " + child.accessibility_name)


func _journey() -> void:
	rewards.clear()
	changes.clear()
	speech.clear()
	await _open({})
	for trip in 2:
		for index in Book.TOTAL:
			var id := "%d:%d" % [trip, index]
			if index % 6 == 0:
				_check(radio.game.stage == "story", id + " chapter entry")
				_layout(id + " story")
				_click("Tune in")
			_check(radio.game.index == index and radio.game.stage == "edit", id + " message loaded")
			_layout(id)
			var task := radio.game.task
			_check(lessons.back() == task.lesson[0], id + " task on entry")
			_click("Hear another example")
			_check(lessons.back() == task.lesson[2], id + " example")
			_click("Hear the task again")
			_check(lessons.back() == task.lesson[0], id + " replay")
			_check(
				not radio.game.help and radio.game.filled.count("") == task.answer.size(),
				id + " previews leave work intact"
			)
			_click("Ask Bit for a clue")
			_check(lessons.back() == task.lesson[1], id + " spoken clue")
			for i in task.answer.size():
				_tap(_piece(task.answer[i]))
				var saved: Dictionary = JSON.parse_string(JSON.stringify(changes.back()))
				var loaded := Repairs.new()
				loaded.restore(saved)
				_check(
					loaded.filled == radio.game.filled and loaded.task == task, id + " save after every part"
				)
			_check(radio.game.sentence() == Answers.KEY[index][trip], id + " final copy")
			_click("Send message")
			_check(radio.game.stage == "sent", id + " transmitted")
			_check(rewards.size() == trip * Book.TOTAL + index + 1, id + " one reward per solve")
			_layout(id + " sent")
			if radio.game.channel == 3 or index == 34:
				for tile: String in task.answer:
					_click("Hear and spell " + tile)
					var word := tile.to_lower()
					_check(spells.back() == word, id + " spell " + word)
					var path := "res://assets/audio/words/%s.mp3" % word.replace("’", "")
					_check(ResourceLoader.exists(path), id + " recording for " + word)
				_check(radio.game.filled == task.answer, id + " spelling leaves the repair intact")
			_click("Light the sky" if index == 35 else "Next channel" if index % 6 == 5 else "Next repair")
			await process_frame
		_check(radio.game.stage == "sky", "sky unlocked")
		_layout("sky")
		for name_in in ["Stars", "Hearts", "Paws", "Swirls"]:
			_click(name_in)
		_check(radio.sky.displays.size() == 6 and radio.sky.shape == 3, "launch all four patterns")
		_click("New transmissions")
		_check(radio.game.trip == trip + 1 and radio.game.index == 0, "new transmissions")
		_click("Launch fireworks")
		_click("Return to radio")
		_check(radio.game.stage == "story", "replay celebration without losing the radio")
		await process_frame
	for i in range(51, 57):
		_check(speech.has(i), "voice cue %d" % i)
	_check(lessons.has("radio-intro"), "Cloud Pier voice")
	for key in lessons:
		_check(ResourceLoader.exists("res://assets/audio/lessons/%s.mp3" % key), "recording for " + key)
	for key in ["win", "place", "undo", "spark"]:
		_check(sounds.has(key), "sound " + key)
