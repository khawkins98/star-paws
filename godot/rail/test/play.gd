extends SceneTree

## The fully rendered run is optional. See the same rides at regular game speed
## with -- --realtime --shots=/path/to/an/existing/scratch/directory
const Game := preload("res://game/game.tscn")
const Route := preload("res://rail/route.gd")
const Track := preload("res://rail/railway.gd")
const Cloudline := preload("res://rail/rail.gd")
const Pilot := preload("res://game/pilot.gd")
var host: Node
var screen: Cloudline
var lessons: Array[String] = []
var notes := ""
var realtime := false
var file := "user://rail-%s.json" % OS.get_process_id()
var failures := 0
var checks := 0


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--realtime":
			realtime = true
		if arg.begins_with("--shots="):
			notes = arg.trim_prefix("--shots=")
	main.call_deferred()


func _check(value: bool, rule: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("Rail failed: ", rule)
		if failures >= 4:
			quit(1)


func _press(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	root.push_input(event, true)
	event.pressed = false
	root.push_input(event, true)


func _tap(p: Vector2) -> void:
	var moved := InputEventMouseMotion.new()
	moved.position = p
	moved.global_position = p
	root.push_input(moved, true)
	var touch := InputEventMouseButton.new()
	touch.position = p
	touch.global_position = p
	touch.button_index = MOUSE_BUTTON_LEFT
	touch.pressed = true
	root.push_input(touch, true)
	touch.pressed = false
	root.push_input(touch, true)


func _wait(sec: float) -> void:
	if realtime:
		await create_timer(sec).timeout
	else:
		await process_frame


func _snap(name: String) -> void:
	if notes and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var art := root.get_texture().get_image()
		_check(art.save_jpg(notes.path_join(name + ".jpg"), .90) == OK, "shot " + name)


func _open() -> void:
	host = Game.instantiate()
	host.pilot.path = file
	root.add_child(host)
	host._go("club")
	await _wait(.6)
	# Follow the illustrated train card across changes to the Clubhouse.
	var card: Button
	for option: Button in host.pages.find_children("*", "Button", true, false):
		if option.accessibility_name.begins_with("Cloudline Express."):
			card = option
			break
	if not card:
		printerr("Rail failed: missing Cloudline card")
		quit(1)
		return
	_tap(card.get_global_rect().get_center())
	await _wait(.68)
	screen = host.pages.get_child(0) as Cloudline
	_check(host.screen == "project" and screen != null, "open railway through club")
	if not screen:
		quit(1)
		return
	screen.narrated.connect(func(key: String) -> void: lessons.append(key))


func _restart() -> void:
	_press(KEY_ESCAPE)
	await process_frame
	_check(host.screen == "club", "escape goes to club")
	host.queue_free()
	await process_frame
	await _open()


func _resume() -> Pilot:
	var pilot := Pilot.new()
	pilot.path = file
	pilot.resume()
	return pilot


func _round(index: int) -> void:
	var game := screen.game
	if index % 6 == 0:
		_check(screen.place == "story", "Pip introduces each district")
		await _wait(.75)
		await _snap("intro-%02d" % index)
		await _wait(8.)
		if index == 0:
			_tap(Vector2(801, 790))
			await _wait(.65)
			_check(screen.place == "pick", "All tickets opens the ticket book")
			_tap(Vector2(1284, 301))
			await _wait(.65)
			_check(screen.place == "play" and game.level == 2, "ticket 3 opens without repeating Pip")
			var saved := Route.new()
			saved.restore(_resume().projects.rail)
			_check(0 in saved.visited, "district introduction saved")
			_tap(Vector2(1435, 58))
			await _wait(.65)
			_tap(Vector2(220, 301))
		else:
			_press(KEY_ENTER)
	await _wait(.85)
	_check(game.level == index and screen.place == "play", "board " + str(index))
	var lesson := "rail-start"
	if index >= 18:
		lesson = "rail-turn" if index % 2 == 0 else "rail-length"
	elif index >= 12:
		lesson = "rail-length"
	elif index >= 6:
		lesson = "rail-grid"
	elif index >= 3:
		lesson = "rail-turn"
	_check(lessons.back() == lesson, "spoken ticket " + str(index))
	_tap(Vector2(1455, 157))
	_check(lessons.back() == lesson + "-help", "spoken example " + str(index))
	var voice: AudioStreamPlayer = host.sound.voice
	_check(
		voice.playing and voice.stream.resource_path == "res://assets/audio/lessons/%s-help.mp3" % lesson,
		"ticket example plays for " + str(index)
	)
	_check(game.path.size() == 1 and not screen.helper, "example preserves the route and coach")
	for y in 6:
		for x in 9:
			var cell := Vector2i(x, y)
			_check(Track.grid(Track.screen(cell)) == cell, "coordinate round trip")
	await _snap("board-%02d" % index)
	await _wait(4.)
	if index == 0:
		_press(KEY_RIGHT)
		_press(KEY_ENTER)
		_check(game.path.size() == 2, "keyboard edit")
		_press(KEY_BACKSPACE)
		_check(game.path.size() == 1, "keyboard undo")
		_tap(Track.screen(Route.cell("E3")))
		_check(game.path.size() == 5, "line")
		_tap(screen.trip.get_global_rect().get_center())
		await _wait(.75)
		_check(screen.track.riding, "test flight started")
		_press(KEY_ENTER)
		_check(not screen.track.riding, "stop test")
		await _restart()
		game = screen.game
		_check(game.path.size() == 5, "interrupt retains path")
		screen._undo()
		_check(game.path.size() == 4, "undo last step from restored state")
		screen._redo()
		_check(game.path.size() == 5, "redo step")
		screen._reset()
		_check(game.path.size() == 1, "lift all")
		screen._undo()
		_check(game.path.size() == 5, "restore all")
		screen._reset()
	if index % 3 == 1:
		_tap(Track.screen(game.path[0] + Vector2i.DOWN if game.path[0].y < 5 else game.path[0] + Vector2i.UP))
		await _wait(.82)
		_tap(screen.hint.get_global_rect().get_center())
		await _wait(1.46)
		await _snap("help-%02d" % index)
		for n in game.proof.size() + 2:
			if game.complete():
				break
			_press(KEY_ENTER)
			await _wait(.83)
	else:
		for p in Route.read(game.row[4]).slice(1):
			_tap(Track.screen(p))
			await _wait(1.31)
	_check(game.complete(), "valid route " + str(index))
	await _snap("rails-%02d" % index)
	var before := int(host.pilot.sparks)
	_tap((screen.trip if index % 3 == 2 else screen.approach).get_global_rect().get_center())
	_check(screen.track.riding and screen.track.train_view == (index % 3 != 2), "chosen view")
	var eye := false
	var seen := false
	var frames := 0
	var boarded := 0
	var joining := -1
	_check(screen.track.riders.marks.size() == game.stops.size(), "planned all pickups")
	while screen.track.riding and frames < 5000:
		frames += 1
		var track := screen.track
		var crew := track.riders
		if crew.hop > .52 and joining != crew.seated:
			joining = crew.seated
			_check(track.car.visible and crew.stars[joining].visible, "visible boarding")
			_check(screen.title.text.contains(Route.label(game.stops[joining])), "announce stop")
			await _snap("hop-%02d-%d" % [index, joining])
		if crew.seated > boarded:
			_check(crew.stars[boarded].position.distance_to(track.car.position) < 1.33, "on wagon")
			boarded = crew.seated
			await _snap("seated-%02d-%d" % [index, boarded])
		var p := track.dist / maxf(track.total, .001)
		if p > .36 and not seen:
			seen = true
			await _snap("ride-%02d" % index)
		if p > .65 and index % 5 == 1 and not eye:
			eye = true
			var camera := track.train_view
			_tap(Vector2(1390, 75))
			_check(track.train_view != camera, "switch camera")
		await process_frame
	_check(boarded == game.stops.size(), "no missed passengers")
	await _wait(.81)
	_check(bool(screen.visible_winner()), "arrival")
	_check(_resume().sparks == before + 5, "fresh award")
	await _snap("award-%02d" % index)
	await _wait(3.82)
	_press(KEY_ENTER)
	await _wait(.58)
	print(
		"Ticket ",
		index + 1,
		", ",
		int(Time.get_ticks_msec() / 1000.),
		"s. ",
		checks,
		" checks. ",
		failures,
		" failures."
	)


func main() -> void:
	await _open()
	for k in 24:
		await _round(k)
	_check(screen.place == "story", "birthday reveal")
	await _wait(8.42)
	_press(KEY_ENTER)
	await process_frame
	_check(_resume().projects.rail.present, "birthday saved")
	screen._story_at(0)
	await _wait(.65)
	_check(screen.place == "story", "district story can be replayed")
	_tap(Vector2(433, 790))
	await _wait(.65)
	_check(screen.place == "play" and screen.game.level == 24, "Train table from the story")
	screen._edit(Vector2i(3, 2), false)
	screen._edit(Vector2i(3, 1), false)
	_check(screen.game.path.size() == 5, "free build")
	await _restart()
	_check(screen.game.level == 24 and screen.game.path.size() == 5, "resume free track")
	screen._tickets(0)
	await _wait(.6)
	await _snap("tickets")
	_tap(Vector2(220, 301))
	await _wait(.6)
	_check(screen.game.level == 0 and screen.game.complete(), "earlier track restored")
	screen._ride(true)
	while screen.track.riding:
		await process_frame
	_check(_resume().sparks == 120, "no duplicate rewards")
	screen._again()
	screen.game.select(5)
	screen.quiet = true
	screen._play()
	_check(not screen.approach.visible, "quiet camera")
	host.sound.quiet()
	host.queue_free()
	await process_frame
	# The dummy mixer runs in real time even when the ride is accelerated.
	# Let it release the last ticket recording before closing the tree.
	if not realtime:
		OS.delay_msec(200)
	await create_timer(.2).timeout
	for ext: String in ["", ".new", ".bak"]:
		if FileAccess.file_exists(file + ext):
			DirAccess.remove_absolute(file + ext)
	print("CLOUDLINE TOUR ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)
