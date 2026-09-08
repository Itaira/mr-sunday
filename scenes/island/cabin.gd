## The cabin, from its own step. The warding circle, the burned photo, the clock at 11:47,
## the hat nailed through, the sandwich on the step. Knock, or go in. Afterwards, the road.
## It's a hut this loop. It grows a storey each time he lies to the Guide.
extends IslandStation

const INSIDE := "res://scenes/island/cabin_inside.tscn"
const ROAD := "res://scenes/island/road.tscn"
const DRAW := "res://scenes/island/drawings/"

var _mode := "front"
var _visits := 1
var _sandwich_looked := false

func _build_world() -> void:
	load_lines("res://scenes/island/cabin.json")
	lines = lines.outside
	look_enabled = true
	look_max_yaw = 30.0
	roam = true
	roam_bounds = Rect2(-14.0, -7.4, 28.0, 14.0)
	night = 0.85
	# coming back out of the cabin isn't a new visit; arriving from the path is
	if GameState.has_flag("cabin_returning"):
		GameState.set_flag("cabin_returning", false)
	else:
		GameState.set_flag("cabin_visits", int(GameState.flags.get("cabin_visits", 0)) + 1)
	_visits = int(GameState.flags.get("cabin_visits", 1))
	ambient = (lines.ambient as Array).duplicate()
	make_sea(P.PAPER_DEEP.darkened(0.42))  # night: grey paper. in daylight anything past .06 went photo-fade pink
	make_sky(P.INK)
	flat(load(DRAW + "moon.gd"), Vector3(28, 34, -170), 14.0, Vector2i(128, 128), 0.0, true, false, false)
	var tree := load(DRAW + "tree.gd")
	for i in 7:
		var x := -11.0 + i * 3.8 + sin(i * 2.3) * 1.6
		flat(tree, Vector3(x, 2.4, -14.0 - absf(sin(i * 1.3)) * 8.0), 4.8 + sin(i * 1.7) * 0.8, Vector2i(128, 256), 0.6, true, false, true)
	for i in 3:
		flat(tree, Vector3(-7.5 + i * 15.0 * (i % 2) - 1.0, 2.5, -3.0 - i * 2.5), 5.0, Vector2i(128, 256), 0.6, true, false, true)
	# the warding circle on the ground. wider every visit.
	var radius := 4.5 + (_visits - 1) * 2.5
	var ring := flat(load(DRAW + "ring.gd"), Vector3(0, 0.01, -8.0), radius * 2.0 * 512.0 / 472.0, Vector2i(512, 512), 0.0, false, false, false)
	ring.rotation_degrees = Vector3(-90, 0, 0)
	ring.pivot_bottom = false
	ring.canvas().set("radius_px", 236.0)
	ring.canvas().set("visits", _visits)
	# the cabin, and what's nailed to it. all of it scales together, wrongly.
	flat(load(DRAW + "cabin_front.gd"), Vector3(0, 3.2, -9.0), 6.4, Vector2i(512, 512), 1.3, true, false, true)
	var door := flat(load(DRAW + "door.gd"), Vector3(0, 1.49, -8.7), 1.85, Vector2i(128, 256), 1.3, true, false, false)
	# the photograph is never in the same place twice: by the door, on the step, in a tree
	var photo_spots := [Vector3(-0.85, 1.9, -8.65), Vector3(-0.7, 0.75, -8.25), Vector3(-3.2, 1.6, -3.4)]
	var photo := flat(load(DRAW + "photo_burned.gd"), photo_spots[(_visits - 1) % photo_spots.size()], 0.55, Vector2i(128, 160), 1.3 if _visits % 3 != 0 else 0.5, true, false, false)
	var clock := flat(load(DRAW + "clock.gd"), Vector3(0.95, 2.1, -8.65), 0.5, Vector2i(128, 128), 1.3, true, false, false)
	# the sandwich is on the step the first time. after that it's gone, and nobody took it.
	if _visits == 1:
		var sandwich := flat(load(DRAW + "sandwich.gd"), Vector3(0.55, 0.66, -8.3), 0.3, Vector2i(128, 96), 1.3, true, false, true)
		hotspot(sandwich, "the sandwich", _sandwich)
	# the talismans nearest the road. one more hat every visit.
	var tal := flat(load(DRAW + "talismans.gd"), Vector3(2.2 + (_visits - 1) * 0.8, 0.4, -3.6 + (_visits - 1) * 0.6), 0.8, Vector2i(128, 128), 0.5, true, false, true)
	for k in _visits:
		var a := PI * 0.5 + 0.55 + k * 0.5
		var hat := flat(load(DRAW + "hat_nailed.gd"), Vector3(cos(a) * radius, 0.45, -8.0 + sin(a) * radius), 0.9, Vector2i(128, 128), 0.5, true, false, true)
		hotspot(hat, "the hat" if k == 0 else "another hat", func(): _line(lines.hat))
	# a second set of footprints leaves the yard before you arrive
	var prints := flat(load(DRAW + "footprints.gd"), Vector3(3.0, 0.01, -5.0), 4.0, Vector2i(256, 256), 0.0, false, false, false)
	prints.rotation_degrees = Vector3(-90, 0, 40)
	prints.pivot_bottom = false
	# the only light: the window, while the lamp is on its hook
	if not GameState.has_item("lamp"):
		light(Vector3(-1.46, 2.3, -8.9), 2.2)
	hotspot(door, "the door", _door)
	hotspot(photo, "the photograph", func(): _line(lines.photo_loop2 if GameState.is_corrupted() else lines.photo))
	hotspot(clock, "the clock", func(): _line(lines.clock))
	hotspot(tal, "the circle", func(): _line(lines.talismans))
	hint.text = "click to look around   ·   WASD walks   ·   esc frees the mouse   ·   hold space to squint"

func _line(text: String, seconds := 2.6) -> void:
	say(text)
	get_tree().create_timer(seconds).timeout.connect(func(): if subtitle.text == text: say(""))

func _sandwich() -> void:
	_line(lines.sandwich_again if _sandwich_looked else lines.sandwich)
	_sandwich_looked = true

func _door() -> void:
	if _mode == "after_inside":
		_line(lines.door)
	else:
		_enter()

func _on_squint(on: bool) -> void:
	say(lines.squint if on else "")

func _opening() -> void:
	await wait(1.0)
	if GameState.has_flag("cabin_inside_done"):
		_mode = "after_inside"
		offer(lines.choices.road, lines.choices.back_in)
		return
	if _visits > 1:
		say(lines.again)
	else:
		for s in lines.opening:
			say(s)
			await wait(2.2)
		if GameState.has_flag("followed_dog"):
			say(lines.opening_dog)
		elif GameState.has_flag("fork_left"):
			say(lines.opening_left)
	await wait(2.2)
	say("")
	_offer_front()

func _offer_front() -> void:
	_mode = "front"
	# the polite option goes first when the fuse burns down
	if GameState.fuse() >= 1:
		offer(lines.choices.enter)
	else:
		offer(lines.choices.knock, lines.choices.enter)

func _choose(index: int) -> void:
	if done:
		return
	match _mode:
		"front":
			if GameState.fuse() < 1 and index == 0:
				_knock()
			else:
				_enter()
		"after_knock":
			_enter()
		"after_inside":
			if index == 0:
				_leave()
			else:
				_enter()

func _knock() -> void:
	close_choices()
	_mode = "after_knock"
	say(lines.knock)
	await wait(2.4)
	say("")
	offer(lines.choices.enter)

func _enter() -> void:
	if done:
		return
	done = true
	close_choices()
	say("")
	# walking up: the cabin shrinks as you go, and the door with it
	var tw := create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tw.set_parallel(true)
	tw.tween_property(camera, "rotation_degrees:y", 0.0, 2.4)
	tw.tween_property(camera, "position:z", -4.8, 2.6)
	await wait(2.6)
	SceneRouter.blink_to(INSIDE, 0.6)

func _leave() -> void:
	if done:
		return
	done = true
	close_choices()
	say(lines.leave)
	var tw := create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tw.set_parallel(true)
	tw.tween_property(camera, "rotation_degrees:y", 40.0, 3.2)
	tw.tween_property(camera, "position:x", 2.5, 3.4)
	await wait(3.4)
	SceneRouter.blink_to(ROAD, 0.8)
