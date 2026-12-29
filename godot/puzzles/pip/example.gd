extends Control
## A quiet place to revisit the strategy without changing the attempt.
## Every line can also be followed with the crew voices switched off.

signal back
signal requested(role: String)

const UI := preload("res://ui/kit.gd")
const ROLES := ["ask", "help", "example"]
const TITLES := ["Your task", "A clue", "Example"]
const ICONS := ["Puzzle", "Lightbulb", "BookOpenText"]

var close: Button
var buttons: Dictionary[String, Button] = {}
var transcripts: Dictionary[String, Label] = {}
var active := ""
var player: AudioStreamPlayer
var track: AudioStream


func setup(lines: Dictionary) -> void:
	set_process(false)
	var extra := lines.has("transfer")
	var rect := Rect2(161, 33, 1278, 834) if extra else Rect2(161, 85, 1278, 730)
	var panel := UI.panel(self, rect, Color("0a1c50fc"), UI.LINE, 40, 4)
	if extra:
		UI.label(
			panel, Rect2(78, 688, 1122, 112), lines.transfer, 34, UI.MINT,
			UI.BOLD, HORIZONTAL_ALIGNMENT_CENTER, true
		)
	UI.art(panel, Rect2(25, -19, 186, 186), "support")
	UI.label(
		panel, Rect2(228, 22, 615, 101), "Pip’s example", 58, UI.MINT, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT
	)
	close = UI.button(panel, Rect2(900, 31, 333, 78), "Back to puzzle", back.emit, "ArrowLeft", "gold", 34)
	for i in ROLES.size():
		var role: String = ROLES[i]
		var ink := UI.GOLD if role == "example" else UI.MINT
		var row := UI.panel(
			panel, Rect2(45, 154 + i * 178, 1188, 156),
			Color("123369") if role == "example" else Color("06153b"),
			ink if role == "example" else Color("28478d"), 25, 2
		)
		UI.icon(row, Rect2(82, 25, 54, 54), ICONS[i], ink)
		UI.label(row, Rect2(15, 80, 190, 56), TITLES[i], 32, ink, UI.TITLE)
		var line: String = lines.get(role + "_text", "")
		transcripts[role] = UI.label(
			row, Rect2(226, 11, 814, 134), line, 35, Color.WHITE, UI.BODY, HORIZONTAL_ALIGNMENT_LEFT, true
		)
		if lines.get(role):
			buttons[role] = UI.button(
				row, Rect2(1068, 33, 89, 84), "", requested.emit.bind(role),
				"Volume2", "blue", 45, "Listen to " + TITLES[i].to_lower()
			)


func set_listening(cast: bool) -> void:
	if not cast:
		_release()
	for button: Button in buttons.values():
		button.visible = cast


func follow(role: String, speaker: AudioStreamPlayer) -> void:
	_release()
	if not speaker:
		return
	active = role
	player = speaker
	track = speaker.stream
	transcripts[active].add_theme_color_override("font_color", UI.GOLD)
	buttons[active].get_child(0).texture = preload("res://assets/icons/AudioLines.svg")
	set_process(true)


func _release() -> void:
	if active:
		transcripts[active].add_theme_color_override("font_color", Color.WHITE)
		buttons[active].get_child(0).texture = preload("res://assets/icons/Volume2.svg")
		active = ""
		player = null
		track = null
	set_process(false)


func _process(_delta: float) -> void:
	if not is_visible_in_tree() or not is_instance_valid(player) or not player.playing or player.stream != track:
		_release()


func enter() -> void:
	show()
	UI.focus(close)
	UI.arrive(self, 0, 10)
	requested.emit("example")


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or close.get_focus_mode_with_override() == FOCUS_NONE:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		back.emit()
