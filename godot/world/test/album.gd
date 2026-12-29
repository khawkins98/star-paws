extends SceneTree
## Capture the real scene behind the game's HUD. Supply an existing scratch
## folder after -- and optional start/end trip numbers (inclusive, from 1).
const Island := preload("res://world/island.gd")
const Scene := preload("res://world/island.tscn")
const Hud := preload("res://ui/hud.tscn")
const DT := 1. / 60.
var island: Island
var where := ""
var id := ""
var errors := 0


func _initialize() -> void:
	exercise.call_deferred()


func advance(frames: int) -> void:
	for i in frames:
		island._physics_process(DT)
		if i % 3 == 0:
			island._process(DT * 3.)


func snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var filename := where.path_join(id + name + ".jpg")
	if root.get_texture().get_image().save_jpg(filename, .92) != OK:
		printerr(filename)
		errors += 1
	print(
		id,
		name,
		" ",
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		" calls, ",
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		" primitives"
	)


func exercise() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		print("Supply a destination and rendering driver for this optional album.")
		quit(0)
		return
	where = args[0]
	var start := clampi(args[1].to_int(), 1, 54) - 1 if args.size() > 1 else 0
	var end := clampi(args[2].to_int(), start + 1, 54) if args.size() > 2 else 54
	var atlas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/atlas.json"))
	var count := 0
	for trip in range(start, end):
		if "--finales" in args and trip % 9 != 8:
			continue
		id = "%02d-" % (trip + 1)
		var before := Time.get_ticks_usec()
		island = Scene.instantiate()
		if "--detailed" in args:
			island.k.lite = false
			island.k.opaque.shader = island.k.Plastic
		island.configure(
			{
				"episode": floori(trip / 9.),
				"zone": floori(trip / 3.) % 3,
				"leg": trip % 3,
				"reduced": "--reduced" in args
			}
		)
		root.add_child(island)
		print(id, "READY ", (Time.get_ticks_usec() - before) / 1000., " ms, ", get_node_count(), " nodes")
		count += 1
		var bar := Hud.instantiate()
		root.add_child(bar)
		bar.setup(false, false, island.b.title, 0, 0, atlas.items[trip * 3].title)
		island.hint.connect(bar.hint)
		island.nearby.connect(bar.nearby)
		island.set_process(false)
		island.set_physics_process(false)
		for i in 10:
			await process_frame
		advance(204)
		await snap("approach")
		var probe := island.cam.unproject_position(island.relay.focus(0))
		island.step_towards(probe)
		advance(47)
		await snap("catch")
		advance(97)
		if "--results" in args:
			await snap("caught")
		if island.relay.catches != 1:
			printerr("No catch at ", id)
			errors += 1
		for index in 3:
			island.guide()
			for i in 240:
				if island.pending:
					break
				advance(3)
			if not island.pending:
				printerr("No station at ", id, index)
				errors += 1
				break
			await snap("%d-wait" % index)
			if index < 2:
				bar.update_stage(index + 1, atlas.items[trip * 3 + index + 1].title)
			island.solve()
			advance(15)
			await snap("%d-pop" % index)
			advance(75)
			await snap("%d-awake" % index)
			if trip % 9 == 8 and index == 2:
				advance(40)
				await snap("finale")
		bar.queue_free()
		island.queue_free()
		await process_frame
	print("Finished ", count, " trips. Errors ", errors)
	quit(1 if errors else 0)
