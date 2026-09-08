## Inside the cabin. The old man on the floor with his two lines, the locked door with the
## humming behind it, the night lamp on its hook, the hatch with the smell, the wall of the
## same photograph. He turns a little more toward the door each visit.
extends IslandStation

const OUTSIDE := "res://scenes/island/cabin.tscn"
const DRAW := "res://scenes/island/drawings/"

var _old_man: Flat
var _hatch: Flat
var _door: Flat
var _said := 0
var _mouth_done := false
var _clock_said := false
var _turn_extra := 0.0
var _turn_noticed := false

func _build_world() -> void:
	load_lines("res://scenes/island/cabin.json")
	lines = lines.inside
	look_enabled = true
	look_max_yaw = 36.0
	roam = true
	roam_bounds = Rect2(-2.7, -4.0, 5.4, 6.0)
	night = 0.7
	ash = false
	ambient = (lines.ambient as Array).duplicate()
	make_room(P.BROWN_PAPER.darkened(0.38), P.KITCHEN.darkened(0.42))
	var visits := int(GameState.flags.get("cabin_visits", 1))
	# the old man. not a billboard: a cut-out turned a little more toward the door each time.
	_old_man = flat(load(DRAW + "old_man.gd"), Vector3(-1.5, 0.64, -3.4), 1.28, Vector2i(192, 256), 0.5, false, false, true)
	_old_man.rotation_degrees = Vector3(0, -10.0 + 18.0 * (visits - 1), 0)
	# the locked door, drawn correctly. through the squint it's the bedroom door.
	_door = flat(load(DRAW + "door.gd"), Vector3(1.3, 1.05, -4.55), 2.1, Vector2i(128, 256), 0.0, false, false, false)
	_door.squint_drawing = load(DRAW + "ph_bedroom_door.gd")
	# the lamp on its hook, unless it's already in the bag
	if not GameState.has_item("lamp"):
		var lamp := flat(load(DRAW + "lamp.gd"), Vector3(-2.75, 1.6, -3.2), 0.6, Vector2i(96, 128), 0.5, true, false, true)
		lamp.rotation_degrees = Vector3(0, 60, 0)
		hotspot(lamp, "the lamp", _take_lamp)
		light(Vector3(-2.75, 1.6, -3.2), 2.4)
	# the hatch in the floor
	_hatch = flat(load(DRAW + "hatch.gd"), Vector3(0.7, 0.02, -2.4), 1.2, Vector2i(256, 256), 0.0, false, false, false)
	_hatch.rotation_degrees = Vector3(-90, 0, 0)
	_hatch.pivot_bottom = false
	_hatch.canvas().set("open", not GameState.has_flag("hatch_closed"))
	# the wall of her
	var wall := flat(load(DRAW + "photo_wall.gd"), Vector3(3.15, 1.4, -2.2), 2.3, Vector2i(512, 512), 0.0, false, false, false)
	wall.rotation_degrees = Vector3(0, -90, 0)
	hotspot(_old_man, "the old man", _old_man_speaks)
	hotspot(_door, "the door", _touch_door)
	hotspot(_hatch, "the hatch", _reach_hatch)
	hotspot(wall, "the photographs", func(): _line(lines.photos, 3.2))
	hint.text = "click to look around   ·   WASD walks   ·   esc frees the mouse   ·   hold space to squint"

func _process(delta: float) -> void:
	super(delta)
	if done or _old_man == null:
		return
	# he turns toward the door while you're not looking. look back and he's turned.
	var ang := looking_at(_old_man.global_position)
	if ang > 58.0 and _turn_extra < 30.0:
		_turn_extra = minf(30.0, _turn_extra + delta * 6.0)
		_old_man.rotation_degrees.y += delta * 6.0
	elif ang < 20.0 and _turn_extra > 12.0 and not _turn_noticed and subtitle.text == "":
		_turn_noticed = true
		_line(lines.turned, 3.0)

func _line(text: String, seconds := 2.6) -> void:
	say(text)
	get_tree().create_timer(seconds).timeout.connect(func(): if subtitle.text == text: say(""))

func _on_squint(on: bool) -> void:
	say(lines.squint if on else "")

func _opening() -> void:
	await wait(0.8)
	if GameState.has_flag("humming_stopped"):
		say(lines.opening_quiet)
	else:
		for s in lines.opening:
			say(s)
	await wait(2.4)
	say("")
	offer(lines.choices.out)
	await wait(9.0)
	if not done and not _clock_said and subtitle.text == "":
		_clock_said = true
		_line(lines.wall_clock, 3.0)

func _old_man_speaks() -> void:
	# a third line, once, if the ledger has it
	if GameState.ledger.has("third_line") and not GameState.has_flag("third_line_said"):
		GameState.set_flag("third_line_said")
		_line(lines.third, 3.4)
		return
	if _said == 2 and not _mouth_done:
		_mouth_done = true
		_line(lines.mouth, 2.6)
		get_tree().create_timer(2.8).timeout.connect(func(): _line(lines.mouth_after, 2.4))
		return
	_line(lines.old_man[_said % 2], 2.4)
	_said += 1

func _touch_door() -> void:
	if GameState.has_flag("humming_stopped"):
		_line(lines.door_again)
		return
	GameState.set_flag("humming_stopped")
	say(lines.door_touch)
	await wait(1.4)
	_line(lines.door_locked, 2.0)

func _take_lamp() -> void:
	GameState.take("lamp")
	remove_hotspot("the lamp")
	# the room is darker without it. the pool on the floor goes with it.
	lights.clear()
	for f in flats:
		if f.drawing and f.drawing.resource_path.ends_with("light_pool.gd"):
			f.visible = false
	_line(lines.lamp, 2.8)

func _reach_hatch() -> void:
	if GameState.has_flag("hatch_closed"):
		_line(lines.hatch_again)
		return
	say(lines.hatch_smell)
	await wait(0.5)
	_hatch.canvas().set("open", false)
	_hatch.redraw()
	GameState.set_flag("hatch_closed")
	await wait(0.6)
	_line(lines.hatch_closed, 2.6)

func _choose(_index: int) -> void:
	if done:
		return
	done = true
	close_choices()
	GameState.set_flag("cabin_inside_done")
	GameState.set_flag("cabin_returning")
	say("")
	var tw := create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tw.tween_property(camera, "rotation_degrees:y", 150.0, 1.6)
	await wait(1.4)
	SceneRouter.blink_to(OUTSIDE, 0.5)
