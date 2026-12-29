extends Control
## A self-contained, local English adventure. The host owns the save and audio players.

signal back
signal changed(data: Dictionary)
signal reward(amount: int)
signal sound(key: String)
signal speech(cue: int)
signal narrated(key: String)
signal spelling(word: String)

const UI := preload("res://ui/kit.gd")
const Book := preload("res://radio/messages.gd")
const Repair := preload("res://radio/repair.gd")
const Receiver := preload("res://radio/receiver.gd")
const Pulse := preload("res://radio/pulse.gd")
const Tape := preload("res://radio/tape.gd")
const Meter := preload("res://radio/signal_meter.gd")
const SkyShow := preload("res://radio/sky.gd")
const NIGHT := Color("061641")
const WELL := Color("081e52")
const STEEL := Color("274987")
const CYAN := Color("66f5ff")
const LIGHT := Color("c2dfff")
const DARK := Color("0d2359fa")
const MARKS := {",": "comma", "’": "apostrophe", "!": "exclamation", "?": "question", ".": "full stop"}

var game := Repair.new()
var reduced := false
var can_save := true
var can_hear := true
var rack: Array[Button] = []
var sockets: Array[Button] = []
var send_btn: Button
var clue_btn: Button
var undo_btn: Button
var preview: Tape
var advice: Label
var wave: Meter
var tuner: Meter
var sky: SkyShow
var launchers: Array[Button] = []
var ghost: Panel
var drag_label: Label
var _visiting_sky := false
var _source: Button
var _press_at := Vector2.ZERO
var _dragging := false
var _hover_slot := -1
var _part := ""
var _preview_tween: Tween


func configure(config: Dictionary) -> void:
	reduced = config.get("reduced") is bool and config.reduced
	can_save = not (config.get("can_save") is bool) or config.can_save
	can_hear = not (config.get("can_hear") is bool) or config.can_hear
	var saved: Variant = config.get("data", {})
	game.restore(saved if saved is Dictionary else {})
	if anchor_right == 0:
		size = UI.SCREEN.size


func _ready() -> void:
	if game.task.is_empty():
		configure({})
	_screen()


func _screen() -> void:
	if _preview_tween:
		_preview_tween.kill()
		_preview_tween = null
	_source = null
	_dragging = false
	rack.clear()
	sockets.clear()
	launchers.clear()
	UI.clear(self)
	match game.stage:
		"story":
			_intro()
		"edit", "sent":
			_console()
		"sky":
			_finale()


func _save() -> void:
	changed.emit(game.snapshot())


func _advance() -> void:
	speech.emit(0)
	game.advance()
	_save()
	_screen()


func _leave() -> void:
	speech.emit(0)
	back.emit()


func _bg(key: String, dim: float) -> void:
	UI.art(self, UI.SCREEN, key, true)
	UI.panel(self, UI.SCREEN, Color(0.01, 0.045, 0.17, dim), Color.TRANSPARENT, 0, 0)
	if not reduced:
		UI.sparkle(self)


func _visit() -> void:
	speech.emit(0)
	if _visiting_sky:
		_visiting_sky = false
		_screen()
	else:
		_visiting_sky = true
		rack.clear()
		sockets.clear()
		launchers.clear()
		UI.clear(self)
		_finale()


func _heading(channel: int) -> void:
	UI.panel(self, Rect2(24, 14, 1552, 84), DARK, Color("3c69bb"), 30, 2)
	UI.button(self, Rect2(34, 20, 173, 67), "Back", _leave, "ArrowLeft", "blue", 30)
	UI.icon(self, Rect2(230, 29, 49, 49), "Radio", UI.MINT)
	UI.label(
		self, Rect2(292, 16, 265, 76), "Word Works", 44, Color.WHITE, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT
	)
	var channel_text := "Channel %d   ·   %s" % [channel + 1, Book.STATIONS[channel]]
	UI.label(self, Rect2(540, 17, 510, 75), channel_text, 32, UI.GOLD, UI.TITLE)
	if _visiting_sky:
		UI.button(self, Rect2(1096, 21, 440, 66), "Return to radio", _visit, "Radio", "blue", 30)
	elif game.stage in ["edit", "sent"]:
		var step := game.index % Book.PER_CHANNEL + 1
		UI.label(self, Rect2(1053, 21, 182, 63), "Repair %d of 6" % step, 26, UI.PALE, UI.BOLD)
		for i in Book.PER_CHANNEL:
			var done := i < step - 1 or i == step - 1 and game.stage == "sent"
			var glyph := "Check" if done else "Star"
			var colour := UI.MINT if done else UI.GOLD if i == step - 1 else Color("678cca")
			UI.icon(self, Rect2(1240 + i * 42, 37, 32, 32), glyph, colour)
	elif game.stage == "sky":
		UI.button(self, Rect2(1096, 21, 440, 66), "New transmissions", _advance, "Repeat", "blue", 30)
	else:
		UI.label(self, Rect2(1050, 21, 476, 65), "Signal %d of 6" % (channel + 1), 30, UI.PALE, UI.BOLD)
	if game.trip > 0 and not _visiting_sky and game.stage != "sky":
		UI.button(self, Rect2(1497, 23, 67, 60), "", _visit, "Sparkles", "violet", 32, "Launch fireworks")
	if not can_save:
		UI.label(
			self,
			Rect2(759, 862, 803, 34),
			"Saving is unavailable. You can still play this session.",
			21,
			UI.GOLD,
			UI.BOLD,
			HORIZONTAL_ALIGNMENT_RIGHT
		)


func _voice(channel: int, rect: Rect2) -> void:
	if not can_hear:
		return
	var cue: Variant = Book.CUES[channel]
	var replay := speech.emit.bind(cue) if cue is int else narrated.emit.bind(cue)
	UI.button(self, rect, "", replay, "Volume2", "dark", 31, "Listen again")
	replay.call()


func _intro() -> void:
	var ch := game.channel
	_bg("wireless" if ch == 0 else Book.PLACES[ch], 0.15)
	_heading(ch)
	UI.panel(self, Rect2(38, 473, 1524, 381), DARK, Color("6b9bfe"), 36)
	var speaker := "Dock chief" if not ch else "Pip"
	if ch == 0:
		UI.panel(self, Rect2(75, 519, 223, 215), NIGHT, STEEL, 38)
		UI.icon(self, Rect2(106, 533, 163, 163), "Radio", UI.MINT)
		_meter(Rect2(93, 672, 184, 55), false, 0.86)
	else:
		var actor := UI.art(self, Rect2(45, 468, 275, 286), "pip")
		if not reduced:
			UI.float_icon(actor, 7)
	UI.label(self, Rect2(54, 747, 265, 64), speaker, 36, UI.GOLD, UI.TITLE)
	UI.label(
		self, Rect2(328, 494, 1031, 79), Book.HEADLINES[ch], 57, UI.GOLD, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT
	)
	UI.label(
		self,
		Rect2(330, 573, 1165, 108),
		Book.LINES[ch],
		37,
		Color.WHITE,
		UI.BOLD,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	UI.label(
		self, Rect2(330, 684, 886, 137), Book.STORY[ch], 29, LIGHT, UI.BODY, HORIZONTAL_ALIGNMENT_LEFT, true
	)
	_voice(ch, Rect2(1432, 503, 90, 67))
	var start := UI.button(self, Rect2(1236, 711, 279, 93), "Tune in", _advance, "Play", "gold", 39)
	UI.focus(start)


func _meter(rect: Rect2, dial: bool, fill: float) -> Meter:
	var item := Meter.new()
	item.reduced = reduced
	item.fraction = fill
	item.dial = dial
	UI.mount(self, item, rect)
	return item


func _console() -> void:
	_bg(Book.PLACES[game.channel], 0.71)
	_heading(game.channel)
	var sent := game.stage == "sent"
	var task := game.task
	var heading: String = Book.MODELS[game.channel] if not sent else "Message received!"
	if _can_spell():
		heading = "Hear each spelling"
	UI.panel(self, Rect2(33, 121, 411, 733), DARK, Color("5281d5"), 36)
	if sent:
		UI.panel(self, Rect2(50, 139, 377, 222), NIGHT, STEEL, 25)
		var screen := Receiver.new()
		screen.channel = game.channel
		screen.restored = game.index % Book.PER_CHANNEL + 1
		screen.reduced = reduced
		UI.mount(self, screen, Rect2(58, 147, 360, 206))
	else:
		UI.card(self, Rect2(50, 139, 377, 222), Book.PLACES[game.channel], STEEL, 25, 0.16)
	tuner = _meter(Rect2(61, 366, 355, 47), true, 0)
	UI.label(self, Rect2(61, 418, 355, 65), task.title, 40, UI.GOLD, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT)
	UI.label(
		self, Rect2(61, 484, 355, 143), task.goal, 30, Color.WHITE, UI.BOLD, HORIZONTAL_ALIGNMENT_LEFT, true
	)
	UI.panel(self, Rect2(51, 641, 375, 194), NIGHT, STEEL, 23)
	var example: Button
	if can_hear and not sent:
		example = UI.button(
			self, Rect2(61, 647, 60, 53), "", narrated.emit.bind(task.lesson[2]),
			"Volume2", "blue", 29, "Hear another example"
		)
	else:
		UI.icon(self, Rect2(73, 655, 35, 35), "Lightbulb", UI.MINT)
	UI.label(
		self, Rect2(131, 647, 281, 50), "Try this pattern", 28, UI.MINT, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT
	)
	UI.label(self, Rect2(71, 694, 335, 130), task.model, 25, LIGHT, UI.BODY, HORIZONTAL_ALIGNMENT_LEFT, true)

	UI.panel(self, Rect2(464, 121, 1103, 733), DARK, Color("5281d5"), 36)
	if can_hear and not sent:
		UI.button(
			self, Rect2(481, 134, 61, 60), "", narrated.emit.bind(task.lesson[0]),
			"Volume2", "blue", 30, "Hear the task again"
		)
		narrated.emit(task.lesson[0])
	else:
		UI.icon(self, Rect2(495, 144, 43, 43), "AudioLines", UI.MINT)
	UI.label(
		self,
		Rect2(551, 133, 498, 64),
		heading,
		37,
		UI.MINT,
		UI.TITLE,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	wave = _meter(Rect2(1149, 137, 369, 51), false, 0)
	UI.panel(self, Rect2(490, 209, 1050, 123), NIGHT, Color("3d75ba"), 23)
	preview = Tape.new()
	UI.mount(self, preview, Rect2(512, 214, 1006, 108))
	preview.selected.connect(_select_slot)
	_build_row(task.answer.size(), 357, true)
	if sent:
		_received()
	else:
		var instruction := "Tap or drag a piece. Tap a fitted piece to take it out."
		if not task.stem.is_empty():
			instruction = "Start with %s. Pick a spelling tool and an ending." % task.stem
		UI.label(self, Rect2(494, 469, 1040, 56), instruction, 26, LIGHT, UI.BODY)
		_build_row(task.pieces.size(), 537, false)
		if example:
			rack[0].focus_neighbor_left = rack[0].get_path_to(example)
			example.focus_neighbor_right = example.get_path_to(rack[0])
		advice = UI.label(
			self, Rect2(492, 652, 1046, 86), "", 28, UI.GOLD, UI.BOLD, HORIZONTAL_ALIGNMENT_CENTER, true
		)
		undo_btn = UI.button(self, Rect2(497, 754, 232, 78), "Undo", _undo, "RotateCcw", "dark", 31)
		clue_btn = UI.button(self, Rect2(751, 754, 281, 78), "Clue", _assist, "Lightbulb", "violet", 32)
		send_btn = UI.button(self, Rect2(1053, 754, 479, 78), "Send message", _send, "Radio", "gold", 36)
		ghost = UI.panel(self, Rect2(0, 0, 260, 86), UI.GOLD, Color("fff3aa"), 20)
		drag_label = UI.label(ghost, Rect2(12, 4, 236, 78), "", 36, UI.INK, UI.BOLD)
		ghost.hide()
		UI.focus(rack[0])
	_sync()


func _received() -> void:
	UI.panel(self, Rect2(493, 492, 1044, 207), WELL, Color("39dbc9"), 28)
	UI.icon(self, Rect2(522, 516, 90, 90), "CircleCheck", UI.MINT)
	UI.label(
		self,
		Rect2(638, 506, 865, 171),
		game.task.result,
		36,
		Color.WHITE,
		UI.BOLD,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	var last := (game.index + 1) % Book.PER_CHANNEL == 0
	var amount := 3 if last else 1
	UI.art(self, Rect2(522, 604, 62, 62), "spark")
	UI.label(self, Rect2(585, 610, 42, 53), "+%d" % amount, 29, UI.GOLD, UI.TITLE)
	var call := "Light the sky" if game.index == Book.TOTAL - 1 else "Next channel" if last else "Next repair"
	var next := UI.button(self, Rect2(881, 733, 630, 91), call, _advance, "ArrowRight", "gold", 38)
	UI.label(
		self,
		Rect2(497, 731, 360, 93),
		"Picture complete!" if last else "%d of 6 strips received" % (game.index % 6 + 1),
		29,
		UI.MINT,
		UI.TITLE
	)
	UI.focus(next)
	if not reduced:
		UI.sparkle(self, true)


func _can_spell() -> bool:
	return can_hear and game.stage == "sent" and game.task.lesson == Book.SOUND


func _build_row(count: int, y: float, is_slot: bool) -> void:
	var gap := 18.0
	var width := minf(400, (1040 - gap * (count - 1)) / count)
	var left := 1015.0 - (width * count + gap * (count - 1)) / 2
	for i in count:
		var item: Button = UI.Tile.instantiate()
		item.theme = UI.theme()
		UI.mount(self, item, Rect2(left + i * (width + gap), y, width, 99))
		item.mouse_filter = Control.MOUSE_FILTER_STOP
		item.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		item.button_mask = 0
		item.set_meta("slot", is_slot)
		item.set_meta("index", i)
		var label := UI.label(item, Rect2(10, 5, width - 20, 89), "", 39, Color.WHITE, UI.BOLD)
		label.name = "TileText"
		if is_slot:
			sockets.append(item)
		else:
			rack.append(item)
		if _can_spell():
			# Finished tiles become independent replays of the word in
			# context and the names of its letters, without opening edits.
			item.button_mask = MOUSE_BUTTON_MASK_LEFT
			UI.icon(item, Rect2(31, 30, 39, 39), "Volume2", UI.INK)
			item.pressed.connect(spelling.emit.bind(game.task.answer[i].to_lower()))
		elif game.stage == "sent":
			item.focus_mode = Control.FOCUS_NONE
			item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		else:
			item.pressed.connect(_tap.bind(item))
			item.gui_input.connect(_gesture.bind(item))


func _describe(text: String) -> String:
	return "%s   %s" % [text, MARKS[text]] if MARKS.has(text) else text


func _caption(item: Button, text: String, style: String, label: String) -> void:
	item.theme_type_variation = StringName(style.capitalize() + "Deck")
	item.accessibility_name = label
	var child: Label = item.get_node("TileText")
	child.text = text
	child.add_theme_color_override("font_color", Color(UI.SWATCH[style][3]))


func _sync() -> void:
	var sent := game.stage == "sent"
	preview.show_copy(game.task, game.filled, game.focus, sent)
	var amount := float(sockets.size() - game.filled.count("")) / sockets.size()
	for meter: Meter in [tuner, wave]:
		meter.fraction = amount
		meter.sent = sent
		meter.queue_redraw()
	for i in sockets.size():
		var tile: String = game.filled[i]
		var empty := tile == ""
		var title := "Slot %d" % (i + 1)
		if not game.task.stem.is_empty():
			title = "1   Spelling tool" if i == 0 else "2   Ending"
		if not empty:
			title = tile if not MARKS.has(tile) else _describe(tile)
		var style := (
			"mint" if sent else "blue" if empty and i == game.focus else "dark" if empty else "violet"
		)
		_caption(sockets[i], title, style, "Slot %d. %s" % [i + 1, "Empty" if empty else title])
		if _can_spell():
			sockets[i].accessibility_name = "Hear and spell " + tile
		elif not empty and not sent:
			sockets[i].accessibility_name += ". Take out this piece."
	if sent:
		return
	for i in rack.size():
		var part: String = game.task.pieces[i]
		var used := part in game.filled
		var text := _describe(part)
		_caption(rack[i], text, "dim" if used else "mint", ("Take out " if used else "Fit ") + text)
		var tag := UI.GOLD if used else UI.INK
		rack[i].get_node("TileText").add_theme_color_override("font_color", tag)
	var hint_label: Label = clue_btn.get_node("Caption")
	hint_label.position.x = 95
	hint_label.size.x = 152
	hint_label.text = "Fit one" if game.help else "Clue"
	clue_btn.accessibility_name = "Bit fits one piece" if game.help else "Ask Bit for a clue"
	var note := "Put the parts into the numbered slots."
	if game.filled.count("") == 0:
		note = "Read it back. Ready to send?"
	elif not game.task.stem.is_empty():
		note = "First check %s. Then add an ending." % game.task.stem
	elif game.focus >= 0:
		note = "Choose a piece for slot %d." % (game.focus + 1)
	advice.text = game.feedback if game.feedback else note


func _select_slot(index: int) -> void:
	_moved(game.open_slot(index))


func _tap(item: Button) -> void:
	if game.stage != "edit":
		return
	var i: int = item.get_meta("index")
	var effect := game.open_slot(i) if item.get_meta("slot") else game.put(game.task.pieces[i])
	_moved(effect)


func _moved(effect: String) -> void:
	_sync()
	if effect:
		sound.emit(effect)
		_save()
	if effect == "place":
		if not reduced:
			if _preview_tween:
				_preview_tween.kill()
			if game.history:
				var previous: Array = game.history.back()
				for i in game.filled.size():
					if game.filled[i] and game.filled[i] != previous[i]:
						var pulse := Pulse.new()
						pulse.start = sockets[i].position + Vector2(sockets[i].size.x * 0.5, 0)
						pulse.finish = preview.position + preview.marks[i].get_center() + Vector2.DOWN * 27
						add_child(pulse)
			preview.modulate = UI.MINT
			_preview_tween = preview.create_tween()
			_preview_tween.tween_property(preview, "modulate", Color.WHITE, 0.36)
		if not "" in game.filled:
			UI.focus(send_btn)


func _assist() -> void:
	if can_hear and not game.help and game.filled != game.task.answer:
		narrated.emit(game.task.lesson[1])
	_moved(game.assist())


func _undo() -> void:
	_moved(game.undo())


func _send() -> void:
	if game.stage != "edit":
		return
	var amount := game.send()
	_save()
	if amount:
		speech.emit(0)
		reward.emit(amount)
		sound.emit("win")
		_screen()
	else:
		if can_hear:
			narrated.emit(game.task.lesson[1])
		_sync()
		UI.focus(clue_btn if game.help else rack[0])


func _gesture(event: InputEvent, item: Button) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		# The project already sends an emulated mouse gesture for a finger.
		item.accept_event()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var point: Vector2 = event.position + item.position
		if event.pressed:
			_source = item
			_press_at = point
			_dragging = false
			var idx: int = item.get_meta("index")
			_part = game.filled[idx] if item.get_meta("slot") else game.task.pieces[idx]
		elif _source == item:
			if not event.canceled:
				if _dragging:
					_drop(point, item)
				elif item.get_rect().has_point(point):
					_tap(item)
			_dragging = false
			_source = null
			ghost.hide()
			_sync()
	elif event is InputEventMouseMotion and _source == item and _part:
		var point: Vector2 = event.position + item.position
		if not event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_source = null
			_dragging = false
			ghost.hide()
			_sync()
			return
		if not _dragging and _press_at.distance_to(point) > 8:
			_dragging = true
			_hover_slot = -1
			drag_label.text = _describe(_part)
			ghost.show()
		if _dragging:
			ghost.position = point - Vector2(130, 65)
			var i := _target(point)
			if i == _hover_slot:
				return
			_hover_slot = i
			_sync()
			if i >= 0:
				sockets[i].theme_type_variation = &"GoldDeck"
				sockets[i].get_node("TileText").add_theme_color_override("font_color", UI.INK)


func _target(point: Vector2) -> int:
	var hit := preview.target(point - preview.position)
	for i in sockets.size():
		if sockets[i].get_rect().grow(8).has_point(point):
			hit = i
	if hit >= 0 and not game.compatible(_part, hit):
		hit = 1 - hit
	return hit


func _drop(point: Vector2, item: Button) -> void:
	var i := _target(point)
	if i >= 0:
		_moved(game.put(_part, i))
		return
	if item.get_meta("slot") and Rect2(480, 515, 1070, 135).has_point(point):
		_moved(game.open_slot(item.get_meta("index")))


func _finale() -> void:
	_bg("aurora", 0.47)
	_heading(5)
	sky = SkyShow.new()
	sky.reduced = reduced
	UI.mount(self, sky, Rect2(20, 105, 1560, 395))
	sky.mouse_filter = Control.MOUSE_FILTER_STOP
	sky.burst.connect(sound.emit.bind("spark"))
	sky.launch(2, Vector2(299, 175), true)
	sky.launch(1, Vector2(1250, 189), true)
	UI.panel(self, Rect2(562, 121, 476, 54), DARK, STEEL, 19)
	UI.label(self, Rect2(573, 125, 454, 48), "Tap the sky or launch below", 25, LIGHT, UI.BOLD)
	UI.panel(self, Rect2(35, 510, 1530, 343), DARK, Color("658cca"), 35)
	UI.art(self, Rect2(44, 508, 256, 236), "bit")
	UI.label(self, Rect2(1148, 519, 260, 63), "Pip on air", 26, UI.MINT, UI.BOLD)
	UI.label(
		self, Rect2(309, 519, 810, 63), Book.HEADLINES[6], 49, UI.GOLD, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT
	)
	UI.label(
		self,
		Rect2(310, 580, 1128, 83),
		Book.LINES[6],
		33,
		Color.WHITE,
		UI.BOLD,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	UI.label(
		self, Rect2(309, 670, 1186, 68), Book.STORY[6], 28, LIGHT, UI.BODY, HORIZONTAL_ALIGNMENT_LEFT, true
	)
	_voice(6, Rect2(1448, 548, 80, 72))
	var names := ["Stars", "Hearts", "Paws", "Swirls"]
	var icons := ["Star", "Heart", "PawPrint", "Sparkles"]
	for i in 4:
		var launch := UI.button(
			self,
			Rect2(64 + i * 372, 747, 354, 75),
			names[i],
			_launch.bind(i),
			icons[i],
			"violet" if i % 2 else "blue",
			34
		)
		launchers.append(launch)
	UI.focus(launchers[0])


func _launch(kind: int) -> void:
	sky.launch(kind)
	for i in launchers.size():
		launchers[i].theme_type_variation = &"VioletDeck" if i == kind else &"BlueDeck"
