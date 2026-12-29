extends SceneTree
## --script res://radio/test/shots.gd -- path/to/shots 0-story 0-edit 3-sent 12-assist 35-sky

const Radio := preload("res://radio/radio.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1600, 900)
	var args := OS.get_cmdline_user_args()
	for i in range(1, args.size()):
		var params := args[i].split("-")
		var index := params[0].to_int()
		var trip := params[2].to_int() if params.size() > 2 else 0
		var stage := params[1]
		var save := {"version": 1, "index": index, "trip": trip, "stage": stage}
		var radio := Radio.new()
		radio.configure({"data": save, "reduced": true})
		root.add_child(radio)
		if stage == "assist":
			radio._assist()
			radio._assist()
		if stage == "sky":
			radio._launch(0)
		await process_frame
		await RenderingServer.frame_post_draw
		var photo := root.get_texture().get_image()
		if params.has("detail"):
			photo = photo.get_region(Rect2i(44, 133, 390, 237))
		var result := photo.save_png(args[0].path_join("radio-" + args[i] + ".png"))
		if result != OK:
			push_error("Cannot save image " + args[i])
			quit(1)
			return
		radio.queue_free()
		await process_frame
	quit()
