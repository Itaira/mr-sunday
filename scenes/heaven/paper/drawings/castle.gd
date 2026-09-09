## The castle, far off, marked HEAVEN. Towers as a child stacks them. Lettered by hand.
extends Crayon

func _draw() -> void:
	var w := size.x
	var h := size.y
	var keep := PackedVector2Array([Vector2(w * 0.2, h), Vector2(w * 0.8, h), Vector2(w * 0.78, h * 0.5), Vector2(w * 0.22, h * 0.5)])
	cut_edge(keep, 7.0)
	draw_polygon(keep, [P.GRAPHITE])
	hatch(Rect2(w * 0.22, h * 0.5, w * 0.56, h * 0.5), Color(P.INK, 0.5), 10.0, 2)
	outline(keep, P.INK, 3.5, 3)
	for tx in [0.14, 0.5, 0.86]:
		var tower := PackedVector2Array([Vector2(w * (tx - 0.09), h), Vector2(w * (tx + 0.09), h), Vector2(w * (tx + 0.08), h * 0.24), Vector2(w * (tx - 0.08), h * 0.24)])
		cut_edge(tower, 7.0)
		draw_polygon(tower, [P.GRAPHITE.darkened(0.1)])
		outline(tower, P.INK, 3.0, 9)
		for k in 3:
			draw_rect(Rect2(w * (tx - 0.08) + k * w * 0.06, h * 0.2, w * 0.03, h * 0.05), P.INK)
	# the sign. it says HEAVEN. it will say less later.
	draw_rect(Rect2(w * 0.3, h * 0.6, w * 0.4, h * 0.12), P.PAPER)
	label("HEAVEN", Vector2(w * 0.33, h * 0.69), P.INK, int(h * 0.09))
