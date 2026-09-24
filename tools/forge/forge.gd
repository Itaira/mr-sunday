## The forge: turns downloaded or generated models into slot-ready .glb files, with no Blender.
##
##   godot --headless --path . res://tools/forge/forge.tscn              every entry in models.json
##   godot --headless --path . res://tools/forge/forge.tscn -- stove bed  just these slots
##
## For each slot in tools/forge/models.json it:
##   1. loads the source (a Poly Haven glTF in build/sources/, or any .glb/.gltf path)
##   2. bakes every mesh into one model, per material, in the model's own frame
##   3. keeps only the meshes whose name contains `keep` (one suitcase of two), turns it (`yaw`)
##      so its front faces +Z, and scales it (`scale`, `scale_xyz`, or fit to `height`)
##   4. puts the origin at the feet: centred in x and z, y = 0 at the bottom
##   5. reduces it to `tris` triangles with Godot's own mesh simplifier (the one that makes LODs)
##   6. writes assets/models/<slot>.glb with its textures embedded as JPEG
##
## Rigged figures are NOT forged: their skeletons and skins pass through untouched elsewhere.
extends Node

const MANIFEST := "res://tools/forge/models.json"

func _ready() -> void:
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	var only := Array(OS.get_cmdline_user_args())
	for slot in manifest:
		if slot.begins_with("_") or (not only.is_empty() and not only.has(slot)):
			continue
		var err := forge(slot, manifest[slot])
		print("forge %s: %s" % [slot, err])
	get_tree().quit()

func _source_path(src: String) -> String:
	if src.begins_with("polyhaven:"):
		var id := src.trim_prefix("polyhaven:")
		var dir := "res://build/sources/polyhaven/%s/" % id
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".gltf"):
				return ProjectSettings.globalize_path(dir + f)
		return ""
	return ProjectSettings.globalize_path(src) if src.begins_with("res://") else src

func forge(slot: String, spec: Dictionary) -> String:
	var path := _source_path(str(spec.get("src", "")))
	if path == "" or not FileAccess.file_exists(path):
		return "no source (run tools/forge/polyhaven.py first)"
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(path, state, 0, path.get_base_dir()) != OK:
		return "could not read " + path
	var scene := doc.generate_scene(state)
	# 1-2: every surface, baked into the scene's frame, grouped by material
	var groups := {}        # material -> Array of arrays
	var mats := {}
	var keep := str(spec.get("keep", ""))
	for mi in scene.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		if m.mesh == null:
			continue
		if keep != "" and not (keep in str(m.name) or keep in str(m.get_parent().name)):
			continue
		var xf := _to_root(m, scene)
		for si in m.mesh.get_surface_count():
			var mat: Material = m.get_active_material(si)
			var key := mat.get_instance_id() if mat else 0
			mats[key] = mat
			if not groups.has(key):
				groups[key] = []
			groups[key].append(_baked(m.mesh.surface_get_arrays(si), xf))
	scene.free()
	if groups.is_empty():
		return "no meshes"
	# 3-4: turn, scale, feet at the origin
	var sc := Vector3.ONE * float(spec.get("scale", 1.0))
	if spec.has("scale_xyz"):
		sc = Vector3(spec.scale_xyz[0], spec.scale_xyz[1], spec.scale_xyz[2])
	var turn := Transform3D(Basis().scaled(sc) * Basis(Vector3.UP, deg_to_rad(float(spec.get("yaw", 0.0)))), Vector3.ZERO)
	for key in groups:
		for i in groups[key].size():
			groups[key][i] = _baked(groups[key][i], turn)
	var box := _bounds(groups)
	var fit := 1.0
	if spec.has("height") and box.size.y > 0.0:
		fit = float(spec.height) / box.size.y
	var c := box.get_center()
	var to_feet := Transform3D(Basis().scaled(Vector3.ONE * fit), Vector3(-c.x, -box.position.y, -c.z) * fit)
	var surfaces: Array = []   # [arrays, material]
	for key in groups:
		var merged := _merge(groups[key])
		surfaces.append([_baked(merged, to_feet), mats[key]])
	# 5: fewer triangles
	var before := _tris(surfaces)
	var target := int(spec.get("tris", 0))
	if target > 0 and before > target:
		surfaces = _simplify(surfaces, target)
	var after := _tris(surfaces)
	# 6: out
	var mesh := ArrayMesh.new()
	for s in surfaces:
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s[0])
		if s[1]:
			mesh.surface_set_material(mesh.get_surface_count() - 1, s[1])
	var root := Node3D.new()
	root.name = slot
	var out_mi := MeshInstance3D.new()
	out_mi.name = "Model"
	out_mi.mesh = mesh
	root.add_child(out_mi)
	var out_doc := GLTFDocument.new()
	# JPEG keeps the files small; anything with cut-out leaves needs its alpha, so PNG
	out_doc.image_format = str(spec.get("image_format", "JPEG"))
	out_doc.lossy_quality = 0.85
	var out_state := GLTFState.new()
	var err := out_doc.append_from_scene(root, out_state)
	var dest := ProjectSettings.globalize_path("res://assets/models/%s.glb" % slot)
	if err == OK:
		err = out_doc.write_to_filesystem(out_state, dest)
	root.free()
	var size := _bounds({0: surfaces.map(func(s): return s[0])}).size
	return "%s, %d → %d triangles, %.2f × %.2f × %.2f m" % [error_string(err), before, after, size.x, size.y, size.z]

# --- geometry --------------------------------------------------------------------------------------
func _to_root(n: Node3D, root: Node) -> Transform3D:
	var xf := n.transform
	var p := n.get_parent()
	while p and p != root.get_parent():
		if p is Node3D:
			xf = (p as Node3D).transform * xf
		p = p.get_parent()
	return xf

func _baked(arrays: Array, xf: Transform3D) -> Array:
	var a := arrays.duplicate()
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var vv := PackedVector3Array()
	vv.resize(v.size())
	for i in v.size():
		vv[i] = xf * v[i]
	a[Mesh.ARRAY_VERTEX] = vv
	var nb := xf.basis.inverse().transposed()
	if a[Mesh.ARRAY_NORMAL] != null:
		var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var nn := PackedVector3Array()
		nn.resize(n.size())
		for i in n.size():
			nn[i] = (nb * n[i]).normalized()
		a[Mesh.ARRAY_NORMAL] = nn
	if a[Mesh.ARRAY_TANGENT] != null:
		var t: PackedFloat32Array = (a[Mesh.ARRAY_TANGENT] as PackedFloat32Array).duplicate()
		for i in t.size() / 4:
			var d := (xf.basis * Vector3(t[i * 4], t[i * 4 + 1], t[i * 4 + 2])).normalized()
			t[i * 4] = d.x
			t[i * 4 + 1] = d.y
			t[i * 4 + 2] = d.z
		a[Mesh.ARRAY_TANGENT] = t
	if a[Mesh.ARRAY_INDEX] == null:
		var idx := PackedInt32Array()
		idx.resize(vv.size())
		for i in vv.size():
			idx[i] = i
		a[Mesh.ARRAY_INDEX] = idx
	return a

func _bounds(groups: Dictionary) -> AABB:
	var box := AABB()
	var first := true
	for key in groups:
		for a in groups[key]:
			for p in (a[Mesh.ARRAY_VERTEX] as PackedVector3Array):
				if first:
					box = AABB(p, Vector3.ZERO)
					first = false
				else:
					box = box.expand(p)
	return box

const CHANNELS := [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TANGENT, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]
const WIDTH := {Mesh.ARRAY_TANGENT: 4}

func _merge(list: Array) -> Array:
	## several surfaces with one material → one surface. Channels missing from any are dropped.
	if list.size() == 1:
		return list[0]
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	var keep: Array = []
	for ch in CHANNELS:
		if list.all(func(a): return a[ch] != null):
			keep.append(ch)
	for ch in keep:
		var acc = (list[0][ch] as Variant).duplicate()
		for i in range(1, list.size()):
			acc.append_array(list[i][ch])
		out[ch] = acc
	var idx := PackedInt32Array()
	var base := 0
	for a in list:
		for i in (a[Mesh.ARRAY_INDEX] as PackedInt32Array):
			idx.append(i + base)
		base += (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	out[Mesh.ARRAY_INDEX] = idx
	return out

func _tris(surfaces: Array) -> int:
	var n := 0
	for s in surfaces:
		n += (s[0][Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	return n

func _simplify(surfaces: Array, target: int) -> Array:
	## Godot's LOD generator is a real mesh simplifier: build the LOD chain, keep the level nearest
	## the budget, then drop the vertices it no longer uses
	var total := _tris(surfaces)
	var im := ImporterMesh.new()
	for s in surfaces:
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, s[0], [], {}, s[1])
	im.generate_lods(25.0, 60.0, [])
	var out: Array = []
	for si in surfaces.size():
		var arrays: Array = surfaces[si][0]
		var own := (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		var want := int(float(target) * float(own) / float(total))
		var best: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for l in im.get_surface_lod_count(si):
			var ids := im.get_surface_lod_indices(si, l)
			if ids.size() / 3 >= mini(want, own):
				best = ids
			else:
				if (best.size() / 3) > want * 2:
					best = ids     # the next level down is closer than staying far over
				break
		out.append([_compact(arrays, best), surfaces[si][1]])
	return out

func _compact(arrays: Array, idx: PackedInt32Array) -> Array:
	var remap := {}
	var order := PackedInt32Array()
	var new_idx := PackedInt32Array()
	new_idx.resize(idx.size())
	for i in idx.size():
		var o := idx[i]
		if not remap.has(o):
			remap[o] = order.size()
			order.append(o)
		new_idx[i] = remap[o]
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	for ch in CHANNELS:
		if arrays[ch] == null:
			continue
		var src = arrays[ch]
		var w: int = WIDTH.get(ch, 1)
		var dst = (src as Variant).duplicate()
		dst.resize(order.size() * w)
		for i in order.size():
			for k in w:
				dst[i * w + k] = src[order[i] * w + k]
		out[ch] = dst
	out[Mesh.ARRAY_INDEX] = new_idx
	return out
