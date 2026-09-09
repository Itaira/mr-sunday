## Water — a wide plane with the water shader. y = 0 is the surface.
class_name Water
extends MeshInstance3D

const P := preload("res://scripts/autoload/palette.gd")

static func make(size := 900.0, at_y := -0.35) -> Water:
	var w := Water.new()
	w.name = "Water"
	var pm := PlaneMesh.new()
	pm.size = Vector2(size, size)
	pm.subdivide_width = 40
	pm.subdivide_depth = 40
	w.mesh = pm
	w.position.y = at_y
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/water.gdshader")
	mat.set_shader_parameter("deep", P.NIGHT.darkened(0.3))
	mat.set_shader_parameter("shallow", P.FOG.darkened(0.3))
	w.material_override = mat
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return w
