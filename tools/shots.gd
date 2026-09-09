## Screenshots: run the game windowed, land on each spot, save a PNG. This is how the look is
## judged before every push.
##   godot --path . res://tools/shots.tscn -- all
##   godot --path . res://tools/shots.tscn -- island:shore island:inside menu
## A target is scene[:spot]. Scenes: menu plane kitchen boat island heaven probe.
extends Node

const SCENES := {
	"menu": "res://scenes/menu/menu.tscn",
	"plane": "res://scenes/prologue/plane.tscn",
	"kitchen": "res://scenes/prologue/kitchen.tscn",
	"boat": "res://scenes/island/boat.tscn",
	"island": "res://scenes/island/island.tscn",
	"heaven": "res://scenes/heaven/gate.tscn",
	"probe": "res://tools/look_probe.tscn",
}
const ALL := ["menu", "plane", "kitchen", "boat", "island:shore", "island:fork", "island:wood", "island:yard", "island:inside", "island:road", "island:gate", "heaven"]
const SETTLE := 40

var targets: Array = []
var look: Dictionary = {}    # target -> [yaw, pitch] override
var _current: Node
var debug: PackedStringArray = []

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a == "all":
			targets += ALL
		elif a.begins_with("debug="):
			debug = a.trim_prefix("debug=").split(",")
		elif a.begins_with("look="):
			# look=island:fork,35,-5
			var parts := a.trim_prefix("look=").split(",")
			look[parts[0]] = [float(parts[1]), float(parts[2])]
		else:
			targets.append(a)
	if targets.is_empty():
		targets = ["probe:shore"]
	DirAccess.make_dir_recursive_absolute("build/shots")
	_run()

func _run() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	for t in targets:
		await _shot(t)
	get_tree().quit()

func _shot(target: String) -> void:
	var parts: PackedStringArray = target.split(":")
	var scene: String = parts[0]
	var spot: String = parts[1] if parts.size() > 1 else ""
	if not SCENES.has(scene) or not ResourceLoader.exists(SCENES[scene]):
		print("skip ", target, " (no scene)")
		return
	if _current:
		_current.queue_free()
		await get_tree().process_frame
	WorldStation.spawn = spot
	var inst: Node = load(SCENES[scene]).instantiate()
	get_tree().root.add_child(inst)
	_current = inst
	for i in 3:
		await get_tree().process_frame
	var bar := inst.find_child("DevBar", true, false)
	if bar:
		bar.visible = false
	if "squint" in debug and inst.has_method("_show_squint_only"):
		# hold the squint for the shot, so the second layer can be judged by eye
		inst._show_squint_only(true)
		var sr = inst.get("squint_rect")
		if sr and sr.material:
			sr.visible = true
			sr.material.set_shader_parameter("amount", 1.0)
		await get_tree().process_frame
	if "nowater" in debug:
		var w := inst.find_child("Water", true, false)
		if w: w.visible = false
	if "bright" in debug and inst.get("env"):
		inst.env.environment.ambient_light_energy = 2.5
		inst.env.environment.fog_enabled = false
	if "moonface" in debug:
		var moon := inst.find_child("Moon", true, false)
		if moon:
			await get_tree().process_frame
			await get_tree().process_frame
			var im: Image = moon._view.get_texture().get_image()
			im.save_png("build/shots/moon_face.png")
			print("shot build/shots/moon_face.png")
	if look.has(target) and inst.get("player") != null:
		inst.player.look(look[target][0], look[target][1])
	for i in SETTLE:
		await get_tree().process_frame
	var img := get_tree().root.get_texture().get_image()
	var path := "build/shots/%s.png" % target.replace(":", "_")
	img.save_png(path)
	print("shot ", path)
