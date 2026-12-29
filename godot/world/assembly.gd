extends "res://world/kit.gd"

## The walk uses many different shapes per moving part. Bake these into a
## single coloured mesh per transform, keeping repeated grass, shadows,
## billboards and particles in their existing MultiMeshes.
var geometry: Dictionary = {}
var enamel: ShaderMaterial


func flush(host: Node3D) -> void:
	var shapes := groups.size() - int(groups.has("shadow"))
	if shapes < 2:
		super.flush(host)
		return
	if not enamel:
		enamel = opaque.duplicate()
		enamel.set_shader_parameter("vertex_tints", true)
	var positions := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	var colors := PackedColorArray()
	for key in groups.keys():
		# Large batches render more efficiently as GPU instances.
		if key is String and key == "shadow":
			continue
		var items: Array = groups[key]
		if items.size() > 42:
			continue
		if not geometry.has(key):
			var base: PrimitiveMesh = library[key]
			geometry[key] = base.get_mesh_arrays()
		var surface: Array = geometry[key]
		var p: PackedVector3Array = surface[Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = surface[Mesh.ARRAY_NORMAL]
		var tri: PackedInt32Array = surface[Mesh.ARRAY_INDEX]
		var paint := PackedColorArray()
		paint.resize(p.size())
		for j in range(0, items.size(), 2):
			var transform: Transform3D = items[j]
			var offset := positions.size()
			positions.append_array(transform * p)
			var to_normal := Transform3D(transform.basis.inverse().transposed(), Z)
			normals.append_array(to_normal * n)
			paint.fill(items[j + 1])
			colors.append_array(paint)
			for index in tri:
				indices.append(offset + index)
		groups.erase(key)
	if not positions.is_empty():
		var combined: Array = []
		combined.resize(Mesh.ARRAY_MAX)
		combined[Mesh.ARRAY_VERTEX] = positions
		combined[Mesh.ARRAY_COLOR] = colors
		combined[Mesh.ARRAY_NORMAL] = normals
		combined[Mesh.ARRAY_INDEX] = indices
		var baked := ArrayMesh.new()
		baked.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, combined)
		var stamp := MeshInstance3D.new()
		stamp.mesh = baked
		stamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stamp.material_override = enamel
		host.add_child(stamp)
	super.flush(host)
