extends Control

## An independent, persistent set of route tickets and a train table.
signal changed(data: Dictionary)
signal sound(key: String)
signal speech(cue: int)
signal narrated(key: String)
signal reward(amount: int)
signal back

enum Departure { BUILD, TABLE, TICKETS }

const UI := preload("res://ui/kit.gd")
const Route := preload("res://rail/route.gd")
const Tickets := preload("res://rail/tickets.gd")
const Chart := preload("res://rail/chart.gd")
const Railway := preload("res://rail/railway.gd")
const SKY := Color("78eaff")
const NIGHT := Color("0d1e50f9")
const HONEY := Color("ffce54")
const ACCENTS := [Color("92fec6"), Color("ffbaff"), Color("ffdb67"), Color("82ddff"), Color("86f9de")]
var game := Route.new()
var quiet := false
var can_save := true
var can_hear := true
var place := ""
var overlay: Control
var coach: Button
var hint: Button
var undo: Button
var redo: Button
var roll: Button
var approach: Button
var trip: Button
var reset: Button
var task: Label
var feedback: Label
var metric: Label
var route_info: Label
var chart: Chart
var track: Railway
var close_up := false
var helper := false
var index := 0
var count := 0
var active_step := Route.BAD
var ending := false
var riding: Control
var instruments: Control
var title: Label
var ride_bar: Control
var sound_time := 0
var tap_busy := false


func configure(options: Dictionary) -> void:
	quiet = options.get("reduced", false) == true
	can_save = options.get("can_save", true) == true
	can_hear = options.get("can_hear", true) == true
	var data: Variant = options.get("data", {})
	game.restore(data if data is Dictionary else {})


func _ready() -> void:
	if not game.row:
		configure({})
	_enter()


func _leave() -> void:
	speech.emit(0)
	back.emit()


func _page(value: String) -> void:
	speech.emit(0)
	place = value
	UI.clear(self)
	track = null
	chart = null
	helper = false
	close_up = false


func _store() -> void:
	changed.emit(game.save())


func _select(level: int) -> void:
	game.select(level)
	_store()
	_enter()


func _enter() -> void:
	if game.level == 23 and game.level in game.medals and not game.present:
		_intro(4)
	elif game.topic < 4 and game.topic not in game.visited:
		_intro(game.topic)
	else:
		_play()


func _intro(chapter: int) -> void:
	_page("story")
	var final := chapter == 4
	UI.backdrop(self, "rail", .0)
	UI.button(self, Rect2(35, 32, 175, 72), "Back", _leave, "ArrowLeft", "dark", 32)
	if not final:
		var stub := UI.panel(self, Rect2(908, 32, 652, 72), NIGHT, ACCENTS[chapter], 31)
		UI.label(
			stub,
			Rect2(11, 4, 630, 64),
			"Ticket %d   •   %s" % [game.level + 1, game.row[0]],
			34,
			Color.WHITE,
			UI.TITLE
		)
	var panel := UI.panel(self, Rect2(49, 549, 1502, 312), NIGHT, ACCENTS[chapter], 38)
	var nameplate: String = (
		"Happy birthday, Flick!" if final else "Flick and " + Tickets.MAPS[chapter].to_lower()
	)
	if chapter in [1, 2]:
		nameplate = "Flick at " + Tickets.MAPS[chapter]
	UI.label(panel, Rect2(263, 21, 1106, 64), nameplate, 48, HONEY, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT)
	UI.label(
		panel,
		Rect2(263, 88, 1177, 96),
		Tickets.DIALOGUE[chapter],
		33,
		Color.WHITE,
		UI.BODY,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	UI.float_icon(UI.art(panel, Rect2(20, 23, 227, 234), "cheer" if final else "pip"))
	UI.label(panel, Rect2(31, 242, 202, 50), "Pip", 32, SKY, UI.TITLE)
	if can_hear:
		UI.button(
			panel,
			Rect2(1382, 20, 78, 67),
			"",
			speech.emit.bind(57 + chapter),
			"Volume2",
			"blue",
			37,
			"Listen again"
		)
	UI.button(
		panel,
		Rect2(263, 204, 348, 74),
		"Train table",
		_continue.bind(chapter, Departure.TABLE),
		"ToyBrick",
		"blue",
		32
	)
	UI.button(
		panel,
		Rect2(634, 204, 338, 74),
		"All tickets",
		_continue.bind(chapter, Departure.TICKETS),
		"Ticket",
		"blue",
		32
	)
	UI.focus(
		UI.button(
			panel,
			Rect2(1000, 201, 450, 78),
			"Back to the train" if final else "Let’s build",
			_continue.bind(chapter),
			"Play",
			"gold",
			36
		)
	)
	UI.arrive(panel)
	if final:
		UI.sparkle(self, true)
		sound.emit("win")
	speech.emit(57 + chapter)


func _continue(chapter: int, destination: Departure = Departure.BUILD) -> void:
	if chapter == 4:
		game.present = true
	elif not chapter in game.visited:
		game.visited.append(chapter)
	if destination == Departure.TABLE:
		_select(Tickets.TOY)
		return
	_store()
	if destination == Departure.TICKETS:
		_tickets(mini(3, chapter))
	else:
		_play()


func _tickets(group: int) -> void:
	_page("pick")
	UI.backdrop(self, "rail", .82)
	index = clampi(group, 0, 3)
	UI.button(self, Rect2(36, 33, 212, 69), "Back", _enter, "ArrowLeft", "dark", 32)
	UI.label(self, Rect2(321, 20, 963, 81), "Cloudline Express", 62, Color.WHITE, UI.TITLE)
	UI.label(self, Rect2(1300, 31, 266, 65), "%d of 24 rides" % game.medals.size(), 30, HONEY, UI.BOLD)
	for i in 4:
		UI.button(
			self,
			Rect2(58 + 376 * i, 122, 355, 72),
			Tickets.MAPS[i],
			_tickets.bind(i),
			"",
			"mint" if i == index else "blue",
			31
		)
	var glyphs := ["Flag", "Route", "Ruler"]
	var focus: Button
	for n in 6:
		var id := 6 * index + n
		var row: Array = Tickets.ROWS[id]
		var done := id in game.medals
		var k := UI.button(
			self,
			Rect2(58 + n % 3 * 501, 226 + floori(n / 3.) * 237, 478, 211),
			"",
			_select.bind(id),
			"",
			"dark",
			30,
			row[0]
		)
		k.tooltip_text = ""
		UI.icon(k, Rect2(26, 22, 44, 44), "BadgeCheck" if done else glyphs[row[7]], HONEY if done else SKY)
		UI.label(
			k,
			Rect2(86, 12, 357, 64),
			str(id + 1) + ". " + row[0],
			36,
			Color.WHITE,
			UI.TITLE,
			HORIZONTAL_ALIGNMENT_LEFT
		)
		UI.label(k, Rect2(28, 78, 428, 111), row[1], 27, UI.PALE, UI.BODY, HORIZONTAL_ALIGNMENT_LEFT, true)
		if id == game.level or n == 0:
			focus = k
	UI.focus(focus)
	UI.button(
		self,
		Rect2(161, 732, 372, 89),
		"Hear story" if can_hear else "Read story",
		_story_at.bind(index),
		"BookOpen",
		"violet",
		34
	)
	UI.button(
		self, Rect2(550, 732, 483, 89), "Free train table", _select.bind(Tickets.TOY), "ToyBrick", "gold", 39
	)
	UI.button(self, Rect2(1050, 732, 380, 89), "Clubhouse", _leave, "ArrowLeft", "dark", 33)
	_status()


func _story_at(group: int) -> void:
	if group != game.topic:
		game.select(group * 6)
		_store()
	_intro(group)


func _status() -> void:
	UI.label(
		self,
		Rect2(240, 841, 1120, 47),
		(
			"Each ticket keeps its own track."
			if can_save
			else "Saving is unavailable. You can still build here."
		),
		24,
		UI.PALE
	)


func _play() -> void:
	_page("play")
	track = Railway.new()
	add_child(track)
	track.setup(game, quiet)
	track.arrived.connect(_arrive)
	track.boarding.connect(_board)
	track.sound.connect(sound.emit)
	instruments = UI.view(self)
	chart = Chart.new()
	UI.mount(instruments, chart, Rect2(Chart.TRANSLATE, Vector2(1124, 657)))
	chart.setup(game, quiet)
	chart.edit.connect(_edit)
	_header()
	_side()
	_lower()
	_refresh()
	UI.focus(chart)
	if not can_save:
		feedback.text = "You can build here but this visit won’t save."


func _header() -> void:
	var ribbon := UI.panel(instruments, Rect2(26, 17, 1548, 83), NIGHT, UI.LINE, 28)
	UI.button(ribbon, Rect2(13, 9, 175, 61), "Back", _leave, "ArrowLeft", "blue", 30)
	UI.icon(ribbon, Rect2(231, 18, 47, 47), "Route", HONEY)
	UI.label(
		ribbon,
		Rect2(299, 8, 425, 65),
		"Cloudline Express",
		43,
		Color.WHITE,
		UI.TITLE,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	UI.label(ribbon, Rect2(715, 9, 540, 65), Tickets.MAPS[game.topic], 33, ACCENTS[game.topic], UI.BOLD)
	UI.button(
		ribbon,
		Rect2(1286, 9, 247, 61),
		"All tickets",
		_tickets.bind(mini(game.topic, 3)),
		"Ticket",
		"blue",
		30
	)


func _side() -> void:
	var panel := UI.panel(instruments, Rect2(1142, 121, 431, 637), NIGHT, ACCENTS[game.topic], 32, 4)
	var over := "FREE BUILD" if game.level == Tickets.TOY else "TICKET  %d  /  24" % (game.level + 1)
	if can_hear and game.level != Tickets.TOY:
		UI.label(panel, Rect2(13, 19, 192, 34), over, 25, ACCENTS[game.topic], UI.BOLD)
		var lesson := _lesson()
		if not game.complete():
			narrated.emit(lesson)
		# Keep sample coordinates and distances separate from the live route.
		UI.button(
			panel, Rect2(214, 11, 198, 51), "Example" if lesson != "rail-start" else "Tip",
			_example, "Volume2", "blue", 24
		)
	else:
		UI.label(panel, Rect2(21, 24, 389, 34), over, 25, ACCENTS[game.topic], UI.BOLD)
	UI.label(panel, Rect2(17, 63, 397, 55), game.row[0], 43, Color.WHITE, UI.TITLE)
	task = UI.label(
		panel,
		Rect2(25, 118, 381, 107),
		game.row[1],
		29,
		Color.WHITE,
		UI.BODY,
		HORIZONTAL_ALIGNMENT_CENTER,
		true
	)
	var stage := UI.panel(panel, Rect2(22, 236, 387, 118), Color("09153c"), Color("315a9f"), 18, 2)
	metric = UI.label(stage, Rect2(9, 8, 369, 62), "", 39, HONEY, UI.TITLE)
	route_info = UI.label(stage, Rect2(7, 70, 373, 39), "", 25, SKY, UI.BOLD)
	feedback = UI.label(
		panel, Rect2(22, 365, 387, 152), "", 27, Color.WHITE, UI.BODY, HORIZONTAL_ALIGNMENT_CENTER, true
	)
	hint = UI.button(panel, Rect2(30, 533, 371, 72), "Show me", _help, "Lightbulb", "blue", 32)
	coach = UI.button(panel, Rect2(30, 533, 371, 72), "Add piece", _assist, "WandSparkles", "mint", 32)
	roll = UI.button(panel, Rect2(30, 533, 371, 72), "Roll back", _assist, "RotateCcw", "mint", 32)


func _lesson() -> String:
	if game.mode == Tickets.TURNS:
		return "rail-turn"
	if game.mode == Tickets.SCALE:
		return "rail-length"
	return "rail-start" if game.topic == 0 else "rail-grid"


func _example() -> void:
	narrated.emit(_lesson() + "-help")
	UI.focus(chart)


func _lower() -> void:
	var tray := UI.panel(instruments, Rect2(26, 778, 1547, 103), NIGHT, UI.LINE, 29)
	undo = UI.button(tray, Rect2(19, 13, 181, 71), "Undo", _undo, "RotateCcw", "blue", 31)
	redo = UI.button(tray, Rect2(217, 13, 173, 71), "Redo", _redo, "Repeat", "blue", 31)
	reset = UI.button(
		tray,
		Rect2(407, 13, 225, 71),
		"Lift track",
		_reset,
		"Eraser",
		"blue",
		30,
		"Lift all track. You can undo this."
	)
	approach = UI.button(
		tray, Rect2(653, 13, 350, 71), "Ride up close", _ride.bind(true), "Eye", "violet", 33
	)
	approach.visible = not quiet
	if quiet:
		UI.label(tray, Rect2(663, 17, 330, 68), "Gentle camera", 28, SKY, UI.BODY)
	trip = UI.button(tray, Rect2(1026, 11, 501, 75), "Test ride", _ride.bind(false), "Play", "gold", 42)
	riding = UI.view(self)
	riding.hide()
	var bar := UI.panel(riding, Rect2(37, 39, 1526, 81), NIGHT, Color("65d9ff"), 30)
	UI.button(bar, Rect2(16, 9, 222, 60), "Stop", _stop, "CirclePause", "blue", 30)
	title = UI.label(bar, Rect2(278, 12, 954, 58), "", 36, Color.WHITE, UI.TITLE)
	if not quiet:
		UI.button(bar, Rect2(1241, 9, 266, 60), "Camera", _camera, "Eye", "blue", 30)
	ride_bar = UI.panel(riding, Rect2(63, 845, 1450, 13), UI.GOLD, Color.TRANSPARENT, 6, 0)


func _refresh() -> void:
	var toy := game.level == Tickets.TOY
	var end: Vector2i = game.path.back()
	metric.text = "1 section" if game.path.size() == 2 else "%d sections" % (game.path.size() - 1)
	route_info.text = "End of track   •   " + Route.label(end)
	if game.mode == Tickets.TURNS:
		metric.text = "%d / %d turns" % [game.total, game.limit]
	elif game.mode == Tickets.SCALE:
		metric.text = "%d / %d km" % [game.total, game.limit]
		route_info.text = "Each step adds %d km" % game.unit
	if game.stops.size() > 0 and game.mode != Tickets.SCALE:
		route_info.text = "%d / %d stops" % [game.next, game.stops.size()]
		if game.stops.size() == 1:
			route_info.text = "Star waiting" if game.next else "Find 1 star"
		if game.next < game.stops.size() and game.topic > 0:
			route_info.text += "     •     Next " + Route.label(game.stops[game.next])
	if (game.complete() or game.level == Tickets.TOY) and helper:
		helper = false
	active_step = game.next_move() if helper else Route.BAD
	chart.show_marks = helper
	chart.tip = active_step
	chart.queue_redraw()
	reset.disabled = game.path.size() < 2
	undo.disabled = reset.disabled and game.undo_stack.is_empty()
	redo.disabled = game.redo_stack.is_empty()
	trip.disabled = reset.disabled
	approach.disabled = reset.disabled
	var ready := game.complete()
	hint.visible = not helper and not ready and not toy
	coach.visible = helper and active_step not in game.path
	roll.visible = helper and active_step in game.path
	feedback.text = game.coaching() if helper else game.report()
	task.text = game.row[2] if helper else game.row[1]
	var im := "All aboard!" if ready else "Test ride"
	trip.get_node("Caption").text = im
	if toy:
		hint.visible = true
		hint.get_node("Caption").text = "Tips"
	if ready:
		feedback.add_theme_color_override("font_color", UI.MINT)
	else:
		feedback.add_theme_color_override("font_color", Color.WHITE)


func _process(_delta: float) -> void:
	if place == "play" and track and track.riding:
		ride_bar.size.x = 1450. * track.dist / maxf(.1, track.total)


func _save_track() -> void:
	track.lay()
	_refresh()
	_store()
	if game.complete():
		sound.emit("ready")


func _edit(cell: Vector2i, drag: bool) -> void:
	if track.riding or visible_winner():
		return
	var before := game.path.size()
	var active := game.extend(cell, drag)
	if active:
		helper = helper and (cell == active_step or active_step in game.path)
		_save_track()
		if Time.get_ticks_msec() - sound_time > 72:
			sound_time = Time.get_ticks_msec()
			sound.emit("place" if before < game.path.size() else "undo")
	else:
		_refresh()


func _help() -> void:
	if game.level == Tickets.TOY:
		feedback.text = game.row[2]
		return
	helper = true
	_refresh()
	_focus_help()


func _assist() -> void:
	if active_step != Route.BAD:
		_edit(active_step, false)
		chart.point = game.path.back()
		_focus_help()


func _focus_help() -> void:
	if coach.visible:
		UI.focus(coach)
	elif roll.visible:
		UI.focus(roll)
	elif game.complete():
		UI.focus(trip)
	else:
		UI.focus(chart)


func _edit_done() -> void:
	helper = false
	chart.point = game.path.back()
	_save_track()
	if UI.pad and not is_instance_valid(get_viewport().gui_get_focus_owner()):
		UI.focus(chart)
	sound.emit("undo")


func _undo() -> void:
	if game.undo():
		_edit_done()


func _redo() -> void:
	if game.redo():
		_edit_done()


func _reset() -> void:
	game.clear()
	_edit_done()
	feedback.text = "Lifted the track. Undo brings it back."
	UI.focus(undo)


func _ride(beside: bool) -> void:
	if track.riding or game.path.size() < 2:
		return
	speech.emit(0)
	chart.stop_drag()
	instruments.hide()
	riding.show()
	UI.focus(riding.get_child(0).get_child(0))
	ride_bar.size.x = 1.
	title.text = "Next stop   •   " + game.row[0] if game.complete() else "Test ride   •   " + game.row[0]
	track.drive(beside)


func _board(number: int, station: String) -> void:
	title.text = "Star %d hops aboard at %s!" % [number, station]


func _camera() -> void:
	if track.train_view:
		track.overhead()
	else:
		track.follow()


func _stop() -> void:
	track.reset()
	riding.hide()
	instruments.show()
	_refresh()
	UI.focus(chart)


func _arrive() -> void:
	_stop()
	if not game.complete():
		if game.level == Tickets.TOY:
			sound.emit("spark")
			feedback.text = "All aboard for another trip! Change the route or ride again."
		return
	var payment := game.award()
	_store()
	if payment > 0:
		reward.emit(payment)
	sound.emit("win")
	instruments.hide()
	overlay = UI.view(self)
	UI.panel(overlay, UI.SCREEN, Color("060c36a8"), Color.TRANSPARENT, 0, 0)
	var panel := UI.panel(overlay, Rect2(288, 198, 1024, 504), NIGHT, HONEY, 41, 4)
	UI.float_icon(UI.art(panel, Rect2(423, -118, 181, 181), "railPrize"))
	UI.label(
		panel,
		Rect2(35, 58, 954, 58),
		"Ticket stamped!   +5 sparks" if payment else "Back at the station!",
		40,
		HONEY,
		UI.TITLE
	)
	UI.label(
		panel,
		Rect2(41, 126, 942, 109),
		game.row[3],
		34,
		Color.WHITE,
		UI.BODY,
		HORIZONTAL_ALIGNMENT_CENTER,
		true
	)
	var fact := "%d sections" % (game.path.size() - 1)
	if game.mode == Tickets.TURNS:
		fact += "   •   %d quarter turns" % game.total
	elif game.mode == Tickets.SCALE:
		fact += " × %d km = %d km" % [game.unit, game.total]
	if game.stops.size() > 0:
		fact += "   •   Stops " + Route.encode(game.stops).replace(" ", " → ")
	UI.label(panel, Rect2(28, 253, 968, 68), fact, 31, SKY, UI.BOLD)
	UI.button(panel, Rect2(43, 352, 242, 80), "My track", _again, "Route", "blue", 30)
	UI.button(panel, Rect2(314, 352, 263, 80), "Tickets", _tickets.bind(game.topic), "Ticket", "blue", 30)
	var final := game.level == 23
	UI.focus(
		UI.button(
			panel,
			Rect2(607, 352, 377, 80),
			"Surprise!" if final else "Next ticket",
			_next,
			"ArrowRight",
			"gold",
			36
		)
	)
	UI.label(
		panel,
		Rect2(52, 447, 920, 41),
		"Sparks unlock hats in Pip’s locker.   " + (
			"Saved on this device." if can_save else "Saving is unavailable here."
		),
		24,
		UI.PALE
	)
	UI.arrive(panel)
	UI.sparkle(overlay, true)


func visible_winner() -> bool:
	return is_instance_valid(overlay) and overlay.is_inside_tree()


func _again() -> void:
	remove_child(overlay)
	overlay.queue_free()
	overlay = null
	instruments.show()
	UI.focus(chart)


func _next() -> void:
	if game.level == 23:
		_intro(4)
	else:
		_select(game.level + 1)


func _unhandled_input(event: InputEvent) -> void:
	if place != "play" or visible_winner() or track.riding:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			_ride(false)
		elif event.keycode == KEY_BACKSPACE:
			_undo()
		else:
			return
		get_viewport().set_input_as_handled()
