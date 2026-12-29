extends Control

## An untimed station. The parent records success before we animate the return.
signal won(helped: bool)
signal assisted(requested: bool)
signal onward
signal command(kind: String)
signal sound(kind: String)
signal speech(cue: int)

const UI := preload("res://ui/kit.gd")
const Diagram := preload("res://puzzles/model.tscn")
const Passage := preload("res://puzzles/passage.gd")
const Receiver := preload("res://puzzles/receiver/receiver.gd")
const PipGuide := preload("res://puzzles/pip/guide.gd")
const SHADE := Color("091741")
const WIDTH := 1428
var id := 0
var item: Dictionary
var q: Dictionary
var reading := false
var order := false
var letter := false
var model: Control
var main: Panel
var footer: Control
var pip_guide: PipGuide
var try_with_pip: Button
var diagram_tap: Button
var review: Button
var reviewed := false
var spell: Callable
var next: Button
var roster: Array[Button] = []
var expected: Array[int] = []
var guessed: Array[int] = []
var repairing := false
var mistakes: Array[int] = []
var assembled: Panel
var tips: Label
var signal_line: Label
var reconsider: Button
var reading_passage: Passage
var receiver: Receiver
var marker_instructions: Label
var current_star: TextureRect
var finish_practice := false
var find_clues: Button
var used_clues := false
var done := false
var helped := false
var hints := 0
var cue := 0
var charge: Button
var level: Label
var status := ""
var again: Button
var read_text: Button
var heading: Label
var auto_speak := false
var numbers: Array[int] = []
var strokes: Array = []
var working: Dictionary = {}


func setup(
	bank: Dictionary,
	index: int,
	variant: int,
	previously_helped: bool,
	voice: bool,
	progress: int,
	total: int = 3,
	practice: bool = false
) -> void:
	id = index
	item = bank.items[index]
	q = item.variants[variant]
	reading = item.reading
	order = q.get("order", false)
	letter = reading and index not in [119, 142]
	helped = previously_helped
	auto_speak = voice
	cue = q.get("cue", 31 if order else 0)
	UI.panel(self, UI.SCREEN, Color("00051cb7"), Color.TRANSPARENT, 0, 0).mouse_filter = (
		Control.MOUSE_FILTER_STOP
	)
	main = UI.panel(self, Rect2(86, 45, WIDTH, 801), Color("0a1c50fc"), Color("83c1ff"), 40, 4)
	UI.button(main, Rect2(32, 23, 73, 67), "", command.emit.bind("pause"), "Pause", "dark", 33, "Pause")
	finish_practice = practice and progress == total - 1
	for i in total:
		var star := UI.icon(
			main, Rect2(136 + i * 41, 38, 33, 33), "Star", UI.GOLD if i < progress else Color("4767a5")
		)
		if i == progress:
			current_star = star
	if total == 1:
		UI.label(main, Rect2(176, 23, 100, 66), "1 of 1", 27, UI.PALE, UI.BOLD)
	heading = UI.label(main, Rect2(280, 8, 830, 94), item.title, 51, Color.WHITE, UI.TITLE)
	set_listening(voice, false)
	UI.button(
		main, Rect2(1225, 22, 73, 66), "", command.emit.bind("draw"), "Pencil", "dark", 35, "Drawing pad"
	)
	if not reading:
		UI.button(
			main, Rect2(1320, 22, 73, 66), "", command.emit.bind("tools"), "Blocks", "dark", 35, "Maths tools"
		)
	else:
		UI.icon(main, Rect2(1328, 33, 52, 48), "BookOpen", UI.MINT)
	var book: Dictionary = bank.books[item.episode]
	var zone: Dictionary = book.zones[floori(item.index / 9.0)]
	var kind: String = q.get("visual", {}).get("kind", "")
	if kind:
		_model(kind, zone)
	else:
		_story_card(zone.art[0], zone.name)
	var text_y := 313 if order else 407
	UI.label(
		main,
		Rect2(46, text_y, 1336, 79 if order else 94),
		q.ask,
		43,
		UI.GOLD,
		UI.BOLD,
		HORIZONTAL_ALIGNMENT_CENTER,
		true
	)
	footer = UI.view(main)
	if model and model.mode in ["build", "pack"]:
		_builder()
	elif model and model.mode == "fix":
		roster.assign(model.controls)
		UI.focus(roster.front())
	else:
		_choices()
	_note("Tap a piece to start." if order else "", false)
	_play()
	UI.arrive(main, 0, 36)


func set_listening(cast: bool, device: bool) -> void:
	auto_speak = cast
	if pip_guide and pip_guide.board is PipGuide.Spelling:
		pip_guide.board.enable_audio(spell, cast)
	if receiver:
		receiver.set_reduced(UI.reduced)
	if done:
		return
	if cast and cue and not again:
		again = UI.button(main, Rect2(1130, 22, 73, 66), "", _play, "Volume2", "dark", 35, "Listen again")
	if again:
		again.visible = cast
	if device and not read_text:
		read_text = UI.button(
			main, Rect2(0, 22, 201, 66), "Read to me", command.emit.bind("reader"), "BookOpenText", "blue", 25
		)
	if read_text:
		read_text.visible = device
		read_text.position.x = 908 if cast and cue else 1003
	if pip_guide:
		pip_guide.reader_available = device
		pip_guide.listen.visible = device
		pip_guide.board.reduced = UI.reduced
		if pip_guide.board is PipGuide.Spelling:
			pip_guide.listen.visible = device and not pip_guide.board.writing()
	heading.size.x = read_text.position.x - 300 if device else 830


func _play() -> void:
	if done:
		return
	if model:
		model.play(cue if auto_speak else 0)
	if cue:
		speech.emit(cue)


func _model(kind: String, zone: Dictionary) -> void:
	var pods := kind == "pods"
	UI.panel(main, Rect2(44, 110, 1340, 283), SHADE, Color("28478d"), 27, 2)
	if pods:
		UI.label(
			main, Rect2(67, 110, 1294, 61), q.text, 32, UI.PALE, UI.BODY, HORIZONTAL_ALIGNMENT_CENTER, true
		)
	elif kind == "fraction":
		UI.label(
			main, Rect2(76, 123, 660, 256), q.text, 36, Color.WHITE, UI.BODY, HORIZONTAL_ALIGNMENT_LEFT, true
		)
	else:
		UI.label(
			main,
			Rect2(76, 123, 674 if kind != "clock" else 860, 256),
			q.text,
			36,
			Color.WHITE,
			UI.BODY,
			HORIZONTAL_ALIGNMENT_LEFT,
			true
		)
	model = Diagram.instantiate()
	main.add_child(model)
	model.size = Vector2(1310, 230)
	model.position = Vector2(59, 160)
	if not pods:
		if kind == "clock":
			model.position = Vector2(923, 137)
			model.size.x = 390
		elif kind == "fraction":
			model.position = Vector2(769, 125)
			model.size = Vector2(591, 252)
		else:
			model.position = Vector2(762, 180)
			model.scale = Vector2(.46, .46)
			if kind == "groups":
				model.position.y += 14
	model.touched.connect(_fix)
	model.counted.connect(_count)
	model.sound.connect(sound.emit)
	model.show_model(q.visual, id, q.text)
	if kind == "fraction":
		var guide := PipGuide.for_station(id, q)
		if guide:
			diagram_tap = UI.button(
				model, Rect2(Vector2.ZERO, model.size), "", _open_guide.bind(guide),
				"", "clear", 30, "Build with Pip"
			)
			# The labelled Try with Pip button is already on the keyboard route.
			diagram_tap.focus_mode = FOCUS_NONE
			diagram_tap.tooltip_text = ""
			UI.icon(diagram_tap, Rect2(9, 4, 39, 39), "Hand", UI.MINT)


func _story_card(scene: String, place: String) -> void:
	var h := 193 if order else 283
	if reading:
		var frame := UI.panel(main, Rect2(44, 110, 316, h), Color("0c3067"), UI.LINE, 28, 2)
		if Receiver.supports(id):
			receiver = Receiver.new()
			UI.mount(frame, receiver, Rect2(6, 5, 304, h - 57))
			receiver.sound.connect(sound.emit)
			receiver.tune(id, q, UI.reduced)
		else:
			var side := 139 if order else 213
			var face := UI.art(frame, Rect2((316 - side) * .5, 10, side, side), "bit")
			UI.float_icon(face, 4.0)
			UI.icon(frame, Rect2(21, 19, 37, 37), "Radio", UI.MINT)
		signal_line = UI.label(frame, Rect2(12, h - 53, 292, 46), place, 26, UI.MINT, UI.BOLD)
	else:
		UI.card(main, Rect2(44, 110, 316, h), scene, UI.LINE, 28, .12)
	var message := UI.panel(main, Rect2(382, 110, 1002, h), SHADE, Color("2d4d93"), 27, 2)
	if reading:
		UI.icon(message, Rect2(33, 14, 28, 28), "Highlighter", UI.MINT)
		marker_instructions = UI.label(
			message,
			Rect2(72, 10, 862, 38),
			"Tap words to mark your clues",
			23,
			UI.MINT,
			UI.BOLD,
			HORIZONTAL_ALIGNMENT_LEFT
		)
		reading_passage = Passage.new()
		message.add_child(reading_passage)
		reading_passage.position = Vector2(33, 46)
		reading_passage.size = Vector2(935, h - 55)
		reading_passage.show_text(q.text, q.get("evidence", []))
		reading_passage.marked.connect(_explain_marks)
	else:
		UI.label(
			message,
			Rect2(37, 13, 925, h - 26),
			q.text,
			37,
			Color.WHITE,
			UI.BODY,
			HORIZONTAL_ALIGNMENT_LEFT,
			true
		)


func _choices() -> void:
	var n: int = q.choices.size()
	expected.assign(range(n))
	numbers.assign(expected)
	numbers.shuffle()
	if order:
		if numbers == expected:
			numbers.push_back(numbers.pop_front())
		assembled = UI.panel(main, Rect2(50, 400, 1178, 85), SHADE, UI.LINE, 24, 2)
		UI.label(assembled, Rect2(21, 3, 1138, 79), "Build here", 35, UI.PALE, UI.BOLD)
		reconsider = UI.button(
			main, Rect2(1247, 401, 128, 78), "", _back, "RotateCcw", "dark", 38, "Undo last piece"
		)
	var gap := 18
	var width := (1326.0 - (n - 1) * gap) / n
	roster.resize(n)
	# All answers use the largest common size so typography gives no clues.
	var shared_px := 39 if order else 47
	for value in q.choices:
		while shared_px > 23:
			var bounds := UI.BOLD.get_multiline_string_size(
				str(value), HORIZONTAL_ALIGNMENT_CENTER, width - 36, shared_px
			)
			if bounds.x <= width - 34 and bounds.y <= 87:
				break
			shared_px -= 1
	for pos in n:
		var i := numbers[pos]
		var y := 520
		var text: String = str(q.choices[i])
		var btn := UI.button(
			main,
			Rect2(51 + pos * (width + gap), y, width, 95),
			"",
			_choose.bind(i),
			"",
			"blue",
			47 if not order else 39,
			text
		)
		var caption := UI.label(
			btn,
			Rect2(17, 4, width - 34, 87),
			text,
			shared_px,
			Color.WHITE,
			UI.BOLD,
			HORIZONTAL_ALIGNMENT_CENTER,
			true
		)
		caption.name = "Caption"
		caption.resize_font_to_fit = false
		if id in PipGuide.Lights.CARDS:
			_fraction_choice(btn, caption, text, width)
		btn.tooltip_text = ""
		btn.set_meta(&"pick", i)
		# The pointer left by Finish or Try another can be right over an
		# answer. Don't suggest that choice when the new card appears.
		btn.set_meta(&"waiting_for_pointer", true)
		_neutral_hover(btn)
		roster[i] = btn
	UI.focus(roster[numbers[0]])


func _fraction_choice(btn: Button, caption: Label, fraction: String, width: float) -> void:
	# Explicit link between written notation and the two counts, on every option.
	var parts := fraction.split("/")
	var phrase := "%s out of %s" % [parts[0], parts[1]]
	btn.accessibility_name = phrase
	caption.text = phrase
	caption.position.x = 128
	caption.size.x = width - 162
	caption.add_theme_font_size_override("font_size", 37)
	for line in 2:
		UI.label(btn, Rect2(37, 2 + line * 47, 86, 43), parts[line], 37, Color.WHITE, UI.BOLD)
	var bar := ColorRect.new()
	UI.mount(btn, bar, Rect2(44, 46, 72, 4))


func _neutral_hover(btn: Button) -> void:
	if btn.has_meta(&"waiting_for_pointer"):
		btn.add_theme_stylebox_override(&"hover", btn.get_theme_stylebox(&"normal"))


func _input(event: InputEvent) -> void:
	var moved: bool = event is InputEventMouseMotion and not event.relative.is_zero_approx()
	var clicked: bool = event is InputEventMouseButton and event.pressed
	if not moved and not clicked:
		return
	for choice: Button in roster:
		if is_instance_valid(choice) and choice.has_meta(&"waiting_for_pointer"):
			choice.remove_meta(&"waiting_for_pointer")
			choice.remove_theme_stylebox_override(&"hover")
	set_process_input(false)


func _builder() -> void:
	UI.button(main, Rect2(172, 522, 114, 89), "", _change.bind(-1), "Minus", "blue", 49, "Remove a pod")
	level = UI.label(main, Rect2(301, 522, 367, 88), "0 cells", 47, UI.MINT, UI.TITLE)
	var plus := UI.button(
		main, Rect2(687, 522, 114, 89), "", _change.bind(1), "Plus", "blue", 49, "Add a pod"
	)
	charge = UI.button(main, Rect2(872, 522, 385, 89), "Charge", _charge, "Zap", "gold", 45)
	UI.focus(plus)


func _change(by: int) -> void:
	if not done:
		model.set_level(model.lit + by)


func _charge() -> void:
	if done:
		return
	if model.lit == model.count:
		_win()
	else:
		var needed := int(model.count) - int(model.lit)
		var words := "Add one pod." if needed > 0 else "Take one pod away."
		if absi(needed) > 1:
			words = "Try adding a pod." if needed > 0 else "Try taking a pod away."
		_support(words + " Each pod changes the total by %d." % model.each)


func _count(value: int) -> void:
	if done:
		return
	if level:
		level.text = "%d cells" % value
		if value == int(model.count) * int(model.each):
			_note("The total matches. Press Charge!", false)
		else:
			_note("Add or remove a pod until the total matches.", false)


func _fix(index: int) -> void:
	if done:
		return
	if index == int(model.fault):
		_win()
	else:
		_support("That pod is full. Look for an empty circle in another one.")
		if hints >= 2:
			model.help = true
			model.queue_redraw()


func _choose(i: int) -> void:
	if repairing and not done:
		_repair(i)
		return
	if done or i in mistakes or i in guessed:
		return
	if order:
		guessed.append(i)
		_update_order()
		if guessed.size() == roster.size():
			_check_order()
		else:
			_focus_remaining()
	elif i == 0:
		_win()
	else:
		mistakes.append(i)
		_disable(roster[i])
		_support(q.hint)
		_focus_remaining()


func _update_order() -> void:
	if receiver:
		receiver.feed(guessed.size())
	var widths := PackedFloat32Array()
	var total := 0.0
	for i in guessed:
		var w := maxf(
			76, UI.BOLD.get_string_size(str(q.choices[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 35).x + 32
		)
		widths.append(w)
		total += w
	var gap := _gap()
	for i in roster.size():
		var placed := i in guessed if not repairing else guessed[i] == i
		roster[i].disabled = placed
		roster[i].focus_mode = FOCUS_NONE if placed else FOCUS_ALL
		roster[i].modulate.a = .45 if placed else 1.0
		roster[i].theme_type_variation = (
			&"VioletDeck" if repairing and hints >= 2 and i == gap else &"BlueDeck"
		)
		_neutral_hover(roster[i])
	reconsider.focus_neighbor_left = NodePath()
	UI.clear(assembled)
	if guessed.is_empty():
		UI.label(assembled, Rect2(21, 3, 1138, 79), "Build here", 35, UI.PALE, UI.BOLD)
		if not hints:
			tips.text = "Tap a piece to start."
		return
	var between := 7 if letter else 47
	var gaps := between * (guessed.size() - 1)
	var factor := minf(1.0, (1140.0 - gaps) / total)
	var at := (1178 - total * factor - gaps) * .5
	for j in guessed.size():
		var w := widths[j] * factor
		var val: String = q.choices[guessed[j]]
		var btn := UI.button(
			assembled, Rect2(at, 10, w, 61), "", _unpick.bind(j), "", "clear", 26, "Take back " + val
		)
		btn.tooltip_text = ""
		var fill := Color("1c427f")
		var ink := Color.WHITE
		if repairing:
			if guessed[j] == j:
				fill = UI.MINT
				ink = UI.INK
				btn.disabled = true
				btn.focus_mode = FOCUS_NONE
			elif j == gap:
				fill = UI.GOLD
				ink = UI.INK
			btn.accessibility_name = "Move " + val + " to the gold space"
		if not btn.disabled:
			reconsider.focus_neighbor_left = reconsider.get_path_to(btn)
		UI.panel(btn, Rect2(0, 0, w, 61), fill, Color("4281c2"), 17, 2)
		UI.label(btn, Rect2(5, 2, w - 10, 57), val, 35, ink, UI.BOLD)
		at += w
		if not letter and j != guessed.size() - 1:
			UI.icon(assembled, Rect2(at + 7, 27, 32, 31), "ArrowRight", UI.MINT)
		at += between
	if not hints:
		tips.text = "Tap a piece in the top row to take it back."


func _unpick(slot: int) -> void:
	if done or slot < 0 or slot >= guessed.size():
		return
	if repairing:
		_repair(guessed[slot])
		return
	var i: int = guessed.pop_at(slot)
	_update_order()
	UI.focus(roster[i])


func _check_order() -> void:
	if guessed == expected:
		_win()
		return
	# Keep the entire attempt in sight. Any correctly positioned pieces stay
	# where they are. Each swap fixes one or two of the remaining pieces.
	repairing = true
	_support(q.hint)
	_update_order()
	_focus_remaining()


func _gap() -> int:
	var i := 0
	while i < guessed.size() and guessed[i] == i:
		i += 1
	return i


func _repair(piece: int) -> void:
	var gap := _gap()
	if piece != gap:
		_support(q.hint)
		_update_order()
		_focus_remaining()
		return
	var origin := guessed.find(piece)
	guessed[origin] = guessed[gap]
	guessed[gap] = piece
	sound.emit("place")
	if guessed == expected:
		_win()
		return
	_update_order()
	_note(_repair_tip(), true)
	_focus_remaining()


func _repair_tip() -> String:
	if hints >= 2:
		return "Tap “%s” for the gold space. Green pieces stay put." % q.choices[_gap()]
	return "Tap the piece that belongs in the gold space. " + str(q.hint)


func _back() -> void:
	if done or guessed.is_empty():
		return
	repairing = false
	_unpick(guessed.size() - 1)
	tips.text = "Tap a piece in the top row to take it back."


func _focus_remaining() -> void:
	for pos in numbers:
		if not roster[pos].disabled:
			UI.focus(roster[pos])
			return


func _disable(btn: Button) -> void:
	btn.disabled = true
	btn.focus_mode = FOCUS_NONE
	btn.modulate.a = .42


func _support(text: String, requested: bool = false) -> void:
	if done:
		return
	hints += 1
	helped = true
	assisted.emit(requested)
	if model and model.amount:
		model.help = true
		model.queue_redraw()
	if model and model.kind == "clock":
		model.help = true
		model.queue_redraw()
		if hints == 1:
			text = preload("res://puzzles/model.gd").first_hint(q)
	if hints == 1:
		speech.emit(13 if model and model.mode in ["count", "model"] else 32)
	if repairing:
		text = _repair_tip()
		if requested:
			_update_order()
	elif hints >= 2:
		if order:
			var first := _gap()
			if first < guessed.size():
				text = (
					"Try “%s” in place %d. Tap “%s” above to take it back."
					% [q.choices[first], first + 1, q.choices[guessed[first]]]
				)
			else:
				text = "Try “%s” %s." % [q.choices[first], "first" if first == 0 else "next"]
		elif model and model.mode in ["build", "pack"]:
			text = (
				"We need %d pods with %d in each. Use + or − to make %d."
				% [model.count, model.each, model.count * model.each]
			)
		elif model and model.mode == "fix":
			model.help = true
			model.queue_redraw()
			text = "The gold edge marks the pod with an empty circle. Tap it to repair it."
		else:
			roster[0].theme_type_variation = &"VioletDeck"
			_neutral_hover(roster[0])
			text = "Look at the purple answer. " + str(q.hint)
	_note(text, true)


func _note(text: String, help: bool) -> void:
	UI.clear(footer)
	var strip := UI.panel(footer, Rect2(40, 649, 1348, 120), Color("102960"), Color("34589c"), 27, 2)
	UI.art(strip, Rect2(-35, -16, 151, 151), "support" if help else "bit")
	if text.is_empty():
		text = "Take your time. You can ask Pip for a clue."
	var guide := PipGuide.for_station(id, q)
	var available := reading_passage != null and not reading_passage.clues.is_empty()
	var both := guide != null and available
	if guide:
		var title := "Try with Pip"
		if guide == PipGuide.Spelling:
			title = "Build word"
		if not help and guide == PipGuide.Spelling:
			text = "Try the word or build it with Pip."
		elif not help and guide == PipGuide.Ordering:
			text = "Tap a piece or compare them with Pip."
		elif not help:
			text = "Try it yourself or build it with Pip."
		try_with_pip = UI.button(
			strip, Rect2(640, 22, 222, 72) if both else Rect2(777, 22, 262, 72),
			title, _open_guide.bind(guide), "Hand", "mint", 29 if both else 31
		)
	if available:
		find_clues = UI.button(
			strip, Rect2(878, 22, 222, 72) if both else Rect2(777, 22, 262, 72),
			"Show clues", _toggle_clues, "Highlighter", "blue", 28 if both else 31
		)
		_clue_caption()
	tips = UI.label(
		strip,
		Rect2(136, 7, 492 if both else 622 if guide or available else 899, 106),
		text,
		28,
		Color.WHITE,
		UI.BODY,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	var tip := UI.button(
		strip,
		Rect2(1116, 22, 209, 72) if both else Rect2(1060, 22, 259, 72),
		"More help" if help else "Hint",
		_support.bind(q.hint, true),
		"Lightbulb",
		"dark",
		28 if both else 33
	)

	if help and not get_viewport().gui_get_focus_owner():
		UI.focus(try_with_pip if guide else (find_clues if available else tip))


func _clue_caption() -> void:
	var title := "Hide clues" if reading_passage.showing else "Show clues"
	find_clues.accessibility_name = title
	find_clues.get_node("Caption").text = title
	_explain_marks()


func _explain_marks() -> void:
	marker_instructions.text = "Tap words to mark your clues"
	if reading_passage.showing:
		marker_instructions.text = "Pip marked clues in blue. Tap to mark yours in gold."
		for i in reading_passage.inked:
			if i in reading_passage.clues:
				marker_instructions.text = "Gold is yours. Blue is Pip’s. You both chose the underlined words!"
				return


func _toggle_clues() -> void:
	if done:
		return
	reading_passage.reveal(not reading_passage.showing)
	_clue_caption()
	if not hints and not order:
		tips.text = (
			"What do the clues tell you?"
			if reading_passage.showing
			else "Take your time. You can ask Pip for a clue."
		)
	if not used_clues:
		used_clues = true
		helped = true
		assisted.emit(true)


func _open_guide(guide: GDScript) -> void:
	if done or not main.visible:
		return
	main.hide()
	if not pip_guide:
		_make_guide(guide)
		pip_guide.reader_available = read_text and read_text.visible
		pip_guide.listen.visible = pip_guide.reader_available
		helped = true
		assisted.emit(true)
	pip_guide.enter()


func _make_guide(guide: GDScript) -> void:
	pip_guide = PipGuide.new()
	UI.mount(self, pip_guide, UI.SCREEN)
	pip_guide.setup(guide, id, q, numbers)
	pip_guide.sound.connect(sound.emit)
	pip_guide.read_requested.connect(command.emit.bind("reader"))
	pip_guide.back.connect(_close_guide)
	if pip_guide.board is PipGuide.Spelling:
		pip_guide.board.enable_audio(spell, auto_speak)


func model_first() -> void:
	var guide := PipGuide.for_station(id, q)
	if guide:
		_open_guide(guide)
		pip_guide.set_exit("Show puzzle")


func _close_guide() -> void:
	if pip_guide.board is PipGuide.Spelling:
		pip_guide.board.stop_word()
	pip_guide.hide()
	main.show()
	if done:
		UI.focus(next)
	else:
		_focus_remaining()


func _review_solution() -> void:
	if not done or not main.visible:
		return
	main.hide()
	if not reviewed:
		reviewed = true
		if not pip_guide:
			_make_guide(PipGuide.for_station(id, q))
		pip_guide.listen.hide()
		pip_guide.board.show_solution()
		if not reading:
			pip_guide.prompt.text = q.why
			pip_guide.ask.text = "Can you find another name for the same amount?"
		pip_guide.set_exit("Back to answer")
	pip_guide.enter()


func _win() -> void:
	if done:
		return
	done = true
	if current_star:
		current_star.modulate = UI.GOLD
	speech.emit(0)
	sound.emit("win")
	won.emit(helped)
	if diagram_tap:
		diagram_tap.hide()
	if model:
		if id == 95:
			# Show the valve after the crew has opened it halfway.
			model.lit = int(model.count) >> 1
		model.finish()
	for i in roster.size():
		if order or i == 0 and roster.size() == 3 and not (model and model.mode == "fix"):
			roster[i].disabled = false
			roster[i].theme_type_variation = &"MintDeck"
			roster[i].modulate = Color.WHITE
			for child in roster[i].get_children():
				if child is Label:
					child.add_theme_color_override("font_color", UI.INK)
				elif child is ColorRect:
					child.color = UI.INK
		elif not model or model.mode != "fix":
			_disable(roster[i])
		roster[i].focus_mode = FOCUS_NONE
		roster[i].mouse_filter = MOUSE_FILTER_IGNORE
	if again:
		again.hide()
	if read_text:
		read_text.hide()
	if charge:
		charge.focus_mode = FOCUS_NONE
	if reconsider:
		reconsider.hide()
		UI.clear(assembled)
		UI.label(
			assembled,
			Rect2(21, 3, 1138, 79),
			(" " if letter else "   →   ").join(q.choices),
			36,
			UI.MINT,
			UI.BOLD
		)
	UI.clear(footer)
	var box := UI.panel(footer, Rect2(40, 644, 1348, 131), Color("104369"), UI.MINT, 28, 3)
	UI.art(box, Rect2(-29, -25, 164, 164), "cheer")
	var can_review := id in PipGuide.Lights.CARDS or id in PipGuide.Spelling.CARDS
	if can_review:
		if reading_passage:
			reading_passage.fill_word(q.choices[0])
		review = UI.button(box, Rect2(770, 24, 274, 78), "See why", _review_solution, "Eye" if reading else "Equal", "blue", 33)
	UI.label(
		box, Rect2(148, 7, 605 if can_review else 814, 116), q.why, 30, Color.WHITE,
		UI.BODY, HORIZONTAL_ALIGNMENT_LEFT, true
	)
	next = UI.button(
		box, Rect2(1065, 24, 254, 78) if can_review else Rect2(993, 24, 324, 78),
		"Finish" if finish_practice else "Next", onward.emit, "ArrowRight", "gold", 39
	)
	UI.focus(next)
	UI.sparkle(self, true)
	UI.arrive(box, 0, 10)
