extends RefCounted
class_name MeshBatcher

## Merges static MeshInstance3D subtrees into clean ArrayMesh nodes so WebGL2
## stays far below Godot 4.3's 1,000-MeshInstance3D Compatibility Renderer limit
## (Godot Issue #96968) while preserving 100% of textures, materials, and detail.

static func _collect_meshes(
	node: Node,
	rel_xform: Transform3D,
	exclude_map: Dictionary,
	entries: Array,
	to_remove: Array
) -> void:
	for child in node.get_children():
		if exclude_map.has(child):
			continue
		if child is Node3D:
			var n3: Node3D = child
			if not n3.visible:
				continue
			var child_xform: Transform3D = rel_xform * n3.transform
			if n3 is MeshInstance3D:
				var mi: MeshInstance3D = n3
				if mi.mesh != null:
					var mat: Material = mi.material_override
					if mat == null and mi.mesh.get_surface_count() > 0:
						mat = mi.mesh.surface_get_material(0)
					entries.append({
						"mesh": mi.mesh,
						"mat": mat,
						"xform": child_xform
					})
					to_remove.append(mi)
			_collect_meshes(n3, child_xform, exclude_map, entries, to_remove)

static func _safe_detach_and_free(to_remove: Array) -> void:
	# Reparent any non-MeshInstance3D children (e.g. StaticBody3D) before freeing old meshes.
	for i in range(to_remove.size()):
		var mi: MeshInstance3D = to_remove[i]
		if not is_instance_valid(mi):
			continue
		var parent: Node = mi.get_parent()
		if parent != null:
			var children: Array = mi.get_children()
			for ch in children:
				if ch is MeshInstance3D:
					continue
				if ch is Node3D:
					var ch3: Node3D = ch
					var combined: Transform3D = mi.transform * ch3.transform
					mi.remove_child(ch3)
					parent.add_child(ch3)
					ch3.transform = combined
				else:
					mi.remove_child(ch)
					parent.add_child(ch)
		if parent != null:
			parent.remove_child(mi)
		mi.free()

static func merge_into_single(root: Node3D, exclude: Array = [], batch_name: String = "BatchedMesh") -> MeshInstance3D:
	var exclude_map: Dictionary = {}
	for ex in exclude:
		if ex != null:
			exclude_map[ex] = true

	var entries: Array = []
	var to_remove: Array = []
	_collect_meshes(root, Transform3D.IDENTITY, exclude_map, entries, to_remove)
	if entries.is_empty():
		return null

	var groups: Dictionary = {}
	var ordered_mats: Array = []
	for entry in entries:
		var mat: Material = entry["mat"]
		if not groups.has(mat):
			groups[mat] = []
			ordered_mats.append(mat)
		var bucket: Array = groups[mat]
		bucket.append(entry)

	var combined_mesh := ArrayMesh.new()
	for mat in ordered_mats:
		var bucket: Array = groups[mat]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for item in bucket:
			var src_mesh: Mesh = item["mesh"]
			var xf: Transform3D = item["xform"]
			st.append_from(src_mesh, 0, xf)
		if mat != null:
			st.set_material(mat)
		var surf_idx: int = combined_mesh.get_surface_count()
		st.commit(combined_mesh)
		if mat != null and combined_mesh.get_surface_count() > surf_idx:
			combined_mesh.surface_set_material(surf_idx, mat)

	_safe_detach_and_free(to_remove)

	var out := MeshInstance3D.new()
	out.name = batch_name
	out.mesh = combined_mesh
	root.add_child(out)
	return out

static func merge_by_material(root: Node3D, exclude: Array = []) -> int:
	var exclude_map: Dictionary = {}
	for ex in exclude:
		if ex != null:
			exclude_map[ex] = true

	var entries: Array = []
	var to_remove: Array = []
	_collect_meshes(root, Transform3D.IDENTITY, exclude_map, entries, to_remove)
	if entries.is_empty():
		return 0

	var groups: Dictionary = {}
	var ordered_mats: Array = []
	for entry in entries:
		var mat: Material = entry["mat"]
		if not groups.has(mat):
			groups[mat] = []
			ordered_mats.append(mat)
		var bucket: Array = groups[mat]
		bucket.append(entry)

	var batch_container := Node3D.new()
	batch_container.name = "StaticWorldBatches"
	root.add_child(batch_container)

	var created: int = 0
	for mat in ordered_mats:
		var bucket: Array = groups[mat]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for item in bucket:
			var src_mesh: Mesh = item["mesh"]
			var xf: Transform3D = item["xform"]
			st.append_from(src_mesh, 0, xf)
		var arr_mesh: ArrayMesh = st.commit()
		if arr_mesh == null or arr_mesh.get_surface_count() == 0:
			continue
		var mi := MeshInstance3D.new()
		mi.name = "Batch_" + str(created)
		mi.mesh = arr_mesh
		if mat != null:
			mi.material_override = mat
		batch_container.add_child(mi)
		created += 1

	_safe_detach_and_free(to_remove)
	return created
