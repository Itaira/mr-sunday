## IslandStation — the room every island scene stands in. The 960x540 buffer and the look
## shader, the paper sheets for sea and sky, the flats, the slow roll, the squint, the ash,
## the subtitle strip and the Guide's line. A station extends this and fills in
## _build_world(), _opening() and, if it has one, _on_squint().
class_name IslandStation
extends Control

const P := preload("res://scripts/autoload/palette.gd")
const SHEET := preload("res://assets/shaders/sheet.gdshader")
const PROLOGUE := "res://scenes/prologue/prologue.tscn"
const SQUINT_LIMIT := 1.6

@onready var screen: TextureRect = $Screen
@onready var world: SubViewport = $World
@onready var camera: Camera3D = $World/Camera3D
@onready var strip: ColorRect = $UI/Strip
@onready var subtitle: Label = $UI/Subtitle
@onready var guide_line: Control = $UI/GuideLine
@onready var aside: Label = $UI/Aside
@onready var choices: HBoxContainer = $UI/Choices
@onready var choice_a: Button = $UI/Choices/A
@onready var choice_b: Button = $UI/Choices/B
@onready var hover: Control = $UI/Hover
@onready var hint: Label = $UI/Hint
@onready var cursor: Label = $UI/Cursor

## looking around: the mouse turns the head, a little. stations that sit still leave this off.
@export var look_enabled := false
@export var look_max_yaw := 34.0
@export var base_yaw := 0.0
## ash falls in the open. indoors, a station turns it off in _build_world().
var ash := true
## free roam: W/S or the arrows walk, A/D turn the body, the mouse turns the head on top.
@export var roam := false
@export var roam_bounds := Rect2(-6, -14, 12, 15)   # x from, z from, width, depth
@export var walk_speed := 1.7
@export var turn_speed := 75.0
var body_yaw := 0.0
var _pitch := 0.0
var _looking := false      # the mouse is his: motion turns him. set on click, cleared by esc.
var _walking := false
var _crosshair: Label
## the dark. 0 = paper page, 1 = night: distance darkens flats instead of lightening them.
var night := 0.0
## painted lights (the lamp, the fire). flats brighten in three steps near one. no Light3D.
var lights: Array[Vector3] = []
## lines that happen on a timer, never twice
var ambient: Array = []
var _ambient_t := 0.0

## a thing in the room he can reach for. named, so tests and dev tools can poke it.
class Hotspot:
	var flat: Flat
	var label: String
	var on_click: Callable
	var enabled := true
	var reach := 4.5      ## metres. further than this, a click walks him there first

var lines: Dictionary = {}
var hotspots: Array[Hotspot] = []
var hovered: Hotspot = null
var sea_mat: ShaderMaterial
var sky_mat: ShaderMaterial
var flats: Array[Flat] = []
var _t := 0.0
var _yaw := 0.0
var _squinting := false
var _squint_held := 0.0
var done := false

func _ready() -> void:
	screen.texture = world.get_texture()
	var mat: ShaderMaterial = screen.material
	mat.set_shader_parameter("palette", PackedVector3Array(P.ALL.map(func(c: Color) -> Vector3: return Vector3(c.r, c.g, c.b))))
	mat.set_shader_parameter("palette_count", P.ALL.size())
	camera.position = Vector3(0, 0.9, 0)
	camera.rotation_degrees = Vector3(-15.0, base_yaw, 0)  # the horizon two-thirds up, where a child puts it
	camera.fov = 80.0
	camera.near = 0.05
	camera.far = 600.0
	_yaw = base_yaw
	for i in choices.get_child_count():
		_wire_choice(choices.get_child(i), i)
	choices.visible = false
	_add_dev_bar()
	aside.text = ""
	subtitle.text = ""
	strip.visible = false
	hint.text = "hold space to squint"
	cursor.text = ""
	grab_mouse(false)
	_crosshair = Label.new()
	_crosshair.text = "·"
	_crosshair.add_theme_font_size_override("font_size", 30)
	_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crosshair.visible = false
	$UI.add_child(_crosshair)
	_build_world()
	if roam:
		hint.text = "click to look around   ·   WASD walks   ·   esc frees the mouse   ·   hold space to squint"
	for f in flats:
		f.set_night(night, P.INK)
	_ambient_t = randf_range(14.0, 26.0)
	if ash:
		_add_ash()
	_opening()

func captured() -> bool:
	return _looking

func grab_mouse(on: bool) -> void:
	_looking = on and roam
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if _looking else Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
	if done:
		return
	if roam:
		# first person: the first click takes the mouse; esc gives it back; motion turns him
		if event.is_action_pressed("ui_cancel") and captured():
			grab_mouse(false)
			return
		if event is InputEventMouseMotion and captured():
			body_yaw -= event.relative.x * 0.11
			_pitch = clampf(_pitch - event.relative.y * 0.07, -14.0, 16.0)
			return
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and not captured() and not choices.visible:
			grab_mouse(true)
			get_viewport().set_input_as_handled()
			return
	if hovered == null:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var h := hovered
		get_viewport().set_input_as_handled()
		if _walking:
			return
		if roam and camera.position.distance_to(h.flat.global_position) > h.reach:
			_walk_then(h)
		else:
			h.on_click.call()

func _walk_then(h: Hotspot) -> void:
	## too far to reach: walk up to it, then reach
	_walking = true
	var target := h.flat.global_position
	var to := Vector3(target.x - camera.position.x, 0, target.z - camera.position.z)
	var dist := to.length()
	var stop := to.normalized() * maxf(dist - h.reach * 0.55, 0.0)
	var dest := camera.position + stop
	var yaw := rad_to_deg(atan2(-to.x, -to.z))
	var tw := create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tw.set_parallel(true)
	tw.tween_property(camera, "position:x", dest.x, stop.length() / walk_speed)
	tw.tween_property(camera, "position:z", dest.z, stop.length() / walk_speed)
	tw.tween_property(self, "body_yaw", yaw - base_yaw, 0.6)
	tw.tween_property(self, "_pitch", 0.0, 0.6)
	await tw.finished
	_walking = false
	if not done and h.enabled:
		h.on_click.call()

# --- overrides --------------------------------------------------------------
func _build_world() -> void:
	pass

func _opening() -> void:
	pass

func _choose(_index: int) -> void:
	pass

func _on_squint(_on: bool) -> void:
	pass

# --- the room ---------------------------------------------------------------
func make_sea(colour: Color) -> void:
	var sea := MeshInstance3D.new()
	var m := PlaneMesh.new()
	m.size = Vector2(600, 600)
	sea.mesh = m
	sea_mat = _sheet(colour, 0.035, 140.0, 0, P.KITCHEN, 0.8)
	sea.material_override = sea_mat
	world.add_child(sea)

func make_sky(colour: Color) -> void:
	var sky := MeshInstance3D.new()
	var m := QuadMesh.new()
	m.size = Vector2(900, 260)
	sky.mesh = m
	sky.position = Vector3(0, 70, -240)
	sky_mat = _sheet(colour, 0.05, 6.0, 1, P.KITCHEN.darkened(0.1), 12.0)
	sky.material_override = sky_mat
	world.add_child(sky)
	# beyond the sheets, the room is the same paper: no void at the edge of the lens
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = colour
	e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.environment = e
	world.add_child(env)
	# and the same sheet behind the camera, for stations that look around
	var back := MeshInstance3D.new()
	back.mesh = m
	back.position = Vector3(0, 70, 240)
	back.rotation_degrees = Vector3(0, 180, 0)
	back.material_override = sky_mat
	world.add_child(back)

func make_room(floor_colour: Color, wall_colour: Color, half_width := 3.2, back := -4.6, front := 2.4, height := 3.0) -> void:
	## indoors: a floor sheet and four hung wall sheets. the squint turns the floor to linoleum.
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(half_width * 2.0, front - back)
	fl.mesh = pm
	fl.position = Vector3(0, 0, (front + back) * 0.5)
	sea_mat = _sheet(floor_colour, 0.03, 60.0, 0, P.KITCHEN, 0.8)
	fl.material_override = sea_mat
	world.add_child(fl)
	sky_mat = _sheet(wall_colour, 0.04, 30.0, 1, P.KITCHEN.darkened(0.1), 12.0)
	var walls := [
		[Vector3(0, height * 0.5, back), Vector3(0, 0, 0), Vector2(half_width * 2.0, height)],
		[Vector3(0, height * 0.5, front), Vector3(0, 180, 0), Vector2(half_width * 2.0, height)],
		[Vector3(-half_width, height * 0.5, (front + back) * 0.5), Vector3(0, 90, 0), Vector2(front - back, height)],
		[Vector3(half_width, height * 0.5, (front + back) * 0.5), Vector3(0, -90, 0), Vector2(front - back, height)],
	]
	for w in walls:
		var mi := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = w[2]
		mi.mesh = qm
		mi.position = w[0]
		mi.rotation_degrees = w[1]
		mi.material_override = sky_mat
		world.add_child(mi)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = wall_colour.darkened(0.15)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.environment = e
	world.add_child(env)

func _sheet(colour: Color, grain: float, density: float, plane: int, lino_colour: Color, tile: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = SHEET
	mat.set_shader_parameter("colour", colour)
	mat.set_shader_parameter("grain", grain)
	mat.set_shader_parameter("density", density)
	mat.set_shader_parameter("plane", plane)
	mat.set_shader_parameter("lino_colour", lino_colour)
	mat.set_shader_parameter("grout", P.INK)
	mat.set_shader_parameter("tile", tile)
	return mat

func flat(drawing: GDScript, at: Vector3, height: float, px: Vector2i, wrong: float, billboard: bool, reflect: bool, shadow: bool, animated := false) -> Flat:
	var f := Flat.new()
	f.drawing = drawing
	f.drawing_size = px
	f.height = height
	f.wrong_scale = wrong
	f.billboard = billboard
	f.reflect = reflect
	f.shadow = shadow
	f.animated = animated
	f.position = at
	world.add_child(f)
	flats.append(f)
	return f

func light(at: Vector3, pool_radius := 1.6) -> void:
	## a painted light: flats near it stay bright, and a pool of tallow lies on the ground under it
	lights.append(at)
	if pool_radius > 0.0:
		var pool := flat(load("res://scenes/island/drawings/light_pool.gd"), Vector3(at.x, 0.015, at.z), pool_radius * 2.0, Vector2i(128, 128), 0.0, false, false, false)
		pool.rotation_degrees = Vector3(-90, 0, 0)
		pool.pivot_bottom = false

func hotspot(f: Flat, label: String, on_click: Callable) -> Hotspot:
	var h := Hotspot.new()
	h.flat = f
	h.label = label
	h.on_click = on_click
	hotspots.append(h)
	return h

func remove_hotspot(label: String) -> void:
	for h in hotspots:
		if h.label == label:
			h.enabled = false
			h.flat.visible = false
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

func flat_screen_rect(f: Flat) -> Rect2:
	## where the flat is on the window, or an empty rect if it's behind the camera
	if not f.visible or f.mesh == null:
		return Rect2()
	var q := f.mesh as QuadMesh
	var hw := q.size.x * 0.5
	var hh := q.size.y * 0.5
	var o := q.center_offset
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	var to_screen := screen.size / Vector2(world.size)
	for c in [Vector3(-hw, -hh, 0), Vector3(hw, -hh, 0), Vector3(hw, hh, 0), Vector3(-hw, hh, 0)]:
		var wp: Vector3 = f.global_transform * (c + o)
		if camera.is_position_behind(wp):
			return Rect2()
		var sp := camera.unproject_position(wp) * to_screen + screen.position
		lo = lo.min(sp)
		hi = hi.max(sp)
	return Rect2(lo, hi - lo)

func _process_hotspots() -> void:
	var m := get_viewport().get_mouse_position()
	if roam and captured():
		m = get_viewport().get_visible_rect().size * 0.5
	var best: Hotspot = null
	var best_area := INF
	if not done:
		for h in hotspots:
			if not h.enabled:
				continue
			var r := flat_screen_rect(h.flat)
			if r.size.x > 0.0 and r.has_point(m) and r.get_area() < best_area:
				best_area = r.get_area()
				best = h
	if best != hovered:
		hovered = best
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if best else Input.CURSOR_ARROW)
	if hovered:
		cursor.text = hovered.label
		cursor.position = m + Vector2(16, 12)
		if _crosshair: _crosshair.text = "○"
	elif _crosshair:
		_crosshair.text = "·"
	else:
		cursor.text = ""

func _add_ash() -> void:
	## ash falls, warm, occasionally. from the plane. it's still coming down.
	var ash := CPUParticles3D.new()
	ash.amount = 70
	ash.lifetime = 9.0
	ash.preprocess = 6.0
	ash.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	ash.emission_box_extents = Vector3(18, 0.5, 18)
	ash.position = Vector3(0, 7, -8)
	ash.direction = Vector3(0, -1, 0)
	ash.spread = 20.0
	ash.gravity = Vector3(0, -0.12, 0)
	ash.initial_velocity_min = 0.2
	ash.initial_velocity_max = 0.5
	ash.angular_velocity_min = -60.0
	ash.angular_velocity_max = 60.0
	var q := QuadMesh.new()
	q.size = Vector2(0.05, 0.05)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = P.PAPER_DEEP
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	q.material = m
	ash.mesh = q
	world.add_child(ash)

# --- every frame ------------------------------------------------------------
func _process(delta: float) -> void:
	_t += delta
	# a slow roll of a degree either way. the room is never quite level.
	camera.rotation_degrees.z = sin(_t * 0.35) * 1.1
	camera.position.y = 0.9 + sin(_t * 0.9) * 0.02
	if roam and not done and not _walking and not _squinting:
		_process_roam(delta)
	if look_enabled and not done:
		var target := base_yaw + body_yaw
		if not (roam and captured()):
			var vp := get_viewport().get_visible_rect().size
			var mx := get_viewport().get_mouse_position().x / maxf(vp.x, 1.0)
			target -= (mx - 0.5) * 2.0 * look_max_yaw
		_yaw = lerpf(_yaw, target, minf(1.0, delta * (12.0 if captured() else 3.0)))
		camera.rotation_degrees.y = _yaw
		camera.rotation_degrees.x = -15.0 + _pitch
	if _crosshair:
		_crosshair.visible = roam and captured() and not done
		var c := get_viewport().get_visible_rect().size * 0.5
		_crosshair.position = c - _crosshair.size * 0.5
	_process_squint(delta)
	_process_hotspots()
	_process_lights()
	_process_ambient(delta)

func _process_roam(delta: float) -> void:
	var dir := 0.0
	var side := 0.0
	var turn := 0.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): dir += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): dir -= 1.0
	if Input.is_key_pressed(KEY_A): side -= 1.0
	if Input.is_key_pressed(KEY_D): side += 1.0
	if Input.is_key_pressed(KEY_LEFT): turn += 1.0
	if Input.is_key_pressed(KEY_RIGHT): turn -= 1.0
	body_yaw += turn * turn_speed * delta
	if dir != 0.0 or side != 0.0:
		var yaw := deg_to_rad(camera.rotation_degrees.y)
		var fwd := Vector3(-sin(yaw), 0, -cos(yaw))
		var right := Vector3(cos(yaw), 0, -sin(yaw))
		var move := (fwd * dir + right * side).normalized()
		var p := camera.position + move * walk_speed * delta
		p.x = clampf(p.x, roam_bounds.position.x, roam_bounds.end.x)
		p.z = clampf(p.z, roam_bounds.position.y, roam_bounds.end.y)
		camera.position.x = p.x
		camera.position.z = p.z

func _process_lights() -> void:
	if night <= 0.0:
		return
	for f in flats:
		var step := 0.3 if lights.size() > 0 else 0.6
		for l in lights:
			var d := f.global_position.distance_to(l)
			if d < 3.2:
				step = 1.0
				break
			elif d < 7.0:
				step = maxf(step, 0.6)
		f.set_lit(step)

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
	var held := Input.is_action_pressed("squint")
	if held and not _squinting:
		_squinting = true
		_squint_held = 0.0
		GameState.squint()
		GameState.set_flag("squinted")
		SceneRouter.set_squint(0.5)
		if sea_mat: sea_mat.set_shader_parameter("lino", 1.0)
		if sky_mat: sky_mat.set_shader_parameter("lino", 1.0)
		for f in flats:
			f.set_squint(true)
		_on_squint(true)
	elif not held and _squinting:
		_squinting = false
		SceneRouter.set_squint(0.0)
		if sea_mat: sea_mat.set_shader_parameter("lino", 0.0)
		if sky_mat: sky_mat.set_shader_parameter("lino", 0.0)
		for f in flats:
			f.set_squint(false)
		_on_squint(false)
	if _squinting:
		_squint_held += delta
		if _squint_held > SQUINT_LIMIT:
			# held too long. the lids close all the way, and that's a real reset.
			done = true
			_squinting = false
			say("You closed your eyes.")
			SceneRouter.reset_loop_to(PROLOGUE)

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
	if roam:
		grab_mouse(false)

func _wire_choice(b: Button, index: int) -> void:
	b.focus_mode = Control.FOCUS_NONE   # space is the squint, not a button press
	b.mouse_entered.connect(func(): hover.target = b)
	b.mouse_exited.connect(func(): if hover.target == b: hover.target = null)
	b.pressed.connect(func(): _choose(index))

func _add_dev_bar() -> void:
	## debug builds only: a typewriter row of every station, so any beat can be reached
	if not OS.is_debug_build():
		return
	var bar := HBoxContainer.new()
	bar.name = "DevBar"
	bar.position = Vector2(24, 8)
	bar.add_theme_constant_override("separation", 14)
	$UI.add_child(bar)
	var places := {
		"menu": "res://scenes/menu/menu.tscn", "boat": "res://scenes/island/boat.tscn",
		"fork": "res://scenes/island/fork.tscn", "cabin": "res://scenes/island/cabin.tscn",
		"inside": "res://scenes/island/cabin_inside.tscn", "road": "res://scenes/island/road.tscn",
	}
	for k in places:
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.text = "[dev] " + k
		b.theme_type_variation = &"Typewriter"
		b.add_theme_font_size_override("font_size", 12)
		b.pressed.connect(func(): SceneRouter.blink_to(places[k], 0.2))
		bar.add_child(b)
	var end := Button.new()
	end.flat = true
	end.focus_mode = Control.FOCUS_NONE
	end.text = "[dev] end loop"
	end.theme_type_variation = &"Typewriter"
	end.add_theme_font_size_override("font_size", 12)
	end.pressed.connect(func():
		GameState.complete_loop()
		SceneRouter.reset_loop_to("res://scenes/menu/menu.tscn"))
	bar.add_child(end)

func close_choices() -> void:
	choices.visible = false
	hover.target = null
	if roam and not done:
		grab_mouse(true)

func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func load_lines(path: String) -> void:
	lines = JSON.parse_string(FileAccess.get_file_as_string(path))
	if lines.has("ambient"):
		ambient = (lines.ambient as Array).duplicate()
