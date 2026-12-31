extends SceneTree

## godot --headless --fixed-fps 30 -s res://puzzles/receiver/test.gd
## Omit --headless and append -- --shots=/existing/folder for the gallery.
const UI := preload("res://ui/kit.gd")
const Game := preload("res://game/game.tscn")
const Receiver := preload("res://puzzles/receiver/receiver.gd")
const Chart := preload("res://puzzles/receiver/chart.gd")
const Printer := preload("res://puzzles/receiver/printer.gd")
const Effects := preload("res://game/sound.gd").SOUNDS
const MAP_KEYS := [
	{"Echo Caves": "cave", "Echo Woods": "pine", "Moon Caves": "moon"},
	{"Echo Falls": "north", "Ice Caves": "east", "Ice Falls": "south"},
	{"Echo Bay": "shell", "Echo Caves": "nut", "Star Bay": "leaf"},
	{"Star Lake": "moon", "Star Hill": "key", "Echo Hill": "sun"}
]

var shots := ""
var checks := 0
var failures := 0
var noises := 0
var items: Array


func _initialize() -> void:
	for option in OS.get_cmdline_user_args():
		if option.begins_with("--shots=") and DisplayServer.get_name() != "headless":
			shots = option.trim_prefix("--shots=")
	run.call_deferred()


func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL. " + label)


func _capture(label: String) -> void:
	if shots:
		await RenderingServer.frame_post_draw
		var art := root.get_texture().get_image()
		_check(art.save_png(shots.path_join(label + ".png")) == OK, label)


func _sound(kind: String) -> void:
	noises += 1
	_check(kind in Effects, kind)


func _tap(control: Control) -> void:
	var mouse := InputEventMouseButton.new()
	mouse.position = control.get_global_rect().get_center()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	root.push_input(mouse, true)
	mouse.pressed = false
	root.push_input(mouse, true)


func _map(chart: Chart, seed: int) -> void:
	var actual: Dictionary = {}
	for pair: Array in chart.legend:
		actual[pair[0]] = pair[1]
		var width := UI.BOLD.get_string_size(pair[0], HORIZONTAL_ALIGNMENT_LEFT, -1, Chart.LABEL_SIZE).x
		_check(width <= Chart.LABEL_WIDTH, "label " + str(pair[0]))
	_check(actual == MAP_KEYS[seed], "map " + str(seed))
	# A pupil who remembers the place from the demo must still need
	# both pieces of the signal when the map changes on the handoff.
	var card: Dictionary = items[61].variants[seed]
	var quoted: String = card.text.get_slice("“", 1).get_slice("”", 0)
	var clues := quoted.split(" ")
	if seed == 2:
		clues.append(card.text.get_slice("“", 2).get_slice("”", 0))
	_check(clues.size() == 2, "the transmission contains two quoted clues")
	if clues.size() != 2:
		return
	var matches := [0, 0]
	var destinations: Array[String] = []
	for name: String in actual:
		var pass_count := 0
		for i in 2:
			var word := name.get_slice(" ", i)
			var clue: String = clues[i]
			_check(not clue.is_empty(), "clue printed in passage")
			var part := clue.replace("…", "")
			var ending := clue.begins_with("…") or (seed == 2 and i == 1)
			if word.ends_with(part) if ending else word.begins_with(part):
				matches[i] += 1
				pass_count += 1
		if pass_count == 2:
			destinations.append(name)
	_check(matches == [2, 2], "each clue leaves two possibilities")
	_check(destinations.size() == 1, "unique map solution")
	if destinations.size() == 1:
		var place := destinations[0]
		_check((seed == 0) == (place == "Echo Caves"), "demo location changes on fresh turns")
		var choice: String = card.choices[0].to_lower().trim_prefix("a ").trim_prefix("the ")
		_check(choice == (place.to_lower() if seed == 0 else actual[place]), "the key matches the map")


func _mount(host: Node, pos: Vector2, id: int, seed: int, reduced: bool) -> Receiver:
	var card: Dictionary = items[id].variants[seed]
	var ordered: bool = card.get("order", false)
	var height := 193 if ordered else 283
	var frame := UI.panel(host, Rect2(pos, Vector2(316, height)), Color("0c3067"), UI.LINE, 28, 2)
	var receiver := Receiver.new()
	UI.mount(frame, receiver, Rect2(6, 5, 304, height - 57))
	receiver.tune(id, card, reduced)
	receiver.sound.connect(_sound)
	UI.label(frame, Rect2(10, height - 53, 296, 46), items[id].title, 26, UI.MINT, UI.BOLD)
	return receiver


func _gallery() -> void:
	var cases := [
		61,
		61,
		61,
		61,
		56,
		110,
		161,
		54,
		63,
		57,
		58,
		77,
		111,
		115,
		124,
		126,
		135,
		144,
		153,
		66,
		108,
		114,
		55,
		79,
		72,
		160
	]
	var page := Control.new()
	root.add_child(page)
	var batch: Array[Receiver] = []
	for i in cases.size():
		var offset := i % 15
		var p := Vector2(2 + 320 * (offset % 5), 8 + 297 * floori(offset / 5.))
		var receiver := _mount(page, p, cases[i], i if i < 4 else 0, false)
		batch.append(receiver)
		if offset == 14 or i == cases.size() - 1:
			var suffix := str(floori(i / 15.))
			await _capture("start" + suffix)
			for unit in batch:
				unit.feed(5)
				unit.art.tap()
				unit.art.set_process(false)
				unit.art._process(.34)
			await _capture("tap" + suffix)
			for unit in batch:
				unit.art._process(2.)
			await _capture("finish" + suffix)
			batch.clear()
			UI.clear(page)
	page.queue_free()
	await process_frame


func _integration() -> void:
	var game := Game.instantiate()
	game.pilot.path = "user://receiver-%d.json" % OS.get_process_id()
	game.pilot.can_write = false
	root.add_child(game)
	game.pilot.options.mute = true
	game._apply()
	await process_frame
	for seed in 4:
		game.pilot.counts["61"] = seed
		game._practice([61] as Array[int])
		await process_frame
		var map: Receiver = game.station.receiver
		_map(map.art as Chart, seed)
		var answer := root.gui_get_focus_owner()
		if shots:
			for i in 13:
				await process_frame
			await _capture("read-%d" % seed)
		_tap(map)
		await process_frame
		await process_frame
		_check(map.art.beat > 0.0 and map.art.beat < 1., "scan in station")
		map.set_reduced(true)
		_check(not map.art.is_processing() and map.art.beat == 1., "stop mid scan")
		_check(answer == root.gui_get_focus_owner(), "chart does not submit or move focus")
		_check(
			game.station.mistakes.is_empty() and not game.station.done and not game.support,
			"no hint or penalty"
		)
		game._go("adult")
		game.journal._card(61, seed)
		await _capture("answer-%d" % seed)
		var maps: Array = game.journal.find_children("*", "Control", true, false).filter(
			func(c: Control) -> bool: return c is Receiver
		)
		_check(maps.size() == 1, "review shows one chart")
		if not maps.is_empty():
			_map(maps[0].art, seed)
			_check(maps[0].mouse_filter == Control.MOUSE_FILTER_IGNORE, "review map is still")
	game.pilot.options.reduced = true
	game._apply()
	game._practice([56] as Array[int])
	await process_frame
	var toy: Printer = game.station.receiver.art
	_tap(game.station.roster[1])
	_check(toy.count == 1 and toy.position_on_roll == 1.0, "any piece advances the carriage")
	_tap(game.station.reconsider)
	_check(toy.count == 0 and toy.position_on_roll == 0.0, "undo advances in reverse")
	for i in 3:
		_tap(game.station.roster[i])
	_check(toy.count == 3, "three pieces")
	await _capture("print")
	if shots:
		for i: int in [
			54, 55, 57, 58, 63, 66, 72, 79, 108, 111, 114, 115, 124, 126, 135, 144, 150, 153, 157, 160
		]:
			game._practice([i] as Array[int])
			await _capture("story-%d" % i)
	game._blank("home")
	await preload("res://smoke/teardown.gd").close(game)


func run() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/atlas.json"))
	items = data.items
	if shots:
		await _gallery()
	var count := 0
	var stations := 0
	var sheet := Control.new()
	root.add_child(sheet)
	var first := UI.button(root, Rect2(650, 690, 300, 75), "Sample", Callable())
	UI.focus(first)
	await process_frame
	var test_unit := _mount(sheet, Vector2(130, 155), 57, 0, false)
	test_unit.tune(61, items[61].variants[3], false)
	_check(test_unit.get_child_count() == 1 and test_unit.art is Chart, "chart replaces the previous toy")
	test_unit.tune(0, {}, false)
	_check(test_unit.get_child_count() == 0 and test_unit.art == null, "unsupported station stays empty")
	_tap(test_unit)
	_check(noises == 0, "unsupported station stays quiet")
	UI.clear(sheet)
	for i in items.size():
		if not Receiver.supports(i):
			continue
		stations += 1
		_check(items[i].reading, "only English " + str(i))
		for seed in items[i].variants.size():
			var still: bool = seed % 2 == 0
			var initial := noises
			var card: Dictionary = items[i].variants[seed]
			var snapshot := card.duplicate(true)
			var unit := _mount(sheet, Vector2(130, 155), i, seed, still)
			var label := "%d.%d " % [i, seed]
			_check(noises == initial, label + "silent on arrival")
			_check(unit.focus_mode == Control.FOCUS_NONE, label + "not a puzzle answer")
			var toy := unit.art
			if toy is Chart:
				_map(toy, seed)
			_check(bool(card.get("order", false)) == (toy is Printer), label + "match instrument")
			if toy is Printer:
				unit.feed(card.choices.size())
				toy._process(1.)
				_check(toy.position_on_roll == card.choices.size(), label + "paper advanced")
				unit.feed(0)
				toy._process(1.)
				_check(toy.position_on_roll == 0, label + "paper rewound")
			_tap(unit)
			_check(noises == initial + 1 and toy.alternate, label + "one sound per tap")
			_check(root.gui_get_focus_owner() == first, label + "preserve answer focus")
			_check(toy.is_processing() != still, label + "less motion")
			toy._process(2.)
			_check(not toy.is_processing() and toy.lift == 1., label + "end at rest")
			_check(card == snapshot, label + "untouched question")
			UI.clear(sheet)
			count += 1
		await process_frame
	sheet.queue_free()
	first.queue_free()
	await process_frame
	await _integration()
	print(
		"Pocket radio ",
		stations,
		" stations, ",
		count,
		" cards, ",
		checks,
		" checks, ",
		failures,
		" failures."
	)
	quit(1 if failures else 0)
