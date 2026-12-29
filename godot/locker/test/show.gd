extends SceneTree
## Only the fixture profile named below ever reaches the save writer.
const Game := preload("res://game/game.tscn")
const Wardrobe := preload("res://locker/wardrobe.gd")
const Locker := preload("res://locker/locker.gd")
const Pilot := preload("res://game/pilot.gd")
var profile := "user://locker-%s.json" % OS.get_process_id()
var failures := 0
var checks := 0
var shots := ""
var game: Node


func _initialize() -> void:
	if OS.get_cmdline_user_args():
		shots = OS.get_cmdline_user_args()[0]
	exercise.call_deferred()


func _test(yes: bool, note: String) -> void:
	checks += 1
	if not yes:
		failures += 1
		printerr("FAIL. " + note)


func _mouse(p: Vector2, kind: int) -> void:
	if kind == 0:
		var m := InputEventMouseMotion.new()
		m.position = p
		m.global_position = p
		m.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(m, true)
	else:
		var e := InputEventMouseButton.new()
		e.pressed = kind > 0
		e.position = p
		e.global_position = p
		e.button_index = MOUSE_BUTTON_LEFT
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if e.pressed else 0
		root.push_input(e, true)


func _snap(name: String) -> void:
	if not shots or DisplayServer.get_name() == "headless":
		return
	await create_timer(.48).timeout
	await RenderingServer.frame_post_draw
	var pic := root.get_texture().get_image()
	_test(pic.save_jpg(shots.path_join("locker-" + name + ".jpg"), .93) == OK, "shot " + name)


func _model() -> void:
	var clean := Wardrobe.new({"hat": 11, "tone": 99, "patterns": [false, "2222", 0]})
	_test(clean.hat == 0 and clean.tone == 0 and clean.cells == "0".repeat(81), "safe defaults")
	for n in Wardrobe.STAMPS.size():
		clean.stamp(n)
		_test(Wardrobe.valid(clean.cells), "valid stamp")
		var snapshot := JSON.parse_string(JSON.stringify(clean.save())) as Dictionary
		_test(Wardrobe.equipped(snapshot) == clean.cells, "worn stamp")
		var copy := Wardrobe.new(snapshot)
		_test(copy.patterns == clean.patterns, "save stamp")
	clean.stamp(-1)
	_test(Wardrobe.equipped(clean.save()).is_empty(), "empty badge reverts to paw")
	clean.paired = true
	for i in 9:
		clean.draw(Vector2i(i, i))
	clean.finish()
	_test(clean.cells.count("6") == 17, "mirror centre counted once")
	clean.history(true)
	_test(clean.cells.count("6") == 0, "one undo")
	clean.history(false)
	_test(clean.cells.count("6") == 17, "one redo")
	clean.page = 1
	clean.stamp(2)
	_test(clean.patterns[0].count("6") == 17, "other drawers preserved")
	for i in Wardrobe.HATS.size():
		var threshold: int = Wardrobe.EARN[i]
		var test := Wardrobe.new({"hat": i}, threshold)
		_test(test.hat == i, "hat is ready at exact threshold")
		if threshold > 0:
			_test(Wardrobe.unlocked(threshold - 1, threshold) == Wardrobe.HATS[i], "earned label")
			_test(Wardrobe.new({"hat": i}, threshold - 1).hat == 0, "preview stays in fitting room")


func _open() -> void:
	game = Game.instantiate()
	game.pilot.path = profile
	root.add_child(game)
	await process_frame


func exercise() -> void:
	_model()
	await _open()
	game._go("locker")
	var room: Locker = game.pages.get_child(0)
	await process_frame
	room.hats[1].pressed.emit()
	room.chips[3].pressed.emit()
	_test(game.pilot.outfit.tone == 3 and game.pilot.outfit.hat == 1, "wear immediately")
	room.hats[-1].pressed.emit()
	_test(game.pilot.outfit.hat == 1 and room.look == 11, "preview only")
	await _snap("preview")
	room.tab_patch.pressed.emit()
	await process_frame
	var pos := room.pad.global_position + Vector2(24, 24)
	room.pair.pressed.emit()
	_mouse(pos, 1)
	_mouse(pos + Vector2(0, 8 * 49), 0)
	_mouse(pos + Vector2(0, 8 * 49), -1)
	_test(room.suit.cells.count("6") == 18, "quick drag paints two columns")
	room.undo.pressed.emit()
	_test(room.suit.cells.count("6") == 0, "one undo per drag")
	room.redo.pressed.emit()
	_test(room.suit.cells.count("6") == 18, "redo drag")
	room.slots[2].pressed.emit()
	room._stamp(1)
	var badge := room.suit.cells
	_test(Wardrobe.equipped(game.pilot.outfit) == badge, "wire badge to pilot")
	await _snap("badge")
	game._escape()
	await process_frame
	game.queue_free()
	await process_frame
	await _open()
	var pilot: Pilot = game.pilot
	_test(pilot.outfit.hat == 1 and pilot.outfit.tone == 3, "clothes across restart")
	_test(Wardrobe.equipped(pilot.outfit) == badge and pilot.outfit.page == 2, "badge across restart")
	pilot.sparks = 315
	game._go("locker")
	room = game.pages.get_child(0)
	for id in Wardrobe.HATS.size():
		room.hats[id].pressed.emit()
		room.chips[id % 8].pressed.emit()
		_test(room.preview.hero.hat.is_inside_tree() and pilot.outfit.hat == id, "display each hat")
		await process_frame
		await _snap("hat-%02d" % id)
	_test(pilot.sparks == 315, "no purchases")
	room.leave()
	await process_frame
	game._go("free", 0)
	await process_frame
	_test(game.world.ship.badge == badge, "ship uses chosen design")
	await _snap("flight")
	game._go("free", 18)
	await process_frame
	_test(game.world.pilot.hat.get_child_count() > 0, "dressed on island")
	await _snap("island")
	game._go("home")
	pilot.options.reduced = true
	game._apply()
	game._go("locker")
	room = game.pages.get_child(0)
	room.tab_patch.pressed.emit()
	await process_frame
	_test(room.preview.resting, "gentle mode")
	game.queue_free()
	await process_frame
	await create_timer(.23).timeout
	for ext: String in ["", ".new", ".bak"]:
		if FileAccess.file_exists(profile + ext):
			DirAccess.remove_absolute(profile + ext)
	print("LOCKER ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)
