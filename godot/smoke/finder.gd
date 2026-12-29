extends SceneTree

## The teacher is looking for a station in Forest Radio, not the radio game.
## Exercise the same search from the log and the two subject shelves.
const Game := preload("res://game/game.tscn")
const Finder := preload("res://ui/finder.gd")
var checks := 0
var failed := 0
var game: Node
var shots := ""
var smallest := 90


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots=") and DisplayServer.get_name() != "headless":
			shots = arg.trim_prefix("--shots=")
	_run.call_deferred()


func _check(ok: bool, rule: String) -> void:
	checks += 1
	if not ok:
		printerr("FAIL. " + rule)
		failed += 1


func _picture(tag: String) -> void:
	if not shots:
		return
	await create_timer(.48).timeout
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_jpg(shots.path_join(tag + ".jpg"), .94) == OK, tag)


func _focus() -> String:
	var owner := root.gui_get_focus_owner()
	return owner.accessibility_name if owner else "(none)"


func _button(title: String) -> Button:
	for btn: Button in root.find_children("*", "Button", true, false):
		if btn.is_visible_in_tree() and btn.accessibility_name == title:
			return btn
	return null


func _press(title: String) -> void:
	var btn := _button(title)
	_check(btn != null, "available " + title)
	if btn:
		btn.pressed.emit()
	await process_frame


func _type(code: Key, unicode := 0) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.unicode = unicode
	e.pressed = true
	root.push_input(e, true)
	e.pressed = false
	root.push_input(e, true)
	await process_frame


func _write(text: String) -> void:
	for i in text.length():
		await _type(text.to_upper().unicode_at(i) as Key, text.unicode_at(i))


func _pad(actions: Array[JoyButton]) -> void:
	for code in actions:
		var e := InputEventJoypadButton.new()
		e.button_index = code
		e.pressed = true
		root.push_input(e, true)
		e.pressed = false
		root.push_input(e, true)
		await process_frame


func _index(view: Finder) -> void:
	var atlas: Dictionary = game.pilot.atlas
	_check(view.matches.size() == 162, "all story missions")
	for i in atlas.items.size():
		var item: Dictionary = atlas.items[i]
		var story: Dictionary = atlas.books[item.episode]
		var place: String = story.zones[floori(item.index / 9.)].name
		for query: String in [item.title, item.skill, story.title, place]:
			_check(i in view._lookup(query), "%d matches %s" % [i, query])
	for topic: Dictionary in atlas.topics:
		var found := view._lookup(topic.name)
		for id: int in topic.ids:
			_check(id in found, "topic name " + topic.name)
	_check(view._lookup("  Radio  broken NAME ") == [61], "case, order and spaces")
	_check(view._lookup("clock")[0] == 45, "clock questions before sea")
	_check(36 in view._lookup("cafe"), "unaccented input")
	_check(67 in view._lookup("bit's diary"), "plain apostrophe")
	_check(view._lookup("English").size() == 66, "includes mixed episode")
	_check(view._lookup("Maths").size() == 96, "includes mixed episode")
	_check(view._lookup("Comet Cafe").size() == 9, "whole island")
	_check(view._lookup("Echo Woods").is_empty(), "answer choices stay private")
	_check(view._lookup("radio").size() == 9, "no Clubhouse games")
	var n := 0
	for p in ceili(162. / Finder.LIMIT):
		view._show_page(p)
		await process_frame
		for label: Label in view.results.find_children("*", "Label", true, false):
			smallest = mini(smallest, label.get_rendered_font_size())
			_check(
				(
					label.get_rendered_font_size() >= 24
					and label.get_line_count() <= label.get_visible_line_count()
				),
				"readable " + label.text
			)
		for row: Button in view.results.find_children("Mission*", "Button", true, false):
			var item: Dictionary = atlas.items[n]
			_check(
				row.accessibility_name == item.title and row.accessibility_description.contains(item.skill),
				"row %d" % n
			)
			n += 1
	_check(n == 162, "complete pages")
	view._show_page(0)


func _run() -> void:
	game = Game.instantiate()
	game.pilot.path = "user://finder-%s.json" % OS.get_process_id()
	game.pilot.can_write = false
	root.add_child(game)
	await process_frame
	await _press("Grown-ups")
	await _picture("log")
	await _press("Find a mission")
	if game.journal.section != "find":
		quit(1)
		return
	var view: Finder = game.journal.finder
	_check(view.field.has_focus(), "ready for typing")
	await _picture("empty")
	await _index(view)
	await _write("radio")
	_check(view.matches.size() == 9 and view.field.text == "radio", "type part of place")
	_check(_button("Match the broken name") != null, "first page for radio")
	await _picture("radio")
	await _press("Next page")
	var last := view.first.accessibility_name
	await _press(last)
	_check(game.journal.section == "card", "open result")
	await _press("Back")
	view = game.journal.finder
	_check(
		view.field.text == "radio" and view.page == 1 and _focus() == last,
		"back restores query, page and result"
	)
	await _press("Clear")
	await _write("mistak")
	_check(view.matches.is_empty(), "no match")
	await _picture("none")
	await _press("Clear")
	await _write("broken")
	_check(view.matches == [61], "unique by title fragment")
	await _type(KEY_ENTER)
	_check(_focus() == "Match the broken name", "enter highlights first, keeps answer private")
	await _type(KEY_ENTER)
	_check(
		game.journal.section == "card" and game.journal.slot == 61 and _focus() == "Demo this example",
		"key preview"
	)
	await _picture("key")
	await _type(KEY_ESCAPE)
	await _type(KEY_ESCAPE)
	_check(game.journal.section == "log" and _focus() == "Find a mission", "dismiss to log")
	await _press("Skills and answers")
	await _press("English")
	await _picture("shelves")
	await _press("Find a mission")
	_check(game.journal.finder.field.text.is_empty(), "new search starts clean")
	await _type(KEY_ESCAPE)
	_check(
		game.journal.section == "shelves" and game.journal.subject == 1,
		"escape once during entry returns to English"
	)
	await _pad([JOY_BUTTON_A])
	_check(_focus() == "Forest Radio", "controller starts on a shortcut")
	await _pad([JOY_BUTTON_A])
	_check(_button("Match the broken name") != null, "first page for shortcut")
	await _picture("forest")
	await _pad([JOY_BUTTON_B])
	_check(game.journal.section == "shelves" and _focus() == "Find a mission", "pad B")
	game._go("topics")
	await _press("English")
	_check(
		not _button("Find a mission") and _button("Fix Bit’s radio") != null, "preview confined to adult menu"
	)
	await _picture("child")
	game._go("adult")
	await _pad([JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT])
	_check(_focus() == "Find a mission", "can reach search with pad")
	await _pad([JOY_BUTTON_A, JOY_BUTTON_A, JOY_BUTTON_DPAD_DOWN])
	_check(_focus() == "Match the broken name", "can reach result with pad")
	await _pad([JOY_BUTTON_A, JOY_BUTTON_A])
	_check(game.demo and game.station.id == 61 and game.screen == "practice", "opens right grown-up demo")
	await _picture("demo")
	_check(
		game.pilot.logbook.is_empty() and not game.pilot.sparks and game.pilot.active == -1,
		"unchanged history"
	)
	game.queue_free()
	await process_frame
	# The final demo starts a voice. Let the mixer release its stream in
	# real time before the fixed-frame test shuts the engine down.
	OS.delay_msec(200)
	await process_frame
	print(
		"Mission finder 162 stations • ",
		checks,
		" checks • smallest result ",
		smallest,
		" px • ",
		failed,
		" failures."
	)
	quit(1 if failed else 0)
