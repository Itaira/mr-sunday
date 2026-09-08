## The night lamp on its hook. Tallow-coloured, a flat glow with a cut edge, no gradient.
## The first thing he's allowed to take, because nobody offered it.
extends Crayon

func _draw() -> void:
	var w := size.x
	var glow := circle_pts(Vector2(w * 0.5, 74), 34.0, 20, 7, 0.1)
	draw_polygon(glow, [Color(P.TALLOW, 0.35)])
	# the hook
	draw_arc(Vector2(w * 0.5, 14), 7.0, PI, TAU, 10, P.GRAPHITE, 3.0)
	stroke(Vector2(w * 0.5 + 7, 14), Vector2(w * 0.5 + 6, 30), P.GRAPHITE, 3.0, 2, 0.4)
	# the lamp: a cage around a light
	var cage := PackedVector2Array([Vector2(w * 0.5 - 16, 34), Vector2(w * 0.5 + 16, 34), Vector2(w * 0.5 + 20, 96), Vector2(w * 0.5 - 20, 96)])
	cut_edge(cage, 4.0)
	draw_polygon(cage, [P.TALLOW])
	outline(cage, P.INK, 2.5, 5)
	for i in 3:
		stroke(Vector2(w * 0.5 - 10 + i * 10.0, 36), Vector2(w * 0.5 - 12 + i * 12.0, 94), P.INK, 1.5, 10 + i, 0.5)
	draw_rect(Rect2(w * 0.5 - 22, 94, 44, 8), P.GRAPHITE)
	draw_rect(Rect2(w * 0.5 - 18, 26, 36, 8), P.GRAPHITE)
	# the flame: the one thing not drawn wobbly. a still, exact teardrop.
	var flame := PackedVector2Array([Vector2(w * 0.5, 50), Vector2(w * 0.5 + 6, 66), Vector2(w * 0.5, 76), Vector2(w * 0.5 - 6, 66)])
	draw_polygon(flame, [P.PAPER])
