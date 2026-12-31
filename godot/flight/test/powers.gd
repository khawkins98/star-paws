extends SceneTree
## Launch using the inspected ship with each of the three active powers.
const Game := preload("res://game/game.tscn")
const Launch := preload("res://flight/launch.gd")
const Flight := preload("res://flight/flight.gd")
const Gear := preload("res://flight/gadget.gd")
var problems := 0
var checks := 0
var shots := ""
var game: Node


func _initialize() -> void:
	if OS.get_cmdline_user_args():
		shots = OS.get_cmdline_user_args()[0]
	_run.call_deferred()


func _test(condition: bool, note: String) -> void:
	checks += 1
	if not condition:
		problems += 1
		printerr(note)


func _take(name: String) -> void:
	if not shots or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var pic := root.get_texture().get_image()
	_test(pic.save_jpg(shots.path_join(name + ".jpg"), .90) == OK, "shot " + name)


func _run() -> void:
	game = Game.instantiate()
	game.pilot.path = "user://launch-%s.json" % OS.get_process_id()
	game.pilot.can_write = false
	root.add_child(game)
	await process_frame
	game.pilot.start(0)
	var scores := []
	var elapsed := []
	for i in 3:
		game.pilot.set_phase("brief")
		game._resume_story()
		await process_frame
		var viewport: Launch
		for child in game.pages.get_child(0).get_children():
			if child is Launch:
				viewport = child
		_test(viewport != null, "live launch pad")
		_test(root.gui_get_focus_owner().accessibility_name == "Fly!", "immediate launch available")
		viewport.keys[i].pressed.emit()
		_test(i == game.pilot.gadget and i == viewport.gear.type, "preview chosen")
		await create_timer(.62).timeout
		await _take("brief%d" % i)
		game.intro_time = -5000
		game._go("advance")
		var craft: Flight = game.world
		craft.set_process(false)
		_test(craft.hardware.type == i, "power launched")
		_test(game.hud.gadget_label == Gear.LABELS[i], "button label")
		var base: int = game.pilot.sparks
		var n := 0
		var pulses := 0
		var samples := []
		craft.spark.connect(func(value: int) -> void: samples.append(value))
		while craft._ending < .5 and n < 1500:
			n += 1
			if n % 140 == 1:
				pulses += 1
				game.hud.magnet_button.pressed.emit()
				_test(is_equal_approx(craft._activated, craft.elapsed), "activated by HUD")
				_test(game.hud.seconds > 0., "countdown visible")
			craft._process(1. / 30.)
			if n == 45:
				await _take("gear%d" % i)
		scores.append(game.pilot.sparks - base)
		elapsed.append(craft.elapsed)
		_test(craft.distance >= Flight.Route.LENGTH, "arrives")
		_test(samples.has(2) == (i == Gear.BOTS), "only bots double")
		_test(pulses > 3, "repeat use")
		var destination: Node3D = game._destination
		_test(is_instance_valid(destination) and not destination.is_inside_tree(), "island stays inactive in flight")
		if i == 0:
			game._go("home")
			_test(not is_instance_valid(destination), "abandoning a flight frees its island")
		elif i == 1:
			game.pilot.options.reduced = true
			game._land(craft)
			_test(not is_instance_valid(destination) and game.world.reduced, "landing uses updated settings")
			game.pilot.options.reduced = false
	_test(elapsed[1] < elapsed[0] - 5., "turbo shortens flight")
	_test(scores[2] > scores[0], "helper robots collect extra light")
	game._test_flight()
	game.world.progress.emit(.5)
	_test(game._destination == null, "hangar test flights do not build an island")
	_test(game.hud.testing and game.hud.stage_line.text.contains("hangar"), "test flight destination")
	game.hud.event("fork")
	_test(game.hud.tip.text.contains("Build ship"), "no false island promise")
	game._land(game.world)
	_test(game.screen == "hangar", "return to hangar")
	await preload("res://smoke/teardown.gd").close(game)
	print("POWERS ", checks, " checks, ", scores, " sparks, ", elapsed, " seconds, ", problems, " failures")
	quit(1 if problems else 0)
