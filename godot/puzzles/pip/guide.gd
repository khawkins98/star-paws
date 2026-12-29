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
const MODELS := [
	ReadClock,
	Lights,
	preload("res://puzzles/pip/stock.gd"),
	preload("res://puzzles/pip/journey.gd"),
	preload("res://puzzles/pip/change.gd"),
	preload("res://puzzles/pip/gap.gd"),
	preload("res://puzzles/pip/sets.gd")
]

static var _digits := RegEx.create_from_string("[0-9]+")

var board: Instrument
var close: Button
var listen: Button
var prompt: Label
var ask: Label


# Each supported station is one authored template. Read its quantities directly
# from the displayed prompt. Unknown templates retain the ordinary help path.
static func match_card(card: int, text: String) -> GDScript:
	for model: GDScript in MODELS:
		if model.CARDS.has(card) and model.CARDS[card] == _digits.search_all(text).size():
			return model
	return null


static func build(model: GDScript, card: int, question: Dictionary) -> Instrument:
	var facts: Array[int] = []
	if model == ReadClock:
		facts = [int(question.visual.hour), int(question.visual.minute)]
	elif model == Lights:
		facts = [int(question.visual.total), int(question.visual.lit)]
	else:
		for m in _digits.search_all(question.text):
			facts.append(int(m.get_string()))
	var instrument: Instrument = model.new()
	instrument.prepare(card, facts, question.text)
	return instrument


func setup(model: GDScript, card: int, question: Dictionary) -> void:
	board = build(model, card, question)
	board.sound.connect(_feedback)
	var panel := UI.panel(self, Rect2(48, 37, 1504, 810), Color("0a1c50fc"), Color("82cfef"), 40, 4)
	UI.art(panel, Rect2(15, -12, 144, 144), "support")
	UI.label(panel, Rect2(162, 16, 271, 88), "Try with Pip", 43, UI.MINT, UI.TITLE)
	UI.label(panel, Rect2(440, 16, 596, 88), model.HEADING, 44, Color.WHITE, UI.TITLE)
	listen = UI.button(
		panel, Rect2(1056, 24, 73, 72), "", read_requested.emit, "Volume2", "dark", 35, "Read to me"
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
	board.reduced = UI.reduced
	if board.complete():
		UI.focus(close)
	else:
		board.focus_first()
	UI.arrive(self, 0, 10)


func _feedback(kind: String) -> void:
	sound.emit(kind)
	# After a completed build or an hour jump, the previous action may no
	# longer be useful. Keep the route out of the model clear on a D-pad.
	_focus_after_move.call_deferred()


func _focus_after_move() -> void:
	if not is_visible_in_tree() or close.get_focus_mode_with_override() == FOCUS_NONE:
		return
	if board is ReadClock and board.complete() and UI.pad:
		board.focus_first()
	elif board.complete() and UI.pad:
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
