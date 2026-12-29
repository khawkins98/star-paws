extends Control

## A paired cargo lift. Selecting or dragging is provisional. The pilot log
## changes on a real placement and on dispatch, so leaving with a box in
## the magnet always restores a complete, usable arrangement.
signal changed(data: Dictionary)
signal reward(amount: int)
signal back
signal sound(key: String)
signal speech(cue: int)
signal narrated(key: String)

const UI = preload("res://ui/kit.gd")
const Order = preload("res://courier/order.gd")
const Logbook = preload("res://courier/logbook.gd")
const Stage = preload("res://courier/stage.gd")
const Menu = preload("res://courier/menu.gd")
const Mystery = preload("res://courier/mystery.gd")
const Forecast = preload("res://courier/forecast.gd")
const REWARD := 3
const PLACES := ["dock", "left pan", "right pan"]
const EXAMPLES := ["cargo-pair", "cargo-lift", "cargo-grams", "cargo-mix"]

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
var _mystery: Button
var _shelf: Button
var _open: Button
var _balance: Button
var _score: Panel
var _jobs_button: Button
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
var _wrong_pan := false
var _forecast := Forecast.new()
var _prediction := -1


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
	_score = UI.panel(_hud, Rect2(59, 618, 166, 71), UI.NAVY, UI.LINE, 34)
	UI.art(_score, Rect2(9, 6, 63, 59), "spark")
	_spark_count = UI.label(_score, Rect2(63, 0, 88, 68), "", 29, UI.GOLD, UI.TITLE)
	UI.mount(self, menu, UI.SCREEN)
	menu.visibility_changed.connect(func() -> void: stage.set_physics_process(not menu.visible))
	menu.mouse_filter = Control.MOUSE_FILTER_STOP
	_start()


func _header() -> void:
	UI.button(_hud, Rect2(23, 25, 156, 71), "Back", _leave, "ArrowLeft", "dark", 29)
	_jobs_button = UI.button(_hud, Rect2(195, 25, 168, 71), "Jobs", _jobs, "ClipboardList", "blue", 29)
	_shelf = UI.button(_hud, Rect2(195, 25, 168, 71), "Toy box", _toys, "ToyBrick", "blue", 28)
	UI.panel(_hud, Rect2(381, 12, 718, 98), Color("0b194dfb"), UI.LINE, 32)
	_title = UI.label(_hud, Rect2(394, 14, 692, 42), "", 24, UI.GOLD, UI.BOLD)
	_task = UI.label(_hud, Rect2(394, 46, 692, 56), "", 33, Color.WHITE, UI.TITLE)
	_mystery = UI.button(
		_hud, Rect2(1115, 25, 248, 71), "Mystery cargo", _begin_mystery, "KeyRound", "mint", 27
	)
	_balance = UI.button(
		_hud, Rect2(1115, 25, 248, 71), "Free play", _switch.bind(true), "Blocks", "mint", 28
	)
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
	UI.mount(_footer, _forecast, Rect2(260, 615, 1048, 81))
	_forecast.build()
	_forecast.test.connect(_predict)
	var right := Rect2(1329, 618, 227, 72)
	_hint = UI.button(_footer, right, "Hint", _help, "Lightbulb", "blue", 30)
	_send = UI.button(_footer, right, "Send!", _send_load, "Rocket", "gold", 32)
	_next = UI.button(_footer, right, "Next load", _continue, "ArrowRight", "gold", 28)
	_swap = UI.button(_footer, right, "New boxes", _swap_set, "RefreshCw", "mint", 26)
	_open = UI.button(_footer, right, "Open it!", _reveal, "Unlock", "gold", 31)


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
	_prediction = -1
	menu.close()
	_hud.show()
	stage.show()
	order = Order.new(book.current())
	loadout = book.layout(order.index)
	if order.mystery and book.observe(order, loadout):
		_store()
	history.clear()
	_paid = false
	_full = false
	_wrong_pan = false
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
	if book.mystery and book.box in book.unwrapped:
		_show_toy(false)
		return
	var act: int = floori(order.index / 6.0)
	if book.mystery:
		act = [0, 2, 3][floori(order.toy / 4.)]
	elif book.sandbox:
		act = [0, 2, 3][book.preset]
	if act not in book.opened:
		_hud.hide()
		menu.chapter(act, _taught.bind(act), _toys if book.mystery else _leave)
		_say(EXAMPLES[act])
	else:
		_focus_board()
		if not _received() and not order.matches(loadout):
			if order.mystery:
				_say("cargo-box")
			elif not book.sandbox:
				_say("cargo-ask")


func _say(key: String) -> void:
	if _can_hear:
		narrated.emit(key)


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
	speech.emit(0)
	menu.jobs(
		book, act, _open_job, _show_jobs, _return, _review.bind(act), _begin_mystery, _switch.bind(true)
	)


func _review(act: int) -> void:
	menu.chapter(act, _show_jobs.bind(act), _return, true)
	_say(EXAMPLES[act])


func _return() -> void:
	speech.emit(0)
	menu.close()
	_hud.show()
	_refresh()
	_focus_board()


func _open_job(id: int) -> void:
	book.active = id
	book.mystery = false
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
	speech.emit(0)
	book.mystery = false
	book.sandbox = sandbox
	_store()
	_start()


func _swap_set() -> void:
	book.preset = (book.preset + 1) % Order.SETS
	_store()
	_start()


func _begin_mystery() -> void:
	if _dispatch:
		return
	_cancel()
	_hud.hide()
	if book.discoveries.is_empty() and not book.boards.has(str(Order.SECRET)):
		menu.lesson(_select_toy.bind(0), _return)
		_say("cargo-box-example")
	else:
		_select_toy(book.box)


func _select_toy(id: int) -> void:
	book.box = id
	book.mystery = true
	book.sandbox = true
	_store()
	_start()


func _toys() -> void:
	speech.emit(0)
	_cancel()
	_hud.hide()
	menu.collection(book, _select_toy, _start, _example, _parade, stage.reduced)


func _example() -> void:
	menu.lesson(_start, _toys)
	_say("cargo-box-example")


func _reveal() -> void:
	if not book.mystery or stage.held >= 0 or stage.moving() or not order.matches(loadout):
		return
	var fresh := book.unwrap()
	if fresh:
		_store()
		sound.emit("secret")
	_show_toy(fresh)


func _show_toy(fresh: bool) -> void:
	_hud.hide()
	var complete := book.discoveries.size() == Mystery.SIZE
	var next := _parade if complete else _select_toy.bind(book.next_box())
	menu.reveal(
		order,
		loadout,
		fresh,
		complete,
		stage.reduced,
		next,
		_repack,
		_toys,
		sound.emit.bind(Mystery.SOUNDS[book.box]),
		_switch.bind(false)
	)


func _repack() -> void:
	book.repack()
	_select_toy(book.box)


func _parade() -> void:
	_hud.hide()
	menu.parade(_toys, _switch.bind(false), sound.emit.bind("spark"), stage.reduced)
	sound.emit("win")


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
		if order.mystery and i == 0:
			box.accessibility_name = "Mystery parcel. Stays on the left pan."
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
	_targets[0].focus_neighbor_top = _targets[0].get_path_to(_targets[2 if order.mystery else 1])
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
	if _open.visible:
		UI.focus(_open)
	elif _received():
		UI.focus(_end if order.index == Order.JOURNEY - 1 else _next)
	elif order.matches(loadout) and not order.sandbox:
		UI.focus(_send)
	else:
		var start := loadout.find(".")
		if order.index == 0 and order.base == loadout and _assist:
			start = 2
		UI.focus(_parcels[maxi(1 if order.mystery else 0, start)])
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
				if _forecast.visible:
					_forecast.hide()
					_info.show()
					_line.show()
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
	if order.mystery and i == 0:
		_reset_pointer()
		if _open.visible:
			_reveal()
		else:
			_anchor_tip()
		return
	_prediction = -1
	_full = false
	_wrong_pan = false
	if stage.help.x != i:
		stage.help = Vector2i(-1, -1)
	_just_lifted = _pressed >= 0
	stage.holding(i)
	sound.emit("magnet")
	_refresh()
	var dest := 2 if stage.totals.x > stage.totals.y else 1
	if order.mystery:
		dest = 0 if loadout[i] == "R" else 2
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


func _predict(side: int) -> void:
	if not _forecast.visible or not order.mystery or stage.held < 1:
		return
	_prediction = side
	_place(2)


func _place(side: int) -> void:
	var i := stage.held
	if i < 0 or _dispatch:
		return
	if order.mystery and side == 1:
		_cancel()
		_wrong_pan = true
		_anchor_tip()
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
	_wrong_pan = false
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
	_prediction = -1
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
	if order.mystery and book.observe(order, loadout):
		_store()
	_refresh()
	if order.mystery and _prediction >= 0 and not order.matches(loadout):
		var heavier := 1 if stage.totals.x > stage.totals.y else 2
		if heavier != _prediction:
			_say("cargo-box-help")
	if order.matches(loadout) and not order.sandbox:
		UI.focus(_send)
	elif _open.visible:
		UI.focus(_open)
	sound.emit("ready" if order.matches(loadout) else "land")


func _help() -> void:
	_full = false
	_wrong_pan = false
	var move := order.hint(loadout)
	if move.x < 0:
		return
	if order.mystery:
		_say("cargo-box-help")
	else:
		_say("cargo-ask" if stage.totals.x == stage.totals.y else "cargo-help")
	if book.request_hint(order):
		_store()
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
	speech.emit(0)
	_paid = order.index not in book.completed
	book.deliver(loadout)
	if _paid:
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
	if book.mystery:
		_title.text = (
			"Mystery cargo   •   %s   •   %d / %d toys" % [order.name, book.discoveries.size(), Mystery.SIZE]
		)
	if not _can_save:
		_title.text += "   •   This visit only"
	_task.text = book.clues(order) if order.mystery else order.goal()
	_spark_count.text = str(_sparks)
	_sandbox.visible = not book.sandbox
	_journey.visible = book.sandbox
	var done := _received()
	_jobs_button.visible = not book.mystery
	_shelf.visible = book.mystery
	_balance.visible = book.mystery
	_mystery.visible = not book.mystery
	_mystery.disabled = _dispatch
	_score.visible = done
	var end := done and not _dispatch and order.index == Order.JOURNEY - 1
	_score.position = Vector2(927, 621) if end else Vector2(59, 618)
	var carry := stage.held >= 0
	var send := not done and not carry and not book.sandbox and order.matches(loadout) and not stage.moving()
	_footer.visible = not end
	_epilogue.visible = end
	_board.visible = not done
	for box in _parcels:
		box.visible = not carry
	for target in _targets:
		target.visible = carry
	if book.mystery:
		_targets[1].hide()
	_open.visible = book.mystery and not carry and not stage.moving() and order.matches(loadout)
	_forecast.visible = (
		book.mystery
		and carry
		and loadout[stage.held] == "."
		and loadout.count("R") < 3
		and stage.help.x < 0
		and not _dragging
	)
	_info.visible = not _forecast.visible
	_line.visible = not _forecast.visible
	if _forecast.visible:
		_forecast.offer(order.label(stage.held), _targets[2], _targets[0])
	elif book.mystery:
		_targets[2].focus_neighbor_bottom = _targets[2].get_path_to(_targets[0])
	_undo.visible = not done
	_undo.disabled = history.is_empty() and not carry
	_undo.modulate = Color("9fb3d5") if _undo.disabled else Color.WHITE
	_hint.visible = not send and not done and (not book.sandbox or (book.mystery and not _open.visible))
	_send.visible = send
	_next.visible = done and not _dispatch
	_swap.visible = book.sandbox and not book.mystery
	if _open.visible:
		_task.text = "Level! What’s in the box?"
		_info.text = "The parcel balances " + order.units(order.target) + "!"
		_line.text = "Open the box to wind up your toy."
		if _prediction >= 0:
			_info.text = Forecast.report(_prediction, stage.totals)
			_line.text = "The parcel weighs %s. Open the box!" % order.units(order.target)
	elif done:
		_task.text = "Up we go!" if _dispatch else "Delivery complete!"
		_info.text = "Freight lift launching…" if _dispatch else order.event
		_line.text = "Both pans balanced." if not _paid else "Perfect balance!   +%d sparks" % REWARD
		if order.index == 1 and not _dispatch:
			_line.text += "   •   " + order.tip
	elif send:
		_info.text = "Level! Both pans carry " + order.units(order.target) + "."
		_line.text = "Send this load up to Nori."
	elif _full:
		_info.text = "Three parcels fit on that pan."
		_line.text = "Take one back to the dock first."
	elif _wrong_pan:
		_anchor_tip()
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
		if book.mystery:
			_info.text = "Holding " + order.label(stage.held) + ". Put it on the right or back on the dock."
			_line.text = "The mystery parcel stays on the left. Which way will the beam tip?"
	elif stage.moving():
		_info.text = "Lowering the parcel…"
		_line.text = "Watch which side moves down."
	elif book.mystery:
		_mystery_coach()
	elif book.sandbox:
		_info.text = _comparison()
		_line.text = order.tip
	elif loadout == order.base:
		if order.index == 0:
			_info.text = "The heavier pan sinks. Match two kilograms (2 kg)."
		elif order.index == 1:
			_info.text = "Which parcel or pair could balance 3 kg?"
		elif order.index in [2, 4, 5, 7, 9, 12, 13, 16, 18, 20]:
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
	if order.every:
		return (
			"Use every parcel. Aim for equal totals."
			if "." in loadout
			else "Try moving a parcel from the heavier pan to the lighter one."
		)
	if values.x == values.y:
		if values.x > order.target:
			return (
				"Each pan has %s too much. Try a lighter load on each." % order.units(values.x - order.target)
			)
		return "Each pan needs %s more to fill the order." % order.units(order.target - values.x)
	if mini(values.x, values.y) > order.target:
		return "Both pans are too heavy. Put a parcel from each back on the dock."
	if maxi(values.x, values.y) > order.target:
		var side := "left" if values.x > values.y else "right"
		var extra := order.units(maxi(values.x, values.y) - order.target) + " " if _assist else ""
		return "The %s pan has %stoo much. Move a parcel back to the dock." % [side, extra]
	if order.mixed:
		return "1 kg = 1,000 g. Both pans show grams."
	if _assist:
		var side := "left" if values.x < values.y else "right"
		return "The %s pan still needs %s." % [side, order.units(order.target - mini(values.x, values.y))]
	return "Look at the order. How much more does each pan need?"


func _anchor_tip() -> void:
	stage.peek()
	_info.text = "Leave the mystery parcel on the left."
	_line.text = "Put weights from the dock on the right until the beam is level."


func _mystery_coach() -> void:
	var mass := stage.totals.y
	if _prediction >= 0:
		_info.text = Forecast.report(_prediction, stage.totals)
		if mass > order.target:
			_line.text = "Your parcel is lighter than %s. Remove a weight." % order.units(mass)
		else:
			_line.text = "Your parcel is heavier than %s. Try a bigger total." % order.units(mass)
	elif mass == 0:
		var observed := str(order.toy) in book.lighter or str(order.toy) in book.heavier
		_info.text = (
			"Use your clues. Which weight could you try?"
			if observed
			else "Try %s first. Which pan will be lower?" % order.label(1)
		)
		_line.text = order.tip
	elif mass > order.target:
		_info.text = "The right pan is lower. Your parcel is lighter than %s." % order.units(mass)
		_line.text = "Move a weight back to the dock. Then check the beam."
	else:
		_info.text = "The left pan is lower. Your parcel is heavier than %s." % order.units(mass)
		if loadout.count("R") == 3 or "." not in loadout:
			_line.text = "Swap a weight for a heavier one. Return the lighter one to the dock first."
		else:
			_line.text = "Add a weight or swap one for a heavier one. Aim for a level beam."
