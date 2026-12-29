extends SceneTree

## Compare the text shown by Godot with the clues authored for that exact card.
const Game := preload("res://game/game.tscn")
const Pilot := preload("res://game/pilot.gd")
const Station := preload("res://puzzles/station.tscn")
const UI := preload("res://ui/kit.gd")

var checked := 0
var failed := 0
var supported := 0
var total := 0
var smallest := 99
var shots := ""
var game: Node


func _initialize() -> void:
	for option in OS.get_cmdline_user_args():
		if option.begins_with("--shots="):
			shots = option.trim_prefix("--shots=")
	exercise.call_deferred()


func _check(condition: bool, message: String) -> void:
	checked += 1
	if not condition:
		failed += 1
		printerr("FAIL. ", message)


func _capture(tag: String) -> void:
	if shots and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var dest := shots.path_join(tag + ".jpg")
		_check(root.get_texture().get_image().save_jpg(dest, .94) == OK, "save picture " + tag)


func _cards() -> void:
	var bank: Dictionary = game.pilot.atlas
	UI.reduced = true
	for id in bank.items.size():
		var item: Dictionary = bank.items[id]
		if not item.reading:
			continue
		for i in item.variants.size():
			var q: Dictionary = item.variants[i]
			total += 1
			var label := "%d.%d " % [id, i]
			var screen := Station.instantiate()
			root.add_child(screen)
			screen.setup(bank, id, i, false, false, 1)
			var story: RichTextLabel = screen.reading_passage
			_check(not story.showing and not screen.helped, label + "no clue on entry")
			_check((screen.find_clues != null) == q.has("evidence"), label + "button follows evidence")
			if screen.find_clues:
				supported += 1
				var words := PackedStringArray()
				for index in story.clues:
					words.append(story.words[index])
				_check(" ".join(words) == " ".join(q.evidence), label + "exact words")
				story._toggle(0)
				_check(not screen.helped, label + "self-marking is independent")
				screen.find_clues.pressed.emit()
				_check(
					screen.used_clues and screen.helped and not screen.hints, label + "mark use separately"
				)
				_check(story.showing and story.inked == [0], label + "preserve own marks")
				_check(screen.find_clues.accessibility_name == "Hide clues", label + "toggle label")
				screen._support(q.hint, true)
				screen._support(q.hint, true)
				await process_frame
				var tip: Label = screen.tips
				smallest = mini(smallest, tip.get_rendered_font_size())
				_check(tip.get_line_count() <= tip.get_visible_line_count(), label + "hint fits")
				_check(story.get_content_height() <= story.size.y + 1, label + "passage fits")
				_check(story.showing, label + "marks persist on hints")
				if i == 0 and id in [54, 60, 68, 109, 119, 126, 142, 160]:
					await _capture("double-%d" % id)
				screen.find_clues.pressed.emit()
				_check(not story.showing and story.inked == [0], label + "hide only Pip’s marks")
				story._toggle(0)
				_check(story.inked.is_empty(), label + "unmark")
			screen.queue_free()
			await process_frame
	_check(supported == 245 and total == 368, "all passages")


func _play() -> void:
	game._practice([55] as Array[int], true)
	game.station.find_clues.pressed.emit()
	game.station._choose(0)
	_check(game.pilot.logbook.is_empty() and not game.pilot.sparks, "adult demo not counted")
	game._practice([55] as Array[int])
	var story: RichTextLabel = game.station.reading_passage
	await _capture("opening")
	story._toggle(story.words.find("jewels."))
	game.station.find_clues.pressed.emit()
	_check(game.station.marker_instructions.text.contains("underlined"), "overlapping marks explained")
	await _capture("marked")
	_check(game.support == (Pilot.REQUESTED | Pilot.CLUES), "separate help flag")
	game.station._choose(1)
	await _capture("retry")
	game.station.find_clues.pressed.emit()
	await _capture("hidden")
	game.station._choose(0)
	_check(game.station.current_star.modulate == UI.GOLD, "light the star")
	_check(root.gui_get_focus_owner().accessibility_name == "Finish", "announce the end of one question")
	await _capture("finish")
	var restored := Pilot.new()
	restored.path = game.pilot.path
	restored.resume()
	var item: Dictionary = restored.logbook.back()
	_check(item.help and restored.sparks == 3, "full reward")
	_check(item.support == (Pilot.REQUESTED | Pilot.CLUES | Pilot.RETRY), "log survives a reload")
	game._go("adult")
	game.journal._card(item.id, item.seed, item.support)
	await _capture("journal")
	var box: RichTextLabel = game.journal.find_children("*", "RichTextLabel", true, false).front()
	_check(box.showing and box.inked.is_empty(), "adult sees Pip’s marks only")
	for button: Button in game.journal.find_children("*", "Button", true, false):
		if button.accessibility_name == "Pip’s clues":
			button.pressed.emit()
	_check(not box.showing, "adult can hide marks")
	await _capture("unmarked")


func exercise() -> void:
	game = Game.instantiate()
	game.pilot.path = "user://clues-%d.json" % OS.get_process_id()
	root.add_child(game)
	await process_frame
	game.pilot.options.reduced = true
	game._apply()
	await _play()
	game._blank("home")
	if not shots or "--all" in OS.get_cmdline_user_args():
		await _cards()
	game.queue_free()
	await process_frame
	OS.delay_msec(200)
	await process_frame
	print(
		"Clue finder ",
		supported,
		"/",
		total,
		" cards. Smallest hint ",
		smallest,
		"px. ",
		checked,
		" checks, ",
		failed,
		" failures."
	)
	quit(1 if failed else 0)
