## The boat. Night, water, oars. A robed man is rowing and calling him sir.
## The first station of the island: paper flats in a room with the wrong perspective,
## rendered at 960x540 through the one screen shader. The bag choice that isn't one.
extends Control

const P := preload("res://scripts/autoload/palette.gd")
const SHEET := preload("res://assets/shaders/sheet.gdshader")
const FORK := "res://scenes/island/fork.tscn"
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
@onready var take_btn: Button = $UI/Choices/Take
@onready var leave_btn: Button = $UI/Choices/Leave
@onready var hover: Control = $UI/Hover
@onready var hint: Label = $UI/Hint

var lines: Dictionary = {}
var _refusals := 0
var _t := 0.0
var _sea_mat: ShaderMaterial
var _sky_mat: ShaderMaterial
var _flats: Array[Flat] = []
var _bag: Flat
var _squinting := false
var _squint_held := 0.0
var _done := false

func _ready() -> void:
	lines = JSON.parse_string(FileAccess.get_file_as_string("res://scenes/island/boat.json"))
	screen.texture = world.get_texture()
	var mat: ShaderMaterial = screen.material
	mat.set_shader_parameter("palette", PackedVector3Array(P.ALL.map(func(c: Color) -> Vector3: return Vector3(c.r, c.g, c.b))))
	mat.set_shader_parameter("palette_count", P.ALL.size())
	_build_world()
	take_btn.text = lines.choices.take
	leave_btn.text = lines.choices.leave
	take_btn.pressed.connect(_take)
	leave_btn.pressed.connect(_leave)
	for b in [take_btn, leave_btn]:
		b.mouse_entered.connect(func(): hover.target = b)
		b.mouse_exited.connect(func(): if hover.target == b: hover.target = null)
	choices.visible = false
	aside.text = ""
	subtitle.text = ""
	strip.visible = false
	hint.text = "hold S to squint"
	_opening()

# --- the room ---------------------------------------------------------------
func _build_world() -> void:
	camera.position = Vector3(0, 0.9, 0)
	camera.rotation_degrees = Vector3(-15.0, 0, 0)  # the horizon sits two-thirds up, where a child puts it
	camera.fov = 80.0
	camera.near = 0.05
	camera.far = 600.0

	# the sea: a photographed sheet lying flat. warm. it reflects the flats, not him.
	var sea := MeshInstance3D.new()
	var sea_mesh := PlaneMesh.new()
	sea_mesh.size = Vector2(600, 600)
	sea.mesh = sea_mesh
	_sea_mat = ShaderMaterial.new()
	_sea_mat.shader = SHEET
	_sea_mat.set_shader_parameter("colour", P.BROWN_PAPER.darkened(0.3))
	_sea_mat.set_shader_parameter("grain", 0.035)
	_sea_mat.set_shader_parameter("density", 140.0)
	_sea_mat.set_shader_parameter("lino_colour", P.KITCHEN)
	_sea_mat.set_shader_parameter("grout", P.INK)
	sea.material_override = _sea_mat
	world.add_child(sea)

	# the sky: brown paper hung at the back of the room
	var sky := MeshInstance3D.new()
	var sky_mesh := QuadMesh.new()
	sky_mesh.size = Vector2(900, 260)
	sky.mesh = sky_mesh
	sky.position = Vector3(0, 70, -240)
	_sky_mat = ShaderMaterial.new()
	_sky_mat.shader = SHEET
	_sky_mat.set_shader_parameter("colour", P.BROWN_PAPER.darkened(0.22))
	_sky_mat.set_shader_parameter("grain", 0.05)
	_sky_mat.set_shader_parameter("density", 6.0)
	_sky_mat.set_shader_parameter("plane", 1)
	_sky_mat.set_shader_parameter("lino_colour", P.KITCHEN.darkened(0.1))
	_sky_mat.set_shader_parameter("grout", P.INK)
	_sky_mat.set_shader_parameter("tile", 12.0)
	sky.material_override = _sky_mat
	world.add_child(sky)

	# the flats, far to near
	_flat(preload("res://scenes/island/drawings/moon.gd"), Vector3(30, 36, -175), 16.0, Vector2i(128, 128), 0.0, true, false, false)
	_flat(preload("res://scenes/island/drawings/shore.gd"), Vector3(0, 2.6, -52), 5.2, Vector2i(1024, 64), 0.0, false, true, false)
	# the cabin is huge from the shore and shrinks as you walk to it (wrong_scale > 1)
	_flat(preload("res://scenes/island/drawings/cabin.gd"), Vector3(19, 4.6, -46), 9.2, Vector2i(256, 256), 1.3, true, true, true)
	_flat(preload("res://scenes/island/drawings/guide_back.gd"), Vector3(0, 0.86, -2.6), 1.75, Vector2i(256, 256), 0.5, false, true, true, true)
	_bag = _flat(preload("res://scenes/island/drawings/bag.gd"), Vector3(0.62, 0.32, -1.35), 0.46, Vector2i(160, 128), 0.5, false, false, true)

func _flat(drawing: GDScript, at: Vector3, height: float, px: Vector2i, wrong: float, billboard: bool, reflect: bool, shadow: bool, animated := false) -> Flat:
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
	_flats.append(f)
	return f

func _process(delta: float) -> void:
	_t += delta
	# a slow roll of a degree either way. the room is never quite level.
	camera.rotation_degrees.z = sin(_t * 0.35) * 1.1
	camera.position.y = 0.9 + sin(_t * 0.9) * 0.02
	_process_squint(delta)

# --- the squint ---------------------------------------------------------------
func _process_squint(delta: float) -> void:
	if _done:
		return
	var held := Input.is_action_pressed("squint")
	if held and not _squinting:
		_squinting = true
		_squint_held = 0.0
		GameState.squint()
		GameState.set_flag("squinted")
		SceneRouter.set_squint(0.5)
		_sea_mat.set_shader_parameter("lino", 1.0)
		_sky_mat.set_shader_parameter("lino", 1.0)
		for f in _flats:
			f.set_squint(true)
		_say(lines.squint)
	elif not held and _squinting:
		_squinting = false
		SceneRouter.set_squint(0.0)
		_sea_mat.set_shader_parameter("lino", 0.0)
		_sky_mat.set_shader_parameter("lino", 0.0)
		for f in _flats:
			f.set_squint(false)
		_say("")
	if _squinting:
		_squint_held += delta
		if _squint_held > SQUINT_LIMIT:
			# held too long. the lids close all the way, and that's a real reset.
			_done = true
			_squinting = false
			_say(lines.closed)
			SceneRouter.reset_loop_to(PROLOGUE)

# --- the beat -----------------------------------------------------------------
func _opening() -> void:
	await _wait(1.4)
	for s in lines.opening:
		_say(s)
		await _wait(1.6)
	_say("")
	await _wait(0.4)
	guide_line.say(lines.forgot)
	await _wait(1.2)
	choices.visible = true

func _leave() -> void:
	choices.visible = false
	hover.target = null
	GameState.refuse()
	var idx := mini(_refusals, lines.leave.size() - 1)
	var l: Dictionary = lines.leave[idx]
	_refusals += 1
	guide_line.clear()
	if l.who == "guide":
		guide_line.say(l.text)
	else:
		_say(l.text)
	await _wait(1.8)
	_say("")
	choices.visible = true

func _take() -> void:
	if _done:
		return
	_done = true
	choices.visible = false
	hover.target = null
	guide_line.clear()
	GameState.take("bag")
	if GameState.is_corrupted():
		GameState.take("mirror")
	_bag.visible = false
	_say(lines.took_loop2 if GameState.is_corrupted() else lines.took)
	await _wait(2.4)
	_say("")
	guide_line.say(lines.she_said)
	await _wait(1.4)
	_aside(lines.aside)
	await _wait(2.6)
	guide_line.say(lines.sorry)
	await _wait(1.8)
	guide_line.clear()
	_aside("")
	_say(lines.turn)
	# the boat turns toward the shore: a real camera move through the diorama
	var tw := create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tw.tween_property(camera, "rotation_degrees:y", -14.0, 3.2)
	await _wait(3.0)
	SceneRouter.blink_to(FORK, 0.8)

# --- text ---------------------------------------------------------------------
func _say(text: String) -> void:
	subtitle.text = text
	strip.visible = text != ""

func _aside(text: String) -> void:
	aside.text = text

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
