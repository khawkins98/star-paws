extends SceneTree
## Exercise the same overlays and InputMap as the packaged game without answering a question.

const Game := preload("res://game/game.tscn")
const Bench := preload("res://workbench/workbench.gd")

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		printerr("FAILED: ", label)


func _run() -> void:
	root.size = Vector2i(1600, 900)
	var game := Game.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var args := OS.get_cmdline_user_args()
	for index in 6:
		game._tools(index)
		await process_frame
		var tab := root.gui_get_focus_owner()
		var bench: Bench = game.modal.find_child("Workbench", true, false)
		_check(
			bench != null and bench.is_visible_in_tree() and bench.can_process(),
			"overlay is interactive while paused"
		)
		_check(bench.get_global_rect() == Rect2(100, 289, 1400, 528), "workbench fits the card")
		if not args.is_empty() and DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			var path := args[0].path_join("full-workbench-%d.png" % index)
			_check(root.get_texture().get_image().save_png(path) == OK, "saved screenshot")
		_check(tab != null, "tool tab is focused")
		if tab:
			var reachable := _reachable(tab)
			for id in bench.current.spots:
				var button := bench.current.spots[id]
				if button.focus_mode == Control.FOCUS_ALL and button.visible:
					_check(reachable.has(button), "page %d: D-pad reaches %s from the tabs" % [index, id])
		bench.focus_first()
		if index == 0:
			_joy(JOY_BUTTON_A)
			_check(bench.current.state.digits == [1, 2, 11], "mapped A adds just once")
			_joy(JOY_BUTTON_DPAD_LEFT)
			_check(bench.current.spots.less2.has_focus(), "mapped D-pad moves left once")
		_joy(JOY_BUTTON_B)
		_check(game.overlay.is_empty(), "mapped B returns to the game")
		await process_frame
	for from_station in [false, true]:
		if from_station:
			game._practice([95] as Array[int], true, false, false, false, 2)
		game._tools(3)
		game.tool_view.current._activate("fold0")
		_check(game.sound.voice.playing, "fold starts a recorded prompt")
		game._tools(2)
		_check(not game.sound.voice.playing, "changing tools cancels the last prompt")
		game._tools(3)
		game.tool_view.current._activate("marks")
		_check(game.sound.voice.playing, "resume and count")
		game._dismiss()
		_check(not game.sound.voice.playing, "Back cancels the last prompt")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	print("Six workbench overlays tested. Failures: ", failures)
	quit(1 if failures else 0)


func _reachable(start: Control) -> Array[Control]:
	var queue: Array[Control] = [start]
	var seen: Array[Control] = []
	while queue:
		var c: Control = queue.pop_back()
		seen.append(c)
		for side in [SIDE_BOTTOM, SIDE_TOP, SIDE_LEFT, SIDE_RIGHT]:
			var neighbor := c.find_valid_focus_neighbor(side)
			if neighbor and not seen.has(neighbor) and not queue.has(neighbor):
				queue.append(neighbor)
	return seen


func _joy(index: JoyButton) -> void:
	var joy := InputEventJoypadButton.new()
	joy.button_index = index
	joy.pressed = true
	root.push_input(joy, true)
	joy.pressed = false
	root.push_input(joy, true)
