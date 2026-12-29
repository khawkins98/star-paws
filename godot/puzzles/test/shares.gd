extends SceneTree
## Check the choice of equal shares separately from the count in one.
## Optionally pass an existing folder after -- to capture the rendered steps.

const Guide := preload("res://puzzles/pip/guide.gd")
const Sets := preload("res://puzzles/pip/sets.gd")
const Game := preload("res://game/game.tscn")
const UI := preload("res://ui/kit.gd")
const CASES := {42: [0, 6], 43: [0], 94: [7], 159: [0, 7]}

var game: Node
var location := ""
var shots := ""
var variants := 0
var checks := 0
var failures := 0


func _initialize() -> void:
	exercise.call_deferred()


func _check(test: bool, message: String) -> void:
	checks += 1
	if not test:
		failures += 1
		if failures < 12:
			printerr("FAIL. ", location, " ", message)


func _test_pile(b: Sets, total: int) -> void:
	var points := b._pile_positions(Sets.PILE, total)
	_check(points.size() == total, "one counter per object")
	var previous: Array[Vector2] = []
	for point in points:
		_check(Sets.PILE.grow(-17).has_point(point), "objects stay inside the pile")
		for prior in previous:
			if point.distance_to(prior) < 47:
				_check(false, "crowded counters")
		previous.append(point)


func _test_card(id: int, q: Dictionary) -> void:
	_check(Guide.for_station(id, q) == Sets, "offered at this station")
	var b := Guide.build(Sets, id, q) as Sets
	b.reduced = true
	b.state = b.fresh()
	b._sync()
	var initial := b.state.duplicate(true)
	var groups := 4 if q.text.to_lower().contains("quarter") else 2
	var total := int(q.choices[0]) * groups
	_check(b._whole() == total, "whole matches original answer and share")
	_check(b.groups == groups, "halves or quarters")
	_check(b.choosing() and b.result().is_empty(), "neutral opening")
	_check(b.first == "compare_parts" and not b.state.clue, "no split is preselected")
	_test_pile(b, total)
	var area := b.area("split2")
	_check(area.size.x >= 240 and area.size.y >= 120, "large tap targets")
	for n in range(2, 5):
		var id_in := "split%d" % n
		_check(b.area(id_in).size == area.size, "equal size choices")
		if n > 2:
			_check(not b.area(id_in).intersects(b.area("split%d" % (n - 1))), "separate choices")
		if n == groups:
			continue
		b._activate(id_in)
		_check(b.choosing() and b.state.clue and b.state.split == n, "compare the chosen split")
		_check(b.state.dealt == 0 and b.result().is_empty(), "keep the whole available")
		_check(b.help.contains(Sets.PARTS[n]), "explain what the split would make")
		b._activate("undo")
		_check(b.state == initial, "undo split")
	b._activate(b.first)
	_check(b.state.clue and b.state.split == 0 and b.result().is_empty(), "clue has no count")
	b._activate("split3")
	b._activate("split%d" % groups)
	_check(not b.choosing() and not b.state.dealt and b.first == "build", "empty groups")
	b._activate("undo")
	_check(b.choosing() and b.state.split == 3, "undo returns to comparison")
	b._activate("split%d" % groups)
	for step in int(q.choices[0]):
		_check(not b.complete(), "do not stop early")
		b._activate("tray0" if not step else b.first)
		_check(b.state.dealt == step + 1 and b._subtotal() == groups * (step + 1), "one in each")
		var left := total - groups * (step + 1)
		_check(b._pile_positions(Sets.POOL, left).size() == left, "remaining collection")
	_check(b.complete() and b.result() == q.choices[0], "answer in objects")
	_check(b._subtotal() == total, "the whole has been shared")
	b._activate("undo")
	_check(not b.complete(), "undo last round")
	b._activate("reset")
	_check(b.state == initial and b.choosing(), "reset clears the split")
	b.free()
	variants += 1


func _capture(stage: String) -> void:
	if shots:
		await RenderingServer.frame_post_draw
		var path := shots.path_join("%s-%s.png" % [location, stage])
		_check(root.get_texture().get_image().save_png(path) == OK, "render " + stage)


func _tap(button: Control) -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = button.get_global_rect().get_center()
	for down in [true, false]:
		click.pressed = down
		root.push_input(click, true)


func _can_reach(start: Control, target: Control) -> bool:
	var queue: Array[Control] = [start]
	var visited: Array[Control] = []
	while queue:
		var current: Control = queue.pop_back()
		if current == target:
			return true
		visited.append(current)
		for side in [SIDE_BOTTOM, SIDE_TOP, SIDE_LEFT, SIDE_RIGHT]:
			var neighbor := current.find_valid_focus_neighbor(side)
			if neighbor and neighbor not in visited and neighbor not in queue:
				queue.append(neighbor)
	return false


func _play(id: int, variant: int) -> void:
	location = "%d-%d" % [id, variant]
	game.pilot.counts[str(id)] = variant
	var chosen: Array[int] = [id]
	game._practice(chosen, true)
	await process_frame
	var station: Control = game.station
	var order: Array = station.numbers.duplicate()
	_tap(station.try_with_pip)
	await process_frame
	var guide: Guide = station.pip_guide
	_check(guide and guide.visible, "can open with pointer")
	if not guide:
		return
	var b := guide.board as Sets
	_check(b.spots["compare_parts"].has_focus(), "focus is neutral")
	for n in range(2, 5):
		var spot := b.spots["split%d" % n]
		_check(_can_reach(b.spots[b.first], spot), "reachable with arrows")
		_check(_can_reach(spot, guide.close), "reachable way back")
	_check(guide.prompt.get_rendered_font_size() >= 24, "clear story")
	_check(guide.ask.get_rendered_font_size() >= 25, "clear question")
	await _capture("start")
	_tap(b.spots[b.first])
	await process_frame
	await _capture("clue")
	_tap(b.spots["split3"])
	await process_frame
	_check(b.choosing() and b.state.clue, "thirds trigger comparison")
	_check(station.numbers == order and not station.done, "comparison does not submit an answer")
	await _capture("thirds")
	_tap(b.spots["split%d" % b.groups])
	await process_frame
	_check(b.spots["build"].visible and not b.spots["split3"].visible, "ready to deal")
	await _capture("chosen")
	_tap(b.spots["tray0" if variant == 0 else "reserve"])
	await process_frame
	_check(b.state.dealt == 1, "tap tray or reserve to deal")
	await _capture("first")
	_tap(guide.close)
	await process_frame
	_check(not guide.visible and station.main.visible, "return voluntarily")
	_tap(station.try_with_pip)
	await process_frame
	_check(guide.visible and b.state.dealt == 1 and not b.choosing(), "resume in place")
	for i in 12:
		if b.complete():
			break
		_tap(b.spots["build"])
		await process_frame
	_check(b.complete() and b.result() == station.q.choices[0], "finish the model")
	await _capture("done")
	_tap(guide.close)
	await process_frame
	_check(not station.done and order == station.numbers, "answer separately")
	station._choose(0)
	_check(station.done and game.pilot.logbook.is_empty(), "preserve demo")


func exercise() -> void:
	if OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		shots = OS.get_cmdline_user_args()[0]
	game = Game.instantiate()
	game.pilot.path = "user://shares-%d.json" % OS.get_process_id()
	game.pilot.can_write = false
	game.pilot.options.reduced = true
	root.add_child(game)
	await process_frame
	UI.reduced = true
	for id in CASES:
		var bank: Array = game.pilot.atlas.items[id].variants
		for i in bank.size():
			location = "%d-%d" % [id, i]
			_test_card(id, bank[i])
		for i in CASES[id]:
			await _play(id, i)
	_check(variants == 154, "all fractions of quantities covered")
	game.queue_free()
	await process_frame
	OS.delay_msec(150)
	await process_frame
	print("Shares %d variants, %d checks, %d failures." % [variants, checks, failures])
	quit(1 if failures else 0)
