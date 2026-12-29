extends Control

## Searches station labels only. The query stays in the open journal.
signal chosen(id: int)
signal cancelled

const UI := preload("res://ui/kit.gd")
const LIMIT := 5
const LEFT := HORIZONTAL_ALIGNMENT_LEFT
const SHORTCUTS := ["Forest Radio", "Clocks", "Fractions", "Spelling", "Clues"]
const TAGS := {
	45: "clock hands dial",
	50: "money coins change",
	55: "word meaning",
	61: "broken place name radio map",
	95: "half",
	102: "clock hands dial",
	148: "homophones",
	151: "clock hands dial"
}
var page := 0
var field: LineEdit
var status: Label
var results: Control
var matches: Array[int] = []
var records: Array[Dictionary] = []
var first: Button
var clear: Button


func setup(atlas: Dictionary, query: String, start: int, selected: int) -> void:
	_index(atlas)
	_input_box(query)
	var shortcut: Button
	for n in SHORTCUTS.size():
		var word: String = SHORTCUTS[n]
		var chip := UI.button(
			self, Rect2(216 + n * 263, 243, 243, 63), word, _filter.bind(word), "", "blue", 30
		)
		if n == 0:
			shortcut = chip
	UI.label(self, Rect2(77, 244, 117, 63), "Try", 29, UI.PALE, UI.BOLD)
	results = UI.view(self)
	_search(query, start)
	if selected >= 0:
		UI.focus(results.get_node("Mission%d" % selected))
	elif UI.controller:
		UI.focus(shortcut)
	else:
		_edit()


func _index(atlas: Dictionary) -> void:
	var topics: Dictionary[int, String] = {}
	for topic: Dictionary in atlas.topics:
		for id: int in topic.ids:
			topics[id] = topic.name
	for id in atlas.items.size():
		var item: Dictionary = atlas.items[id]
		var book: Dictionary = atlas.books[item.episode]
		var place: String = book.zones[floori(item.index / 9.)].name
		var subject := "English" if item.reading else "Maths"
		var key := _plain("%s %s %s" % [item.title, item.skill, TAGS.get(id, "")])
		records.append(
			{
				"title": item.title,
				"skill": item.skill,
				"reading": item.reading,
				"place": place,
				"book": book.title,
				"key": key,
				"topic": _plain(topics[id]),
				"details": _plain("%s %s %s" % [place, subject, book.title])
			}
		)


func _input_box(query: String) -> void:
	field = LineEdit.new()
	field.placeholder_text = "Type a title, skill, story or place"
	field.accessibility_name = "Find a mission by title, skill, story or place"
	field.max_length = 72
	field.caret_blink = true
	field.text = query
	field.caret_column = query.length()
	field.virtual_keyboard_show_on_focus = false
	field.add_theme_font_override("font", UI.BOLD)
	field.add_theme_font_size_override("font_size", 32)
	field.add_theme_color_override("font_color", Color.WHITE)
	field.add_theme_color_override("font_placeholder_color", UI.PALE)
	field.add_theme_color_override("caret_color", UI.MINT)
	field.add_theme_color_override("selection_color", Color("3a62b0"))
	var well := UI.shape(Color("06133d"), UI.LINE, 28, 3)
	well.content_margin_left = 88
	well.content_margin_right = 24
	field.add_theme_stylebox_override("normal", well)
	var focus := UI.shape(Color.TRANSPARENT, UI.GOLD, 28, 4)
	focus.draw_center = false
	field.add_theme_stylebox_override("focus", focus)
	UI.mount(self, field, Rect2(76, 144, 968, 77))
	field.mouse_filter = Control.MOUSE_FILTER_STOP
	field.text_changed.connect(_search)
	field.text_submitted.connect(_focus_first)
	UI.icon(self, Rect2(102, 164, 37, 37), "Search", UI.MINT)
	clear = UI.button(self, Rect2(1065, 144, 205, 76), "Clear", _filter.bind(""), "X", "dark", 32)
	status = UI.label(self, Rect2(1280, 145, 246, 74), "", 33, UI.MINT, UI.TITLE)
	status.accessibility_live = AccessibilityServer.LIVE_POLITE


func _edit() -> void:
	field.grab_focus()
	field.edit()


func _filter(word: String) -> void:
	field.text = word
	field.caret_column = word.length()
	_search(word)
	if word.is_empty() and not UI.controller:
		_edit()
	else:
		_focus_first()


func _focus_first(_text: String = "") -> void:
	if first:
		UI.focus(first)
	else:
		UI.focus(clear)


func _input(event: InputEvent) -> void:
	if not field or not field.has_focus():
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		cancelled.emit()
	elif event.is_action_pressed("ui_down"):
		get_viewport().set_input_as_handled()
		_focus_first()


static func _plain(value: String) -> String:
	return value.to_lower().replace("é", "e").replace("’", "").replace("'", "").replace("-", " ").replace(
		",", " "
	)


## Keep story order within each group. A clock question is more relevant
## for "clock" than a question from the adventure Clockwork Sea.
func _lookup(text: String) -> Array[int]:
	var direct: Array[int] = []
	var by_topic: Array[int] = []
	var terms := _plain(text).split(" ", false)
	var broad: Array[int] = []
	for id in records.size():
		var record := records[id]
		var station := false
		var topic := false
		var keep := true
		for term in terms:
			if record.key.contains(term):
				station = true
			elif record.topic.contains(term):
				topic = true
			elif not record.details.contains(term):
				keep = false
				break
		if not keep:
			continue
		if station:
			direct.append(id)
		elif topic:
			by_topic.append(id)
		else:
			broad.append(id)
	direct.append_array(by_topic)
	direct.append_array(broad)
	return direct


func _search(text: String, start := 0) -> void:
	matches = _lookup(text)
	status.text = "1 match" if matches.size() == 1 else "%d matches" % matches.size()
	_show_page(start)


func _flip(next: int) -> void:
	_show_page(next)
	_focus_first()


func _show_page(index: int) -> void:
	UI.clear(results)
	first = null
	if matches.is_empty():
		page = 0
		UI.panel(results, Rect2(245, 383, 1110, 345))
		UI.art(results, Rect2(303, 431, 227, 227), "bit")
		UI.label(results, Rect2(579, 445, 693, 71), "Try a shorter word", 45, Color.WHITE, UI.TITLE, LEFT)
		UI.label(
			results,
			Rect2(579, 524, 642, 113),
			"A few letters are enough. Try “clock” or choose an example above.",
			30,
			UI.PALE,
			UI.BODY,
			LEFT,
			true
		)
		return
	var pages := ceili(float(matches.size()) / LIMIT)
	page = posmod(index, pages)
	for i in LIMIT:
		var offset := page * LIMIT + i
		if offset >= matches.size():
			break
		_row(matches[offset], i)
	UI.label(
		results,
		Rect2(92, 791, 924, 72),
		"Choose a mission to see the answer and try a demo.",
		28,
		UI.PALE,
		UI.BOLD,
		LEFT
	)
	if pages > 1:
		var prev := UI.button(
			results,
			Rect2(1102, 791, 81, 69),
			"",
			_flip.bind(page - 1),
			"ChevronLeft",
			"dark",
			32,
			"Previous page"
		)
		UI.label(results, Rect2(1188, 791, 249, 69), "%d of %d" % [page + 1, pages], 29, UI.PALE, UI.BOLD)
		var next := UI.button(
			results,
			Rect2(1443, 791, 81, 69),
			"",
			_flip.bind(page + 1),
			"ChevronRight",
			"dark",
			32,
			"Next page"
		)
		prev.focus_neighbor_right = prev.get_path_to(next)
		next.focus_neighbor_left = next.get_path_to(prev)


func _row(id: int, index: int) -> void:
	var item := records[id]
	var tint := Color("dfbaff") if item.reading else Color("71e4ff")
	var btn := UI.button(
		results, Rect2(77, 337 + index * 89, 1447, 76), "", chosen.emit.bind(id), "", "dark", 28, item.title
	)
	btn.name = "Mission%d" % id
	btn.tooltip_text = ""
	btn.accessibility_description = "%s. %s. %s." % [item.skill, item.place, item.book]
	UI.icon(btn, Rect2(28, 19, 38, 38), "BookOpen" if item.reading else "Calculator", tint)
	UI.label(btn, Rect2(93, 1, 461, 74), item.title, 31, Color.WHITE, UI.TITLE, LEFT)
	UI.label(btn, Rect2(572, 1, 485, 74), item.skill, 27, UI.PALE, UI.BOLD, LEFT)
	UI.label(btn, Rect2(1087, 3, 284, 36), item.place, 26, tint, UI.BOLD, LEFT)
	UI.label(btn, Rect2(1087, 37, 284, 36), item.book, 24, UI.PALE, UI.BODY, LEFT)
	UI.icon(btn, Rect2(1384, 20, 36, 36), "ChevronRight", UI.PALE)
	if not first:
		first = btn
