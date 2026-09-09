## Look — what the renderer can do, and the one place every scene's Environment is built.
## Desktop runs Forward+ (volumetric fog, SSAO); the web build runs Compatibility and gets the
## same sky, fog, shadows and glow without the heavier effects. Nothing else branches on platform.
extends Node

const P := preload("res://scripts/autoload/palette.gd")

var method := ""
var is_web := false
var has_volumetric_fog := false
var has_ssao := false

func _ready() -> void:
	method = RenderingServer.get_current_rendering_method()
	is_web = OS.has_feature("web")
	has_volumetric_fog = method == "forward_plus"
	has_ssao = method == "forward_plus"

func environment(kind: String) -> Environment:
	## "island": night, fog, the moon's sky. "living": the plane and the kitchen, clean and even.
	## "paper": Heaven, a flat page.
	var e := Environment.new()
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	match kind:
		"island": _island(e)
		"living": _living(e)
		_: _paper(e)
	return e

func _island(e: Environment) -> void:
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = P.NIGHT
	sm.sky_horizon_color = P.FOG
	sm.sky_curve = 0.12
	sm.ground_bottom_color = P.NIGHT.darkened(0.5)
	sm.ground_horizon_color = P.FOG
	sm.sun_angle_max = 0.0
	sm.use_debanding = true
	sky.sky_material = sm
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = P.FOG
	e.ambient_light_energy = 0.45
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	e.fog_light_color = P.FOG
	e.fog_light_energy = 0.9
	e.fog_density = 0.007
	e.fog_sky_affect = 0.6
	e.fog_aerial_perspective = 0.4
	e.glow_enabled = true
	e.glow_intensity = 0.55
	e.glow_bloom = 0.12
	e.glow_hdr_threshold = 0.95
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.08
	e.adjustment_saturation = 0.92
	e.tonemap_exposure = 1.15
	if has_ssao:
		e.ssao_enabled = true
		e.ssao_radius = 1.5
		e.ssao_intensity = 1.5
	if has_volumetric_fog:
		e.volumetric_fog_enabled = true
		e.volumetric_fog_density = 0.012
		e.volumetric_fog_albedo = P.FOG.lightened(0.2)
		e.volumetric_fog_emission = P.NIGHT
		e.volumetric_fog_emission_energy = 0.15
		e.volumetric_fog_anisotropy = 0.5
		e.volumetric_fog_length = 96.0
		e.volumetric_fog_sky_affect = 0.4

func _living(e: Environment) -> void:
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("d9dde3")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("e8e4dc")
	e.ambient_light_energy = 0.9
	e.fog_enabled = false
	e.glow_enabled = false
	e.tonemap_exposure = 1.0
	if has_ssao:
		e.ssao_enabled = true
		e.ssao_radius = 1.0
		e.ssao_intensity = 1.5

func _paper(e: Environment) -> void:
	e.background_mode = Environment.BG_COLOR
	e.background_color = P.PAPER
	e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
