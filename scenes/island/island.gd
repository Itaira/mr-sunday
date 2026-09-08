## The island, in one piece. The shore, the fork, the wood on the left, the cabin and its yard,
## the room inside it, the road with the fire, the gate marked HEAVEN. He walks all of it.
## Nothing here is a button: places fire when he walks into them, things answer when he reaches.
extends IslandStation

const MENU := "res://scenes/menu/menu.tscn"
const DRAW := "res://scenes/island/drawings/"
const ITEM_NAMES := {"lamp": "lamp", "bread": "bread", "mirror": "mirror", "bag": "bag"}

## where to start, for dev shortcuts: "", "shore", "fork", "yard", "inside", "road", "gate"
static var spawn := ""

# the map. z runs away from the shore; the cabin is up and to the right, the road beyond it.
const C := Vector3(14.0, 0.0, -32.0)        # cabin centre on the ground
const CABIN_W := 4.9
const CABIN_D := 5.2
const FIRE := Vector3(26.0, 0.5, -46.0)
const DOG_START := Vector3(-6.0, 0.45, -16.0)
const DOG_END := Vector3(-14.0, 0.45, -32.0)
const ROAD_DOG_START := Vector3(8.0, 0.45, -58.0)
const ROAD_DOG_END := Vector3(-2.0, 0.45, -78.0)

var L: Dictionary = {}
var _visits := 0
var _door: Flat
var _door_open := false
var _old_man: Flat
var _hatch: Flat
var _dog: Flat
var _dog_t := 0.0
var _dog_phase := "fork"
var _claws_said := false
var _looked_said := false
var _said := 0
var _mouth_done := false
var _clock_said := false
var _turn_extra := 0.0
var _turn_noticed := false
var _sandwich_looked := false
var _guide: Flat
var _bread: Flat
var _mode := ""
var _bread_settled := false
var _refused := false
var _guide_started := false
var _talked := false
var _bag_options: Array = []
var _lamp_pool: Flat

func _build_world() -> void:
	load_lines("res://scenes/island/island.json")
	L = lines
	roam = true
	look_enabled = true
	roam_bounds = Rect2(-30.0, -110.0, 70.0, 118.0)
	night = 0.85
	for k in L:
		if L[k].has("ambient"):
			ambient_by_zone[k] = L[k].ambient
	# the sea everywhere, the island's ground on top of it
	make_sea(P.BROWN_PAPER.darkened(0.45))
	make_sky(P.INK)
	floor_sheet(Rect2(-34, -114, 78, 122), P.PAPER_DEEP.darkened(0.42), 0.01)
	flat(load(DRAW + "shore.gd"), Vector3(0, 0, 7.0), 5.2, Vector2i(1024, 64), 0.0, false, true, false)
	flat(load(DRAW + "moon.gd"), Vector3(-40, 34, -190), 14.0, Vector2i(128, 128), 0.0, true, false, false)
	_build_shore()
	_build_fork()
	_build_cabin()
	_build_road()
	_build_gate()
	hint.text = "click to look around   ·   WASD walks   ·   esc frees the mouse   ·   hold space to squint"

# --- places ---------------------------------------------------------------------------------
func _build_shore() -> void:
	# the boat, and him in it, behind you. he isn't looking.
	var guide := _stand(flat(load(DRAW + "guide_back.gd"), Vector3(0.6, 0.0, 5.4), 1.75, Vector2i(256, 256), 0.0, false, true, true, true))
	guide.rotation_degrees = Vector3(0, 180, 0)
	hotspot(guide, "the man in the boat", func(): _line(L.shore.guide, 3.2))
	zone("shore", Vector2(0, 0), 7.0, _enter_shore)

func _build_fork() -> void:
	var path := flat(load(DRAW + "path.gd"), Vector3(0, 0.02, -10), 26.0, Vector2i(512, 512), 0.0, false, false, false)
	path.rotation_degrees = Vector3(-90, 0, 0)
	path.pivot_bottom = false
	var sign := _stand(flat(load(DRAW + "signpost.gd"), Vector3(1.4, 0, -12.0), 2.2, Vector2i(192, 256), 0.0, true, false, true))
	hotspot(sign, "the sign", func(): _line(L.fork.sign, 3.4))
	pillar(Vector2(1.4, -12.0), 0.2)
	var tree := load(DRAW + "tree.gd")
	# the wood on the left, thick; the dog leads through it
	for i in 14:
		var x := -4.5 - (i % 5) * 2.6 + sin(i * 2.3) * 1.2
		var z := -9.0 - i * 2.4
		_tree(tree, Vector3(x, 0, z), 4.8 + sin(i * 1.7) * 0.8)
	# a few on the right, thinning toward the cabin
	for i in 4:
		_tree(tree, Vector3(6.5 + i * 1.2, 0, -7.0 - i * 2.6), 4.4 + sin(i * 2.1) * 0.6)
	# one leans over the path, close enough to touch
	_tree(tree, Vector3(-2.6, 0, -6.0), 5.2).rotation_degrees.z = 8.0
	# the dog, only at the edge of the lens
	_dog = flat(load(DRAW + "dog.gd"), DOG_START, 0.9, Vector2i(128, 96), 0.0, true, false, true, true)
	_dog.peripheral = true
	zone("fork", Vector2(1.0, -12.0), 6.5, _enter_fork)
	zone("left", Vector2(-10.0, -22.0), 6.0, _enter_left)

func _stand(f: Flat) -> Flat:
	## flats are placed by their centre; this one was placed by its feet
	f.position.y += f.height * 0.5
	return f

func _tree(tree: GDScript, at: Vector3, h: float) -> Flat:
	var f := _stand(flat(tree, at, h, Vector2i(128, 256), 0.6, true, false, true))
	f.reference_distance = 9.0
	f.scale_min = 0.7
	f.scale_max = 1.8
	pillar(Vector2(at.x, at.z), 0.28)
	return f

func _build_cabin() -> void:
	var hw := CABIN_W * 0.5
	var hd := CABIN_D * 0.5
	var front := C.z + hd
	var back := C.z - hd
	var wall_col := P.KITCHEN.darkened(0.62)
	# the box: four walls with a doorway in the front, a floor, a ceiling
	wall(Vector2(C.x - hw, front), Vector2(C.x - 0.44, front), 2.75, wall_col)
	wall(Vector2(C.x + 0.44, front), Vector2(C.x + hw, front), 2.75, wall_col)
	wall(Vector2(C.x + hw, front), Vector2(C.x + hw, back), 2.75, wall_col)
	wall(Vector2(C.x + hw, back), Vector2(C.x - hw, back), 2.75, wall_col)
	wall(Vector2(C.x - hw, back), Vector2(C.x - hw, front), 2.75, wall_col)
	floor_sheet(Rect2(C.x - hw, back, CABIN_W, CABIN_D), P.BROWN_PAPER.darkened(0.38), 0.02)
	ceiling(Rect2(C.x - hw, back, CABIN_W, CABIN_D), 2.75, P.INK)
	# the face of it, drawn: the roof, the lit window, the hole where the door is
	var face := _stand(flat(load(DRAW + "cabin_front.gd"), Vector3(C.x, -0.45, front + 0.06), 6.4, Vector2i(512, 512), 0.0, false, false, true))
	# the door, drawn correctly, hinged on the left, standing in the hole
	_door = _stand(flat(load(DRAW + "door.gd"), Vector3(C.x - 0.44, 0.05, front + 0.03), 1.85, Vector2i(128, 256), 0.0, false, false, false))
	_door.hinge_left = true
	hotspot(_door, "the door", _open_door)
	# what's nailed by the door, on the step, around the yard
	_visits = int(GameState.flags.get("cabin_visits", 0))
	var visits_for_layout := maxi(_visits, 0)
	var photo_spots := [Vector3(C.x - 0.85, 1.6, front + 0.08), Vector3(C.x - 0.7, 0.42, front + 0.5), Vector3(C.x - 4.2, 1.2, front + 2.5)]
	var photo := flat(load(DRAW + "photo_burned.gd"), photo_spots[visits_for_layout % photo_spots.size()], 0.55, Vector2i(128, 160), 0.0, true, false, false)
	photo.pivot_bottom = false
	hotspot(photo, "the photograph", func(): _line(L.yard.photo_loop2 if GameState.is_corrupted() else L.yard.photo, 3.2))
	var clock := flat(load(DRAW + "clock.gd"), Vector3(C.x + 0.95, 1.85, front + 0.08), 0.5, Vector2i(128, 128), 0.0, true, false, false)
	clock.pivot_bottom = false
	hotspot(clock, "the clock", func(): _line(L.yard.clock))
	if visits_for_layout == 0:
		var sandwich := _stand(flat(load(DRAW + "sandwich.gd"), Vector3(C.x + 0.55, 0.12, front + 0.4), 0.3, Vector2i(128, 96), 0.0, true, false, true))
		hotspot(sandwich, "the sandwich", _sandwich)
	# the ring on the ground, wider every visit, and the things set along it
	var radius := 5.0 + visits_for_layout * 2.0
	var ring := flat(load(DRAW + "ring.gd"), Vector3(C.x, 0.03, C.z + 1.0), radius * 2.0 * 512.0 / 472.0, Vector2i(512, 512), 0.0, false, false, false)
	ring.rotation_degrees = Vector3(-90, 0, 0)
	ring.pivot_bottom = false
	ring.canvas().set("radius_px", 236.0)
	ring.canvas().set("visits", visits_for_layout + 1)
	var tal := _stand(flat(load(DRAW + "talismans.gd"), Vector3(C.x + radius * 0.7, 0, C.z + 1.0 + radius * 0.7), 0.8, Vector2i(128, 128), 0.0, true, false, true))
	hotspot(tal, "the circle", func(): _line(L.yard.talismans, 3.2))
	for k in visits_for_layout + 1:
		var a := PI * 0.5 + 0.55 + k * 0.5
		var hat := _stand(flat(load(DRAW + "hat_nailed.gd"), Vector3(C.x + cos(a) * radius, 0, C.z + 1.0 + sin(a) * radius), 0.9, Vector2i(128, 128), 0.0, true, false, true))
		hotspot(hat, "the hat" if k == 0 else "another hat", func(): _line(L.yard.hat, 3.0))
	var prints := flat(load(DRAW + "footprints.gd"), Vector3(C.x + 4.0, 0.03, front + 3.0), 4.0, Vector2i(256, 256), 0.0, false, false, false)
	prints.rotation_degrees = Vector3(-90, 0, 40)
	prints.pivot_bottom = false
	# trees around the yard, one with something in it
	var tree := load(DRAW + "tree.gd")
	for i in 5:
		_tree(tree, Vector3(C.x - 9.0 + i * 4.6, 0, back - 4.0 - absf(sin(i * 1.3)) * 3.0), 4.8 + sin(i * 1.7) * 0.8)
	_tree(tree, Vector3(C.x - 6.5, 0, front + 3.5), 5.0)
	_tree(tree, Vector3(C.x + 6.8, 0, front + 1.0), 4.6)
	# the only light outside: the window, while the lamp is on its hook
	if not GameState.has_item("lamp"):
		light(Vector3(C.x - 1.46, 1.8, front + 0.2), 2.2)
	# inside: the old man, the locked door, the lamp, the hatch, the wall of her
	_old_man = _stand(flat(load(DRAW + "old_man.gd"), Vector3(C.x - 1.6, 0, C.z - 1.4), 1.28, Vector2i(192, 256), 0.0, false, false, true))
	_old_man.rotation_degrees = Vector3(0, -10.0 + 18.0 * visits_for_layout, 0)
	hotspot(_old_man, "the old man", _old_man_speaks)
	pillar(Vector2(C.x - 1.6, C.z - 1.4), 0.35)
	var locked := _stand(flat(load(DRAW + "door.gd"), Vector3(C.x + 1.3, 0, back + 0.05), 2.1, Vector2i(128, 256), 0.0, false, false, false))
	locked.squint_drawing = load(DRAW + "ph_bedroom_door.gd")
	hotspot(locked, "the locked door", _touch_locked_door)
	if not GameState.has_item("lamp"):
		var lamp := flat(load(DRAW + "lamp.gd"), Vector3(C.x - hw + 0.12, 1.3, C.z), 0.6, Vector2i(96, 128), 0.0, false, false, true)
		lamp.rotation_degrees = Vector3(0, 90, 0)
		lamp.pivot_bottom = false
		hotspot(lamp, "the lamp", _take_lamp)
		light(Vector3(C.x - hw + 0.3, 1.5, C.z), 2.2)
		_lamp_pool = flats[flats.size() - 1]
	_hatch = flat(load(DRAW + "hatch.gd"), Vector3(C.x + 0.8, 0.04, C.z + 0.6), 1.2, Vector2i(256, 256), 0.0, false, false, false)
	_hatch.rotation_degrees = Vector3(-90, 0, 0)
	_hatch.pivot_bottom = false
	_hatch.canvas().set("open", not GameState.has_flag("hatch_closed"))
	hotspot(_hatch, "the hatch", _reach_hatch)
	var photos := _stand(flat(load(DRAW + "photo_wall.gd"), Vector3(C.x + hw - 0.06, 0.2, C.z), 2.3, Vector2i(512, 512), 0.0, false, false, false))
	photos.rotation_degrees = Vector3(0, -90, 0)
	hotspot(photos, "the photographs", func(): _line(L.inside.photos, 3.2))
	zone("yard", Vector2(C.x, front + 3.0), 9.0, _enter_yard)
	zone("inside", Vector2.ZERO, 0.0, _enter_inside, Rect2(C.x - hw, back, CABIN_W, CABIN_D))

func _build_road() -> void:
	# the road runs on past the cabin, bending left toward the castle
	var tree := load(DRAW + "tree.gd")
	for i in 12:
		var side := -1.0 if i % 2 == 0 else 1.0
		_tree(tree, Vector3(20.0 + side * (4.5 + (i % 4) * 1.2) - i * 0.9, 0, -40.0 - i * 3.6), 4.8 + sin(i * 1.7) * 0.8)
	flat(load(DRAW + "fire.gd"), FIRE, 1.0, Vector2i(128, 128), 0.0, true, false, false, true)
	var fire_spot := flats[flats.size() - 1]
	hotspot(fire_spot, "the fire", func(): _line(L.road.fire))
	pillar(Vector2(FIRE.x, FIRE.z), 0.5)
	var traveler := _stand(flat(load(DRAW + "traveler.gd"), Vector3(FIRE.x + 1.3, 0, FIRE.z - 0.9), 1.6, Vector2i(192, 256), 0.0, true, false, true))
	hotspot(traveler, "the traveler", _traveler)
	pillar(Vector2(FIRE.x + 1.3, FIRE.z - 0.9), 0.4)
	_bread = _stand(flat(load(DRAW + "bread.gd"), Vector3(FIRE.x - 0.9, 0.0, FIRE.z + 1.0), 0.36, Vector2i(128, 96), 0.0, true, false, true))
	hotspot(_bread, "the bread", _offer_bread)
	var prints := flat(load(DRAW + "footprints.gd"), Vector3(FIRE.x - 2.0, 0.03, FIRE.z - 3.5), 5.0, Vector2i(256, 256), 0.0, false, false, false)
	prints.rotation_degrees = Vector3(-90, 0, 0)
	prints.pivot_bottom = false
	hotspot(prints, "the footprints", func(): _line(L.road.footprints, 3.0))
	light(FIRE, 2.6)
	_guide = _stand(flat(load(DRAW + "guide_stand.gd"), Vector3(FIRE.x - 3.0, 0, FIRE.z + 2.0), 1.85, Vector2i(192, 256), 0.0, true, false, true, true))
	_guide.visible = false
	zone("road", Vector2(FIRE.x - 1.0, FIRE.z + 1.0), 9.0, _enter_road)

func _build_gate() -> void:
	var castle := _stand(flat(load(DRAW + "castle.gd"), Vector3(12.0, 0, -130.0), 18.0, Vector2i(256, 256), 1.3, true, false, true))
	castle.reference_distance = 40.0
	zone("gate", Vector2(14.0, -100.0), 8.0, _enter_gate)

# --- arriving --------------------------------------------------------------------------------
func _opening() -> void:
	match spawn:
		"fork": teleport(Vector3(0, 0, -6), 0.0)
		"yard": teleport(Vector3(C.x, 0, C.z + 10.0), 0.0)
		"inside": teleport(Vector3(C.x, 0, C.z + 1.6), 0.0)
		"road": teleport(Vector3(FIRE.x - 6.0, 0, FIRE.z + 6.0), -30.0)
		"gate": teleport(Vector3(14.0, 0, -92.0), 0.0)
		_: teleport(Vector3(0, 0, 0), 0.0)
	spawn = ""
	await wait(0.6)
	_process_zones()

func _line(text: String, seconds := 2.6) -> void:
	say(text)
	get_tree().create_timer(seconds).timeout.connect(func(): if subtitle.text == text: say(""))

func _lines(list: Array, each := 2.4) -> void:
	for s in list:
		say(s)
		await wait(each)
	if not done:
		say("")

func _enter_shore() -> void:
	if GameState.has_flag("island_shore_said"):
		return
	GameState.set_flag("island_shore_said")
	_lines(L.shore.opening)

func _enter_fork() -> void:
	if GameState.has_flag("island_fork_said"):
		return
	GameState.set_flag("island_fork_said")
	_lines(L.fork.opening)

func _enter_left() -> void:
	if GameState.has_flag("fork_left"):
		return
	GameState.set_flag("fork_left")
	if _dog_t > 0.3:
		GameState.set_flag("followed_dog")
	_line(L.fork.left, 3.2)

func _enter_yard() -> void:
	if GameState.has_flag("yard_now"):
		return
	GameState.set_flag("yard_now")
	GameState.set_flag("cabin_visits", int(GameState.flags.get("cabin_visits", 0)) + 1)
	var v := int(GameState.flags.get("cabin_visits", 1))
	if v > 1:
		_line(L.yard.again, 3.4)
		return
	if not GameState.has_flag("fork_right") and not GameState.has_flag("fork_left"):
		GameState.set_flag("fork_right")
	var list: Array = L.yard.opening.duplicate()
	if GameState.has_flag("followed_dog"):
		list.append(L.yard.opening_dog)
	elif GameState.has_flag("fork_left"):
		list.append(L.yard.opening_left)
	_lines(list, 2.6)

func _enter_inside() -> void:
	if GameState.has_flag("inside_said"):
		if GameState.has_flag("humming_stopped"):
			_line(L.inside.opening_quiet)
		return
	GameState.set_flag("inside_said")
	_lines(L.inside.opening, 2.4)
	get_tree().create_timer(9.0).timeout.connect(func():
		if not done and not _clock_said and in_zone("inside") and subtitle.text == "":
			_clock_said = true
			_line(L.inside.wall_clock, 3.0))

func _enter_road() -> void:
	_dog_phase = "road"
	_dog.position = ROAD_DOG_START
	_dog_t = 0.0
	if GameState.has_flag("road_said"):
		return
	GameState.set_flag("road_said")
	_lines(L.road.opening, 2.6)

func _enter_gate() -> void:
	if done:
		return
	done = true
	grab_mouse(false)
	await _lines(L.gate.opening, 2.8)
	# Heaven isn't built. the loop ends here, the real way.
	GameState.complete_loop()
	SceneRouter.reset_loop_to(MENU)

# --- every frame ------------------------------------------------------------------------------
func _process(delta: float) -> void:
	super(delta)
	if done:
		return
	# leaving the yard lets the next arrival count as a visit
	if GameState.has_flag("yard_now") and not in_zone("yard") and not in_zone("inside"):
		GameState.set_flag("yard_now", false)
	# the dog leads when you're not looking
	if _dog:
		var ang := looking_at(_dog.global_position)
		var a: Vector3 = DOG_START if _dog_phase == "fork" else ROAD_DOG_START
		var b: Vector3 = DOG_END if _dog_phase == "fork" else ROAD_DOG_END
		if ang > 30.0 and _dog_t < 1.0:
			_dog_t = minf(1.0, _dog_t + delta * 0.05)
			_dog.position = a.lerp(b, _dog_t)
			if _dog_phase == "fork" and _dog_t > 0.08 and not _claws_said and subtitle.text == "" and in_zone("fork"):
				_claws_said = true
				_line(L.fork.claws, 2.4)
		elif ang < 14.0 and _dog_t > 0.1 and subtitle.text == "":
			if _dog_phase == "fork" and _claws_said and not _looked_said:
				_looked_said = true
				_line(L.fork.looked, 2.0)
			elif _dog_phase == "road" and not GameState.has_flag("road_dog_said"):
				GameState.set_flag("road_dog_said")
				_line(L.road.dog, 3.0)
	# the old man turns toward the door while you're not looking
	if _old_man and in_zone("inside"):
		var ang := looking_at(_old_man.global_position)
		if ang > 58.0 and _turn_extra < 30.0:
			_turn_extra = minf(30.0, _turn_extra + delta * 6.0)
			_old_man.rotation_degrees.y += delta * 6.0
		elif ang < 20.0 and _turn_extra > 12.0 and not _turn_noticed and subtitle.text == "":
			_turn_noticed = true
			_line(L.inside.turned, 3.0)

func _on_squint(on: bool) -> void:
	if not on:
		say("")
		return
	match zone_now:
		"fork", "left": say(L.fork.squint)
		"yard": say(L.yard.squint)
		"inside": say(L.inside.squint)
		"road": say(L.road.squint)
		_: say("[the sand is a floor]")

# --- the yard ---------------------------------------------------------------------------------
func _sandwich() -> void:
	_line(L.yard.sandwich_again if _sandwich_looked else L.yard.sandwich)
	_sandwich_looked = true

func _open_door() -> void:
	if _door_open:
		_line(L.yard.door_open_again)
		return
	_door_open = true
	GameState.set_flag("cabin_inside_done")
	_line(L.yard.door_open, 3.6)
	var tw := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_door, "rotation_degrees:y", -105.0, 1.1)

# --- inside -----------------------------------------------------------------------------------
func _old_man_speaks() -> void:
	if GameState.ledger.has("third_line") and not GameState.has_flag("third_line_said"):
		GameState.set_flag("third_line_said")
		_line(L.inside.third, 3.4)
		return
	if _said == 2 and not _mouth_done:
		_mouth_done = true
		_line(L.inside.mouth, 2.6)
		get_tree().create_timer(2.8).timeout.connect(func(): _line(L.inside.mouth_after, 2.4))
		return
	_line(L.inside.old_man[_said % 2], 2.4)
	_said += 1

func _touch_locked_door() -> void:
	if GameState.has_flag("humming_stopped"):
		_line(L.inside.door_again)
		return
	GameState.set_flag("humming_stopped")
	say(L.inside.door_touch)
	await wait(1.4)
	_line(L.inside.door_locked, 2.0)

func _take_lamp() -> void:
	GameState.take("lamp")
	remove_hotspot("the lamp")
	# the room is darker without it, and the window outside goes out
	lights = lights.filter(func(l: Vector3): return l.distance_to(FIRE) < 1.0)
	if _lamp_pool:
		_lamp_pool.visible = false
	for f in flats:
		if f.drawing and f.drawing.resource_path.ends_with("cabin_front.gd"):
			f.redraw()
	_line(L.inside.lamp, 2.8)

func _reach_hatch() -> void:
	if GameState.has_flag("hatch_closed"):
		_line(L.inside.hatch_again)
		return
	say(L.inside.hatch_smell)
	await wait(0.5)
	_hatch.canvas().set("open", false)
	_hatch.redraw()
	GameState.set_flag("hatch_closed")
	await wait(0.6)
	_line(L.inside.hatch_closed, 2.6)

# --- the road ---------------------------------------------------------------------------------
func _traveler() -> void:
	if _bread_settled:
		_line(L.road.traveler_after_accept, 3.0)
		return
	if _refused and not _talked:
		_line(L.road.traveler_after_refuse, 3.0)
		_talked = true
		return
	_line(L.road.traveler_again if _talked else L.road.traveler, 3.0)
	_talked = true
	_offer_bread()

func _offer_bread() -> void:
	if _bread_settled or done:
		return
	_mode = "bread"
	say(L.road.bread_offer)
	if GameState.fuse() >= 1:
		offer(L.road.choices.take)
	else:
		offer(L.road.choices.take, L.road.choices.refuse)

func _choose(index: int) -> void:
	if done:
		return
	match _mode:
		"bread": _settle_bread(index == 0)
		"bag": _answer_bag(index)
		"sleep": _fine()

func _settle_bread(taken: bool) -> void:
	close_choices()
	_mode = ""
	if taken:
		_bread_settled = true
		GameState.accept("bread")
		remove_hotspot("the bread")
		say(L.road.accept)
	else:
		_refused = true
		GameState.refuse()
		say(L.road.refuse)
	await wait(3.0)
	say("")
	_guide_returns()

func _guide_returns() -> void:
	if _guide_started or done:
		return
	_guide_started = true
	await wait(1.0)
	# he stands where you'll see him: a step to your left
	var yaw := deg_to_rad(camera.rotation_degrees.y)
	var left := Vector3(-cos(yaw), 0, sin(yaw))
	var fwd := Vector3(-sin(yaw), 0, -cos(yaw))
	_guide.position = camera.position + fwd * 2.2 + left * 1.3
	_guide.position.y = 0.0   # the pivot is at his feet by now
	_guide.visible = true
	say(L.road.guide_back)
	await wait(2.2)
	say("")
	guide_line.say(L.road.guide_goal)
	await wait(3.0)
	guide_line.say(L.road.guide_bag)
	await wait(0.8)
	_mode = "bag"
	_bag_options = [""]
	var labels := [L.road.choices.nothing]
	for id in GameState.bag:
		if id == "bag":
			continue
		_bag_options.append(id)
		labels.append(L.road.choices.show % ITEM_NAMES.get(id, id))
	offer_list(labels)

func _answer_bag(index: int) -> void:
	close_choices()
	var shown: String = _bag_options[index] if index < _bag_options.size() else ""
	var has_things := GameState.bag.size() > 1
	if shown == "":
		guide_line.say(L.road.guide_nothing)
		if has_things:
			var lies := int(GameState.flags.get("lies", 0)) + 1
			GameState.set_flag("lies", lies)
			GameState.set_flag("cabin_storeys", 1 + mini(lies, 2))
			say_aside(L.road.lie_aside)
	elif shown == "mirror":
		GameState.set_flag("showed_mirror")
		guide_line.clear()
		say(L.road.guide_mirror)
	else:
		guide_line.say(L.road.get("guide_" + shown, L.road.guide_nothing))
	await wait(3.0)
	say_aside("")
	say("")
	guide_line.say(L.road.guide_sleep)
	await wait(0.8)
	_mode = "sleep"
	offer(L.road.choices.fine)

func _fine() -> void:
	close_choices()
	_mode = ""
	guide_line.say(L.road.guide_fine)
	await wait(2.4)
	guide_line.clear()
	_guide.visible = false
	say(L.road.guide_gone)
	await wait(2.4)
	_line(L.road.on, 3.4)
