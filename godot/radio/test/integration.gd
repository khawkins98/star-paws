extends SceneTree
## Exercise the same scene, audio hooks, settings, Back and Escape as the club.
## The host's writer stays disabled. Tests never change a player's save.

const Game := preload("res://game/game.tscn")
const Radio := preload("res://radio/radio.gd")

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		printerr("FAILED: ", label)


func _playing(voice: AudioStreamPlayer, clip: String) -> void:
	_check(
		voice.playing and voice.stream.resource_path == "res://assets/audio/%s.mp3" % clip,
		"playing " + clip
	)


func _run() -> void:
	root.size = Vector2i(1600, 900)
	var host := Game.instantiate()
	root.add_child(host)
	host.pilot.can_write = false
	host.pilot.projects.erase("radio")
	host.pilot.options.voice = true
	host.pilot.options.mute = false
	host.pilot.options.reduced = false
	host._apply()
	var start: int = host.pilot.sparks
	host._project(1)
	await process_frame
	var radio: Radio = host.pages.find_child("WordWorks", true, false)
	_check(radio.size == Vector2(1600, 900), "anchored full-screen scene")
	_check(radio.game.stage == "story", "resumes first story")
	_check(radio.can_hear, "speaker on")
	_check(radio.narrated.is_connected(host.sound.narrate), "tasks share the crew voice player")
	_check(radio.spelling.is_connected(host.sound.spell), "solved tiles use the recorded spellings")
	_key(KEY_ENTER)
	await process_frame
	_check(radio.game.stage == "edit", "keyboard starts first job")
	_playing(host.sound.voice, "lessons/radio-first")
	_tap(radio.rack[radio.game.task.pieces.find("un")])
	await create_timer(0.55).timeout
	_check(host.pilot.projects.radio.pieces == ["un", ""], "partial message reaches host")
	_key(KEY_ESCAPE)
	await process_frame
	_check(host.screen == "club", "Escape restores the club")
	host._project(1)
	await process_frame
	radio = host.pages.find_child("WordWorks", true, false)
	_check(radio.game.filled == ["un", ""], "host resumes at correct slot")
	_tap(radio.rack[radio.game.task.pieces.find("lock")])
	await process_frame
	_tap(radio.send_btn)
	await process_frame
	_check(
		host.pilot.sparks == start + 1 and host.pilot.projects.radio.stage == "sent", "credit exactly once"
	)
	_tap(
		radio.get_children().filter(func(c: Node) -> bool: return c is Button and c.accessibility_name == "Back")[0]
	)
	await process_frame
	_check(host.screen == "club", "Back restores the club")
	host._project(1)
	await process_frame
	radio = host.pages.find_child("WordWorks", true, false)
	_check(
		radio.game.stage == "sent" and host.pilot.sparks == start + 1,
		"completed scene resumes without extra reward"
	)
	host.pilot.projects.radio = {"version": 1, "stage": "sent", "index": 18}
	host._project(1)
	await process_frame
	radio = host.pages.find_child("WordWorks", true, false)
	_tap(radio.sockets[0])
	_playing(host.sound.voice, "words/see")
	_tap(radio.sockets[1])
	_playing(host.sound.voice, "words/sea")
	_key(KEY_ESCAPE)
	_check(not host.sound.voice.playing, "back cancels the last spelling")
	host.pilot.projects.radio = {"version": 1, "stage": "story", "index": 6}
	host.pilot.options.mute = true
	host._project(1)
	await process_frame
	radio = host.pages.find_child("WordWorks", true, false)
	_check(not radio.can_hear, "muted game hides the voice control")
	var muted: Array[String] = []
	radio.narrated.connect(func(key: String) -> void: muted.append(key))
	radio._advance()
	radio._assist()
	_check(muted.is_empty(), "muted task and clue stay silent")
	host.pilot.projects.radio = {"version": 1, "stage": "sky", "index": 35}
	host._project(1)
	await process_frame
	radio = host.pages.find_child("WordWorks", true, false)
	_check(radio.game.stage == "sky" and not radio.reduced, "sky available on return")
	_tap(radio.launchers[3])
	await create_timer(0.66).timeout
	_check(radio.sky.shape == 3 and not radio.sky.displays.is_empty(), "animated fireworks are live")
	host.queue_free()
	await process_frame
	# Let the audio thread release the last launch even at accelerated FPS.
	OS.delay_msec(200)
	await process_frame
	print("Word Works club integration. Failures: ", failures)
	quit(1 if failures else 0)


func _tap(control: Control) -> void:
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.position = control.get_global_rect().get_center()
	mouse.global_position = mouse.position
	mouse.pressed = true
	mouse.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(mouse, true)
	mouse.pressed = false
	mouse.button_mask = 0
	root.push_input(mouse, true)


func _key(code: Key) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.pressed = true
	root.push_input(key, true)
	key.pressed = false
	root.push_input(key, true)
