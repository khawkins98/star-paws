extends Control

## Dress Pip and make a pixel patch. Put each finished edit straight into
## the captain's local save. Fitting a later hat never replaces a saved one.
signal changed(outfit: Dictionary)
signal back
signal sound(key: String)
const UI := preload("res://ui/kit.gd")
const Outfit := preload("res://locker/wardrobe.gd")
const Booth := preload("res://locker/booth.gd")
const Pad := preload("res://locker/pad.gd")
const NIGHT := Color("0c184ff5")
var suit: Outfit
var preview := Booth.new()
var hints: Label
var sheet: Control
var drawer: Control
var hats: Array[Button] = []
var chips: Array[Button] = []
var inks: Array[Button] = []
var slots: Array[Button] = []
var tab_outfit: Button
var tab_patch: Button
var undo: Button
var redo: Button
var pair: Button
var count: Label
var pad: Pad
var editing := false
var reduced := false
var look := 0
var can_save := true


func setup(profile: Dictionary, sparks: int, less: bool, can_write: bool) -> void:
	reduced = less
	can_save = can_write
	suit = Outfit.new(profile, sparks)
	look = suit.hat
	UI.backdrop(self, "locker", .15)
	add_child(preview)
	preview.setup(self, less)
	preview.wear(suit, look)
	UI.button(self, Rect2(34, 30, 193, 70), "Back", leave, "ArrowLeft", "dark", 32)
	var title := UI.panel(self, Rect2(267, 30, 333, 70), NIGHT, UI.LINE, 28)
	UI.label(title, Rect2(13, 0, 307, 70), "Pip’s locker", 40, Color.WHITE, UI.TITLE)
	var purse := UI.panel(self, Rect2(640, 30, 159, 70), NIGHT, UI.LINE, 30)
	UI.art(purse, Rect2(10, 11, 45, 46), "spark")
	UI.label(purse, Rect2(60, 0, 92, 70), str(sparks), 29, UI.GOLD, UI.TITLE)
	UI.button(
		self, Rect2(79, 380, 78, 78), "", preview.turn_by.bind(-1), "ChevronLeft", "dark", 37, "Turn left"
	)
	UI.button(
		self, Rect2(691, 380, 78, 78), "", preview.turn_by.bind(1), "ChevronRight", "dark", 37, "Turn right"
	)
	UI.button(self, Rect2(71, 668, 201, 72), "Pose", _pose, "Sparkles", "violet", 29)
	var note := UI.panel(self, Rect2(41, 769, 765, 98), NIGHT, UI.LINE, 26)
	UI.art(note, Rect2(6, -6, 107, 105), "bit")
	hints = UI.label(note, Rect2(129, 6, 608, 86), "", 27, UI.PALE, UI.BOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	tab_outfit = UI.button(self, Rect2(849, 30, 337, 72), "Dress up", _dress, "Crown", "mint", 34)
	tab_patch = UI.button(self, Rect2(1214, 30, 337, 72), "Draw a badge", _patch, "Paintbrush", "blue", 33)
	_drawers()
	_studio()
	_dress()


func _pose() -> void:
	preview.perform()
	sound.emit("jump")


func _drawers() -> void:
	sheet = UI.panel(self, Rect2(834, 125, 735, 742), NIGHT, UI.LINE, 33)
	UI.label(sheet, Rect2(28, 16, 679, 58), "Try a hat", 36, Color.WHITE, UI.TITLE)
	for i in Outfit.HATS.size():
		var own: bool = suit.sparks >= Outfit.EARN[i]
		var label: String = Outfit.HATS[i]
		var more := "  •  %d sparks" % Outfit.EARN[i] if not own else ""
		var btn := UI.button(
			sheet,
			Rect2(26 + (i % 3) * 231, 85 + floori(i / 3.) * 125, 218, 112),
			"",
			_try.bind(i),
			"",
			"blue",
			29,
			label + more
		)
		btn.tooltip_text = ""
		hats.append(btn)
		UI.texture(btn, Rect2(3, 8, 105, 98), preview.thumb(i), false)
		var caption := UI.label(
			btn,
			Rect2(106, 4 if own else 7, 98, 104 if own else 61),
			label,
			25,
			Color.WHITE,
			UI.TITLE,
			HORIZONTAL_ALIGNMENT_LEFT,
			true
		)
		caption.name = "Hat"
		if not own:
			UI.art(btn, Rect2(105, 70, 30, 29), "spark")
			UI.label(
				btn,
				Rect2(138, 68, 67, 34),
				str(Outfit.EARN[i]),
				24,
				UI.GOLD,
				UI.BOLD,
				HORIZONTAL_ALIGNMENT_LEFT
			)
	UI.label(sheet, Rect2(36, 585, 642, 46), "Suit colour", 32, UI.MINT, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT)
	for i in Outfit.SUITS.size():
		chips.append(
			_chip(sheet, Rect2(27 + i * 86, 645, 76, 71), Outfit.SUITS[i], Outfit.SHADES[i], _paint.bind(i))
		)


func _chip(parent: Control, rect: Rect2, ink: int, title: String, action: Callable) -> Button:
	var btn := UI.button(parent, rect, "", action, "", "dark", 32, title)
	var colour := Outfit.ink(ink)
	var box := UI.panel(
		btn, Rect2(Vector2(11, 10), rect.size - Vector2(22, 20)), colour, colour.lightened(.31), 15, 3
	)
	var icon := UI.icon(
		btn,
		Rect2((rect.size - Vector2(37, 37)) * .5, Vector2(37, 37)),
		"Check",
		UI.INK if colour.get_luminance() > .47 else Color.WHITE
	)
	icon.name = "Tick"
	box.name = "Colour"
	return btn


func _studio() -> void:
	drawer = UI.panel(self, Rect2(834, 125, 735, 742), NIGHT, UI.LINE, 33)
	for i in Outfit.SLOTS:
		slots.append(
			UI.button(
				drawer, Rect2(25 + i * 231, 22, 218, 59), "Badge %d" % (i + 1), _slot.bind(i), "", "blue", 29
			)
		)
	pad = Pad.new()
	UI.mount(drawer, pad, Rect2(24, 104, Pad.WIDTH, Pad.WIDTH))
	pad.setup(suit)
	pad.painted.connect(_changed)
	pad.preview.connect(_number)
	for i in Outfit.DYES.size():
		var rect := Rect2(482 + (i % 3) * 79, 107 + floori(i / 3.) * 78, 70, 68)
		if i == 0:
			inks.append(UI.button(drawer, rect, "", _pen.bind(i), "Eraser", "blue", 34, "Eraser"))
		else:
			inks.append(_chip(drawer, rect, Outfit.DYES[i], Outfit.PENS[i], _pen.bind(i)))
	pair = UI.button(drawer, Rect2(482, 354, 224, 61), "Mirror", _pair, "FlipHorizontal", "blue", 28)
	undo = UI.button(drawer, Rect2(482, 429, 105, 59), "", _step.bind(true), "RotateCcw", "blue", 34, "Undo")
	redo = UI.button(drawer, Rect2(601, 429, 105, 59), "", _step.bind(false), "RotateCcw", "blue", 34, "Redo")
	redo.get_child(0).flip_h = true
	count = UI.label(drawer, Rect2(473, 500, 244, 44), "", 25, UI.PALE, UI.BOLD)
	UI.label(
		drawer,
		Rect2(26, 555, 433, 59),
		"Start with a stamp",
		30,
		UI.MINT,
		UI.TITLE,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	UI.button(drawer, Rect2(482, 554, 224, 59), "Clear", _stamp.bind(-1), "Eraser", "dark", 28)
	for i in Outfit.STAMPS.size():
		var label: String = Outfit.STAMPS[i][0]
		var btn := UI.button(
			drawer, Rect2(26 + i * 115, 636, 104, 81), "", _stamp.bind(i), "", "blue", 29, label
		)
		var sample := Image.create(9, 9, false, Image.FORMAT_RGBA8)
		for y in 9:
			for x in 9:
				var p: int = int(Outfit.STAMPS[i][1 + y][x])
				if p:
					sample.set_pixel(x, y, Outfit.ink(Outfit.DYES[p]))
		var mini := UI.texture(btn, Rect2(21, 8, 62, 62), ImageTexture.create_from_image(sample), false)
		mini.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _tabs() -> void:
	tab_outfit.theme_type_variation = &"BlueDeck" if editing else &"MintDeck"
	tab_patch.theme_type_variation = &"MintDeck" if editing else &"BlueDeck"
	for btn: Button in [tab_outfit, tab_patch]:
		var ink := UI.INK if btn.theme_type_variation == &"MintDeck" else Color.WHITE
		btn.get_node("Caption").add_theme_color_override("font_color", ink)
		btn.get_child(0).modulate = ink
	sheet.visible = not editing
	drawer.visible = editing


func _say(words: String) -> void:
	hints.text = words if can_save else "Saving is unavailable. Try on anything here."


func _dress() -> void:
	pad.finish()
	editing = false
	_tabs()
	preview.face()
	_refresh()
	UI.focus(hats[look])


func _refresh() -> void:
	var own := look == suit.hat
	for i in hats.size():
		var b := hats[i]
		var tint := UI.INK if own and i == look else Color.WHITE
		b.theme_type_variation = (
			&"MintDeck" if own and i == look else (&"VioletDeck" if i == look else &"BlueDeck")
		)
		b.get_node("Hat").add_theme_color_override("font_color", tint)
	for i in chips.size():
		_tick(chips[i], i == suit.tone)
	if own:
		_say("Outfit saved. Turn Pip or try a pose. Earn sparks to get more hats!")
	else:
		var rest: int = Outfit.EARN[look] - suit.sparks
		var amount := "1 more spark" if rest == 1 else "%d more sparks" % rest
		_say("Trying on %s. Earn %s to keep it. Your outfit is safe." % [Outfit.HATS[look], amount])


func _try(id: int) -> void:
	look = id
	if suit.sparks >= Outfit.EARN[look]:
		suit.hat = look
		changed.emit(suit.save())
		sound.emit("place")
	preview.wear(suit, look)
	preview.face()
	_refresh()


func _paint(id: int) -> void:
	suit.tone = id
	changed.emit(suit.save())
	preview.wear(suit, look)
	_refresh()


func _patch() -> void:
	editing = true
	if look != suit.hat:
		look = suit.hat
		preview.wear(suit, look)
	_tabs()
	preview.face(true)
	_update()
	UI.focus(pad)
	_say("Pick a colour and draw. This badge goes on Pip’s pack and your ship.")


func _slot(id: int) -> void:
	pad.finish()
	suit.page = id
	_changed()
	_say("Badge %d is ready to wear. The other designs stay here." % (id + 1))


func _tick(btn: Button, selected: bool) -> void:
	btn.theme_type_variation = &"GoldDeck" if selected else &"BlueDeck"
	btn.get_node("Tick").visible = selected


func _update() -> void:
	for i in slots.size():
		slots[i].theme_type_variation = &"MintDeck" if i == suit.page else &"BlueDeck"
		slots[i].get_node("Caption").add_theme_color_override(
			"font_color", UI.INK if i == suit.page else Color.WHITE
		)
	for i in inks.size():
		if i:
			_tick(inks[i], i == suit.pens)
		else:
			inks[i].theme_type_variation = &"VioletDeck" if suit.pens == 0 else &"BlueDeck"
	pair.theme_type_variation = &"MintDeck" if suit.paired else &"BlueDeck"
	pair.get_node("Caption").add_theme_color_override("font_color", UI.INK if suit.paired else Color.WHITE)
	pair.get_child(0).modulate = UI.INK if suit.paired else Color.WHITE
	undo.disabled = suit.past[suit.page].is_empty()
	redo.disabled = suit.future[suit.page].is_empty()
	pad.queue_redraw()
	_number()


func _number() -> void:
	count.text = "%d of 81 filled" % (81 - suit.cells.count("0"))


func _pen(id: int) -> void:
	suit.pens = id
	_update()
	_say("Tap or drag across squares. Undo takes back one stroke.")


func _pair() -> void:
	suit.paired = not suit.paired
	changed.emit(suit.save())
	_update()
	_say(
		(
			"One tap paints both sides. What happens on the middle line?"
			if suit.paired
			else "Mirror off. Every square is yours to change."
		)
	)


func _stamp(id: int) -> void:
	suit.stamp(id)
	_changed()
	if id < 0:
		_say("A blank badge shows Pip’s usual paw. Undo brings your last design back.")


func _step(backward: bool) -> void:
	suit.history(backward)
	_changed()
	if UI.pad and (undo if backward else redo).disabled:
		UI.focus(pad)


func _changed() -> void:
	changed.emit(suit.save())
	preview.wear(suit, look)
	_update()
	sound.emit("place")
	_say("Saved on your ship and Pip’s pack. Pick another badge to start a new design.")


func leave() -> void:
	pad.finish()
	back.emit()
