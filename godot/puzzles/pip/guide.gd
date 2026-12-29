extends Control
## A voluntary worked example. Never owns an answer, a score or a save.
## Keep the instrument alive between visits to the same question.

signal back
signal sound(kind: String)
signal read_requested

const UI := preload("res://ui/kit.gd")
const Instrument := preload("res://workbench/instrument.gd")
const ReadClock := preload("res://puzzles/pip/read_clock.gd")
const Lights := preload("res://puzzles/pip/lights.gd")
const Spelling := preload("res://puzzles/pip/spelling.gd")
const Ordering := preload("res://puzzles/pip/ordering.gd")
const Sets := preload("res://puzzles/pip/sets.gd")
const Stock := preload("res://puzzles/pip/stock.gd")
const MODELS := [
	ReadClock,
	Lights,
	preload("res://puzzles/pip/paths.gd"),
	Stock,
	preload("res://puzzles/pip/journey.gd"),
	preload("res://puzzles/pip/change.gd"),
	preload("res://puzzles/pip/gap.gd"),
	Sets
]

static var _digits := RegEx.create_from_string("[0-9]+")

var board: Instrument
var close: Button
var listen: Button
var prompt: Label
var ask: Label
var question_text := ""
var question_task := ""
var replay_available := false
var narrate: Callable


# Each supported station is one authored template. Read its quantities directly
# from the displayed prompt. Unknown templates retain the ordinary help path.
static func match_card(card: int, text: String) -> GDScript:
	for model: GDScript in MODELS:
		if model.CARDS.has(card) and model.CARDS[card] == _digits.search_all(text).size():
			return model
	return null


static func for_station(card: int, question: Dictionary) -> GDScript:
	if question.get("fraction", {}).has("collectionSize") and card in Sets.SHARE_NAMES:
		return Sets
	if card in Spelling.CARDS:
		return Spelling
	if card in Ordering.CARDS and question.get("order"):
		return Ordering
	return match_card(card, question.text)


static func build(model: GDScript, card: int, question: Dictionary, order: Array[int] = []) -> Instrument:
	var instrument: Instrument = model.new()
	if model == Ordering:
		instrument.prepare_order(card, question, order)
		return instrument
	if model == Spelling:
		instrument.prepare_word(card, question)
		return instrument
	var facts: Array[int] = []
	if model == ReadClock:
		facts = [int(question.visual.hour), int(question.visual.minute)]
	elif model == Lights:
		facts = [int(question.visual.total), int(question.visual.lit)]
	elif question.get("fraction", {}).has("collectionSize"):
		facts = [int(question.fraction.collectionSize), int(question.fraction.total)]
	else:
		for m in _digits.search_all(question.text):
			facts.append(int(m.get_string()))
	instrument.prepare(card, facts, question.text)
	return instrument


func setup(model: GDScript, card: int, question: Dictionary, order: Array[int] = []) -> void:
	question_text = question.text
	question_task = question.ask
	board = build(model, card, question, order)
	board.sound.connect(_feedback)
	var panel := UI.panel(self, Rect2(48, 37, 1504, 810), Color("0a1c50fc"), Color("82cfef"), 40, 4)
	UI.art(panel, Rect2(15, -12, 144, 144), "support")
	UI.label(panel, Rect2(162, 16, 271, 88), "Try with Pip", 43, UI.MINT, UI.TITLE)
	UI.label(panel, Rect2(440, 16, 465, 88), model.HEADING, 44, Color.WHITE, UI.TITLE)
	listen = UI.button(
		panel, Rect2(920, 24, 209, 72), "Listen again", read_requested.emit, "AudioLines", "dark", 25
	)
	listen.hide()
	close = UI.button(panel, Rect2(1152, 24, 317, 72), "Back to puzzle", back.emit, "ArrowLeft", "gold", 32)
	UI.panel(panel, Rect2(56, 121, 1392, 128), Color("06153b"), Color("28478d"), 21, 2)
	prompt = UI.label(
		panel,
		Rect2(77, 125, 1350, 76),
		question.text,
		30,
		Color.WHITE,
		UI.BODY,
		HORIZONTAL_ALIGNMENT_CENTER,
		true
	)
	ask = UI.label(panel, Rect2(77, 201, 1350, 45), question.ask, 32, UI.GOLD, UI.BOLD)
	UI.mount(panel, board, Rect2(52, 261, 1400, 528))


func enter() -> void:
	show()
	_refresh_prompt()
	board.reduced = UI.reduced
	if board.complete() and not board is Ordering and not (board is Lights and board.folding()):
		UI.focus(close)
	else:
		board.focus_first()
	UI.arrive(self, 0, 10)
	_say_step()


func _say_step() -> void:
	if not is_visible_in_tree() or close.get_focus_mode_with_override() == FOCUS_NONE:
		return
	if board is Stock and narrate.is_valid():
		narrate.call(board.step_recording())


func set_exit(caption: String) -> void:
	close.get_node("Caption").text = caption
	close.accessibility_name = caption


func _refresh_prompt() -> void:
	if board is Sets and board.share:
		ask.text = "How many equal groups will you make?" if board.choosing() else question_task
	if board is Spelling:
		if board.writing():
			prompt.text = "A message arrives from the boat. Two words sound the same."
			ask.text = "Which spelling goes in each space?"
		elif board.complete():
			prompt.text = board.message.replace("___", board.answer)
			ask.text = "Read the message aloud. Which part helped you?"
		else:
			prompt.text = question_text
			ask.text = question_task
		listen.visible = replay_available and not board.writing()
	# Save the brightest next action for when there is a model to take back.
	var ready_to_leave: bool = board.complete() and not (board is Lights and board.folding())
	var ink := Color(UI.SWATCH["gold"][3]) if ready_to_leave else Color.WHITE
	close.theme_type_variation = &"GoldDeck" if ready_to_leave else &"BlueDeck"
	close.get_child(0).modulate = ink
	close.get_node("Caption").add_theme_color_override("font_color", ink)


func _feedback(kind: String) -> void:
	sound.emit(kind)
	# first is determined by the new layout, after the move has committed.
	if board is Stock:
		_say_step.call_deferred()
	if board is Lights and board.folding() and narrate.is_valid():
		narrate.call(board.fold_cue(kind))
	_refresh_prompt()
	# After a completed build or an hour jump, the previous action may no
	# longer be useful. Keep the route out of the model clear on a D-pad.
	_focus_after_move.call_deferred()


func _focus_after_move() -> void:
	if not is_visible_in_tree() or close.get_focus_mode_with_override() == FOCUS_NONE:
		return
	if board is Lights and board.folding():
		return
	if (board is ReadClock or board is Ordering) and board.complete() and UI.pad:
		board.focus_first()
	elif board.complete() and (UI.pad or board is Spelling):
		UI.focus(close)
	elif not get_viewport().gui_get_focus_owner():
		board.focus_first()
	elif board is Lights and UI.pad:
		board.advance_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or close.get_focus_mode_with_override() == FOCUS_NONE:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		back.emit()
