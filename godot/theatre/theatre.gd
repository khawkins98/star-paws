extends Control

signal back
signal saved(id: int, data: Dictionary)
signal sound(effect: String)
signal recite(friend_id: int, row: int)
signal hold_voice(paused: bool)

const UI := preload("res://ui/kit.gd")
const Scripts := preload("res://theatre/scripts.gd")
const Reel := preload("res://theatre/reel.gd")
const Blocking := preload("res://theatre/blocking.gd")
const Stage := preload("res://theatre/stage.gd")
const Friend := preload("res://world/companion.gd")

var id := 0
var reel: Reel
var stage: Stage
var book: Array
var buttons: Control
var shelf: Control
var exit: Button
var changing_ending := false
var flag: Label
var heading: Label
var reading: Label
var step := 0
var beat := -1
var timer := -1.
var running := false
var mode := ""
var previous := PackedVector2Array()
var touching := false
var pencil := Vector2(560, 396)
var cursor: Button
var sketched := false
var art: Control
var saved_ok := true
var line_seconds := 0.
var last_line_in := -1.


func setup(index: int, data: Dictionary) -> void:
	id = index
	book = Scripts.PLAYS[index]
	reel = Reel.new(index, data)
	UI.art(self, UI.SCREEN, "playhouse", true)
	stage = Stage.new()
	UI.mount(self, stage, UI.SCREEN)
	stage.prepare(index)
	var top := UI.panel(self, Rect2(38, 28, 586, 76), Color("0a1a48f5"), Color("e9ab53"), 30, 3)
	exit = UI.button(top, Rect2(7, 6, 131, 64), "Back", leave, "ArrowLeft", "dark", 27)
	UI.label(top, Rect2(151, 1, 415, 74), book[0], 36, Color.WHITE, UI.TITLE)
	var tag := UI.panel(self, Rect2(1200, 28, 362, 76), Color("0a1a48f5"), Color("e9ab53"), 30, 3)
	UI.icon(tag, Rect2(24, 16, 44, 44), "BookOpen", UI.GOLD)
	flag = UI.label(tag, Rect2(75, 0, 268, 75), "", 31, Color.WHITE, UI.TITLE)
	art = UI.view(self)
	art.draw.connect(_draw_trail.bind(art))
	stage.path_layer.draw.connect(_draw_trail.bind(stage.path_layer))
	var strip := UI.panel(self, Rect2(64, 618, 1472, 258), Color("081640f9"), Color("ffcc72"), 43, 4)
	heading = UI.label(strip, Rect2(33, 8, 1406, 54), "", 32, UI.PALE, UI.BOLD)
	reading = UI.label(strip, Rect2(33, 62, 1406, 71), "", 46, Color.WHITE, UI.TITLE)
	buttons = UI.view(strip)
	shelf = UI.view(self)
	if reel.picks.size() == 3:
		_finale(false)
	else:
		_choose()
	UI.arrive(strip, 0, 13)


func _reset(screen: String) -> void:
	UI.clear(buttons)
	UI.clear(shelf)
	exit.visible = screen != "shelf"
	stage.process_mode = Node.PROCESS_MODE_INHERIT
	mode = screen
	if not screen in ["movie", "sketch"]:
		stage.release()
	art.queue_redraw()
	stage.path_layer.queue_redraw()
	timer = -1.
	running = false
	touching = false
	cursor = null
	last_line_in = -1.
	recite.emit(id, -1)


func _voice(line: int) -> void:
	line_seconds = 0.
	if line == 5:
		recite.emit(id, -1)
		return
	var row := Scripts.voice_line(line, reel.picks)
	var file := "res://assets/audio/plays/%02d-%d.mp3" % [id, row]
	if ResourceLoader.exists(file):
		var clip := load(file) as AudioStream
		line_seconds = clip.get_length()
	recite.emit(id, row)


func _choose() -> void:
	_reset("lines")
	step = reel.picks.size()
	_voice(step)
	flag.text = "New ending" if changing_ending else "Your choice   %d / 3" % (step + 1)
	heading.text = Scripts.script(id, reel.picks)[-1]
	reading.text = Scripts.line(id, step, -1)
	reading.add_theme_color_override("font_color", Color.WHITE)
	var offered: int = 1 - reel.versions[0].picks[2] if changing_ending else 0
	for i in 2:
		var action := UI.button(
			buttons,
			Rect2(254 + i * 490, 150, 339, 82),
			book[step + 2][1 + i * 2],
			_pick.bind(i),
			"",
			"blue",
			40
		)
		if i == offered:
			UI.focus(action)
		var preview := UI.button(
			buttons, Rect2(603 + i * 490, 153, 119, 76), "Try", _audition.bind(i), "Play", "dark", 27
		)
		preview.accessibility_name = "Try " + book[step + 2][1 + i * 2]
	if step:
		if changing_ending:
			UI.button(buttons, Rect2(38, 155, 190, 72), "Cancel", leave, "X", "dark", 31)
		else:
			UI.button(buttons, Rect2(38, 155, 190, 72), "Undo", _undo, "RotateCcw", "dark", 31)
		UI.button(buttons, Rect2(1238, 155, 196, 72), "Again", _repeat, "Repeat", "dark", 31)
	else:
		UI.label(buttons, Rect2(30, 151, 213, 80), "You direct.", 28, UI.MINT, UI.BOLD)
		UI.label(buttons, Rect2(1236, 151, 217, 80), "Both work!", 28, UI.MINT, UI.BOLD)


func _audition(pick: int) -> void:
	if mode != "lines":
		return
	reading.text = Scripts.line(id, step, pick)
	heading.text = "Just trying! Pick a blue word to use it in your play."
	var verb := Scripts.action(id, step, pick)
	stage.play(verb)
	sound.emit(Blocking.sound(verb))
	recite.emit(id, 1 + step * 2 + pick)


func _act(which: int) -> void:
	var verb := Scripts.action(id, which, reel.picks[which])
	stage.play(verb)
	sound.emit(Blocking.sound(verb))


func _pick(pick: int) -> void:
	if mode != "lines" or reel.picks.size() >= 3:
		return
	reel.picks.append(pick)
	_act(step)
	if reel.picks.size() < 3:
		_choose()
	else:
		saved.emit(id, reel.save_play())
		_finale(true)


func _undo() -> void:
	if not reel.picks.is_empty():
		reel.picks.pop_back()
	stage.play("")
	_choose()


func _repeat() -> void:
	if step > 0:
		_act(step - 1)
		_voice(step)


func _finale(celebrate: bool) -> void:
	changing_ending = false
	_reset("end")
	if celebrate:
		_voice(3)
		last_line_in = line_seconds + .32
	elif stage.cue != "curtain" or stage.ending != reel.picks[2]:
		stage.curtain(reel.picks[2])
	flag.text = "By Captain Lucian"
	heading.text = Scripts.line(id, 2, reel.picks[2])
	reading.text = Scripts.ending(id, reel.picks)
	reading.add_theme_color_override("font_color", UI.GOLD)
	if not saved_ok:
		flag.text = "Couldn’t save"
	elif celebrate:
		flag.text = "Play saved"
	UI.button(buttons, Rect2(31, 150, 265, 82), "Change lines", _rewrite, "Pencil", "blue", 31)
	UI.button(buttons, Rect2(314, 150, 271, 82), "New ending", _change_ending, "Repeat", "blue", 31)
	UI.button(buttons, Rect2(603, 150, 261, 82), "Draw a trick", _sketch, "Sparkles", "mint", 31)
	var watch := UI.button(buttons, Rect2(882, 150, 341, 82), "Watch my play", _watch, "Play", "gold", 35)
	UI.button(buttons, Rect2(1241, 150, 200, 82), "Done", leave, "Check", "blue", 34)
	if not reel.versions.is_empty():
		var library := UI.button(
			buttons,
			Rect2(853, -590, 260, 74),
			"My plays (%d)" % reel.versions.size(),
			_shelf,
			"BookMarked",
			"mint",
			32,
			"My plays"
		)
		library.focus_neighbor_bottom = library.get_path_to(watch)
		watch.focus_neighbor_top = watch.get_path_to(library)
	UI.focus(watch)


func _change_ending() -> void:
	changing_ending = true
	reel.picks.pop_back()
	stage.play("")
	_choose()


func _shelf() -> void:
	_reset("shelf")
	var count := reel.versions.size()
	var height := 152 + ceili(count * .5) * 157
	UI.panel(shelf, UI.SCREEN, Color("040923c8"), Color.TRANSPARENT, 0, 0)
	var panel := UI.panel(shelf, Rect2(74, 450. - height * .5, 1452, height), UI.NAVY, UI.GOLD, 40, 4)
	UI.button(panel, Rect2(25, 34, 204, 76), "Back", leave, "ArrowLeft", "dark", 32)
	UI.label(panel, Rect2(240, 10, 972, 66), "My plays   •   " + book[0], 46, Color.WHITE, UI.TITLE)
	UI.label(
		panel,
		Rect2(240, 80, 972, 44),
		"Choose a play to watch. Each one keeps its own trick.",
		30,
		UI.PALE,
		UI.BOLD
	)
	UI.icon(panel, Rect2(1230, 51, 46, 46), "BookMarked", UI.MINT)
	UI.label(panel, Rect2(1284, 38, 124, 71), "%d saved" % count, 31, UI.MINT, UI.TITLE)
	var posters: Dictionary[int,Texture2D] = {}
	for slot in count:
		var item := reel.versions[slot]
		var ending: int = item.picks[2]
		if not posters.has(ending):
			var booth := Stage.new()
			UI.mount(shelf, booth, Rect2())
			posters[ending] = booth.postcard(id, ending)
		var words := PackedStringArray()
		for i in 3:
			words.append(book[i + 2][1 + 2 * item.picks[i]])
		var caption := "  •  ".join(words)
		var x := 382 if count == 1 else 28 + (slot % 2) * 708
		var y := 144 + floori(slot * .5) * 157
		var card := UI.button(
			panel,
			Rect2(x, y, 688, 136),
			"",
			_open_play.bind(slot),
			"",
			"blue" if slot else "violet",
			32,
			"Watch " + caption
		)
		card.tooltip_text = ""
		UI.panel(card, Rect2(16, 16, 166, 104), Color("0a184a"), Color("799ff1"), 23, 2)
		UI.texture(card, Rect2(16, 6, 166, 104), posters[ending], false)
		UI.icon(card, Rect2(144, 88, 34, 34), "CirclePlay", UI.GOLD)
		UI.label(card, Rect2(199, 9, 468, 50), caption, 32, Color.WHITE, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT)
		UI.label(
			card,
			Rect2(199, 56, 471, 70),
			Scripts.ending(id, item.picks),
			26,
			UI.PALE,
			UI.BODY,
			HORIZONTAL_ALIGNMENT_LEFT,
			true
		)
		if not item.trail.is_empty():
			UI.icon(card, Rect2(21, 90, 28, 28), "Sparkles", UI.MINT)
		if slot == 0:
			UI.focus(card)
	UI.arrive(panel, 0, 14)


func _open_play(slot: int) -> void:
	if slot != 0:
		reel.recall(slot)
		saved.emit(id, reel.save_play())
	_watch()


func _rewrite() -> void:
	reel.picks.clear()
	stage.play("")
	_choose()


func _watch() -> void:
	_reset("movie")
	beat = -1
	running = not UI.reduced
	_next()


func _next() -> void:
	var lines := Scripts.script(id, reel.picks)
	beat += 1
	var extra := 0 if reel.dots.is_empty() else 1
	if beat >= lines.size() + extra:
		_finale(false)
		return
	stage.release()
	stage.process_mode = Node.PROCESS_MODE_INHERIT
	flag.text = "By Captain Lucian"
	heading.text = book[0]
	timer = 0.
	_voice(beat)
	if beat < lines.size():
		reading.text = lines[beat]
		if beat == 0:
			stage.play("step")
		elif beat < 4:
			_act(beat - 1)
		else:
			stage.curtain(reel.picks[2])
			sound.emit("win")
	else:
		reading.text = Friend.IDS[id].capitalize() + " has one more trick!"
		stage.play("trail")
		sound.emit("glide")
	_art_focus()
	_play_controls()


func _play_controls() -> void:
	UI.clear(buttons)
	var hold := UI.button(
		buttons,
		Rect2(474, 150, 311, 82),
		"Pause" if running else "Play",
		_hold,
		"CirclePause" if running else "Play",
		"mint",
		34
	)
	UI.button(buttons, Rect2(154, 154, 290, 75), "Finish", _finale.bind(false), "Check", "dark", 32)
	var next := UI.button(buttons, Rect2(813, 150, 312, 82), "Next", _next, "ChevronRight", "gold", 36)
	var back_button := UI.button(
		buttons, Rect2(1157, 154, 241, 75), "Previous", _previous, "ChevronLeft", "dark", 31
	)
	back_button.visible = beat > 0
	UI.focus(hold if running else next)


func _hold() -> void:
	running = not running
	hold_voice.emit(not running)
	stage.process_mode = Node.PROCESS_MODE_INHERIT if running else Node.PROCESS_MODE_DISABLED
	_play_controls()


func _previous() -> void:
	beat = maxi(-1, beat - 2)
	_next()


func _art_focus() -> void:
	stage.path_layer.queue_redraw()
	if beat == 5:
		stage.move_to(0, reel.dots[0])


func _sketch() -> void:
	_reset("sketch")
	stage.play("")
	previous = reel.dots.duplicate()
	sketched = false
	pencil = Vector2(580, 420) if previous.is_empty() else previous[-1]
	flag.text = "Final trick"
	heading.text = "Draw a path on stage. " + Friend.IDS[id].capitalize() + " will follow it after the show!"
	reading.text = (
		"Draw with the D-pad. Press A to finish."
		if UI.controller
		else "Drag on stage. Or move with arrows and press Enter."
	)
	UI.button(buttons, Rect2(44, 150, 303, 82), "Cancel", _cancel, "X", "dark", 32)
	cursor = UI.button(buttons, Rect2(377, 150, 301, 82), "Move", _done_moving, "Pencil", "mint", 34)
	UI.button(buttons, Rect2(710, 150, 288, 82), "Clear", _wipe, "Eraser", "blue", 34)
	UI.button(buttons, Rect2(1027, 150, 390, 82), "Save & watch", _keep, "Play", "gold", 34)
	UI.focus(cursor)
	art.queue_redraw()


func _draw_trail(layer: Control) -> void:
	if layer == art and mode != "sketch":
		return
	if layer == stage.path_layer and not (mode == "movie" and beat == 5):
		return
	var line := reel.dots
	if line.size() > 1:
		layer.draw_polyline(line, Color("14163985"), 9., true)
		layer.draw_polyline(line, Color("86ffffba"), 4., true)
	for i in line.size():
		if i % 4 == 0 or i == line.size() - 1:
			Stage._star(layer, line[i], 10., UI.GOLD)
	if mode == "sketch":
		art.draw_arc(pencil, 26, 0, TAU, 32, UI.INK, 9., true)
		art.draw_arc(pencil, 26, 0, TAU, 32, UI.MINT, 5., true)


func _done_moving() -> void:
	UI.focus(buttons.get_child(3))


func _pen() -> void:
	if not sketched:
		reel.dots.clear()
		sketched = true
	reel.add_dot(pencil)
	stage.move_to(0, pencil)
	art.queue_redraw()


func _wipe() -> void:
	reel.dots.clear()
	sketched = false
	stage.release()
	art.queue_redraw()
	UI.focus(cursor)


func _keep() -> void:
	saved.emit(id, reel.save_play(true))
	stage.release()
	_watch()


func _cancel() -> void:
	reel.dots = previous
	_finale(false)


func _input(event: InputEvent) -> void:
	if mode != "sketch":
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var point := get_local_mouse_position()
		if event.pressed:
			if not Rect2(183, 125, 1234, 484).has_point(point):
				return
			sketched = false
			touching = true
			pencil = point.clamp(Reel.LOW, Reel.HIGH)
			_pen()
		else:
			if not touching:
				return
			touching = false
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and touching:
		pencil = make_input_local(event).position.clamp(Reel.LOW, Reel.HIGH)
		_pen()
		get_viewport().set_input_as_handled()
	elif cursor and cursor.has_focus() and (event is InputEventKey or event is InputEventJoypadButton):
		for code: String in ["ui_left", "ui_right", "ui_up", "ui_down"]:
			if event.is_action_pressed(code, true):
				var j := ["ui_left", "ui_right", "ui_up", "ui_down"].find(code)
				pencil = (pencil + [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN][j] * 39.).clamp(
					Reel.LOW, Reel.HIGH
				)
				_pen()
				get_viewport().set_input_as_handled()
				return


func _process(dt: float) -> void:
	if mode == "end" and last_line_in > 0:
		last_line_in -= dt
		if last_line_in <= 0:
			stage.curtain(reel.picks[2])
			_voice(4)
	if mode == "movie" and running:
		timer += dt
		if beat == 5 and not UI.reduced:
			stage.move_to(0, reel.position(smoothstep(.15, 3.8, timer)))
		if timer >= maxf(line_seconds + .65, maxf(4.3, 1.4 + reading.text.split(" ").size() * .51)):
			_next()


func leave() -> void:
	if mode == "sketch":
		_cancel()
	elif changing_ending:
		reel.recall(0)
		_finale(false)
	elif mode in ["movie", "shelf"]:
		_finale(false)
	else:
		back.emit()
