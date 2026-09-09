## Lamp — a placed light with a story reason. A flame flickers; a lantern hums; the moon does neither.
## A small emissive bulb makes the source visible in the fog.
class_name Lamp
extends OmniLight3D

var base_energy := 4.0
var flicker := 0.0
var _t := 0.0
var _bulb: MeshInstance3D

static func make(colour: Color, energy := 4.0, radius := 8.0, flicker_amount := 0.0, shadows := false, bulb := 0.06) -> Lamp:
	var l := Lamp.new()
	l.light_color = colour
	l.base_energy = energy
	l.light_energy = energy
	l.omni_range = radius
	l.omni_attenuation = 1.4
	l.flicker = flicker_amount
	l.shadow_enabled = shadows
	l.light_specular = 0.2
	if bulb > 0.0:
		var m := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = bulb
		s.height = bulb * 2.0
		s.radial_segments = 8
		s.rings = 4
		m.mesh = s
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = colour.lightened(0.5)
		mat.emission_enabled = true
		mat.emission = colour
		mat.emission_energy_multiplier = 3.0
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.add_child(m)
		l._bulb = m
	return l

func _process(delta: float) -> void:
	if flicker <= 0.0:
		return
	_t += delta
	var n := sin(_t * 13.7) * 0.5 + sin(_t * 7.3 + 1.0) * 0.3 + sin(_t * 31.0) * 0.2
	light_energy = base_energy * (1.0 + n * flicker)

func off() -> void:
	visible = false
