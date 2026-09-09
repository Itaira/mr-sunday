## Heaven's gate: the first thing past the gate, and the first thing drawn. The world he walked is
## behind him; ahead of him it is the Guide's scrapbook, at twelve frames a second. The castle is
## not built yet, so the loop ends here, the real way.
extends PaperStation

const MENU := "res://scenes/menu/menu.tscn"
const DRAW := "res://scenes/heaven/paper/drawings/"

func _build_world() -> void:
	load_lines("res://scenes/heaven/heaven.json")
	night = 0.6
	ash = false
	make_sea(P.BROWN_PAPER.darkened(0.4))
	make_sky(P.INK)
	floor_sheet(Rect2(-40, -140, 80, 150), P.PAPER_DEEP.darkened(0.42), 0.01)
	# The high horizon is authored — "the horizon two-thirds up, where a child puts it"
	# (paper_station.gd:98) — so the fix for a frame that is two-thirds ground is not to move the
	# camera. It is that a child does not leave the ground blank. The crayon kit already has both
	# of these and neither had ever been laid down here.
	var ground := flat(load(DRAW + "path.gd"), Vector3(0, 0.02, -18.0), 58.0, Vector2i(256, 256), 0.0, false, false, false)
	ground.rotation_degrees = Vector3(-90, 0, 0)
	ground.pivot_bottom = false
	var steps := flat(load(DRAW + "footprints.gd"), Vector3(-1.2, 0.03, -9.0), 22.0, Vector2i(192, 192), 0.0, false, false, false)
	steps.rotation_degrees = Vector3(-90, 0, 0)
	steps.pivot_bottom = false
	var moon := flat(load(DRAW + "moon_grin.gd"), Vector3(-24, 15, -80), 24.0, Vector2i(256, 256), 0.0, true, false, false)
	moon.canvas().set("grin", GameState.fuse() / 3.0)
	moon.redraw()
	var castle := flat(load(DRAW + "castle.gd"), Vector3(6.0, 9.0, -70.0), 18.0, Vector2i(256, 256), 1.2, true, false, true)
	castle.reference_distance = 40.0
	var tree := load(DRAW + "tree.gd")
	for i in 10:
		var side := -1.0 if i % 2 == 0 else 1.0
		var f := flat(tree, Vector3(side * (5.0 + (i % 3) * 2.0), 2.4, -6.0 - i * 5.0), 4.8 + sin(i * 1.7) * 0.8, Vector2i(128, 256), 0.6, true, false, true)
		f.reference_distance = 9.0
	var guide := flat(load(DRAW + "guide_stand.gd"), Vector3(-1.6, 0.92, -3.2), 1.85, Vector2i(192, 256), 0.0, true, false, true, true)
	hotspot(guide, "the guide", func(): guide_line.say(lines.gate.guide))
	# "In Heaven the slit shows a second drawing, the room as it actually is." PaperStation has
	# always called set_squint() on every flat, and no flat had ever carried a second drawing, so
	# the whole duality was a no-op. This is the first one that answers.
	# The cabin he just walked out of, redrawn from description, as many storeys tall as the lies
	# he told to get here. cabin_front.gd was written to read that count and had never been hung on
	# anything, so nothing in Heaven had ever quoted the island back at him.
	var cabin := flat(load(DRAW + "cabin_front.gd"), Vector3(12.5, 3.4, -28.0), 7.0, Vector2i(256, 256), 0.8, false, false, true)
	cabin.reference_distance = 24.0
	hotspot(cabin, "the cabin", func(): say(lines.gate.cabin if lines.gate.has("cabin") else "[his cabin. someone drew it from a description. it has too many floors.]"))
	var door := flat(load(DRAW + "door.gd"), Vector3(3.4, 1.05, -9.0), 2.1, Vector2i(128, 256), 0.0, false, false, true)
	door.squint_drawing = load(DRAW + "ph_bedroom_door.gd")
	hotspot(door, "the door", func(): say(lines.gate.door if lines.gate.has("door") else "[a door drawn from a description. behind it, a photograph of one.]"))
	teach("squint", "hold the right mouse button to half-close your eyes")

func _opening() -> void:
	await wait(1.0)
	for s in lines.gate.opening:
		say(s)
		await wait(2.8)
	say("")
	await wait(0.4)
	guide_line.say(lines.gate.guide)
	await wait(4.0)
	guide_line.clear()
	say(lines.gate.end)
	await wait(3.0)
	done = true
	GameState.complete_loop()
	SceneRouter.reset_loop_to(MENU)
