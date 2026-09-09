## Scatter — the small things on the ground, by the hundred, in MultiMeshes.
##
## The island had 480 trees and five rocks, so the floor of the wood was bare terrain: the eye read
## a lawn with poles in it. What sells a wood is what is UNDER it. This is Forest's placement rule
## generalised to knee-height things — stumps, fallen logs, ferns, stones — none of which block,
## because tripping over scenery is not what the game is about.
##
## Each is a Prop slot like everything else: a `stump.glb` in assets/models/ replaces every stump at
## once, with no code change.
class_name Scatter
extends Node3D

const P := preload("res://scripts/autoload/palette.gd")

static func make(terrain: Terrain, slot: String, want: int, size: Vector3, seed_v: int,
		area := Rect2(), min_gap := 1.2, keep_off_paths := 0.0, exclusions := [], circles := []) -> Scatter:
	var s := Scatter.new()
	s.name = "Scatter_" + slot
	if area.size == Vector2.ZERO:
		area = terrain.rect
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var xforms: Array = []
	var grid: Dictionary = {}
	var tries := 0
	while xforms.size() < want and tries < want * 24:
		tries += 1
		var x := rng.randf_range(area.position.x, area.end.x)
		var z := rng.randf_range(area.position.y, area.end.y)
		var p := Vector2(x, z)
		var ok := true
		for r in exclusions:
			if (r as Rect2).grow(0.5).has_point(p):
				ok = false
				break
		if ok:
			for c in circles:
				var cc: Vector3 = c
				if p.distance_to(Vector2(cc.x, cc.y)) < cc.z:
					ok = false
					break
		if ok and terrain.height_at(x, z) < -0.15:
			ok = false                       # not in the water
		if ok and keep_off_paths > 0.0 and terrain._path_distance(x, z) < keep_off_paths:
			ok = false                       # the paths stay walkable and readable
		if ok:
			var key := Vector2i(int(floor(x / min_gap)), int(floor(z / min_gap)))
			if grid.has(key):
				ok = false
			else:
				grid[key] = true
		if not ok:
			continue
		var y := terrain.height_at(x, z)
		# per-instance yaw, scale and a small lean: nothing on a forest floor is upright or alike.
		var sc := rng.randf_range(0.7, 1.45)
		var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)) \
			* Basis(Vector3(1, 0, 0), deg_to_rad(rng.randf_range(-11.0, 11.0))) \
			* Basis(Vector3(0, 0, 1), deg_to_rad(rng.randf_range(-11.0, 11.0)))
		xforms.append(Transform3D(basis.scaled(Vector3(sc, sc * rng.randf_range(0.8, 1.25), sc)), Vector3(x, y - 0.03, z)))
	if xforms.is_empty():
		return s
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Prop.mesh_of(slot, size, seed_v)
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = slot
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	s.add_child(mmi)
	return s
