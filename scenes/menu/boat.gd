## A boat, far off, rowing toward the camera. Placeholder silhouette until there's art.
@tool
extends Control

@export var progress := 0.0:   # 0 = a speck on the horizon, 1 = it's here
	set(v):
		progress = v
		queue_redraw()

func _draw() -> void:
	if progress <= 0.0:
		return
	var s := lerpf(0.35, 4.5, progress)
	var c := Vector2(size.x * 0.5, size.y * 0.62 + progress * 40.0)
	var col := Color(0.18, 0.21, 0.2).lerp(Color(0.11, 0.13, 0.12), progress)
	# hull
	draw_polygon(PackedVector2Array([
		c + Vector2(-22, 0) * s, c + Vector2(22, 0) * s, c + Vector2(14, 8) * s, c + Vector2(-14, 8) * s
	]), [col])
	# the robed man, standing
	draw_polygon(PackedVector2Array([
		c + Vector2(-4, 0) * s, c + Vector2(4, 0) * s, c + Vector2(3, -18) * s, c + Vector2(-3, -18) * s
	]), [col.darkened(0.2)])
	# oars
	draw_line(c + Vector2(-8, -6) * s, c + Vector2(-34, 4) * s, col, 1.5 * s)
	draw_line(c + Vector2(8, -6) * s, c + Vector2(34, 4) * s, col, 1.5 * s)
