extends SceneTree

## Run with -- --shots=/path/to/existing/folder to see all 18 props.
## Add --turn for a side and back view, or --polish to simulate full lighting.
const Props := preload("res://theatre/props.gd")
const Cast := preload("res://world/companion.gd")
const Blocking := preload("res://theatre/blocking.gd")
var checks := 0
var failures := 0
var shots := ""
var bounds := AABB()
var toys: Array[Node3D] = []


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
	_run.call_deferred()


func _check(condition: bool, id: int, rule: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("Prop ", id, " ", rule)


func _extend(vertices: PackedVector3Array, pose: Transform3D) -> void:
	for vertex in pose * vertices:
		bounds = bounds.expand(vertex)


func _snap(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image.save_png(shots.path_join(name + ".png")) == OK, -1, "save " + name)


func _run() -> void:
	var stage := Node3D.new()
	root.add_child(stage)
	var camera := Camera3D.new()
	camera.set_orthogonal(5.1, .1, 18.)
	camera.position = Vector3(0, 0, 7)
	camera.current = true
	stage.add_child(camera)
	RenderingServer.set_default_clear_color(Color("0b1944"))
	var factory := Props.new()
	var meter := MeasureKit.new()
	var args := OS.get_cmdline_user_args()
	if "--polish" in args:
		meter.lite = false
		meter.opaque.shader = preload("res://world/material.gdshader")
	factory.k = meter
	var sizes: Array[Vector3] = []
	for id in Cast.IDS.size():
		var model := factory.make(id)
		_check(model.get_parent() == null and model.transform == Transform3D.IDENTITY, id, "neutral root")
		var body: Node3D = model.get_child(0)
		bounds = AABB()
		_extend(meter.points, body.transform)
		_extend(factory.b.points, body.transform)
		var size := bounds.size
		var centre := bounds.get_center()
		_check(
			body.get_child_count() > 0 and size.is_finite() and minf(size.x, size.y) > .49 and size.z > .1,
			id,
			"solid form"
		)
		_check(maxf(size.x, size.y) > .95 and size.x <= 1.34 and size.y <= 1.205, id, "size " + str(size))
		_check(absf(centre.x) < .09 and absf(centre.y) < .085, id, "centre " + str(centre))
		_check(size not in sizes, id, "distinct silhouette")
		sizes.append(size)
		if shots:
			print(id, " ", Cast.IDS[id], " ", size, " ", centre)
		stage.add_child(model)
		model.position = Vector3((id % 6 - 2.5) * 1.48, (1. - floori(id / 6.)) * 1.57, 0)
		toys.append(model)
	if shots and DisplayServer.get_name() != "headless":
		root.msaa_3d = Viewport.MSAA_4X
		await _snap("props")
		for model in toys:
			var start := model.position
			Blocking.apply(model, 1, "", 1., false)
			model.position = start
			model.scale = Vector3.ONE
		await _snap("curtain")
		if "--turn" in args:
			for i in 3:
				for model in toys:
					model.rotation = Vector3(-.085, PI * .5 * (i + 1), 0)
				await _snap("turn" + str(i))
	stage.queue_free()
	await process_frame
	print("THEATRE PROPS ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)


# The dummy renderer does not retain MultiMesh transforms. Measure the same
# transformed vertices in both modes, just before the kit batches them.
class MeasureKit:
	extends "res://world/assembly.gd"
	var points := PackedVector3Array()

	func flush(host: Node3D) -> void:
		points.clear()
		for shape in groups:
			var vertices: PackedVector3Array = library[shape].get_mesh_arrays()[Mesh.ARRAY_VERTEX]
			var items: Array = groups[shape]
			for i in range(0, items.size(), 2):
				var pose: Transform3D = items[i]
				points.append_array(pose * vertices)
		super.flush(host)
