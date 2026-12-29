extends RichTextLabel

signal marked

## Marking evidence is optional. Do not grade which words a player notices.
const UI := preload("res://ui/kit.gd")
var words := PackedStringArray()
var inked: Array[int] = []
var cursor := -1
var clues: Array[int] = []
var showing := false


func show_text(value: String, evidence: Array = []) -> void:
	focus_mode = FOCUS_ALL
	accessibility_name = "Tap a clue to mark it. " + value
	words = value.split(" ", false)
	# Evidence comes from the same card as the passage, including punctuation.
	# Mark a separate layer so a hint never erases a reader's own choices.
	for span: String in evidence:
		var offset := value.find(span)
		if offset < 0:
			continue
		var first := value.left(offset).split(" ", false).size()
		for i in span.split(" ", false).size():
			clues.append(first + i)
	resize_font_to_fit = true
	minimum_font_size = 24
	maximum_font_size = 36
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scroll_active = false
	add_theme_font_override("normal_font", UI.BODY)
	add_theme_font_size_override("normal_font_size", 36)
	add_theme_constant_override("text_highlight_h_padding", 1)
	add_theme_constant_override("text_highlight_v_padding", 0)
	add_theme_color_override("default_color", Color.WHITE)
	meta_clicked.connect(_toggle)
	focus_entered.connect(_begin)
	focus_exited.connect(_end)
	_redraw()


func reveal(enabled: bool) -> void:
	showing = enabled
	_redraw()


func fill_word(answer: String) -> void:
	# All spelling gaps hold one word. Keep the child's evidence on screen.
	for i in words.size():
		if "___" in words[i]:
			words[i] = words[i].replace("___", answer)
	accessibility_name = "Tap a clue to mark it. " + " ".join(words)
	_redraw()


func _begin() -> void:
	if UI.pad:
		cursor = 0
		_redraw()


func _end() -> void:
	cursor = -1
	_redraw()


func _gui_input(event: InputEvent) -> void:
	if not has_focus():
		return
	if event.is_action_pressed("ui_accept"):
		_toggle(maxi(0, cursor))
	elif event.is_action_pressed("ui_left") and cursor > 0:
		cursor -= 1
	elif event.is_action_pressed("ui_right") and cursor < words.size() - 1:
		cursor += 1
	else:
		return
	accept_event()
	_redraw()


func _toggle(index: int) -> void:
	if index in inked:
		inked.erase(index)
	else:
		inked.append(index)
	_redraw()
	marked.emit()


func _redraw() -> void:
	clear()
	for i in words.size():
		if i > 0:
			add_text(" ")
		var shared := showing and i in clues and i in inked
		push_meta(i, META_UNDERLINE_ALWAYS if shared else META_UNDERLINE_ON_HOVER)
		var selected := i in inked or i == cursor or (showing and i in clues)
		if selected:
			var ink := UI.GOLD if i in inked else UI.PALE
			push_bgcolor(UI.MINT if i == cursor else ink)
			push_color(UI.INK)
		add_text(words[i])
		if selected:
			pop()
			pop()
		pop()
