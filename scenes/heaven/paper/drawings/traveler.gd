## The traveler by the fire. Hooded, sitting, her face turned to the flames and not drawn.
## In her lap, the sandwich from the cabin step, exactly. She hasn't been there.
extends Crayon

func _draw() -> void:
	var w := size.x
	var h := size.y
	var cloak := PackedVector2Array([Vector2(w * 0.2, h * 0.96), Vector2(w * 0.84, h * 0.96), Vector2(w * 0.74, h * 0.5), Vector2(w * 0.56, h * 0.3), Vector2(w * 0.4, h * 0.32), Vector2(w * 0.26, h * 0.56)])
	var hood := circle_pts(Vector2(w * 0.48, h * 0.26), w * 0.17, 22, 8, 0.07)
	cut_edge(cloak, 6.0)
	cut_edge(hood, 6.0)
	draw_polygon(cloak, [P.BROWN_PAPER])
	hatch(Rect2(w * 0.24, h * 0.36, w * 0.56, h * 0.58), Color(P.INK, 0.3), 9.0, 6)
	outline(cloak, P.INK, 3.0, 6)
	draw_polygon(hood, [P.BROWN_PAPER.darkened(0.2)])
	outline(hood, P.INK, 2.5, 8)
	# under the hood: paper. nothing drawn there.
	draw_polygon(circle_pts(Vector2(w * 0.5, h * 0.27), w * 0.1, 16, 9, 0.1), [P.PAPER])
	# hands: five lines each, held out to the fire
	for hand in [Vector2(w * 0.28, h * 0.6), Vector2(w * 0.36, h * 0.66)]:
		for i in 5:
			stroke(hand, hand + Vector2(-12, -6 + i * 3.5), P.INK, 2.0, 30 + i, 0.6)
	# the sandwich in her lap: the precise thing. no wobble.
	var lap := Vector2(w * 0.56, h * 0.72)
	draw_rect(Rect2(lap + Vector2(-16, -4), Vector2(34, 20)), P.PAPER)
	draw_polygon(PackedVector2Array([lap + Vector2(-13, 13), lap + Vector2(0, -1), lap + Vector2(1, 13)]), [P.PAPER_DEEP.darkened(0.05)])
	draw_polygon(PackedVector2Array([lap + Vector2(3, 13), lap + Vector2(4, 0), lap + Vector2(16, 13)]), [P.PAPER_DEEP.darkened(0.05)])
	draw_line(lap + Vector2(-8, 6), lap + Vector2(-2, 6), P.KITCHEN, 2.0, true)
	draw_line(lap + Vector2(6, 6), lap + Vector2(12, 6), P.KITCHEN, 2.0, true)
	draw_polyline(PackedVector2Array([lap + Vector2(-13, 13), lap + Vector2(0, -1), lap + Vector2(1, 13), lap + Vector2(-13, 13)]), P.INK, 1.2, true)
	draw_polyline(PackedVector2Array([lap + Vector2(3, 13), lap + Vector2(4, 0), lap + Vector2(16, 13), lap + Vector2(3, 13)]), P.INK, 1.2, true)
