extends SceneTree
## Optional rendered run: pass -- /an/existing/directory after the script.
## The temporary captain never writes to the actual profile.

const Game := preload("res://game/game.tscn")
const Guide := preload("res://puzzles/pip/guide.gd")
const Order := preload("res://puzzles/pip/ordering.gd")
const UI := preload("res://ui/kit.gd")
const EXAMPLES := {
	5: 0, 14: 1, 23: 2, 29: 17, 37: 0, 46: 0, 49: 31, 83: 2, 88: 3, 97: 55, 100: 2, 146: 2
}

var game: Node
var failures := 0
var checks := 0
var variants := 0
var shots := ""
var location := ""


func _initialize() -> void:
	exercise.call_deferred()


func _check(condition: bool, rule: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		if failures < 20:
			printerr("FAIL. ", location, " ", rule)


# Calculate a comparable quantity independently from the label.
func _quantity(label: String) -> int:
	if label.contains(":"):
		var time := label.split(":")
		return 60 * int(time[0]) + int(time[1])
	if label.contains("×"):
		var terms := label.split("+")
		var factors := terms[0].split("×")
		return int(factors[0].strip_edges()) * int(factors[1].strip_edges()) + (
			int(terms[1].strip_edges()) if terms.size() > 1 else 0
		)
	if label.ends_with(" m"):
		return int(label.trim_suffix(" m")) * 100
	return int(label.trim_suffix(" cm"))


func _legibility(board: Order) -> void:
	var room := 666 if Order.JUMP in board._valid else 920
	if board.kind == Order.Kind.LENGTH and board.state.pair.size() == 2:
		room = 440
	var header := UI.TITLE.get_string_size(board._headline, HORIZONTAL_ALIGNMENT_LEFT, -1, 28)
	_check(header.x <= room, "heading at 28 px " + board._headline)
	var tip := UI.BOLD.get_string_size(board.help, HORIZONTAL_ALIGNMENT_LEFT, -1, 23)
	_check(tip.x <= 860, "tip at 23 px " + board.help)


func _test_variant(id: int, q: Dictionary, shuffle: Array[int]) -> void:
	var board := Guide.build(Order, id, q, shuffle) as Order
	board.reduced = true
	board.state = board.fresh()
	board._sync()
	_check(not board.complete(), "do not show the result on entry")
	_check(board.tags.size() == shuffle.size(), "one label per tile")
	var sorted: Array[int] = []
	for i in shuffle.size():
		var tag := board.tags[i]
		var label: String = q.choices[shuffle[i]]
		_check(tag.label == label, "shuffle is preserved")
		_check(tag.value == _quantity(label), "exact quantities")
		_check(not board.spots.has("ticket%d" % i), "comparison follows construction")
		sorted.append(tag.value)
	sorted.sort()
	for i in sorted.size():
		_check(sorted[i] == _quantity(q.choices[i]), "the model supports the original sort key")
		if i:
			_check(sorted[i] > sorted[i - 1], "the answer order is unique")
	_legibility(board)
	for move in 10:
		board._activate(board.first)
		for tag in board.tags:
			if board.kind in [Order.Kind.PODS, Order.Kind.PRODUCT]:
				var expected := mini(tag.rows, move + 1) * tag.each
				if move >= board.rows:
					expected += tag.extra
				_check(board._loaded(tag) == expected, "one row at a time, loose items last")
		_legibility(board)
		if board.complete():
			break
	_check(board.complete(), "all cards comparable")
	var after := board.state.duplicate(true)
	board._activate("undo")
	_check(not board.complete(), "undo final step")
	board._activate(board.first)
	_check(board.state == after, "replay")
	if board.kind in [Order.Kind.PODS, Order.Kind.PRODUCT]:
		board._activate("reset")
		board._activate(Order.JUMP)
		for tag in board.tags:
			_check(board._loaded(tag) == tag.rows * tag.each, "a shortcut never adds loose cogs")
		if not board.complete():
			board._activate(board.first)
		_check(board.state == after, "fast route and single steps agree")
	for i in shuffle.size():
		for j in range(i + 1, shuffle.size()):
			board._activate("ticket%d" % j)
			board._activate("ticket%d" % i)
			_check(board.state.pair == [j, i], "arbitrary pair")
			_legibility(board)
			var a := board.tags[i]
			var b := board.tags[j]
			_check(board._partner_value(a) == b.value, "pair uses displayed quantities")
			_check(board._partner_value(b) == a.value, "compare from either direction")
			if board.kind == Order.Kind.PLACE_VALUE:
				var col := board._deciding_place()
				_check(board._digit(a, col) != board._digit(b, col), "actual distinguishing digit")
				for earlier in col:
					_check(board._digit(a, earlier) == board._digit(b, earlier), "tied larger place")
			else:
				var gap := absi(a.value - b.value)
				_check(board._headline.contains(str(gap)), "distance between selected quantities")
			if board.kind != Order.Kind.PODS:
				board._activate(Order.FIRST)
				_legibility(board)
				board._activate("undo")
			board._activate("undo")
			board._activate("undo")
			_check(board.state == after, "undo comparison")
	board._activate("reset")
	_check(board.state == board.fresh(), "reset clears the comparison")
	board.free()


func _catalogue(bank: Dictionary) -> void:
	for id in bank.items.size():
		var item: Dictionary = bank.items[id]
		if item.reading or not item.variants[0].get("order"):
			continue
		_check(id in EXAMPLES, "new ordering jobs need an example")
		for index in item.variants.size():
			var q: Dictionary = item.variants[index]
			location = "%d-%d" % [id, index]
			_check(Guide.for_station(id, q) == Order, "correct guide")
			var shuffle: Array[int] = []
			shuffle.assign(range(q.choices.size()))
			shuffle.reverse()
			_test_variant(id, q, shuffle)
			var rotate: int = shuffle.pop_back()
			shuffle.push_front(rotate)
			_test_variant(id, q, shuffle)
			variants += 1
	_check(variants == 532, "all 532 versions")


func _keyboard(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	for pressed in [true, false]:
		event.pressed = pressed
		root.push_input(event, true)


func _tap(control: Control) -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = control.get_global_rect().get_center()
	for pressed in [true, false]:
		click.pressed = pressed
		root.push_input(click, true)


func _shot(id: int, stage: String) -> void:
	if shots:
		await RenderingServer.frame_post_draw
		var path := shots.path_join("%03d-%s.jpg" % [id, stage])
		_check(root.get_texture().get_image().save_jpg(path, .95) == OK, "save capture")


func _reachable(start: Control, target: Control) -> bool:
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


func _play(id: int) -> void:
	location = "Station %d" % id
	game.pilot.counts[str(id)] = EXAMPLES[id]
	var chosen: Array[int] = [id]
	game._practice(chosen, true)
	await process_frame
	var station: Control = game.station
	var order: Array = station.numbers.duplicate()
	_check(order != station.expected and station.order, "shuffled question")
	_check(station.try_with_pip.visible, "offered before trying")
	# Place one piece, use help and make sure the partial answer survives.
	station._choose(0)
	UI.focus(station.try_with_pip)
	_keyboard(KEY_ENTER)
	await process_frame
	var guide: Guide = station.pip_guide
	_check(guide and guide.visible, "open with keyboard")
	if not guide:
		return
	var board := guide.board as Order
	for i in order.size():
		_check(board.tags[i].label == station.q.choices[order[i]], "actual ticket order")
	_check(guide.prompt.get_rendered_font_size() >= 24, "legible story")
	_check(guide.ask.get_rendered_font_size() >= 25, "legible question")
	await _shot(id, "start")
	_keyboard(KEY_ENTER)
	await process_frame
	var draft := board.state.duplicate(true)
	_check(draft.step == 1, "first keyboard step")
	await _shot(id, "step")
	_keyboard(KEY_ESCAPE)
	await process_frame
	_check(not guide.visible and station.main.visible and game.overlay == "", "escape exits just the model")
	_check(station.guessed == [0] and station.numbers == order, "partial answer retained")
	_tap(station.try_with_pip)
	await process_frame
	_check(guide.visible and board.state == draft, "resume from last move")
	_tap(board.spots["undo"])
	await process_frame
	_tap(board.spots["picture0"])
	await process_frame
	_check(board.state == draft, "picture advances as well as button")
	for move in 10:
		if board.complete():
			break
		_tap(board.spots[board.first])
		await process_frame
	_check(board.complete() and not station.done, "comparison leaves the puzzle unsolved")
	for index in order.size():
		var card := board.spots["ticket%d" % index]
		_check(_reachable(board.spots[Order.FIRST], card), "keyboard can reach card")
		_check(_reachable(card, guide.close), "keyboard can go back")
	await _shot(id, "full")
	if board.kind == Order.Kind.PRODUCT:
		_tap(board.spots[Order.FIRST])
		await process_frame
		_check(board.state.compare, "line up in tens")
		await _shot(id, "tens")
	var i := order.find(0)
	var j := order.find(1)
	_tap(board.spots["ticket%d" % i])
	await process_frame
	_tap(board.spots["ticket%d" % j])
	await process_frame
	_check(board.state.pair == [i, j], "pointer comparison")
	await _shot(id, "compare")
	if board.kind == Order.Kind.LENGTH:
		_tap(board.spots["ticket%d" % order.find(order.size() - 1)])
		await process_frame
		await _shot(id, "other")
	_keyboard(KEY_ESCAPE)
	await process_frame
	_check(station.main.visible and station.guessed == [0], "keyboard exits from a pair")
	for index in range(1, order.size()):
		station._choose(index)
	_check(station.done and station.helped and game.pilot.logbook.is_empty(), "finish the demo")
	# Return during a repair too. The checked pieces must remain fixed.
	game._practice(chosen, true)
	await process_frame
	station = game.station
	station._choose(1)
	station._choose(0)
	for index in range(2, order.size()):
		station._choose(index)
	_check(station.repairing and not station.done, "first two swapped")
	var repairing: Array = station.guessed.duplicate()
	UI.focus(station.try_with_pip)
	_keyboard(KEY_ENTER)
	await process_frame
	_check(station.pip_guide.visible, "guide remains available during repair")
	_keyboard(KEY_ESCAPE)
	await process_frame
	_check(station.repairing and station.guessed == repairing, "repair retained")
	station._choose(0)
	_check(station.done, "repair and finish")


func exercise() -> void:
	if OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		shots = OS.get_cmdline_user_args()[0]
	game = Game.instantiate()
	game.pilot.path = "user://ordering-%d.json" % OS.get_process_id()
	game.pilot.can_write = false
	game.pilot.options.reduced = true
	root.add_child(game)
	await process_frame
	UI.reduced = true
	UI.pad = true
	_catalogue(game.pilot.atlas)
	for id in EXAMPLES:
		await _play(id)
	game.queue_free()
	await process_frame
	OS.delay_msec(150)
	await process_frame
	print("Ordering %d cards, %d checks, %d failures." % [variants, checks, failures])
	quit(1 if failures else 0)
