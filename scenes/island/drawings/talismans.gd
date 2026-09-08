## A knot of the warding circle: a spoon, a bottle, keys on a string. Kitchen things, set out.
extends Crayon

func _draw() -> void:
	# the bottle
	var bottle := PackedVector2Array([Vector2(30, 120), Vector2(56, 120), Vector2(56, 70), Vector2(50, 60), Vector2(50, 44), Vector2(36, 44), Vector2(36, 60), Vector2(30, 70)])
	cut_edge(bottle, 4.0)
	draw_polygon(bottle, [P.PAPER_DEEP])
	hatch(Rect2(32, 72, 22, 46), Color(P.KITCHEN, 0.6), 6.0, 5)
	outline(bottle, P.INK, 2.2, 5)
	# the spoon, stuck in the ground
	stroke(Vector2(78, 122), Vector2(84, 66), P.GRAPHITE, 4.0, 8, 0.6)
	draw_polygon(circle_pts(Vector2(86, 58), 9.0, 14, 8, 0.08), [P.GRAPHITE])
	# keys on a string, hung from a stick
	stroke(Vector2(96, 124), Vector2(108, 50), P.BROWN_PAPER, 4.0, 12, 0.8)
	stroke(Vector2(108, 52), Vector2(112, 90), P.INK, 1.5, 13, 1.5)
	for i in 3:
		var p := Vector2(112 + i * 2.0, 90 + i * 4.0)
		draw_circle(p, 3.5, P.INK)
		draw_rect(Rect2(p + Vector2(-1, 3), Vector2(2, 8)), P.INK)
	label("no", Vector2(28, 36), P.INK_SOFT, 12)
