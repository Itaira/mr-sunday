## The kitchen. The dream between the plane and the boat. Seated at the table, look only.
## Her back to him at the counter, humming; she never turns. The dog under the table. Her plate
## full, his empty. A man's jacket on the other chair, not his size. Then the ash starts.
extends WorldStation

const BOAT := "res://scenes/island/boat.tscn"

var L: Dictionary = {}
var _seat: Node3D
var _her: Prop
var _looked: Dictionary = {}
var _t_seated := 0.0
var _ending := false

func _build_world() -> void:
	kind = "living"
	load_lines("res://scenes/prologue/prologue.json")
	L = lines.kitchen
	if L.has("ambient"):
		ambient = (L.ambient as Array).duplicate()
	var room := Prop.make("kitchen", "none")
	if room.is_placeholder:
		var wall := Prop.placeholder_material(P.BONE)
		var lino := Prop.placeholder_material(P.LINO)
		var counter := Prop.placeholder_material(P.CLOTH)
		Shells.box_on(room, Vector3(4.4, 0.1, 4.4), Vector3(0, -0.05, 0), lino)
		Shells.box_on(room, Vector3(4.4, 0.1, 4.4), Vector3(0, 2.65, 0), wall, Vector3.ZERO, false)
		Shells.box_on(room, Vector3(4.4, 2.6, 0.1), Vector3(0, 1.3, -2.2), wall)
		Shells.box_on(room, Vector3(4.4, 2.6, 0.1), Vector3(0, 1.3, 2.2), wall)
		Shells.box_on(room, Vector3(0.1, 2.6, 4.4), Vector3(-2.2, 1.3, 0), wall)
		Shells.box_on(room, Vector3(0.1, 2.6, 4.4), Vector3(2.2, 1.3, 0), wall)
		Shells.box_on(room, Vector3(3.0, 0.9, 0.6), Vector3(-0.4, 0.45, -1.85), counter)
		Shells.box_on(room, Vector3(1.4, 1.0, 0.04), Vector3(0.2, 1.7, -2.16), Shells.glow(P.BONE.lightened(0.5), 1.05), Vector3.ZERO, false)   # the window, daylight
		Shells.box_on(room, Vector3(0.6, 1.1, 0.6), Vector3(1.8, 0.55, -1.85), Prop.placeholder_material(P.ENAMEL))   # the fridge? no: the stove
	world.add_child(room)
	var table := Prop.make("kitchen_table", "none")
	if table.is_placeholder:
		var wood := Prop.placeholder_material(P.WOOD.lightened(0.15))
		Shells.box_on(table, Vector3(1.3, 0.05, 0.9), Vector3(0, 0.74, 0), wood)
		for dx in [-0.55, 0.55]:
			for dz in [-0.35, 0.35]:
				Shells.box_on(table, Vector3(0.06, 0.74, 0.06), Vector3(dx, 0.37, dz), wood, Vector3.ZERO, false)
		Shells.box_on(table, Vector3(1.4, 0.01, 1.0), Vector3(0, 0.77, 0), Prop.placeholder_material(P.CLOTH.lightened(0.18)), Vector3.ZERO, false)   # the cloth
	table.position = Vector3(0, 0, 0.3)
	world.add_child(table)
	for i in 2:
		var chair := Prop.make("kitchen_chair", "none")
		if chair.is_placeholder:
			var wood := Prop.placeholder_material(P.WOOD.lightened(0.1))
			Shells.box_on(chair, Vector3(0.45, 0.05, 0.45), Vector3(0, 0.45, 0), wood)
			Shells.box_on(chair, Vector3(0.45, 0.5, 0.05), Vector3(0, 0.72, 0.2), wood, Vector3.ZERO, false)
			for dx in [-0.19, 0.19]:
				for dz in [-0.19, 0.19]:
					Shells.box_on(chair, Vector3(0.04, 0.45, 0.04), Vector3(dx, 0.22, dz), wood, Vector3.ZERO, false)
		chair.position = Vector3(0, 0, 0.3 + (0.85 if i == 0 else -0.85))
		chair.rotation_degrees.y = 0.0 if i == 0 else 180.0
		world.add_child(chair)
		if i == 0:
			_seat = Node3D.new()
			_seat.position = Vector3(0, 0.47, 0)
			chair.add_child(_seat)
		else:
			var jacket := Prop.make("jacket", "box", Vector3(0.52, 0.55, 0.12), Color("4a4f5c"), false)
			jacket.position = Vector3(0, 0.45, -0.24)
			jacket.rotation_degrees.y = 180.0
			chair.add_child(jacket)
			hotspot(jacket, "the jacket", func(): _look("jacket", L.jacket), 3.0)
	_her = Prop.make("her", "figure", Vector3(0.5, 1.65, 0.5))
	_her.position = Vector3(-0.4, 0, -1.45)
	_her.rotation_degrees.y = 180.0   # her back to him
	world.add_child(_her)
	hotspot(_her, "her", func(): _look("her", L.her_again if _looked.has("her") else L.her), 4.0)
	_her.act("stir")
	if _her.actor == null:
		# the placeholder can only sway; a real model stirs and sways in its own clip
		var sway := create_tween().set_loops().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
		sway.tween_property(_her, "rotation_degrees:y", 176.0, 1.3)
		sway.tween_property(_her, "rotation_degrees:y", 184.0, 1.3)
	var dog := Prop.make("dog", "none", Vector3.ONE, Color.WHITE, false)
	if dog.is_placeholder:
		Shells.box_on(dog, Vector3(0.36, 0.3, 0.9), Vector3(0, 0.15, 0), Prop.unlit_material(P.NIGHT.darkened(0.5)), Vector3.ZERO, false)
		Shells.box_on(dog, Vector3(0.26, 0.26, 0.3), Vector3(0, 0.3, -0.5), Prop.unlit_material(P.NIGHT.darkened(0.5)), Vector3.ZERO, false)
	dog.position = Vector3(0.25, 0, 0.35)
	dog.rotation_degrees.y = 30.0
	world.add_child(dog)
	dog.act("lie")   # under the table
	hotspot(dog, "the dog", func(): _look("dog", L.dog), 3.0)
	var his := Prop.make("plate", "cylinder", Vector3(0.28, 0.02, 0.28), P.PAPER, false)
	his.position = Vector3(0, 0.79, 0.62)
	world.add_child(his)
	hotspot(his, "your plate", func(): _look("plate", L.plate), 3.0)
	var hers := Prop.make("plate", "cylinder", Vector3(0.28, 0.02, 0.28), P.PAPER, false)
	hers.position = Vector3(0, 0.79, -0.02)
	world.add_child(hers)
	var bread := Prop.make("bread", "box", Vector3(0.24, 0.1, 0.16), P.KITCHEN.lightened(0.25), false)
	bread.position = Vector3(0, 0.02, 0)
	hers.add_child(bread)
	hotspot(hers, "her plate", func(): _look("her_plate", L.her_plate), 3.0)
	light(Vector3(0, 2.3, 0), P.TALLOW.lightened(0.55), 1.5, 9.0, 0.0).name = "CeilingLight"
	hint.text = "the mouse turns your head"

func _opening() -> void:
	take_spawn()
	teleport(Vector3(0, 0, 1.15), 0.0)
	await player.sit(_seat, 80.0, 0.05)
	player.look(0.0, -6.0)
	await wait(0.8)
	_lines(L.opening, 2.6)

func _look(key: String, text: String) -> void:
	_looked[key] = true
	_line(text, 3.0)
	if _looked.size() >= 3:
		_end()

func _process(delta: float) -> void:
	super(delta)
	if player.seated and not _ending:
		_t_seated += delta
		if _t_seated > 14.0:
			_end()

func _end() -> void:
	if _ending or done:
		return
	_ending = true
	done = true
	await wait(1.6)
	say(L.ash)
	_ash()
	await wait(2.4)
	SceneRouter.blink_to(BOAT, 1.2)

func _ash() -> void:
	var ash := CPUParticles3D.new()
	ash.amount = 60
	ash.lifetime = 4.0
	ash.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	ash.emission_box_extents = Vector3(1.5, 0.2, 0.2)
	ash.direction = Vector3(0, -1, 0)
	ash.gravity = Vector3(0, -0.3, 0)
	ash.initial_velocity_min = 0.1
	ash.initial_velocity_max = 0.3
	ash.scale_amount_min = 0.01
	ash.scale_amount_max = 0.02
	var qm := QuadMesh.new()
	qm.size = Vector2(1, 1)
	ash.mesh = qm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = P.GRAPHITE
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	ash.material_override = mat
	ash.position = Vector3(0.2, 2.3, -2.0)
	world.add_child(ash)
