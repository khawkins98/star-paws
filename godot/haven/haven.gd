extends Control
## Free building, eight independent projects and a playable crew village.
## The host owns the profile, audio bus and home navigation.
signal changed(data: Dictionary)
signal back
signal reward(amount: int)
signal sound(key: String)
signal speech(cue: int)
signal narrated(key: String)

const Plot = preload("res://haven/settlement.gd")
const District = preload("res://haven/district.gd")
const Meadow = preload("res://haven/meadow.gd")
const Rig = preload("res://haven/rig.gd")
const Guests = preload("res://haven/visitors.gd")
const HUD = preload("res://haven/hud.gd")
const UI = preload("res://ui/kit.gd")
const Walk = preload("res://world/controls.gd")
const PRIZE := 10
const OFF := District.OFF
const Y := Vector3.UP
const U := Plot.SIDE

var settings: Dictionary = {}
var plot := Plot.new()
var district := District.new()
var meadow := Meadow.new()
var visitors := Guests.new()
var lens := Rig.new()
var hud := HUD.new()
var quiet := false
var clock := 0.
var stroke := false
var dragging := false
var lifted := -1
var carried := false
var painted: Dictionary = {}
var tail := OFF
var cursor := Vector3i.ZERO
var pointer := Vector2.ZERO
var keyboard := false
var stick_wait := 0.
var ready_to_play := false
var next_frame := false
var joy_navigation: Dictionary = {}
var last_help := ""


func configure(config: Dictionary) -> void:
	settings = config
	quiet = config.get("reduced", false)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Walk.install()
	plot.read(settings.get("data", {}))
	add_child(lens)
	lens.quiet = quiet
	add_child(meadow)
	meadow.form(plot.dark)
	meadow.celebrate(plot.earned.size())
	add_child(district)
	district.setup(plot, quiet)
	add_child(visitors)
	visitors.setup(district, settings)
	add_child(hud)
	hud.setup(plot, int(settings.get("sparks", 0)), settings.get("can_save", true))
	hud.command.connect(control)
	hud.lift_piece.connect(_lift)
	hud.carry.connect(_carry)
	hud.controls.visibility_changed.connect(_stage)
	visitors.sound.connect(sound.emit)
	visitors.words.connect(hud.say)
	visitors.welcome.connect(_house)
	visitors.trail_complete.connect(UI.sparkle.bind(self, true))
	district.faces = hud.book
	district.residents = visitors.residents
	district.addresses()
	pointer = get_viewport().get_mouse_position()
	_focus_request()
	lens.aim(0., false, plot.plan() != null, -1, visitors.pilot.position, true)
	ready_to_play = true
	_process(0.)
	if settings.get("data", {}).is_empty():
		hud.welcome(settings.get("can_hear", true))
		if settings.get("can_hear", true):
			speech.emit(62)
	else:
		_describe_project()
		if UI.pad:
			UI.focus(hud.pickers[hud.choice % 6])


func _stage() -> void:
	if not ready_to_play:
		return
	var playing := hud.controls.visible
	meadow.visible = playing
	district.visible = playing
	visitors.visible = playing


func _notification(what: int) -> void:
	if not ready_to_play:
		return
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_PAUSED:
		dragging = false
		_put_away()
		joy_navigation.clear()
		visitors.jump(false)
		end_stroke()


func _process(dt: float) -> void:
	if not ready_to_play or not hud.modal.is_empty():
		return
	clock += dt
	var t := 0. if quiet else clock
	var endpoint := 1. if plot.dark else 0.
	if meadow.night != endpoint:
		meadow.light(move_toward(meadow.night, endpoint, 1. if quiet else dt * 1.78))
	var hero := visitors.pilot.position
	var camera_before := lens.position
	lens.layers = district.highest
	lens.aim(dt, hud.visiting, plot.plan() != null, hud.level, hero)
	district.orient(lens)
	meadow.animate(t, lens, hud.visiting, hud.level, hero)
	district.animate(t, dt, meadow.night, hero)
	visitors.animate(t, dt, meadow.night, lens, jump_held())
	hud.throw_label(visitors.fetch)
	if hud.visiting:
		var trail := visitors.trail
		hud.trail_label(trail.count, trail.spots.size())
		var routine := visitors.routine
		hud.dance_label(routine.floor_id >= 0, routine.moves, routine.slot)
		hud.activity(routine.message() if visitors.dance > 0. else trail.message())
	if not hud.visiting:
		_stick(dt)
		if next_frame or camera_before.distance_squared_to(lens.position) > .0001:
			next_frame = false
			_preview()


func jump_held() -> bool:
	return visitors.held


func _physics_process(dt: float) -> void:
	if not ready_to_play or not hud.visiting or not hud.modal.is_empty():
		return
	var movement := Input.get_vector(Walk.LEFT, Walk.RIGHT, Walk.UP, Walk.DOWN)
	if not joy_navigation.is_empty():
		movement = Vector2.ZERO
	visitors.move(dt, movement, jump_held())


func _store() -> void:
	changed.emit(plot.snapshot())


func value() -> Array:
	if hud.erase:
		return []
	return [Plot.KIT[hud.choice], hud.tone, hud.turn]


func _select(id: int, paint := -1) -> void:
	var kind: String = Plot.KIT[id]
	var amount: int = Plot.MILESTONES.get(kind, 0)
	if amount > hud.coins:
		hud.say("%s unlocks at %d sparks. You keep every spark!" % [Plot.TITLES[id], amount])
		return
	hud.erase = false
	hud.choice = id
	hud.tone = paint if paint >= 0 else hud.book.Paints[id]
	hud.turn = 0


func _focus_request() -> void:
	var plan := plot.plan()
	if not plan:
		return
	var missing := plan.missing(plot.cells)
	if missing.is_empty():
		# A finished project still opens with the matching building tool.
		var placed: Vector3i = plan.targets.keys().back()
		var existing: Array = plot.cells[placed]
		_select(Plot.KIT.find(existing[0]), existing[1])
		hud.turn = existing[2]
		cursor = placed
	else:
		var at := missing[0]
		var piece := plan.piece(at)
		if piece.is_empty():
			hud.erase = true
		else:
			_select(Plot.KIT.find(piece[0]), piece[1])
		cursor = at
	hud.sync()


func _assistance(example: bool) -> void:
	var plan := plot.plan()
	if not plan:
		return
	var missing := plan.missing(plot.cells)
	if missing.is_empty():
		return
	var at := missing[0]
	_focus_request()
	_auto_level()
	lens.reset()
	district.revealed = true
	district.instructions()
	if example:
		plot.brush(at, plan.piece(at))
		sound.emit("place")
		end_stroke()
		if not plan.missing(plot.cells).is_empty():
			hud.say("I’ll do one. Can you find the next square?")
	else:
		hud.say(plan.hint, 4.6)
		if settings.get("can_hear", true):
			narrated.emit("haven-" + plan.key + "-help")


func _describe_project() -> void:
	var plan := plot.plan()
	if plan and settings.get("can_hear", true) and not plan.missing(plot.cells).is_empty():
		narrated.emit("haven-" + plan.key)


func _project(which: int) -> void:
	if hud.visiting:
		_mode()
	if not hud.modal.is_empty():
		hud.close()
	var name_key: String = plot.plans.keys()[which] if which >= 0 else "home"
	plot.visit(name_key)
	lens.reset()
	hud.erase = false
	hud.level = -1
	district.level = -1
	district.revealed = false
	last_help = ""
	district.render()
	visitors.spawn()
	_select(0)
	cursor = Vector3i.ZERO
	_focus_request()
	_store()
	lens.aim(0., false, plot.plan() != null, -1, visitors.pilot.position, true)
	_describe_project()


func _mode() -> void:
	hud.visiting = not hud.visiting
	district.walking = hud.visiting
	hud.erase = false
	district.render()
	visitors.visit(hud.visiting)
	lens.frame_project(visitors.trail.key, visitors.trail.landmarks(visitors.pilot.position))
	hud.toast.hide()
	lens.zoom = 1.
	lens.centre = Vector3.ZERO
	dragging = false
	sound.emit("ready")
	if UI.pad:
		UI.focus(hud.mode)


func _house(at: Vector3i) -> void:
	if not hud.visiting or not plot.house_at(at):
		return
	visitors.jump(false)
	visitors.walking_to = false
	visitors.landing.visible = false
	hud.choose_resident(at, visitors.residents)


func _invite(which: int) -> void:
	if hud.modal != "house":
		return
	var id: String = hud.guest_ids[which] if which >= 0 else ""
	hud.close()
	if plot.invite(id, hud.door):
		district.addresses()
		if not id.is_empty():
			visitors.move_in(id)
			hud.say(id.capitalize() + " has a cosy new home!")
			sound.emit("win")
			UI.sparkle(self, true)
		else:
			hud.say("Ready for a new friend.")
		_store()


func _auto_level() -> void:
	if hud.level < 0:
		return
	hud.level = -1
	district.level = -1
	district.render()
	lens.centre = Vector3.ZERO


func _set_layer(n: int) -> void:
	hud.level = clampi(n, -1, Plot.LEVELS - 1)
	district.level = hud.level
	district.render()
	lens.centre.y = 0.


func control(key: String, n := 0) -> void:
	if not ready_to_play:
		return
	_put_away()
	end_stroke()
	match key:
		"home":
			if hud.modal == "welcome":
				speech.emit(0)
			back.emit()
			return
		"listen":
			if settings.get("can_hear", true):
				speech.emit(62)
			return
		"start":
			speech.emit(0)
			hud.close()
			_store()
			if not hud.safe_save:
				hud.say("Saving is off. You can still build for this visit.", 4.)
		"mode":
			_mode()
		"invite":
			_invite(n)
		"projects":
			speech.emit(0)
			visitors.jump(false)
			hud.projects()
			return
		"project":
			_project(n)
		"help":
			visitors.jump(false)
			hud.help()
			return
		"close":
			hud.close()
		"light":
			plot.dark = not plot.dark
			_store()
			sound.emit("magnet")
		"slot":
			if hud.choice % 6 == n:
				hud.erase = false
			else:
				_select(floori(hud.choice / 6.) * 6 + n)
		"group":
			_select(n * 6)
		"tone":
			hud.tone = n
			hud.erase = false
		"rotate":
			hud.turn = (hud.turn + 1) % 4
			hud.erase = false
		"erase":
			hud.erase = not hud.erase
		"undo", "redo":
			if plot.history(key == "redo"):
				sound.emit("undo")
				_after_change()
		"auto":
			if hud.level < 0:
				hud.say("Tap a brick to stack. Use + to choose a layer.")
			_auto_level()
		"layer":
			_set_layer(hud.level + n)
		"orbit":
			lens.orbit(n)
		"zoom":
			lens.zoom = clampf(lens.zoom * pow(1.184, n), .716, 2.214)
			if not hud.visiting:
				if lens.zoom <= 1.:
					lens.centre = Vector3.ZERO
				elif Plot.valid(cursor):
					var near := Plot.point(cursor) * Vector3(1., 0, 1.)
					lens.centre = near * minf(.93, (lens.zoom - 1.) * 1.58)
		"centre":
			lens.reset()
		"hint":
			_assistance(false)
		"example":
			_assistance(true)
		"fetch":
			visitors.invite()
		"dance":
			visitors.dance_party()
		"move":
			visitors.dance_party(n)
		"replay":
			visitors.dance_party(-1, true)
		"guide":
			visitors.follow_star()
		"use":
			visitors.use()
		"jump":
			visitors.jump(n > 0)
	hud.sync()
	next_frame = true


func _after_change(render := true) -> void:
	if render:
		district.render()
	var milestone := plot.recognise()
	if milestone:
		speech.emit(0)
		hud.coins += PRIZE
		meadow.celebrate(plot.earned.size())
		visitors.celebrating = 1.35
		hud.say(plot.plan().finish + "   +10 sparks", 4.4)
		UI.sparkle(self, true)
		sound.emit("win")
	_store()
	if milestone:
		reward.emit(PRIZE)
	hud.sync()
	next_frame = true


func _coach() -> void:
	var plan := plot.plan()
	if not plan:
		return
	var cue := ""
	for at: Vector3i in plot.changes:
		if not plot.cells.has(at):
			continue
		if at in plan.clear_cells:
			cue = "Keep the middle clear. Use Erase to lift that piece."
			if plan.key in ["twins", "steps"]:
				cue = "Count from the ground. Can you lift the extra brick?"
		elif plan.targets.has(at) and not plan.matches(at, plot.cells[at]):
			if plan.targets[at][0] != plot.cells[at][0]:
				cue = (
					"Try a "
					+ Plot.name_for(plan.targets[at][0]).to_lower()
					+ " on the outline. Hint can point it out."
				)
			elif plan.key == "dance":
				cue = "Check the tile beside it. Choose the other colour."
			else:
				cue = "Read the first pair. Which colour comes next?"
		if not cue.is_empty():
			break
	if cue.is_empty() and hud.current_notice == last_help:
		hud.toast.hide()
	if not cue.is_empty() and (cue != last_help or not hud.toast.visible):
		hud.say(cue, 3.8)
		# A brush can touch many tiles. Speak the colour pattern once,
		# never once per tile as the player drags.
		if plan.key in ["walk", "dance"] and settings.get("can_hear", true):
			narrated.emit("haven-" + plan.key + "-help")
	last_help = cue


func _blocked(p: Vector2) -> bool:
	if not hud.modal.is_empty():
		return true
	if p.y < 112. or p.y > (767. if hud.visiting else 681.):
		return true
	if Rect2(1377, 193, 206, 315).has_point(p):
		return true
	if hud.visiting:
		if hud.trail.visible and hud.trail.get_global_rect().has_point(p):
			return true
		if hud.studio.visible and hud.studio.get_global_rect().has_point(p):
			return true
	if not hud.visiting:
		if Rect2(18, 128, 211, 344).has_point(p):
			return true
		if plot.plan() and Rect2(1336, 506, 248, 172).has_point(p):
			return true
	return false


func _target(column: Vector3i) -> Vector3i:
	# Keyboard, controller and painted lines snap to the same visible marks
	# as taps. In particular the middle of the arch must stay above ground.
	var plan := plot.plan()
	if plan and hud.level < 0:
		for at in plan.missing(plot.cells):
			if at.x == column.x and at.z == column.z and hud.erase == plan.piece(at).is_empty():
				return at
	return plot.site(column, hud.level, hud.erase, Plot.KIT[hud.choice])


func _lift(slot: int) -> void:
	if not hud.visiting and hud.modal.is_empty():
		lifted = slot


func _put_away() -> void:
	lifted = -1
	if carried:
		carried = false
		hud.held_piece.hide()
		pointer = Vector2.ZERO
		next_frame = true


func _carry(point: Vector2, released: bool) -> void:
	if lifted < 0:
		return
	if not carried:
		if hud.pickers[lifted].get_global_rect().grow(8.).has_point(point):
			if released:
				_put_away()
			return
		# Keep the selected paint and turn when pulling out a second piece.
		if lifted != hud.choice % 6:
			_select(floori(hud.choice / 6.) * 6 + lifted)
			if lifted != hud.choice % 6:
				_put_away()
				return
		carried = true
		hud.erase = false
		hud.toast.hide()
		hud.sync()
		sound.emit("ready")
	pointer = point
	keyboard = false
	_preview()
	if released:
		var at := district.focus
		_put_away()
		if at != OFF:
			stroke_at(at)
			end_stroke()
		elif point.y < 681.:
			hud.say("Tap a grass square to put it there.")


func _preview() -> void:
	if hud.visiting or not hud.modal.is_empty():
		return
	var at := OFF
	if keyboard:
		at = _target(cursor)
	elif not _blocked(pointer):
		at = district.pick(pointer, lens, hud.erase, Plot.KIT[hud.choice])
	if Plot.valid(at):
		cursor = at
	district.point_to(at, value(), hud.erase)
	if carried:
		if Plot.valid(at):
			hud.held_piece.hide()
		else:
			hud.hold_at(pointer)


func _place(cell: Vector3i) -> void:
	var flat := Vector3i(cell.x, 0, cell.z)
	if painted.has(flat):
		return
	painted[flat] = cell
	if cell.y >= Plot.LEVELS:
		hud.say("Six layers high! Try a square beside it.")
		return
	if plot.brush(cell, value()):
		cursor = cell
		sound.emit("clear" if hud.erase else "place")


func stroke_at(cell: Vector3i) -> void:
	if cell == OFF:
		return
	if not stroke:
		stroke = true
		tail = OFF
		painted.clear()
	var before := plot.changes.size()
	if tail != OFF and tail != cell:
		var distance := maxi(absi(cell.x - tail.x), absi(cell.z - tail.z))
		for i in range(1, distance):
			var between := Vector3i(Vector3(tail).lerp(Vector3(cell), i / float(distance)).round())
			_place(_target(between))
	_place(cell)
	tail = cell
	if plot.changes.size() != before:
		district.render(cell if not hud.erase else OFF)
	next_frame = true


func end_stroke() -> void:
	var already_drawn := stroke
	if stroke and not plot.changes.is_empty():
		_coach()
	stroke = false
	painted.clear()
	if not plot.close_stroke():
		return
	_after_change(not already_drawn)
	if hud.level < 0 and cursor.y >= 2 and not hud.erase:
		var top := lens.unproject_position(Plot.point(cursor) + Y * U)
		if top.y < 135.:
			lens.centre.y = minf(U * 4., lens.centre.y + U * 1.34)


func _cursor(dx: int, dz: int) -> void:
	keyboard = true
	var offset := Vector3i(Vector3(dx, 0, dz).rotated(Y, lens.side * PI * .5).round())
	cursor = (cursor + offset).clamp(Vector3i(-5, 0, -5), Vector3i(5, 5, 5))
	if lens.zoom > 1.3:
		lens.centre = Plot.point(cursor) * Vector3(.76, 0, .76)
	next_frame = true


func _stamp() -> void:
	keyboard = true
	var cell := _target(cursor)
	stroke_at(cell)
	end_stroke()


func _stick(dt: float) -> void:
	stick_wait -= dt
	for id in Input.get_connected_joypads():
		var axis := Vector2(Input.get_joy_axis(id, JOY_AXIS_LEFT_X), Input.get_joy_axis(id, JOY_AXIS_LEFT_Y))
		if axis.length_squared() < .2:
			continue
		if stick_wait <= 0.:
			stick_wait = .206
			_cursor(roundi(axis.x), roundi(axis.y))
		return
	stick_wait = 0.


func _keys(e: InputEventKey) -> bool:
	if not e.pressed:
		return false
	if e.echo and e.physical_keycode not in [KEY_A, KEY_W, KEY_D, KEY_S]:
		return false
	match e.physical_keycode:
		KEY_Q:
			control("orbit", -1)
		KEY_E:
			control("orbit", 1)
		KEY_C:
			control("centre")
		KEY_V:
			control("mode")
		KEY_SPACE:
			if hud.visiting:
				visitors.jump(true)
			else:
				_stamp()
		_:
			if hud.visiting:
				match e.physical_keycode:
					KEY_B:
						control("dance")
					KEY_G:
						control("guide")
					KEY_F:
						control("fetch")
					KEY_X:
						control("use")
					_:
						return false
			else:
				match e.physical_keycode:
					KEY_A:
						_cursor(-1, 0)
					KEY_D:
						_cursor(1, 0)
					KEY_W:
						_cursor(0, -1)
					KEY_S:
						_cursor(0, 1)
					KEY_R:
						control("rotate")
					KEY_Z:
						control("redo" if e.shift_pressed else "undo")
					KEY_Y:
						control("redo")
					KEY_X:
						control("erase")
					KEY_PAGEUP:
						control("layer", 1)
					KEY_PAGEDOWN:
						control("layer", -1)
					_:
						return false
	return true


func _pad(e: InputEventJoypadButton) -> bool:
	if e.button_index == JOY_BUTTON_LEFT_STICK and hud.visiting:
		visitors.jump(e.pressed)
		return true
	if not e.pressed:
		return false
	match e.button_index:
		JOY_BUTTON_LEFT_SHOULDER:
			control("orbit", -1)
		JOY_BUTTON_RIGHT_SHOULDER:
			control("orbit", 1)
		JOY_BUTTON_RIGHT_STICK:
			control("mode")
		JOY_BUTTON_X:
			if hud.visiting:
				control("use")
			else:
				_stamp()
		JOY_BUTTON_Y:
			control("fetch" if hud.visiting else "undo")
		_:
			return false
	return true


func _input(e: InputEvent) -> void:
	if not ready_to_play:
		return
	if e is InputEventJoypadButton:
		hud.controller = true
		if (
			e.button_index
			in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]
		):
			if e.pressed:
				joy_navigation[e.button_index] = true
			else:
				joy_navigation.erase(e.button_index)
		if not UI.pad and get_viewport().gui_get_focus_owner() == null:
			UI.pad = true
			if hud.modal.is_empty():
				UI.focus(hud.mode if hud.visiting else hud.pickers[hud.choice % 6])
	elif e is InputEventMouseButton:
		UI.pad = false
		hud.controller = false
	elif e is InputEventKey:
		hud.controller = false
	var used := false
	if e.is_action_pressed("ui_cancel") and lifted >= 0:
		_put_away()
		used = true
	elif e.is_action_pressed("ui_cancel"):
		if hud.modal == "welcome":
			control("home")
		elif not hud.modal.is_empty():
			control("close")
		elif hud.visiting:
			control("mode")
		elif hud.erase:
			control("erase")
		else:
			end_stroke()
			return
		used = true
	elif not hud.modal.is_empty():
		return
	elif e is InputEventKey:
		if e.physical_keycode == KEY_SPACE and not e.pressed:
			visitors.jump(false)
		used = _keys(e)
	elif e is InputEventJoypadButton:
		used = _pad(e)
	elif e is InputEventJoypadMotion and e.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		used = true
	elif e is InputEventMouseButton and not e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT and stroke:
			end_stroke()
			used = true
		if e.button_index in [MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_RIGHT]:
			dragging = false
	if used and is_inside_tree():
		get_viewport().set_input_as_handled()


func _unhandled_input(e: InputEvent) -> void:
	if not ready_to_play or not hud.modal.is_empty() or lifted >= 0:
		return
	if e is InputEventMouseMotion:
		pointer = e.position
		keyboard = false
		if dragging and not hud.visiting:
			lens.pan(e.relative)
		if not hud.visiting and stroke and not _blocked(pointer):
			stroke_at(district.pick(pointer, lens, hud.erase, Plot.KIT[hud.choice]))
		next_frame = true
	elif e is InputEventMouseButton and e.pressed:
		pointer = e.position
		keyboard = false
		if _blocked(pointer):
			return
		match e.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				control("zoom", 1)
			MOUSE_BUTTON_WHEEL_DOWN:
				control("zoom", -1)
			MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_RIGHT:
				dragging = true
			MOUSE_BUTTON_LEFT:
				if hud.visiting:
					visitors.tap(pointer, lens)
				else:
					stroke_at(district.pick(pointer, lens, hud.erase, Plot.KIT[hud.choice]))
		get_viewport().set_input_as_handled()
