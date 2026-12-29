extends SceneTree
## --script res://workbench/test/shots.gd -- <output_directory> blocks coins clock ...

const Bench = preload("res://workbench/workbench.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1600, 900)
	var card := ColorRect.new()
	card.size = Vector2(1600, 900)
	card.color = Color("0d2359")
	root.add_child(card)
	var args := OS.get_cmdline_user_args()
	var bench := Bench.new()
	bench.position = Vector2(100, 200)
	root.add_child(bench)
	var stress := args.has("--stress")
	for i in range(1, args.size()):
		if args[i] == "--stress":
			continue
		bench.configure(args[i], true)
		if stress:
			_set_stress(bench, args[i])
		await process_frame
		await RenderingServer.frame_post_draw
		var crop := root.get_texture().get_image().get_region(Rect2i(100, 200, 1400, 528))
		var code := crop.save_png(args[0].path_join("workbench-%s.png" % args[i]))
		if code != OK:
			push_error("Cannot save image for " + args[i])
			quit(1)
			return
	quit()


func _set_stress(bench: Bench, kind: String) -> void:
	var tool := bench.current
	match kind:
		"blocks":
			tool.state.digits = [20, 19, 39]
		"coins":
			tool.state.counts = [4, 10, 7, 3, 5, 23, 8]
		"clock":
			tool.state.time = 1439
			tool.state.military = true
		"fractions":
			tool.state.rows = [
				[true, true, true, true, false, false, true, true, true, false, true, true], [true, false]
			]
		"line":
			tool.state = {
				"start": 1100,
				"value": 700,
				"unit": 100,
				"left": 300,
				"trail": [1100, 1000, 900, 800, 700],
				"hops": 4
			}
		"groups":
			tool.state = {"mats": [0, 1, 2, 3, 4, 5, 6, 8, 10, 11, 12, 14], "spare": 29}
	tool._sync()
	tool.focus_first()
