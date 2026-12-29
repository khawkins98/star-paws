extends Control

## A build is edited in its own fleet slot. The wing puzzle uses a separate
## scratch board, then adds a ship without switching the pilot's selection.
signal changed(field: String, value: Variant)
signal back
signal test_flight
signal sound(kind: String)

const UI = preload("res://ui/kit.gd")
const Blueprint = preload("res://hangar/blueprint.gd")
const Block = preload("res://hangar/block.gd")
const Preview = preload("res://hangar/preview.gd")
const Fleet = preload("res://hangar/fleet.gd")
const Shelf = preload("res://hangar/shelf.gd")
const TOOLS := ["Erase", "Paint", "Pearl", "Ice", "Gold"]
const GRID := Vector2(884, 236)
const STEP := 74

var plan: Blueprint
var fleet: Fleet
var shelf := Shelf.new()
var _can_save := true
var _puzzle_paint := 0
var _prize := -1
var _board_view: Control
var _save_note: Label
var _win_note: Label
var _fleet_tab: Button
var paint: int
var sparks: int
var paints: Array
var preview := Preview.new()
var cells: Array[Button] = []
var glyphs: Array[Block] = []
var chips: Array[Button] = []
var brushes: Array[Button] = []
var _build: Control
var _repair: Control
var _wins: Control
var _help: Control
var _status: Label
var _count: Label
var _paint_note: Label
var _paint_title: Label
var _guide: Label
var _note: Label
var _tip: Label
var _puzzle_title: Label
var _build_tab: Button
var _wing_tab: Button
var _original: Button
var _custom: Button
var _mirror: Button
var _undo: Button
var _redo: Button
var _use: Button
var _test: Button
var _colored: Block
var _hovered := -1


func configure(config: Dictionary) -> void:
	plan = Blueprint.new(config)
	sparks = maxi(0, int(config.get("sparks", 0)))
	paints = config.get("paints", [])
	if paints.is_empty():
		paints = [{"name": "Solar orange", "cost": 0, "color": "#ff741b"}]
	paint = clampi(int(config.get("paint", 0)), 0, paints.size() - 1)
	if sparks < int(paints[paint].cost):
		paint = 0
	_can_save = config.get("can_save", true)
	fleet = Fleet.new(config.get("fleet", {}), plan, paint, paints, sparks)
	paint = _equipped_paint()
	preview.reduced = config.get("reduced", false)
	preview.outfit = config.get("outfit", {})


func _ready() -> void:
	if not plan:
		configure({})
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UI.panel(self, UI.SCREEN, Color("060d2a"), Color.TRANSPARENT, 0, 0)
	UI.art(self, Rect2(-394, 0, 1600, 900), "hangar", true)
	UI.art(self, Rect2(1206, 0, 1600, 900), "hangar", true).flip_h = true
	UI.panel(self, Rect2(810, 29, 758, 840), Color("0b1c50fc"), Color("769beb"), 34)
	_stage()
	_paint_deck()
	_build = UI.view(self)
	_repair = UI.view(self)
	_tools()
	_puzzles()
	_board_view = UI.view(self)
	_board()
	UI.mount(self, shelf, UI.SCREEN)
	shelf.hide()
	shelf.create.connect(_create)
	shelf.select.connect(_choose)
	shelf.puzzle.connect(_mode.bind(true))
	_refresh()
	UI.focus(_custom if plan.ship.is_empty() else _test)


func _stage() -> void:
	UI.button(self, Rect2(33, 30, 154, 66), "Back", func() -> void: back.emit(), "ArrowLeft", "dark", 29)
	UI.label(self, Rect2(196, 18, 390, 82), "Ship hangar", 54, Color.WHITE, UI.TITLE)
	UI.panel(self, Rect2(601, 31, 177, 62), UI.NAVY, UI.LINE, 31)
	UI.art(self, Rect2(611, 34, 60, 55), "spark")
	_count = UI.label(self, Rect2(665, 30, 99, 59), "", 34, UI.GOLD, UI.TITLE)
	preview.size = Vector2(745, 430)
	UI.mount(self, preview, Rect2(36, 145, 745, 430))
	preview.hit.connect(_place)
	preview.pointing.connect(_hover)
	UI.button(self, Rect2(39, 323, 73, 73), "", preview.turn.bind(-1), "ChevronLeft", "dark", 40, "Turn left")
	UI.button(
		self, Rect2(699, 323, 73, 73), "", preview.turn.bind(1), "ChevronRight", "dark", 40, "Turn right"
	)


func _paint_deck() -> void:
	UI.panel(self, Rect2(33, 645, 745, 224), Color("0d1d50f9"), UI.LINE, 31)
	UI.icon(self, Rect2(54, 660, 38, 38), "Palette", UI.MINT)
	_paint_title = UI.label(
		self, Rect2(103, 651, 257, 54), "", 29, Color.WHITE, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT
	)
	_paint_note = UI.label(
		self, Rect2(367, 651, 379, 54), "", 24, UI.PALE, UI.BOLD, HORIZONTAL_ALIGNMENT_RIGHT
	)
	for i in paints.size():
		var card := UI.button(
			self, Rect2(53 + i * 142, 715, 134, 131), "", _color.bind(i), "", "dark", 26, paints[i].name
		)
		var drop := Block.new()
		drop.palette = true
		drop.ink = Color.from_string(paints[i].color, Color.ORANGE)
		UI.mount(card, drop, Rect2(36, 7, 62, 62))
		UI.label(card, Rect2(8, 68, 118, 29), paints[i].name, 20, Color.WHITE, UI.BOLD)
		var row := UI.view(card)
		row.name = "Cost"
		UI.icon(row, Rect2(37, 100, 21, 21), "LockKeyhole", UI.GOLD)
		UI.label(row, Rect2(60, 94, 42, 30), str(int(paints[i].cost)), 22, UI.GOLD, UI.BOLD)
		var check := UI.icon(card, Rect2(53, 96, 28, 28), "Check", UI.MINT)
		check.name = "Check"
		chips.append(card)


func _tools() -> void:
	_build_tab = UI.button(self, Rect2(837, 52, 203, 69), "Build", _mode.bind(false), "Blocks", "blue", 30)
	_wing_tab = UI.button(
		self, Rect2(1053, 52, 253, 69), "Wing puzzle", _mode.bind(true), "Puzzle", "dark", 29
	)
	_fleet_tab = UI.button(self, Rect2(1319, 52, 220, 69), "My fleet", _open_fleet, "Rocket", "dark", 29)
	_guide = UI.label(self, Rect2(840, 132, 697, 61), "", 29, Color.WHITE, UI.BOLD)
	_original = UI.button(
		_build, Rect2(175, 119, 215, 59), "Classic", _equip.bind(false), "Rocket", "dark", 26
	)
	_custom = UI.button(
		_build, Rect2(402, 119, 245, 59), "Custom ship", _equip.bind(true), "ToyBrick", "dark", 26
	)
	_test = UI.button(
		self,
		Rect2(228, 543, 354, 77),
		"Test flight",
		func() -> void: test_flight.emit(),
		"Rocket",
		"gold",
		36
	)
	for i in 5:
		var code := (i + 1) % 5
		var cell := UI.button(
			_build, Rect2(1430, 232 + i * 89, 105, 78), "", _brush.bind(code), "", "dark", 26, TOOLS[code]
		)
		if code:
			var glyph := Block.new()
			glyph.code = code
			UI.mount(cell, glyph, Rect2(31, 6, 43, 43))
			if code == 1:
				_colored = glyph
		else:
			UI.icon(cell, Rect2(32, 8, 42, 39), "Eraser")
		UI.label(cell, Rect2(4, 47, 97, 28), TOOLS[code], 21, Color.WHITE, UI.BOLD)
		brushes.append(cell)
	_mirror = UI.button(
		_build, Rect2(842, 704, 207, 67), "Mirror off", _toggle, "FlipHorizontal", "violet", 24
	)
	_undo = UI.button(_build, Rect2(1062, 704, 150, 67), "Undo", _travel.bind(true), "RotateCcw", "blue", 24)
	_redo = UI.button(_build, Rect2(1224, 704, 152, 67), "Redo", _travel.bind(false), "RefreshCw", "blue", 24)
	UI.button(_build, Rect2(1388, 704, 148, 67), "Clear", _clear, "Eraser", "dark", 24)
	_status = UI.label(_build, Rect2(841, 778, 692, 42), "", 24, UI.PALE, UI.BOLD)
	_save_note = UI.label(
		_build, Rect2(841, 813, 692, 42), "", 24, UI.MINT if _can_save else UI.GOLD, UI.BOLD
	)


func _puzzles() -> void:
	UI.panel(_repair, Rect2(162, 119, 491, 62), UI.NAVY, UI.LINE, 27)
	_puzzle_title = UI.label(_repair, Rect2(175, 119, 466, 62), "", 29, UI.GOLD, UI.TITLE)
	UI.art(_repair, Rect2(1406, 252, 159, 165), "bit")
	_note = UI.label(
		_repair, Rect2(1402, 403, 157, 117), "", 27, UI.MINT, UI.BOLD, HORIZONTAL_ALIGNMENT_CENTER, true
	)
	_help = UI.view(_repair)
	UI.button(_help, Rect2(200, 543, 411, 77), "Show a pair", _hint, "Lightbulb", "blue", 34)
	UI.panel(_help, Rect2(844, 703, 687, 132), Color("182f6c"), Color("3659a6"), 25)
	_tip = UI.label(
		_help, Rect2(862, 706, 649, 124), "", 26, UI.PALE, UI.BOLD, HORIZONTAL_ALIGNMENT_CENTER, true
	)
	_wins = UI.view(_repair)
	UI.panel(_wins, Rect2(98, 546, 614, 69), Color("0d305efb"), UI.MINT, 34)
	UI.label(_wins, Rect2(105, 547, 599, 68), "Wings matched! You earned 5 sparks.", 28, UI.MINT, UI.TITLE)
	_win_note = UI.label(_wins, Rect2(841, 690, 693, 59), "", 26, UI.MINT if _can_save else UI.GOLD, UI.BOLD)
	_use = UI.button(_wins, Rect2(842, 753, 329, 76), "Equip ship", _use_repair, "Rocket", "gold", 30)
	UI.button(_wins, Rect2(1188, 753, 345, 76), "Next puzzle", _next, "ArrowRight", "blue", 29)


func _board() -> void:
	UI.panel(_board_view, Rect2(871, 222, 535, 462), Color("061338"), Color("315294"), 19, 2)
	for x in 7:
		var mid := x == 3
		UI.label(
			_board_view,
			Rect2(GRID.x + x * STEP, 182, 64, 40),
			str(x + 1),
			23,
			UI.GOLD if mid else UI.PALE,
			UI.BOLD
		)
	for y in 6:
		UI.label(_board_view, Rect2(824, GRID.y + y * STEP, 48, 64), str(y + 1), 23, UI.PALE, UI.BOLD)
	for i in 42:
		var p := GRID + Vector2(i % 7, floori(i / 7.0)) * STEP
		var button := UI.button(_board_view, Rect2(p, Vector2(64, 64)), "", _place.bind(i), "", "clear", 21)
		var glyph := Block.new()
		if Blueprint.fixed(i):
			button.focus_mode = Control.FOCUS_NONE
			button.mouse_filter = Control.MOUSE_FILTER_IGNORE
			glyph.socket = i
		else:
			button.mouse_entered.connect(_hover.bind(i))
			button.mouse_exited.connect(_hover.bind(-1))
			button.focus_entered.connect(_hover.bind(i))
			button.focus_exited.connect(_hover.bind(-1))
		UI.mount(button, glyph, Rect2(0, 0, 64, 64))
		cells.append(button)
		glyphs.append(glyph)
	for i in 42:
		if Blueprint.fixed(i):
			continue
		var button := cells[i]
		var col := i % 7
		for side: int in [-1, 1]:
			var next := i + side
			while next >= 0 and next < 42 and floori(next / 7.0) == floori(i / 7.0) and Blueprint.fixed(next):
				next += side
			if next >= 0 and next < 42 and floori(next / 7.0) == floori(i / 7.0):
				if side < 0:
					button.focus_neighbor_left = button.get_path_to(cells[next])
				else:
					button.focus_neighbor_right = button.get_path_to(cells[next])
		if i >= 7:
			button.focus_neighbor_top = button.get_path_to(cells[i - 7])
		if i < 35 and not Blueprint.fixed(i + 7):
			button.focus_neighbor_bottom = button.get_path_to(cells[i + 7])
		if col == 6:
			button.focus_neighbor_right = button.get_path_to(brushes[mini(4, floori(i / 7.0))])


func _pick(button: Button, selected: bool) -> void:
	button.theme_type_variation = &"VioletDeck" if selected else &"DarkDeck"


func _refresh() -> void:
	_build.visible = not plan.puzzle and not shelf.visible
	_test.visible = not plan.puzzle
	_board_view.visible = not shelf.visible
	_repair.visible = plan.puzzle
	_help.visible = not plan.gaps.is_empty()
	_wins.visible = plan.gaps.is_empty()
	_count.text = str(sparks)
	_pick(_build_tab, _build.visible)
	_pick(_fleet_tab, shelf.visible)
	var title := fleet.title(fleet.active)
	_custom.get_node("Caption").text = title
	_custom.accessibility_name = title
	var current := "Classic" if plan.ship.is_empty() else title
	_paint_title.text = "Paint  •  " + (Blueprint.NAMES[plan.pattern] if plan.puzzle else current)
	_save_note.text = (
		title + " saves automatically in My fleet." if _can_save else "Ships stay for this visit only."
	)
	_pick(_wing_tab, plan.puzzle)
	_pick(_original, plan.ship.is_empty())
	_pick(_custom, not plan.ship.is_empty())
	_pick(_mirror, plan.paired)
	_mirror.get_node("Caption").text = "Mirror on" if plan.paired else "Mirror off"
	_status.text = (
		"Mirror adds a matching block on the other wing."
		if plan.paired
		else "Mirror is off. Try a different shape on each wing."
	)
	_undo.disabled = plan.undo.is_empty()
	_redo.disabled = plan.redo.is_empty()
	_undo.modulate = Color("849dc9") if _undo.disabled else Color.WHITE
	_redo.modulate = Color("849dc9") if _redo.disabled else Color.WHITE
	for i in brushes.size():
		_pick(brushes[i], (i + 1) % 5 == plan.brush)
	if plan.puzzle:
		var n := plan.gaps.size()
		var total: int = Blueprint.MISSING[plan.pattern].size()
		_puzzle_title.text = "%s   •   %d of %d fitted" % [Blueprint.NAMES[plan.pattern], total - n, total]
		_guide.text = "Bit needs matching wings. Tap the gaps on the right."
		_note.text = "Right wing" if n else "All set!"
		if not n:
			_guide.text = (
				fleet.title(_prize)
				+ (" saved to My fleet!" if _can_save else " joined My fleet for this visit!")
			)
			_win_note.text = "Equip this ship to fly it. Your other ships stay safe."
	elif shelf.visible:
		_guide.text = "Choose a ship to fly and edit. You keep them all."
	elif plan.ship.is_empty():
		_guide.text = (
			"Tap a square to switch to a block ship."
			if plan.brush
			else "Tap a block to switch ships and erase that block."
		)
		_save_note.text = (
			"Tap Classic to switch back. "
			+ ("Your blocks save as %s." % title if _can_save else "Ships stay for this visit only.")
		)
	else:
		_guide.text = (
			"Tap the ship or a square to fit a block." if plan.brush else "Tap a block to remove it."
		)
	_paint_note.text = (
		"Collect sparks to unlock colours." if sparks < int(paints.back().cost) else "All colours unlocked!"
	)
	for i in chips.size():
		var locked := sparks < int(paints[i].cost)
		chips[i].get_node("Cost").visible = locked
		chips[i].get_node("Check").visible = i == paint
		chips[i].theme_type_variation = &"BlueDeck" if i == paint else &"DimDeck" if locked else &"DarkDeck"
		chips[i].accessibility_description = (
			"Unlock at %d sparks" % int(paints[i].cost) if locked else "Available"
		)
	var block_paint: int = paint if plan.puzzle else fleet.ships[fleet.active].paint
	_colored.ink = Color.from_string(paints[block_paint].color, Color.ORANGE)
	_colored.queue_redraw()
	_refresh_grid()
	preview.present(plan.preview(), paint, plan.puzzle)


func _hover(index: int) -> void:
	if index == _hovered or shelf.visible:
		return
	_hovered = index
	_refresh_grid()


func _refresh_grid() -> void:
	if shelf.visible:
		preview.indicate(-1, false)
		return
	var hinting := plan.puzzle and plan.hint >= 0
	var mark := plan.hint if hinting else _hovered
	preview.indicate(mark, hinting or (plan.paired and not plan.puzzle))
	var layout := plan.active()
	for i in cells.size():
		var glyph := glyphs[i]
		var value := int(layout[i])
		var counterpart := _hovered >= 0 and i == Blueprint.twin(_hovered) and plan.paired and not plan.puzzle
		glyph.code = value
		glyph.ink = _colored.ink
		glyph.paired = counterpart or i == _hovered
		glyph.glint = plan.puzzle and plan.hint >= 0 and i in [plan.hint, Blueprint.twin(plan.hint)]
		glyph.queue_redraw()
		var name_part: String = TOOLS[value] if value else "empty"
		if Blueprint.fixed(i):
			name_part = "fixed"
		cells[i].accessibility_name = "Row %d, column %d, %s" % [floori(i / 7.0) + 1, i % 7 + 1, name_part]


func _color(index: int) -> void:
	var remaining := int(paints[index].cost) - sparks
	if remaining > 0:
		_paint_note.text = (
			"%d more %s for %s." % [remaining, "spark" if remaining == 1 else "sparks", paints[index].name]
		)
		return
	if index == paint:
		_refresh()
		return
	paint = index
	if plan.puzzle:
		_puzzle_paint = paint
		if _prize >= 0:
			fleet.ships[_prize].paint = paint
			if _prize == fleet.active and not plan.ship.is_empty():
				changed.emit("paint", paint)
			changed.emit("fleet", fleet.snapshot())
	else:
		if plan.ship.is_empty():
			fleet.classic_paint = paint
		else:
			fleet.ships[fleet.active].paint = paint
		changed.emit("paint", paint)
		changed.emit("fleet", fleet.snapshot())
		if shelf.visible:
			shelf.update_paint()
	_refresh()


func _equipped_paint() -> int:
	return fleet.classic_paint if plan.ship.is_empty() else fleet.ships[fleet.active].paint


func _leave_puzzle() -> void:
	if plan.puzzle and plan.gaps.is_empty():
		plan.pattern = -1
		_prize = -1
	plan.puzzle = false
	paint = _equipped_paint()


func _open_fleet() -> void:
	_leave_puzzle()
	_hovered = -1
	shelf.open(fleet, plan.ship.is_empty(), _can_save)
	_refresh()


func _create(copy: bool) -> void:
	var layout := plan.draft if copy else Blueprint.CHASSIS
	var shade: int = fleet.ships[fleet.active].paint if copy else paint
	_choose(fleet.add(layout, shade))
	_status.text = (
		"Here’s your copy. The original is safe." if copy else "New ship ready! Tap a square to add a block."
	)
	UI.focus(cells[18])


func _choose(index: int) -> void:
	shelf.close()
	_leave_puzzle()
	if fleet.active != index:
		fleet.active = index
		plan.select(fleet.ships[index].layout)
	else:
		plan.ship = plan.draft
	_save()
	_status.text = "You’re flying " + fleet.title(index) + ". Your other ships are in My fleet."
	UI.focus(_test)


func _mode(puzzle: bool) -> void:
	shelf.close()
	_hovered = -1
	if puzzle:
		plan.puzzle = true
		if plan.pattern < 0:
			_next()
			return
		paint = _puzzle_paint
	else:
		_leave_puzzle()
	_refresh()


func _next() -> void:
	plan.new_puzzle()
	_prize = -1
	_puzzle_paint = paint
	var row := floori(plan.gaps[0] / 7.0) + 1
	_tip.text = "Start in row %d. Count from the middle on each side. Which block needs a twin?" % row
	if plan.pattern == 0:
		_tip.text = "The white pair in row 2 is complete. In row 5, tap the bright gap one square right of the middle."
	elif plan.pattern == 1:
		_tip.text = "The ice blocks in row 2 already match. Find a missing twin in row 4."
	_refresh()
	UI.focus(cells[plan.gaps[0]])


func _hint() -> void:
	if plan.gaps.is_empty():
		return
	var index := plan.gaps[0]
	plan.hint = index
	var steps := index % 7 - 3
	_tip.text = (
		"Row %d. Count %d %s from the middle on each side. Tap the bright empty square."
		% [floori(index / 7.0) + 1, steps, "square" if steps == 1 else "squares"]
	)
	_refresh_grid()
	UI.focus(cells[index])


func _equip(blocks: bool) -> void:
	if blocks != plan.ship.is_empty():
		return
	plan.ship = plan.draft if blocks else ""
	_save()


func _brush(code: int) -> void:
	plan.brush = code
	_refresh()


func _toggle() -> void:
	plan.paired = not plan.paired
	_refresh()


func _save() -> void:
	fleet.ships[fleet.active].layout = plan.draft
	paint = _equipped_paint()
	changed.emit("fleet", fleet.snapshot())
	changed.emit("paint", paint)
	changed.emit("draft", plan.draft)
	changed.emit("ship", plan.ship)
	_refresh()


func _clear() -> void:
	if plan.clear():
		sound.emit("clear")
		_save()
		_status.text = "Wings cleared. Undo brings them back."


func _travel(backward: bool) -> void:
	if plan.travel(backward):
		_save()
		if backward and _undo.disabled:
			UI.focus(_redo)
		elif not backward and _redo.disabled:
			UI.focus(_undo)


func _place(index: int) -> void:
	if shelf.visible:
		return
	var from_classic := plan.ship.is_empty()
	if plan.puzzle:
		_repair_block(index)
	elif plan.place(index):
		sound.emit("place" if plan.brush > 0 else "clear")
		_save()
		if from_classic:
			_status.text = "Now flying %s. Tap Classic to switch back." % fleet.title(fleet.active)
		preview.celebrate(index)


func _repair_block(index: int) -> void:
	if not plan.puzzle or plan.gaps.is_empty():
		return
	if not plan.fit(index):
		var other := Blueprint.twin(index)
		if plan.gaps.has(other):
			plan.hint = other
			_tip.text = "Good spot! Keep this block and tap its twin on the right wing."
			_refresh_grid()
		else:
			if plan.hint >= 0:
				plan.hint = plan.gaps[0]
				_refresh_grid()
			_tip.text = (
				"This pair can stay as it is. Look along row %d for a block with no twin."
				% (floori(plan.gaps[0] / 7.0) + 1)
			)
		return
	preview.celebrate(index)
	if plan.gaps.is_empty():
		_prize = fleet.reward(plan.pattern, paint)
		changed.emit("fleet", fleet.snapshot())
		sparks += Blueprint.REWARD
		changed.emit("round", plan.round_index)
		changed.emit("reward", Blueprint.REWARD)
		sound.emit("win")
	else:
		sound.emit("place")
		_tip.text = "That pair matches! Find another block on the left with no twin on the right."
	_refresh()
	if plan.gaps.is_empty():
		UI.focus(_use)


func _use_repair() -> void:
	if not plan.puzzle or not plan.gaps.is_empty():
		return
	_choose(_prize)
