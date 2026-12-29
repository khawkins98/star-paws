extends SceneTree

## Send paired gamepad events through the viewport to exercise focus and activation together.
const Game := preload("res://game/game.tscn")
const LEFT := JOY_BUTTON_DPAD_LEFT
const RIGHT := JOY_BUTTON_DPAD_RIGHT
const UP := JOY_BUTTON_DPAD_UP
const DOWN := JOY_BUTTON_DPAD_DOWN
const ACCEPT := JOY_BUTTON_A
const BACK := JOY_BUTTON_B
var game: Node
var checks := 0
var failed := 0


func _initialize() -> void:
	exercise.call_deferred()


func _check(ok: bool, rule: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL. " + rule)


func _press(buttons: Array[JoyButton]) -> void:
	for key in buttons:
		var event := InputEventJoypadButton.new()
		event.button_index = key
		event.pressed = true
		root.push_input(event)
		event.pressed = false
		root.push_input(event)
		await process_frame


func _focus() -> String:
	var current := root.gui_get_focus_owner()
	return current.accessibility_name if current else "(none)"


func _home() -> void:
	_check(_focus() == "Play", "start on Play")
	await _press([UP, RIGHT])
	_check(_focus() == "Mute", "reach sound across the top row")
	await _press([RIGHT, DOWN])
	_check(_focus() == "Grown-ups", "leave Settings down the right edge")
	await _press([UP])
	_check(_focus() == "Settings", "reach Settings from Grown-ups")
	await _press([ACCEPT])
	_check(game.screen == "settings", "open Settings")
	await _press([BACK])
	_check(_focus() == "Play", "return to Play")


func _theatre() -> void:
	await _press([LEFT, LEFT, ACCEPT])
	_check(game.screen == "crew", "reach the crew from Play")
	await _press([LEFT, UP, UP])
	_check(_focus() == "Make a play", "reach the stage from Sprig")
	await _press([ACCEPT])
	_check(game.screen == "theatre", "open the stage")
	if game.screen != "theatre":
		return
	var stage: Control = game.pages.get_child(0)
	await _press([RIGHT, ACCEPT])
	_check(stage.reel.picks.is_empty() and stage.stage.cue == "creep", "preview the first line")
	await _press([RIGHT, ACCEPT])
	_check(stage.reel.picks == [1], "choose the second line")
	await _press([ACCEPT, ACCEPT])
	_check(_focus() == "Watch my play", "finish all three choices")
	await _press([LEFT, ACCEPT, UP, RIGHT])
	_check(_focus() == "Move" and stage.reel.dots.size() >= 2, "draw a path with the D-pad")
	await _press([ACCEPT])
	_check(_focus() == "Save & watch", "leave drawing mode")
	await _press([ACCEPT])
	_check(stage.mode == "movie", "play the show")
	await _press([BACK, BACK])
	_check(game.screen == "crew" and _focus().begins_with("Sprig"), "return to the same friend")


func _skills() -> void:
	game._go("home")
	await _press([RIGHT, DOWN, ACCEPT, RIGHT, RIGHT, DOWN, ACCEPT])
	_check(game.screen == "topics", "Quick play to Choose a skill")
	if game.screen != "topics":
		return
	var topics: Array = game.pilot.atlas.topics
	for i in topics.size():
		var pages := ceili(topics[i].ids.size() / 6.0)
		if pages < 2:
			continue
		for page in pages:
			game.journal._list(i, page)
			for row in 7:
				if _focus() in ["Previous page", "Next page"]:
					break
				await _press([DOWN])
			if _focus() == "Next page":
				await _press([LEFT])
			var label := "%s, page %d" % [topics[i].name, page + 1]
			_check(_focus() == "Previous page", "reach Previous on " + label)
			await _press([RIGHT])
			_check(_focus() == "Next page", "reach Next on " + label)
			await _press([LEFT, ACCEPT])
			_check(game.journal.cursor == posmod(page - 1, pages), "turn back on " + label)


func _adventure() -> void:
	game._go("home")
	await _press([LEFT, ACCEPT, RIGHT, ACCEPT])
	_check(game.screen == "episode" and game.detail == 1, "open the second adventure")
	game.pilot.start(1)
	game.pilot.set_phase("brief")
	game._resume_story()
	await _press([UP, ACCEPT, DOWN])
	_check(game.pilot.gadget == 2 and _focus() == "Fly!", "choose Wing bots and return to launch")
	game._practice([0] as Array[int])
	await _press([RIGHT])
	var choice := root.gui_get_focus_owner()
	_check(choice in game.station.roster, "move to an answer")
	await _press([JOY_BUTTON_START])
	_check(game.overlay == "pause" and _focus() == "Keep playing", "pause a puzzle")
	await _press([BACK])
	_check(game.overlay == "" and root.gui_get_focus_owner() == choice, "restore answer focus")
	await _press([ACCEPT])
	_check(game.station.done or game.station.mistakes.size() == 1, "submit the answer")


func exercise() -> void:
	game = Game.instantiate()
	game.pilot.path = "user://pad-%s.json" % OS.get_process_id()
	game.pilot.can_write = false
	game.pilot.options.reduced = true
	root.add_child(game)
	await process_frame
	await _home()
	await _theatre()
	await _skills()
	await _adventure()
	game.queue_free()
	await process_frame
	OS.delay_msec(200)
	await process_frame
	print("PAD ", checks, " checks, ", failed, " failures.")
	quit(1 if failed else 0)
