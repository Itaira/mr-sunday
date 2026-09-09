## A look probe: the island's ingredients with nothing to do, for screenshots while tuning.
extends WorldStation

func _build_world() -> void:
	kind = "island"
	var t := Terrain.make(Rect2(-80, -200, 160, 216), 7, [PackedVector2Array([Vector2(0, 8), Vector2(0, -12), Vector2(14, -26), Vector2(26, -46)])], [Rect2(10, -36, 10, 10)])
	world.add_child(t)
	world.add_child(Water.make())
	world.add_child(Forest.make(t, 400, [Rect2(-4, -60, 8, 70), Rect2(8, -40, 14, 16)], [Vector3(0, 0, 9)], 3, Rect2(-70, -150, 140, 150)))
	world.add_child(Moon.make())
	light(Vector3(-5, 2.4, -14), P.COLD, 3.0, 9.0, 0.25)
	light(Vector3(6, 2.0, -20), P.COLD, 2.0, 8.0, 0.3)
	light(Vector3(-16, 1.2, -32), P.SICK, 3.0, 10.0, 0.15)
	light(Vector3(12.5, 1.8, -29), P.TALLOW, 3.0, 7.0, 0.1)
	var cabin := Prop.make("cabin", "box", Vector3(4.9, 3.2, 5.2), P.WOOD.darkened(0.3))
	cabin.position = Vector3(15, t.height_at(15, -31), -31)
	world.add_child(cabin)
	for i in 6:
		var r := Prop.make("rock_%s" % ["a", "b", "c"][i % 3], "rock", Vector3(1.2, 0.8, 1.2))
		r.position = Vector3(-8 + i * 3.0, t.height_at(-8 + i * 3.0, 2.0), 2.0)
		world.add_child(r)
	spawn_spots = {"shore": [Vector3(0, 0, 4), 0.0], "path": [Vector3(0, 0, -10), 0.0], "wood": [Vector3(-8, 0, -24), 40.0], "yard": [Vector3(14, 0, -22), 0.0]}

func _opening() -> void:
	var s := take_spawn()
	if spawn_spots.has(s):
		var t := Terrain.make.get_object() if false else null
		teleport(spawn_spots[s][0], spawn_spots[s][1])
