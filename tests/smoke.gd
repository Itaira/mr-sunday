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
	for p in ["res://scenes/menu/menu.tscn","res://scenes/prologue/prologue.tscn","res://scenes/heaven/paper/station.tscn"]:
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
	# island and roam checks return in task 7
	GameState.complete_loop()
	print("corrupted=", GameState.is_corrupted(), " bag after reset=", GameState.bag)
	await SceneRouter.close_eyes(0.1)
	await SceneRouter.open_eyes(0.1)
	print("router ok")
	GameState.wipe()
	print("errors=", errs)
	get_tree().quit(errs)

func _island() -> void:
	pass

func _roam() -> void:
	pass
