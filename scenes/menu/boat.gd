## A boat, far off, rowing toward the camera. A paper flat on a stick: graphite silhouette,
## a paper cut edge, a shadow that falls down-screen whatever the moon says.
## Rows at 12 frames a second, in steps, because nothing on the island is alive.
@tool
extends Control

const P := preload("res://scripts/autoload/palette.gd")
const FPS := 12.0

@export var progress := 0.0:   # 0 = a speck on the horizon, 1 = it's here
	set(v):
		progress = v
		queue_redraw()

var _t := 0.0

func _process(delta: float) -> void:
	if progress <= 0.0:
		return
	var before := int(_t * FPS)
	_t += delta
	if int(_t * FPS) != before:
		queue_redraw()

func _draw() -> void:
	if progress <= 0.0:
		return
	var s := lerpf(0.35, 4.5, progress)
	var c := Vector2(size.x * 0.5, size.y * 0.62 + progress * 40.0)
	var frame := int(_t * FPS)
	var stroke := (frame / 3) % 2   # the oars: two drawings, swapped every quarter second
	var bob := 1.0 if (frame / 4) % 2 == 0 else -1.0
	c += Vector2(0, bob * s * 0.6)

	var hull := PackedVector2Array([
		c + Vector2(-22, 0) * s, c + Vector2(22, 0) * s, c + Vector2(14, 8) * s, c + Vector2(-14, 8) * s])
	var man := PackedVector2Array([
		c + Vector2(-4, 0) * s, c + Vector2(4, 0) * s, c + Vector2(3, -18) * s, c + Vector2(-3, -18) * s])
	var hat := PackedVector2Array([
		c + Vector2(-6, -18) * s, c + Vector2(6, -18) * s, c + Vector2(6, -20) * s, c + Vector2(3, -20) * s,
		c + Vector2(3, -26) * s, c + Vector2(-3, -26) * s, c + Vector2(-3, -20) * s, c + Vector2(-6, -20) * s])
	var oar_l_a := c + Vector2(-8, -6) * s
	var oar_r_a := c + Vector2(8, -6) * s
	var oar_l_b := c + (Vector2(-34, 4) if stroke == 0 else Vector2(-30, -2)) * s
	var oar_r_b := c + (Vector2(34, 4) if stroke == 0 else Vector2(30, -2)) * s

	# the shadow: same flat, pushed down-screen, toward floor 7
	var sh := Vector2(0, 7.0 * s)
	var shadow := Color(P.GRAPHITE, 0.22)
	draw_polygon(_offset(hull, sh), [shadow])
	draw_polygon(_offset(man, sh), [shadow])
	draw_polygon(_offset(hat, sh), [shadow])

	# the stick the flat stands on
	draw_line(c + Vector2(0, 8) * s, Vector2(c.x, size.y + 4.0), P.GRAPHITE, maxf(1.0, 1.2 * s))

	# the cut edge: the paper it was cut from shows around the silhouette
	var edge := maxf(1.5, 1.2 * s)
	draw_polyline(_closed(_grow(hull, edge)), P.PAPER, edge * 2.0, false)
	draw_polyline(_closed(_grow(man, edge)), P.PAPER, edge * 2.0, false)
	draw_polyline(_closed(_grow(hat, edge)), P.PAPER, edge * 2.0, false)

	# the silhouette
	draw_polygon(hull, [P.GRAPHITE])
	draw_polygon(man, [P.GRAPHITE.darkened(0.2)])
	draw_polygon(hat, [P.GRAPHITE.darkened(0.3)])
	draw_line(oar_l_a, oar_l_b, P.GRAPHITE, maxf(1.0, 1.5 * s))
	draw_line(oar_r_a, oar_r_b, P.GRAPHITE, maxf(1.0, 1.5 * s))

func _offset(pts: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(p + by)
	return out

func _grow(pts: PackedVector2Array, by: float) -> PackedVector2Array:
	var centre := Vector2.ZERO
	for p in pts:
		centre += p
	centre /= pts.size()
	var out := PackedVector2Array()
	for p in pts:
		out.append(p + (p - centre).normalized() * by)
	return out

func _closed(pts: PackedVector2Array) -> PackedVector2Array:
	var out := pts.duplicate()
	out.append(pts[0])
	return out
