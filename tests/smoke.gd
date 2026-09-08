extends Node
## Smoke: every scene instantiates headless, the state rules hold, the routing works,
## and the stations' hotspots do what the bible says when poked by name.

var errs := 0

func check(ok: bool, what: String) -> void:
	if ok:
		print("ok   ", what)
	else:
		print("FAIL ", what)
		errs += 1

func _ready() -> void:
	for p in ["res://scenes/menu/menu.tscn","res://scenes/prologue/prologue.tscn","res://scenes/island/boat.tscn","res://scenes/island/fork.tscn","res://scenes/island/cabin.tscn","res://scenes/island/cabin_inside.tscn","res://scenes/island/road.tscn"]:
		var ps = load(p)
		if ps == null:
			print("LOAD FAIL ", p); errs += 1; continue
		var inst = ps.instantiate()
		add_child(inst)
		await get_tree().process_frame
		await get_tree().process_frame
		print("ok ", p, " children=", inst.get_child_count())
		inst.queue_free()
		await get_tree().process_frame
	GameState.take("bag"); GameState.refuse(); GameState.earn("fork")
	print("bag=", GameState.bag, " fuse=", GameState.fuse(), " ledger=", GameState.ledger.keys())
	await _cabin()
	await _road()
	await _roam()
	GameState.complete_loop()
	print("corrupted=", GameState.is_corrupted(), " bag after reset=", GameState.bag)
	await SceneRouter.close_eyes(0.1)
	await SceneRouter.open_eyes(0.1)
	print("router ok")
	GameState.wipe()
	print("errors=", errs)
	get_tree().quit(errs)

func _cabin() -> void:
	GameState.reset_run()
	GameState.take("bag")
	# outside: the sandwich is not takeable, the visit counter climbs
	var outside = load("res://scenes/island/cabin.tscn").instantiate()
	add_child(outside)
	await get_tree().process_frame
	await get_tree().process_frame
	check(int(GameState.flags.get("cabin_visits", 0)) == 1, "cabin counts the visit")
	check(outside.hotspot_names().has("the sandwich"), "cabin outside has the sandwich")
	outside.poke("the sandwich")
	check(not GameState.has_item("sandwich"), "the sandwich is nobody's to take")
	outside.poke("the clock")
	check(outside.subtitle.text.contains("11:47"), "the clock says 11:47")
	outside.queue_free()
	await get_tree().process_frame
	# inside: the lamp is the first thing he's allowed to take. the old man has two lines.
	var inside = load("res://scenes/island/cabin_inside.tscn").instantiate()
	add_child(inside)
	await get_tree().process_frame
	await get_tree().process_frame
	check(inside.hotspot_names().has("the lamp"), "cabin inside has the lamp")
	inside.poke("the lamp")
	check(GameState.has_item("lamp"), "the lamp goes in the bag")
	check(not inside.hotspot_names().has("the lamp"), "the hook is empty once the lamp is taken")
	inside.poke("the old man")
	var first: String = inside.subtitle.text
	inside.poke("the old man")
	var second: String = inside.subtitle.text
	check(first != second and first != "" and second != "", "the old man has two lines")
	inside.poke("the door")
	check(GameState.has_flag("humming_stopped"), "the humming stops when the handle is touched")
	inside.poke("the hatch")
	await get_tree().create_timer(0.8).timeout
	check(GameState.has_flag("hatch_closed"), "the hatch closes before the hand arrives")
	inside.queue_free()
	await get_tree().process_frame
	# the third line, once the ledger has it
	GameState.earn("third_line")
	inside = load("res://scenes/island/cabin_inside.tscn").instantiate()
	add_child(inside)
	await get_tree().process_frame
	await get_tree().process_frame
	inside.poke("the old man")
	check(inside.subtitle.text.contains("bag"), "the third line unlocks from the ledger")
	inside.queue_free()
	await get_tree().process_frame

func _roam() -> void:
	## W walks him forward inside the bounds; the squint is space now, not S
	var fork = load("res://scenes/island/fork.tscn").instantiate()
	add_child(fork)
	await get_tree().process_frame
	await get_tree().process_frame
	var z0: float = fork.camera.position.z
	var ev := InputEventKey.new()
	ev.keycode = KEY_W
	ev.physical_keycode = KEY_W
	ev.pressed = true
	Input.parse_input_event(ev)
	for i in 12:
		await get_tree().process_frame
	ev = InputEventKey.new()
	ev.keycode = KEY_W
	ev.physical_keycode = KEY_W
	ev.pressed = false
	Input.parse_input_event(ev)
	await get_tree().process_frame
	check(fork.camera.position.z < z0 - 0.05, "W walks forward")
	var yaw0: float = fork.body_yaw
	for i in 40:
		await get_tree().process_frame
	check(is_equal_approx(fork.body_yaw, yaw0), "the body doesn't turn on its own")
	# a click takes the mouse; moving it turns him; esc gives it back
	var mb := InputEventMouseButton.new()
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.pressed = true
	mb.position = Vector2(640, 360)
	fork._unhandled_input(mb)
	var mm := InputEventMouseMotion.new()
	mm.relative = Vector2(120, 0)
	fork._unhandled_input(mm)
	check(fork.captured() and fork.body_yaw < yaw0 - 5.0, "click grabs the mouse and motion turns him")
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.physical_keycode = KEY_ESCAPE
	esc.pressed = true
	fork._unhandled_input(esc)
	check(not fork.captured(), "esc frees the mouse")
	check(fork.camera.position.z >= fork.roam_bounds.position.y, "walking stays inside the bounds")
	check(not InputMap.action_get_events("squint").is_empty() and (InputMap.action_get_events("squint")[0] as InputEventKey).physical_keycode == KEY_SPACE, "the squint is space")
	fork.queue_free()
	await get_tree().process_frame

func _road() -> void:
	var road = load("res://scenes/island/road.tscn").instantiate()
	add_child(road)
	await get_tree().process_frame
	await get_tree().process_frame
	var marks_before := GameState.marks
	road.poke("the bread")
	check(road.choices.visible, "the bread is an offer with two answers")
	road._choose(1)
	check(GameState.marks == marks_before and GameState.hunger > 0.0, "refusing the bread shortens the fuse")
	road.poke("the bread")
	road._choose(0)
	check(GameState.has_item("bread") and GameState.marks == marks_before + 1, "accepting the bread is a mark")
	road.queue_free()
	await get_tree().process_frame
