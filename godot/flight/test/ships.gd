extends SceneTree

const Ship = preload("res://flight/ship.gd")
const EXAMPLE := "000100000212000011100031113041212140101010"


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var scene := Node3D.new()
	root.add_child(scene)
	root.msaa_3d = Viewport.MSAA_2X
	var camera := Camera3D.new()
	camera.position.z = 10
	camera.fov = 24
	scene.add_child(camera)
	for i in 4:
		var ship := Ship.new()
		ship.configure({"paint": i, "ship": EXAMPLE if i > 1 else ""})
		ship.position = Vector3((i - 1.5) * 1.88, 0, 0)
		ship.scale = Vector3.ONE * 0.47
		ship.rotation = Vector3(-0.49 if i % 2 == 0 else 0.53, PI - 0.42 if i % 2 == 0 else 0.12, -0.07)
		scene.add_child(ship)
		print("Ship ", i, " local bounds ", ship.get_child(0).get_aabb())
	await process_frame
	await RenderingServer.frame_post_draw
	if OS.get_cmdline_user_args().size() > 0:
		root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	quit()
