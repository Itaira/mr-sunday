## A sandwich on the step. Untouched. Cut in two, on a square of paper. Somebody's.
extends Crayon

func _draw() -> void:
	var napkin := PackedVector2Array([Vector2(12, 40), Vector2(116, 36), Vector2(120, 88), Vector2(10, 90)])
	cut_edge(napkin, 4.0)
	draw_polygon(napkin, [P.PAPER])
	for tri in [PackedVector2Array([Vector2(24, 80), Vector2(64, 44), Vector2(66, 80)]), PackedVector2Array([Vector2(70, 80), Vector2(72, 46), Vector2(108, 82)])]:
		draw_polygon(tri, [P.PAPER_DEEP.darkened(0.05)])
		outline(tri, P.INK, 2.2, 7)
		# the filling: a line of mustard. the exact colour of the kitchen.
		draw_line(tri[0].lerp(tri[1], 0.5) + Vector2(4, 0), tri[2].lerp(tri[1], 0.5) + Vector2(-2, 0), P.KITCHEN, 3.0)
