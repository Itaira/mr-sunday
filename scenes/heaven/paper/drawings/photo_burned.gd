## The photograph of her, nailed by the door. The face is burned out; the edges are burned,
## worse every loop. Meant to be a real print, burned for real, and scanned.
extends Crayon

func _draw() -> void:
	var burn := clampf(0.25 + GameState.loops_completed * 0.2, 0.0, 0.9)
	var w := size.x
	var h := size.y
	# the print, with its edges eaten
	var pts := PackedVector2Array()
	var n := 40
	for i in n:
		var t := float(i) / n
		var edge := Vector2.ZERO
		if t < 0.25: edge = Vector2(w * t * 4.0, 0)
		elif t < 0.5: edge = Vector2(w, h * (t - 0.25) * 4.0)
		elif t < 0.75: edge = Vector2(w * (1.0 - (t - 0.5) * 4.0), h)
		else: edge = Vector2(0, h * (1.0 - (t - 0.75) * 4.0))
		var c := Vector2(w, h) * 0.5
		var bite := burn * (0.12 + 0.1 * absf(sin(i * 2.9))) * (1.0 if i % 3 != 0 else 2.2)
		pts.append(edge.lerp(c, bite))
	draw_polygon(pts, [P.PHOTOFADE.lightened(0.15)])
	# the scorch line
	draw_polyline(pts, P.INK, 2.5, true)
	draw_line(pts[pts.size() - 1], pts[0], P.INK, 2.5)
	# her: a figure at a stove, her back half-turned. drawn, because the photo can't be shown yet.
	stroke(Vector2(w * 0.5, h * 0.42), Vector2(w * 0.48, h * 0.86), P.GRAPHITE, 8.0, 3, 0.8)
	stroke(Vector2(w * 0.5, h * 0.55), Vector2(w * 0.3, h * 0.7), P.GRAPHITE, 4.0, 4, 0.8)
	# the face: burned out. a hole, black, with a brown ring.
	var hole := circle_pts(Vector2(w * 0.5, h * 0.3), w * 0.16, 18, 9, 0.2)
	draw_polygon(circle_pts(Vector2(w * 0.5, h * 0.3), w * 0.2, 18, 9, 0.2), [P.KITCHEN.darkened(0.3)])
	draw_polygon(hole, [P.INK])
	# the nail, precise
	draw_circle(Vector2(w * 0.5, h * 0.08), 2.5, P.INK)
	draw_circle(Vector2(w * 0.5, h * 0.08), 1.0, P.PAPER_DEEP)
