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

## looking around: the mouse turns the head, a little. stations that sit still leave this off.
@export var look_enabled := false
@export var look_max_yaw := 34.0
@export var base_yaw := 0.0

var lines: Dictionary = {}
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
	for b in [choice_a, choice_b]:
		b.mouse_entered.connect(func(): hover.target = b)
		b.mouse_exited.connect(func(): if hover.target == b: hover.target = null)
	choice_a.pressed.connect(func(): _choose(0))
	choice_b.pressed.connect(func(): _choose(1))
	choices.visible = false
	aside.text = ""
	subtitle.text = ""
	strip.visible = false
	hint.text = "hold S to squint"
	_build_world()
	_add_ash()
	_opening()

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
	if look_enabled and not done:
		var vp := get_viewport().get_visible_rect().size
		var mx := get_viewport().get_mouse_position().x / maxf(vp.x, 1.0)
		var target := base_yaw - (mx - 0.5) * 2.0 * look_max_yaw
		_yaw = lerpf(_yaw, target, minf(1.0, delta * 3.0))
		camera.rotation_degrees.y = _yaw
	_process_squint(delta)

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

func offer(a: String, b: String) -> void:
	choice_a.text = a
	choice_b.text = b
	choices.visible = true

func close_choices() -> void:
	choices.visible = false
	hover.target = null

func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func load_lines(path: String) -> void:
	lines = JSON.parse_string(FileAccess.get_file_as_string(path))
