extends Control
## Stable buttons keep controller focus when a stroke, visit or project ends.
signal command(key: String, value: int)
signal lift_piece(slot: int)
signal carry(point: Vector2, released: bool)

const Plot = preload("res://haven/settlement.gd")
const UI = preload("res://ui/kit.gd")
const Catalogue = preload("res://haven/catalogue.gd")
const WHITE := Color.WHITE
const LEFT := HORIZONTAL_ALIGNMENT_LEFT
const CENTRE := HORIZONTAL_ALIGNMENT_CENTER
const NAVY := Color("0a1a46f6")
const BORDER := Color("6999ee")
const WALK := "Tap to walk or say hello. Hold Jump to glide."
const MOVE_ICONS := ["Rocket", "Bot", "Orbit", "Moon"]
const WELCOME := "Welcome to Star Haven, Captain Lucian. Our friends have been camping in my ship. Shall we build them a home?"

var plot: Plot
var coins := 0
var safe_save := true
var book := Catalogue.new()
var controls: Control
var builder: Control
var walker: Control
var popup: Control
var modal := ""
var pickers: Array[Button] = []
var thumbnails: Array[TextureRect] = []
var held_piece: TextureRect
var captions: Array[Label] = []
var locks: Array[Panel] = []
var prices: Array[Label] = []
var groups: Array[Button] = []
var chips: Array[Button] = []
var swatches: Array[Panel] = []
var choice := 0
var tone := 0
var turn := 0
var erase := false
var level := -1
var visiting := false
var tabs: Button
var mode: Button
var day: Button
var home: Button
var balance: Label
var status: Label
var line: Label
var message: Label
var tip: Label
var prompt: Label
var trail: Panel
var trail_count := Vector2i.ZERO
var stars: Label
var lead: Button
var studio: Panel
var replay: Button
var dance_keys: Array[Button] = []
var slots: Array[Panel] = []
var shown_moves: Array[int] = []
var on_beat := -1
var toast: Panel
var lifetime := 0.
var undo: Button
var redo: Button
var wipe: Button
var lift: Label
var lower: Button
var raise: Button
var auto: Button
var turn_icon: TextureRect
var guide: Panel
var progress: Label
var helper: Button
var show_me: Button
var fetch: Button
var jump: Button
var plan_cards: Array[Button] = []
var current_notice := ""
var door := Vector3i.ZERO
var guest_ids: Array[String] = []
var guest_cards: Array[Button] = []
var resident_mode: Button
var try_it: Button
var throw_mode := 0
var controller := false


func action(key: String, value := 0) -> Callable:
	return command.emit.bind(key, value)


func setup(data: Plot, total: int, can_save: bool) -> void:
	plot = data
	coins = total
	safe_save = can_save
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(book)
	book.icons()
	controls = UI.view(self)
	builder = UI.view(controls)
	walker = UI.view(controls)
	_header()
	_tools()
	_tray()
	_walk()
	_guide()
	_camera()
	popup = UI.view(self)
	held_piece = UI.texture(builder, Rect2(0, 0, 117, 107), book.tiles[0], false)
	held_piece.hide()
	toast = UI.panel(self, Rect2(455, 581, 690, 81), Color("061340ee"), UI.MINT, 30, 3)
	UI.art(toast, Rect2(-19, -11, 104, 104), "bit")
	message = UI.label(toast, Rect2(86, 5, 583, 70), "", 27, WHITE, UI.BOLD, CENTRE, true)
	toast.visible = false
	sync()


func _header() -> void:
	home = UI.button(
		controls, Rect2(27, 25, 72, 70), "", action("home"), "House", "dark", 38, "Leave Star Haven"
	)
	var title := UI.panel(controls, Rect2(113, 21, 260, 79), NAVY, BORDER, 27, 2)
	status = UI.label(title, Rect2(14, 1, 232, 46), "Star Haven", 35, WHITE, UI.TITLE)
	line = UI.label(title, Rect2(11, 42, 238, 30), "My village", 23, UI.MINT, UI.BOLD)
	tabs = UI.button(
		controls, Rect2(390, 25, 207, 69), "Projects", action("projects"), "BookOpen", "violet", 29
	)
	var bubble := UI.panel(controls, Rect2(613, 21, 411, 79), NAVY, Color("5d84c9"), 28, 2)
	tip = UI.label(bubble, Rect2(12, 2, 387, 75), "Tap a square to build.", 26, WHITE, UI.BOLD, CENTRE, true)
	var purse := UI.panel(controls, Rect2(1039, 24, 157, 72), NAVY, UI.LINE, 33)
	UI.art(purse, Rect2(9, 8, 56, 56), "spark")
	balance = UI.label(purse, Rect2(67, 0, 81, 69), str(coins), 31, WHITE, UI.TITLE)
	day = UI.button(
		controls, Rect2(1212, 25, 69, 69), "", action("light"), "Moon", "dark", 34, "Day and night"
	)
	UI.button(controls, Rect2(1295, 25, 69, 69), "", action("help"), "CircleHelp", "dark", 34, "How to play")
	mode = UI.button(controls, Rect2(1380, 25, 193, 69), "Visit", action("mode"), "Footprints", "gold", 31)


func _tools() -> void:
	undo = UI.button(builder, Rect2(29, 138, 88, 69), "", action("undo"), "RotateCcw", "dark", 34, "Undo")
	redo = UI.button(builder, Rect2(128, 138, 88, 69), "", action("redo"), "RotateCcw", "dark", 34, "Redo")
	(redo.get_child(0) as TextureRect).flip_h = true
	wipe = UI.button(builder, Rect2(29, 225, 187, 68), "Erase", action("erase"), "Eraser", "blue", 28)
	var layer := UI.panel(builder, Rect2(29, 314, 187, 146), NAVY, BORDER, 28)
	auto = UI.button(
		layer, Rect2(12, 11, 163, 49), "", action("auto"), "", "clear", 25, "Use automatic stacking"
	)
	lift = UI.label(auto, Rect2(4, 0, 155, 48), "Auto stack", 26, UI.MINT, UI.TITLE)
	lower = UI.button(
		layer, Rect2(12, 67, 75, 60), "", action("layer", -1), "Minus", "dark", 30, "Lower layer"
	)
	raise = UI.button(layer, Rect2(99, 67, 75, 60), "", action("layer", 1), "Plus", "dark", 30, "Raise layer")


func _camera() -> void:
	var panel := UI.panel(controls, Rect2(1385, 202, 188, 295), NAVY, BORDER, 31)
	UI.label(panel, Rect2(8, 3, 172, 46), "Camera", 27, WHITE, UI.TITLE)
	for i in 2:
		var x := 13 + 86 * i
		UI.button(
			panel,
			Rect2(x, 52, 75, 62),
			"",
			action("orbit", 2 * i - 1),
			"ChevronLeft" if i == 0 else "ChevronRight",
			"blue",
			35,
			"Turn left" if i == 0 else "Turn right"
		)
		UI.button(
			panel,
			Rect2(x, 131, 75, 61),
			"",
			action("zoom", 2 * i - 1),
			"Minus" if i == 0 else "Plus",
			"dark",
			32,
			"Zoom out" if i == 0 else "Zoom in"
		)
	UI.button(panel, Rect2(13, 211, 162, 61), "Centre", action("centre"), "Crosshair", "dark", 24)


func _tray() -> void:
	var tray := UI.panel(builder, Rect2(25, 689, 1550, 181), Color("081741fa"), BORDER, 35)
	for i in 4:
		var rect := Rect2(16 + 155 * (i % 2), 16 + 79 * floori(i / 2.), 146, 67)
		var btn := UI.button(
			tray,
			rect,
			Plot.GROUPS[i],
			action("group", i),
			["Blocks", "Leaf", "House", "Sparkles"][i],
			"blue",
			25
		)
		groups.append(btn)
	for i in 6:
		var rect := Rect2(338 + i * 138, 14, 126, 146)
		var slot := UI.button(tray, rect, "", action("slot", i), "", "clear", 25, "Piece")
		slot.gui_input.connect(_pick_input.bind(i))
		slot.tooltip_text = ""
		var img := UI.texture(slot, Rect2(3, 0, 120, 110), book.tiles[i], false)
		var name_tag := UI.label(slot, Rect2(4, 101, 118, 43), "", 25, WHITE, UI.TITLE)
		var lock := UI.panel(slot, Rect2(12, 54, 102, 45), NAVY, UI.GOLD, 19, 2)
		UI.art(lock, Rect2(6, 5, 36, 36), "spark")
		var price := UI.label(lock, Rect2(43, 0, 51, 44), "", 24, UI.GOLD, UI.TITLE)
		pickers.append(slot)
		thumbnails.append(img)
		captions.append(name_tag)
		locks.append(lock)
		prices.append(price)
	for i in 6:
		var chip := UI.button(
			tray, Rect2(1178 + i * 59, 16, 56, 60), "", action("tone", i), "", "clear", 24, Plot.TONES[i]
		)
		var panel := UI.panel(chip, Rect2(2, 2, 52, 52), Color(Plot.COLOURS[i]), UI.PALE, 26, 2)
		swatches.append(panel)
		chips.append(chip)
	var spin := UI.button(
		tray, Rect2(1181, 97, 348, 60), "Turn piece", action("rotate"), "RotateCcw", "blue", 26
	)
	turn_icon = spin.get_child(0)


func _pick_input(event: InputEvent, index: int) -> void:
	# The original button receives motion outside its rectangle while held.
	# A short press stays a regular button click, including keyboard focus.
	if not event is InputEventMouse:
		return
	var point := pickers[index].get_global_transform_with_canvas() * (event as InputEventMouse).position
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			lift_piece.emit(index)
		else:
			carry.emit(point, true)
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		carry.emit(point, false)


func hold_at(point: Vector2) -> void:
	held_piece.position = point - Vector2(58, 93)
	held_piece.texture = thumbnails[choice % 6].texture
	held_piece.show()


func _walk() -> void:
	_dance_studio()
	trail = UI.panel(walker, Rect2(29, 138, 225, 146), NAVY, BORDER, 28)
	UI.icon(trail, Rect2(20, 15, 42, 42), "Star", UI.GOLD)
	stars = UI.label(trail, Rect2(62, 8, 151, 59), "", 29, UI.GOLD, UI.TITLE)
	lead = UI.button(trail, Rect2(11, 68, 203, 61), "Guide me", action("guide"), "Route", "mint", 27)
	trail.hide()
	var bubble := UI.panel(walker, Rect2(36, 776, 618, 87), NAVY, BORDER, 31)
	UI.art(bubble, Rect2(-18, -16, 115, 115), "bit")
	prompt = UI.label(bubble, Rect2(100, 7, 498, 71), WALK, 27, WHITE, UI.BOLD, CENTRE, true)
	prompt.name = "Prompt"
	fetch = UI.button(walker, Rect2(677, 780, 211, 77), "Fetch", action("fetch"), "Orbit", "mint", 30)
	UI.button(walker, Rect2(901, 780, 205, 77), "Dance", action("dance"), "Sparkles", "violet", 30)
	UI.button(walker, Rect2(1120, 780, 209, 77), "Play", action("use"), "Hand", "blue", 30)
	jump = UI.button(walker, Rect2(1343, 780, 220, 77), "Jump", Callable(), "ArrowUpFromDot", "gold", 31)
	jump.button_down.connect(action("jump", 1))
	jump.button_up.connect(action("jump", 0))


func _dance_studio() -> void:
	studio = UI.panel(walker, Rect2(29, 138, 238, 515), NAVY, BORDER, 30)
	UI.label(studio, Rect2(10, 4, 218, 53), "My dance", 32, WHITE, UI.TITLE)
	for i in 4:
		var title: String = ["Hop", "Robot", "Spin", "Shuffle"][i]
		var key := UI.button(
			studio, Rect2(14, 58 + i * 69, 210, 57), title, action("move", i), MOVE_ICONS[i], "blue", 26
		)
		dance_keys.append(key)
		var chip := UI.panel(studio, Rect2(15 + i * 53, 373, 48, 48), NAVY, BORDER, 13, 2)
		UI.icon(chip, Rect2(7, 7, 34, 34), MOVE_ICONS[i], WHITE).hide()
		slots.append(chip)
	UI.label(studio, Rect2(8, 326, 222, 44), "Last 4 moves", 25, UI.PALE, UI.BOLD)
	replay = UI.button(studio, Rect2(14, 433, 210, 62), "Replay", action("replay"), "Play", "mint", 28)
	_dark_button(replay, false)
	studio.hide()


func dance_label(active: bool, moves: Array[int], playing: int) -> void:
	studio.visible = active
	if not active or (shown_moves == moves and playing == on_beat):
		return
	shown_moves = moves.duplicate()
	on_beat = playing
	var current := moves[playing] if playing >= 0 else -1
	for i in 4:
		dance_keys[i].theme_type_variation = &"VioletDeck" if i == current else &"BlueDeck"
		var chip := slots[i]
		var hot := on_beat == i
		var edge := UI.GOLD if hot else BORDER
		var icon: TextureRect = chip.get_child(0)
		icon.visible = i < moves.size()
		if icon.visible:
			icon.texture = load("res://assets/icons/%s.svg" % MOVE_ICONS[moves[i]])
			icon.modulate = UI.INK if hot else WHITE
		chip.add_theme_stylebox_override("panel", UI.shape(UI.GOLD if hot else NAVY, edge, 13, 2))
	_dark_button(replay, not moves.is_empty())


func _guide() -> void:
	guide = UI.panel(builder, Rect2(1343, 507, 230, 161), NAVY, UI.MINT, 27)
	progress = UI.label(guide, Rect2(12, 6, 206, 43), "", 28, UI.MINT, UI.TITLE)
	helper = UI.button(guide, Rect2(14, 50, 202, 42), "Hint", action("hint"), "Lightbulb", "blue", 22)
	show_me = UI.button(guide, Rect2(14, 101, 202, 44), "Show one", action("example"), "Hand", "violet", 22)
	try_it = UI.button(guide, Rect2(14, 61, 202, 79), "Try it!", action("mode"), "Footprints", "gold", 29)


func _dark_button(btn: Button, enabled: bool) -> void:
	btn.disabled = not enabled
	btn.modulate = WHITE if enabled else Color(.77, .819, 1., .73)


func _change_icon(btn: Button, icon: String) -> void:
	var texture: TextureRect = btn.get_child(0)
	texture.texture = load("res://assets/icons/%s.svg" % icon)


func _change_name(btn: Button, text: String) -> void:
	var tag: Label = btn.get_node("Caption")
	tag.text = text
	btn.accessibility_name = text


func throw_label(state: int) -> void:
	if throw_mode == state:
		return
	throw_mode = state
	_change_name(fetch, ["Fetch", "Throw", "Recall"][mini(state, 2)])


func activity(text: String) -> void:
	var next := text if not text.is_empty() else WALK
	if prompt.text != next:
		prompt.text = next


func trail_label(found: int, total: int) -> void:
	trail.visible = total > 0
	if total == 0 or trail_count == Vector2i(found, total):
		return
	trail_count = Vector2i(found, total)
	stars.text = "%d / %d stars" % [found, total]
	_change_name(lead, "Again" if found == total else "Guide me")
	_change_icon(lead, "RotateCcw" if found == total else "Route")


func sync() -> void:
	builder.visible = not visiting
	walker.visible = visiting
	balance.text = str(coins)
	var plan := plot.plan()
	line.text = plan.title if plan else "My village"
	status.text = "Star Haven"
	if not safe_save:
		line.text = "Session only"
		line.add_theme_color_override("font_color", UI.GOLD)
	_change_name(mode, "Build" if visiting else "Visit")
	_change_icon(mode, "Hammer" if visiting else "Footprints")
	_change_icon(day, "Sun" if plot.dark else "Moon")
	_dark_button(undo, not plot.brushes.is_empty())
	_dark_button(redo, not plot.future.is_empty())
	wipe.theme_type_variation = &"VioletDeck" if erase else &"BlueDeck"
	lift.text = "Auto stack" if level < 0 else "Layer %d" % (level + 1)
	_dark_button(lower, level >= 0)
	_dark_button(raise, level < Plot.LEVELS - 1)
	turn_icon.rotation = turn * PI * .5
	var group := floori(choice / 6.)
	for i in 4:
		groups[i].theme_type_variation = &"VioletDeck" if group == i else &"BlueDeck"
	for i in 6:
		var index := i + group * 6
		var kind: String = Plot.KIT[index]
		var needed: int = Plot.MILESTONES.get(kind, 0)
		var active := choice == index and not erase
		var fill := Color("2264c6") if active else Color("152f70")
		var edge := UI.GOLD if active else Color("3c62a6")
		var button := pickers[i]
		button.add_theme_stylebox_override("normal", UI.shape(fill, edge, 23, 5 if active else 2, 3))
		button.add_theme_stylebox_override(
			"hover", UI.shape(fill.lightened(.13), edge.lightened(.19), 23, 4, 3)
		)
		button.add_theme_stylebox_override("pressed", UI.shape(fill.darkened(.16), UI.GOLD, 23, 4, 2))
		thumbnails[i].texture = book.selected(index, tone, turn) if active else book.tiles[index]
		thumbnails[i].modulate = Color(.62, .66, .83, .68) if needed > coins else WHITE
		captions[i].text = Plot.TITLES[index]
		captions[i].add_theme_color_override("font_color", UI.GOLD if active else WHITE)
		button.accessibility_name = Plot.TITLES[index]
		locks[i].visible = needed > coins
		prices[i].text = str(needed)
		var ink := Color(Plot.COLOURS[i])
		swatches[i].add_theme_stylebox_override(
			"panel", UI.shape(ink, WHITE if tone == i else Color("172858"), 26, 6 if tone == i else 2, 3)
		)
		chips[i].scale = Vector2.ONE * (1.09 if tone == i else .93)
	guide.visible = plan != null
	if plan:
		var todo := plan.missing(plot.cells)
		var present := 0
		for at in plan.targets:
			if not at in todo:
				present += 1
		progress.text = "Complete!" if todo.is_empty() else "%d / %d built" % [present, plan.targets.size()]
		helper.visible = not todo.is_empty()
		show_me.visible = not todo.is_empty()
		try_it.visible = todo.is_empty()
		if try_it.visible and UI.pad and not visiting and get_viewport().gui_get_focus_owner() == null:
			UI.focus(try_it)
	if visiting:
		tip.text = plan.play_prompt() if plan else "Tap a home to invite a friend."
		if plan and not plan.missing(plot.cells).is_empty():
			tip.text = "You can finish your build any time."
	elif erase:
		tip.text = "Tap a piece to lift it out."
	elif plan:
		tip.text = plan.finish if plan.missing(plot.cells).is_empty() else plan.goal
	elif level >= 0:
		tip.text = "Tap Layer to return to auto stack."
	elif Plot.KIT[choice] in Plot.HOUSES:
		tip.text = "Drag a home onto the island. Visit to invite a friend!"
	else:
		tip.text = "Drag a piece or tap a square. Drag on grass for a row."


func say(text: String, seconds := 2.8) -> void:
	if modal != "":
		return
	message.text = text
	current_notice = text
	lifetime = seconds
	toast.visible = true
	toast.position.y = 666. if visiting else 582.
	if visiting and plot.current in ["party", "dance"]:
		toast.position.y = 127.


func _process(dt: float) -> void:
	if lifetime > 0.:
		lifetime -= dt
		if lifetime <= 0.:
			toast.visible = false


func close() -> void:
	modal = ""
	UI.clear(popup)
	controls.show()
	if UI.pad:
		UI.focus(mode if visiting else tabs)


func _open(which: String) -> void:
	UI.clear(popup)
	modal = which
	toast.hide()
	controls.hide()
	UI.backdrop(popup, "garden", .82)
	UI.button(popup, Rect2(32, 29, 80, 74), "", action("close"), "ArrowLeft", "dark", 35, "Back")


func welcome(can_hear: bool) -> void:
	modal = "welcome"
	controls.hide()
	toast.hide()
	UI.backdrop(popup, "garden", 0.)
	UI.button(popup, Rect2(34, 32, 76, 72), "", action("home"), "House", "dark", 38, "Home")
	var tag := UI.panel(popup, Rect2(133, 32, 265, 74), Color("081745ea"), UI.LINE, 28, 2)
	UI.label(tag, Rect2(19, 0, 228, 74), "Star Haven", 37, WHITE, UI.TITLE)
	var box := UI.panel(popup, Rect2(71, 627, 1458, 218), Color("0c1e54fa"), Color("8acaff"), 40, 4)
	UI.art(box, Rect2(-37, -28, 238, 238), "pip")
	UI.panel(box, Rect2(38, 161, 101, 48), UI.GOLD, Color.TRANSPARENT, 22, 0)
	UI.label(box, Rect2(38, 161, 101, 48), "Pip", 32, UI.INK, UI.TITLE)
	UI.label(box, Rect2(215, 11, 889, 193), WELCOME, 37, WHITE, UI.BODY, LEFT, true)
	var start := UI.button(
		box, Rect2(1111, 62, 309, 87), "Let’s build", action("start"), "Hammer", "gold", 35
	)
	if can_hear:
		UI.button(popup, Rect2(1309, 32, 257, 72), "Listen again", action("listen"), "Volume2", "dark", 28)
	UI.focus(start)
	UI.arrive(box, 0., 45.)


func projects() -> void:
	_open("projects")
	book.projects(plot)
	plan_cards.clear()
	UI.label(popup, Rect2(195, 16, 1174, 77), "Building projects", 53, WHITE, UI.TITLE)
	UI.label(
		popup,
		Rect2(139, 91, 1291, 51),
		"Each project has its own island. Finish it to light a star at your dock.",
		28,
		UI.PALE,
		UI.BOLD
	)
	var village := UI.button(
		popup, Rect2(1300, 29, 267, 74), "My village", action("project", -1), "House", "gold", 29
	)
	var i := 0
	for plan in plot.plans.values():
		var card := UI.button(
			popup,
			Rect2(57 + (i % 4) * 376, 173 + floori(i / 4.) * 349, 356, 318),
			"",
			action("project", i),
			"",
			"clear",
			31,
			plan.title
		)
		card.tooltip_text = ""
		var complete: bool = plan.key in plot.earned
		var current: bool = plot.current == plan.key
		var border := UI.GOLD if complete else UI.MINT if current else UI.LINE
		card.add_theme_stylebox_override("normal", UI.shape(Color("0b2159ee"), border, 32, 3, 6))
		card.add_theme_stylebox_override("hover", UI.shape(Color("214797"), border, 32, 5, 5))
		UI.label(card, Rect2(16, 6, 324, 52), plan.title, 32, WHITE, UI.TITLE)
		UI.texture(card, Rect2(20, 54, 316, 169), book.plans[i], false)
		UI.label(card, Rect2(16, 211, 324, 56), plan.goal, 22, UI.PALE, UI.BODY, CENTRE, true)
		var label := "Visit again" if complete else "Continue" if plot.worlds.has(plan.key) else "Build"
		UI.icon(card, Rect2(55, 271, 33, 33), "BadgeCheck" if complete else "Hammer", border)
		UI.label(card, Rect2(94, 267, 185, 43), label, 25, border, UI.TITLE, LEFT)
		if not complete:
			UI.art(card, Rect2(225, 271, 33, 33), "spark")
			UI.label(card, Rect2(258, 267, 63, 43), "+10", 24, UI.GOLD, UI.TITLE)
		plan_cards.append(card)
		i += 1
	UI.focus(plan_cards[0] if not plot.plan() else village)


func choose_resident(cell: Vector3i, ids: Array[String]) -> void:
	guest_ids = ids
	guest_cards.clear()
	door = cell
	_open("house")
	book.people(ids)
	var rows := ceili(ids.size() / 5.)
	var height := 342. + rows * 163.
	if rows == 4:
		height = 850.
	var width := maxf(853., 118. + mini(5, ids.size()) * 223.)
	var base := UI.panel(
		popup, Rect2((1600. - width) * .5, (900. - height) * .5, width, height), NAVY, BORDER, 38
	)
	UI.label(base, Rect2(37, 13, width - 74., 72), "Who lives here?", 49, WHITE, UI.TITLE)
	var occupant := plot.who_lives_at(cell)
	var info := "Choose a friend. You can move them any time."
	if not occupant.is_empty():
		info = occupant.capitalize() + " lives here. You can choose someone else."
	UI.label(base, Rect2(22, 87, width - 44., 49), info, 27, UI.MINT, UI.BOLD)
	var spacing := 141. if rows == 4 else 166.
	var top := (height - spacing * rows) * .5 + 17.
	var first := 0
	for i in ids.size():
		var id := ids[i]
		var is_home := id == occupant
		if is_home:
			first = i
		var col := i % 5
		var row := floori(i / 5.)
		var count := mini(5, ids.size() - 5 * row)
		var x := (width - 223. * count) * .5 + col * 223. + 6.
		var card := UI.button(
			base,
			Rect2(x, top + spacing * row, 211, spacing - 11.),
			"",
			action("invite", i),
			"",
			"clear",
			25,
			id.capitalize()
		)
		var edge := UI.GOLD if is_home else UI.LINE
		var fill := Color("2a3975") if is_home else Color("152f70")
		card.tooltip_text = ""
		card.add_theme_stylebox_override("normal", UI.shape(fill, edge, 24, 4 if is_home else 2, 3))
		card.add_theme_stylebox_override("hover", UI.shape(fill.lightened(.151), edge, 24, 4, 4))
		UI.texture(card, Rect2(37, 0, 137, spacing - 49.), book.portraits[id], false)
		UI.label(
			card,
			Rect2(10, spacing - 56., 191, 41),
			id.capitalize(),
			27,
			UI.GOLD if is_home else WHITE,
			UI.TITLE
		)
		if plot.housed(id):
			UI.icon(card, Rect2(12, 9, 38, 38), "House", UI.GOLD if is_home else UI.MINT)
		guest_cards.append(card)
	resident_mode = UI.button(
		base,
		Rect2((width - 298.) * .5, height - 98., 298, 71),
		"Leave empty" if not occupant.is_empty() else "Maybe later",
		action("invite", -1),
		"House",
		"blue",
		30
	)
	UI.focus(guest_cards[first])


func help() -> void:
	_open("help")
	var base := UI.panel(popup, Rect2(255, 66, 1090, 765), NAVY, BORDER, 42)
	UI.card(base, Rect2(0, 0, 1090, 243), "garden", UI.LINE, 41, .75)
	UI.label(base, Rect2(50, 119, 990, 78), "Your island, Captain Lucian", 49, WHITE, UI.TITLE)
	UI.label(
		base,
		Rect2(54, 199, 982, 49),
		"Give Pip and Bit a place to play between adventures.",
		28,
		UI.MINT,
		UI.BOLD
	)
	var rows := [
		["Blocks", "Drag a piece or tap a square. Tap a brick to stack. Drag on grass for a row."],
		["ArrowUpFromDot", "Use + under Auto stack to choose a layer. Build a bridge in the air!"],
		["RotateCcw", "Undo and Redo work even after a visit. Erase lifts out a single piece."],
		["Sparkles", "More sparks unlock extra toys. You never spend them here."],
		["Footprints", "Visit to run, jump or play fetch. Tap a home to choose who lives there."],
		["Keyboard", "WASD moves. Space builds or jumps. Q and E turn the view. R turns a piece. B dances."],
	]
	if controller:
		rows[5][1] = "Left stick moves. Press it to jump. X builds or plays. Y undoes or fetches."
	for i in rows.size():
		UI.icon(base, Rect2(48, 267 + 63 * i, 42, 42), rows[i][0], UI.GOLD)
		UI.label(base, Rect2(111, 256 + 63 * i, 930, 64), rows[i][1], 26, WHITE, UI.BODY, LEFT, true)
	var go := UI.button(base, Rect2(369, 657, 352, 74), "Let’s play", action("close"), "Play", "gold", 35)
	UI.focus(go)
