extends Control

## Both entry points share one index. Keep worked answers behind the grown-up
## entry and leave the adventure bookmark untouched during separate practice.
signal leave(target: String)
signal play(ids: Array[int])
signal replay(cue: int)
signal radio
signal clubhouse(index: int)
const UI := preload("res://ui/kit.gd")
const Finder := preload("res://ui/finder.gd")
const Diagram := preload("res://puzzles/model.tscn")
const Passage := preload("res://puzzles/passage.gd")
const Receiver := preload("res://puzzles/receiver/receiver.gd")
const Pilot := preload("res://game/pilot.gd")
# Keep the curriculum names in the adult guide. A player looking for a
# mission sees a description of the action beside its story title.
const CHILD_TITLES := {
	"Meaning and vocabulary": "What does this word mean?",
	"Evidence and inference": "Work it out from clues",
	"Sequencing": "What happens first?",
	"Combine three durations": "Add three times together",
	"Recognise equivalent halves": "Make two equal shares",
	"Check which hour has passed": "Read the hour hand",
	"Bridge a ten": "Add past the next ten",
	"Compare products": "Which times table answer is bigger?",
	"Compare products with extras": "Multiply and add the extras",
	"Find elapsed minutes": "How many minutes went by?",
	"Add two durations to a time": "Count on in two jumps",
	"Extend an arithmetic pattern": "Find the next number",
	"Choose a multiplication method": "Add or multiply?",
	"Vocabulary in context": "Use the story to understand a word",
	"Evidence for an inference": "Which clue helps most?",
	"Inferring feelings": "How do they feel?",
	"Use a comparison or context": "Find the clue that explains a word",
	"Track a pronoun": "Who does this word mean?",
	"Separate fact from speculation": "Can you tell a fact from a guess?",
	"Infer the meaning of a word": "What does the word mean?",
	"Infer a cause from behaviour": "Why did they do that?",
	"Select evidence for an inference": "Which clue proves your idea?",
	"Resolve conflicting accounts": "Whose story fits?",
	"Infer a character’s motive": "What does Wick want?",
	"Choose a homophone by context": "Which spelling fits the story?",
	"Read a detail and use a synonym": "Which word means the same?",
}
var pilot: Pilot
var adult := false
var subject := 0
var cursor := 0
var group_id := -1
const LEVELS := ["all", "start", "practise", "stretch"]
var level := 0
var content: Control
var section := ""
var return_to := ""
var episode := 0
var scenes: Array[Dictionary] = []
var slot := 0
var activity := preload("res://ui/activity.gd").new()
var finder: Finder
var find_origin := ""
var find_text := ""
var find_page := 0


func open(profile: Pilot, which: String, arg: int) -> void:
	pilot = profile
	adult = which == "adult"
	UI.backdrop(self, "archive" if adult else "canopy", .83)
	content = UI.view(self)
	match which:
		"adult":
			_log(0)
		"topics":
			_shelves(0)
		"memories":
			episode = arg
			_index_beats()
			_beat(scenes.size() - 1)


func _title(where: String, upper: String, heading: String) -> void:
	section = where
	UI.clear(content)
	UI.button(content, Rect2(44, 40, 152, 69), "Back", back, "ArrowLeft", "dark", 29).name = "Back"
	UI.label(content, Rect2(210, 24, 1180, 38), upper.to_upper(), 23, UI.MINT, UI.BOLD)
	UI.label(content, Rect2(204, 58, 1192, 72), heading, 54, Color.WHITE, UI.TITLE)


func back() -> void:
	match section:
		"memories":
			leave.emit("episode")
		"games":
			_log(0)
		"log":
			leave.emit("home")
		"card":
			if return_to == "log":
				_log(cursor)
			elif return_to == "find":
				_find(true)
			else:
				_list(group_id, cursor)
		"find":
			if find_origin == "log":
				_log(cursor)
			else:
				_shelves(subject)
			UI.focus(content.get_node("Search"))
		"list":
			_shelves(subject)
		"shelves":
			if adult:
				_log(0)
			else:
				leave.emit("quick")
		_:
			leave.emit("home")


func _pager(total: int, n: int, change: Callable, x: int = 602, y: int = 777) -> void:
	if total <= n:
		return
	var last := ceili(float(total) / n)
	var previous_page := UI.button(
		content,
		Rect2(x, y, 79, 68),
		"",
		change.bind(posmod(cursor - 1, last)),
		"ChevronLeft",
		"dark",
		34,
		"Previous page"
	)
	UI.label(content, Rect2(x + 83, y, 216, 68), "%d of %d" % [cursor + 1, last], 28, UI.PALE, UI.BOLD)
	var next_page := UI.button(
		content,
		Rect2(x + 301, y, 79, 68),
		"",
		change.bind((cursor + 1) % last),
		"ChevronRight",
		"dark",
		34,
		"Next page"
	)
	previous_page.focus_neighbor_right = previous_page.get_path_to(next_page)
	next_page.focus_neighbor_left = next_page.get_path_to(previous_page)


func _shelves(which: int) -> void:
	subject = which
	_title("shelves", "Grown-ups  •  Answer keys" if adult else "Quick play", "Choose a skill")
	if adult:
		_search_button()
	for i in 2:
		var tab := UI.button(
			content,
			Rect2(443 + i * 369, 155, 345, 74),
			"English" if i else "Maths",
			_shelves.bind(i),
			"BookOpen" if i else "Calculator",
			"mint" if subject == i else "blue",
			34
		)
		if i == subject:
			UI.focus(tab)
	if subject == 0:
		UI.button(
			content,
			Rect2(1199, 155, 321, 74),
			"Mass and scales",
			clubhouse.emit.bind(2),
			"Magnet",
			"gold",
			30
		)
	var pos := 0
	for i in pilot.atlas.topics.size():
		var topic: Dictionary = pilot.atlas.topics[i]
		if topic.reading != bool(subject):
			continue
		var art := Color("71e4ff") if not subject else Color("dfbaff")
		var title: String = topic.name if adult else CHILD_TITLES.get(topic.name, topic.name)
		var btn := UI.button(
			content,
			Rect2(75 + (pos % 3) * 490, 272 + floori(pos / 3.0) * 177, 466, 152),
			"",
			_list.bind(i, 0),
			"",
			"dark",
			30,
			title
		)
		btn.tooltip_text = ""
		UI.icon(btn, Rect2(23, 36, 51, 51), topic.icon, art)
		UI.label(
			btn, Rect2(95, 21, 339, 63), title, 34, Color.WHITE, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT, true
		)
		UI.label(
			btn,
			Rect2(96, 90, 295, 42),
			("%d missions" % topic.ids.size()) + (" • Radio names" if 61 in topic.ids else ""),
			26,
			UI.PALE,
			UI.BODY,
			HORIZONTAL_ALIGNMENT_LEFT
		)
		UI.icon(btn, Rect2(402, 90, 35, 35), "ChevronRight", art)
		if group_id == i:
			UI.focus(btn)
		pos += 1
	if subject == 1:
		var words := UI.button(
			content,
			Rect2(1055, 626, 466, 152),
			"",
			radio.emit,
			"",
			"mint",
			36,
			"Word Works" if adult else "Fix Bit’s radio"
		)
		words.tooltip_text = ""
		words.accessibility_description = "Word Works. Build words to fix Bit’s radio."
		UI.icon(words, Rect2(23, 36, 51, 51), "Radio", UI.INK)
		UI.label(words, Rect2(95, 21, 339, 63), "Word Works", 34, UI.INK, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT)
		UI.label(
			words,
			Rect2(95, 90, 352, 42),
			"Build words to fix Bit’s radio",
			26,
			UI.INK,
			UI.BODY,
			HORIZONTAL_ALIGNMENT_LEFT
		)
	UI.label(
		content,
		Rect2(90, 808, 1420, 63),
		(
			(
				"Choose a skill to see model answers. Word Works is a Clubhouse game and saves as play."
				if subject
				else "Choose a skill to see model answers. Mass and scales opens the Star Freight game."
			)
			if adult
			else "Your place in the story stays safe while you practise."
		),
		26,
		UI.PALE
	)


func _list(which: int, num: int) -> void:
	if which != group_id:
		level = 0
	group_id = which
	cursor = num
	var topic: Dictionary = pilot.atlas.topics[which]
	var ids: Array = topic.ids
	if level:
		ids = ids.filter(func(id: int) -> bool: return pilot.atlas.items[id].level == LEVELS[level])
	var heading: String = topic.name if adult else CHILD_TITLES.get(topic.name, topic.name)
	_title("list", "English" if topic.reading else "Maths", heading)
	var filter_button := UI.button(
		content, Rect2(72, 146, 352, 77), "Level • " + LEVELS[level].capitalize(),
		_change_level, "Repeat", "violet", 32
	)
	filter_button.name = "Level"
	var action_title := "Demo three puzzles" if adult else "Play three in a row"
	if ids.size() < 3:
		action_title = ("Demo " if adult else "Play ") + ("one puzzle" if ids.size() == 1 else "two puzzles")
	var pick := UI.button(
		content,
		Rect2(465, 146, 670, 77),
		action_title,
		_trio.bind(ids),
		"Shuffle",
		"gold",
		35
	)
	UI.focus(pick)
	if topic.name == "Money and measures":
		UI.button(
			content,
			Rect2(1176, 146, 352, 77),
			"Mass and scales",
			clubhouse.emit.bind(2),
			"Magnet",
			"mint",
			31
		)
	for j in 6:
		var i := num * 6 + j
		if i >= ids.size():
			break
		var id := int(ids[i])
		var item: Dictionary = pilot.atlas.items[id]
		var icon := "BookOpen" if adult else "Play"
		var action: String = item.skill if adult else CHILD_TITLES.get(item.skill, item.skill)
		var primary: String = action if adult else item.title
		var secondary: String = item.title if adult else action
		var btn := UI.button(
			content, Rect2(157, 256 + 84 * j, 1286, 69), "", _pick.bind(id), "", "dark", 24, primary
		)
		btn.tooltip_text = ""
		UI.icon(btn, Rect2(29, 18, 33, 33), icon, UI.GOLD)
		UI.label(btn, Rect2(90, 0, 575, 69), primary, 30, Color.WHITE, UI.BOLD, HORIZONTAL_ALIGNMENT_LEFT)
		UI.label(btn, Rect2(681, 0, 523, 69), secondary, 27, UI.PALE, UI.BODY, HORIZONTAL_ALIGNMENT_RIGHT)
		UI.icon(btn, Rect2(1227, 17, 34, 34), "ChevronRight", UI.PALE)
		if id == slot:
			UI.focus(btn)
	_pager(ids.size(), 6, _flip)


func _change_level() -> void:
	level = (level + 1) % LEVELS.size()
	_list(group_id, 0)
	UI.focus(content.get_node("Level"))


func _flip(next: int) -> void:
	_list(group_id, next)


func _play_one(id: int) -> void:
	var result: Array[int] = [id]
	play.emit(result)


func _trio(ids: Array) -> void:
	var choices: Array[int] = []
	for n in ids:
		choices.append(int(n))
	choices.shuffle()
	play.emit(choices.slice(0, 3))


func _pick(id: int) -> void:
	slot = id
	if not adult:
		_play_one(id)
		return
	_card(id, pilot.seed_for(id))


func _games(which: int = 2, chosen: int = -1) -> void:
	_title("games", "Grown-ups  •  Saved on this device", "Clubhouse progress")
	activity.prepare(pilot, which, chosen)
	activity.draw(content, _games, clubhouse.emit, chosen < 0)


func _log(num: int) -> void:
	cursor = num
	_title("log", "Grown-ups  •  Saved on this device", "Lucian’s flight log")
	_search_button()
	var logbook := pilot.logbook
	var summary := UI.panel(content, Rect2(78, 154, 492, 643), UI.NAVY, UI.LINE)
	UI.label(summary, Rect2(29, 17, 434, 69), "Different stations played", 36, Color.WHITE, UI.TITLE)
	var maths := 0
	var english := 0
	for id: String in pilot.counts:
		if pilot.atlas.items[int(id)].reading:
			english += 1
		else:
			maths += 1
	UI.label(
		summary,
		Rect2(33, 98, 426, 108),
		"%d of 96 maths stations\n%d of 66 English stations" % ([maths, english]),
		30,
		UI.MINT,
		UI.BOLD,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	(
		UI
		. label(
			summary,
			Rect2(33, 222, 426, 132),
			"Each station counts once. Repeats appear on the right. Everyone on this device shares one log. Demos stay out.",
			26,
			UI.PALE,
			UI.BODY,
			HORIZONTAL_ALIGNMENT_LEFT,
			true
		)
	)
	var browse := UI.button(
		summary, Rect2(36, 367, 420, 74), "Skills and answers", _shelves.bind(0), "BookOpen", "gold", 32
	)
	UI.button(summary, Rect2(36, 457, 420, 74), "Clubhouse progress", _games, "Gamepad2", "mint", 32)
	UI.focus(browse)
	if logbook.size() > 0:
		UI.button(
			summary,
			Rect2(36, 548, 420, 71),
			"Demo a fresh example",
			_play_one.bind(int(logbook.back().id)),
			"Repeat",
			"blue",
			30
		)
	UI.label(
		content,
		Rect2(611, 151, 904, 68),
		"Recent turns, including repeats",
		38,
		Color.WHITE,
		UI.TITLE,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	if logbook.is_empty():
		UI.panel(content, Rect2(607, 244, 902, 464), UI.NAVY, UI.LINE)
		UI.art(content, Rect2(971, 269, 192, 185), "bit")
		(
			UI
			. label(
				content,
				Rect2(683, 462, 745, 195),
				"After Lucian completes a puzzle, open it here to see his question, the solution and a follow-up you can ask together.",
				30,
				UI.PALE,
				UI.BODY,
				HORIZONTAL_ALIGNMENT_CENTER,
				true
			)
		)
	else:
		for j in 6:
			var number := logbook.size() - 1 - cursor * 6 - j
			if number < 0:
				break
			var entry: Dictionary = logbook[number]
			var item: Dictionary = pilot.atlas.items[entry.id]
			var btn := UI.button(
				content,
				Rect2(603, 235 + j * 83, 915, 68),
				"",
				_card.bind(int(entry.id), int(entry.seed), int(entry.support)),
				"",
				"dark",
				28,
				item.skill
			)
			btn.tooltip_text = ""
			UI.icon(btn, Rect2(21, 17, 34, 34), "BookText" if item.reading else "Calculator", UI.PALE)
			UI.label(
				btn, Rect2(74, 0, 533, 68), item.skill, 27, Color.WHITE, UI.BOLD, HORIZONTAL_ALIGNMENT_LEFT
			)
			UI.label(
				btn,
				Rect2(617, 0, 235, 68),
				Pilot.support_label(entry.support),
				24,
				UI.GOLD if entry.help else UI.MINT
			)
			UI.icon(btn, Rect2(863, 20, 28, 28), "ChevronRight", UI.PALE)
		_pager(logbook.size(), 6, _log, 852, 752)
	(
		UI
		. label(
			content,
			Rect2(70, 829, 1460, 52),
			"Latest 80 completions. A retry clue follows a guess. An opened tool or hint tells us little about independent understanding.",
			23,
			UI.PALE
		)
	)


func _search_button() -> void:
	var search := UI.button(content, Rect2(1199, 40, 321, 69), "Find a mission", _find, "Search", "blue", 30)
	search.name = "Search"
	var up := content.get_node("Back") as Button
	up.focus_neighbor_right = up.get_path_to(search)
	search.focus_neighbor_left = search.get_path_to(up)


func _find(restoring := false) -> void:
	if not adult:
		return
	if not restoring:
		find_origin = section
		find_text = ""
		find_page = 0
	_title("find", "Grown-ups  •  All story missions", "Find a mission")
	finder = Finder.new()
	UI.mount(content, finder, UI.SCREEN)
	finder.chosen.connect(_found)
	finder.cancelled.connect(back)
	finder.setup(pilot.atlas, find_text, find_page, slot if restoring else -1)


func _found(id: int) -> void:
	find_text = finder.field.text
	find_page = finder.page
	_pick(id)


func _card(id: int, seed_index: int, flags: int = 0) -> void:
	return_to = section
	var item: Dictionary = pilot.atlas.items[id]
	var q: Dictionary = item.variants[seed_index]
	var active_topic: Dictionary = {}
	for topic: Dictionary in pilot.atlas.topics:
		if id in topic.ids:
			active_topic = topic
			break
	var where := "Preview" if return_to != "log" else Pilot.support_label(flags)
	if return_to == "log" and where != "Tool opened":
		if flags & Pilot.MATHS_TOOL:
			where += "  •  Maths tools opened"
		if flags & Pilot.DRAWING:
			where += "  •  Pad opened"
	_title("card", where + "  •  " + str(pilot.atlas.books[item.episode].title), item.skill)
	var box := UI.panel(content, Rect2(82, 149, 1436, 526))
	var spec: Dictionary = q.get("visual", {})
	var has_model := not spec.is_empty()
	var w := 860 if has_model else 1000 if id == 61 else 1332
	if id == 61:
		var map := Receiver.new()
		UI.mount(box, map, Rect2(1072, 14, 304, 226))
		map.tune(id, q, true)
		map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if q.has("evidence"):
		var excerpt := Passage.new()
		UI.mount(box, excerpt, Rect2(49, 25, w, 131))
		excerpt.show_text(q.text, q.evidence)
		excerpt.maximum_font_size = 32
		excerpt.focus_mode = Control.FOCUS_NONE
		excerpt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		excerpt.accessibility_name = q.text
		excerpt.reveal(bool(flags & Pilot.CLUES))
		UI.button(
			content,
			Rect2(94, 725, 320, 74),
			"Pip’s clues",
			func() -> void: excerpt.reveal(not excerpt.showing),
			"Highlighter",
			"blue",
			30
		)
	else:
		UI.label(
			box, Rect2(49, 25, w, 131), q.text, 32, Color.WHITE, UI.BODY, HORIZONTAL_ALIGNMENT_LEFT, true
		)
	UI.label(box, Rect2(49, 151, w, 90), q.ask, 30, UI.GOLD, UI.BOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	if has_model:
		var chart := Diagram.instantiate()
		box.add_child(chart)
		chart.position = Vector2(941, 88)
		chart.size = Vector2(1310, 230)
		if spec.kind == "clock":
			chart.size.x = 392
			chart.position.y = 14
		elif spec.kind == "fraction":
			chart.size = Vector2(591, 252)
			chart.scale = Vector2(.76, .76)
			chart.position.y = 32
		else:
			chart.scale = Vector2(.35, .35)
		chart.show_model(q.get("fraction", spec), id, q.text)
		chart.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
		chart.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	var key: String = str(q.choices[0])
	if q.get("order"):
		key = (" " if item.kind == "sentence" else "   →   ").join(q.choices)
	elif spec.get("mode") == "fix":
		key = "Pod " + key
	elif spec.get("mode") in ["pack", "build"]:
		key += " pods"
	var options: bool = (
		not q.get("order") and q.choices.size() == 3 and spec.get("mode") not in ["fix", "build", "pack"]
	)
	UI.label(
		box,
		Rect2(49, 247, 582 if options else 1335, 67),
		"Answer    " + key,
		36,
		UI.MINT,
		UI.BOLD,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	if options:
		UI.label(
			box,
			Rect2(648, 247, 744, 67),
			"Other choices    %s    •    %s" % [q.choices[1], q.choices[2]],
			25,
			UI.PALE,
			UI.BODY,
			HORIZONTAL_ALIGNMENT_RIGHT,
			true
		)
	UI.label(box, Rect2(49, 316, 1335, 86), q.why, 30, Color.WHITE, UI.BODY, HORIZONTAL_ALIGNMENT_LEFT, true)
	UI.label(
		box,
		Rect2(49, 409, 1335, 86),
		"Ask together    " + str(active_topic.prompt),
		27,
		UI.PALE,
		UI.BODY,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	UI.focus(
		UI.button(
			content,
			Rect2(461, 720, 678, 85),
			"Demo a fresh example" if return_to == "log" else "Demo this example",
			_play_one.bind(id),
			"Play",
			"gold",
			37
		)
	)
	var clue := UI.label(
		content,
		Rect2(204, 820, 1192, 64),
		"First hint    " + preload("res://puzzles/model.gd").first_hint(q),
		26,
		UI.GOLD,
		UI.BODY,
		HORIZONTAL_ALIGNMENT_CENTER,
		true
	)
	clue.hide()
	var note := UI.label(
		content,
		Rect2(174, 826, 1252, 49),
		"Demos stay out of Lucian’s log. Afterwards, choose whether to give him a turn.",
		24,
		UI.PALE
	)
	UI.button(
		content,
		Rect2(1186, 725, 320, 74),
		"View first hint",
		func() -> void:
			note.visible = not note.visible
			clue.visible = not note.visible,
		"Lightbulb",
		"dark",
		30
	)


func _index_beats() -> void:
	var book: Dictionary = pilot.atlas.books[episode]
	var mark := pilot.progress[episode]
	for z in 3:
		if mark.at < z * 9 and not pilot.completed(episode):
			break
		var place: Dictionary = book.zones[z]
		for beat in 2:
			if beat == 1 and mark.at < (z + 1) * 9 and not pilot.completed(episode):
				break
			scenes.append(
				{
					"text": place.open if beat == 0 else place.close,
					"image": place.art[beat],
					"cue": place.voices[beat],
					"title": place.name
				}
			)


func _beat(index: int) -> void:
	slot = index
	var scene := scenes[index]
	_title("memories", "Story so far  •  %d / %d" % [slot + 1, scenes.size()], scene.title)
	UI.card(content, Rect2(243, 151, 1114, 456), scene.image, UI.LINE, 28, .04)
	UI.panel(content, Rect2(183, 635, 1234, 195))
	UI.label(
		content,
		Rect2(223, 647, 1154, 168),
		scene.text,
		35,
		Color.WHITE,
		UI.BODY,
		HORIZONTAL_ALIGNMENT_CENTER,
		true
	)
	var first: Button
	if index > 0:
		first = UI.button(
			content, Rect2(87, 348, 106, 84), "", _beat.bind(index - 1), "ChevronLeft", "blue", 43, "Previous"
		)
	if index < scenes.size() - 1:
		first = UI.button(
			content, Rect2(1406, 348, 106, 84), "", _beat.bind(index + 1), "ChevronRight", "blue", 43, "Next"
		)
	if scene.cue:
		replay.emit(scene.cue)
		var btn := UI.button(
			content,
			Rect2(1390, 43, 82, 70),
			"",
			replay.emit.bind(scene.cue),
			"Volume2",
			"dark",
			35,
			"Listen again"
		)
		if not first:
			first = btn
	else:
		replay.emit(0)
	UI.focus(first if first else content.get_child(0))
