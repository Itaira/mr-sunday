## Bread, on a cloth by the fire. Offered. Which is the whole problem with it.
extends Crayon

func _draw() -> void:
	var cloth := PackedVector2Array([Vector2(8, 60), Vector2(118, 56), Vector2(124, 90), Vector2(4, 92)])
	cut_edge(cloth, 4.0)
	draw_polygon(cloth, [P.PAPER])
	hatch(Rect2(10, 60, 108, 30), Color(P.PHOTOFADE, 0.3), 8.0, 3)
	var loaf := PackedVector2Array([Vector2(26, 74), Vector2(100, 72), Vector2(102, 58), Vector2(86, 42), Vector2(42, 42), Vector2(26, 58)])
	cut_edge(loaf, 4.0)
	draw_polygon(loaf, [P.KITCHEN.lightened(0.15)])
	outline(loaf, P.INK, 2.5, 5)
	for i in 3:
		stroke(Vector2(44 + i * 16.0, 46), Vector2(52 + i * 16.0, 56), P.INK, 2.0, 10 + i, 0.6)
