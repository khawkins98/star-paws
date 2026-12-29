extends SceneTree

const Game := preload("res://game/game.tscn")
const Letters := preload("res://sky/post.gd")
const Pilot := preload("res://game/pilot.gd")
var game: Node
var inbox: Letters
var shots := ""
var checks := 0
var failed := 0
var smallest := 99
var clips: Array = []


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
	run.call_deferred()


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL. " + label)


func _press(label: String) -> void:
	for btn: Button in game.find_children("*", "Button", true, false):
		if btn.is_visible_in_tree() and btn.accessibility_name == label:
			btn.pressed.emit()
			return
	_check(false, "missing " + label)


func _wait() -> void:
	if shots:
		await create_timer(.48).timeout
	else:
		await process_frame


func _picture(tag: String) -> void:
	if shots and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		_check(root.get_texture().get_image().save_jpg(shots.path_join(tag + ".jpg"), .94) == OK, "shot")


func _view(tag: String) -> void:
	await _wait()
	_check(paused and game.overlay == "mail", "isolate")
	_check(root.gui_get_focus_owner() == inbox.press, "focus")
	for text: Label in inbox.find_children("*", "Label", true, false):
		if text.is_visible_in_tree() and text.text:
			smallest = mini(smallest, text.get_rendered_font_size())
			_check(
				(
					text.get_rendered_font_size() >= 23
					and text.get_line_count() <= text.get_visible_line_count()
				),
				"fits " + text.text
			)
	await _picture(tag)


func _key(k: Key) -> void:
	var a := InputEventKey.new()
	a.pressed = true
	a.physical_keycode = k
	a.keycode = k
	root.push_input(a, true)
	a.pressed = false
	root.push_input(a, true)
	await process_frame


func _listen(page: int, branch: int) -> void:
	var voice: AudioStreamPlayer = game.sound.voice
	_check(not voice.playing, "page change stops the old letter and waits for a request")
	var before := inbox.replies.duplicate()
	_press("Read to me")
	_check(
		voice.playing and voice.stream.resource_name == clips[page][branch],
		"recording for page %d branch %d" % [page, branch]
	)
	_check(inbox.replies == before, "listening preserves the letter")


func _end_of_letter() -> void:
	var voice: AudioStreamPlayer = game.sound.voice
	if not voice.playing:
		return
	voice.seek(maxf(0., voice.stream.get_length() - .08))
	var limit := Time.get_ticks_msec() + 2000
	# The mixer can become silent a frame before the main thread delivers
	# finished. Wait for the observable state of the letter as well.
	while (voice.playing or inbox.speaker) and Time.get_ticks_msec() < limit:
		OS.delay_msec(10)
		await process_frame
	_check(
		not inbox.speaker and inbox.read_button.accessibility_name == "Read to me",
		"the button resets after the last word"
	)


func run() -> void:
	clips = JSON.parse_string(FileAccess.get_file_as_string(Letters.CLIPS))
	_check(clips.size() == Letters.letters.size(), "one set of recordings per letter")
	game = Game.instantiate()
	game.pilot.path = "user://mail-%d.json" % OS.get_process_id()
	root.add_child(game)
	await process_frame
	game._go("crew")
	await _wait()
	await _picture("crew")
	_press("Sky mail")
	inbox = game.modal.get_child(-1)
	_check(inbox.page == 0, "fresh")
	_listen(0, 0)
	_press("Stop reading")
	_listen(0, 0)
	await _end_of_letter()
	_listen(0, 0)
	_press("Stamp book")
	await _view("album-empty")
	_check(not game.sound.voice.playing, "stamp book stops the letter")
	_check(inbox.browsing and inbox.replies.is_empty(), "viewing the book doesn't send a letter")
	game._escape()
	_check(not inbox.browsing and inbox.page == 0, "back to first letter")
	_press("Previous letter")
	_check(inbox.page == 17, "wrap")
	_press("Next letter")
	for i in 18:
		var letter: Dictionary = Letters.letters[i]
		_check(inbox.page == i, "correct place")
		_check(inbox.answer == -1, "unanswered")
		await _view("start-%02d" % i)
		_listen(i, 0)
		for a in 2:
			if a:
				_press("Change my reply")
				_listen(i, 0)
			_press(letter.replies[a].choice)
			_check(inbox.answer == a and game.pilot.replies[str(i)] == a, "choose")
			_check(inbox.replies.size() == i + 1 and inbox.souvenir.inked, "one stamp per letter")
			_check(inbox.souvenir.reply == a, "stamp keeps the reply")
			if i == 9:
				var friends: Node3D = inbox.postie.passengers
				_check(
					friends.bird.visible == (a == 1) and friends.hook.visible == (a == 0), "matching stowaway"
				)
			_check(inbox.postie.bag.visible == (i != 9), "bag returns to side after high tide")
			await _view("finish-%02d-%d" % [i, a])
			_listen(i, a + 1)
		if i in [3, 17]:
			_press("Stamp book")
			await _view("album-%02d" % i)
			_press("Letter 1. My first delivery")
			_check(inbox.page == 0 and inbox.answer == 1, "find my letter")
			_press("Stamp book")
			_press("Letter %d. %s" % [i + 1, letter.title])
			_check(inbox.page == i and inbox.answer == 1, "stamp shortcut")
		if i < 17:
			inbox.press.pressed.emit()
	_press("Close my book")
	await process_frame
	_check(not game.sound.voice.playing, "close stops the final reply")
	_check(game.screen == "crew" and not paused and game.overlay == "", "return to crew")
	var restored := Pilot.new()
	restored.path = game.pilot.path
	restored.resume()
	_check(restored.replies == game.pilot.replies and restored.replies.size() == 18, "saved")
	_check(restored.logbook.is_empty() and not restored.sparks, "no score")
	game._go("club")
	await _wait()
	await _picture("club")
	_press("Sky mail. Help Mallow deliver a parcel. 18 / 18 stamps")
	_check(game.overlay == "mail", "open from clubhouse")
	game._escape()
	await _wait()
	_check(game.screen == "club" and game.detail == 5, "back to mail card")
	_press("Make a play. Choose words and direct the show.")
	await _wait()
	await _picture("cast")
	_check(game.screen == "cast", "choose a star")
	_press("Crumb. The Last Biscuit")
	await _wait()
	_check(game.screen == "theatre", "direct a play")
	game._escape()
	await _wait()
	_check(game.screen == "cast" and game.detail == 4, "back to crumb")
	game._escape()
	await _wait()
	_check(game.screen == "club" and game.detail == 4, "back to theatre card")
	game.pilot.options.reduced = true
	game._apply()
	game._free_start(18)
	await _wait()
	var island: Node3D = game.world
	var spot: Vector3 = island.courier.position
	var anchor: Vector3 = island.pilot.position
	var hit: Vector2 = island.cam.unproject_position(spot)
	island.step_towards(hit)
	await process_frame
	_check(game.overlay == "mail", "tap from island")
	if game.overlay == "mail":
		inbox = game.modal.get_child(-1)
		_check(inbox.page == 0 and inbox.answer == 1, "saved answer on island")
		await _view("still")
		inbox.read_button.grab_focus()
		await _key(KEY_ENTER)
		_check(game.sound.voice.playing, "keyboard reads a saved reply with motion disabled")
		await _picture("reading")
		_press("Stamp book")
		await _view("album-still")
		_press("Back")
		_check(inbox.page == 0 and inbox.souvenir.inked, "restore stamp")
		game._escape()
	await process_frame
	_check(island.pilot.position.distance_to(anchor) < .02 and not paused, "back on island")
	_check(island.courier.position == spot, "motion disabled")
	await _key(KEY_M)
	_check(game.overlay == "mail", "keyboard shortcut")
	game._escape()
	await process_frame
	for setting: String in ["voice", "mute"]:
		game.pilot.options[setting] = setting == "mute"
		game._apply()
		await _key(KEY_M)
		inbox = game.modal.get_child(-1)
		_check(not inbox.read_button, "no speaker when disabled by " + setting)
		game._escape()
		game.pilot.options[setting] = setting == "voice"
		await process_frame
	game.queue_free()
	await process_frame
	OS.delay_msec(210)
	await process_frame
	print(
		"Sky mail 18 letters, 36 replies, smallest ",
		smallest,
		" px, ",
		checks,
		" checks, ",
		failed,
		" failures."
	)
	quit(1 if failed else 0)
