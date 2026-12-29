extends SceneTree

## Capture each chapter in flight. Optional user args are a filename prefix
## and "low" for the reduced geometry setting used on slower hardware.
const Flight = preload("res://flight/flight.gd")


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	for i in 18:
		var start := Time.get_ticks_msec()
		var scene := Flight.new()
		scene.configure({"episode": floori(i / 3.), "zone": i % 3})
		root.add_child(scene)
		scene.set_process(false)
		scene._adapt = false
		scene.scenery.low_detail = args.has("low")
		var build := Time.get_ticks_msec() - start
		while scene.distance < 79:
			scene._process(0.071)
		await process_frame
		await RenderingServer.frame_post_draw
		if args.size() > 0:
			root.get_texture().get_image().save_png(args[0] + "%02d.png" % i)
		var triangles := Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		print("Zone ", i, " built ", build, " ms, ", triangles, " triangles")
		scene.free()
	quit()
