extends Node
func _ready() -> void:
	var errs := 0
	for p in ["res://scenes/menu/menu.tscn","res://scenes/prologue/prologue.tscn","res://scenes/island/boat.tscn","res://scenes/island/fork.tscn","res://scenes/island/cabin.tscn"]:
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
	GameState.complete_loop()
	print("corrupted=", GameState.is_corrupted(), " bag after reset=", GameState.bag)
	await SceneRouter.close_eyes(0.1)
	await SceneRouter.open_eyes(0.1)
	print("router ok")
	GameState.wipe()
	print("errors=", errs)
	get_tree().quit(errs)
