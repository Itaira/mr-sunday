## Moon — a fat crescent with a face, after Soul Eater: one heavy-lidded eye, a long nose, a grin
## full of square teeth, and dark drool from the corners when he is hungry enough. It is the only
## light in the sky; the moonlight comes from where it hangs. The grin is the fuse, never a number.
class_name Moon
extends Node3D

const P := preload("res://scripts/autoload/palette.gd")
const SIZE := 512

var grin := 0.0             ## 0 closed lips .. 1 the full grin with drool
var grin_target := 0.0
var forced := -1.0          ## the menu forces the grin; -1 = follow the fuse
var direction := Vector3(-0.55, 0.32, -0.77).normalized()   ## where it hangs, from the origin
var distance := 420.0
var quad_size := 170.0
var light: DirectionalLight3D
var _quad: MeshInstance3D
var _view: SubViewport
var _face: Control
var _t := 0.0

class Face extends Control:
	var moon: Moon
	func _draw() -> void:
		moon._draw_face(self)

static func make(dir := Vector3(-0.55, 0.32, -0.77), dist := 420.0, size := 64.0) -> Moon:
	var m := Moon.new()
	m.name = "Moon"
	m.direction = dir.normalized()
	m.distance = dist
	m.quad_size = size
	m._build()
	return m

func _build() -> void:
	_view = SubViewport.new()
	_view.size = Vector2i(SIZE, SIZE)
	_view.transparent_bg = true
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	_view.disable_3d = true
	add_child(_view)
	_face = Face.new()
	_face.moon = self
	_face.size = Vector2(SIZE, SIZE)
	_view.add_child(_face)
	_quad = MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(quad_size, quad_size)
	_quad.mesh = qm
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/moon.gdshader")
	var png := "res://assets/models/moon.png"
	if ResourceLoader.exists(png):
		mat.set_shader_parameter("face", load(png))
	else:
		mat.set_shader_parameter("face", _view.get_texture())
	_quad.material_override = mat
	_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_quad.position = direction * distance
	_quad.extra_cull_margin = 1000.0
	add_child(_quad)
	light = DirectionalLight3D.new()
	light.name = "Moonlight"
	light.light_color = P.MOON.lerp(P.COLD, 0.35)
	light.light_energy = 0.6
	light.shadow_enabled = true
	light.directional_shadow_max_distance = 110.0
	light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	light.directional_shadow_split_1 = 0.08
	light.directional_shadow_split_2 = 0.2
	light.directional_shadow_split_3 = 0.5
	light.directional_shadow_fade_start = 0.85
	light.shadow_blur = 1.6
	light.light_specular = 0.3
	add_child(light)
	light.look_at_from_position(direction * 10.0, Vector3.ZERO, Vector3.UP)

func set_grin(g: float) -> void:
	forced = g

func _process(delta: float) -> void:
	_t += delta
	grin_target = forced if forced >= 0.0 else GameState.fuse() / 3.0
	var before := grin
	grin = lerpf(grin, grin_target, minf(1.0, delta * 1.5))
	if absf(grin - before) > 0.002 or grin > 0.85:
		_face.queue_redraw()
		_view.render_target_update_mode = SubViewport.UPDATE_ONCE

# --- the face -------------------------------------------------------------------
func _arc(c: Vector2, r: float, a0: float, a1: float, n := 40) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n + 1:
		var a := lerpf(a0, a1, float(i) / n)
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts

func _draw_face(cv: Control) -> void:
	var col := P.MOON
	var dark := P.NIGHT.darkened(0.4)
	# the crescent: a big circle minus a circle pushed to the right
	var c1 := Vector2(256, 256)
	var r1 := 205.0
	var c2 := Vector2(256 + 118, 256)
	var r2 := 192.0
	var d := c2.x - c1.x
	var a := (r1 * r1 - r2 * r2 + d * d) / (2.0 * d)
	var h := sqrt(maxf(r1 * r1 - a * a, 0.0))
	var top_ang := atan2(-h, a)          # on c1, the upper intersection (y up on screen is negative)
	var bot_ang := atan2(h, a)
	var pts := _arc(c1, r1, bot_ang, top_ang + TAU, 60)     # the long way round, the left side
	var ix := c1.x + a
	var top2 := atan2(-h, ix - c2.x)
	var bot2 := atan2(h, ix - c2.x)
	pts.append_array(_arc(c2, r2, top2 + TAU, bot2, 40))     # the inner edge, top to bottom, round the left
	cv.draw_polygon(pts, [col])
	# the eye: an almond, half shut, the pupil looking down at him
	var eye := Vector2(150, 175)
	var eye_pts := PackedVector2Array()
	for i in 31:
		var t := float(i) / 30.0
		eye_pts.append(eye + Vector2(lerpf(-46, 46, t), -sin(t * PI) * 22.0))
	for i in 31:
		var t := float(i) / 30.0
		eye_pts.append(eye + Vector2(lerpf(46, -46, t), sin(t * PI) * 24.0))
	cv.draw_polygon(eye_pts, [dark])
	cv.draw_circle(eye + Vector2(6, 8), 11.0, col)
	cv.draw_circle(eye + Vector2(8, 10), 5.0, dark)
	var lid := PackedVector2Array()
	for i in 31:
		var t := float(i) / 30.0
		lid.append(eye + Vector2(lerpf(-52, 52, t), -sin(t * PI) * 26.0))
	for i in 31:
		var t := float(i) / 30.0
		lid.append(eye + Vector2(lerpf(52, -52, t), -sin(t * PI) * 9.0 + 2.0))
	cv.draw_polygon(lid, [col])
	cv.draw_polyline(_arc(eye + Vector2(0, 4), 50.0, PI * 1.08, PI * 1.92, 20), dark, 4.0, true)
	# the nose: long, pointed, out over the edge
	cv.draw_polygon(PackedVector2Array([Vector2(92, 232), Vector2(30, 262), Vector2(104, 292), Vector2(122, 262)]), [col])
	cv.draw_polyline(PackedVector2Array([Vector2(96, 236), Vector2(34, 262), Vector2(102, 290)]), dark, 3.0, true)
	# the grin: a lens from the left cheek round to the chin, opening with the fuse
	var thick := lerpf(4.0, 58.0, clampf(grin, 0.0, 1.0))
	var m0 := Vector2(72, 318)
	var m1 := Vector2(254, 434)
	var mouth := PackedVector2Array()
	for i in 41:
		var t := float(i) / 40.0
		var base := m0.lerp(m1, t) + Vector2(0, sin(t * PI) * 34.0)
		mouth.append(base + Vector2(0, -sin(t * PI) * thick * 0.35))
	for i in 41:
		var t := 1.0 - float(i) / 40.0
		var base := m0.lerp(m1, t) + Vector2(0, sin(t * PI) * 34.0)
		mouth.append(base + Vector2(0, sin(t * PI) * thick * 0.65))
	cv.draw_polygon(mouth, [dark])
	cv.draw_polyline(mouth, dark, 3.0, true)
	# the teeth: square, with gaps, once the lips part
	if grin > 0.18:
		var n := 9
		for i in n:
			var t := (i + 0.5) / n
			var base := m0.lerp(m1, t) + Vector2(0, sin(t * PI) * 34.0)
			var tw := (m1.x - m0.x) / n * 0.72
			var th := minf(thick * 0.42, 22.0) * clampf((grin - 0.18) / 0.4, 0.0, 1.0)
			cv.draw_rect(Rect2(base + Vector2(-tw * 0.5, -sin(t * PI) * thick * 0.35 + 1.0), Vector2(tw, th)), col)
			if grin > 0.55:
				var bh := minf(thick * 0.3, 16.0) * clampf((grin - 0.55) / 0.3, 0.0, 1.0)
				cv.draw_rect(Rect2(base + Vector2(-tw * 0.5, sin(t * PI) * thick * 0.65 - bh - 1.0), Vector2(tw, bh)), col)
	# the drool: from the corners, dripping, when the grin is full
	var drool := clampf((grin - 0.8) / 0.2, 0.0, 1.0)
	if drool > 0.0:
		for corner: Vector2 in [Vector2(84, 340), Vector2(246, 450)]:
			var len: float = 90.0 * drool
			cv.draw_polygon(PackedVector2Array([corner + Vector2(-7, 0), corner + Vector2(7, 0), corner + Vector2(2, len), corner + Vector2(-2, len)]), [dark])
			for k in 3:
				var ph := fmod(_t * 0.25 + k * 0.37 + corner.x * 0.01, 1.0)
				var y: float = corner.y + len + ph * 70.0
				cv.draw_circle(Vector2(corner.x + sin(k * 2.0) * 2.0, y), 5.0 * (1.0 - ph * 0.6), Color(dark, 1.0 - ph))
