## A pool of light on the ground, painted: a tallow shape with a cut edge. Not a glow. Paper.
extends Crayon

func _draw() -> void:
	var c := size * 0.5
	var outer := circle_pts(c, size.x * 0.46, 22, 4, 0.12)
	var inner := circle_pts(c, size.x * 0.28, 18, 9, 0.15)
	draw_polygon(outer, [Color(P.TALLOW, 0.28)])
	draw_polygon(inner, [Color(P.TALLOW, 0.4)])
