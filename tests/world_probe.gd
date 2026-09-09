## A minimal station for the smoke test: flat ground, one wall, one thing, one place.
extends WorldStation

var hits := 0

func _build_world() -> void:
	kind = "island"
	var g := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(60, 1, 60)
	cs.shape = bs
	cs.position.y = -0.5
	g.add_child(cs)
	world.add_child(g)
	var w := StaticBody3D.new()
	var wc := CollisionShape3D.new()
	var wb := BoxShape3D.new()
	wb.size = Vector3(6, 3, 0.3)
	wc.shape = wb
	w.add_child(wc)
	w.position = Vector3(0, 1.5, -4)
	world.add_child(w)
	var thing := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1, 2, 1)
	thing.mesh = bm
	thing.position = Vector3(0, 1.0, -2.0)
	world.add_child(thing)
	hotspot(thing, "the thing", func(): hits += 1)
	zone("here", Vector2(0, -2), 3.0, func(): GameState.set_flag("probe_here"))
