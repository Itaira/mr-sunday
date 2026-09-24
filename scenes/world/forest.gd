## Forest — trees by the hundred. Four variants in MultiMeshes, one trunk collider each, placed by
## noise with the paths, the yard and the water kept clear. A user's tree_a.glb replaces every
## tree_a in one go.
class_name Forest
extends Node3D

const VARIANTS := ["tree_a", "tree_b", "tree_c", "tree_d"]
## the wood is cut into squares this many metres across, one MultiMesh per variant per square, so
## the renderer can skip the squares behind him. One MultiMesh for the whole island is one huge
## box that is always on screen: every tree drawn every frame, at full detail, on the web too.
const CHUNK := 32.0

var count := 0
var trunks: Array = []      ## Vector3 per tree, at the feet

static func chunked(xforms: Array, size: float) -> Dictionary:
	## transforms grouped by the grid square their origin falls in
	var out := {}
	for xf in xforms:
		var o: Vector3 = (xf as Transform3D).origin
		var key := Vector2i(int(floor(o.x / size)), int(floor(o.z / size)))
		if not out.has(key):
			out[key] = []
		out[key].append(xf)
	return out

static func multimesh(mesh: Mesh, xforms: Array, name_: String) -> MultiMeshInstance3D:
	## one MultiMeshInstance3D standing at the middle of its instances, so its own position (which a
	## visibility range measures from) is where its trees actually are
	var c := Vector3.ZERO
	for xf in xforms:
		c += (xf as Transform3D).origin
	c /= float(maxi(xforms.size(), 1))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for j in xforms.size():
		var xf: Transform3D = xforms[j]
		mm.set_instance_transform(j, Transform3D(xf.basis, xf.origin - c))
	var mmi := MultiMeshInstance3D.new()
	mmi.position = c
	mmi.name = name_
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return mmi

static func make(terrain: Terrain, want: int, exclusions: Array, circles: Array, seed_v: int, area := Rect2(), min_gap := 1.8, keep_off_paths := 0.0) -> Forest:
	var f := Forest.new()
	f.name = "Forest"
	if area.size == Vector2.ZERO:
		area = terrain.rect
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var placed: Array = []
	var per_variant: Array = [[], [], [], []]
	var grid: Dictionary = {}
	var tries := 0
	while placed.size() < want and tries < want * 30:
		tries += 1
		var x := rng.randf_range(area.position.x, area.end.x)
		var z := rng.randf_range(area.position.y, area.end.y)
		var p := Vector2(x, z)
		var ok := true
		for r in exclusions:
			if (r as Rect2).grow(1.0).has_point(p):
				ok = false
				break
		if ok:
			for c in circles:
				var cc: Vector3 = c
				if p.distance_to(Vector2(cc.x, cc.y)) < cc.z:
					ok = false
					break
		if ok and terrain.height_at(x, z) < -0.15:
			ok = false
		if ok and keep_off_paths > 0.0 and terrain._path_distance(x, z) < keep_off_paths:
			ok = false
		if ok:
			var key := Vector2i(int(floor(x / min_gap)), int(floor(z / min_gap)))
			for dx in range(-1, 2):
				for dz in range(-1, 2):
					var k := key + Vector2i(dx, dz)
					if grid.has(k):
						for q in grid[k]:
							if (q as Vector2).distance_to(p) < min_gap:
								ok = false
			if ok:
				if not grid.has(key):
					grid[key] = []
				grid[key].append(p)
		if not ok:
			continue
		var y := terrain.height_at(x, z)
		var v := rng.randi_range(0, VARIANTS.size() - 1)
		var s := rng.randf_range(0.8, 1.35)
		var yaw := rng.randf_range(0.0, TAU)
		var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s * rng.randf_range(0.9, 1.2), s)), Vector3(x, y - 0.05, z))
		per_variant[v].append(xf)
		placed.append(Vector3(x, y, z))
	f.trunks = placed
	f.count = placed.size()
	var body := StaticBody3D.new()
	body.name = "Trunks"
	f.add_child(body)
	for i in VARIANTS.size():
		var list: Array = per_variant[i]
		if list.is_empty():
			continue
		# a size per silhouette as well as a shape: a spire is tall and narrow, a snag is short.
		var dims: Vector3 = [Vector3(1.7, 9.6, 1.7), Vector3(2.9, 8.0, 2.9), Vector3(1.5, 5.6, 1.5), Vector3(2.4, 7.0, 2.4)][i]
		var mesh := Prop.mesh_of(VARIANTS[i], dims, seed_v + i * 17)
		var chunks := chunked(list, CHUNK)
		for key in chunks:
			var group: Array = chunks[key]
			f.add_child(multimesh(mesh, group, "%s_%d_%d" % [VARIANTS[i], key.x, key.y]))
		for xf in list:
			var cs := CollisionShape3D.new()
			var sh := CylinderShape3D.new()
			sh.radius = 0.26 * xf.basis.get_scale().x
			sh.height = 3.0
			cs.shape = sh
			cs.position = xf.origin + Vector3(0, 1.5, 0)
			body.add_child(cs)
	return f
