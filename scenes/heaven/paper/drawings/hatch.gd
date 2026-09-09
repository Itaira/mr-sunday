## The floor hatch. Open, with a smell coming up. It closes a half-second before the hand arrives.
extends Crayon

var open := true

func _draw() -> void:
	var w := size.x
	var h := size.y
	var frame := PackedVector2Array([Vector2(w * 0.18, h * 0.2), Vector2(w * 0.82, h * 0.2), Vector2(w * 0.82, h * 0.8), Vector2(w * 0.18, h * 0.8)])
	cut_edge(frame, 6.0)
	draw_polygon(frame, [P.GRAPHITE])
	outline(frame, P.INK, 3.0, 3)
	if open:
		# the hole, and the lid standing up on its hinge, and the smell as three lines
		draw_polygon(PackedVector2Array([Vector2(w * 0.22, h * 0.24), Vector2(w * 0.78, h * 0.24), Vector2(w * 0.78, h * 0.76), Vector2(w * 0.22, h * 0.76)]), [P.INK])
		var lid := PackedVector2Array([Vector2(w * 0.18, h * 0.2), Vector2(w * 0.82, h * 0.2), Vector2(w * 0.8, h * 0.06), Vector2(w * 0.2, h * 0.06)])
		draw_polygon(lid, [P.BROWN_PAPER])
		outline(lid, P.INK, 2.5, 8)
		for i in 3:
			stroke(Vector2(w * (0.36 + i * 0.14), h * 0.7), Vector2(w * (0.34 + i * 0.14), h * 0.34), Color(P.INK_SOFT, 0.6), 1.5, 20 + i, 3.0)
	else:
		var lid := PackedVector2Array([Vector2(w * 0.2, h * 0.22), Vector2(w * 0.8, h * 0.22), Vector2(w * 0.8, h * 0.78), Vector2(w * 0.2, h * 0.78)])
		draw_polygon(lid, [P.BROWN_PAPER])
		hatch(Rect2(w * 0.22, h * 0.24, w * 0.56, h * 0.52), Color(P.INK, 0.25), 9.0, 11)
		outline(lid, P.INK, 2.5, 8)
		# the ring handle, precise
		draw_arc(Vector2(w * 0.5, h * 0.5), 9.0, 0.0, TAU, 20, P.INK, 2.0, true)
		draw_circle(Vector2(w * 0.5, h * 0.4), 2.5, P.INK)
