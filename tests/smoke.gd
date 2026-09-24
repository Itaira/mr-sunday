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
	# Start from nothing. The suite shares user://sunday.save with any running copy of the game, and
	# several checks assert a clean menu, so without this the result depends on what was last
	# played. (Symptom when it bites: "the lantern is lit on a clean menu" fails at random.)
	GameState.wipe()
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
	check(Palette.COLD != Palette.SICK and Palette.ALL.size() == Palette.NIGHT_ALL.size() + Palette.PAPER_ALL.size(), "palette has the night and the paper")
	# the snap set is what Heaven may paint with. PHOTOFADE is a colour to draw a faded photo
	# with, never a target: alone near luma 0.65 it caught every lit mid-grey and went pink.
	check(not Palette.SNAP_SET.has(Palette.PHOTOFADE), "the snap set has no photo pink in it")
	# and the neutral ladder must have no gap wide enough to strand a value on a colour.
	var ladder := [Palette.INK, Palette.GRAPHITE, Palette.INK_SOFT, Palette.PAPER_DARK, Palette.PAPER_MID, Palette.PAPER_SHADE, Palette.PAPER_DEEP, Palette.PAPER]
	var gap := 0.0
	for i in ladder.size() - 1:
		gap = maxf(gap, absf(ladder[i + 1].get_luminance() - ladder[i].get_luminance()))
	check(gap < 0.2, "the paper ladder has no gap wider than a fifth of the range (%.2f)" % gap)
	for c in ladder:
		check(Palette.SNAP_SET.has(c), "the ladder is in the snap set")
	# task 2b: the buses. the sound design exists as routing before any file does.
	for b in ["Master", "Room", "World", "Tone", "Guide", "Score"]:
		check(AudioServer.get_bus_index(b) >= 0, "there is a %s bus" % b)
	var room := AudioServer.get_bus_index("Room")
	check(AudioServer.get_bus_send(AudioServer.get_bus_index("World")) == "Room", "the world sends through the room")
	check(AudioServer.get_bus_send(AudioServer.get_bus_index("Tone")) == "Room", "room tone sends through the room")
	# the load-bearing one: "the Guide's voice has no room tone" is a routing fact, not a note.
	check(AudioServer.get_bus_send(AudioServer.get_bus_index("Guide")) == "Master", "the Guide bypasses the room")
	check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Score")) < -60.0, "no music while he is calm")
	var had_lowpass := false
	for i in AudioServer.get_bus_effect_count(room):
		if AudioServer.get_bus_effect(room, i) is AudioEffectLowPassFilter:
			had_lowpass = true
	check(had_lowpass, "the room can be closed down (a lowpass on Room)")
	Sound.muffle(1.0, 0.0)
	await get_tree().process_frame
	check(Sound.muffled(), "the squint muffles the world")
	Sound.muffle(0.0, 0.0)
	# and silence is honest: asking for a sound that does not exist is counted, never faked.
	check(Sound.at(null, null) == null and Sound.missing_count() > 0, "a missing sound is counted, not faked")
	# task 2c: the clock. the game has one rate and it is not the display's.
	await frames(6)
	var twelfth := 1.0 / Step.PAPER_FPS
	check(absf(Step.paper_t / twelfth - roundf(Step.paper_t / twelfth)) < 0.0001, "the paper clock only ever lands on a twelfth")
	check(Step.notch(7.3, 2.0) == 8.0 and Step.notch(6.4, 2.0) == 6.0, "a notched turn steps, it does not glide")
	check(Step.held(6) == Step.paper_frame / 6, "a pose is held for whole frames")
	var t0 := Step.paper_t
	await frames(1)
	check(Step.paper_t == t0 or absf(Step.paper_t - t0 - twelfth) < 0.0001, "and it never advances by less than one")
	for p in ["res://scenes/menu/menu.tscn","res://scenes/prologue/plane.tscn","res://scenes/prologue/kitchen.tscn","res://scenes/heaven/paper/station.tscn","res://scenes/world/world_station.tscn","res://scenes/heaven/gate.tscn","res://scenes/island/boat.tscn",ISLAND]:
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
	await _actors()
	await _ground()
	await _menu()
	await _plane()
	await _boat()
	await _island()
	await _roam()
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

func _actors() -> void:
	## a rigged model plays motions by NAME, found loosely in its clips, on the world clock; a
	## motion with no clip is counted like a silent sound; a figure collides as a capsule
	var root := Node3D.new()
	root.name = "rig"
	var sk := Skeleton3D.new()
	sk.name = "Skeleton"
	root.add_child(sk)
	sk.add_bone("Hips")
	sk.set_bone_rest(0, Transform3D(Basis(), Vector3(0, 1, 0)))
	sk.reset_bone_poses()
	var arrays := BoxMesh.new().get_mesh_arrays()
	var n: int = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	for i in n:
		bones.append_array([0, 0, 0, 0])
		weights.append_array([1.0, 0.0, 0.0, 0.0])
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var body_mi := MeshInstance3D.new()
	body_mi.name = "Body"
	body_mi.mesh = am
	var skin := Skin.new()
	skin.add_bind(0, Transform3D(Basis(), Vector3(0, -1, 0)))
	body_mi.skin = skin
	sk.add_child(body_mi)
	body_mi.skeleton = NodePath("..")
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	root.add_child(ap)
	var anim := Animation.new()
	anim.length = 1.0
	anim.loop_mode = Animation.LOOP_LINEAR
	var tr := anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(tr, "Skeleton:Hips")
	anim.position_track_insert_key(tr, 0.0, Vector3(0, 1, 0))
	anim.position_track_insert_key(tr, 1.0, Vector3(0, 1.5, 0))
	var lib := AnimationLibrary.new()
	lib.add_animation("Sitting Idle", anim)
	ap.add_animation_library("", lib)
	add_child(root)
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	check(doc.append_from_scene(root, st) == OK and doc.write_to_filesystem(st, "user://smoke_rig.glb") == OK, "a rigged glb can be written")
	Prop.search_paths = ["user://"]
	var p := Prop.make("smoke_rig", "figure", Vector3(0.5, 1.7, 0.5))
	add_child(p)
	Prop.search_paths = ["res://assets/models/"]
	check(p.actor != null, "a model with a skeleton gets an Actor")
	if p.actor:
		check(p.actor.player.callback_mode_process == AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL, "it plays on the world clock, not the monitor's")
		check(p.actor.play("sit"), "\"Sitting Idle\" plays the motion \"sit\"")
		check(not p.actor.play("row") and Actor.missing.has("smoke_rig: row"), "a motion with no clip is counted, not faked")
		p.act("sit", true)
		check(p.actor.still and p.actor.clip != "", "a still figure holds its pose")
	check(p.body != null and p.body.get_child(0) is CollisionShape3D and (p.body.get_child(0) as CollisionShape3D).shape is CapsuleShape3D, "a figure collides as a capsule")
	var plain := Prop.make("nothing_moves_here", "box")
	add_child(plain)
	plain.act("walk")
	check(plain.actor == null, "a placeholder ignores motions")
	Actor.missing.erase("smoke_rig: row")
	for x in [p, plain, root]:
		x.queue_free()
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
	check(t.mesh_root.get_child_count() == 5, "a spire is a trunk and four narrow tiers")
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
	check(real.body != null and (real.body.get_child(0) as CollisionShape3D).shape is BoxShape3D, "a small model collides as one box, not a trimesh")
	# every model in the game went through tools/forge/grade.py: one look, whatever made it
	for f in DirAccess.get_files_at("res://assets/models/"):
		if not f.ends_with(".glb"):
			continue
		var bytes := FileAccess.get_file_as_bytes("res://assets/models/" + f)
		var js: Variant = JSON.parse_string(bytes.slice(20, 20 + bytes.decode_u32(12)).get_string_from_utf8())
		var graded: bool = js is Dictionary and js.get("asset", {}).get("extras", {}).has("graded")
		check(graded, "%s is graded (run tools/forge/grade.py)" % f)
		var slot := f.get_basename()
		var fig := Prop.make(slot, "box")
		add_child(fig)
		if fig.actor:  # Meshy's rigs come in centimetres; a figure a hundred times too small collides as a speck
			var h := Prop._local_aabb(fig.mesh_root.get_child(0)).size.y
			check(h > 0.3 and h < 3.0, "%s is measured in metres (%.2f m tall)" % [slot, h])
		fig.queue_free()
	var m := Prop.mesh_of("tree_b", Vector3(2.4, 7.0, 2.4), 3)
	check(m.get_surface_count() == 3, "a tree becomes one mesh for the forest")
	# four variants must be four SILHOUETTES, not four seeds: 480 copies of one cone is the
	# thing that reads as generated. Distinct part counts are the cheapest proof they differ.
	var shapes := {}
	for v in Forest.VARIANTS:
		shapes[v] = Prop.mesh_of(v, Vector3(2.4, 7.0, 2.4), 3).get_surface_count()
	check(shapes.values().max() - shapes.values().min() >= 2, "the wood has more than one tree in it (%s)" % str(shapes))
	check(shapes["tree_c"] == 3, "and one of them is a dead snag with no canopy")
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

func _menu() -> void:
	## the shore behind the title; new game goes to the plane; the corrupted menu uses less
	var m = load("res://scenes/menu/menu.tscn").instantiate()
	add_child(m)
	await frames(6)
	check(m.PROLOGUE == "res://scenes/prologue/plane.tscn", "new game boards the plane")
	check(m.btn_new != null and not m.player.can_move, "the camera stands still on the sand")
	check(m._lantern.visible, "the lantern is lit on a clean menu")
	GameState.loops_completed = 1
	m._build()
	check(not m._lantern.visible and m._moon.forced == 1.0, "corrupted: the lantern is out and the moon has stopped pretending")
	GameState.loops_completed = 0
	m.queue_free()
	await frames(1)

func _plane() -> void:
	## board, find 14A, sit, choose; then the kitchen, look only
	GameState.reset_run()
	var pl = load("res://scenes/prologue/plane.tscn").instantiate()
	add_child(pl)
	await frames(6)
	check(not pl.player.seated, "he boards standing")
	check(pl.hotspot_names().has("14A · yours") and pl.hotspot_names().has("13C · not yours"), "the seats are named")
	pl.poke("13C · not yours")
	await frames(2)
	check(not pl.player.seated and pl.subtitle.text.contains("Not yours"), "a wrong seat says so")
	pl.poke("14A · yours")
	await get_tree().create_timer(1.2).timeout
	check(pl.player.seated, "E on his seat sits him")
	check(pl.subtitle.text.contains("belt"), "the belt does itself")
	pl._choose(0)
	check(GameState.has_flag("prologue_choice_window") and pl.done, "the window closes his eyes")
	pl.queue_free()
	await frames(1)
	var k = load("res://scenes/prologue/kitchen.tscn").instantiate()
	add_child(k)
	await frames(8)
	check(k.player.seated, "the dream is seated")
	for n in ["her", "the dog", "your plate", "her plate", "the jacket"]:
		check(k.hotspot_names().has(n), n + " is there to look at")
	k.poke("the jacket")
	check(k.subtitle.text.contains("size"), "the jacket is not his size")
	k.poke("her")
	k.poke("the dog")
	await frames(2)
	check(k.done, "three things looked at, and the dream ends")
	k.queue_free()
	await frames(1)

func _boat() -> void:
	## seated; leaving the bag is refused and offered again; taking it lands the boat
	GameState.reset_run()
	var b = load("res://scenes/island/boat.tscn").instantiate()
	add_child(b)
	await frames(6)
	check(b.player.seated, "he sits in the boat")
	check(b.hotspot_names().has("the bag"), "the bag is at his feet")
	b._choose(1)
	await get_tree().create_timer(2.0).timeout
	check(GameState.hunger > 0.0 and b.choices.visible, "leaving the bag shortens the fuse and the boat doesn't land")
	b._choose(0)
	check(GameState.has_item("bag") and b.done, "taking the bag is the first mistake")
	b.queue_free()
	await frames(1)

func _island() -> void:
	GameState.reset_run()
	GameState.take("bag")
	var isl = load(ISLAND).instantiate()
	add_child(isl)
	await frames(4)
	check(isl.zone_now == "shore", "he starts on the shore")
	# the floor of the wood: what is UNDER the trees is what sells them.
	var cover := 0
	var kinds := 0
	for c in isl.world.get_children():
		if c is Scatter:
			kinds += 1
			for mmi in c.get_children():
				if mmi is MultiMeshInstance3D:
					cover += mmi.multimesh.instance_count
	check(kinds >= 4, "the ground has more than one kind of thing on it (%d)" % kinds)
	check(cover > 200, "and there are hundreds of them, not five rocks (%d)" % cover)
	check(isl.terrain.height_at(0, -6) == 0.0 and isl.terrain.height_at(isl.C.x, isl.C.z) == 0.0, "the path and the cabin stand on flat ground")
	# the yard: walking in counts the visit; the sandwich is nobody's; the clock says 11:47
	isl.teleport(Vector3(isl.C.x, 0, isl.C.z + 8.0), 0.0)
	await frames(3)
	check(isl.zone_now == "yard", "the yard is a place")
	check(int(GameState.flags.get("cabin_visits", 0)) == 1, "the cabin counts the visit")
	check(isl.hotspot_names().has("the sandwich"), "the sandwich is on the step")
	isl.poke("the sandwich")
	check(not GameState.has_item("sandwich"), "the sandwich is nobody's to take")
	isl.poke("the clock")
	check(isl.subtitle.text.contains("11:47"), "the clock says 11:47")
	# the second layer: drawn, not filtered. it must not be there until his eyes half-close,
	# and it must be reachable only then.
	check(isl.squint_only.size() > 0, "the island has a squint layer at all")
	check(not isl.squint_only[0].visible, "the second layer is not there with his eyes open")
	check(not isl.hotspot_names().has("the bedroom door"), "and it cannot be reached with them open")
	isl._show_squint_only(true)
	await frames(1)
	check(isl.squint_only[0].visible, "half-closing his eyes puts it there")
	check(isl.hotspot_names().has("the bedroom door"), "and it can be reached")
	isl.poke("the bedroom door")
	check(GameState.has_flag("saw_bedroom_door"), "the locked door is the bedroom door")
	isl._show_squint_only(false)
	await frames(1)
	check(not isl.squint_only[0].visible, "opening them takes it away again")
	# tidy up: a free verb that changes the image and never the outcome.
	check(isl.tidyable.size() >= 3, "the cabin has things that can be tidied")
	var before_bag: Array = GameState.bag.duplicate()
	var before_hunger: float = GameState.hunger
	var before_marks: int = GameState.marks
	var tidied0 := GameState.counted("tidied")
	var target = isl.tidyable.keys()[0]
	isl.hovered = target
	isl._on_tidy()
	await frames(1)
	check(GameState.counted("tidied") == tidied0 + 1, "the Guide counts what he tidied")
	check(GameState.bag == before_bag and GameState.hunger == before_hunger and GameState.marks == before_marks,
		"tidying changes the image and never the outcome")
	isl._on_tidy()
	check(GameState.counted("tidied") == tidied0 + 1, "and a thing already tidy cannot be tidied twice")
	# the count is the loop's, not the run's: closing his eyes must not wipe how tidy he was.
	GameState.reset_run()
	check(GameState.counted("tidied") == tidied0 + 1, "the chronicle survives his eyes closing")
	# the bible: the cabin "grows every time he lies to the Guide" — across the whole game, not
	# within one run. that only works if the count outlives reset_run().
	GameState.tally("lies"); GameState.tally("lies")
	GameState.record("cabin_storeys", 1 + mini(GameState.counted("lies"), 2))
	var storeys_before := int(GameState.chronicle.get("cabin_storeys", 1))
	check(storeys_before > 1, "lying adds a storey to the cabin")
	GameState.reset_run()
	check(int(GameState.chronicle.get("cabin_storeys", 1)) == storeys_before, "and the cabin does not shrink when he closes his eyes")
	# and Heaven must actually quote the island back at him: cabin_front.gd reads the storey count
	# and had never been hung on anything.
	var gate = load("res://scenes/heaven/gate.tscn").instantiate()
	add_child(gate)
	await frames(3)
	var names: Array = gate.hotspot_names()
	check(names.has("the cabin"), "Heaven shows him the cabin he lied to build (%s)" % str(names))
	check(names.has("the door"), "and the door with a photograph behind it")
	var drew := 0
	for f in gate.flats:
		if f.visible:
			drew += 1
	check(drew >= 14, "the gate is a drawn scene, not two flats on blank paper (%d)" % drew)
	gate.queue_free()
	await frames(1)
	# the Polaroid: closing his eyes makes a photograph of what he was TOLD, and it turns up on
	# the cabin wall next loop, over the older ones.
	var shots0 := GameState.photographs().size()
	GameState.take("lamp")
	for i in 4:
		GameState.refuse()
	GameState.complete_loop()
	var shots := GameState.photographs()
	check(shots.size() == shots0 + 1, "closing his eyes takes a photograph")
	check(shots[-1].has("items") and shots[-1].has("fuse") and shots[-1].has("lies"),
		"of what he was told: the bag, the fuse, the lies")
	check("lamp" in shots[-1]["items"] and int(shots[-1]["fuse"]) > 0, "and the facts are this run's")
	check(GameState.bag.is_empty(), "the run is wiped, but the photograph is not")
	var isl2 = load(ISLAND).instantiate()
	add_child(isl2)
	await frames(4)
	check(isl2.hotspot_names().has("the photograph of you"), "and next loop it is on the cabin wall")
	isl2.queue_free()
	await frames(1)
	# the door opens when reached for, and nothing is a button
	check(not isl.choices.visible, "no navigation buttons")
	isl.poke("the door")
	await frames(2)
	check(isl._door_open, "the door opens")
	await get_tree().create_timer(1.2).timeout
	# the wall stops him; the doorway doesn't
	var front: float = isl.C.z + isl.CABIN_D * 0.5
	isl.teleport(Vector3(isl.C.x - 1.6, 0, front + 1.2), 0.0)
	await frames(3)
	key(KEY_W, true)
	await frames(80)
	key(KEY_W, false)
	await frames(2)
	check(isl.player.global_position.z > front + 0.1, "the wall stops him")
	isl.teleport(Vector3(isl.C.x, 0, front + 1.2), 0.0)
	await frames(3)
	key(KEY_W, true)
	await frames(120)
	key(KEY_W, false)
	await frames(2)
	check(isl.zone_now == "inside", "the doorway lets him through")
	# inside: the lamp is the first thing he's allowed to take; the old man has two lines
	isl.teleport(Vector3(isl.C.x, 0, isl.C.z + 1.0), 0.0)
	await frames(3)
	check(isl.zone_now == "inside", "inside is a place")
	check(isl.hotspot_names().has("the lamp"), "the lamp is on the table")
	isl.poke("the lamp")
	check(GameState.has_item("lamp"), "the lamp goes in the bag")
	check(not isl.hotspot_names().has("the lamp"), "the table is empty once the lamp is taken")
	isl.poke("the old man")
	var first: String = isl.subtitle.text
	isl.poke("the old man")
	var second: String = isl.subtitle.text
	check(first != second and first != "" and second != "", "the old man has two lines")
	isl.poke("the locked door")
	check(GameState.has_flag("humming_stopped"), "the humming stops when the handle is touched")
	isl.poke("the hatch")
	await get_tree().create_timer(1.4).timeout
	check(GameState.has_flag("hatch_closed"), "the hatch closes before the hand arrives")
	for name in ["the stove", "the bed", "the shelf", "the photographs", "the well"]:
		check(isl.hotspot_names().has(name), name + " is there to reach for")
	# out and back: the second visit counts
	isl.teleport(Vector3(0, 0, -12), 0.0)
	await frames(3)
	isl.teleport(Vector3(isl.C.x, 0, isl.C.z + 8.0), 0.0)
	await frames(3)
	check(int(GameState.flags.get("cabin_visits", 0)) == 2, "coming back is another visit")
	# the road: the bread is an offer with two answers
	isl.teleport(Vector3(isl.FIRE.x - 4.0, 0, isl.FIRE.z + 4.0), 0.0)
	await frames(3)
	check(isl.zone_now == "road", "the road is a place")
	var marks_before := GameState.marks
	isl.poke("the bread")
	check(isl.choices.visible, "the bread is an offer with two answers")
	isl._choose(1)
	check(GameState.marks == marks_before and GameState.hunger > 0.0, "refusing the bread shortens the fuse")
	isl.poke("the bread")
	isl._choose(0)
	check(GameState.has_item("bread") and GameState.marks == marks_before + 1, "accepting the bread is a mark")
	# the gate: through it the world is paper
	isl.teleport(Vector3(isl.GATE.x, 0, isl.GATE.z + 2.0), 0.0)
	await frames(3)
	check(GameState.has_flag("gate_reached"), "the gate is reached")
	isl.queue_free()
	await frames(1)
	# the third line, once the ledger has it
	GameState.earn("third_line")
	isl = load(ISLAND).instantiate()
	add_child(isl)
	await frames(3)
	isl.poke("the old man")
	check(isl.subtitle.text.contains("bag"), "the third line unlocks from the ledger")
	isl.queue_free()
	await frames(1)

func _roam() -> void:
	## W walks him forward on the real island; the body never turns on its own
	GameState.reset_run()
	var isl = load(ISLAND).instantiate()
	add_child(isl)
	await frames(4)
	var z0: float = isl.player.global_position.z
	var yaw0: float = isl.player.yaw
	key(KEY_W, true)
	await frames(12)
	key(KEY_W, false)
	await frames(1)
	check(isl.player.global_position.z < z0 - 0.05, "W walks forward on the island")
	check(isl.player.yaw == yaw0, "the body never turns on its own")
	# the HUD is not a control strip. a verb is taught once, ever, where it is first needed.
	check(isl.hint.text.count("·") <= 1, "the hint is not a six-clause control strip (%s)" % isl.hint.text)
	var taught0 := GameState.counted("taught_walk")
	check(taught0 > 0, "walking was taught when he first had to walk")
	# and no scene may tell him to press a key that is not bound to the thing it names.
	for a in ["squint", "interact", "tidy", "jump"]:
		check(InputMap.has_action(a), "the action %s exists to be named" % a)
	var squint_has_space := false
	for e in InputMap.action_get_events("squint"):
		if e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_SPACE:
			squint_has_space = true
	check(not squint_has_space, "space is not bound to the squint, so nothing may say it is")
	isl.teach("walk", "click to look   ·   WASD walks")
	check(GameState.counted("taught_walk") == taught0, "and it is never taught a second time")
	isl.queue_free()
	await frames(1)
