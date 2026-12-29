extends Control

## An illustrated letter book. No answer key, scores, text entry or network.
## Each reply is kept locally and may be changed without affecting practice.
signal closed
signal sent(place: int, choice: int)
signal sound(kind: String)

const UI := preload("res://ui/kit.gd")
const Stamp := preload("res://sky/stamp.gd")
const Whale := preload("res://sky/mallow.gd")
static var letters: Array = JSON.parse_string(FileAccess.get_file_as_string("res://sky/letters.json"))
const CLIPS := "res://data/mail.json"
const INK := Color("10234e")
const PEN := Color("2a4c80")
const PAPER := Color("fff5d9")
const ROSE := Color("cc3052")
const LEFT := HORIZONTAL_ALIGNMENT_LEFT
var replies := {}
var books: Array
var leaf: Control
var postie: Whale
var portrait: SubViewport
var looking: TextureRect
var page := 0
var time := 0.
var delivery := -1.
var envelope := Vector2.ZERO
var press: Button
var illustration: Control
var status: Label
var saved := true
var answer := -1
var browsing := false
var souvenir: Stamp
var narrate: Callable
var readings: Array = []
var read_button: Button
var speaker: AudioStreamPlayer
var recording: AudioStream


func open(at: int, choices: Dictionary, places: Array) -> void:
	replies = choices.duplicate()
	books = places
	if narrate.is_valid() and FileAccess.file_exists(CLIPS):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(CLIPS))
		if data is Array and data.size() == letters.size():
			readings = data
	UI.backdrop(self, "mallow", .81)
	leaf = UI.view(self)
	portrait = SubViewport.new()
	portrait.size = Vector2i(640, 496)
	portrait.transparent_bg = true
	portrait.own_world_3d = true
	portrait.msaa_3d = Viewport.MSAA_2X
	add_child(portrait)
	var lens := Camera3D.new()
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.size = 3.96
	lens.position = Vector3(.58, .14, 9.)
	portrait.add_child(lens)
	lens.make_current()
	postie = Whale.new()
	portrait.add_child(postie)
	postie.build()
	postie.rotation = Vector3(.052, -.217, 0)
	_turn(at)
	set_process(not UI.reduced)


func _turn(index: int, rewrite := false) -> void:
	_stop_reading()
	browsing = false
	page = posmod(index, letters.size())
	portrait.render_target_update_mode = SubViewport.UPDATE_ONCE if UI.reduced else SubViewport.UPDATE_ALWAYS
	answer = -1 if rewrite else replies.get(str(page), -1)
	postie.letter(page, answer)
	delivery = -1.
	var result := answer >= 0
	var location: Dictionary = books[floori(page / 3.)].zones[page % 3]
	var letter: Dictionary = letters[page]
	UI.clear(leaf)
	UI.button(leaf, Rect2(94, 35, 179, 77), "Back", closed.emit, "ArrowLeft", "dark", 34)
	UI.panel(leaf, Rect2(296, 34, 634, 79), INK, UI.PALE, 34, 2)
	UI.icon(leaf, Rect2(327, 52, 43, 43), "NotebookPen", UI.GOLD)
	UI.label(leaf, Rect2(390, 35, 352, 75), "Mallow’s sky mail", 41, Color.WHITE, UI.TITLE, LEFT)
	UI.label(leaf, Rect2(742, 36, 163, 76), "Letter %d / %d" % [page + 1, letters.size()], 27, UI.MINT, UI.BOLD)
	UI.button(leaf, Rect2(958, 35, 283, 77), "Stamp book", _album, "BookMarked", "mint", 34)
	UI.button(
		leaf, Rect2(1268, 35, 96, 77), "", _turn.bind(page - 1), "ChevronLeft", "blue", 40, "Previous letter"
	)
	UI.button(
		leaf, Rect2(1384, 35, 96, 77), "", _turn.bind(page + 1), "ChevronRight", "blue", 40, "Next letter"
	)
	var sheet := UI.panel(leaf, Rect2(91, 140, 1418, 558), PAPER, Color("fffcef"), 36, 6)
	var trim := UI.view(sheet)
	trim.draw.connect(_paper.bind(trim))
	souvenir = Stamp.new()
	souvenir.reply = replies.get(str(page), -1)
	souvenir.attach(sheet, Vector2(1300, 85), 106., page, replies.has(str(page)), .157)
	UI.card(sheet, Rect2(42, 43, 487, 470), location.art[0], Color("dbc99f"), 23, .29)
	looking = UI.texture(sheet, Rect2(44, 76, 483, 380), portrait.get_texture(), false)
	UI.panel(sheet, Rect2(78, 432, 416, 60), INK, Color("fffede"), 22, 2)
	UI.icon(sheet, Rect2(100, 448, 27, 27), "MapPin", UI.MINT)
	UI.label(sheet, Rect2(147, 435, 323, 54), location.name, 29, Color.WHITE, UI.BOLD, LEFT)
	illustration = UI.view(leaf)
	illustration.draw.connect(_draw_mail.bind(illustration))
	UI.label(sheet, Rect2(609, 54, 620, 75), letter.title, 49, INK, UI.TITLE, LEFT)
	var address := "You wrote" if result else "Dear Captain Lucian,"
	UI.label(sheet, Rect2(611, 151, 729, 56), address, 32, PEN, UI.BOLD, LEFT)
	if result:
		UI.label(sheet, Rect2(611, 202, 738, 80), letter.replies[answer].choice, 34, INK, UI.BOLD, LEFT, true)
		UI.label(sheet, Rect2(611, 302, 737, 149), letter.replies[answer].result, 37, INK, UI.BODY, LEFT, true)
	else:
		UI.label(sheet, Rect2(611, 193, 734, 218), letter.text, 40, INK, UI.BODY, LEFT, true)
	UI.label(sheet, Rect2(611, 461, 217, 54), "From Mallow", 33, PEN, UI.TITLE, LEFT)
	if not readings.is_empty() and readings[page][answer + 1]:
		read_button = UI.button(
			sheet, Rect2(837, 457, 234, 63), "Read to me", _read, "Volume2", "blue", 27
		)
	status = UI.label(
		sheet, Rect2(1084, 460, 270, 58), _status(), 27, PEN, UI.BOLD, HORIZONTAL_ALIGNMENT_RIGHT
	)
	if result:
		UI.button(
			leaf, Rect2(190, 743, 566, 96), "Change my reply", _turn.bind(page, true), "Pencil", "blue", 39
		)
		press = UI.button(
			leaf,
			Rect2(803, 743, 605, 96),
			"Next letter" if page < 17 else "Close my book",
			_advance,
			"ArrowRight" if page < 17 else "Check",
			"gold",
			41
		)
	else:
		for i in 2:
			var reply := UI.button(
				leaf,
				Rect2(89 + i * 723, 735, 699, 124),
				"",
				_reply.bind(i),
				"",
				"blue",
				29,
				letter.replies[i].choice
			)
			reply.tooltip_text = ""
			UI.icon(reply, Rect2(28, 42, 38, 38), "PencilLine", UI.MINT)
			UI.label(reply, Rect2(87, 9, 579, 106), letter.replies[i].choice, 37, Color.WHITE, UI.TITLE, LEFT, true)
			if not i:
				press = reply
	UI.focus(press)
	UI.arrive(sheet, 0, 12)


func _read() -> void:
	if speaker:
		_stop_reading()
		return
	# The original letter is slot zero. After a reply Mallow reacts to
	# that choice only, even when the child changes an earlier answer.
	speaker = narrate.call(readings[page][answer + 1])
	if speaker:
		recording = speaker.stream
		speaker.finished.connect(_stop_reading)
		read_button.accessibility_name = "Stop reading"
		read_button.get_node("Caption").text = "Stop reading"


func _stop_reading() -> void:
	if not is_instance_valid(speaker):
		return
	speaker.finished.disconnect(_stop_reading)
	if speaker.stream == recording:
		speaker.stop()
	speaker = null
	recording = null
	if is_instance_valid(read_button):
		read_button.accessibility_name = "Read to me"
		read_button.get_node("Caption").text = "Read to me"


func _exit_tree() -> void:
	_stop_reading()


func _status() -> String:
	if answer < 0:
		return "Both replies work"
	return "Stamped and saved" if saved else "Couldn’t save here"


func _album() -> void:
	_stop_reading()
	browsing = true
	delivery = -1.
	portrait.render_target_update_mode = SubViewport.UPDATE_DISABLED
	UI.clear(leaf)
	UI.button(leaf, Rect2(56, 35, 201, 74), "Back", _turn.bind(page), "ArrowLeft", "dark", 34)
	UI.label(leaf, Rect2(321, 16, 958, 74), "My stamp book", 55, Color.WHITE, UI.TITLE)
	var full := replies.size() == letters.size()
	var tip := (
		"All the stamps! Pick a letter to read it again."
		if full
		else "Pick any letter. Both replies earn its stamp."
	)
	UI.label(leaf, Rect2(262, 87, 1076, 43), tip, 30, UI.PALE, UI.BOLD)
	UI.panel(leaf, Rect2(1284, 36, 255, 74), INK, UI.MINT, 33, 2)
	UI.label(leaf, Rect2(1298, 36, 226, 74), "%d / 18 stamps" % replies.size(), 31, UI.MINT, UI.TITLE)
	var grid := GridContainer.new()
	grid.columns = 6
	grid.position = Vector2(56, 154)
	grid.add_theme_constant_override("h_separation", 15)
	grid.add_theme_constant_override("v_separation", 20)
	leaf.add_child(grid)
	for i in letters.size():
		var title: String = letters[i].title
		var stamped := replies.has(str(i))
		var item := UI.button(
			grid,
			Rect2(0, 0, 235, 215),
			"",
			_turn.bind(i),
			"",
			"blue" if stamped else "dark",
			32,
			"Letter %d. %s" % [i + 1, title]
		)
		item.custom_minimum_size = item.size
		item.tooltip_text = ""
		UI.label(item, Rect2(10, 9, 38, 38), str(i + 1), 26, UI.MINT, UI.BOLD)
		var art := Stamp.new()
		art.reply = replies.get(str(i), -1)
		art.attach(item, Vector2(118, 83), 130., i, stamped, -.058 if i % 2 else .06)
		if stamped:
			UI.icon(item, Rect2(192, 15, 30, 30), "CircleCheck", UI.GOLD)
		UI.label(
			item, Rect2(10, 148, 215, 61), title, 28, Color.WHITE, UI.TITLE, HORIZONTAL_ALIGNMENT_CENTER, true
		)
		if i == page:
			press = item
	UI.focus(press)
	UI.arrive(grid, 0., 12)


func back() -> void:
	if browsing:
		_turn(page)
	else:
		closed.emit()


func _advance() -> void:
	if page == 17:
		closed.emit()
	else:
		_turn(page + 1)


func _reply(choice: int) -> void:
	if answer >= 0:
		return
	replies[str(page)] = choice
	sent.emit(page, choice)
	_turn(page)
	sound.emit("whistle")
	if not UI.reduced:
		envelope = Vector2(417 + choice * 743, 771)
		delivery = 0.
		var seal := souvenir.create_tween()
		var scale_at_rest := souvenir.scale
		souvenir.scale *= .015
		seal.tween_interval(.33)
		seal.tween_property(souvenir, "scale", scale_at_rest, .34).set_trans(Tween.TRANS_BACK).set_ease(
			Tween.EASE_OUT
		)
		postie.greet()


func _paper(trim: Control) -> void:
	for y in [17, 541]:
		for i in 49:
			var u := 35. + 28. * i
			trim.draw_line(Vector2(u, y + 7), Vector2(u + 9, y - 7), ROSE if i % 2 else PEN, 9., true)
	trim.draw_dashed_line(Vector2(568, 46), Vector2(568, 510), Color("c4b799"), 3., 8., true, true)
	trim.draw_line(Vector2(608, 138), Vector2(1358, 138), Color("dac8a0"), 2.)


func _draw_mail(layer: Control) -> void:
	if page == 17:
		_dot(layer)
	if delivery < 0. or delivery >= 1.:
		return
	var u := smoothstep(0., 1., delivery)
	# Swing the right-hand reply below the letter before it rises to the bag.
	var p := envelope.bezier_interpolate(Vector2(553, 795), Vector2(314, 691), Vector2(407, 395), u)
	var s := 1.1 - .79 * u
	layer.draw_set_transform(p, -.36 * sin(PI * u), Vector2(s, s))
	layer.draw_rect(Rect2(-62, -37, 124, 74), PAPER)
	layer.draw_rect(Rect2(-62, -37, 124, 74), PEN, false, 4., true)
	for side: float in [-1., 1.]:
		layer.draw_line(Vector2(60. * side, -35), Vector2(0, 7), PEN, 3., true)
	layer.draw_circle(Vector2(0, 7), 10, ROSE)
	layer.draw_set_transform(Vector2.ZERO)


func _dot(layer: Control) -> void:
	layer.draw_set_transform(Vector2(246, 279 + sin(time * 2.7) * 7.), sin(time * 2.) * .13)
	var rays := PackedVector2Array()
	for i in 10:
		rays.append(Vector2.UP.rotated(i * PI * .2) * (52. if not i % 2 else 28.))
	layer.draw_circle(Vector2.ZERO, 69., Color("ffd54238"))
	layer.draw_colored_polygon(rays, Color("ffb821"))
	for i in 5:
		var p := rays[2 * i]
		layer.draw_circle(p * .9, 12., ROSE)
		layer.draw_circle(p * .9 + Vector2(-6, -4), 4., Color("ff9981"))
		layer.draw_circle(p * 1.14, 5.5, UI.GOLD)
		layer.draw_circle(p * 1.14 - Vector2(0, 1.3), 2., Color.WHITE)
	layer.draw_circle(Vector2(-11, -1), 4.6, INK)
	layer.draw_circle(Vector2(11, -1), 4.6, INK)
	layer.draw_arc(Vector2(0, 4), 6., .15, PI - .15, 10, INK, 2.7, true)
	layer.draw_set_transform(Vector2.ZERO)


func _process(delta: float) -> void:
	if browsing:
		return
	time += delta
	postie.pose(time, delta)
	postie.rotation.y = -.217 + .137 * sin(time * 1.1)
	if delivery >= 0:
		delivery += delta * 1.45
		if delivery > 1.:
			delivery = -1.
		illustration.queue_redraw()
	elif page == 17:
		illustration.queue_redraw()
