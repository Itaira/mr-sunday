## The island, in one piece. The shore, the fork, the wood on the left, the cabin and its yard,
## the room inside it, the road with the fire, the gate marked HEAVEN. He walks all of it.
## Nothing here is a button: places fire when he walks into them, things answer when he reaches.
## A real place now: terrain, a wood by the hundred, the moon and its shadows, lights that
## should not be there. Every object is a Prop slot waiting for the user's model.
extends WorldStation

const HEAVEN := "res://scenes/heaven/gate.tscn"
const DRAW := "res://scenes/heaven/paper/drawings/"
const ITEM_NAMES := {"lamp": "lamp", "bread": "bread", "mirror": "mirror", "bag": "bag"}

# the map. z runs away from the shore; the cabin is up and to the right, the road beyond it.
const C := Vector3(14.0, 0.0, -32.0)        # cabin centre on the ground
const CABIN_W := 4.9
const CABIN_D := 5.2
const WALL_H := 2.6
const FIRE := Vector3(26.0, 0.0, -46.0)
const GATE := Vector3(14.0, 0.0, -100.0)
const CASTLE := Vector3(12.0, 0.0, -172.0)
const DOG_START := Vector3(-6.0, 0.0, -16.0)
const DOG_END := Vector3(-14.0, 0.0, -32.0)
const ROAD_DOG_START := Vector3(8.0, 0.0, -58.0)
const ROAD_DOG_END := Vector3(-2.0, 0.0, -78.0)

var L: Dictionary = {}
var terrain: Terrain
var _door: Prop
var _door_open := false
var _old_man: Prop
var _hatch: Prop
var _hatch_lid: MeshInstance3D
var _hatch_light: Lamp
var _dog: Prop
var _dog_t := 0.0
var _dog_away := 0.0
var _dog_phase := "fork"
var _claws_said := false
var _looked_said := false
var _said := 0
var _mouth_done := false
var _clock_said := false
var _turn_extra := 0.0
var _turn_noticed := false
var _sandwich_looked := false
var _guide: Prop
var _bread: Prop
var _mode := ""
var _bread_settled := false
var _refused := false
var _guide_started := false
var _talked := false
var _bag_options: Array = []
var _lamp_light: Lamp
var _window_light: Lamp
var _window_pane: MeshInstance3D
var _bedroom_door: Flat
var _visits := 0

func _build_world() -> void:
	kind = "island"
	load_lines("res://scenes/island/island.json")
	L = lines
	for k in L:
		if L[k] is Dictionary and L[k].has("ambient"):
			ambient_by_zone[k] = L[k].ambient
	var hw := CABIN_W * 0.5
	var hd := CABIN_D * 0.5
	var paths := [
		PackedVector2Array([Vector2(0, 9), Vector2(0, 0), Vector2(1, -12)]),
		PackedVector2Array([Vector2(1, -12), Vector2(-6, -20), Vector2(-14, -32), Vector2(-10, -44), Vector2(2, -50)]),
		PackedVector2Array([Vector2(1, -12), Vector2(8, -19), Vector2(14, -24)]),
		PackedVector2Array([Vector2(16, -26), Vector2(22, -36), Vector2(26, -44), Vector2(22, -60), Vector2(10, -80), Vector2(14, -100), Vector2(13, -140)]),
	]
	var flats := [Rect2(C.x - hw - 1.5, C.z - hd - 3.0, CABIN_W + 3.0, CABIN_D + 4.5), Rect2(C.x - 7.0, C.z + hd, 14.0, 8.0), Rect2(FIRE.x - 4, FIRE.z - 4, 8, 8), Rect2(GATE.x - 5, GATE.z - 4, 10, 8)]
	terrain = Terrain.make(Rect2(-90, -230, 180, 248), 7, paths, flats, 6.0)
	world.add_child(terrain)
	world.add_child(Water.make())
	world.add_child(Moon.make())
	var want := 220 if Look.is_web else 480
	var keep := [Rect2(-90, -2, 180, 30), Rect2(C.x - hw - 2.5, C.z - hd - 4.0, CABIN_W + 5.0, CABIN_D + 6.0), Rect2(C.x - 8.0, C.z + hd, 16.0, 9.0)]
	var circles := [Vector3(FIRE.x, FIRE.z, 5.0), Vector3(GATE.x, GATE.z, 6.0), Vector3(1.0, -12.0, 4.0)]
	world.add_child(Forest.make(terrain, want, keep, circles, 3, Rect2(-70, -200, 140, 200), 1.9, 2.6))
	# what is under the wood. none of it blocks; the paths stay clear and readable.
	var cover_area := Rect2(-70, -200, 140, 200)
	var thin := 0.45 if Look.is_web else 1.0
	for c in [
		["stump", int(150 * thin), Vector3(0.42, 0.55, 0.42), 11, 2.2, 1.8],
		["log", int(90 * thin), Vector3(0.32, 3.4, 0.32), 13, 3.4, 2.0],
		["fern", int(260 * thin), Vector3(0.75, 0.5, 0.75), 17, 1.5, 1.4],
		["rock_c", int(110 * thin), Vector3(0.55, 0.45, 0.6), 19, 2.0, 1.6],
	]:
		world.add_child(Scatter.make(terrain, c[0], c[1], c[2], c[3], cover_area, c[4], c[5], keep, circles))
	_build_lights()
	_build_shore()
	_build_fork()
	_build_cabin()
	_build_road()
	_build_gate()
	_add_ash()
	teach("walk", "click to look   ·   WASD walks")
	spawn_spots = {
		"shore": [Vector3(0, 0, 2.0), 0.0], "fork": [Vector3(0, 0, -7), 0.0], "wood": [Vector3(-7, 0, -21), 35.0],
		"yard": [Vector3(C.x, 0, C.z + 10.0), 0.0], "inside": [Vector3(C.x, 0, C.z + 1.6), 0.0],
		"road": [Vector3(FIRE.x - 6.0, 0, FIRE.z + 6.0), -30.0], "gate": [Vector3(14.0, 0, -92.0), 0.0],
	}

func _build_lights() -> void:
	if not L.has("lights"):
		return
	for z in L.lights:
		for d in L.lights[z]:
			var consts := (P as GDScript).get_script_constant_map()
			var c: Color = consts.get(str(d.colour), P.COLD)
			var at := Vector3(d.at[0], d.at[1], d.at[2])
			var l := light(at, c, float(d.get("energy", 3.0)), float(d.get("radius", 8.0)), float(d.get("flicker", 0.0)), false)
			l.name = str(d.get("name", "light")).capitalize().replace(" ", "")

func _place(p: Prop, x: float, z: float, yaw := 0.0, lift := 0.0) -> Prop:
	## put a prop on the ground at x, z
	var y := terrain.height_at(x, z) if terrain else 0.0
	p.position = Vector3(x, y + lift, z)
	p.rotation_degrees.y = yaw
	world.add_child(p)
	return p

# --- places ---------------------------------------------------------------------------------
func _build_shore() -> void:
	# the boat on the water, and him in it, behind you. he isn't looking.
	var boat := Prop.make("boat", "none")
	_boat_shell(boat)
	boat.position = Vector3(0.9, -0.2, 8.4)
	boat.rotation_degrees.y = 12.0
	world.add_child(boat)
	var guide := Prop.make("guide", "figure", Vector3(0.6, 1.85, 0.6))
	guide.position = Vector3(0.0, 0.25, 0.4)
	guide.rotation_degrees.y = 180.0
	boat.add_child(guide)
	guide.act("idle")
	hotspot(guide, "the man in the boat", func(): _line(L.shore.guide, 3.2), 4.0)
	for i in 5:
		var r := Prop.make("rock_%s" % ["a", "b", "c"][i % 3], "rock", Vector3(0.9 + (i % 2) * 0.5, 0.7, 1.0))
		_place(r, -7.0 + i * 3.4, 3.5 + sin(i * 1.7) * 1.2)
	zone("shore", Vector2(0, 0), 7.0, _enter_shore)

func _boat_shell(boat: Prop) -> void:
	Shells.boat(boat)

func _box_on(p: Prop, s: Vector3, at: Vector3, mat: Material, rot := Vector3.ZERO, blocks := true) -> MeshInstance3D:
	return Shells.box_on(p, s, at, mat, rot, blocks)

func _build_fork() -> void:
	var sign := Prop.make("signpost", "none")
	if sign.is_placeholder:
		var wood := Prop.placeholder_material(P.WOOD.darkened(0.3))
		_box_on(sign, Vector3(0.14, 2.3, 0.14), Vector3(0, 1.15, 0), wood)
		_box_on(sign, Vector3(0.9, 0.22, 0.05), Vector3(0.4, 1.9, 0), wood, Vector3(0, 0, 6), false)
		_box_on(sign, Vector3(0.9, 0.22, 0.05), Vector3(0.35, 1.55, 0), wood, Vector3(0, 0, -4), false)
	_place(sign, 1.6, -12.4, 20.0)
	hotspot(sign, "the sign", func(): _line(L.fork.sign, 3.4))
	# dead trees where the paths part
	for i in 3:
		var dt := Prop.make("dead_tree", "cylinder", Vector3(0.32, 6.0 + i, 0.32), P.BARK.darkened(0.3))
		if dt.is_placeholder:
			for k in 3:
				_box_on(dt, Vector3(0.08, 0.08, 1.2 + k * 0.3), Vector3(0, 2.6 + k * 1.1, 0.5), Prop.placeholder_material(P.BARK.darkened(0.3)), Vector3(20 + k * 15, k * 120.0, 0), false)
		_place(dt, -3.5 + i * 4.2, -15.0 - i * 2.0, i * 40.0)
	# the dog, only at the edge of the lens
	_dog = Prop.make("dog", "figure", Vector3(0.4, 0.6, 1.0), Color.WHITE, false)
	_place(_dog, DOG_START.x, DOG_START.z)
	_dog.act("look_back")
	zone("fork", Vector2(1.0, -12.0), 6.5, _enter_fork)
	zone("wood", Vector2(-10.0, -24.0), 8.0, _enter_left)

func _build_cabin() -> void:
	var hw := CABIN_W * 0.5
	var hd := CABIN_D * 0.5
	var front := C.z + hd
	var back := C.z - hd
	var wood := Prop.placeholder_material(P.WOOD.darkened(0.35))
	var dark := Prop.placeholder_material(P.WOOD.darkened(0.6))
	var cabin := Prop.make("cabin", "none")
	if cabin.is_placeholder:
		# log walls, a doorway in the front, a window on the front-left
		var courses := int(WALL_H / 0.26)
		for i in courses:
			var y := 0.13 + i * 0.26
			var t := 0.26 if i % 2 == 0 else 0.24
			_box_on(cabin, Vector3(0.28, t, CABIN_D + 0.3), Vector3(-hw, y, 0), wood)
			_box_on(cabin, Vector3(0.28, t, CABIN_D + 0.3), Vector3(hw, y, 0), wood)
			_box_on(cabin, Vector3(CABIN_W + 0.3, t, 0.28), Vector3(0, y, -hd), wood)
			# the front: a hole for the door, a hole for the window
			var in_window := y > 1.0 and y < 1.9
			_box_on(cabin, Vector3(hw - 1.9, t, 0.28), Vector3(-hw + (hw - 1.9) * 0.5, y, hd), wood)
			if not in_window:
				_box_on(cabin, Vector3(0.9, t, 0.28), Vector3(-1.45, y, hd), wood)
			_box_on(cabin, Vector3(1.0 - 0.45, t, 0.28), Vector3(-0.725, y, hd), wood)
			if y > 2.05:
				_box_on(cabin, Vector3(0.9, t, 0.28), Vector3(0, y, hd), wood)
			_box_on(cabin, Vector3(hw - 0.45, t, 0.28), Vector3(0.45 + (hw - 0.45) * 0.5, y, hd), wood)
		_box_on(cabin, Vector3(CABIN_W + 0.4, 0.12, CABIN_D + 0.4), Vector3(0, 0.06, 0), dark, Vector3.ZERO, false)             # the floor (he walks on the ground under it)
		_box_on(cabin, Vector3(CABIN_W + 0.4, 0.1, CABIN_D + 0.4), Vector3(0, WALL_H + 0.05, 0), dark, Vector3.ZERO, false)     # the ceiling
		var roof := MeshInstance3D.new()
		var pm := PrismMesh.new()
		pm.size = Vector3(CABIN_W + 1.2, 1.7, CABIN_D + 1.0)
		roof.mesh = pm
		roof.material_override = Prop.placeholder_material(P.WOOD.darkened(0.7))
		roof.position = Vector3(0, WALL_H + 0.1 + 0.85, 0)
		cabin.mesh_root.add_child(roof)
		_box_on(cabin, Vector3(1.6, 0.18, 0.9), Vector3(0, 0.09, hd + 0.55), dark, Vector3.ZERO, false)     # the step
		_box_on(cabin, Vector3(1.0, 1.0, 0.04), Vector3(-1.45, 1.45, hd + 0.15), Prop.placeholder_material(P.WOOD.darkened(0.2)), Vector3.ZERO, false)  # the window frame
		_window_pane = _box_on(cabin, Vector3(0.84, 0.84, 0.02), Vector3(-1.45, 1.45, hd + 0.16), _glow_material(P.TALLOW), Vector3.ZERO, false)
	cabin.position = C
	world.add_child(cabin)
	# the door, hinged on the left, standing in the hole
	_door = Prop.make("door", "plank", Vector3(0.9, 2.0, 0.08), P.WOOD.darkened(0.2))
	_door.mesh_root.position.x = 0.45
	if _door.body:
		_door.body.position.x = 0.45
	_door.position = Vector3(C.x - 0.45, 0.12, front)
	world.add_child(_door)
	hotspot(_door, "the door", _open_door)
	# the window's light, while the lamp is on its hook
	if not GameState.has_item("lamp"):
		_window_light = light(Vector3(C.x - 1.45, 1.5, front + 0.8), P.TALLOW, 2.6, 7.0, 0.08, true)
	else:
		_window_pane_off()
	# what's nailed by the door, on the step, around the yard
	_visits = int(GameState.flags.get("cabin_visits", 0))
	var photo_spots := [Vector3(C.x - 0.85, 1.6, front + 0.16), Vector3(C.x - 0.6, 0.42, front + 0.6), Vector3(C.x - 4.4, 1.2, front + 2.5)]
	var photo := Prop.make("photograph", "plank", Vector3(0.22, 0.28, 0.01), P.PAPER_DEEP.darkened(0.4), false)
	photo.position = photo_spots[_visits % photo_spots.size()]
	world.add_child(photo)
	hotspot(photo, "the photograph", func(): _line(L.yard.photo_loop2 if GameState.is_corrupted() else L.yard.photo, 3.2))
	var clock := Prop.make("clock", "cylinder", Vector3(0.4, 0.06, 0.4), P.PAPER.darkened(0.5), false)
	clock.rotation_degrees.x = 90.0
	clock.position = Vector3(C.x + 0.95, 2.1, front + 0.18)
	world.add_child(clock)
	hotspot(clock, "the clock", func(): _line(L.yard.clock))
	if _visits == 0:
		var sandwich := Prop.make("sandwich", "box", Vector3(0.25, 0.08, 0.2), P.KITCHEN, false)
		sandwich.position = Vector3(C.x + 0.55, 0.18, front + 0.5)
		world.add_child(sandwich)
		hotspot(sandwich, "the sandwich", _sandwich)
	# the ring on the ground, wider every visit, and the things set along it
	var radius := 5.0 + _visits * 2.0
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = radius - 0.12
	tm.outer_radius = radius + 0.12
	tm.rings = 48
	tm.ring_segments = 6
	ring.mesh = tm
	ring.material_override = Prop.placeholder_material(P.PAPER.darkened(0.55))
	ring.position = Vector3(C.x, 0.03, C.z + 1.0)
	world.add_child(ring)
	var tal := Prop.make("talismans", "box", Vector3(0.3, 0.8, 0.3), P.STONE, false)
	_place(tal, C.x + radius * 0.7, C.z + 1.0 + radius * 0.7)
	hotspot(tal, "the circle", func(): _line(L.yard.talismans, 3.2))
	for k in _visits + 1:
		var a := PI * 0.5 + 0.55 + k * 0.5
		var post := Prop.make("hat", "none")
		if post.is_placeholder:
			_box_on(post, Vector3(0.08, 1.4, 0.08), Vector3(0, 0.7, 0), wood, Vector3.ZERO, false)
			_box_on(post, Vector3(0.36, 0.14, 0.36), Vector3(0, 1.45, 0), Prop.placeholder_material(P.GRAPHITE), Vector3.ZERO, false)
			_box_on(post, Vector3(0.22, 0.16, 0.22), Vector3(0, 1.58, 0), Prop.placeholder_material(P.GRAPHITE), Vector3.ZERO, false)
		_place(post, C.x + cos(a) * radius, C.z + 1.0 + sin(a) * radius)
		hotspot(post, "the hat" if k == 0 else "another hat", func(): _line(L.yard.hat, 3.0))
	# the well behind the cabin, and the light that comes up out of it
	var well := Prop.make("well", "cylinder", Vector3(1.4, 0.9, 1.4), P.STONE.darkened(0.3))
	_place(well, C.x, back - 3.6)
	hotspot(well, "the well", func(): _line("[the well. the light comes from under the water. there is no water.]", 3.2))
	# inside: the old man, the locked door, the lamp, the hatch, the wall of her, the furniture
	_furnish(hw, hd, front, back)
	zone("yard", Vector2(C.x, front + 3.0), 9.0, _enter_yard)
	zone("inside", Vector2.ZERO, 0.0, _enter_inside, Rect2(C.x - hw, back, CABIN_W, CABIN_D))

func _glow_material(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = "placeholder"
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 2.2
	return m

func _window_pane_off() -> void:
	if _window_pane:
		_window_pane.material_override = Prop.placeholder_material(P.NIGHT)

func _furnish(hw: float, hd: float, front: float, back: float) -> void:
	var wood := Prop.placeholder_material(P.WOOD.darkened(0.25))
	var cloth := Prop.placeholder_material(P.KITCHEN.darkened(0.5))
	var stove := Prop.make("stove", "none")
	if stove.is_placeholder:
		_box_on(stove, Vector3(0.7, 0.8, 0.6), Vector3(0, 0.4, 0), Prop.placeholder_material(P.GRAPHITE))
		_box_on(stove, Vector3(0.14, 1.8, 0.14), Vector3(0.15, 1.6, -0.1), Prop.placeholder_material(P.GRAPHITE.darkened(0.3)), Vector3.ZERO, false)
	stove.position = Vector3(C.x - hw + 0.6, 0.12, back + 0.7)
	world.add_child(stove)
	tidy(stove, "the stove", func(): _line("[cold. it has been cold a long time.]", 2.6))
	var bed := Prop.make("bed", "none")
	if bed.is_placeholder:
		_box_on(bed, Vector3(0.9, 0.3, 2.0), Vector3(0, 0.15, 0), wood)
		_box_on(bed, Vector3(0.84, 0.16, 1.9), Vector3(0, 0.38, 0), cloth, Vector3.ZERO, false)
		_box_on(bed, Vector3(0.9, 0.7, 0.08), Vector3(0, 0.35, -1.0), wood, Vector3.ZERO, false)
	bed.position = Vector3(C.x - hw + 0.65, 0.12, C.z + 0.6)
	world.add_child(bed)
	tidy(bed, "the bed", func(): _line("[made. nobody has slept in it. the pillow is dented.]", 2.8))
	var table := Prop.make("table", "none")
	if table.is_placeholder:
		_box_on(table, Vector3(1.2, 0.06, 0.8), Vector3(0, 0.72, 0), wood)
		for dx in [-0.52, 0.52]:
			for dz in [-0.32, 0.32]:
				_box_on(table, Vector3(0.07, 0.72, 0.07), Vector3(dx, 0.36, dz), wood, Vector3.ZERO, false)
	table.position = Vector3(C.x + 0.3, 0.12, C.z - 0.4)
	world.add_child(table)
	for i in 2:
		var chair := Prop.make("chair", "none")
		if chair.is_placeholder:
			_box_on(chair, Vector3(0.45, 0.05, 0.45), Vector3(0, 0.45, 0), wood)
			_box_on(chair, Vector3(0.45, 0.5, 0.05), Vector3(0, 0.7, -0.2), wood, Vector3.ZERO, false)
			for dx in [-0.19, 0.19]:
				for dz in [-0.19, 0.19]:
					_box_on(chair, Vector3(0.04, 0.45, 0.04), Vector3(dx, 0.22, dz), wood, Vector3.ZERO, false)
		chair.position = Vector3(C.x + 0.3 + (0.9 if i == 0 else -0.9), 0.12, C.z - 0.4)
		chair.rotation_degrees.y = -90.0 if i == 0 else 90.0
		world.add_child(chair)
	var shelf := Prop.make("shelf", "none")
	if shelf.is_placeholder:
		_box_on(shelf, Vector3(1.2, 0.04, 0.25), Vector3(0, 0, 0), wood, Vector3.ZERO, false)
		for k in 4:
			_box_on(shelf, Vector3(0.1 + k * 0.03, 0.18 + (k % 2) * 0.1, 0.1), Vector3(-0.45 + k * 0.3, 0.11, 0), Prop.placeholder_material(P.STONE.darkened(0.2)), Vector3.ZERO, false)
	shelf.position = Vector3(C.x + hw - 0.3, 1.9, C.z - 1.6)
	shelf.rotation_degrees.y = 90.0
	world.add_child(shelf)
	tidy(shelf, "the shelf", func(): _line("[jars. the labels are photographs of jars.]", 2.8))
	_old_man = Prop.make("old_man", "figure", Vector3(0.5, 1.3, 0.5))
	_old_man.position = Vector3(C.x - 1.6, 0.12, C.z - 1.4)
	_old_man.rotation_degrees.y = 170.0 + 18.0 * _visits
	world.add_child(_old_man)
	_old_man.act("sit_ground", true)   # he does not move while he is watched. at all.
	hotspot(_old_man, "the old man", _old_man_speaks)
	var locked := Prop.make("door_locked", "plank", Vector3(0.9, 2.0, 0.08), P.WOOD.darkened(0.2))
	locked.position = Vector3(C.x + 1.3, 0.12, back + 0.2)
	world.add_child(locked)
	hotspot(locked, "the locked door", _touch_locked_door)
	# "The cabin's locked door is the bedroom door." Not a filter over the door — a second thing,
	# drawn, that is only there when his eyes are half-closed. ph_bedroom_door.gd was authored for
	# this and had never been hung on anything.
	_bedroom_door = squint_flat(load(DRAW + "ph_bedroom_door.gd"),
		Vector3(C.x + 1.3, 1.12, back + 0.30), 2.0, Vector2i(128, 256))
	squint_hotspot(_bedroom_door, "the bedroom door", _touch_bedroom_door, 2.8)
	if not GameState.has_item("lamp"):
		var lamp := Prop.make("lamp", "none")
		if lamp.is_placeholder:
			_box_on(lamp, Vector3(0.16, 0.06, 0.16), Vector3(0, 0.03, 0), Prop.placeholder_material(P.GRAPHITE), Vector3.ZERO, false)
			_box_on(lamp, Vector3(0.12, 0.22, 0.12), Vector3(0, 0.17, 0), _glow_material(P.TALLOW), Vector3.ZERO, false)
			_box_on(lamp, Vector3(0.04, 0.12, 0.04), Vector3(0, 0.34, 0), Prop.placeholder_material(P.GRAPHITE), Vector3.ZERO, false)
		lamp.position = Vector3(C.x + 0.3, 0.12 + 0.75, C.z - 0.4)
		world.add_child(lamp)
		hotspot(lamp, "the lamp", _take_lamp)
		_lamp_light = light(Vector3(C.x + 0.3, 1.25, C.z - 0.4), P.TALLOW, 3.2, 6.5, 0.12, true)
	_hatch = Prop.make("hatch", "none", Vector3.ONE, Color.WHITE, false)
	if _hatch.is_placeholder:
		_hatch_lid = _box_on(_hatch, Vector3(1.0, 0.05, 1.0), Vector3(0, 0.03, 0), Prop.placeholder_material(P.WOOD.darkened(0.5)), Vector3.ZERO, false)
		_box_on(_hatch, Vector3(0.2, 0.03, 0.06), Vector3(0.3, 0.06, 0), Prop.placeholder_material(P.GRAPHITE), Vector3.ZERO, false)
	_hatch.position = Vector3(C.x + 0.9, 0.12, C.z + 1.2)
	world.add_child(_hatch)
	hotspot(_hatch, "the hatch", _reach_hatch)
	if not GameState.has_flag("hatch_closed") and _hatch_lid:
		_hatch_lid.rotation_degrees.x = -70.0
		_hatch_lid.position = Vector3(0, 0.45, -0.45)
	_hatch_light = light(Vector3(C.x + 0.9, 0.05, C.z + 1.2), P.SICK, 2.2, 3.5, 0.1, false)
	# the wall of her: the same photograph, hundreds of times
	var photos := Prop.make("photo_wall", "none", Vector3.ONE, Color.WHITE, false)
	if photos.is_placeholder:
		# A STRICT GRID, and that is the point. Scattering them at random angles read as a spray of
		# clipping rectangles — as a bug. The bible calls this "the same photograph, hundreds of
		# times": the horror is that somebody did this carefully, in rows, over and over. Order is
		# what makes it obsessive; chaos only makes it look broken.
		var rng := RandomNumberGenerator.new()
		rng.seed = 41 + _visits
		var border := Prop.placeholder_material(P.PAPER_DEEP.darkened(0.18))
		for row in 6:
			for col in 9:
				var y := 0.62 + row * 0.27
				var z := -0.8 + col * 0.20
				# hand-pinned, not printed: a couple of millimetres and a degree or two, no more.
				var at := Vector3(0, y + rng.randf_range(-0.004, 0.004), z + rng.randf_range(-0.004, 0.004))
				var tilt := Vector3(rng.randf_range(-1.6, 1.6), 0, 0)
				_box_on(photos, Vector3(0.010, 0.24, 0.18), at, border, tilt, false)
				# the image inside its white margin, so it reads as a photograph and not a card
				var inset := Prop.placeholder_material(P.PAPER_DEEP.darkened(rng.randf_range(0.52, 0.64)))
				_box_on(photos, Vector3(0.012, 0.185, 0.142), at + Vector3(0.001, 0.012, 0), inset, tilt, false)
	photos.position = Vector3(C.x + hw - 0.2, 0.12, C.z)
	world.add_child(photos)
	hotspot(photos, "the photographs", func(): _line(L.inside.photos, 3.2))
	_paste_polaroids(hw)

func _paste_polaroids(hw: float) -> void:
	## The Polaroid (approved 2026-09-08, mechanics-proposals §2). Every time he closed his eyes,
	## the Guide took a photograph of what he was told. They go on the wall OVER the wall of her,
	## newest proudest, oldest deepest and most burned. The player is never shown this as data.
	var shots: Array = GameState.photographs()
	if shots.is_empty():
		return
	var newest := shots.size() - 1
	for i in shots.size():
		var depth := newest - i               # 0 is this loop's
		var f := Flat.new()
		f.drawing = load(DRAW + "polaroid.gd")
		f.drawing_size = Vector2i(128, 150)
		f.height = 0.26
		f.wrong_scale = 0.0
		f.billboard = false
		f.shadow = false
		f.pivot_bottom = false
		# stacked up the wall and along it, each newer one a little proud of the last
		f.position = Vector3(C.x + hw - 0.16 - depth * 0.004, 0.95 + (i % 4) * 0.28, C.z - 0.55 + (i / 4) * 0.30)
		f.rotation_degrees = Vector3(0, -90, [-2.5, 1.8, -1.1, 3.0][i % 4])
		world.add_child(f)
		var canvas := f.canvas()
		if canvas:
			canvas.set("facts", shots[i])
			canvas.set("depth", depth)
			f.redraw()
		if depth == 0:
			hotspot(f, "the photograph of you", func(): _line(L.inside.polaroid if L.inside.has("polaroid") else "[a photograph of what you told him. it is not of you.]", 3.4), 3.0)

func _build_road() -> void:
	var fire := Prop.make("fire", "none", Vector3.ONE, Color.WHITE, false)
	if fire.is_placeholder:
		for i in 4:
			_box_on(fire, Vector3(0.9, 0.12, 0.12), Vector3(0, 0.08 + (i / 2) * 0.12, 0), Prop.placeholder_material(P.BARK.darkened(0.2)), Vector3(0, i * 45.0, 0), false)
		_box_on(fire, Vector3(0.3, 0.5, 0.3), Vector3(0, 0.4, 0), _glow_material(P.TALLOW.lightened(0.2)), Vector3(0, 45, 0), false)
	_place(fire, FIRE.x, FIRE.z)
	hotspot(fire, "the fire", func(): _line(L.road.fire), 3.2)
	light(Vector3(FIRE.x, 0.9, FIRE.z), P.TALLOW, 5.0, 11.0, 0.35, true)
	var traveler := Prop.make("traveler", "figure", Vector3(0.6, 1.7, 0.6))
	_place(traveler, FIRE.x + 1.3, FIRE.z - 0.9, 305.0)   # facing the fire (models face +Z)
	traveler.act("warm")
	hotspot(traveler, "the traveler", _traveler)
	_bread = Prop.make("bread", "box", Vector3(0.3, 0.15, 0.2), P.KITCHEN.lightened(0.2), false)
	_place(_bread, FIRE.x - 0.9, FIRE.z + 1.0, 0.0, 0.02)
	hotspot(_bread, "the bread", _offer_bread)
	var prints := Prop.make("footprints", "none", Vector3.ONE, Color.WHITE, false)
	if prints.is_placeholder:
		for i in 8:
			_box_on(prints, Vector3(0.12, 0.01, 0.28), Vector3(-0.3 + (i % 2) * 0.6, 0.005, -i * 0.7), Prop.placeholder_material(P.NIGHT), Vector3.ZERO, false)
	_place(prints, FIRE.x - 2.0, FIRE.z - 3.5, 20.0)
	hotspot(prints, "the footprints", func(): _line(L.road.footprints, 3.0))
	_guide = Prop.make("guide_road", "figure", Vector3(0.6, 1.85, 0.6))
	_guide.model_name = "guide"
	_place(_guide, FIRE.x - 3.0, FIRE.z + 2.0)
	_guide.visible = false
	_guide.act("idle")
	zone("road", Vector2(FIRE.x - 1.0, FIRE.z + 1.0), 9.0, _enter_road)

func _build_gate() -> void:
	var gate := Prop.make("gate", "none")
	if gate.is_placeholder:
		var wood := Prop.placeholder_material(P.WOOD.darkened(0.5))
		_box_on(gate, Vector3(0.3, 4.0, 0.3), Vector3(-1.8, 2.0, 0), wood)
		_box_on(gate, Vector3(0.3, 4.0, 0.3), Vector3(1.8, 2.0, 0), wood)
		_box_on(gate, Vector3(4.2, 0.4, 0.3), Vector3(0, 4.0, 0), wood, Vector3.ZERO, false)
		# a child painted this on the crossbar. the hand, not the grotesque: the caption says
		# "HEAVEN, in a child's capitals" and it must not be read in a typeface an adult chose.
		var label := Label3D.new()
		label.text = "HEAVEN"
		label.font = preload("res://assets/fonts/Schoolbell-Regular.ttf")
		label.font_size = 160
		label.pixel_size = 0.0042
		label.modulate = P.PAPER.darkened(0.08)
		label.outline_size = 0
		label.position = Vector3(0, 4.0, 0.2)
		gate.mesh_root.add_child(label)
	_place(gate, GATE.x, GATE.z)
	var castle := Prop.make("castle_far", "none", Vector3.ONE, Color.WHITE, false)
	if castle.is_placeholder:
		var black := Prop.unlit_material(P.NIGHT.darkened(0.7))
		black.set("disable_fog", true)
		for i in 5:
			var h := 18.0 + (i * 7) % 20
			_box_on(castle, Vector3(6.0, h, 6.0), Vector3(-12.0 + i * 6.0, h * 0.5, sin(i * 1.3) * 4.0), black, Vector3.ZERO, false)
			var cone := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.0
			cm.bottom_radius = 4.2
			cm.height = 9.0
			cone.mesh = cm
			cone.material_override = black
			cone.position = Vector3(-12.0 + i * 6.0, h + 4.5, sin(i * 1.3) * 4.0)
			castle.mesh_root.add_child(cone)
		_box_on(castle, Vector3(34.0, 12.0, 8.0), Vector3(0, 6.0, 0), black, Vector3.ZERO, false)
	castle.position = CASTLE
	world.add_child(castle)
	zone("gate", Vector2(GATE.x, GATE.z), 8.0, _enter_gate)

func _add_ash() -> void:
	## ash falls, warm, occasionally. from the plane. it's still coming down.
	var ash := CPUParticles3D.new()
	ash.name = "Ash"
	ash.amount = 70
	ash.lifetime = 9.0
	ash.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	ash.emission_box_extents = Vector3(14, 6, 14)
	ash.direction = Vector3(0, -1, 0)
	ash.spread = 20.0
	ash.gravity = Vector3(0, -0.25, 0)
	ash.initial_velocity_min = 0.2
	ash.initial_velocity_max = 0.5
	ash.scale_amount_min = 0.006
	ash.scale_amount_max = 0.016
	var qm := QuadMesh.new()
	qm.size = Vector2(1, 1)
	ash.mesh = qm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(P.INK_SOFT, 0.7)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	# without this the billboard discards the particle's scale and every mote draws at the
	# quad's full metre, so the ash reads as grey squares hanging in the air.
	mat.billboard_keep_scale = true
	ash.material_override = mat
	ash.position.y = 6.0
	player.add_child(ash)

# --- arriving --------------------------------------------------------------------------------
func _opening() -> void:
	var s := take_spawn()
	if spawn_spots.has(s):
		teleport(spawn_spots[s][0], spawn_spots[s][1])
	else:
		teleport(spawn_spots.shore[0], spawn_spots.shore[1])
	await wait(0.6)
	_process_zones()

func _enter_shore() -> void:
	if GameState.has_flag("island_shore_said"):
		return
	GameState.set_flag("island_shore_said")
	_lines(L.shore.opening)

func _enter_fork() -> void:
	teach("squint", "hold the right mouse button to half-close your eyes")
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
	_dog.position = Vector3(ROAD_DOG_START.x, terrain.height_at(ROAD_DOG_START.x, ROAD_DOG_START.z), ROAD_DOG_START.z)
	_dog_t = 0.0
	if GameState.has_flag("road_said"):
		return
	GameState.set_flag("road_said")
	_lines(L.road.opening, 2.6)

func _enter_gate() -> void:
	if done:
		return
	done = true
	GameState.set_flag("gate_reached")
	player.can_move = false
	player.grab_mouse(false)
	await _lines(L.gate.opening, 2.8)
	# through the gate the world is paper. Heaven begins there.
	SceneRouter.blink_to(HEAVEN, 0.8)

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
		var ang := looking_at(_dog.global_position + Vector3(0, 0.3, 0))
		var a: Vector3 = DOG_START if _dog_phase == "fork" else ROAD_DOG_START
		var b: Vector3 = DOG_END if _dog_phase == "fork" else ROAD_DOG_END
		if ang > 30.0 and _dog_t < 1.0:
			# A thing that moves only while unwatched must CUT between positions, never slide.
			# Sliding is a lerp and reads as physics; four held stations read as something that
			# was somewhere else when he looked away. It also means the motion survives being
			# glimpsed: he catches it in a pose, not mid-glide.
			_dog_away += delta
			if _dog_away > 0.7:
				_dog_away = 0.0
				_dog_t = minf(1.0, _dog_t + 0.25)
				var p := a.lerp(b, _dog_t)
				_dog.position = Vector3(p.x, terrain.height_at(p.x, p.z), p.z)
				_dog.rotation_degrees.y = [12.0, -34.0, 6.0, -18.0][int(_dog_t * 4.0) % 4]
				# and he is found in a different pose at each place: sitting, looking back, standing
				_dog.act(["sit", "look_back", "stand", "look_back"][int(_dog_t * 4.0) % 4])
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
		var ang := looking_at(_old_man.global_position + Vector3(0, 1.0, 0))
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
		"fork", "wood": say(L.fork.squint)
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

func _touch_bedroom_door() -> void:
	## only reachable in the squint. the first thing in the game that is his house, not the island.
	GameState.set_flag("saw_bedroom_door")
	_line(L.inside.bedroom_door if L.inside.has("bedroom_door") else "[his door. the handle is on the wrong side.]", 3.2)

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
	if _lamp_light:
		_lamp_light.off()
	if _window_light:
		_window_light.off()
	_window_pane_off()
	_line(L.inside.lamp, 2.8)

func _reach_hatch() -> void:
	if GameState.has_flag("hatch_closed"):
		_line(L.inside.hatch_again)
		return
	say(L.inside.hatch_smell)
	await wait(0.5)
	if _hatch_lid:
		var tw := create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).set_parallel(true)
		tw.tween_property(_hatch_lid, "rotation_degrees:x", 0.0, 0.25)
		tw.tween_property(_hatch_lid, "position", Vector3(0, 0.03, 0), 0.25)
	if _hatch_light:
		_hatch_light.base_energy = 0.6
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
	var yaw := deg_to_rad(player.yaw)
	var left := Vector3(-cos(yaw), 0, sin(yaw))
	var fwd := Vector3(-sin(yaw), 0, -cos(yaw))
	var p := player.global_position + fwd * 2.2 + left * 1.3
	_guide.position = Vector3(p.x, terrain.height_at(p.x, p.z), p.z)
	_guide.rotation_degrees.y = player.yaw   # models face +Z: this turns him to face you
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
			# The bible: the cabin "grows every time he lies to the Guide" — a hut, then a second
			# storey after floor 3, a third after floor 6. That is across the WHOLE game, so the
			# count cannot live in run state, which his eyes closing wipes. It lives in the
			# chronicle, and Heaven's cabin_front drawing reads it.
			var lies := GameState.tally("lies")
			GameState.record("cabin_storeys", 1 + mini(lies, 2))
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
