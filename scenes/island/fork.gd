## The fork. Right to a cabin, left unmarked. The dog at the left path, peripheral only.
## It leads when you're not looking. Turn to face it and it stops, and fades.
extends IslandStation

const CABIN := "res://scenes/island/cabin.tscn"
const DOG_START := Vector3(-5.5, 0.45, -9.0)
const DOG_END := Vector3(-13.0, 0.45, -24.0)

var _dog: Flat
var _dog_t := 0.0
var _claws_said := false
var _looked_said := false

func _build_world() -> void:
	load_lines("res://scenes/island/fork.json")
	look_enabled = true
	roam = true
	roam_bounds = Rect2(-14.0, -34.0, 28.0, 38.0)
	night = 0.8
	make_sea(P.PAPER_DEEP.darkened(0.4))   # the shore: it gives underfoot
	make_sky(P.INK)
	flat(preload("res://scenes/island/drawings/moon.gd"), Vector3(-40, 34, -170), 14.0, Vector2i(128, 128), 0.0, true, false, false)
	# the path, drawn on the ground
	var path := flat(preload("res://scenes/island/drawings/path.gd"), Vector3(0, 0.02, -22), 48.0, Vector2i(512, 512), 0.0, false, false, false)
	path.rotation_degrees = Vector3(-90, 0, 0)
	# trees on the left, bark on the inside
	var tree := preload("res://scenes/island/drawings/tree.gd")
	for i in 9:
		var x := -5.5 - i * 1.9 + sin(i * 2.3) * 1.2
		var z := -8.0 - i * 3.6
		flat(tree, Vector3(x, 2.4, z), 4.8 + sin(i * 1.7) * 0.8, Vector2i(128, 256), 0.6, true, false, true)
	for i in 4:
		flat(tree, Vector3(7.0 + i * 1.4, 2.2, -16.0 - i * 6.0), 4.4 + sin(i * 2.1) * 0.6, Vector2i(128, 256), 0.6, true, false, true)
	# one tree leans over the path, close enough to touch
	flat(tree, Vector3(-3.2, 2.6, -4.5), 5.2, Vector2i(128, 256), 0.6, true, false, true).rotation_degrees.z = 8.0
	# the sign
	flat(preload("res://scenes/island/drawings/signpost.gd"), Vector3(1.2, 1.1, -6.5), 2.2, Vector2i(192, 256), 0.4, true, false, true)
	# the cabin, right, huge from here
	flat(preload("res://scenes/island/drawings/cabin.gd"), Vector3(16, 4.4, -40), 8.8, Vector2i(256, 256), 1.3, true, false, true)
	# the dog. only at the edge of the lens.
	_dog = flat(preload("res://scenes/island/drawings/dog.gd"), DOG_START, 0.9, Vector2i(128, 96), 0.3, true, false, true, true)
	_dog.peripheral = true

func _process(delta: float) -> void:
	super(delta)
	if done or _dog == null:
		return
	# the dog leads when you're not looking
	var ang := looking_at(_dog.global_position)
	if ang > 30.0 and _dog_t < 1.0:
		_dog_t = minf(1.0, _dog_t + delta * 0.05)
		_dog.position = DOG_START.lerp(DOG_END, _dog_t)
		if _dog_t > 0.08 and not _claws_said and subtitle.text == "":
			_claws_said = true
			say(lines.claws)
			get_tree().create_timer(2.4).timeout.connect(func(): if subtitle.text == lines.claws: say(""))
	elif ang < 14.0 and _claws_said and not _looked_said and subtitle.text == "":
		_looked_said = true
		say(lines.looked)
		get_tree().create_timer(2.0).timeout.connect(func(): if subtitle.text == lines.looked: say(""))

func _on_squint(on: bool) -> void:
	say(lines.squint if on else "")

func _opening() -> void:
	await wait(1.2)
	for s in lines.opening:
		say(s)
		await wait(2.0)
	say("")
	await wait(0.4)
	offer(lines.choices.right, lines.choices.left)

func _choose(index: int) -> void:
	if done:
		return
	done = true
	close_choices()
	var went_left := index == 1
	GameState.set_flag("fork_left" if went_left else "fork_right")
	if went_left and _dog_t > 0.3:
		GameState.set_flag("followed_dog")
	say(lines.left if went_left else lines.right)
	var tw := create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tw.set_parallel(true)
	tw.tween_property(camera, "rotation_degrees:y", 26.0 if went_left else -22.0, 3.0)
	tw.tween_property(camera, "position:z", -4.0, 3.4)
	await wait(3.4)
	SceneRouter.blink_to(CABIN, 0.8)
