extends SceneTree

## Exercise both final words on all 18 stages. For visual QA add
## -- --shots=/existing/folder with optional --still or --motion.
const Theatre := preload("res://theatre/theatre.gd")
const Scripts := preload("res://theatre/scripts.gd")
const UI := preload("res://ui/kit.gd")

var checks := 0
var failures := 0
var shots := ""
var id := -1
var pick := -1
var motion := false
var first := 0
var last := Scripts.PLAYS.size() - 1


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots=") and DisplayServer.get_name() != "headless":
			shots = arg.trim_prefix("--shots=")
		if arg == "--motion":
			motion = true
		if arg == "--still":
			UI.reduced = true
		if arg.begins_with("--id="):
			first = arg.trim_prefix("--id=").to_int()
			last = first
	_run.call_deferred()


func _check(condition: bool, rule: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL at play ", id, " ending ", pick, ". ", rule)


func _capture(frame: int) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var filename := "%02d-%d-%02d.jpg" % [id, pick, frame]
	_check(root.get_texture().get_image().save_jpg(shots.path_join(filename), .95) == OK, "shot")


func _play() -> void:
	var screen := Theatre.new()
	UI.mount(root, screen, UI.SCREEN)
	screen.setup(id, {"picks": [0, 1, pick]})
	var stage := screen.stage
	var cast := stage.encore
	_check(screen.mode == "end" and stage.cue == "curtain", "saved play")
	_check(cast.sets[pick].is_visible_in_tree() and not cast.sets[1 - pick].is_visible_in_tree(), "one set")
	_check(not cast.sets[pick].find_children("*", "GeometryInstance3D", true, false).is_empty(), "staged")
	_check(stage.is_processing() != UI.reduced, "respect still setting")
	if id == 4:
		_check(
			cast.pip.is_visible_in_tree() and cast.carrot.is_visible_in_tree() == (pick == 0), "Pip's snack"
		)
	if id == 17:
		_check(cast.masks.size() == 2, "Luna and the moth")
	screen._watch()
	_check(not cast.is_visible_in_tree(), "opening")
	for i in 4:
		screen._next()
	_check(screen.reading.text == Scripts.PLAYS[id][5][pick] and cast.scene == 2 * id + pick, "spoken branch")
	if not UI.reduced:
		screen._hold()
		var before := stage.elapsed
		await process_frame
		_check(stage.elapsed == before, "hold")
		screen._hold()
	screen._previous()
	_check(not cast.visible and stage.cue == Scripts.action(id, 2, pick), "rewind to duet")
	for mask in cast.masks:
		_check(mask.visible == (stage.cue == "sleep"), "doze off with the line")
	if id == 3:
		_check(
			(
				cast.gloves.size() == 2
				and cast.gloves[0].is_visible_in_tree()
				and cast.gloves[1].is_visible_in_tree()
			),
			"two escaped gloves"
		)
		if shots:
			stage.elapsed = .54
			stage._pose()
			await _capture(22)
	screen._next()
	# Step the stage clock for identical results at every frame rate.
	stage.set_process(false)
	screen.set_process(false)
	var final_pose := cast.transform
	var amount := {11: 6, 26: 4, 28: 5}.get(cast.scene, 0) as int
	var seen := 0
	for frame in 21:
		stage.elapsed = frame * .05
		stage._pose()
		_check(cast.transform.is_finite() and cast.mover.transform.is_finite(), "valid transforms")
		if UI.reduced:
			_check(cast.transform == final_pose, "still")
		if amount:
			var now := 0
			for mark in cast.marks:
				now += int(mark.is_visible_in_tree())
			_check(now >= seen and (now <= seen + 1 or UI.reduced), "count in order")
			seen = now
		if shots and (frame == 20 or motion):
			await _capture(frame)
	_check(seen == amount, "correct count")
	if id == 14 and pick == 0:
		_check(is_equal_approx(cast.mover.rotation.z, -PI / 6.), "five minutes clockwise")
	_check(
		cast.scale.is_equal_approx(Vector3.ONE) and cast.mover.scale.is_equal_approx(Vector3.ONE), "settled"
	)
	if id == 4 and pick == 0:
		# Interrupt Pip in the middle of a bite and rewrite the ending.
		stage.elapsed = .25
		stage._pose()
	stage.play("trail")
	_check(not cast.visible, "clear for trail")
	for glove in cast.gloves:
		_check(not glove.visible, "clear the gloves")
	for mask in cast.masks:
		_check(not mask.visible, "awake on trail")
	stage.curtain(1 - pick)
	_check(cast.sets[1 - pick].is_visible_in_tree() and not cast.sets[pick].visible, "opposite ending")
	if id == 4 and pick == 0:
		_check(is_zero_approx(cast.pip.head.rotation.z), "reset Pip's head for his birthday")
	screen._rewrite()
	_check(not cast.visible, "clear on rewrite")
	screen.queue_free()
	await process_frame


func _run() -> void:
	for index in range(first, last + 1):
		id = index
		for option in 2:
			pick = option
			await _play()
		if shots:
			print("Rendered ", Scripts.PLAYS[id][0])
	print("CURTAIN ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)
