extends SceneTree

## Exercise the same Grown-ups view an adult opens after the player quits.
## Only an isolated profile is used. Do not write to the real save.
const Game := preload("res://game/game.tscn")
const Pilot := preload("res://game/pilot.gd")
const Review := preload("res://ui/activity.gd")
const Reader := preload("res://game/reader.gd")
var checks := 0
var failed := 0
var game: Node


func _initialize() -> void:
	exercise.call_deferred()


func _check(value: bool, rule: String) -> void:
	checks += 1
	if not value:
		printerr("FAIL. " + rule)
		failed += 1


func _button(name: String) -> void:
	for child: Button in root.find_children("*", "Button", true, false):
		if child.is_visible_in_tree() and child.accessibility_name == name:
			child.pressed.emit()
			return
	_check(false, "missing button " + name)


func _done(state: Review) -> int:
	var n := 0
	for c in state.cards:
		n += int(c.done)
		_check(not c.title.is_empty() and not c.goal.is_empty(), "review title and task")
		_check(not c.detail.is_empty() and not c.ask.is_empty(), "worked example and conversation")
	return n


func _levels() -> void:
	var journal: Control = game.journal
	var atlas: Dictionary = game.pilot.atlas
	for i in atlas.topics.size():
		journal._list(i, 0)
		var topic: Dictionary = atlas.topics[i]
		for level: String in ["start", "practise", "stretch", "all"]:
			var btn: Button = journal.content.get_node("Level")
			btn.pressed.emit()
			btn = journal.content.get_node("Level")
			_check(btn.has_focus() and btn.accessibility_name.ends_with(level.capitalize()), "level focus")
			var count := 0
			for id: int in topic.ids:
				if level == "all" or atlas.items[id].level == level:
					count += 1
			_check(count > 0, "can always play")
			var played := 0
			for child: Button in journal.content.find_children("*", "Button", false, false):
				if child.position.x == 157:
					played += 1
			_check(played == mini(6, count), "page size")
		journal._change_level()
	journal._list(15, 0)
	journal._change_level()
	journal._change_level()
	journal._change_level()
	_button("Play two puzzles")
	_check(game.screen == "practice" and game.pack.size() == 2, "launch filtered practice")
	_check(78 in game.pack and 148 in game.pack, "only stretch spelling")


func exercise() -> void:
	game = Game.instantiate()
	var pilot: Pilot = game.pilot
	pilot.path = "user://club-%s.json" % OS.get_process_id()
	pilot.can_write = false
	root.add_child(game)
	await process_frame
	pilot.projects = JSON.parse_string(
		JSON.stringify(
			{
				"courier":
				{
					"completed": [0, 20],
					"hints": {"0": true, "20": false},
					"sent": {"0": "L.R.", "20": "LRRR."},
					"discoveries": [0],
					"unwrapped": [0],
					"boards": {"27": "L.R."},
					"lighter": {"0": "LR.."},
					"heavier": {"0": "LRR."},
					"weighings":
					{"0": {"packing": 0, "board": "L.R.", "lower": "LR..", "upper": "LRR.", "hint": true}}
				},
				"haven": {"earned": ["twins", "party"]},
				"radio": {"version": 1, "index": 6, "stage": "edit", "trip": 0},
				"rail": {"medals": [4, 6, 7, 8, 14]}
			}
		)
	)
	var review := Review.new()
	for i in 4:
		review.prepare(pilot, i)
		_check(_done(review) == [2, 6, 2, 5][i], "JSON stamps for " + Review.NAMES[i])
		_check(review.slot == [2, 5, 20, 14][i], "last completed task")
	review.prepare(pilot, 2)
	_check(review.cards[0].status.ends_with("Hint used"), "hint record follows job")
	_check(review.cards[0].detail.contains("2 kg  =  2 kg"), "actual recorded delivery shown")
	_check(review.cards[20].detail.contains("250 g"), "mixed sums")
	_check(review.cards[20].status.ends_with("No hint requested"), "show no requested hint")
	pilot.projects.courier.erase("hints")
	pilot.projects.courier.erase("sent")
	review.prepare(pilot, 2)
	_check(review.cards[20].status.ends_with("Hint use unknown"), "never infer help for older deliveries")
	_check(not review.cards[20].detail.contains("Last delivery"), "lost receipt not reconstructed")
	game._go("adult")
	_button("Clubhouse progress")
	await process_frame
	_check(game.journal.section == "games", "club log available")
	_button("Mystery cargo   •   1 toy")
	var toy: Dictionary = game.journal.activity.cards[0]
	_check(toy.title == "Pogo" and toy.status.ends_with("Hint used"), "revealed mystery")
	_check(
		toy.detail.contains("2 kg") and toy.goal.contains("1 kg") and toy.goal.contains("3 kg"),
		"review both clues"
	)
	_button("Open Star Freight")
	await process_frame
	game._escape()
	await process_frame
	_check(game.journal.activity.mystery and game.journal.activity.slot == 0, "return to mystery review")
	_button("Delivery jobs")
	for i in 4:
		_button(Review.NAMES[i])
		await process_frame
		_check(game.journal.activity.which == i, "correct game")
		game.journal._games(i, 3)
		_button("Open " + Review.NAMES[i])
		await process_frame
		_check(game.screen == "project" and game.detail == i, "game launched")
		game._escape()
		await process_frame
		_check(game.screen == "adult" and game.journal.section == "games", "return to Clubhouse progress")
		_check(game.journal.activity.slot == 3 and game.journal.activity.which == i, "restore selected task")
	_button("Back")
	_button("Skills and answers")
	_button("Mass and scales")
	await process_frame
	_check(game.screen == "project" and game.detail == 2, "mass discovery")
	game._escape()
	await process_frame
	_check(game.journal.section == "shelves" and game.journal.subject == 0, "return to maths")
	game.journal._list(7, 1)
	_button("Mass and scales")
	await process_frame
	game._escape()
	await process_frame
	_check(
		game.journal.section == "list" and game.journal.group_id == 7 and game.journal.cursor == 1,
		"back to measures page two"
	)
	game._go("topics")
	_button("English")
	_button("Fix Bit’s radio")
	await process_frame
	game._escape()
	await process_frame
	_check(game.journal.section == "shelves" and game.journal.subject == 1, "return to English")
	_levels()
	game._go("episode", 2)
	game._go("project", 1)
	await process_frame
	game._escape()
	await process_frame
	_check(game.screen == "episode" and game.detail == 2, "return to Ghost Signal")
	var ids: Array[int] = [54]
	game._practice(ids, true)
	var initial: int = game.seed_index
	game._summary()
	_button("Try the same")
	_check(not game.demo and game.seed_index == initial, "rehearse exactly")
	game._practice(ids, true)
	game._summary()
	_button("Try another")
	_check(not game.demo and game.seed_index != initial, "switch to a fresh example")
	var still := InputEventMouseMotion.new()
	still.position = Vector2(1089, 609)
	root.push_input(still, true)
	var keyboard := InputEventKey.new()
	keyboard.keycode = KEY_LEFT
	keyboard.pressed = true
	root.push_input(keyboard, true)
	keyboard.pressed = false
	root.push_input(keyboard, true)
	for answer: Button in game.station.roster:
		_check(answer.get_theme_stylebox("hover") == answer.get_theme_stylebox("normal"), "neutral handoff")
	still.relative = Vector2(18, 9)
	still.position += still.relative
	root.push_input(still, true)
	for answer: Button in game.station.roster:
		_check(
			answer.get_theme_stylebox("hover") != answer.get_theme_stylebox("normal"), "normal hover returns"
		)
	_check(pilot.logbook.is_empty() and pilot.sparks == 0, "no practice recorded yet")
	pilot.solve(54, game.seed_index, false, true)
	game._summary()
	_button("Grown-ups")
	_check(game.screen == "adult" and game.journal.section == "log", "review a turn after a demo")
	game.journal._card(54, 0)
	_button("View first hint")
	_button("View first hint")
	var length: int = pilot.atlas.items[54].variants.size()
	for n in length:
		var next := pilot.seed_for(54)
		_check(next == (n + 2) % length, "rotate from last example seen")
		pilot.solve(54, next, false, true)
	_check(
		(
			Reader.plain({"text": "It costs 20p.", "ask": "What is 4 × 3 cm?"})
			== "It costs 20 pence. What is 4  times  3 centimetres?"
		),
		"spoken quantity"
	)
	_check(
		(
			Reader.plain({"text": "Pack 1 kg.", "ask": "Will 750 g fit?"})
			== "Pack 1 kilogram. Will 750 grams fit?"
		),
		"mixed units"
	)
	for row: Dictionary in pilot.atlas.items:
		for card: Dictionary in row.variants:
			var text := Reader.plain(card)
			_check(
				not text.is_empty() and not text.contains("×") and not text.contains("<"),
				"accessible puzzle prompt"
			)
	game._go("settings")
	_button("Credits")
	await process_frame
	var notices := root.find_children("*", "RichTextLabel", true, false)
	_check(game.screen == "credits" and notices.size() == 1, "read credits")
	if notices:
		_check(
			(
				notices[0].text.contains("Permission is hereby granted")
				and notices[0].text.contains("Godot Engine contributors")
			),
			"offline notices"
		)
	game._escape()
	_check(game.screen == "settings", "back from credits")
	game._practice([0] as Array[int])
	game.station.set_listening(true, true)
	_check(game.station.read_text.visible, "reader button")
	game.station.set_listening(false, false)
	_check(not game.station.read_text.visible, "mute reader")
	game._escape()
	game._go("settings")
	_button("Credits")
	_check(game.overlay == "credits", "credits during play")
	game._escape()
	game._escape()
	game._escape()
	_check(game.station != null and game.overlay == "" and game.screen == "practice", "back to puzzle")
	game.queue_free()
	await process_frame
	await create_timer(.2).timeout
	print("FAMILY ", checks, " checks, ", failed, " failures.")
	quit(1 if failed else 0)
