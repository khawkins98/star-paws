extends SceneTree
## Send real input through the viewport before inspecting the voice bus.

const Game := preload("res://game/game.tscn")
const DIRECTIONS := [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]
const PAD := [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN]
const KEYS := [KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN]
var game: Node
var voice: AudioStreamPlayer
var checks := 0
var failed := 0


func _check(ok: bool, rule: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL. ", rule)


func _heard(role: String) -> void:
	var key: String = game.station.q.audio[role]
	if role in ["read", "hint", "why", "completed"]:
		_check(voice.playing and voice.stream and voice.stream.resource_name == key, "play the visible " + role + " " + key)
		return
	_heard_clip(key)


func _heard_clip(key: String) -> void:
	var path := "res://assets/audio/lessons/%s.mp3" % key
	_check(voice.playing and voice.stream and voice.stream.resource_path == path, "play " + path)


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
			# Right advances through the passage's words before leaving it.
			if current is RichTextLabel and side == SIDE_RIGHT:
				continue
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
