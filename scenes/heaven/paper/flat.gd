## Flat — a paper cut-out standing upright in the room, like a stage flat.
## The picture on it is a Control script that draws itself (pencil, crayon, a placeholder
## photograph) into a small SubViewport; later, a scanned drawing replaces the script.
##
## Wrong perspective lives here: scale follows distance^wrong_scale, so with wrong_scale
## in (0, 1) near things read too small and far things too big, and above 1 the cabin is
## huge from the shore and shrinks as you walk to it.
class_name Flat
extends MeshInstance3D

const P := preload("res://scripts/autoload/palette.gd")
const FLAT_SHADER := preload("res://assets/shaders/flat.gdshader")

@export var drawing: GDScript                 ## a Control with _draw(); rendered to texture
@export var squint_drawing: GDScript          ## what it is when he half-closes his eyes
@export var drawing_size := Vector2i(256, 256)
@export var animated := false                 ## redraw every frame (the drawing steps itself)
@export var height := 2.0                     ## metres tall at its reference distance
@export var wrong_scale := 0.5                ## 0 = correct perspective. see above.
@export var reference_distance := 0.0         ## 0 = whatever it is when the scene starts
@export var billboard := true                 ## face the camera
@export var reflect := false                  ## a mirrored copy under the waterline
@export var shadow := true                    ## a paper shadow, down-screen, toward floor 7
@export var peripheral := false               ## only visible at the edge of the lens
@export var pivot_bottom := true              ## upright flats scale from their feet, so they stay on the ground
@export var hinge_left := false               ## pivot on the left edge too, so it can swing like a door
@export var scale_min := 0.45                 ## the wrongness has limits, or a walked-up-to cabin becomes a dollhouse
@export var scale_max := 2.6

var lit_step := 0.6                           ## set by the station from the painted lights
var _pivoted := false

var _vp: SubViewport
var _canvas: Control
var _squint_canvas: Control
var _mat: ShaderMaterial
var _shadow: MeshInstance3D
var _mirror: MeshInstance3D
var _band := -1
var _stepped_once := false

func _ready() -> void:
	var aspect := float(drawing_size.x) / float(drawing_size.y)
	var quad := QuadMesh.new()
	quad.size = Vector2(height * aspect, height)
	mesh = quad

	_vp = SubViewport.new()
	_vp.size = drawing_size
	_vp.transparent_bg = true
	_vp.disable_3d = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if animated else SubViewport.UPDATE_ONCE
	add_child(_vp)
	if drawing:
		_canvas = _make_canvas(drawing)
		_vp.add_child(_canvas)
	if squint_drawing:
		_squint_canvas = _make_canvas(squint_drawing)
		_squint_canvas.visible = false
		_vp.add_child(_squint_canvas)

	_mat = ShaderMaterial.new()
	_mat.shader = FLAT_SHADER
	_mat.set_shader_parameter("tex", _vp.get_texture())
	_mat.set_shader_parameter("paper", P.PAPER)
	material_override = _mat

	if shadow:
		_shadow = MeshInstance3D.new()
		_shadow.mesh = quad
		var sm := ShaderMaterial.new()
		sm.shader = FLAT_SHADER
		sm.set_shader_parameter("tex", _vp.get_texture())
		sm.set_shader_parameter("tint", Color(P.GRAPHITE, 0.22))
		sm.set_shader_parameter("paper", P.GRAPHITE)
		_shadow.material_override = sm
		_shadow.position = Vector3(0, -height * 0.12, -0.02)
		_shadow.scale = Vector3(1.0, 0.9, 1.0)
		add_child(_shadow)
	if reflect:
		_mirror = MeshInstance3D.new()
		_mirror.mesh = quad.duplicate()
		var mm := ShaderMaterial.new()
		mm.shader = FLAT_SHADER
		mm.set_shader_parameter("tex", _vp.get_texture())
		mm.set_shader_parameter("tint", Color(1, 1, 1, 0.32))
		mm.set_shader_parameter("paper", P.PAPER)
		_mirror.material_override = mm
		# the reflection lies on the water, a second flat laid down toward the camera
		_mirror.position = Vector3(0, -height * 0.5 + 0.03, height * 0.5)
		_mirror.rotation_degrees = Vector3(-90, 0, 0)
		_mirror.scale = Vector3(1.0, -1.0, 1.0)
		add_child(_mirror)

func _make_canvas(script: GDScript) -> Control:
	var c := Control.new()
	c.set_script(script)
	c.size = Vector2(drawing_size)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

func canvas() -> Control:
	## the drawing itself, to set what it should show (a hatch open or shut, a ring's size)
	return _canvas

func redraw() -> void:
	## the drawing changed: draw it once more
	if _canvas:
		_canvas.queue_redraw()
	if _squint_canvas:
		_squint_canvas.queue_redraw()
	if not animated:
		_vp.render_target_update_mode = SubViewport.UPDATE_ONCE

func set_squint(on: bool) -> void:
	if _squint_canvas == null:
		return
	_squint_canvas.visible = on
	if _canvas:
		_canvas.visible = not on
	if not animated:
		_vp.render_target_update_mode = SubViewport.UPDATE_ONCE

func set_night(amount: float, colour: Color) -> void:
	_mat.set_shader_parameter("night", amount)
	_mat.set_shader_parameter("night_colour", colour)

func set_lit(step: float) -> void:
	if step != lit_step:
		lit_step = step
		_mat.set_shader_parameter("lit", step)

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	if not _pivoted:
		_pivoted = true
		# by now the scene has laid flat what lies flat. upright things get their feet as the pivot.
		if pivot_bottom and absf(rotation.x) < 0.01:
			var q := mesh as QuadMesh
			q.center_offset = Vector3(q.size.x * 0.5 if hinge_left else 0.0, height * 0.5, 0)
			position.y -= height * 0.5
			if _mirror:
				_mirror.position.y += height * 0.5
	# a cut-out is repositioned between exposures, not continuously. hold until the clock steps.
	if _stepped_once and not Step.paper_ticked:
		return
	_stepped_once = true
	var d := global_position.distance_to(cam.global_position)
	if reference_distance <= 0.0:
		reference_distance = d
	var s := clampf(pow(d / reference_distance, wrong_scale), scale_min, scale_max)
	scale = Vector3.ONE * s
	if billboard:
		var target := Vector3(cam.global_position.x, global_position.y, cam.global_position.z)
		if target.distance_squared_to(global_position) > 0.0001:
			look_at(target, Vector3.UP)
			rotate_object_local(Vector3.UP, PI)
	# distance: three bands of lighter paper
	var band := 0
	if d > reference_distance * 3.0:
		band = 2
	elif d > reference_distance * 1.4:
		band = 1
	if band != _band:
		_band = band
		_mat.set_shader_parameter("band", band)
	# peripheral: fade as the camera turns toward it
	if peripheral:
		var fwd := -cam.global_transform.basis.z
		var to := (global_position - cam.global_position).normalized()
		var ang := rad_to_deg(acos(clampf(fwd.dot(to), -1.0, 1.0)))
		var a := clampf((ang - 22.0) / 14.0, 0.0, 1.0)
		_mat.set_shader_parameter("alpha", a)
