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
	for p in ["res://scenes/menu/menu.tscn","res://scenes/prologue/prologue.tscn","res://scenes/island/boat.tscn",ISLAND]:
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

func _island() -> void:
	GameState.reset_run()
	GameState.take("bag")
	var isl = load(ISLAND).instantiate()
	add_child(isl)
	await frames(2)
	check(isl.zone_now == "shore", "he starts on the shore")
	# the yard: walking in counts the visit; the sandwich is nobody's; the clock says 11:47
	isl.teleport(Vector3(isl.C.x, 0, isl.C.z + 8.0), 0.0)
	await frames(2)
	check(isl.zone_now == "yard", "the yard is a place")
	check(int(GameState.flags.get("cabin_visits", 0)) == 1, "the cabin counts the visit")
	check(isl.hotspot_names().has("the sandwich"), "the sandwich is on the step")
	isl.poke("the sandwich")
	check(not GameState.has_item("sandwich"), "the sandwich is nobody's to take")
	isl.poke("the clock")
	check(isl.subtitle.text.contains("11:47"), "the clock says 11:47")
	# the door opens when reached for, and nothing is a button
	check(not isl.choices.visible, "no navigation buttons")
	isl.poke("the door")
	await frames(2)
	check(isl._door_open, "the door opens")
	# walking through the wall isn't possible; the doorway is
	isl.teleport(Vector3(isl.C.x - 1.5, 0, isl.C.z + isl.CABIN_D * 0.5 + 0.2), 0.0)
	var blocked: Vector3 = isl._resolve_blockers(Vector3(isl.C.x - 1.5, 0.9, isl.C.z + isl.CABIN_D * 0.5 - 0.1), isl.camera.position)
	check(blocked.z > isl.C.z + isl.CABIN_D * 0.5, "the wall stops him")
	var through: Vector3 = isl._resolve_blockers(Vector3(isl.C.x, 0.9, isl.C.z + isl.CABIN_D * 0.5 - 0.1), Vector3(isl.C.x, 0.9, isl.C.z + isl.CABIN_D * 0.5 + 0.2))
	check(absf(through.z - (isl.C.z + isl.CABIN_D * 0.5 - 0.1)) < 0.01, "the doorway lets him through")
	# inside: the lamp is the first thing he's allowed to take; the old man has two lines
	isl.teleport(Vector3(isl.C.x, 0, isl.C.z + 1.0), 0.0)
	await frames(2)
	check(isl.zone_now == "inside", "inside is a place")
	check(isl.hotspot_names().has("the lamp"), "the lamp is on its hook")
	isl.poke("the lamp")
	check(GameState.has_item("lamp"), "the lamp goes in the bag")
	check(not isl.hotspot_names().has("the lamp"), "the hook is empty once the lamp is taken")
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
	# out and back: the second visit counts
	isl.teleport(Vector3(0, 0, -12), 0.0)
	await frames(2)
	isl.teleport(Vector3(isl.C.x, 0, isl.C.z + 8.0), 0.0)
	await frames(2)
	check(int(GameState.flags.get("cabin_visits", 0)) == 2, "coming back is another visit")
	# the road: the bread is an offer with two answers
	isl.teleport(Vector3(isl.FIRE.x - 4.0, 0, isl.FIRE.z + 4.0), 0.0)
	await frames(2)
	check(isl.zone_now == "road", "the road is a place")
	var marks_before := GameState.marks
	isl.poke("the bread")
	check(isl.choices.visible, "the bread is an offer with two answers")
	isl._choose(1)
	check(GameState.marks == marks_before and GameState.hunger > 0.0, "refusing the bread shortens the fuse")
	isl.poke("the bread")
	isl._choose(0)
	check(GameState.has_item("bread") and GameState.marks == marks_before + 1, "accepting the bread is a mark")
	isl.queue_free()
	await frames(1)
	# the third line, once the ledger has it
	GameState.earn("third_line")
	isl = load(ISLAND).instantiate()
	add_child(isl)
	await frames(2)
	isl.poke("the old man")
	check(isl.subtitle.text.contains("bag"), "the third line unlocks from the ledger")
	isl.queue_free()
	await frames(1)

func _roam() -> void:
	## W walks him forward; the body never turns on its own; a click takes the mouse; esc gives it back
	GameState.reset_run()
	var isl = load(ISLAND).instantiate()
	add_child(isl)
	await frames(2)
	var z0: float = isl.camera.position.z
	var ev := InputEventKey.new()
	ev.keycode = KEY_W
	ev.physical_keycode = KEY_W
	ev.pressed = true
	Input.parse_input_event(ev)
	await frames(12)
	ev = InputEventKey.new()
	ev.keycode = KEY_W
	ev.physical_keycode = KEY_W
	ev.pressed = false
	Input.parse_input_event(ev)
	await frames(1)
	check(isl.camera.position.z < z0 - 0.05, "W walks forward")
	check(isl.camera.position.z >= isl.roam_bounds.position.y, "walking stays inside the bounds")
	var yaw0: float = isl.body_yaw
	await frames(40)
	check(is_equal_approx(isl.body_yaw, yaw0), "the body doesn't turn on its own")
	var mb := InputEventMouseButton.new()
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.pressed = true
	mb.position = Vector2(640, 360)
	isl._unhandled_input(mb)
	var mm := InputEventMouseMotion.new()
	mm.relative = Vector2(120, 0)
	isl._unhandled_input(mm)
	check(isl.captured() and isl.body_yaw < yaw0 - 5.0, "click grabs the mouse and motion turns him")
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.physical_keycode = KEY_ESCAPE
	esc.pressed = true
	isl._unhandled_input(esc)
	check(not isl.captured(), "esc frees the mouse")
	isl.queue_free()
	await frames(1)
