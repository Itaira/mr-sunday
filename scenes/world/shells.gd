## Shells — placeholder bodies for the bigger slots, built from boxes on a Prop that has no model
## yet: the boat, the plane's cabin, the kitchen. One place, so every scene shows the same thing.
class_name Shells
extends Object

const P := preload("res://scripts/autoload/palette.gd")

static func box_on(p: Prop, s: Vector3, at: Vector3, mat: Material, rot := Vector3.ZERO, blocks := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = s
	mi.mesh = bm
	mi.material_override = mat
	mi.position = at
	mi.rotation_degrees = rot
	p.mesh_root.add_child(mi)
	if blocks:
		if p.body == null:
			p.body = StaticBody3D.new()
			p.body.name = "Body"
			p.add_child(p.body)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = s
		cs.shape = bs
		cs.position = at
		cs.rotation_degrees = rot
		p.body.add_child(cs)
	return mi

static func glow(c: Color, energy := 2.2) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = "placeholder"
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	return m

static func boat(p: Prop) -> void:
	if not p.is_placeholder:
		return
	var wood := Prop.placeholder_material(P.WOOD.darkened(0.45))
	box_on(p, Vector3(1.5, 0.12, 4.0), Vector3(0, 0.06, 0), wood)          # the bottom
	box_on(p, Vector3(0.1, 0.55, 4.0), Vector3(-0.75, 0.3, 0), wood)       # sides
	box_on(p, Vector3(0.1, 0.55, 4.0), Vector3(0.75, 0.3, 0), wood)
	box_on(p, Vector3(1.6, 0.75, 0.12), Vector3(0, 0.4, -2.0), wood)       # bow and stern
	box_on(p, Vector3(0.06, 0.9, 0.06), Vector3(0, 0.85, -1.95), wood, Vector3.ZERO, false)   # the lantern's pole
	box_on(p, Vector3(1.6, 0.55, 0.12), Vector3(0, 0.3, 2.0), wood)
	box_on(p, Vector3(1.4, 0.06, 0.3), Vector3(0, 0.45, -0.6), wood)       # the thwart he sits on
	box_on(p, Vector3(1.4, 0.06, 0.3), Vector3(0, 0.45, 0.9), wood)        # the one the Guide sits on
	box_on(p, Vector3(0.05, 0.05, 2.6), Vector3(-1.1, 0.5, 0.2), wood, Vector3(0, 0, 25), false)   # oars
	box_on(p, Vector3(0.05, 0.05, 2.6), Vector3(1.1, 0.5, 0.2), wood, Vector3(0, 0, -25), false)

static func figure_seated(p: Prop) -> void:
	## a seated figure: a dark, lower shape, no face. A real model sits instead.
	if not p.is_placeholder:
		p.act("sit")
		return
	var dark := Prop.unlit_material(P.NIGHT.darkened(0.6))
	box_on(p, Vector3(0.44, 0.5, 0.5), Vector3(0, 0.25, 0.05), dark, Vector3.ZERO, false)     # lap
	box_on(p, Vector3(0.46, 0.7, 0.3), Vector3(0, 0.75, -0.15), dark, Vector3.ZERO, false)   # torso
	var head := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.13
	sm.height = 0.26
	sm.radial_segments = 8
	sm.rings = 4
	head.mesh = sm
	head.material_override = dark
	head.position = Vector3(0, 1.22, -0.12)
	p.mesh_root.add_child(head)
