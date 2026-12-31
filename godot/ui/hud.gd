extends Control

signal command(kind: String)

const UI := preload("res://ui/kit.gd")
var amount: Label
var progress: Panel
var tip: Label
var bubble: Panel
var greeting: Panel
var close: Button
var route: Button
var near := false
var caption: Label
var stage_line: Label
var magnet_button: Button
var seconds := 0.0
var ttl := 0.0
var msg := ""
var flight := false
var wingmates := 0
var gadget_label := ""
const Gadget := preload("res://flight/gadget.gd")
var free := false
var testing := false
var approach_message := ""


func key(kind: String) -> Callable:
	return command.emit.bind(kind)


func setup(
	is_flight: bool,
	is_free: bool,
	where: String,
	total: int,
	step: int,
	objective: String,
	gadget: int = 0,
	trial: bool = false
) -> void:
	flight = is_flight
	free = is_free
	testing = trial
	var plaque := UI.panel(self, Rect2(29, 25, 427, 88), Color("081539e0"), Color("668ddb"), 31, 2)
	UI.icon(plaque, Rect2(20, 21, 45, 45), "Rocket" if flight else "PawPrint", UI.GOLD)
	UI.label(plaque, Rect2(84, 4, 311, 42), where, 32, Color.WHITE, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT)
	stage_line = UI.label(plaque, Rect2(85, 44, 317, 33), "", 24, UI.PALE, UI.BODY, HORIZONTAL_ALIGNMENT_LEFT)
	update_stage(step, objective)
	var wallet := UI.panel(self, Rect2(1259, 26, 191, 73), Color("081539e0"), UI.LINE, 34, 2)
	UI.art(wallet, Rect2(12, 7, 59, 59), "spark")
	amount = UI.label(wallet, Rect2(75, 0, 96, 72), str(total), 37, Color.WHITE, UI.TITLE)
	UI.button(self, Rect2(1480, 26, 80, 74), "", key("pause"), "Pause", "dark", 35, "Pause").focus_mode = FOCUS_NONE
	if flight:
		if not free:
			approach_message = "Coming in to land at %s!" % where
		var frame := UI.panel(self, Rect2(540, 45, 521, 22), Color("081738cc"), Color("6b96d0"), 11, 2)
		progress = UI.panel(frame, Rect2(4, 4, 13, 14), UI.MINT, Color.TRANSPARENT, 8, 0)
		UI.icon(frame, Rect2(500, -14, 50, 50), "Flag", UI.GOLD)
		gadget_label = Gadget.LABELS[gadget]
		magnet_button = UI.button(
			self, Rect2(1268, 773, 293, 85), gadget_label, key("magnet"), Gadget.SYMBOLS[gadget], "gold", 39
		)
		var text := magnet_button.get_node("Caption") as Label
		text.position.x = 76.
		text.size.x = 201.
		magnet_button.get_child(0).position.x = 25.
		magnet_button.focus_mode = FOCUS_NONE
		if UI.controller:
			hint("Steer with the left stick. Press A for %s!" % gadget_label)
		else:
			hint("Steer with a drag or the arrows. Tap %s or press Space!" % gadget_label)
		ttl = 8.0
	else:
		var jump := UI.button(
			self, Rect2(979, 780, 216, 78), "Jump", Callable(), "ArrowUpFromDot", "blue", 35, "Hold to glide"
		)
		jump.button_down.connect(key("jump"))
		jump.button_up.connect(key("release"))
		jump.focus_mode = FOCUS_NONE
		nearby(false)
	bubble = UI.panel(self, Rect2(38, 777, 874, 83), Color("081539e0"), Color("6886d2"), 31, 2)
	UI.art(bubble, Rect2(-20, -20, 113, 113), "bit")
	tip = UI.label(
		bubble, Rect2(115, 6, 735, 71), msg, 29, Color.WHITE, UI.BODY, HORIZONTAL_ALIGNMENT_LEFT, true
	)
	UI.arrive(bubble)
	UI.arrive(plaque, 0, -12)


func update_stage(step: int, objective: String) -> void:
	if not stage_line:
		return
	if flight:
		stage_line.text = (
			"Test flight   •   Back to hangar" if testing else ("Free flight" if free else objective)
		)
	else:
		stage_line.text = "Station %d of 3" % (step + 1) if free else "%d / 3    %s" % [step + 1, objective]


func nearby(enabled: bool) -> void:
	near = enabled
	if is_instance_valid(route):
		route.hide()
		route.queue_free()
	route = UI.button(
		self,
		Rect2(1219, 774, 344, 86),
		"Use station" if near else "Guide me",
		key("walk"),
		"PawPrint" if near else "Navigation",
		"gold",
		39
	)
	route.focus_mode = FOCUS_NONE


# Keep Bit’s hint current underneath Pip’s two short captions.
func welcome(rescue: bool) -> void:
	end_welcome()
	bubble.hide()
	greeting = UI.panel(self, bubble.get_rect(), UI.NAVY, UI.GOLD, 31, 2)
	UI.art(greeting, Rect2(-20, -20, 113, 113), "pip")
	var first := (
		"We’ve landed in Skygrove! Sunny’s lost in these trees."
		if rescue else "We’ve landed! Follow the sparks to the gold paw."
	)
	var next := (
		"Follow the sparks to the gold paw.\nSolve the puzzle to light the bridge!"
		if rescue else "Each puzzle opens more of the island."
	)
	var line := UI.label(
		greeting, tip.get_rect(), first, 29, Color.WHITE, UI.BODY, HORIZONTAL_ALIGNMENT_LEFT, true
	)
	var sequence := greeting.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	sequence.tween_interval(4.35)
	sequence.tween_callback(line.set_text.bind(next))
	sequence.tween_interval(5.65 if rescue else 3.65)
	sequence.tween_callback(end_welcome)


func end_welcome() -> void:
	if greeting:
		greeting.hide()
		greeting.queue_free()
		greeting = null
		bubble.show()


func hint(text: String) -> void:
	msg = text
	if tip:
		tip.text = text
		if not greeting:
			bubble.show()


func notice(text: String, duration: float = 3.2) -> void:
	if tip:
		tip.text = text
		if not greeting:
			bubble.show()
		ttl = duration


func change(value: float) -> void:
	progress.size.x = clampf(value * 513, 12.0, 513.0)
	if value >= .92 and approach_message:
		notice(approach_message, 6.)
		approach_message = ""


func gain(total: int) -> void:
	amount.text = str(total)
	if not UI.reduced:
		amount.scale = Vector2.ONE * 1.14


func event(kind: String) -> void:
	match kind:
		"fork":
			if testing:
				notice("Pick a ring. You’ll fly back to Build ship!", 4.)
			elif free:
				notice("Pick a ring. Gold brings a friend. Blue gives a boost!", 4.)
			else:
				notice("Both rings lead to the island. Gold brings a friend!", 4.0)
		"buddy":
			wingmates += 1
			notice(
				(
					"One flying friend! +3 sparks"
					if wingmates == 1
					else "%d flying friends! +3 sparks" % wingmates
				)
			)
		"arrival":
			if free:
				notice("Test complete! Back to Build ship." if testing else "Nice flying! Free flight complete.")
		"magnet":
			seconds = 4.0
			notice("The magnet pulls in nearby sparks.", 3.1)
		"turbo":
			seconds = 4.
			notice("Rainbow rush! Your extra engines are on.")
		"squad":
			seconds = 4.
			notice("Wing bots out! Each spark is worth two.")
		"spring":
			notice("Hold Jump to glide through the air.", 3.0)


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	if amount and amount.scale.x > 1:
		amount.scale = amount.scale.move_toward(Vector2.ONE, delta)
	if seconds > 0:
		seconds = maxf(0, seconds - delta)
		magnet_button.get_node("Caption").text = gadget_label if seconds == 0 else "On  %ds" % ceili(seconds)
		magnet_button.theme_type_variation = &"GoldDeck" if seconds == 0 else &"MintDeck"
	if ttl > 0:
		ttl -= delta
		if ttl <= 0:
			if flight:
				bubble.hide()
			else:
				tip.text = msg
