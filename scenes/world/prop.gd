## Prop — a model slot. Every thing in the world is one: a tree, the stove, the old man.
## It shows a placeholder built from simple shapes until a glTF file with the slot's name
## exists in assets/models/, then it shows that, with no code change. Placeholders are honest:
## their material is named "placeholder" and the dev bar counts them.
## Origin at the feet (y = 0 at the bottom), Y up, metres. A model with a skeleton gets an Actor,
## so scenes can ask it for a motion by name: `prop.act("sit")`. Placeholders ignore that.
class_name Prop
extends Node3D

const P := preload("res://scripts/autoload/palette.gd")

static var registry: Array = []
static var search_paths: Array = ["res://assets/models/"]

var model_name := ""
var placeholder := "box"
var is_placeholder := true
var actor: Actor               ## set when the model has a skeleton: it plays motions by name
var body: StaticBody3D
var mesh_root: Node3D
var size := Vector3.ONE
var colour := Color.WHITE
var seed_ := 0

static func make(name_: String, placeholder_: String, size_ := Vector3.ONE, colour_ := Color.WHITE, blocks := true) -> Prop:
	var p := Prop.new()
	p.name = name_.capitalize().replace(" ", "")
	p.model_name = name_
	p.placeholder = placeholder_
	p.size = size_
	p.colour = colour_
	p.seed_ = hash(name_) % 1000
	p.mesh_root = Node3D.new()
	p.mesh_root.name = "Mesh"
	p.add_child(p.mesh_root)
	var scene := _load_model(name_)
	if scene:
		p.is_placeholder = false
		p.mesh_root.add_child(scene)
		p.actor = Actor.attach(p, scene, name_)
		if blocks:
			p._collide(scene)
	else:
		p.is_placeholder = true
		p._build_placeholder(blocks)
	registry.append(p)
	return p

static func model_path(name_: String) -> String:
	for dir in search_paths:
		var path: String = dir + name_ + ".glb"
		if path.begins_with("res://"):
			if ResourceLoader.exists(path):
				return path
		elif FileAccess.file_exists(path):
			return path
	return ""

static func _load_model(name_: String) -> Node3D:
	var path := model_path(name_)
	if path == "":
		return null
	if path.begins_with("res://"):
		var ps := load(path)
		if ps is PackedScene:
			return (ps as PackedScene).instantiate()
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_file(path, state)
	if err != OK:
		push_warning("Prop: %s failed to load (%s); the placeholder stands" % [path, error_string(err)])
		return null
	return doc.generate_scene(state)

func act(motion: String, still := false) -> void:
	## play a motion ("idle", "walk", "sit", "sit_ground", "row", "stir", "warm", "clasp"; the dog:
	## "stand", "walk", "sit", "lie", "look_back"). Does nothing on a placeholder or a still thing.
	if actor:
		actor.play(motion, still)

func part(name_: String) -> Node3D:
	## a named node inside the model (the boat's "oar_l", the cabin's "pane"), or null
	return mesh_root.find_child(name_, true, false) as Node3D

static func placeholder_material(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = "placeholder"
	m.albedo_color = c
	m.roughness = 1.0
	m.metallic = 0.0
	return m

static func unlit_material(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = "placeholder"
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	return m

# --- placeholders --------------------------------------------------------------
func _build_placeholder(blocks: bool) -> void:
	match placeholder:
		"box": _box(size, colour, blocks)
		"plank": _box(size, colour, blocks)
		"cylinder": _cylinder(size.x * 0.5, size.y, colour, blocks)
		"cone": _cone(size.x * 0.5, size.y, colour, blocks)
		"tree": _tree(blocks)
		"rock": _rock(blocks)
		"figure": _figure(blocks)
		"none": pass
		_: _box(size, colour, blocks)

func _add_mesh(mesh: Mesh, at: Vector3, mat: Material, rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = at
	mi.rotation_degrees = rot
	mi.scale = scl
	mesh_root.add_child(mi)
	return mi

func _add_shape(shape: Shape3D, at: Vector3, rot := Vector3.ZERO) -> void:
	if body == null:
		body = StaticBody3D.new()
		body.name = "Body"
		add_child(body)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position = at
	cs.rotation_degrees = rot
	body.add_child(cs)

func _box(s: Vector3, c: Color, blocks: bool) -> void:
	var bm := BoxMesh.new()
	bm.size = s
	_add_mesh(bm, Vector3(0, s.y * 0.5, 0), placeholder_material(c))
	if blocks:
		var bs := BoxShape3D.new()
		bs.size = s
		_add_shape(bs, Vector3(0, s.y * 0.5, 0))

func _cylinder(r: float, h: float, c: Color, blocks: bool) -> void:
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 10
	_add_mesh(cm, Vector3(0, h * 0.5, 0), placeholder_material(c))
	if blocks:
		var cs := CylinderShape3D.new()
		cs.radius = r
		cs.height = h
		_add_shape(cs, Vector3(0, h * 0.5, 0))

func _cone(r: float, h: float, c: Color, blocks: bool) -> void:
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 8
	_add_mesh(cm, Vector3(0, h * 0.5, 0), placeholder_material(c))
	if blocks:
		var cs := CylinderShape3D.new()
		cs.radius = r * 0.5
		cs.height = h
		_add_shape(cs, Vector3(0, h * 0.5, 0))

func _tree(blocks: bool) -> void:
	## size.y = height, size.x = canopy radius. a trunk and two stacked crowns, a little askew.
	var parts := tree_parts(size, seed_)
	for part in parts:
		_add_mesh(part[0], part[1].origin, part[2], part[1].basis.get_euler() * (180.0 / PI))
	if blocks:
		var cs := CylinderShape3D.new()
		cs.radius = maxf(0.22, size.x * 0.12)
		cs.height = size.y * 0.5
		_add_shape(cs, Vector3(0, size.y * 0.25, 0))

static func tree_parts(s: Vector3, sd: int, kind := "tree_a") -> Array:
	## [mesh, transform, material] for a placeholder tree. Shared with the forest's MultiMesh.
	##
	## Four variants must be four SILHOUETTES, not four seeds. The wood used to be one cone shape
	## whose variants differed by a trunk fraction of 0.34..0.46, a lean of +/-4 degrees and a small
	## moss lerp — differences invisible at any distance, so 480 trees read as one tree stamped 480
	## times. Repetition is the thing that reads as generated (Fran Bow: "nothing is tiled, nothing
	## repeats"), and it is what silhouette has to fix, because the island has no textures to hide
	## behind.
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var h := s.y
	var r := s.x
	var out: Array = []
	var bark := placeholder_material(P.BARK)
	var moss := placeholder_material(P.MOSS.lerp(P.NIGHT, rng.randf_range(0.0, 0.25)))
	match kind:
		"tree_b":   # squat and broad: a wide skirt low down
			h *= 0.62
		"tree_c":   # a dead snag: trunk only, snapped off flat. no canopy at all.
			var snag := CylinderMesh.new()
			snag.top_radius = r * 0.07
			snag.bottom_radius = r * 0.17
			snag.height = h * 0.58
			snag.radial_segments = 6
			var lean_c := Basis(Vector3(1, 0, 0), deg_to_rad(rng.randf_range(-9.0, 9.0)))
			out.append([snag, Transform3D(lean_c, Vector3(0, snag.height * 0.5, 0)), bark])
			for k in 2:   # two broken limbs, no needles
				var limb := CylinderMesh.new()
				limb.top_radius = 0.02
				limb.bottom_radius = r * 0.05
				limb.height = r * (0.7 + k * 0.3)
				limb.radial_segments = 4
				var b := Basis(Vector3(0, 1, 0), rng.randf_range(0.0, TAU)) * Basis(Vector3(0, 0, 1), deg_to_rad(58.0 + k * 14.0))
				out.append([limb, Transform3D(b, Vector3(0, snag.height * (0.55 + k * 0.22), 0)), bark])
			return out
		"tree_d":   # a half-fallen leaner: the whole tree tips, caught on something unseen
			h *= 0.9
		"stump":    # cut, or snapped. the pale ring on top is the only bright thing down there.
			var body := CylinderMesh.new()
			body.top_radius = r * 0.9
			body.bottom_radius = r
			body.height = h
			body.radial_segments = 7
			out.append([body, Transform3D(Basis(), Vector3(0, h * 0.5, 0)), bark])
			var face := CylinderMesh.new()
			face.top_radius = r * 0.88
			face.bottom_radius = r * 0.88
			face.height = h * 0.06
			face.radial_segments = 7
			out.append([face, Transform3D(Basis(), Vector3(0, h * 0.99, 0)), placeholder_material(P.SAND.lightened(0.12))])
			return out
		"log":      # a fallen trunk, lying along its own length
			var lg := CylinderMesh.new()
			lg.top_radius = r * 0.72
			lg.bottom_radius = r
			lg.height = h
			lg.radial_segments = 7
			var lie := Basis(Vector3(0, 0, 1), deg_to_rad(90.0))
			out.append([lg, Transform3D(lie, Vector3(0, r * 0.9, 0)), bark])
			return out
		"fern":     # three flattened fronds, low and wide. the floor of a wood is not grass.
			for k in 3:
				var fr := CylinderMesh.new()
				fr.top_radius = 0.0
				fr.bottom_radius = r
				fr.height = h
				fr.radial_segments = 5
				var b := Basis(Vector3.UP, rng.randf_range(0.0, TAU)) * Basis(Vector3(0, 0, 1), deg_to_rad(rng.randf_range(18.0, 42.0)))
				out.append([fr, Transform3D(b.scaled(Vector3(1.0, 0.55, 1.0)), Vector3(0, h * 0.3, 0)), moss])
			return out
	var trunk_h := h * (0.30 if kind == "tree_a" else 0.44)
	var trunk := CylinderMesh.new()
	trunk.top_radius = r * 0.09
	trunk.bottom_radius = r * 0.16
	trunk.height = trunk_h
	trunk.radial_segments = 7
	# tree_a is a tall thin spire; tree_b a broad squat one; tree_d leans hard.
	var tilt := 0.0
	if kind == "tree_d":
		tilt = rng.randf_range(22.0, 31.0) * (1.0 if rng.randf() < 0.5 else -1.0)
	var whole := Basis(Vector3(0, 0, 1), deg_to_rad(tilt))
	out.append([trunk, Transform3D(whole, whole * Vector3(0, trunk_h * 0.5, 0)), bark])
	var lean := whole * Basis(Vector3(1, 0, 0), deg_to_rad(rng.randf_range(-4.0, 4.0))) * Basis(Vector3(0, 0, 1), deg_to_rad(rng.randf_range(-4.0, 4.0)))
	var crown_h := h - trunk_h
	var tiers: Array = [[1.0, 0.42, 0.0], [0.78, 0.36, 0.3], [0.52, 0.34, 0.58]]
	if kind == "tree_a":       # a spire: four narrow tiers, tight to the trunk
		tiers = [[0.72, 0.34, 0.0], [0.58, 0.30, 0.24], [0.42, 0.28, 0.47], [0.26, 0.26, 0.7]]
	elif kind == "tree_b":     # squat: two heavy tiers starting low. the WIDTH comes from the
		# variant's own dims, so the tier multiplier must stay at 1.0 or the two compound and the
		# tree becomes a mushroom wider than it is tall.
		tiers = [[1.0, 0.55, 0.0], [0.72, 0.45, 0.38]]
	for tier in tiers:
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0 if tier[2] > 0.5 else r * 0.18 * tier[0]
		cone.bottom_radius = r * tier[0]
		cone.height = crown_h * tier[1]
		cone.radial_segments = 7
		var y: float = trunk_h + crown_h * tier[2] + cone.height * 0.5
		out.append([cone, Transform3D(lean, whole * Vector3(0, y, 0)), moss])
	return out

func _rock(blocks: bool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sm.radial_segments = 6
	sm.rings = 4
	var scl := Vector3(size.x, size.y * rng.randf_range(0.6, 0.9), size.z * rng.randf_range(0.8, 1.2))
	_add_mesh(sm, Vector3(0, scl.y * 0.4, 0), placeholder_material(P.STONE.lerp(P.NIGHT, rng.randf_range(0.0, 0.3))), Vector3(0, rng.randf_range(0, 360), 0), scl)
	if blocks:
		var ss := SphereShape3D.new()
		ss.radius = maxf(scl.x, scl.z) * 0.45
		_add_shape(ss, Vector3(0, scl.y * 0.4, 0))

func _figure(blocks: bool) -> void:
	## a person, as much as a placeholder is allowed to be: a dark shape, no face
	var h := size.y if size.y > 0.0 else 1.7
	var cm := CapsuleMesh.new()
	cm.radius = 0.24
	cm.height = h
	cm.radial_segments = 10
	_add_mesh(cm, Vector3(0, h * 0.5, 0), unlit_material(P.NIGHT.darkened(0.6)))
	if blocks:
		var cs := CapsuleShape3D.new()
		cs.radius = 0.28
		cs.height = h
		_add_shape(cs, Vector3(0, h * 0.5, 0))

## Things you can walk into or around, and bigger than this, get their real shape as collision;
## anything smaller gets one box. A detailed chair as a trimesh is thousands of triangles of
## physics for something you only need to bump into.
const TRIMESH_OVER := Vector3(2.5, 3.0, 2.5)

func _collide(scene: Node3D) -> void:
	## the model's own collision wins: name a mesh "something-col" or "-colonly" in Blender (or
	## "-convcolonly") and the importer makes the body. Otherwise: a capsule for a figure, the
	## real shape for a building or a boat, a box for everything else.
	for sb in _bodies_under(scene):
		if body == null:
			body = sb
	if body:
		return
	var aabb := _local_aabb(scene)
	if aabb.size == Vector3.ZERO:
		return
	if actor:
		var cs := CapsuleShape3D.new()
		cs.radius = clampf(maxf(aabb.size.x, aabb.size.z) * 0.35, 0.15, 0.5)
		cs.height = maxf(aabb.size.y, cs.radius * 2.0)
		_add_shape(cs, Vector3(aabb.get_center().x, aabb.position.y + cs.height * 0.5, aabb.get_center().z))
	elif aabb.size.x > TRIMESH_OVER.x or aabb.size.y > TRIMESH_OVER.y or aabb.size.z > TRIMESH_OVER.z:
		for mi in _meshes_under(scene):
			(mi as MeshInstance3D).create_trimesh_collision()
		for sb in _bodies_under(scene):
			if body == null:
				body = sb
	else:
		var bs := BoxShape3D.new()
		bs.size = aabb.size
		_add_shape(bs, aabb.get_center())

static func _local_aabb(scene: Node3D) -> AABB:
	## the model's bounds in the prop's own frame, without needing the tree
	var out := AABB()
	var first := true
	for mi in _meshes_under(scene):
		var m: MeshInstance3D = mi
		if m.mesh == null:
			continue
		var xf := m.transform
		var n: Node = m.get_parent()
		while n and n != scene.get_parent():
			if n is Node3D:
				xf = (n as Node3D).transform * xf
			n = n.get_parent()
		var b := xf * m.mesh.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out

static func _meshes_under(node: Node) -> Array:
	var out := []
	if node is MeshInstance3D:
		out.append(node)
	for c in node.get_children():
		out += _meshes_under(c)
	return out

static func _bodies_under(node: Node) -> Array:
	var out := []
	if node is StaticBody3D:
		out.append(node)
	for c in node.get_children():
		out += _bodies_under(c)
	return out

# --- meshes for MultiMesh ---------------------------------------------------------
static func mesh_of(name_: String, s: Vector3, sd: int) -> ArrayMesh:
	## one ArrayMesh for a slot: the user's model if it exists, else the placeholder tree.
	var out := ArrayMesh.new()
	var scene := _load_model(name_)
	if scene:
		# one mesh at the model's origin: use it as it is, so the LODs the importer generated
		# come with it into the MultiMesh
		var only := _meshes_under(scene)
		if only.size() == 1 and (only[0] as MeshInstance3D).mesh is ArrayMesh:
			var single: MeshInstance3D = only[0]
			var xf0 := single.transform
			var up: Node = single.get_parent()
			while up and up != scene.get_parent():
				if up is Node3D:
					xf0 = (up as Node3D).transform * xf0
				up = up.get_parent()
			if xf0.is_equal_approx(Transform3D.IDENTITY):
				var mesh := single.mesh as ArrayMesh
				scene.free()
				return mesh
		for mi in _meshes_under(scene):
			var xf: Transform3D = mi.transform
			var n: Node = mi.get_parent()
			while n and n != scene:
				if n is Node3D:
					xf = (n as Node3D).transform * xf
				n = n.get_parent()
			for si in mi.mesh.get_surface_count():
				_append(out, mi.mesh, si, xf, mi.mesh.surface_get_material(si))
		scene.free()
		return out
	for part in tree_parts(s, sd, name_):
		_append(out, part[0], 0, part[1], part[2])
	return out

static func _append(out: ArrayMesh, mesh: Mesh, surface: int, xf: Transform3D, mat: Material) -> void:
	var arrays := mesh.surface_get_arrays(surface)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for i in verts.size():
		verts[i] = xf * verts[i]
	if norms:
		for i in norms.size():
			norms[i] = (xf.basis * norms[i]).normalized()
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	out.surface_set_material(out.get_surface_count() - 1, mat)
