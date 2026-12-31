extends Node

const Pilot := preload("res://game/pilot.gd")
const UI := preload("res://ui/kit.gd")
const Deck := preload("res://ui/deck.tscn")
const HUD := preload("res://ui/hud.tscn")
const Flight := preload("res://flight/flight.tscn")
const Island := preload("res://world/island.tscn")
const Bench := preload("res://workbench/workbench.tscn")
const Puzzle := preload("res://puzzles/station.tscn")
const Hangar := preload("res://hangar/hangar.tscn")
const Journal := preload("res://ui/journal.tscn")
const Crew := preload("res://crew/crew.tscn")
const Locker := preload("res://locker/locker.tscn")
const Theatre := preload("res://theatre/theatre.tscn")
const THEMES := [2, 4, 3, 5]
var journal: Control
var demo := false
var after_demo := false
var new_example := false
var guided_start := false
var support := 0
var pack_step := 0
var seed_index := 0
var tool_view: Control
var tool: String = ""
var tool_states: Dictionary = {}
const TOGGLES := ["mute", "voice", "music", "effects", "assist", "reduced", "window", "automatic_reading"]

@onready var space: Node3D = $World
@onready var sound: Node = $Sound
@onready var pages: Control = $Interface/Pages
@onready var activity: Control = $Interface/Activity
@onready var modal: Control = $Interface/Modal
@onready var toast: Control = $Interface/Toast
var pilot := Pilot.new()
var quality := preload("res://game/render_scale.gd").new()
var screen := ""
var previous_place := "club"
var previous_shelf := ""
var previous_slot := -1
var previous_group := -1
var previous_cursor := 0
var previous_page := 0
var overlay := ""
var detail := 0
var world: Node3D
var _destination: Node3D
var _next_build := .25
var hud: Control
var prev: Control
var free_mode := false
var location := 0
var leg := 0
var test_ship := false
var intro_time := 0
var run_index := 0
var pack: Array[int] = []
var station: Control
var closing := false


func _ready() -> void:
	get_tree().auto_accept_quit = false
	pilot.resume()
	_controller()
	UI.audio = sound.fx
	_apply()
	_deck("home")


func _apply() -> void:
	sound.apply(pilot.options)
	UI.reduced = pilot.options.reduced


func _discard_destination() -> void:
	if _destination:
		_destination.free()
		_destination = null
	_next_build = .25


func _exit_tree() -> void:
	_discard_destination()


func _blank(which: String) -> void:
	_discard_destination()
	get_viewport().disable_3d = false
	tool_states.clear()
	tool_view = null
	get_tree().paused = false
	sound.speak(0)
	screen = which
	pages.show()
	overlay = ""
	for layer in [toast, modal, activity, pages, space]:
		UI.clear(layer)
	for layer in [pages, activity]:
		_enable(layer, true)
	world = null
	hud = null
	prev = null
	station = null


func _deck(which: String, arg: int = 0) -> void:
	if screen == "reward" and which == "home":
		# The player has seen the award and chosen to stop. If the application
		# is interrupted before that decision the reward remains the bookmark.
		_bookmark_next()
	_blank(which)
	detail = arg
	var deck := Deck.instantiate()
	pages.add_child(deck)
	deck.chosen.connect(_go)
	if which in ["story", "brief", "reward", "episode"]:
		sound.score(_track(arg if which == "episode" else pilot.active))
	else:
		sound.score(0)
	intro_time = Time.get_ticks_msec()
	deck.show_page(pilot, which, arg)


func _track(episode: int) -> int:
	return [2, 0, 4, 3, 4, 5][episode]


func _bookmark_next() -> void:
	if pilot.run.at >= 27:
		pilot.set_phase("complete")
	else:
		pilot.set_phase("intro" if int(pilot.run.at) % 9 == 0 else "brief")


func _go(kind: String, arg: int = 0) -> void:
	match kind:
		"play":
			var index := maxi(0, pilot.active)
			if pilot.run.phase == "complete":
				_deck("map")
			else:
				_start(index)
		"start":
			_start(arg)
		"advance":
			if Time.get_ticks_msec() - intro_time < 130:
				return
			match pilot.run.phase:
				"intro":
					pilot.set_phase("brief")
				"brief":
					pilot.set_phase("flight")
				"close":
					pilot.set_phase("reward")
			_resume_story()
		"next":
			_bookmark_next()
			if pilot.run.phase == "complete":
				_deck("map")
			else:
				_resume_story()
		"replay":
			sound.speak(arg)
		"mute":
			_toggle(0)
		"toggle":
			_toggle(arg)
		"quit":
			_finish()
		"credits":
			if overlay == "settings":
				_cover("credits")
				preload("res://ui/credits.gd").show(modal, _settings.bind(0))
			else:
				_blank("credits")
				preload("res://ui/credits.gd").show(pages, _deck.bind("settings"))
		"locker":
			_locker()
		"theatre":
			_theatre(arg)
		"cast":
			_deck("cast", arg)
		"mail":
			_sky_mail()
		"gadget":
			pilot.gadget = arg
			pilot.store()
		"return":
			if overlay == "settings":
				_pause_menu()
			else:
				_deck("home")
		"free":
			test_ship = false
			_free_start(arg)
		"tools":
			_tools(arg)
		"settings":
			if overlay == "pause":
				_settings(0)
			else:
				_deck("settings")
		"home", "episode", "map", "quick", "adventure", "club", "build":
			_deck(kind, arg)
		"build_first":
			_practice([arg] as Array[int], false, false, false, true)
		"project":
			_project(arg)
		_:
			_extras(kind, arg)


func _start(index: int) -> void:
	pilot.start(index)
	_resume_story()


func _resume_story() -> void:
	free_mode = false
	var at := int(pilot.run.at)
	location = pilot.active * 3 + floori(at / 9.0)
	leg = floori(at / 3.0) % 3
	match pilot.run.phase:
		"intro", "close":
			_deck("story")
		"brief":
			_deck("brief")
		"flight":
			_travel(true)
		"walk", "task":
			_travel(false)
		"reward":
			_deck("reward")
			sound.fx("win")
		"complete":
			_deck("map")


func _free_start(arg: int) -> void:
	free_mode = true
	location = arg % 18
	leg = randi_range(0, 2)
	_travel(arg < 18)


# Space the build steps out over the route, after the first frame-time sample.
func _prepare_landing(fraction: float) -> void:
	if fraction < _next_build:
		return
	if not _destination:
		_destination = Island.instantiate()
		_destination.quality = quality
		_destination.configure(pilot.config(pilot.active, int(pilot.run.at)))
	if _destination.prepare_step():
		_next_build += .065
	else:
		_next_build = 2.


func _travel(flying: bool) -> void:
	var landing := screen == "flight" and not flying and not free_mode
	var ship: Node3D = world.ship if landing else null
	var prepared: Node3D
	if landing:
		prepared = _destination
		_destination = null
	_blank("flight" if flying else "walk")
	var ep := floori(location / 3.0)
	var at := (location % 3) * 9 + leg * 3 if free_mode else int(pilot.run.at)
	var config := pilot.config(ep, at, free_mode)
	var zone: Dictionary = pilot.atlas.books[ep].zones[location % 3]
	run_index = ep * 27 + at
	hud = HUD.instantiate()
	pages.add_child(hud)
	hud.command.connect(_hud_command)
	hud.setup(
		flying,
		free_mode,
		zone.name,
		pilot.sparks,
		at % 3,
		zone.legs[leg] if flying else pilot.atlas.items[run_index].title,
		pilot.gadget,
		test_ship
	)
	if flying:
		world = Flight.instantiate()
		world.progress.connect(hud.change)
		if not free_mode:
			world.progress.connect(_prepare_landing)
		world.boost.connect(sound.fx.bind("boost"))
		world.spark.connect(_take)
		sound.score(1)
		if not free_mode and run_index == 0:
			hud.approach_message = "Skygrove ahead! Let’s land and look for Sunny."
			sound.speak(3)
	else:
		# Settings may have changed in the pause menu since the flight began.
		if prepared and prepared.config != config:
			prepared.free()
			prepared = null
		config.at_console = not free_mode and pilot.run.phase == "task"
		world = prepared if prepared else Island.instantiate()
		world.hint.connect(hud.hint)
		world.nearby.connect(hud.nearby)
		world.requested.connect(_station)
		world.friend_found.connect(_friend)
		world.letter.connect(_sky_mail.bind(location))
		world.spark.connect(_pickup)
		sound.score(_track(ep))
	world.event.connect(hud.event)
	world.event.connect(_world_event)
	world.event.connect(sound.fx)
	world.finished.connect(_land.bind(world), CONNECT_DEFERRED | CONNECT_ONE_SHOT)
	world.quality = quality
	world.configure(config)
	space.add_child(world)
	if landing:
		world.touch_down(ship)
		sound.fx("land")
		if at == 0:
			_welcome()
		else:
			hud.notice.call_deferred(zone.goals[leg], 5.0)
	if config.get("at_console", false):
		world.open()


func _welcome() -> void:
	if overlay == "pause":
		_dismiss()
	var rescue := pilot.active == 0
	sound.speak(64 if rescue else 65)
	hud.welcome(rescue)


func _land(old: Node) -> void:
	if not is_instance_valid(world) or world != old:
		return
	if test_ship and free_mode:
		test_ship = false
		_go("hangar")
	elif free_mode:
		_deck("free_done", 0 if screen == "flight" else 1)
		sound.fx("win")
	else:
		if screen == "flight":
			pilot.set_phase("walk")
		_resume_story()


func _take(value: int) -> void:
	pilot.sparks += value
	if not free_mode:
		pilot.run.earned += value
	pilot.store()
	sound.fx("spark")
	hud.gain(pilot.sparks)


func _pickup(id: String, value: int) -> void:
	if not free_mode:
		if id in pilot.run.coins:
			return
		pilot.run.coins.append(id)
	_take(value)


func _friend(id: String) -> void:
	if not id in pilot.friends:
		pilot.friends.append(id)
		pilot.companion = id
		pilot.store()
		UI.sparkle(toast, true)


func _hud_command(kind: String) -> void:
	if not is_instance_valid(world) or overlay != "":
		return
	match kind:
		"magnet":
			world.magnet()
		"walk":
			world.interact()
		"jump":
			world.set_jump_held(true)
		"release":
			world.set_jump_held(false)
		"pause":
			_pause_menu()


func _enable(node: Control, active: bool) -> void:
	node.focus_behavior_recursive = (
		Control.FOCUS_BEHAVIOR_INHERITED if active else Control.FOCUS_BEHAVIOR_DISABLED
	)
	node.mouse_behavior_recursive = (
		Control.MOUSE_BEHAVIOR_INHERITED if active else Control.MOUSE_BEHAVIOR_DISABLED
	)


func _cover(kind: String) -> void:
	if station:
		sound.speak(0)
	if overlay.is_empty():
		prev = get_viewport().gui_get_focus_owner()
	overlay = kind
	get_tree().paused = true
	_enable(pages, false)
	_enable(activity, false)
	UI.clear(modal)
	UI.panel(modal, UI.SCREEN, Color("000521af"), Color.TRANSPARENT, 0, 0).mouse_filter = (
		Control.MOUSE_FILTER_STOP
	)


func _dismiss() -> void:
	if overlay == "tools":
		_keep_work()
	overlay = ""
	UI.clear(modal)
	_enable(activity, true)
	_enable(pages, station == null)
	get_tree().paused = station != null
	if is_instance_valid(prev) and prev.is_visible_in_tree():
		UI.focus(prev)
	elif station:
		# A voice toggle can hide the speaker that opened the pause menu.
		station.restore_focus()
	prev = null


func _pause_menu() -> void:
	_cover("pause")
	sound.speak(0)
	var box := UI.panel(modal, Rect2(362, 88, 876, 728), UI.NAVY, UI.LINE, 41)
	UI.label(box, Rect2(36, 38, 804, 78), "Pit stop", 62, Color.WHITE, UI.TITLE)
	var controls := "Your puzzle will wait for you."
	if UI.controller and not station:
		if screen == "flight":
			controls = (
				"Steer with the left stick or D-pad. Press A to use %s."
				% preload("res://flight/gadget.gd").NAMES[pilot.gadget]
			)
		else:
			controls = "Move with the stick. A jumps. Hold to glide. X finds the station. Y plays catch. RB opens sky mail."
	elif not station:
		controls = (
			(
				"Use the mouse or arrows to steer. Space activates %s."
				% preload("res://flight/gadget.gd").NAMES[pilot.gadget]
			)
			if screen == "flight"
			else "Tap to walk. Space jumps. Hold to glide. E finds the station. F plays catch. M opens sky mail."
		)
	UI.label(box, Rect2(82, 135, 712, 108), controls, 29, UI.PALE, UI.BODY, HORIZONTAL_ALIGNMENT_CENTER, true)
	UI.focus(UI.button(box, Rect2(112, 279, 652, 89), "Keep playing", _dismiss, "Play", "gold", 45))
	if screen == "flight" and not free_mode:
		UI.button(box, Rect2(112, 398, 652, 81), "Land now", _land.bind(world), "MapPin", "blue", 37)
	elif not station and screen == "walk":
		if not free_mode and pilot.run.at == 0:
			UI.button(box, Rect2(112, 398, 310, 81), "Guide me", _skip, "Navigation", "blue", 33)
			UI.button(box, Rect2(453, 398, 311, 81), "Replay Pip", _welcome, "Volume2", "blue", 33)
		else:
			UI.button(box, Rect2(112, 398, 652, 81), "Take me to the station", _skip, "Navigation", "blue", 37)
	elif station and screen == "practice":
		UI.button(
			box,
			Rect2(112, 398, 652, 81),
			"End demo" if demo else "Quick play",
			_go.bind("adult" if demo else "quick"),
			"GraduationCap" if demo else "Zap",
			"blue",
			35
		)
	elif station:
		UI.button(box, Rect2(112, 398, 652, 81), "Back to star map", _go.bind("map"), "Map", "blue", 35)
	UI.button(box, Rect2(112, 513, 310, 82), "Settings", _go.bind("settings"), "Settings", "dark", 32)
	UI.button(box, Rect2(453, 513, 311, 82), "Home", _go.bind("home"), "House", "dark", 32)
	UI.label(
		box,
		Rect2(45, 625, 786, 72),
		(
			"Sparks and story progress save on this device."
			if pilot.saved
			else "Saving is unavailable on this device."
		),
		25,
		UI.MINT
	)
	UI.arrive(box)


func _skip() -> void:
	_dismiss()
	world.guide()


func _toggle(index: int) -> void:
	var key: String = TOGGLES[index]
	if key == "window":
		get_window().mode = (
			Window.MODE_WINDOWED
			if get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
			else Window.MODE_FULLSCREEN
		)
	else:
		pilot.options[key] = not pilot.options[key]
		_apply()
		pilot.store()
		if station:
			station.set_listening(pilot.options.voice and not pilot.options.mute, pilot.options.automatic_reading)
	if overlay == "settings":
		_settings(index)
	elif screen == "home":
		_deck("home")
	else:
		_deck("settings", index)


func _settings(index: int) -> void:
	_cover("settings")
	var deck := Deck.instantiate()
	modal.add_child(deck)
	deck.chosen.connect(_go)
	deck.in_game = true
	deck.show_page(pilot, "settings", index)


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or event is InputEventKey:
		UI.pad = true
		UI.controller = event is InputEventJoypadButton
	elif event is InputEventJoypadMotion and absf(event.axis_value) > .48:
		UI.controller = true
		UI.pad = true
	elif event is InputEventMouseButton:
		UI.controller = false
		UI.pad = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pit_stop"):
		get_viewport().set_input_as_handled()
		_escape()
	elif overlay == "" and screen == "flight" and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_hud_command("magnet")


func _escape() -> void:
	match overlay:
		"credits":
			_settings(0)
		"settings":
			_pause_menu()
		"mail":
			modal.get_child(-1).back()
		"pause", "tools", "draw":
			_dismiss()
		_:
			match screen:
				"credits":
					_deck("settings")
				"episode":
					_deck("map")
				"adult", "topics", "memories":
					journal.back()
				"adventure", "build":
					_deck("quick")
				"cast":
					_deck("club", 4)
				"project":
					_return_from_game()
				"locker", "theatre":
					pages.get_child(0).leave()
				"flight", "walk", "practice":
					_pause_menu()
				"home":
					_deck("settings")
				_:
					_deck("home")


func _station() -> void:
	sound.speak(0)
	hud.end_welcome()
	if pilot.run.phase != "task":
		pilot.set_phase("task")
	_show_task()


func _controller() -> void:
	var keys := {
		"ui_left": JOY_BUTTON_DPAD_LEFT,
		"ui_right": JOY_BUTTON_DPAD_RIGHT,
		"ui_up": JOY_BUTTON_DPAD_UP,
		"ui_down": JOY_BUTTON_DPAD_DOWN,
		"ui_accept": JOY_BUTTON_A,
		"ui_cancel": JOY_BUTTON_B,
		"pit_stop": JOY_BUTTON_START
	}
	for key: String in keys:
		var action := InputEventJoypadButton.new()
		action.device = -1
		action.button_index = keys[key]
		if not InputMap.has_action(key):
			InputMap.add_action(key)
		if not InputMap.action_has_event(key, action):
			InputMap.action_add_event(key, action)


func _show_task(example := -1) -> void:
	var practice := screen == "practice"
	support = 0 if practice else pilot.run.support
	get_tree().paused = true
	_enable(pages, false)
	pages.visible = practice
	if not practice:
		get_viewport().disable_3d = true
		var place: Dictionary = pilot.atlas.books[pilot.active].zones[location % 3]
		UI.art(activity, UI.SCREEN, place.art[0], true)
		hud.hide()
	else:
		run_index = pack[pack_step]
	seed_index = pilot.seed_for(run_index) if practice else pilot.run.seed
	if practice and new_example:
		seed_index = (seed_index + 1) % pilot.atlas.items[run_index].variants.size()
	if practice and example >= 0:
		seed_index = example
	elif practice and guided_start:
		# Match these illustrated lessons even on a returning pilot's save.
		# Ordinary practice and story keep cycling through every variant.
		if run_index == 95:
			seed_index = 2
		elif run_index == 43:
			seed_index = 0
		elif run_index == 111:
			seed_index = 0
	station = Puzzle.instantiate()
	activity.add_child(station)
	station.won.connect(_correct, CONNECT_ONE_SHOT)
	station.assisted.connect(_helped)
	station.onward.connect(_onward, CONNECT_ONE_SHOT | CONNECT_DEFERRED)
	station.command.connect(_assist)
	station.spell = sound.spell
	station.narrate = sound.narrate
	station.sound.connect(sound.fx)
	station.speech.connect(sound.speak)
	station.setup(
		pilot.atlas,
		run_index,
		seed_index,
		not practice and pilot.run.help,
		pilot.options.voice and not pilot.options.mute,
		pack_step if practice else run_index % 3,
		pack.size() if practice else 3,
		practice,
		pilot.options.automatic_reading
	)
	if practice and guided_start:
		station.model_first()

	if practice and demo:
		_demo_tag()


func _demo_tag() -> void:
	var badge := UI.panel(activity, Rect2(365, 853, 870, 44), UI.INK, UI.MINT, 20, 2)
	UI.label(
		badge,
		Rect2(10, 0, 850, 44),
		"Grown-up demo    •    No sparks or entries in Lucian’s log",
		25,
		UI.MINT,
		UI.BOLD
	)


func _assist(kind: String) -> void:
	if overlay:
		return
	match kind:
		"pause":
			_pause_menu()
		"tools":
			_remember_help(Pilot.MATHS_TOOL)
			_tools(_tool_for(pilot.atlas.items[run_index]))
		"draw":
			_remember_help(Pilot.DRAWING)
			_draw_pad()


const TOOLS := ["blocks", "coins", "clock", "fractions", "groups", "line"]


func _tool_for(item: Dictionary) -> int:
	return maxi(0, TOOLS.find(item.get("tool", "blocks")))


func _helped(requested: bool) -> void:
	var flag := Pilot.REQUESTED if requested else Pilot.RETRY
	if station.pip_guide:
		flag |= Pilot.GUIDED
	if station.used_clues:
		flag |= Pilot.CLUES
	_remember_help(flag)


func _remember_help(flag: int) -> void:
	# solve() advances the bookmark before the celebration screen closes.
	# Its tools are for review and cannot alter the next attempt.
	if not station or station.done:
		return
	support |= flag
	if screen != "practice" and pilot.run.support != support:
		pilot.run.support = support
		pilot.run.help = (support & (Pilot.RETRY | Pilot.REQUESTED | Pilot.OLDER_HINT)) != 0
		pilot.store()


func _correct(helped: bool) -> void:
	if screen == "practice" and demo:
		return
	pilot.solve(run_index, seed_index, helped, screen == "practice", support)


func _onward() -> void:
	if not station or not station.done:
		return
	if overlay:
		_dismiss()
	station = null
	get_viewport().disable_3d = false
	tool_states.clear()
	UI.clear(activity)
	pages.show()
	_enable(pages, true)
	get_tree().paused = false
	if screen == "practice":
		pack_step += 1
		if pack_step >= pack.size():
			_summary()
		else:
			_show_task()
	elif is_instance_valid(world):
		hud.show()
		hud.gain(pilot.sparks)
		if (run_index + 1) % 3 != 0:
			run_index += 1
			hud.update_stage(run_index % 3, pilot.atlas.items[run_index].title)
		world.solve()


func _draw_pad() -> void:
	_cover("draw")
	var panel := UI.panel(modal, Rect2(56, 42, 1488, 812))
	UI.label(
		panel,
		Rect2(46, 8, 1211, 158),
		str(station.q.text) + "  " + str(station.q.ask),
		30,
		Color.WHITE,
		UI.BODY,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	var exit := UI.button(panel, Rect2(1343, 43, 86, 78), "", _dismiss, "X", "dark", 38, "Back to puzzle")
	UI.focus(exit)
	var sheet := preload("res://puzzles/pad.gd").new()
	sheet.strokes = station.strokes
	UI.mount(panel, sheet, Rect2(48, 170, 1392, 504))
	sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	for i in 4:
		var btn := UI.button(
			panel,
			Rect2(54 + 108 * i, 702, 89, 72),
			"",
			sheet.select.bind(i),
			"Pencil",
			"dark",
			38,
			"Pen " + str(i + 1)
		)
		btn.get_child(0).modulate = sheet.PALETTE[i]
	UI.button(panel, Rect2(646, 702, 223, 72), "Undo", sheet.undo, "RotateCcw", "blue", 30)
	UI.button(panel, Rect2(894, 702, 236, 72), "Clear", sheet.erase, "Trash2", "dark", 30)
	UI.button(panel, Rect2(1155, 702, 283, 72), "Done", _dismiss, "Check", "gold", 33)


func _keep_work() -> void:
	if is_instance_valid(tool_view):
		sound.speak(0)
		tool_states[tool] = tool_view.current.snapshot()
	tool_view = null


func _tools(which: int) -> void:
	_keep_work()
	_cover("tools")
	var panel := UI.panel(modal, Rect2(47, 22, 1506, 848))
	var title := "Maths workshop" if not station else str(station.q.text) + "  " + str(station.q.ask)
	UI.label(
		panel,
		Rect2(57, 18, 1195, 112),
		title,
		53 if not station else 29,
		Color.WHITE,
		UI.TITLE if not station else UI.BODY,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	var exit := UI.button(panel, Rect2(1284, 39, 167, 71), "Back", _dismiss, "ArrowLeft", "gold", 32)
	var names := ["Blocks", "Coins", "Clock", "Fractions", "Groups", "Line"]
	var glyphs := ["Blocks", "Store", "Clock", "Shapes", "Component", "Ruler"]
	for i in TOOLS.size():
		var tab := UI.button(
			panel,
			Rect2(52 + i * 236, 145, 220, 72),
			names[i],
			_tools.bind(i),
			glyphs[i],
			"mint" if i == which else "blue",
			31
		)
		if i == which:
			UI.focus(tab)
	var bench := Bench.instantiate()
	bench.configure(TOOLS[which], UI.reduced)
	bench.sound.connect(sound.fx)
	if TOOLS[which] == "fractions":
		bench.sound.connect(_fold_voice.bind(bench.current))
	panel.add_child(bench)
	tool = TOOLS[which]
	tool_view = bench
	if tool_states.has(tool):
		bench.current.restore(tool_states[tool])
	elif station:
		bench.for_question(tool, station.q.get("visual", {}))
	bench.position = Vector2(53, 267)
	exit.tooltip_text = "Return to the puzzle" if station else "Quick play"


func _fold_voice(event: String, strip: Control) -> void:
	if strip.folding():
		sound.narrate(strip.fold_cue(event))
	else:
		sound.speak(0)


func _extras(kind: String, arg: int) -> void:
	match kind:
		"hangar":
			_hangar()
		"practice":
			_mix(arg)
		_:
			_archive(kind, arg)


func _project(index: int) -> void:
	var key: String = Pilot.CLUB[index]
	var path := "res://%s/%s.tscn" % [key, key]
	if not ResourceLoader.exists(path):
		return
	var scene: PackedScene = load(path)
	previous_place = screen if screen in ["episode", "quick", "topics", "adult"] else "club"
	previous_page = detail if screen == "episode" else index
	if previous_place in ["adult", "topics"]:
		previous_shelf = journal.section
		previous_group = journal.group_id
		previous_slot = journal.activity.selected()
		previous_cursor = journal.cursor
	_blank("project")
	detail = index
	sound.score(THEMES[index])
	var game := scene.instantiate()
	game.configure(
		{
			"data": pilot.projects.get(key, {}).duplicate(true),
			"outfit": pilot.outfit.duplicate(true),
			"reduced": UI.reduced,
			"can_hear": pilot.options.voice and not pilot.options.mute,
			"can_save": pilot.saved,
			"friends": pilot.friends.duplicate(),
			"selected_friend": pilot.companion,
			"assist": pilot.options.assist,
			"ship": pilot.ship,
			"paint": pilot.paint,
			"sparks": pilot.sparks
		}
	)
	game.changed.connect(_save_project.bind(key))
	game.reward.connect(_bonus)
	game.back.connect(_return_from_game)
	game.sound.connect(sound.fx)
	if game.has_signal("speech"):
		game.connect("speech", sound.speak)
	if game.has_signal("narrated"):
		game.connect("narrated", sound.narrate)
	if game.has_signal("spelling"):
		game.connect("spelling", sound.spell)
	pages.add_child(game)


func _return_from_game() -> void:
	if previous_place in ["adult", "topics"]:
		_go(previous_place)
		if previous_shelf == "games":
			journal._games(previous_page, previous_slot)
		elif previous_shelf == "list":
			journal._list(previous_group, previous_cursor)
		else:
			journal._shelves(1 if previous_page == 1 else 0)
	else:
		_deck(previous_place, previous_page)


func _save_project(data: Dictionary, key: String) -> void:
	pilot.projects[key] = data.duplicate(true)
	pilot.store()


func _bonus(amount: int) -> void:
	pilot.sparks += amount
	pilot.store()


func _locker() -> void:
	var origin := screen
	_blank("locker")
	sound.score(0)
	var room := Locker.instantiate()
	pages.add_child(room)
	room.setup(pilot.outfit, pilot.sparks, UI.reduced, pilot.saved)
	room.sound.connect(sound.fx)
	room.changed.connect(_change_outfit)
	room.back.connect(_deck.bind(origin))


func _change_outfit(value: Dictionary) -> void:
	pilot.outfit = value
	pilot.store()


func _hangar() -> void:
	_blank("hangar")
	sound.score(0)
	var editor := Hangar.instantiate()
	editor.configure(
		{
			"outfit": pilot.outfit.duplicate(true),
			"ship": pilot.ship,
			"draft": pilot.draft,
			"paint": pilot.paint,
			"sparks": pilot.sparks,
			"round": pilot.round,
			"reduced": UI.reduced,
			"paints": pilot.atlas.paints,
			"fleet": pilot.fleet.duplicate(true),
			"can_save": pilot.saved
		}
	)
	editor.changed.connect(_edit)
	editor.sound.connect(sound.fx)
	editor.back.connect(_go.bind("home"))
	editor.test_flight.connect(_test_flight)
	pages.add_child(editor)


func _edit(field: String, value: Variant) -> void:
	if field == "reward":
		pilot.sparks += value
	elif field in Pilot.ADDONS:
		pilot.set(field, value)
	pilot.store()


func _test_flight() -> void:
	test_ship = true
	_free_start(randi_range(0, 17))


func _mix(subject: int) -> void:
	var ids: Array[int] = []
	for i in pilot.atlas.items.size():
		if pilot.atlas.items[i].reading == bool(subject):
			ids.append(i)
	ids.shuffle()
	_practice(ids.slice(0, 3))


func _practice(
	chosen: Array[int], preview: bool = false, change_example: bool = false, handoff: bool = false,
	build_first: bool = false, example := -1
) -> void:
	demo = preview
	after_demo = handoff
	new_example = change_example
	guided_start = build_first
	_blank("practice")
	pack.assign(chosen)
	pack_step = 0
	var ep := floori(pack[0] / 27.0)
	UI.backdrop(pages, pilot.atlas.books[ep].cover, .32)
	sound.score(_track(ep))
	_show_task(example)


func _summary() -> void:
	_blank("summary")
	UI.backdrop(pages, "end", .65)
	sound.fx("win")
	var box := UI.panel(pages, Rect2(325, 142, 950, 603))
	UI.art(box, Rect2(346, -73, 268, 268), "cheer")
	if demo:
		UI.label(box, Rect2(30, 194, 890, 81), "Demo complete", 54, Color.WHITE, UI.TITLE)
		(
			UI
			. label(
				box,
				Rect2(58, 289, 834, 120),
				"Lucian’s log, story and sparks are unchanged. Hand over to Lucian now. His next turn will go in the log.",
				31,
				UI.MINT,
				UI.BODY,
				HORIZONTAL_ALIGNMENT_CENTER,
				true
			)
		)
		UI.focus(
			UI.button(
				box, Rect2(31, 462, 260, 88), "Grown-ups", _go.bind("adult"), "GraduationCap", "dark", 31
			)
		)
		UI.button(
			box,
			Rect2(313, 462, 293, 88),
			"Try the same",
			_practice.bind(pack.duplicate(), false, false, true),
			"Repeat",
			"blue",
			31
		)
		UI.button(
			box,
			Rect2(628, 462, 290, 88),
			"Try another",
			_practice.bind(pack.duplicate(), false, true, true),
			"Play",
			"gold",
			32
		)
		return
	UI.label(box, Rect2(30, 194, 890, 90), "Great work, Captain!", 64, Color.WHITE, UI.TITLE)
	UI.label(box, Rect2(40, 309, 870, 62), "+%d sparks" % (pack.size() * 3), 42, UI.GOLD, UI.TITLE)
	UI.focus(UI.button(
		box, Rect2(59, 440, 397, 95),
		"Build with Pip" if guided_start else "Quick play", _go.bind("build" if guided_start else "quick"),
		"Hand" if guided_start else "Zap", "blue", 38
	))
	UI.button(
		box,
		Rect2(489, 440, 402, 95),
		"Try another" if pack.size() == 1 else "Fresh puzzles",
		_follow_up,
		"Repeat",
		"gold",
		38
	)
	if after_demo:
		UI.button(box, Rect2(26, 22, 282, 65), "Grown-ups", _go.bind("adult"), "GraduationCap", "dark", 31)
	UI.sparkle(pages, true)


func _follow_up() -> void:
	# After building "see", offer the other meaning in a new setting.
	# This is a separate, independent turn with no preselected answer.
	if guided_start and pack == [111] and seed_index == 0:
		_practice([148] as Array[int], false, false, false, false, 0)
	elif guided_start and pack == [43]:
		# Four groups of five distinguish the group count from the share size.
		_practice([43] as Array[int], false, false, false, false, 2)
	else:
		_practice(pack.duplicate(), false, false, after_demo)


func _archive(which: String, arg: int) -> void:
	_blank(which)
	match which:
		"adult", "topics", "memories":
			sound.score(4)
			detail = arg
			journal = Journal.instantiate()
			pages.add_child(journal)
			journal.play.connect(_practice.bind(which == "adult"))
			journal.radio.connect(_project.bind(1))
			journal.clubhouse.connect(_project)
			journal.replay.connect(sound.speak)
			journal.leave.connect(_go.bind(arg))
			journal.open(pilot, which, arg)
		"crew":
			sound.score(2)
			var crew := Crew.instantiate()
			var badges: Array[bool] = []
			for i in 6:
				badges.append(pilot.completed(i))
			crew.configure(
				{
					"friends": pilot.friends.duplicate(),
					"selected_friend": pilot.companion,
					"reduced": UI.reduced,
					"books": pilot.atlas.books,
					"plays": pilot.plays,
					"badges": badges,
					"sparks": pilot.sparks
				}
			)
			crew.back.connect(_go.bind("home"))
			crew.explore.connect(_find_friend)
			crew.chosen.connect(_select_friend)
			crew.direct.connect(_theatre)
			crew.mail.connect(_sky_mail)
			pages.add_child(crew)


func _sky_mail(at: int = -1) -> void:
	if overlay or station or screen not in ["crew", "walk", "club"]:
		return
	if at < 0:
		at = 0
		for i in 18:
			if not pilot.replies.has(str(i)):
				at = i
				break
	if screen == "walk":
		hud.end_welcome()
	_cover("mail")
	sound.speak(0)
	sound.fx("ready")
	var mail := preload("res://sky/post.gd").new()
	UI.mount(modal, mail, UI.SCREEN)
	if pilot.options.voice and not pilot.options.mute:
		mail.narrate = sound.narrate
	mail.saved = pilot.saved
	mail.closed.connect(_close_mail)
	mail.sound.connect(sound.fx)
	mail.sent.connect(
		func(where: int, choice: int) -> void:
			pilot.replies[str(where)] = choice
			pilot.store()
			mail.saved = pilot.saved
	)
	mail.open(at, pilot.replies, pilot.atlas.books)


func _close_mail() -> void:
	_dismiss()
	if screen == "club":
		_deck("club", 5)


func _theatre(id: int) -> void:
	var destination := screen
	_blank("theatre")
	var play := Theatre.instantiate()
	pages.add_child(play)
	play.sound.connect(sound.fx)
	play.recite.connect(sound.stage_line)
	play.hold_voice.connect(sound.hold_line)
	play.saved.connect(_record_show)
	play.back.connect(_close_show.bind(destination, id))
	play.setup(id, pilot.plays.get(str(id), {}))
	sound.score(4)


func _record_show(id: int, data: Dictionary) -> void:
	pilot.plays[str(id)] = data
	pilot.store()
	pages.get_child(0).saved_ok = pilot.saved


func _close_show(destination: String, id: int) -> void:
	if destination == "cast":
		_deck("cast", id)
	elif destination == "crew":
		_archive("crew", 0)
		pages.get_child(0).select_friend(id)
	else:
		_deck("reward")


func _find_friend(place: int) -> void:
	_go("free", place + 18)


func _select_friend(id: String) -> void:
	pilot.companion = id
	pilot.store()
	sound.fx("place")


func _world_event(kind: String) -> void:
	# Keep Pip's directions while walking up to the paw. A discovery that
	# needs the caption space interrupts both the voice and the text.
	if screen == "walk" and hud.greeting and kind in ["clear", "crystal", "secret", "spring"]:
		sound.speak(0)
		hud.end_welcome()
	if kind in ["squad", "turbo"]:
		sound.fx("boost" if kind == "turbo" else "secret")
	if kind == "bridge" and free_mode:
		hud.update_stage(mini(world.stage, 2), "")


func _notification(what: int) -> void:
	if not is_node_ready() or closing:
		return
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			if not get_tree().paused and screen in ["walk", "flight"]:
				_pause_menu()
		NOTIFICATION_WM_CLOSE_REQUEST:
			_finish()


func _finish() -> void:
	if closing:
		return
	closing = true
	sound.quiet()
	get_tree().paused = true
	await get_tree().create_timer(.20, true, false, true).timeout
	get_tree().quit()
