extends SceneTree

const Game = preload("res://courier/courier.tscn")
const Courier = preload("res://courier/courier.gd")
const Order = preload("res://courier/order.gd")
const Showcase = preload("res://courier/showcase.gd")

var game: Courier
var failures := 0
var sparks := 0
var exits := 0
var cues: Array[int] = []
var lessons: Array[String] = []
var saved: Dictionary = {}
var prefix := ""


func _initialize() -> void:
	call_deferred("_start")


func _new(config: Dictionary) -> void:
	if is_instance_valid(game):
		root.remove_child(game)
		game.queue_free()
	game = Game.instantiate()
	config["sparks"] = sparks
	game.configure(config)
	game.reward.connect(func(amount: int) -> void: sparks += amount)
	game.changed.connect(func(data: Dictionary) -> void: saved = data)
	game.speech.connect(func(cue: int) -> void: cues.append(cue))
	game.narrated.connect(func(key: String) -> void: lessons.append(key))
	game.back.connect(func() -> void: exits += 1)
	root.add_child(game)


func _capture(tag: String) -> void:
	if prefix.is_empty():
		return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(prefix + tag + ".png")


func _advance(seconds := .68) -> void:
	for tick in ceili(60 * seconds):
		game.stage._physics_process(1.0 / 60)


func _start() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		prefix = args[0]
	_new({})
	_check(cues == [63] and game.menu.visible, "opening voice")
	await _capture("Intro")
	game._intro_done()
	_check(cues == [63, 0], "opening stops")
	_check(lessons == ["cargo-ask"], "the first order speaks after the opening")
	await _capture("Lift")
	_check(game.stage.angle > 0 and game.stage.pan(1).y > game.stage.pan(2).y, "heavy pan drops")
	game._jobs()
	for chapter in 4:
		game._review(chapter)
		_check(lessons.back() == Courier.EXAMPLES[chapter], "worked example %d" % chapter)
		_check(game.menu.visible and game.book.opened == [0], "examples preserve course progress")
	game._return()
	var original := game.loadout
	# Reproduce the teacher's 3 kg on both pans for a 2 kg job.
	game._lift(3)
	game._place(2)
	_advance()
	game._lift(1)
	game._place(1)
	_advance()
	_check(
		"Each pan has 1 kg too much" in game._line.text and "Level!" in game._info.text,
		"balanced beyond target"
	)
	await _capture("Over")
	for i in 2:
		game._travel()
		_advance()
	_check(game.loadout == original and game.history.is_empty(), "restore after overloading")
	var from := game.stage.centres[1]
	var right := game.stage.pan(2)
	# Pointer tap, then a different tap to set down.
	game._press(from)
	game._release(from)
	_check(game.stage.held == 1 and original == game.loadout, "select only")
	_advance()
	await _capture("Lifted")
	game._press(right)
	game._release(right)
	_check(game.stage.totals.y == 0 and game.stage.moving(), "wait for impact")
	_advance()
	_check(game.loadout == "LR.." and game.stage.totals.y == 1, "drop on right")
	game._hint.press()
	_check(game.stage.help.x >= 0 and "1 kg" in game._line.text, "hint explains the new board")
	_check(lessons.back() == "cargo-help", "spoken balance hint")
	_check(saved.assisted == [0] and saved.hints.is_empty(), "pending hint")
	game._send_load()
	_check(sparks == 0 and not game.book.receipt, "unbalanced load never dispatches")
	game._undo.press()
	_advance()
	_check(game.loadout == original and game.history.is_empty(), "undo")
	# A drag outside the stage and a focus loss both recover the parcel.
	game._press(from)
	game._dragging = true
	game._release(Vector2(801, 23))
	_advance()
	_check(game.stage.held < 0 and game.loadout == original, "release outside")
	game._press(from)
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_advance()
	_check(game.stage.held < 0 and game.loadout == original, "lost focus")
	game._press(game.stage.centres[2])
	game._dragging = true
	game.stage.drag(right)
	game._release(right)
	_advance()
	_check(game.order.matches(game.loadout) and game._send.visible, "drag onto pan")
	await _capture("Ready")
	# Go to free play while an order is waiting, then restore it from JSON.
	game._sandbox.press()
	game._lift(3)
	game._place(1)
	_advance()
	var free_state := game.loadout
	for i in [0, 1, 2]:
		game._lift(i)
		game._place(1)
		_advance()
	_check(game._full and game.loadout.count("L") == 3 and "Three" in game._info.text, "pan capacity")
	game._travel()
	_advance()
	game._travel()
	_advance()
	_check(game.loadout == free_state, "undo after full pan")
	game._swap.press()
	_check(game.menu.visible, "teach grams before free set")
	game._taught(2)
	game._swap.press()
	_check(game.menu.visible, "teach mixed units before free set")
	game._taught(3)
	game._swap.press()
	_check(game.loadout == free_state, "preserve the dock")
	game._journey.press()
	_check(game.order.index == 0 and game.order.matches(game.loadout), "resume pending order")
	game._send.press()
	game._send_load()
	_check(game.book.receipt and sparks == Courier.REWARD, "dispatch is atomic")
	_check(
		saved.hints == {"0": true} and saved.sent == {"0": "L.R."} and saved.assisted.is_empty(),
		"receipt includes hint and actual layout"
	)
	_new({"data": JSON.parse_string(JSON.stringify(saved)), "reduced": true, "can_save": false})
	_check(game.stage.sent and game._next.visible and "visit" in game._title.text, "resume receipt")
	_check(game._mystery.visible and not game._mystery.disabled and game._score.visible, "receipt shortcuts")
	_check(game._spark_count.text == str(sparks), "resume spark count")
	_souvenirs(1)
	await _capture("Receipt")
	game._mystery.press()
	_focused_button()
	_check(game.order.mystery, "enter mystery from a receipt")
	_souvenirs(0)
	game._journey.press()
	_check(game._received() and game._next.visible and sparks == Courier.REWARD, "recover same receipt")
	game._open_job(0)
	_check(game.loadout == original, "fresh replay")
	game._lift(2)
	game._place(1)
	_advance()
	_check(
		saved.hints == {"0": true} and saved.sent == {"0": "L.R."},
		"incomplete replay preserves last dispatch"
	)
	game._travel()
	_advance()
	game._lift(2)
	game._place(2)
	_advance()
	game._send.press()
	_advance()
	_check(
		saved.hints == {"0": false} and saved.sent == {"0": "L.R."} and sparks == Courier.REWARD,
		"replay updates hint history"
	)
	game._open_job(0)
	for id in Order.JOURNEY:
		if game.menu.visible:
			game._taught(floori(id / 6.0))
		_check(game.order.index == id and not game.order.sandbox, "progress %d" % id)
		_souvenirs(id)
		if id == 1:
			_check("Which" in game._info.text and "1 kg" not in game._info.text, "invite a prediction first")
		if id in [1, 5, 8, 11, 16, 19, 23]:
			await _capture("Order%02d" % (id + 1))
		for step in 7:
			if game.order.matches(game.loadout):
				break
			game._hint.press()
			var move := game.stage.help
			if move.x < 0:
				_check(false, "hint missing")
				break
			game._parcels[move.x].press()
			game._targets[move.y].press()
			_advance()
		_check(game.order.matches(game.loadout) and game._send.visible, "ready %d" % id)
		if id == 23:
			await _capture("Mixed")
		game._send.press()
		_advance(2.2)
		_souvenirs(id + 1)
		if id == 1:
			_check(game.order.tip in game._line.text, "model both solutions after delivery")
			await _capture("MoonWool")
		_check(sparks == (id + 1) * Courier.REWARD, "only first completion pays")
		if id < 23:
			game._next.press()
	_check(game.stage.sent and game._epilogue.visible and game.stage._whale.awake.visible, "wake Nori")
	await _capture("Final")
	_check(game.book.completed.size() == 24 and saved.completed.size() == 24, "all completions persist")
	_new({"data": JSON.parse_string(JSON.stringify(saved))})
	_check(game._epilogue.visible and game.stage._whale.awake.visible, "restore the final screen")
	_souvenirs(24)
	game._end.press()
	_check(game.order.sandbox and game.loadout == free_state, "return to sandbox")
	_souvenirs(0)
	game._leave()
	_check(exits == 1, "back")
	for key in lessons:
		_check(ResourceLoader.exists("res://assets/audio/lessons/%s.mp3" % key), "recording for " + key)
	cues.clear()
	lessons.clear()
	_new({"can_hear": false, "data": {"active": 20.0, "opened": []}})
	_check(cues.is_empty(), "muted opening")
	await _capture("QuietIntro")
	game._intro_done()
	_check(game.menu.visible and not game._hud.visible, "unit lesson survives a missing bookmark")
	game._taught(3)
	_check(game._hud.visible and game.order.mixed, "continue after unit lesson")
	_check(lessons.is_empty(), "muted lessons stay silent")
	await _mysteries()
	for key in lessons:
		_check(ResourceLoader.exists("res://assets/audio/lessons/%s.mp3" % key), "recording for " + key)
	print(
		"Star Freight • 24 jobs • 3 free sets • 36 weighings • ", sparks, " sparks • ", failures, " failures"
	)
	quit(1 if failures > 0 else 0)


# What is on Nori and beside her must agree with the receipt, even
# after a relaunch, a replay from Jobs, or a switch to an unrelated mode.
func _souvenirs(n: int) -> void:
	var blanket := game.stage._whale.quilt
	var food := game.stage._picnic
	_check(blanket.visible == (n > 0) and blanket.sewn == mini(6, n), "quilt %d" % n)
	if n > 0:
		_check(blanket.clasp.is_visible_in_tree(), "heart clip after first parcel")
		_check(blanket.wool.visible == (n >= 2), "fleece")
		_check(blanket.pillow.visible == (n >= 3), "cloud")
		_check(blanket.warm.visible == (n >= 4) and blanket.cool.visible == (n < 4), "colour change")
		_check(blanket.fringe.visible == (n >= 5), "tassel")
		_check(blanket.stars.visible == (n >= 6), "star pattern")
	_check(food.visible == (n >= 7) and game.stage._planet.visible == (n < 7), "orbital shelf %d" % n)
	if n < 7:
		return
	if n < 12:
		_check(food.oven.is_visible_in_tree() and food.fire.visible == (n >= 8), "spark stones")
		_check(food.iron.visible == (n >= 9), "oven shelf")
		_check(food.mixer.visible == (n == 10) and food.dough.visible == (n == 11), "dough")
		return
	_check(food.platter.is_visible_in_tree() and food.rolls.size() == 2, "breakfast")
	for bun in food.rolls:
		_check(bun.visible == (n < 24), "bun eaten")
	for key: int in food.toppings:
		for pastry: Node3D in food.toppings[key]:
			_check(pastry.is_visible_in_tree() == (n >= key and n < 24), "topping %d" % key)
	_check(food.drops[0].visible == (n == 14), "berry trail")
	_check(food.wings[0].visible == (n >= 19) and food.jars.visible == (n >= 20), "winged jam tray")
	if n in [19, 20, 21]:
		_check((food.rolls[0].position.y > 0.) == (n < 21), "serve the floating buns")
	_check(food.teapot.visible == (n >= 22) and food.napkins.visible == (n >= 23), "tea and napkins")


func _mysteries() -> void:
	_new({"data": {"opened": [0], "active": 0}})
	game._mystery.press()
	_check(game.menu.visible and not game._hud.visible, "mystery lesson")
	_check(lessons.back() == "cargo-box-example", "worked mystery")
	await _capture("MysteryLesson")
	_focused_button()
	_check(game.order.toy == 0 and game.order.label(0) == "?" and game._hint.visible, "unknown mass")
	_check(lessons.back() == "cargo-box", "mystery task")
	await _capture("Mystery")
	game._press(game.stage.centres[0])
	game._release(game.stage.centres[0])
	_check(game.stage.held == -1 and "mystery" in game._info.text, "parcel stays put")
	game._lift(1)
	game._place(1)
	_advance()
	_check(game.loadout == game.order.base and "mystery" in game._info.text, "reserved pan")
	game._lift(1)
	_check(game._forecast.visible, "optional prediction on tap")
	await _capture("Prediction")
	game._forecast.buttons[2].press()
	_advance()
	_check(
		"left pan is lower" in game._info.text and "heavier than 1 kg" in game._line.text,
		"revision after prediction"
	)
	_check(lessons.back() == "cargo-box-help", "spoken support after an unexpected result")
	await _capture("Evidence")
	game._lift(2)
	game._forecast.buttons[2].press()
	_advance()
	_check("You called it" in game._info.text and "lighter than 3 kg" in game._line.text, "greater than")
	_check("Over 1 kg" in game._task.text and "Under 3 kg" in game._task.text, "clues accumulated")
	_check("2 kg" not in game._info.text + game._line.text + game._task.text, "hidden answer")
	await _capture("Clues")
	game._reveal()
	_check(saved.discoveries.is_empty() and not game.menu.visible, "wait for balance")
	game._balance.press()
	_check(not game.book.mystery and game.order.sandbox, "free play jump")
	game._mystery.press()
	_check(game.loadout == "LRR." and "Under 3 kg" in game._task.text, "free play return")
	game._hint.press()
	_check(saved.cargo_hints == {"0": true} and saved.weighings.is_empty(), "pending help without a result")
	_new({"data": JSON.parse_string(JSON.stringify(saved))})
	game._lift(1)
	game._place(0)
	_advance()
	_check(game._open.visible and saved.weighings.is_empty(), "wait for the seal to open")
	for i in Order.Mystery.SIZE:
		if i in [4, 8]:
			_check(game.menu.visible, "unit intro")
			_focused_button()
		_check(game.order.toy == i and not game.menu.visible, "next mystery %d" % i)
		await _measure(i)
		if i == 0:
			_new({"data": JSON.parse_string(JSON.stringify(saved)), "reduced": true})
			_check(game.menu.visible and game.book.unwrapped == [0], "resumed reveal")
			var pogo := {"target": 2, "grams": false, "loads": ["2 kg"], "lower": 1, "upper": 3, "hint": true}
			_check(game.book.weighings == {"0": pogo}, "review actual Pogo attempt after a restart")
			_check(saved.cargo_hints.is_empty() and saved.hints.is_empty(), "pending help cleared")
			game._toys()
			await _capture("Collection")
			_focused_button()
			_check(game.menu.visible, "visit toy")
		_focused_button()
	_check(game.menu.visible and game.book.discoveries.size() == 12, "full troupe")
	await _capture("Parade")
	_focused_button()
	await _capture("Encore")
	game._toys()
	await _capture("Shelf")
	_check(game.menu.visible and saved.unwrapped.size() == 12, "archive")
	for i in Order.Mystery.SIZE:
		game._select_toy(i)
		for v in range(1, Order.Mystery.PACKINGS):
			var last := game.order.target
			game._repack()
			_check(game.order.toy == i and game.order.target != last, "new measurement")
			_check(game._task.text == game.order.goal(), "repack clears clues")
			_check(game.book.weighing(i).target == last, "pending retry keeps last result")
			if i == 0 and v == 1:
				game._lift(3)
				game._place(2)
				_advance()
			await _measure(i, false)
			if i == 0 and v == 1:
				var direct := {
					"target": 3, "grams": false, "loads": ["3 kg"], "lower": 0, "upper": 0, "hint": false
				}
				_check(game.book.weighing(0) == direct, "a direct match needs neither clues nor a hint")
	_new({"data": JSON.parse_string(JSON.stringify(saved))})
	_check(game.menu.visible and game.book.unwrapped.size() == 12, "all variations restore")
	_check(saved.weighings.size() == 12 and game.book.weighings.size() == 12, "one bounded result per toy")
	game._switch(false)
	_check(game.order.index == 0 and game.loadout == game.order.base, "resume previous delivery")
	_check(sparks == Order.JOURNEY * Courier.REWARD, "toys are free")


func _focused_button() -> void:
	var button := root.gui_get_focus_owner() as Button
	_check(button != null, "focus kept")
	if button:
		button.press()


func _measure(toy: int, snap := true) -> void:
	for step in 7:
		if game.order.matches(game.loadout):
			break
		game._hint.press()
		var move := game.stage.help
		if move.x < 1:
			_check(false, "missing mystery step")
			return
		_focused_button()
		_check(not game._forecast.visible, "one instruction at a time")
		_focused_button()
		_advance()
	_check(game._open.visible and not game._send.visible, "opening after balance")
	_check(game.stage.totals.x == game.stage.totals.y and game.order.target == game.stage.totals.x, "weighed")
	if snap and toy == 11:
		await _capture("Weighed")
	_focused_button()
	_check(toy in game.book.discoveries and toy in saved.unwrapped, "toy in collection")
	_check(game.book.weighing(toy).target == game.order.target, "save this packing on reveal")
	_check(saved.weighings[str(toy)].board == game.loadout, "save actual weights")
	if snap:
		await _capture("Toy%02d" % toy)
		var hero: Showcase
		for node in game.menu.find_children("*", "SubViewport", true, false):
			if node is Showcase:
				hero = node
		_check(hero != null, "working display")
		if hero:
			hero.wind()
			_check(hero._star.toy == toy, "wind-up")
			if toy in [4, 7, 8, 9, 10]:
				# Exercise the bubble jets, painted shell, rotor and wink.
				hero.reduced = false
				hero.wind()
				for tick in 59:
					hero._process(1. / 60.)
				await _capture("ToyAction%02d" % toy)
	await process_frame


func _check(ok: bool, label: String) -> void:
	if not ok:
		if failures < 12:
			push_error(label)
		failures += 1
