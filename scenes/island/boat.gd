## The boat. Night, water, oars. A robed man is rowing and calling him sir.
## The first station of the island. The bag choice that isn't one.
extends IslandStation

const ISLAND := "res://scenes/island/island.tscn"

var _refusals := 0
var _bag: Flat

func _build_world() -> void:
	load_lines("res://scenes/island/boat.json")
	night = 0.5
	make_sea(P.BROWN_PAPER.darkened(0.42))
	make_sky(P.BROWN_PAPER.darkened(0.4))
	# the flats, far to near
	flat(preload("res://scenes/island/drawings/moon.gd"), Vector3(30, 36, -175), 16.0, Vector2i(128, 128), 0.0, true, false, false)
	flat(preload("res://scenes/island/drawings/shore.gd"), Vector3(0, 2.6, -52), 5.2, Vector2i(1024, 64), 0.0, false, true, false)
	# the cabin is huge from the shore and shrinks as you walk to it (wrong_scale > 1)
	flat(preload("res://scenes/island/drawings/cabin.gd"), Vector3(19, 4.6, -46), 9.2, Vector2i(256, 256), 1.3, true, true, true)
	flat(preload("res://scenes/island/drawings/guide_back.gd"), Vector3(0, 0.86, -2.6), 1.75, Vector2i(256, 256), 0.5, false, true, true, true)
	_bag = flat(preload("res://scenes/island/drawings/bag.gd"), Vector3(0.62, 0.32, -1.35), 0.46, Vector2i(160, 128), 0.5, false, false, true)

func _on_squint(on: bool) -> void:
	say(lines.squint if on else "")

func _opening() -> void:
	await wait(1.4)
	for s in lines.opening:
		say(s)
		await wait(1.6)
	say("")
	await wait(0.4)
	guide_line.say(lines.forgot)
	await wait(1.2)
	offer(lines.choices.take, lines.choices.leave)

func _choose(index: int) -> void:
	if index == 0:
		_take()
	else:
		_leave()

func _leave() -> void:
	close_choices()
	GameState.refuse()
	var idx := mini(_refusals, lines.leave.size() - 1)
	var l: Dictionary = lines.leave[idx]
	_refusals += 1
	guide_line.clear()
	if l.who == "guide":
		guide_line.say(l.text)
	else:
		say(l.text)
	await wait(1.8)
	say("")
	offer(lines.choices.take, lines.choices.leave)

func _take() -> void:
	if done:
		return
	done = true
	close_choices()
	guide_line.clear()
	GameState.take("bag")
	if GameState.is_corrupted():
		GameState.take("mirror")
	_bag.visible = false
	say(lines.took_loop2 if GameState.is_corrupted() else lines.took)
	await wait(2.4)
	say("")
	guide_line.say(lines.she_said)
	await wait(1.4)
	say_aside(lines.aside)
	await wait(2.6)
	guide_line.say(lines.sorry)
	await wait(1.8)
	guide_line.clear()
	say_aside("")
	say(lines.turn)
	# the boat turns toward the shore: a real camera move through the diorama
	var tw := create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tw.tween_property(camera, "rotation_degrees:y", -14.0, 3.2)
	await wait(3.0)
	SceneRouter.blink_to(ISLAND, 0.8)
