extends "res://puzzles/pip/spell/paired.gd"
## Link a meaning to its spelling, fix a word using a familiar
## example, or change one ending. No rejected spelling enters the sentence.

const UI := preload("res://ui/kit.gd")
const Words := preload("res://puzzles/pip/spell/words.gd")
# Start of each spoken letter in seconds, including the apostrophe.
static var letter_starts: Dictionary = JSON.parse_string(
	FileAccess.get_file_as_string("res://puzzles/pip/spell/cues.json")
)
const Picture := preload("res://puzzles/pip/spell/pictures.gd")
const CARDS := {58: 0, 70: 0, 75: 0, 78: 0, 111: 0, 148: 0}
const HEADING := "Build the missing word"
const LABEL := 70
const PLURAL := 75
const EXAMPLE := Rect2(7, 5, 394, 416)
const BUILDER := Rect2(420, 5, 973, 416)

var job := 0
var word := ""
var answer := ""
var message := ""
var options: Array = []
var label: Dictionary = {}
var pictures: Array[Picture] = []
var review := false
var spellings: Array = []
var play_word: Callable
var narrate: Callable
var clips: Dictionary = {}
var player: AudioStreamPlayer
var track: AudioStream
var aloud := ""
var letter_index := -1
var show_audio := false


func enable_audio(spell: Callable, voice: bool, speaker := Callable()) -> void:
	play_word = spell
	narrate = speaker
	show_audio = voice and spell.is_valid()
	if not show_audio:
		stop_word()
	_sync()


func stop_word() -> void:
	if is_instance_valid(player) and player.stream == track:
		player.stop()
	player = null
	track = null
	aloud = ""
	letter_index = -1
	queue_redraw()


func _process(delta: float) -> void:
	super(delta)
	if aloud.is_empty():
		return
	if not is_instance_valid(player) or player.stream != track or not player.playing:
		stop_word()
		return
	var index := -1
	for tick: float in letter_starts[aloud]:
		if player.get_playback_position() >= tick:
			index += 1
	if letter_index != index:
		letter_index = index
		queue_redraw()
	set_process(true)


func prepare_word(card: int, question: Dictionary) -> void:
	job = card
	clips = question.get("audio", {})
	answer = question.choices[0]
	word = answer.to_lower()
	message = clips.frame
	if job == LABEL:
		label = Words.LABELS[word]
		for step in 2:
			var possible := [label.parts[2 * step], label.other[step]]
			possible.shuffle()
			options.append(possible)
	elif job == PLURAL:
		options = [["y"], ["s", "ies"]]
		options[1].shuffle()
	else:
		var meanings := Words.contrast(word)
		# Compare only spellings that the player actually saw on this card.
		for candidate: String in question.choices:
			if candidate.to_lower() in meanings:
				options.append(candidate.to_lower())
		options.shuffle()
		spellings = options.duplicate()
		spellings.shuffle()


func focus_first() -> void:
	if spots.has(first):
		UI.focus(spots[first])


func _initial() -> Dictionary:
	return {"step": 0, "clue": false}


func _sounds_alike() -> bool:
	return job != LABEL and job != PLURAL


func complete() -> bool:
	return written() if writing() else state.step == 2


func show_solution() -> void:
	review = true
	history.clear()
	state = _initial()
	state.step = 2
	note = ""
	_pulse = 0.0
	_sync()


func result() -> String:
	return answer if complete() else ""


func _layout() -> void:
	if writing():
		for picture in pictures:
			picture.hide()
		paired_layout()
		return
	if _can_blend():
		spot("blend", Rect2(817, 14, 263, 68), "Sound it out")
	if _sounds_alike():
		_layout_meanings()
	else:
		_layout_letters()
	if review and complete():
		help = "To practise again, use Reset. Your star is safe."


func _layout_meanings() -> void:
	first = "undo" if complete() else "pick0"
	if complete():
		help = Words.MEANING[word][1] + " Read the line back."
		if word in ["see", "sea"]:
			spot("both", Rect2(1096, 17, 281, 77), "Write both words")
	else:
		help = "Read the words. Tap the one that fits the gap."
		spot("clue", Rect2(1124, 17, 253, 77), "Hide clue" if state.clue else "Show clue")
		if state.clue:
			help = Words.MEANING[word][1]
	if state.step == 1:
		for i in pictures.size():
			pictures[i].visible = options[i] == word
			if pictures[i].visible:
				_picture(i, word, Vector2(231, 234))
		if not state.clue:
			help = "Tap or drag the letters. Read the new word aloud." if word in Words.FRAME else "Choose the word. Read the line aloud."
		var span := 894.0 / spellings.size()
		for i in spellings.size():
			var rect := Rect2(484 + span * i, 294, span - 18, 98)
			spot("pick%d" % i, rect, "Add " + _chunk(spellings[i]), true)
			spots["pick%d" % i].focus_neighbor_top = NodePath()
		return
	for i in options.size():
		var rect := _card(i)
		var choice: String = options[i]
		var caption: String = Words.MEANING[choice][0]
		_picture(i, choice, Vector2(rect.position.x + rect.size.x * .24, 195), .78)
		if not complete():
			spot("pick%d" % i, rect, _writing(choice) + ". " + caption)
		if show_audio:
			spot("sound%d" % i, Rect2(rect.end.x - 159, 134, 143, 64), "Spell " + choice)
		# The speaker lies inside its card, so automatic directional navigation
		# cannot find it geometrically. Link only while the card is selectable.
		if not complete():
			var pick := spots["pick%d" % i]
			pick.focus_neighbor_top = pick.get_path_to(spots["sound%d" % i] if show_audio else spots.clue)
			if show_audio:
				var speaker := spots["sound%d" % i]
				speaker.focus_neighbor_bottom = speaker.get_path_to(pick)
				speaker.focus_neighbor_top = speaker.get_path_to(spots.clue)


func _chunk(choice: String) -> String:
	if not word in Words.FRAME:
		return _writing(choice)
	var frame: Array = Words.FRAME[word]
	return choice.trim_prefix(frame[0]).trim_suffix(frame[1])


func _card(i: int) -> Rect2:
	var span := 1406. / options.size()
	return Rect2(7 + span * i, 121, span - 20, 300)


func _writing(choice: String) -> String:
	return choice.left(1).to_upper() + choice.substr(1) if message.begins_with("___") else choice


func _picture(i: int, name_in: String, center: Vector2, factor := 1.0) -> void:
	if pictures.size() <= i:
		var image := Picture.new()
		image.size = Vector2(300, 160)
		pictures.append(image)
		add_child(image)
	var picture := pictures[i]
	picture.visible = true
	picture.pivot_offset = picture.size * .5
	picture.scale = Vector2.ONE * factor
	picture.position = center - picture.size * .5
	if picture.subject != name_in:
		picture.subject = name_in
		picture.queue_redraw()


func _layout_letters() -> void:
	var plural := job == PLURAL
	var remove_y: bool = plural and state.step == 0
	_picture(0, ("puppy" if remove_y else "puppies") if plural else word, Vector2(204, 104))
	if complete():
		first = "undo"
		help = "Read the line aloud. Point to the letters you added."
		return
	if remove_y:
		first = "lift"
		help = "Keep the first part still. Only the ending changes."
		spot(first, _ending(), "Take the y off " + _stem() + "y")
		return
	first = "pick0"
	help = "Use Pip’s example. Tap or drag the letters to the gap."
	spot("clue", Rect2(1138, 24, 226, 68), "Hide the clue" if state.clue else "Highlight the letters")
	for i in 2:
		var letters: String = options[state.step][i]
		spot("pick%d" % i, Rect2(534 + i * 385, 299, 358, 96), "Add " + letters, true)


func _stem() -> String:
	return word.trim_suffix("ies")


func _target() -> String:
	if job == PLURAL:
		return "ies"
	return label.parts[2 * state.step]


func _commit(id: String, at: Vector2, dragged: bool) -> void:
	stop_word()
	if id == "blend":
		_coach(clips.blend)
		return
	if id.begins_with("sound"):
		var choice: String = options[int(id[-1])]
		player = play_word.call(choice)
		if player:
			track = player.stream
			aloud = choice
			set_process(true)
		return
	# A quick undo must not send the old tile through the next clue.
	_pulse = 0.0
	super(id, at, dragged)
	if _can_blend() and id.begins_with("pick") and not note.is_empty():
		_coach(clips.get("contrast", clips.blend))


func _can_blend() -> bool:
	return show_audio and narrate.is_valid() and clips.has("blend")


func _coach(key: String) -> void:
	# All spellings in a set share the same spoken sound. A blend never
	# highlights a particular answer, even when the question has a gap.
	player = narrate.call(key)
	if player:
		track = player.stream


func _press(id: String, _at: Vector2) -> String:
	if writing():
		return paired_press(id)
	if id == "both":
		state.draft = ""
		state.story = int(word == "sea")
		return "place"
	if complete():
		return ""
	if id == "clue":
		state.clue = not state.clue
		return "click"
	if id == "lift":
		state.step = 1
		return "place"
	var choice := int(id[-1])
	if _sounds_alike():
		var picked: String = spellings[choice] if state.step == 1 else options[choice]
		if picked != word:
			note = Words.MEANING[picked][1] + " Try again."
			if picked == "sea":
				note = "See has two e’s for your eyes. Sea means salt water."
			elif picked == "see":
				note = "Sea ends in ea for salt water. See means look."
			return "click"
	elif options[state.step][choice] != _target():
		state.clue = true
		note = "Look at the gold letters in the example. Take another go."
		return "click"
	state.step += 1
	state.clue = false
	return "trade" if complete() else "place"


func _drop(id: String, at: Vector2) -> String:
	if area(id).has_point(at) or Rect2(420, 77, 973, 213).has_point(at):
		return _press(id, at)
	return ""


func _ghost(id: String) -> void:
	if complete():
		return
	var rect := Rect2(live - Vector2(90, 45), Vector2(180, 90))
	panel(rect, PURPLE, SKY)
	var i := int(id[-1])
	words(_chunk(spellings[i]) if _sounds_alike() else options[state.step][i], rect, 50, WHITE, BOLD)


func _paint() -> void:
	if writing():
		paired_paint()
	elif _sounds_alike():
		_paint_meanings()
	else:
		_paint_letters()
	if _can_blend() and not writing():
		key("blend", "Sound it out", PURPLE, 28, "AudioLines")


func _paint_meanings() -> void:
	panel(Rect2(7, 5, 1386, 100), WELL, TRIM, 24)
	var width := 770 if _can_blend() else 1031
	if complete() and word in ["see", "sea"]:
		_sentence(Rect2(34, 13, width, 80))
		key("both", "Write both", PURPLE, 30, "Pencil")
	elif complete():
		_sentence(Rect2(38, 13, 770 if _can_blend() else 1324, 80))
	else:
		_sentence(Rect2(34, 13, width, 80))
		key("clue", "Hide clue" if state.clue else "Show clue", SEA, 29, "Eye")
	if state.step == 1:
		_recall()
		return
	for i in options.size():
		var choice: String = options[i]
		var rect := _card(i)
		var match_found := complete() and choice == word
		var tint := MINT if match_found else Color("669ff5")
		panel(rect, WELL, tint, 26, 4)
		var lower := Rect2(rect.position.x + 5, 339, rect.size.x - 10, 77)
		panel(lower, SEA if match_found else BLUE if not complete() else DECK)
		words(Words.MEANING[choice][0], lower.grow(-8), 32, WHITE, BOLD)
		var title := Rect2(rect.position.x + rect.size.x * .46, 194 if show_audio else 164, rect.size.x * .51, 65)
		_mark(_writing(choice), Words.LOOK.get(choice, ""), title, 47, MINT if match_found else GOLD)
		_letters(choice, rect)
		if show_audio:
			key("sound%d" % i, "Spell", SEA, 28, "Volume2", choice == aloud)
		if match_found:
			icon("CircleCheck", Rect2(rect.position.x + 25, 353, 44, 44), MINT)
		elif not complete():
			icon("Hand", Rect2(rect.end.x - 54, 358, 35, 35), SKY)


func _letters(choice: String, rect: Rect2) -> void:
	var mark: String = Words.LOOK.get(choice, "")
	var at := choice.find(mark)
	var span := minf(61, (rect.size.x - 20) / choice.length())
	for i in choice.length():
		var x := rect.get_center().x + (i - choice.length() * .5) * span
		var cell := Rect2(x + 3, 267, span - 6, 61)
		var lit := choice == aloud and i == letter_index
		var accent := i >= at and i < at + mark.length()
		var tint := GOLD if accent else ICE
		panel(cell, MINT if lit else DECK, MINT if lit else tint, 12, 3 if accent else 1)
		words(choice[i].to_upper(), cell, 39, INK if lit else tint, BOLD)


func _recall() -> void:
	panel(Rect2(7, 121, 447, 300), WELL, MINT, 26, 4)
	words(Words.MEANING[word][0], Rect2(21, 336, 419, 68), 32, WHITE, BOLD)
	panel(Rect2(465, 121, 928, 300), WELL, TRIM, 26)
	if word in Words.FRAME:
		var frame: Array = Words.FRAME[word]
		var prefix: String = frame[0]
		var suffix: String = frame[1]
		var x := 929.0 + 19.0 * (prefix.length() - suffix.length())
		words(prefix, Rect2(x - 376, 153, 235, 107), 75, WHITE, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		_gap(Rect2(x - 132, 153, 264, 107), _chunk(word), true)
		words(suffix, Rect2(x + 141, 153, 235, 107), 75, WHITE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	elif state.clue:
		_mark(_writing(word), Words.LOOK.get(word, ""), Rect2(490, 153, 865, 107), 62)
	else:
		words("Which spelling fits?", Rect2(490, 153, 865, 107), 47, GOLD)
	for i in spellings.size():
		var id := "pick%d" % i
		key(id, "", BLUE)
		words(_chunk(spellings[i]), area(id), 54, WHITE, BOLD)


func _paint_letters() -> void:
	panel(EXAMPLE, DECK, TRIM)
	panel(BUILDER, WELL, TRIM)
	var plural := job == PLURAL
	var remove_y: bool = plural and state.step == 0
	var heading := "Make more than one" if plural else "Repair the label"
	var box := Rect2(420, 15, 973, 78) if complete() or remove_y else Rect2(453, 15, 664, 78)
	if _can_blend():
		box = Rect2(432, 15, 370, 78)
	words("Read it back" if complete() else heading, box, 40, MINT)
	if not complete() and not remove_y:
		key("clue", "Hide clue" if state.clue else "Show clue", SEA, 29, "Eye")
	if plural:
		_plural()
	else:
		_dial()
	if complete():
		_sentence(Rect2(445, 217, 922, 91))
		var check: String = "After a consonant, change the final y to ies." if plural else label.check
		words(check, Rect2(449, 310, 916, 76), 30, ICE, BOLD)
	elif remove_y:
		words("Tap the y to take it off.", Rect2(449, 296, 915, 88), 37, GOLD, BOLD)
	else:
		for i in 2:
			var id := "pick%d" % i
			key(id, "", BLUE)
			words(options[state.step][i], area(id), 50, WHITE, BOLD)


func _plural() -> void:
	var subject := "One puppy" if state.step == 0 else "Two puppies"
	words(subject, Rect2(23, 179, 360, 56), 32, WHITE, BOLD)
	_mark("puppy", "y", Rect2(26, 232, 355, 75), 46, ICE if state.step == 1 else GOLD)
	icon("ArrowDown", Rect2(186, 302, 36, 36), ICE)
	_mark("puppies", "ies", Rect2(26, 335, 355, 74), 46, GOLD if state.step == 1 else MINT)
	var stem := _stem()
	var rect := _ending()
	if complete():
		_mark(answer, "ies", Rect2(442, 93, 930, 110), 72, MINT)
		return
	var before := Rect2(rect.position.x - 390, rect.position.y, 383, rect.size.y)
	words(stem, before, 72, WHITE, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	if state.step == 0:
		key("lift", "", PURPLE, 65, "", true)
		words("y", rect, 72, GOLD, BOLD)
		icon("Hand", Rect2(rect.end.x + 22, rect.position.y + 26, 52, 52), GOLD)
		words(
			"The letter “" + stem[-1] + "” before y is a consonant.", Rect2(450, 212, 913, 78), 34, ICE, BOLD
		)
	else:
		_gap(rect, "ies", true)
		var callout := "Which ending turns puppy into puppies?"
		if state.clue:
			callout = "Swap y for ies. It takes three letters."
		words(callout, Rect2(455, 212, 904, 74), 33, GOLD, BOLD)
		if _pulse > 0 and not reduced:
			var slide := Rect2(rect.position + Vector2((1. - _pulse) * 233, 0), rect.size)
			words("y", slide, 68, Color(GOLD, _pulse), BOLD)


func _ending() -> Rect2:
	# Keep the stem in the same position throughout the change.
	var full := BOLD.get_string_size(answer, HORIZONTAL_ALIGNMENT_LEFT, -1, 72).x
	var stem := BOLD.get_string_size(_stem(), HORIZONTAL_ALIGNMENT_LEFT, -1, 72).x
	return Rect2(BUILDER.get_center().x - full * .5 + stem + 7, 94, 164, 109)


func _dial() -> void:
	words(label.meaning, Rect2(24, 174, 360, 57), 32, WHITE, BOLD)
	panel(Rect2(22, 245, 364, 160), WELL, TRIM)
	var stage := mini(state.step, 1)
	var model: String = label.models[stage]
	var chunk: String = label.parts[stage * 2]
	if complete():
		var start: String = "soft" if word == "softly" else label.parts[0]
		_mark(label.models[0], start, Rect2(28, 245, 352, 75), 48)
		_mark(model, chunk, Rect2(28, 320, 352, 75), 48, MINT)
		var headline := Rect2(442, 93, 930, 110)
		_mark(word, chunk, headline, 72, MINT)
		_ink(word, 0, start.length(), headline, 72, GOLD)
		return
	words("Pip’s example", Rect2(40, 252, 328, 50), 29, ICE, BOLD)
	_mark(model, chunk if state.clue else "", Rect2(28, 301, 352, 93), 57)
	var prefix := "sof" if word == "softly" else ""
	var pieces := [prefix, label.parts[0], label.parts[1], label.parts[2]]
	var lengths := PackedFloat32Array()
	var width := 0.
	for i in 4:
		var length := BOLD.get_string_size(pieces[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 72).x
		if i % 2:
			length = maxf(length + 48, 117)
		if length > 0:
			length += 16
		width += length
		lengths.append(length)
	var x := BUILDER.get_center().x - width / 2
	for i in 4:
		if not lengths[i]:
			continue
		var rect := Rect2(x + 8, 102, lengths[i] - 16, 105)
		var text: String = pieces[i]
		if i == 1 and stage == 1:
			var joining := rect
			if _pulse > 0 and not reduced:
				joining.position.y += 15 * _pulse * _pulse
			panel(joining, SEA, MINT)
			words(text, joining, 68, WHITE, BOLD)
		elif i % 2:
			_gap(rect, text, i == 1 + stage * 2)
		else:
			words(text, rect, 72, WHITE, BOLD)
		x += lengths[i]
	var edge := "first" if stage == 0 and word != "softly" else "last"
	var count: String = ["", "letter", "two letters", "three letters"][chunk.length()]
	var ask := "Find the %s %s of “%s”." % [edge, count, model]
	words(ask, Rect2(455, 212, 904, 74), 33, GOLD, BOLD)


func _gap(rect: Rect2, chunk: String, active: bool) -> void:
	var edge := GOLD if active else TRIM
	panel(rect, Color("422b67") if active else DECK, edge, 18, 4)
	var center := rect.get_center()
	if active and state.clue:
		words(chunk, rect, 54, GOLD, BOLD)
		return
	for i in chunk.length():
		var x := center.x + 38 * (i - (chunk.length() - 1) * .5)
		draw_line(Vector2(x - 15, center.y + 21), Vector2(x + 15, center.y + 21), edge, 6, true)


func _sentence(rect: Rect2) -> void:
	var display := answer if complete() else "______"
	var text := message.replace("___", display)
	_mark(text, display, rect, 43, MINT if complete() else GOLD, message.find("___"))


# Keep the entire word readable, underlining the relevant spelling. Use a
# separate baseline for the highlight so it remains clear without colour.
func _mark(text: String, part: String, rect: Rect2, px: int, tint := GOLD, at := -1) -> void:
	var width := BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	while width > rect.size.x and px > 23:
		px -= 1
		width = BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	words(text, rect, px, WHITE, BOLD)
	if part.is_empty():
		return
	if at < 0:
		at = text.findn(part)
	if at < 0:
		return
	_ink(text, at, part.length(), rect, px, tint)


func _ink(text: String, at: int, length: int, rect: Rect2, px: int, tint: Color) -> void:
	var part := text.substr(at, length)
	var width := BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var before := BOLD.get_string_size(text.left(at), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var span := BOLD.get_string_size(part, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var left := rect.get_center().x - width * .5 + before
	if part != "______":
		var y := rect.get_center().y + px * .55
		draw_line(Vector2(left, y), Vector2(left + span, y), tint, 4, true)
	var baseline := rect.get_center().y + (BOLD.get_ascent(px) - BOLD.get_descent(px)) * .5
	draw_string(BOLD, Vector2(left, baseline).round(), part, HORIZONTAL_ALIGNMENT_LEFT, -1, px, tint)
