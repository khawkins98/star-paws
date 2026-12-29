extends SceneTree

## Standalone mode. To save deterministic frames, pass an absolute image prefix,
## episode, zone and leg in -- user arguments. No save data is touched.
const Flight = preload("res://flight/flight.gd")
const EXAMPLE := "000100000212000011100031113041212140101010"
var play: Flight
var total := 0
var boosts := 0


func _initialize() -> void:
	call_deferred("_start")


func _start() -> void:
	var args := OS.get_cmdline_user_args()
	play = Flight.new()
	(
		play
		. configure(
			{
				"episode": int(args[1]) if args.size() > 1 else 0,
				"zone": int(args[2]) if args.size() > 2 else 0,
				"leg": int(args[3]) if args.size() > 3 else 0,
				"ship": EXAMPLE if args.has("custom") else "",
				"reduced": args.has("reduced"),
				"free": args.has("free"),
				"seed": 981,
			}
		)
	)
	play.spark.connect(func(value: int): total += value)
	play.boost.connect(func(): boosts += 1)
	play.event.connect(func(kind: String): print(kind, " t=", snappedf(play.elapsed, 0.01)))
	play.finished.connect(_complete)
	root.add_child(play)
	if args.size() and args[0] != "-":
		play.set_process(false)
		play._adapt = false
		for d in [0, 48, 81, 153, 172, 196, 202, 204, 207, 211, 217, 224, 351, 735, 763, 780]:
			if d == 202:
				play.magnet()
			while play.distance < d:
				play._process(1.0 / 30.0)
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(args[0] + "%03d.png" % d)
			print(
				"t=",
				snappedf(play.elapsed, 0.01),
				" d=",
				d,
				" total=",
				total,
				" triangles=",
				Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
			)
		quit()


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_SPACE:
			play.magnet()
		elif e.keycode == KEY_ESCAPE:
			quit()
		elif e.keycode == KEY_P:
			paused = not paused


func _complete() -> void:
	print("Finished ", play.elapsed, " s, ", total, " sparks, ", boosts, " boosts")
	quit()
