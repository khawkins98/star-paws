extends Control

## A paired cargo lift. Selecting or dragging is provisional. The pilot log
## changes on a real placement and on dispatch, so leaving with a box in
## the magnet always restores a complete, usable arrangement.
signal changed(data: Dictionary)
signal reward(amount: int)
signal back
signal sound(key: String)
signal speech(cue: int)

const UI = preload("res://ui/kit.gd")
const Order = preload("res://courier/order.gd")
const Logbook = preload("res://courier/logbook.gd")
const Stage = preload("res://courier/stage.gd")
const Menu = preload("res://courier/menu.gd")
const REWARD := 3
const PLACES := ["dock", "left pan", "right pan"]

var book: Logbook
var stage := Stage.new()
var menu := Menu.new()
var order: Order
var loadout: String
var history: Array[String] = []

var _config: Dictionary
var _can_hear := true
var _can_save := true
var _assist := true
var _sparks := 0
var _hud: Control
var _footer: Control
var _epilogue: Control
var _board: Control
var _title: Label
var _task: Label
var _info: Label
var _line: Label
var _spark_count: Label
var _sandbox: Button
var _journey: Button
var _undo: Button
var _hint: Button
var _send: Button
var _next: Button
var _swap: Button
var _home: Button
var _end: Button
var _parcels: Array[Button] = []
var _targets: Array[Button] = []
var _dragging := false
var _down := Vector2.ZERO
var _pressed := -1
var _just_lifted := false
var _dispatch := false
var _paid := false
var _full := false


func configure(config: Dictionary) -> void:
	_config = config
	book = Logbook.new(config.get("data", {}))
	_can_hear = config.get("can_hear", true)
	_can_save = config.get("can_save", true)
	_assist = config.get("assist", true)
	_sparks = maxi(0, int(config.get("sparks", 0)))


func _ready() -> void:
	if not book:
		configure({})
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	UI.mount(self, stage, UI.SCREEN)
	stage.build(_config)
	stage.landed.connect(_landed)
	stage.arrived.connect(_arrived)
	_hud = UI.view(self)
	_board = UI.view(_hud)
	_header()
	_status()
	_finale()
	UI.mount(self, menu, UI.SCREEN)
	menu.mouse_filter = Control.MOUSE_FILTER_STOP
	_start()


func _header() -> void:
	UI.button(_hud, Rect2(23, 25, 156, 71), "Back", _leave, "ArrowLeft", "dark", 29)
	UI.button(_hud, Rect2(195, 25, 168, 71), "Jobs", _jobs, "ClipboardList", "blue", 29)
	UI.panel(_hud, Rect2(381, 12, 831, 98), Color("0b194dfb"), UI.LINE, 32)
	_title = UI.label(_hud, Rect2(398, 14, 797, 42), "", 24, UI.GOLD, UI.BOLD)
	_task = UI.label(_hud, Rect2(397, 46, 798, 56), "", 33, Color.WHITE, UI.TITLE)
	UI.panel(_hud, Rect2(1229, 25, 136, 71), UI.NAVY, UI.LINE, 34)
	UI.art(_hud, Rect2(1230, 32, 63, 59), "spark")
	_spark_count = UI.label(_hud, Rect2(1284, 24, 65, 68), "", 29, UI.GOLD, UI.TITLE)
	_sandbox = UI.button(
		_hud, Rect2(1380, 25, 195, 71), "Free play", _switch.bind(true), "Blocks", "violet", 27
	)
	_journey = UI.button(
		_hud, Rect2(1380, 25, 195, 71), "Story", _switch.bind(false), "BookOpen", "violet", 29
	)


func _status() -> void:
	_footer = UI.view(_hud)
	UI.panel(_footer, Rect2(24, 607, 1552, 99), Color("0a194dfb"), UI.LINE, 30)
	_undo = UI.button(_footer, Rect2(42, 618, 202, 72), "Undo", _travel, "RotateCcw", "blue", 29)
	_info = UI.label(_footer, Rect2(265, 610, 1039, 52), "", 29, Color.WHITE, UI.TITLE)
	_line = UI.label(_footer, Rect2(265, 657, 1039, 39), "", 24, UI.MINT, UI.BOLD)
	var right := Rect2(1329, 618, 227, 72)
	_hint = UI.button(_footer, right, "Hint", _help, "Lightbulb", "blue", 30)
	_send = UI.button(_footer, right, "Send!", _send_load, "Rocket", "gold", 32)
	_next = UI.button(_footer, right, "Next load", _continue, "ArrowRight", "gold", 28)
	_swap = UI.button(_footer, right, "New boxes", _swap_set, "RefreshCw", "mint", 26)
	_home = UI.button(_footer, Rect2(42, 618, 202, 72), "Jobs", _jobs, "ClipboardList", "blue", 28)


func _finale() -> void:
	_epilogue = UI.view(_hud)
	UI.panel(_epilogue, Rect2(54, 606, 1492, 268), UI.NAVY, UI.MINT, 37, 4)
	UI.label(
		_epilogue,
		Rect2(92, 625, 1018, 62),
		"You brought back the stars!",
		45,
		UI.GOLD,
		UI.TITLE,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	(
		UI
		. label(
			_epilogue,
			Rect2(92, 699, 1010, 103),
			"Nori wakes up, eats both buns and blows a sky full of stars. “A star for every parcel, Captain Lucian!”",
			31,
			Color.WHITE,
			UI.BOLD,
			HORIZONTAL_ALIGNMENT_LEFT,
			true
		)
	)
	UI.label(
		_epilogue,
		Rect2(92, 799, 1010, 53),
		"How did you decide which parcels to put together?",
		25,
		UI.MINT,
		UI.BOLD,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	_end = UI.button(
		_epilogue, Rect2(1157, 646, 330, 84), "Free play", _switch.bind(true), "Blocks", "gold", 33
	)
	UI.button(_epilogue, Rect2(1157, 751, 330, 77), "Back home", _leave, "House", "blue", 30)


func _start() -> void:
	menu.close()
	_hud.show()
	stage.show()
	order = Order.new(book.current())
	loadout = book.layout(order.index)
	history.clear()
	_paid = false
	_full = false
	_dispatch = false
	_reset_pointer()
	stage.setup(order, loadout, _received())
	_build_controls()
	_refresh()
	if 0 not in book.opened:
		_hud.hide()
		stage.hide()
		menu.opening(_can_hear, _leave, _listen, _intro_done)
		_listen()
	else:
		_check_lesson()


func _check_lesson() -> void:
	var act: int = floori(order.index / 6.0) if not book.sandbox else [0, 2, 3][book.preset]
	if act not in book.opened:
		_hud.hide()
		menu.chapter(act, _taught.bind(act), _leave)
	else:
		_focus_board()


func _listen() -> void:
	if _can_hear:
		speech.emit(63)


func _intro_done() -> void:
	speech.emit(0)
	stage.show()
	_hud.show()
	_taught(0)


func _taught(act: int) -> void:
	menu.close()
	_hud.show()
	if act not in book.opened:
		book.opened.append(act)
		_store()
	_check_lesson()


func _leave() -> void:
	speech.emit(0)
	back.emit()


func _reset_pointer() -> void:
	_pressed = -1
	_dragging = false
	_footer.modulate.a = 1


func _store() -> void:
	changed.emit(book.snapshot())


func _received() -> bool:
	return book.receipt and not book.sandbox


func _jobs() -> void:
	if _dispatch:
		return
	_cancel()
	_hud.hide()
	_show_jobs(floori(book.active / 6.0))


func _show_jobs(act: int) -> void:
	menu.jobs(book, act, _open_job, _show_jobs, _return, _review.bind(act))


func _review(act: int) -> void:
	menu.chapter(act, _show_jobs.bind(act), _return, true)


func _return() -> void:
	menu.close()
	_hud.show()
	_refresh()
	_focus_board()


func _open_job(id: int) -> void:
	book.active = id
	book.sandbox = false
	book.receipt = false
	if id in book.completed and Order.new(id).matches(book.layout(id)):
		book.boards.erase(str(id))
	_store()
	_start()


func _continue() -> void:
	if not _received() or _dispatch:
		return
	_open_job(mini(Order.JOURNEY - 1, book.active + 1))


func _switch(sandbox: bool) -> void:
	if _dispatch:
		return
	book.sandbox = sandbox
	_store()
	_start()


func _swap_set() -> void:
	book.preset = (book.preset + 1) % Order.SETS
	_store()
	_start()


func _build_controls() -> void:
	# Keyboard and D-pad use the same positions and commands as pointer
	# dragging. These invisible hit areas give each object a focus ring.
	_parcels.clear()
	_targets.clear()
	UI.clear(_board)
	for i in order.weights.size():
		var box := UI.button(
			_board, Rect2(0, 0, 148, 132), "", _lift.bind(i), "", "clear", 25, order.label(i)
		)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.focus_entered.connect(_over_box.bind(i))
		box.focus_exited.connect(_over_box.bind(-1))
		_parcels.append(box)
	for side in 3:
		var target := UI.button(
			_board,
			Rect2(0, 0, 486 if side else 650, 157),
			"",
			_place.bind(side),
			"",
			"clear",
			25,
			PLACES[side]
		)
		target.mouse_filter = Control.MOUSE_FILTER_IGNORE
		target.focus_entered.connect(_over_side.bind(side))
		target.focus_exited.connect(_over_side.bind(-1))
		_targets.append(target)
	_targets[1].focus_neighbor_right = _targets[1].get_path_to(_targets[2])
	_targets[2].focus_neighbor_left = _targets[2].get_path_to(_targets[1])
	for i in [1, 2]:
		_targets[i].focus_neighbor_bottom = _targets[i].get_path_to(_targets[0])
	_targets[0].focus_neighbor_top = _targets[0].get_path_to(_targets[1])
	_process(0)


func _process(_dt: float) -> void:
	if not order or not _hud.visible:
		return
	for i in _parcels.size():
		_parcels[i].position = stage.centres[i] - _parcels[i].size * .5
	for i in [1, 2]:
		_targets[i].position = stage.pan(i) - Vector2(243, 96)
	_targets[0].position = Vector2(475, 712)


func _over_box(i: int) -> void:
	stage.hover = i
	stage.redraw()


func _over_side(side: int) -> void:
	stage.hover_side = side
	stage.redraw()


func _focus_board() -> void:
	if _received():
		UI.focus(_end if order.index == Order.JOURNEY - 1 else _next)
	elif order.matches(loadout) and not order.sandbox:
		UI.focus(_send)
	else:
		var start := loadout.find(".")
		if order.index == 0 and order.base == loadout and _assist:
			start = 2
		UI.focus(_parcels[maxi(0, start)])
		if not UI.pad:
			_over_box(-1)


func _gui_input(event: InputEvent) -> void:
	if not order or menu.visible or _received() or _dispatch:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if event.canceled:
			_cancel()
		elif event.pressed:
			_press(event.position)
		else:
			_release(event.position)
	elif event is InputEventMouseMotion:
		var pos: Vector2 = event.position
		if _pressed >= 0 and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			if _down.distance_to(pos) > 8:
				_dragging = true
				_footer.modulate.a = .28 if pos.y > 532 and pos.y < 807 else 1.0
				stage.drag(pos)
		elif stage.held < 0:
			_over_box(stage.pick(pos))
		else:
			_over_side(stage.destination(pos))


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_PAUSED] and _pressed >= 0:
		_cancel()


func _press(p: Vector2) -> void:
	_down = p
	_dragging = false
	if stage.held >= 0:
		_pressed = stage.held
		return
	var i := stage.pick(p)
	if i < 0:
		_line.text = "Tap a parcel first. Then tap the pan where you want it."
		return
	_pressed = i
	_lift(i)


func _release(p: Vector2) -> void:
	if _pressed < 0:
		return
	var side := stage.destination(p)
	var tap_pick := not _dragging and _pressed == stage.held and _just_lifted
	_reset_pointer()
	_just_lifted = false
	if tap_pick:
		return
	_place(side)


func _lift(i: int) -> void:
	if stage.held >= 0 or _dispatch or _received():
		return
	_full = false
	if stage.help.x != i:
		stage.help = Vector2i(-1, -1)
	_just_lifted = _pressed >= 0
	stage.holding(i)
	sound.emit("magnet")
	_refresh()
	var dest := 2 if stage.totals.x > stage.totals.y else 1
	if stage.help.x == i:
		dest = stage.help.y
	UI.focus(_targets[dest])
	if not UI.pad:
		_over_side(-1)


func _cancel() -> void:
	_reset_pointer()
	_just_lifted = false
	if not order or stage.held < 0:
		return
	var i := stage.held
	stage.lower(loadout, i)
	_refresh()
	UI.focus(_parcels[i])


func _place(side: int) -> void:
	var i := stage.held
	if i < 0 or _dispatch:
		return
	var next := order.change(loadout, i, side)
	if next == loadout:
		var full := side > 0 and loadout[i] != Order.MARKS[side]
		_cancel()
		if full:
			_full = true
			_refresh()
		return
	history.append(loadout)
	if history.size() > 64:
		history.pop_front()
	_apply(next, i)


func _apply(next: String, i: int) -> void:
	_full = false
	loadout = next
	stage.lower(loadout, i)
	book.boards[str(order.index)] = loadout
	_store()
	_refresh()
	if order.matches(loadout) and not order.sandbox:
		UI.focus(_send)
	else:
		UI.focus(_parcels[i])
		if not UI.pad:
			_over_box(-1)


func _travel() -> void:
	if stage.held >= 0:
		_cancel()
		return
	if history.is_empty():
		return
	var next: String = history.pop_back()
	for i in next.length():
		if loadout[i] != next[i]:
			_apply(next, i)
			sound.emit("undo")
			return


func _landed() -> void:
	_refresh()
	if order.matches(loadout) and not order.sandbox:
		UI.focus(_send)
	sound.emit("ready" if order.matches(loadout) else "land")


func _help() -> void:
	_full = false
	var move := order.hint(loadout)
	if move.x < 0:
		return
	if stage.held >= 0 and stage.held != move.x:
		_cancel()
	stage.help = move
	_refresh()
	if stage.held < 0:
		UI.focus(_parcels[move.x])
	else:
		UI.focus(_targets[move.y])
	stage.redraw()


func _send_load() -> void:
	if (
		_dispatch
		or _received()
		or stage.moving()
		or stage.held >= 0
		or order.sandbox
		or not order.matches(loadout)
	):
		return
	_dispatch = true
	book.receipt = true
	_paid = order.index not in book.completed
	if _paid:
		book.completed.append(order.index)
		_sparks += REWARD
	_store()
	if _paid:
		reward.emit(REWARD)
	sound.emit("boost")
	stage.launch()
	_refresh()


func _arrived() -> void:
	_dispatch = false
	sound.emit("portal" if order.index == Order.JOURNEY - 1 else "win")
	_refresh()
	_focus_board()


func _refresh() -> void:
	var scene_title := "Free play" if book.sandbox else "%d / %d" % [book.active + 1, Order.JOURNEY]
	_title.text = "Star Freight   •   " + scene_title + "   •   " + order.name
	if not _can_save:
		_title.text += "   •   This visit only"
	_task.text = order.goal()
	_spark_count.text = str(_sparks)
	_sandbox.visible = not book.sandbox
	_journey.visible = book.sandbox
	var done := _received()
	var end := done and not _dispatch and order.index == Order.JOURNEY - 1
	var carry := stage.held >= 0
	var send := not done and not carry and not book.sandbox and order.matches(loadout) and not stage.moving()
	_footer.visible = not end
	_epilogue.visible = end
	_board.visible = not done
	for box in _parcels:
		box.visible = not carry
	for target in _targets:
		target.visible = carry
	_undo.visible = not done
	_undo.disabled = history.is_empty() and not carry
	_undo.modulate = Color("9fb3d5") if _undo.disabled else Color.WHITE
	_home.visible = done and not _dispatch
	_hint.visible = not send and not done and not book.sandbox
	_send.visible = send
	_next.visible = done and not _dispatch
	_swap.visible = book.sandbox
	if done:
		_task.text = "Up we go!" if _dispatch else "Delivery complete!"
		_info.text = "Freight lift launching…" if _dispatch else order.event
		_line.text = "Both pans balanced." if not _paid else "Perfect balance!   +%d sparks" % REWARD
	elif send:
		_info.text = "Level! Both pans carry " + order.units(order.target) + "."
		_line.text = "Send this load up to Nori."
	elif _full:
		_info.text = "Three parcels fit on that pan."
		_line.text = "Take one back to the dock first."
	elif stage.help.x >= 0:
		var box := order.label(stage.help.x)
		_info.text = "Move the highlighted " + box + " parcel to the " + PLACES[stage.help.y] + "."
		_line.text = _explain_hint()
	elif carry:
		_info.text = "Holding " + order.label(stage.held) + ". Choose a pan."
		_line.text = (
			"Choose left or right. Down takes you to the dock."
			if UI.pad
			else "Tap a pan to load it. Tap the dock below to put it back."
		)
	elif stage.moving():
		_info.text = "Lowering the parcel…"
		_line.text = "Watch which side moves down."
	elif book.sandbox:
		_info.text = _comparison()
		_line.text = order.tip
	elif loadout == order.base:
		if order.index == 0:
			_info.text = "The heavier pan sinks. Match two kilograms (2 kg)."
		elif order.index in [1, 2, 4, 5, 7, 9, 12, 13, 16, 18, 20]:
			_info.text = order.tip
		elif order.mixed:
			_info.text = "1 kg = 1,000 g. Both pans show grams."
		elif order.every:
			_info.text = "Which parcels will weigh the same together?"
		else:
			_info.text = _comparison()
		_line.text = (
			"Choose a parcel, then choose a pan."
			if UI.pad
			else "Tap a parcel, then a pan. You can drag it too."
		)
	else:
		_info.text = _comparison()
		_line.text = _coaching()


func _explain_hint() -> String:
	# Use the actual load before the lift. The pilot may have changed
	# both pans since the job card gave its original example.
	var move := stage.help
	var source := Order.MARKS.find(loadout[move.x])
	var before := order.totals(loadout)
	var after := order.totals(order.change(loadout, move.x, move.y))
	var mass := order.units(order.weights[move.x])
	if source > 0 and move.y > 0:
		return "One pan loses %s. The other gains %s." % [mass, mass]
	if order.kilos.has(move.x):
		return "The lift counts %s as %s." % [order.label(move.x), mass]
	var pan := maxi(source, move.y)
	return (
		"On the %s, %s %s %s = %s."
		% [
			PLACES[pan],
			order.units(before[pan - 1]),
			"+" if source == 0 else "−",
			mass,
			order.units(after[pan - 1])
		]
	)


func _comparison() -> String:
	var diff := stage.totals.x - stage.totals.y
	if diff == 0:
		if stage.totals.x == 0:
			return "Both pans are empty. Lift a parcel."
		return "Level! Both pans carry " + order.units(stage.totals.x) + "."
	return "The " + ("left" if diff > 0 else "right") + " pan is " + order.units(absi(diff)) + " heavier."


func _coaching() -> String:
	var values := stage.totals
	if order.mixed:
		return "1 kg = 1,000 g. Both pans show grams."
	if maxi(values.x, values.y) > order.target:
		return "Too much on one pan? Move a parcel to the other pan or back to the dock."
	if order.every:
		return "Every parcel must go up. Aim for equal totals."
	if _assist:
		var side := "left" if values.x < values.y else "right"
		return "The %s pan still needs %s." % [side, order.units(order.target - mini(values.x, values.y))]
	return "Look at the order. How much more does each pan need?"
