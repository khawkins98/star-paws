extends SceneTree

const Hangar = preload("res://hangar/hangar.gd")
const Blueprint = preload("res://hangar/blueprint.gd")

const Fleet = preload("res://hangar/fleet.gd")
const ANSWERS := [
	[32, 33, 34],
	[25, 26, 32, 33, 34],
	[18, 19, 25, 26, 27, 32, 34],
	[20, 26, 32, 39],
	[4, 12, 18, 20, 26, 33],
	[6, 11, 20, 25, 33, 34, 39],
	[4, 6, 12, 18, 26, 33, 41],
	[13, 19, 25, 26, 27, 32, 33, 39],
	[11, 13, 19, 20, 26, 32, 33, 39, 41],
]

var screen: Hangar
var failures := 0
var rewards := 0
var values := {}
var prefix := ""
var takeoffs := 0


func _initialize() -> void:
	call_deferred("_start")


func _save(key: String, value: Variant) -> void:
	if key == "reward":
		rewards += int(value)
	else:
		values[key] = value


func _check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		push_error(label)


func _capture(index: int) -> void:
	if prefix.is_empty():
		return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(prefix + "%02d.png" % index)


func _start() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() and args[0] != "-":
		prefix = args[0]
	var atlas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/atlas.json"))
	screen = Hangar.new()
	screen.configure({"paint": 0, "sparks": 10, "paints": atlas.paints, "round": 0, "reduced": false})
	screen.changed.connect(_save)
	screen.test_flight.connect(func() -> void: takeoffs += 1)
	root.add_child(screen)
	await process_frame
	if args.has("-"):
		screen.back.connect(quit)
		return
	var model := screen.plan
	await _capture(0)
	_check("block ship" in screen._guide.text and "Classic" in screen._save_note.text, "predict first edit")
	screen.brushes[2].press()
	screen.cells[7].press()
	_check(model.ship[7] == "3" and "Classic" in screen._status.text, "first edit explains ship switch")
	await _capture(14)
	var first_build := model.ship
	screen._original.press()
	_check(model.ship.is_empty() and model.draft == first_build, "Classic keeps first edits")
	screen._undo.press()
	_check(model.ship == Blueprint.STARTER, "Undo edits the block ship")
	screen._original.press()
	screen.chips[3].press()
	_check(screen.paint == 0, "locked skin kept")
	screen.chips[1].press()
	_check(values.get("paint") == 1, "paint saved")
	screen._fleet_tab.press()
	await _capture(6)
	_check(screen.shelf.cards.size() == 1, "starter fleet")
	screen._build_tab.press()
	screen._custom.press()
	_check(values.get("ship") == Blueprint.STARTER, "starter equipped")
	_check(Blueprint.STARTER not in Blueprint.PLANS, "repairs are distinct from starter")
	screen.chips[1].press()
	screen.brushes[3].press()
	screen.cells[0].press()
	_check(model.draft[0] == "4" and model.draft[6] == "4", "paired studs")
	screen._mirror.press()
	screen.brushes[2].press()
	var face := screen.preview._face(7)
	var center := (face[0] + face[2]) / 2
	_check(screen.preview._pick(center) == 7, "projected socket matches board")
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.position = center
	tap.pressed = true
	screen.preview._spin(tap)
	tap.pressed = false
	screen.preview._spin(tap)
	_check(model.draft[7] == "3" and model.draft[13] == "0", "asymmetric blocks")
	await _capture(1)
	var saved := model.draft
	screen._clear()
	_check(model.draft.count("1") == 8 and Blueprint.valid(model.draft), "bare chassis")
	screen._undo.press()
	_check(model.draft == saved, "undo")
	screen._redo.press()
	_check(model.draft != saved, "redo")
	screen._undo.press()
	screen._original.press()
	_check(model.ship == "" and model.draft == saved, "classic preserves plan")
	screen._wing_tab.press()
	await _capture(2)
	_check(model.hint == 32 and "row 5" in screen._tip.text, "teaching points to an open square")
	for step in ANSWERS.size():
		if step:
			screen._next()
		var exact: Array = ANSWERS[step]
		_check(Blueprint.valid(Blueprint.PLANS[step]), "valid board %d" % step)
		for index in 42:
			_check(Blueprint.PLANS[step][index] == Blueprint.PLANS[step][Blueprint.twin(index)], "mirror %d" % step)
		_check(root.gui_get_focus_owner() == screen.cells[exact[0]], "focus an open square")
		if step == 4:
			await _capture(7)
		_check(model.gaps == exact, "answer key %d" % step)
		screen.cells[0].press()
		_check(model.gaps == exact, "safe retries")
		screen._hint()
		_check(model.hint == exact[0], "hint highlights a target")
		if step == 0:
			await _capture(3)
		for index in exact:
			_check(model.repair[index] == "0" and model.repair[Blueprint.twin(index)] != "0", "valid gap")
			screen.cells[index].press()
		_check(model.gaps.is_empty() and model.repair == Blueprint.PLANS[step], "complete reflection")
		screen.cells[exact[0]].press()
		_check(values.get("round") == step + 1 and rewards == (step + 1) * 5, "one reward per solved puzzle")
		_check(values.get("draft") == saved, "solving leaves an existing build unchanged")
		_check(
			screen.fleet.ships.size() == step + 2 and screen.fleet.ships[step + 1].layout == model.repair, "repair kept"
		)
		if step == 0:
			await _capture(4)
			screen.chips[2].press()
			_check(screen.paint == 2, "reward unlocks a new paint")
	screen._use.press()
	screen._test.press()
	_check(values.get("ship") == Blueprint.PLANS.back() and takeoffs == 1, "repaired ship ready for flight")
	_check(model.undo.is_empty(), "undo never crosses ships")
	await _capture(5)
	screen._fleet_tab.press()
	_check(screen.shelf.page == 2 and screen.shelf.cards.size() == 2, "paging")
	await _capture(8)
	var last := model.draft
	screen.preview.hit.emit(0)
	_check(model.draft == last, "rotating a fleet preview cannot edit ships")
	screen.chips[4].press()
	_check(values.fleet.ships[9].paint == 4 and values.fleet.ships[0].paint == 1, "paint stays with each ship")
	_press("Previous page")
	await _capture(9)
	_press("Previous page")
	await _capture(10)
	screen.shelf.cards[0].press()
	_check(model.draft == saved and model.ship == saved and screen.paint == 1, "restore favourite and its paint")
	screen._fleet_tab.press()
	_press("Copy Ship 1")
	_check(screen.fleet.ships.size() == 11 and model.ship == saved and screen.paint == 1, "copy")
	screen.cells[0].press()
	_check(model.ship != saved and screen.fleet.ships[0].layout == saved, "independent copy")
	screen._fleet_tab.press()
	_press("New ship")
	_check(model.ship == Blueprint.CHASSIS and screen.fleet.ships.size() == 12, "empty ship")
	screen.chips[3].press()
	screen.cells[16].press()
	_check(model.draft[16] != "0", "build new")
	await _capture(11)
	var config: Dictionary = JSON.parse_string(JSON.stringify(values))
	_check(config.fleet.active is float and config.fleet.ships[11].paint is float, "JSON numbers are floats")
	config.merge({"paints": atlas.paints, "sparks": screen.sparks, "reduced": true})
	root.remove_child(screen)
	screen.queue_free()
	await process_frame
	screen = Hangar.new()
	screen.configure(config)
	screen.changed.connect(_save)
	root.add_child(screen)
	await process_frame
	_check(screen.paint == 3 and screen.fleet.active == 11 and screen.plan.ship == values.ship, "JSON restores active")
	_check(screen.fleet.ships == values.fleet.ships and screen.fleet.ships[9].paint == 4, "JSON preserves all ships")
	screen._fleet_tab.press()
	await _capture(12)
	screen.shelf.cards[1].press()
	_check(screen.plan.ship == Blueprint.PLANS[8] and screen.paint == 4, "select repair after reload")
	screen._fleet_tab.press()
	_press("Previous page")
	_press("Previous page")
	screen.shelf.cards[0].press()
	_check(screen.plan.ship == saved and screen.paint == 1, "select favourite after reload")
	_check(config.fleet.active == 11, "config remains an independent snapshot")
	_check(screen.fleet.reward(8, 4) == 9 and screen.fleet.ships.size() == 12, "same puzzle does not add duplicates")
	_validate(atlas.paints)
	# A no-save pilot must see accurate status on both the workshop and the win.
	root.remove_child(screen)
	screen.queue_free()
	await process_frame
	screen = Hangar.new()
	screen.configure({"paints": atlas.paints, "can_save": false})
	root.add_child(screen)
	await process_frame
	_check("this visit" in screen._save_note.text, "temporary build message")
	screen._wing_tab.press()
	for index in ANSWERS[0]:
		screen.cells[index].press()
	_check("this visit" in screen._guide.text, "temporary prize message")
	await _capture(13)
	print("Hangar checks • ", rewards, " sparks • ", failures, " failures")
	quit(1 if failures else 0)


func _press(caption: String) -> void:
	for node in screen.shelf.get_children():
		if node is Button and node.accessibility_name == caption and not node.disabled:
			node.press()
			return
	_check(false, "button unavailable " + caption)


func _validate(paints: Array) -> void:
	var model := Blueprint.new({"draft": Blueprint.PLANS[2], "ship": Blueprint.PLANS[4]})
	var legacy := Fleet.new(null, model, 1, paints, 5)
	_check(legacy.ships.size() == 2 and legacy.active == 1, "preserve both legacy builds")
	var damaged := {
		"active": 3.0,
		"classic_paint": true,
		"ships":
		[
			[false],
			{"layout": 1},
			{"layout": "x".repeat(42)},
			{"layout": Blueprint.PLANS[4], "paint": 1.0, "pattern": 4.0},
			{"layout": Blueprint.PLANS[1], "paint": 1.5, "pattern": -0.1},
			{"layout": Blueprint.PLANS[0], "paint": 4, "pattern": "2"},
			{"layout": Blueprint.PLANS[3], "paint": false, "pattern": INF}
		]
	}
	var fleet := Fleet.new(damaged, model, 1, paints, 5)
	_check(fleet.ships.size() == 4 and fleet.active == 0 and fleet.classic_paint == 1, "skip invalid slots and reindex")
	_check(fleet.ships[0].pattern == 4 and fleet.ships[0].paint == 1, "preserve whole numbers")
	for slot in fleet.ships.slice(1):
		_check(slot.paint == 0 and slot.pattern == -1, "reject malformed, fractional and locked values")
	var blank := Blueprint.new({})
	var restored := Fleet.new(fleet.snapshot(), blank, 0, paints, 5)
	_check(restored.active == 0 and blank.draft == Blueprint.PLANS[4], "restore a missing draft")
