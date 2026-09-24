## Workshop — models authored in code, filling the slots Blender would have.
##
## The slot pipeline has three tiers now, and the first one that exists wins:
##
##   1. assets/models/<slot>.glb   — the user's own model. Always wins; nothing else changes.
##   2. the Workshop               — a model built here, in GDScript, from Kit primitives.
##   3. the placeholder            — boxes with a material named "placeholder", counted by the dev bar.
##
## So a slot can be modelled by writing a function instead of opening Blender, and the moment a
## real .glb lands in assets/models/ it takes over. `tools/gallery.sh export` writes every
## Workshop model out as a .glb, so one can be opened in Blender and touched up by hand.
##
## Builders are plain static functions grouped by place: wood.gd (trees, rocks, the forest floor),
## cabin.gd (the cabin and everything in it), things.gd (the boat, the road, the plane, the
## kitchen). The figures are in cast.gd and figure.gd: skinned, rigged and animated in code.
##
## Every built mesh is cached by slot and size, so a scene that builds forty chairs builds one.
class_name Workshop
extends Object

const WOOD := preload("res://scenes/world/workshop/wood.gd")
const CABIN := preload("res://scenes/world/workshop/cabin.gd")
const THINGS := preload("res://scenes/world/workshop/things.gd")
const CAST := preload("res://scenes/world/workshop/cast.gd")

## false puts every slot back on its placeholder (the smoke test checks the placeholders this way)
static var enabled := true
static var _cache: Dictionary = {}

static func has(slot: String) -> bool:
	return enabled and (WOOD.SLOTS.has(slot) or CABIN.SLOTS.has(slot) or THINGS.SLOTS.has(slot) or CAST.has(slot))

static func is_figure(slot: String) -> bool:
	return enabled and CAST.has(slot)

static func slots() -> Array:
	return WOOD.SLOTS + CABIN.SLOTS + THINGS.SLOTS + CAST.SLOTS

static func model(slot: String, size := Vector3.ONE, seed_v := 0) -> Dictionary:
	## {mesh: ArrayMesh, parts: {name: [ArrayMesh, Transform3D]}, shapes: [[Shape3D, Transform3D]],
	##  extras: [Node3D], tris: int}. Empty if nothing here builds that slot.
	var key := "%s|%.3f,%.3f,%.3f|%d" % [slot, size.x, size.y, size.z, seed_v]
	if _cache.has(key):
		return _cache[key]
	var k := Kit.new(absi(hash(slot)) + seed_v)
	var ok: bool = WOOD.build(slot, k, size) or CABIN.build(slot, k, size) or THINGS.build(slot, k, size)
	if not ok:
		return {}
	var parts := {}
	for name_ in k.parts:
		var pk: Kit = k.parts[name_][0]
		parts[name_] = [pk.commit(), k.parts[name_][1]]
	var out := {"mesh": k.commit(), "parts": parts, "shapes": k.shapes, "extras": k.extras, "tris": k.triangle_count()}
	_cache[key] = out
	return out

static func mesh(slot: String, size := Vector3.ONE, seed_v := 0) -> ArrayMesh:
	## one mesh for a MultiMesh (the forest, the ground cover): the model with its parts merged in
	var m: Dictionary = model(slot, size, seed_v)
	if m.is_empty():
		return null
	if (m.parts as Dictionary).is_empty():
		return m.mesh
	var out := ArrayMesh.new()
	var base: ArrayMesh = m.mesh
	for si in base.get_surface_count():
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, base.surface_get_arrays(si))
		out.surface_set_material(si, base.surface_get_material(si))
	for name_ in m.parts:
		var pm: ArrayMesh = m.parts[name_][0]
		var pxf: Transform3D = m.parts[name_][1]
		for si in pm.get_surface_count():
			var a := pm.surface_get_arrays(si)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			for i in v.size():
				v[i] = pxf * v[i]
				n[i] = (pxf.basis * n[i]).normalized()
			a[Mesh.ARRAY_VERTEX] = v
			a[Mesh.ARRAY_NORMAL] = n
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			out.surface_set_material(out.get_surface_count() - 1, pm.surface_get_material(si))
	return out

static func clear_cache() -> void:
	_cache.clear()
