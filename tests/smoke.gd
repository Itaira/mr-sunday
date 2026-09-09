extends Node
## Smoke: every scene instantiates headless, the state rules hold, the routing works,
## and the island answers when its places are walked into and its things are poked by name.

const ISLAND := "res://scenes/island/island.tscn"
var errs := 0

func check(ok: bool, what: String) -> void:
	if ok:
		print("ok   ", what)
	else:
		print("FAIL ", what)
		errs += 1

func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func _ready() -> void:
	# task 1: renderer and input
	check(ProjectSettings.get_setting("rendering/renderer/rendering_method.web") == "gl_compatibility", "web falls back to compatibility")
	for a in ["move_forward", "move_back", "move_left", "move_right", "jump", "interact", "squint"]:
		check(InputMap.has_action(a), "input action " + a)
	check((InputMap.action_get_events("jump")[0] as InputEventKey).physical_keycode == KEY_SPACE, "space jumps")
	check(InputMap.action_get_events("squint")[0] is InputEventMouseButton, "the squint is the right mouse button")
	var env: Environment = Look.environment("island")
	check(env.fog_enabled and env.glow_enabled, "the island environment has fog and glow")
	check(Look.environment("living").fog_enabled == false, "the living world has no fog")
	# task 2: palette
	check(Palette.COLD != Palette.SICK and Palette.PAPER_ALL.size() == 12, "palette has the night and the paper")
	for p in ["res://scenes/menu/menu.tscn","res://scenes/prologue/prologue.tscn","res://scenes/heaven/paper/station.tscn","res://scenes/world/world_station.tscn"]:
		var ps = load(p)
		if ps == null:
			print("LOAD FAIL ", p); errs += 1; continue
		var inst = ps.instantiate()
		add_child(inst)
		await frames(2)
		print("ok ", p, " children=", inst.get_child_count())
		inst.queue_free()
		await frames(1)
	GameState.take("bag"); GameState.refuse(); GameState.earn("fork")
	print("bag=", GameState.bag, " fuse=", GameState.fuse(), " ledger=", GameState.ledger.keys())
	await _world()
	await _props()
	await _ground()
	# island and roam checks return in task 7
	GameState.complete_loop()
	print("corrupted=", GameState.is_corrupted(), " bag after reset=", GameState.bag)
	await SceneRouter.close_eyes(0.1)
	await SceneRouter.open_eyes(0.1)
	print("router ok")
	GameState.wipe()
	print("errors=", errs)
	get_tree().quit(errs)

func key(code: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)

func _world() -> void:
	## the body: it never turns on its own, W walks it, walls stop it, space lifts it, seats hold it
	var st = load("res://tests/world_probe.tscn").instantiate()
	add_child(st)
	await frames(3)
	st.teleport(Vector3(0, 0, 0), 0.0)
	await frames(10)
	check(absf(st.player.yaw) < 0.001 and absf(st.player.global_position.x) < 0.01, "the body never turns on its own")
	key(KEY_W, true)
	await frames(12)
	check(st.player.global_position.z < -0.05, "W walks forward")
	await frames(90)
	key(KEY_W, false)
	await frames(2)
	check(st.player.global_position.z > -3.7, "the wall stops him")
	st.teleport(Vector3(0, 0, -1.5), 0.0)
	await frames(3)
	check(st.zone_now == "here" and GameState.has_flag("probe_here"), "walking into a place fires it")
	check(st.hotspot_names() == ["the thing"], "the thing is named")
	st.poke("the thing")
	check(st.hits == 1, "poking a thing by name reaches it")
	st.teleport(Vector3(0, 0, 0.5), 0.0)
	await frames(4)
	check(st.hovered != null and st.hovered.label == "the thing", "the crosshair picks the thing in front of him")
	st.teleport(Vector3(0, 0, 8), 0.0)
	await frames(20)
	print("  fps=", Engine.get_frames_per_second(), " on_floor=", st.player.is_on_floor(), " y=", st.player.global_position.y)
	key(KEY_SPACE, true)
	await frames(8)
	key(KEY_SPACE, false)
	print("  after jump y=", st.player.global_position.y, " vy=", st.player.velocity.y)
	check(st.player.global_position.y > 0.2, "space jumps")
	await frames(200)
	check(st.player.is_on_floor(), "and he comes back down")
	var seat := Node3D.new()
	seat.position = Vector3(3, 0, 3)
	st.world.add_child(seat)
	st.player.sit(seat, 60.0, 0.05)
	await frames(12)
	print("  seated=", st.player.seated, " d=", st.player.global_position.distance_to(seat.global_position))
	check(st.player.seated and st.player.global_position.distance_to(seat.global_position) < 0.05, "he sits where the seat is")
	key(KEY_W, true)
	await frames(10)
	key(KEY_W, false)
	check(st.player.global_position.distance_to(seat.global_position) < 0.05, "seated, he stays put")
	st.player.look(200.0, 0.0)
	check(absf(st.player.yaw) <= 60.0, "seated, the head turns only so far")
	st.player.stand()
	check(not st.player.seated, "he stands")
	st.queue_free()
	await frames(1)

func _props() -> void:
	## a slot wears a placeholder until a glb with its name exists
	var p := Prop.make("nothing_here", "box", Vector3(1, 2, 1), Color.RED)
	add_child(p)
	check(p.is_placeholder, "a slot with no model is a placeholder")
	var mi: MeshInstance3D = null
	for c in p.mesh_root.get_children():
		if c is MeshInstance3D:
			mi = c
	check(mi != null and mi.material_override.resource_name == "placeholder", "the placeholder says so on its material")
	check(p.body != null and p.body.get_child(0) is CollisionShape3D, "the placeholder blocks")
	var t := Prop.make("tree_a", "tree", Vector3(2.4, 7.0, 2.4))
	add_child(t)
	check(t.mesh_root.get_child_count() == 4, "a placeholder tree is a trunk and three crowns")
	# a real model: a cube exported to glb from here, found by name
	var cube_root := Node3D.new()
	var cube := MeshInstance3D.new()
	cube.mesh = BoxMesh.new()
	cube.name = "cube"
	cube_root.add_child(cube)
	add_child(cube_root)
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	check(doc.append_from_scene(cube_root, st) == OK, "a glb can be written")
	check(doc.write_to_filesystem(st, "user://smoke_cube.glb") == OK, "and saved")
	Prop.search_paths = ["user://"]
	var real := Prop.make("smoke_cube", "box")
	add_child(real)
	Prop.search_paths = ["res://assets/models/"]
	check(not real.is_placeholder, "a slot with a model shows the model")
	check(real.body != null, "and the model has collision")
	var m := Prop.mesh_of("tree_b", Vector3(2.4, 7.0, 2.4), 3)
	check(m.get_surface_count() == 4, "a tree becomes one mesh for the forest")
	for n in [p, t, real, cube_root]:
		n.queue_free()
	await frames(1)

func _ground() -> void:
	## the ground is flat where the path runs, not elsewhere; the wood keeps off the path; the moon grins with the fuse
	var t := Terrain.make(Rect2(-20, -40, 40, 44), 7, [PackedVector2Array([Vector2(0, 0), Vector2(0, -30)])], [])
	add_child(t)
	check(absf(t.height_at(0, -10)) < 0.05, "the path is flat")
	check(absf(t.height_at(15, -10)) > 0.02, "the ground is not")
	check(t.height_at(0, 16) < -0.8, "the shore goes under the water")
	check(t.get_child_count() == 1 and t.get_child(0) is StaticBody3D, "the ground has collision")
	var f := Forest.make(t, 50, [Rect2(-3, -40, 6, 40)], [], 3)
	add_child(f)
	check(f.count == 50, "fifty trees")
	var on_path := 0
	for tr in f.trunks:
		if absf(tr.x) < 3.0 and tr.z < 0.0:
			on_path += 1
	check(on_path == 0, "none of them on the path")
	var m := Moon.make()
	add_child(m)
	GameState.hunger = 0.9
	await frames(3)
	check(is_equal_approx(m.grin_target, 1.0), "the grin follows the fuse")
	check(m.grin > 0.01, "and the moon is grinning")
	GameState.hunger = 0.0
	check(m.light.shadow_enabled, "the moon casts shadows")
	var w := Water.make()
	add_child(w)
	check(w.material_override is ShaderMaterial, "the water is a shader")
	for n in [t, f, m, w]:
		n.queue_free()
	await frames(1)

func _island() -> void:
	pass

func _roam() -> void:
	pass
