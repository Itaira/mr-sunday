## WorldStation — the base of every rendered scene: the plane, the boat, the island, the menu.
## A 3D world, his body in it, the environment for its kind, the subtitle strip, the Guide's line,
## choices, hotspots picked under the crosshair by a ray, places that fire when walked into, the
## squint, a dev bar. A scene extends this and fills in _build_world(), _opening(), _choose(),
## _on_squint(). Names are kept from the old paper station so the story scripts port unchanged.
class_name WorldStation
extends Node3D

const P := preload("res://scripts/autoload/palette.gd")
const RESET_SCENE := "res://scenes/prologue/plane.tscn"
const SQUINT_LIMIT := 1.6
const INTERACT_LAYER := 2

@onready var world: Node3D = $World
@onready var player: Player = $Player
@onready var env: WorldEnvironment = $Env
@onready var camera: Camera3D = $Player/Head/Camera3D
@onready var ui: CanvasLayer = $UI
@onready var squint_rect: ColorRect = $Post/SquintRect
@onready var strip: ColorRect = $UI/Strip
@onready var subtitle: Label = $UI/Subtitle
@onready var guide_line: Control = $UI/GuideLine
@onready var aside: Label = $UI/Aside
@onready var choices: HBoxContainer = $UI/Choices
@onready var hover: Control = $UI/Hover
@onready var cursor: Label = $UI/Cursor
@onready var crosshair: Label = $UI/Crosshair
@onready var hint: Label = $UI/Hint

## which environment: "island" (night, fog), "living" (clean, even), "paper" (Heaven)
var kind := "island"
## where to start, for dev shortcuts. read by the scene's _opening() through take_spawn().
static var spawn := ""
var spawn_spots: Dictionary = {}     ## name -> [Vector3, yaw]

var lines: Dictionary = {}
var ambient: Array = []
var ambient_by_zone: Dictionary = {}
var _ambient_t := 0.0
var _ambient_used: Array = []
var done := false

## places: walking into one fires its callable. the smallest containing zone is the current one.
class Zone:
	var name: String
	var centre: Vector2
	var radius: float
	var rect: Rect2
	var on_enter: Callable
	func has(p: Vector2) -> bool:
		if rect.size != Vector2.ZERO:
			return rect.has_point(p)
		return p.distance_to(centre) <= radius
	func area() -> float:
		return rect.get_area() if rect.size != Vector2.ZERO else PI * radius * radius
var zones: Array[Zone] = []
var zone_now := ""

## a thing he can reach for. named, so tests and dev tools can poke it.
class Hotspot:
	var node: Node3D
	var body: CollisionObject3D
	var label: String
	var on_click: Callable
	var enabled := true
	var reach := 2.6
	var squint_only := false      ## only reachable while his eyes are half-closed
var hotspots: Array[Hotspot] = []
## What is only there when he squints: the second layer, drawn, not filtered. The bible's rule is
## "some hotspots exist only in the squint" — this is where they live.
var squint_only: Array[Node3D] = []
var hovered: Hotspot = null
var _by_body: Dictionary = {}

var lamps: Array[Lamp] = []
var _squinting := false
var _squint_held := 0.0
var _squint_tw: Tween
var _t := 0.0

func _ready() -> void:
	player.interact_pressed.connect(_on_interact)
	player.tidy_pressed.connect(_on_tidy)
	crosshair.visible = false
	cursor.text = ""
	Prop.registry.clear()
	_build_world()
	env.environment = Look.environment(kind)
	_add_dev_bar()
	_opening()

# --- overrides ---------------------------------------------------------------
func _build_world() -> void:
	pass

func _opening() -> void:
	pass

func _choose(_index: int) -> void:
	pass

func _on_squint(_on: bool) -> void:
	pass

func take_spawn() -> String:
	var s := spawn
	spawn = ""
	return s

# --- the world ---------------------------------------------------------------
func light(at: Vector3, colour: Color, energy := 4.0, radius := 8.0, flicker := 0.0, shadows := false) -> Lamp:
	var l := Lamp.make(colour, energy, radius, flicker, shadows)
	l.position = at
	world.add_child(l)
	lamps.append(l)
	return l

func zone(name: String, centre: Vector2, radius: float, on_enter: Callable, rect := Rect2()) -> Zone:
	var z := Zone.new()
	z.name = name
	z.centre = centre
	z.radius = radius
	z.rect = rect
	z.on_enter = on_enter
	zones.append(z)
	return z

func in_zone(name: String) -> bool:
	return zone_now == name

func teleport(pos: Vector3, yaw := 0.0) -> void:
	## puts him on the ground at x, z (a ray finds it), facing yaw
	player.global_position = ground_at(pos) + Vector3(0, 0.05, 0)
	player.velocity = Vector3.ZERO
	player.look(yaw, 0.0)
	zone_now = ""
	if not zones.is_empty():
		_process_zones()

func ground_at(pos: Vector3) -> Vector3:
	var space := get_world_3d().direct_space_state
	if space == null:
		return pos
	var q := PhysicsRayQueryParameters3D.create(pos + Vector3(0, 80, 0), pos + Vector3(0, -80, 0), 1, [player.get_rid()])
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return pos
	return Vector3(pos.x, hit.position.y, pos.z)

func _process_zones() -> void:
	var p := Vector2(player.global_position.x, player.global_position.z)
	var best: Zone = null
	for z in zones:
		if z.has(p) and (best == null or z.area() < best.area()):
			best = z
	var name := best.name if best else ""
	if name != zone_now:
		zone_now = name
		if ambient_by_zone.has(name):
			ambient = (ambient_by_zone[name] as Array).filter(func(t): return not _ambient_used.has(t))
			_ambient_t = randf_range(6.0, 14.0)
		if best:
			best.on_enter.call()

# --- hotspots ----------------------------------------------------------------
func hotspot(node: Node3D, label: String, on_click: Callable, reach := 2.6) -> Hotspot:
	var h := Hotspot.new()
	h.node = node
	h.label = label
	h.on_click = on_click
	h.reach = reach
	h.body = _interact_body(node)
	_by_body[h.body.get_instance_id()] = h
	hotspots.append(h)
	return h

func squint_hotspot(node: Node3D, label: String, on_click: Callable, reach := 2.6) -> Hotspot:
	## A thing that is not there until he half-closes his eyes. _pick() already filters on
	## `enabled`, so nothing else has to know about it.
	var h := hotspot(node, label, on_click, reach)
	h.squint_only = true
	h.enabled = false
	node.visible = false
	squint_only.append(node)
	return h

## --- teaching a verb --------------------------------------------------------
## Little Misfortune has almost no HUD: an eye appears above a thing only when you are close and
## facing it. A permanent six-clause control strip is a debug overlay wearing a caption's clothes,
## and it sat in every 3D frame of this game. A verb is taught ONCE, ever, where it is first
## needed, and then the screen belongs to the world again.
const TEACH_SECONDS := 4.0

func teach(verb: String, text: String) -> void:
	## Shown once per save. The chronicle survives his eyes closing, so a loop does not re-teach him
	## to walk.
	if GameState.counted("taught_" + verb) > 0:
		return
	GameState.tally("taught_" + verb)
	hint.text = text
	hint.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(hint, "modulate:a", 1.0, 0.5)
	tw.tween_interval(TEACH_SECONDS)
	tw.tween_property(hint, "modulate:a", 0.0, 0.9)
	tw.tween_callback(func(): if hint.text == text: hint.text = "")

## --- tidy up ------------------------------------------------------------------
## A free verb on domestic things (approved 2026-09-08, `docs/mechanics-proposals.md` §3): fold it,
## wipe it, put it away. A child's drawing of the thing clean is pasted over it, with a small paper
## sound. **It changes the image and never the outcome** — that is the whole point of it. The Guide
## counts silently, in the chronicle, which survives his eyes closing.
const TIDIED_DRAWING := "res://scenes/heaven/paper/drawings/tidied.gd"
var tidyable: Dictionary = {}     ## Hotspot -> true once it has been tidied

func tidy(node: Node3D, label: String, on_click := Callable(), reach := 2.6) -> Hotspot:
	var h := hotspot(node, label, on_click if on_click.is_valid() else func(): _line("[%s.]" % label, 1.6), reach)
	tidyable[h] = false
	return h

func _on_tidy() -> void:
	if hovered == null or not tidyable.has(hovered) or tidyable[hovered]:
		return
	tidyable[hovered] = true
	var h := hovered
	# the drawing goes over the thing, in the world, at its size. it is a placeholder until the
	# per-object drawings are made — one per tidy-able thing, per the proposal.
	var f := Flat.new()
	f.drawing = load(TIDIED_DRAWING)
	f.drawing_size = Vector2i(128, 128)
	f.height = 0.6
	f.wrong_scale = 0.0
	f.billboard = true
	f.shadow = false
	f.position = h.node.global_position + Vector3(0, 0.35, 0)
	world.add_child(f)
	Sound.at(null, h.node)          # a small paper sound, when there is one
	var n := GameState.tally("tidied")
	_tidied_said(h.label, n)

func _tidied_said(label: String, _n: int) -> void:
	## Overridable. By default the room says nothing: he is not told he is coping.
	say("[%s. tidy.]" % label)
	get_tree().create_timer(1.4).timeout.connect(func(): if subtitle.text.ends_with("tidy.]"): say(""))

func squint_flat(drawing: GDScript, at: Vector3, height := 2.0, size := Vector2i(128, 256), yaw := 0.0) -> Flat:
	## A drawing that is only there in the squint: what the Guide sees in place of the thing.
	## Perspective stays correct on the island — only the medium changes — so wrong_scale is 0.
	var f := Flat.new()
	f.drawing = drawing
	f.drawing_size = size
	f.height = height
	f.wrong_scale = 0.0
	f.billboard = false
	f.shadow = false
	f.position = at
	f.rotation_degrees.y = yaw
	f.visible = false
	world.add_child(f)
	squint_only.append(f)
	return f

func _show_squint_only(on: bool) -> void:
	for n in squint_only:
		if is_instance_valid(n):
			n.visible = on
	for h in hotspots:
		if h.squint_only:
			h.enabled = on
	if not on and hovered != null and hovered.squint_only:
		hovered = null

func _interact_body(node: Node3D) -> CollisionObject3D:
	## the body the ray hits: the node's own, or one built from its meshes
	var found: CollisionObject3D = node as CollisionObject3D
	if found == null:
		for c in node.get_children():
			if c is CollisionObject3D:
				found = c
				break
	if found == null:
		var aabb := _merged_aabb(node)
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = aabb.size.max(Vector3(0.2, 0.2, 0.2))
		cs.shape = bs
		cs.position = aabb.get_center()
		sb.add_child(cs)
		node.add_child(sb)
		found = sb
	found.collision_layer |= INTERACT_LAYER
	return found

func _merged_aabb(node: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for m in _meshes_under(node):
		var a: AABB = m.get_aabb()
		var xf: Transform3D = node.global_transform.affine_inverse() * m.global_transform
		var b := xf * a
		if first:
			out = b
			first = false
		else:
			out = out.merge(b)
	if first:
		out = AABB(Vector3(-0.2, 0, -0.2), Vector3(0.4, 0.4, 0.4))
	return out

func _meshes_under(node: Node) -> Array:
	var out := []
	if node is MeshInstance3D:
		out.append(node)
	for c in node.get_children():
		out += _meshes_under(c)
	return out

func remove_hotspot(label: String) -> void:
	for h in hotspots:
		if h.label == label:
			h.enabled = false
			h.node.visible = false
			if is_instance_valid(h.body):
				h.body.collision_layer &= ~INTERACT_LAYER
	if hovered and hovered.label == label:
		hovered = null

func hotspot_names() -> Array[String]:
	var out: Array[String] = []
	for h in hotspots:
		if h.enabled:
			out.append(h.label)
	return out

func poke(label: String) -> void:
	## reach for a thing by name. what the click does, without the mouse. tests and dev use it.
	for h in hotspots:
		if h.enabled and h.label == label:
			h.on_click.call()
			return

func _pick() -> Hotspot:
	if done or player == null:
		return null
	var space := get_world_3d().direct_space_state
	var from := camera.global_position
	var to := from + (-camera.global_transform.basis.z) * 3.2
	var q := PhysicsRayQueryParameters3D.create(from, to, INTERACT_LAYER, [player.get_rid()])
	q.collide_with_areas = true
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return null
	var h: Hotspot = _by_body.get(hit.collider.get_instance_id())
	if h == null or not h.enabled:
		return null
	if from.distance_to(hit.position) > h.reach:
		return null
	return h

func _physics_process(_delta: float) -> void:
	var best := _pick()
	if best != hovered:
		hovered = best
	if hovered:
		cursor.text = hovered.label
		crosshair.text = "○"
		# the verbs are taught on the thing they apply to, the first time he stands in front of
		# one. never as a permanent strip across the bottom of the world.
		if tidyable.has(hovered):
			teach("tidy", "F tidies")
		else:
			teach("reach", "E reaches")
	else:
		cursor.text = ""
		crosshair.text = "·"
	if not zones.is_empty():
		_process_zones()

func _on_interact() -> void:
	if hovered and not done and not choices.visible:
		hovered.on_click.call()

# --- every frame -------------------------------------------------------------
func _process(delta: float) -> void:
	_t += delta
	crosshair.visible = player.captured() and not done and not choices.visible
	_process_ambient(delta)
	_process_squint(delta)

func _process_ambient(delta: float) -> void:
	## something small, on a timer, never the same one twice
	if done or ambient.is_empty() or subtitle.text != "":
		return
	_ambient_t -= delta
	if _ambient_t > 0.0:
		return
	_ambient_t = randf_range(22.0, 40.0)
	var text: String = ambient.pick_random()
	ambient.erase(text)
	_ambient_used.append(text)
	say(text)
	get_tree().create_timer(3.2).timeout.connect(func(): if subtitle.text == text: say(""))

func looking_at(pos: Vector3) -> float:
	## degrees between where the camera points and the thing. small = looking straight at it.
	var fwd := -camera.global_transform.basis.z
	var to := (pos - camera.global_position).normalized()
	return rad_to_deg(acos(clampf(fwd.dot(to), -1.0, 1.0)))

# --- the squint ---------------------------------------------------------------
func _process_squint(delta: float) -> void:
	if done:
		return
	var held := Input.is_action_pressed("squint") and player.captured()
	if held and not _squinting:
		_squinting = true
		_squint_held = 0.0
		GameState.squint()
		GameState.set_flag("squinted")
		SceneRouter.set_squint(0.5)
		_squint_amount(1.0)
		# the world closes down; the Guide does not, because he is not on the Room bus.
		Sound.muffle(1.0)
		_show_squint_only(true)
		_on_squint(true)
	elif not held and _squinting:
		_squinting = false
		SceneRouter.set_squint(0.0)
		_squint_amount(0.0)
		Sound.muffle(0.0)
		_show_squint_only(false)
		_on_squint(false)
	if _squinting:
		_squint_held += delta
		if _squint_held > SQUINT_LIMIT:
			# held too long. the lids close all the way, and that's a real reset.
			done = true
			_squinting = false
			say("You closed your eyes.")
			SceneRouter.reset_loop_to(RESET_SCENE)

func _squint_amount(a: float) -> void:
	if _squint_tw and _squint_tw.is_valid():
		_squint_tw.kill()
	var mat := squint_rect.material as ShaderMaterial
	if mat == null:
		return
	squint_rect.visible = true
	_squint_tw = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	_squint_tw.tween_method(func(v: float): mat.set_shader_parameter("amount", v), float(mat.get_shader_parameter("amount")), a, 0.22)
	if a == 0.0:
		_squint_tw.tween_callback(func(): squint_rect.visible = false)

# --- text ---------------------------------------------------------------------
func say(text: String) -> void:
	subtitle.text = text
	strip.visible = text != ""

func say_aside(text: String) -> void:
	aside.text = text

func offer(a: String, b: String = "") -> void:
	## two answers, or one: an empty b hides the second button
	offer_list([a] if b == "" else [a, b])

func offer_list(labels: Array) -> void:
	## any number of answers; _choose(i) gets the index into labels
	while choices.get_child_count() < labels.size():
		var b := Button.new()
		b.flat = true
		b.add_theme_font_size_override("font_size", 24)
		choices.add_child(b)
		_wire_choice(b, choices.get_child_count() - 1)
	for i in choices.get_child_count():
		var b: Button = choices.get_child(i)
		b.visible = i < labels.size()
		if i < labels.size():
			b.text = str(labels[i])
	choices.visible = true
	player.allow_capture = false
	player.grab_mouse(false)

func _wire_choice(b: Button, index: int) -> void:
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_entered.connect(func(): hover.target = b)
	b.mouse_exited.connect(func(): if hover.target == b: hover.target = null)
	b.pressed.connect(func(): _choose(index))

func close_choices() -> void:
	choices.visible = false
	hover.target = null
	player.allow_capture = true
	if not done:
		player.grab_mouse(true)

func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func load_lines(path: String) -> void:
	lines = JSON.parse_string(FileAccess.get_file_as_string(path))
	if lines.has("ambient"):
		ambient = (lines.ambient as Array).duplicate()
	_ambient_t = randf_range(18.0, 30.0)

func _line(text: String, seconds := 2.6) -> void:
	say(text)
	get_tree().create_timer(seconds).timeout.connect(func(): if subtitle.text == text: say(""))

func _lines(list: Array, each := 2.4) -> void:
	for s in list:
		say(s)
		await wait(each)
	if not done:
		say("")

# --- dev ----------------------------------------------------------------------
const DEV_PLACES := {
	"menu": "res://scenes/menu/menu.tscn",
	"plane": "res://scenes/prologue/plane.tscn",
	"kitchen": "res://scenes/prologue/kitchen.tscn",
	"boat": "res://scenes/island/boat.tscn",
}
const DEV_SPOTS := ["shore", "fork", "wood", "yard", "inside", "road", "gate"]

func _add_dev_bar() -> void:
	## debug builds only: a typewriter row of every scene and spot, so any beat can be reached
	if not OS.is_debug_build():
		return
	var bar := HBoxContainer.new()
	bar.name = "DevBar"
	bar.position = Vector2(24, 8)
	bar.add_theme_constant_override("separation", 12)
	ui.add_child(bar)
	for k in DEV_PLACES:
		_dev_button(bar, k, func(): SceneRouter.blink_to(DEV_PLACES[k], 0.2))
	for spot in DEV_SPOTS:
		_dev_button(bar, spot, func():
			WorldStation.spawn = spot
			SceneRouter.blink_to("res://scenes/island/island.tscn", 0.2))
	_dev_button(bar, "heaven", func(): SceneRouter.blink_to("res://scenes/heaven/gate.tscn", 0.2))
	_dev_button(bar, "end loop", func():
		GameState.complete_loop()
		SceneRouter.reset_loop_to("res://scenes/menu/menu.tscn"))
	var slots := Label.new()
	slots.name = "Slots"
	slots.theme_type_variation = &"Typewriter"
	slots.add_theme_font_size_override("font_size", 12)
	slots.text = _slot_summary()
	bar.add_child(slots)
	# silence is a placeholder too, and it should be counted like one.
	var quiet := Label.new()
	quiet.name = "Silence"
	quiet.theme_type_variation = &"Typewriter"
	quiet.add_theme_font_size_override("font_size", 12)
	bar.add_child(quiet)
	var tick := Timer.new()
	tick.wait_time = 1.0
	tick.autostart = true
	tick.timeout.connect(func():
		var n := Sound.missing_count()
		var still := Actor.missing_count()
		var parts: Array = []
		if n > 0:
			parts.append("%d silent" % n)
		if still > 0:
			parts.append("%d motions with no clip" % still)
		quiet.text = "   ".join(parts))
	bar.add_child(tick)

func _dev_button(bar: HBoxContainer, text: String, on: Callable) -> void:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.text = "[dev] " + text
	b.theme_type_variation = &"Typewriter"
	b.add_theme_font_size_override("font_size", 12)
	b.pressed.connect(on)
	bar.add_child(b)

func _slot_summary() -> String:
	## how many slots on this scene still wear a placeholder
	var ph := 0
	for p in Prop.registry:
		if p.is_placeholder:
			ph += 1
	return "%d/%d placeholder slots" % [ph, Prop.registry.size()] if Prop.registry.size() > 0 else ""
