extends "res://workbench/instrument.gd"
## Optional recall after comparing see and sea. The two stories reverse
## the order of the meanings. A child can always go back to the pictures.

const KEYS := "aeiost"
const CONTEXT := [
	["I can", "a whale in the", ".", "see", "sea"],
	["The", "is blue. Can you", "the boat?", "sea", "see"]
]


func writing() -> bool:
	return state.has("draft")


func written() -> bool:
	return writing() and state.draft.length() == 6


func _unhandled_key_input(event: InputEvent) -> void:
	if not writing() or written() or not is_visible_in_tree() or not event.pressed or event.is_echo():
		return
	if spots.undo.get_focus_mode_with_override() == FOCUS_NONE or event.ctrl_pressed or event.alt_pressed:
		return
	var letter := String.chr(event.keycode).to_lower() if event.keycode < 128 else ""
	if event.keycode == KEY_BACKSPACE and state.draft.length() > 0:
		_activate("undo")
	elif letter and letter in KEYS:
		_activate("add_" + letter)
	else:
		return
	get_viewport().set_input_as_handled()


func paired_layout() -> void:
	var line: Array = CONTEXT[state.story]
	spot("pictures", Rect2(18, 307, 271, 92), "Back to pictures")
	if written():
		first = "pictures"
		help = "Which part of the sentence told you each spelling?"
		spot("switch", Rect2(1060, 307, 320, 92), "Try a new line")
		return
	first = "add_a"
	for i in KEYS.length():
		spot("add_" + KEYS[i], Rect2(320 + i * 120, 302, 106, 105), "Add " + KEYS[i])
	spot("clue", Rect2(1060, 307, 320, 92), "Hide clue" if state.clue else "Show clue")
	var goal: String = line[3 if state.draft.length() < 3 else 4]
	help = "Tap or type each letter. Undo takes a letter back."
	if state.clue:
		help = "Two eyes. Two e’s." if goal == "see" else "Waves in salt water. The word ends in ea."


func paired_press(id: String) -> String:
	if id == "pictures":
		state.erase("draft")
		state.erase("story")
		state.clue = false
		return "click"
	if id == "switch":
		state.draft = ""
		state.story = 1 - state.story
		return "place"
	if id == "clue":
		state.clue = not state.clue
		return "click"
	if not id.begins_with("add_") or written():
		return ""
	var line: Array = CONTEXT[state.story]
	var goal: String = line[3] + line[4]
	var trial: String = state.draft + id[-1]
	if trial.length() % 3 == 0:
		if trial != goal.left(trial.length()):
			# Preserve any correctly written part, including a complete first word.
			var count: int = trial.length() - 3
			while trial[count] == goal[count]:
				count += 1
			state.draft = trial.left(count)
			if count % 3 == 2:
				note = "Try the last letter again. Think about " + ("looking." if goal[count] == "e" else "water.")
			else:
				note = "Both words start with s, then e. Have another go."
			return "click"
		state.clue = false
		note = "First word ready. Now read on." if trial.length() == 3 else ""
	state.draft = trial
	return "trade" if written() else "place"


func paired_paint() -> void:
	var line: Array = CONTEXT[state.story]
	panel(Rect2(7, 5, 1386, 273), WELL, TRIM, 25)
	words("Read it back" if written() else "Write both words", Rect2(31, 13, 1337, 81), 39, MINT)
	var x := 700.0 - 241.0
	for i in 3:
		x -= .5 * BOLD.get_string_size(line[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x
	for i in 3:
		var w := BOLD.get_string_size(line[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x
		words(line[i], Rect2(x, 101, w + 2, 118), 46, WHITE, BOLD)
		x += w + 18
		if i == 2:
			break
		for j in 3:
			var index := 3 * i + j
			var rect := Rect2(x, 117, 62, 90)
			var active: bool = index == state.draft.length()
			var filled: bool = state.draft.length() >= 3 * (i + 1)
			var edge := MINT if filled else GOLD if active else TRIM
			panel(rect, SEA if filled else PURPLE if active else DECK, edge, 14, 4)
			if index < state.draft.length():
				words(state.draft[index], rect, 56, WHITE, BOLD)
			x += 69
		x += 16
	key("pictures", "Pictures", SEA, 30, "ArrowLeft")
	if written():
		key("switch", "Try a new line", BLUE, 30, "RotateCcw")
		words("see  •  look with your eyes        sea  •  salt water", Rect2(301, 307, 742, 92), 31, WHITE, BOLD)
	else:
		key("clue", "Hide clue" if state.clue else "Show clue", SEA, 30, "Eye")
		for c in KEYS:
			key("add_" + c, "", BLUE)
			words(c, area("add_" + c), 55, WHITE, BOLD)
