## The road. A traveler by a fire offers bread: the tutorial for refuse-or-bind. A second set
## of footprints leaves the fire before you arrive. Then the Guide is beside you again, with the
## goal, the bag question, and "How did you slept?" — to which the only answer is "Fine".
extends IslandStation

const MENU := "res://scenes/menu/menu.tscn"
const DRAW := "res://scenes/island/drawings/"
const ITEM_NAMES := {"lamp": "lamp", "bread": "bread", "mirror": "mirror", "bag": "bag"}

const DOG_START := Vector3(-7.0, 0.45, -14.0)
const DOG_END := Vector3(-14.0, 0.45, -30.0)

var _guide: Flat
var _bread: Flat
var _dog: Flat
var _dog_t := 0.0
var _dog_said := false
var _mode := ""           # "bread", "bag", "sleep", "on"
var _bread_settled := false   # accepted. a refusal leaves it on the cloth.
var _refused := false
var _guide_started := false
var _talked := false
var _bag_options: Array = []

func _build_world() -> void:
	load_lines("res://scenes/island/road.json")
	look_enabled = true
	look_max_yaw = 32.0
	roam = true
	roam_bounds = Rect2(-12.0, -30.0, 24.0, 34.0)
	night = 0.85
	make_sea(P.PAPER_DEEP.darkened(0.42))
	make_sky(P.INK)
	flat(load(DRAW + "moon.gd"), Vector3(-36, 30, -170), 12.0, Vector2i(128, 128), 0.0, true, false, false)
	# the castle, far, marked HEAVEN. huge from here.
	flat(load(DRAW + "castle.gd"), Vector3(-10, 8, -90), 18.0, Vector2i(256, 256), 1.3, true, false, true)
	var tree := load(DRAW + "tree.gd")
	for i in 10:
		var side := -1.0 if i % 2 == 0 else 1.0
		flat(tree, Vector3(side * (4.5 + i * 0.9), 2.4, -6.0 - i * 3.2), 4.8 + sin(i * 1.7) * 0.8, Vector2i(128, 256), 0.6, true, false, true)
	# the dog, far off on the left, only at the edge of the lens. it won't come near the fire.
	_dog = flat(load(DRAW + "dog.gd"), DOG_START, 0.9, Vector2i(128, 96), 0.3, true, false, true, true)
	_dog.peripheral = true
	# the fire, the traveler, the bread
	flat(load(DRAW + "fire.gd"), Vector3(3.4, 0.5, -6.0), 1.0, Vector2i(128, 128), 0.5, true, false, false, true)
	var traveler := flat(load(DRAW + "traveler.gd"), Vector3(4.7, 0.8, -6.9), 1.6, Vector2i(192, 256), 0.5, true, false, true)
	_bread = flat(load(DRAW + "bread.gd"), Vector3(2.5, 0.2, -5.0), 0.36, Vector2i(128, 96), 0.5, true, false, true)
	var fire_spot := flats[flats.size() - 3]
	# the footprints, on the ground, leaving
	var prints := flat(load(DRAW + "footprints.gd"), Vector3(1.4, 0.01, -9.5), 5.0, Vector2i(256, 256), 0.0, false, false, false)
	prints.rotation_degrees = Vector3(-90, 0, 0)
	prints.pivot_bottom = false
	light(Vector3(3.4, 0.5, -6.0), 2.6)
	# the Guide. not here yet.
	_guide = flat(load(DRAW + "guide_stand.gd"), Vector3(-1.5, 0.92, -3.2), 1.85, Vector2i(192, 256), 0.5, true, false, true, true)
	_guide.visible = false
	hotspot(fire_spot, "the fire", func(): _line(lines.fire))
	hotspot(traveler, "the traveler", _traveler)
	hotspot(_bread, "the bread", _offer_bread)
	hotspot(prints, "the footprints", func(): _line(lines.footprints, 3.0))
	hint.text = "click to look around   ·   WASD walks   ·   esc frees the mouse   ·   hold space to squint"

func _process(delta: float) -> void:
	super(delta)
	if done or _dog == null:
		return
	var ang := looking_at(_dog.global_position)
	if ang > 30.0 and _dog_t < 1.0:
		_dog_t = minf(1.0, _dog_t + delta * 0.04)
		_dog.position = DOG_START.lerp(DOG_END, _dog_t)
	elif ang < 14.0 and _dog_t > 0.1 and not _dog_said and subtitle.text == "":
		_dog_said = true
		_line(lines.dog, 3.0)

func _line(text: String, seconds := 2.6) -> void:
	say(text)
	get_tree().create_timer(seconds).timeout.connect(func(): if subtitle.text == text: say(""))

func _on_squint(on: bool) -> void:
	say(lines.squint if on else "")

func _opening() -> void:
	await wait(1.2)
	for s in lines.opening:
		say(s)
		await wait(2.4)
	say("")

func _traveler() -> void:
	if _bread_settled:
		_line(lines.traveler_after_accept, 3.0)
		return
	if _refused and not _talked:
		_line(lines.traveler_after_refuse, 3.0)
		_talked = true
		return
	_line(lines.traveler_again if _talked else lines.traveler, 3.0)
	_talked = true
	_offer_bread()

func _offer_bread() -> void:
	if _bread_settled or done:
		return
	_mode = "bread"
	say(lines.bread_offer)
	# the polite refusal is the first thing the fuse takes
	if GameState.fuse() >= 1:
		offer(lines.choices.take)
	else:
		offer(lines.choices.take, lines.choices.refuse)

func _choose(index: int) -> void:
	if done:
		return
	match _mode:
		"bread":
			_settle_bread(index == 0)
		"bag":
			_answer_bag(index)
		"sleep":
			_fine()
		"on":
			_go_on()

func _settle_bread(taken: bool) -> void:
	close_choices()
	_mode = ""
	if taken:
		_bread_settled = true
		GameState.accept("bread")
		remove_hotspot("the bread")
		say(lines.accept)
	else:
		_refused = true
		GameState.refuse()
		say(lines.refuse)
	await wait(3.0)
	say("")
	_guide_returns()

func _guide_returns() -> void:
	## once, after the first answer either way
	if _guide_started or done:
		return
	_guide_started = true
	await wait(1.0)
	_guide.visible = true
	say(lines.guide_back)
	await wait(2.2)
	say("")
	guide_line.say(lines.guide_goal)
	await wait(3.0)
	guide_line.say(lines.guide_bag)
	await wait(0.8)
	_mode = "bag"
	_bag_options = [""]
	var labels := [lines.choices.nothing]
	for id in GameState.bag:
		if id == "bag":
			continue
		_bag_options.append(id)
		labels.append(lines.choices.show % ITEM_NAMES.get(id, id))
	offer_list(labels)

func _answer_bag(index: int) -> void:
	close_choices()
	var shown: String = _bag_options[index] if index < _bag_options.size() else ""
	var has_things := GameState.bag.size() > 1
	if shown == "":
		guide_line.say(lines.guide_nothing)
		if has_things:
			# a lie. he can't see it. the cabin grows.
			var lies := int(GameState.flags.get("lies", 0)) + 1
			GameState.set_flag("lies", lies)
			GameState.set_flag("cabin_storeys", 1 + mini(lies, 2))
			say_aside(lines.lie_aside)
	elif shown == "mirror":
		GameState.set_flag("showed_mirror")
		guide_line.clear()
		say(lines.guide_mirror)
	else:
		guide_line.say(lines.get("guide_" + shown, lines.guide_nothing))
	await wait(3.0)
	say_aside("")
	say("")
	guide_line.say(lines.guide_sleep)
	await wait(0.8)
	_mode = "sleep"
	offer(lines.choices.fine)

func _fine() -> void:
	close_choices()
	guide_line.say(lines.guide_fine)
	await wait(2.4)
	guide_line.clear()
	say(lines.on)
	await wait(0.6)
	_mode = "on"
	offer(lines.choices.on)

func _go_on() -> void:
	if done:
		return
	done = true
	close_choices()
	say(lines.end_placeholder)
	var tw := create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tw.set_parallel(true)
	tw.tween_property(camera, "rotation_degrees:y", 8.0, 3.0)
	tw.tween_property(camera, "position:z", -6.0, 3.6)
	await wait(3.6)
	# Heaven isn't built. the loop ends here for now, the way the dev button did.
	GameState.complete_loop()
	SceneRouter.reset_loop_to(MENU)
