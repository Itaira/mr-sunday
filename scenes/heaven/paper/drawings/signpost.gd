## The sign at the fork. Two arms. One says cabin. The other says nothing.
extends Crayon

func _draw() -> void:
	var post := PackedVector2Array([Vector2(90, 256), Vector2(104, 256), Vector2(102, 60), Vector2(92, 60)])
	var right := PackedVector2Array([Vector2(98, 74), Vector2(178, 74), Vector2(190, 86), Vector2(178, 98), Vector2(98, 98)])
	var left := PackedVector2Array([Vector2(96, 112), Vector2(18, 112), Vector2(6, 124), Vector2(18, 136), Vector2(96, 136)])
	cut_edge(post, 5.0)
	cut_edge(right, 5.0)
	cut_edge(left, 5.0)
	draw_polygon(post, [P.BROWN_PAPER])
	outline(post, P.INK, 2.5, 4)
	draw_polygon(right, [P.PAPER_DEEP])
	outline(right, P.INK, 2.5, 8)
	draw_polygon(left, [P.PAPER_DEEP])
	outline(left, P.INK, 2.5, 12)
	label("cabin", Vector2(110, 92), P.INK, 18)
	# the left arm says nothing. someone rubbed it out.
	hatch(Rect2(24, 116, 64, 16), Color(P.INK_SOFT, 0.35), 5.0, 21)
