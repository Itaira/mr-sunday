## The cabin, as told. A box, a roof, one window with the lamp on.
## The door is drawn correctly, with a handle, because it's the bedroom door.
extends Crayon

func _draw() -> void:
	var body := PackedVector2Array([Vector2(58, 122), Vector2(200, 122), Vector2(202, 232), Vector2(56, 232)])
	var roof := PackedVector2Array([Vector2(40, 126), Vector2(216, 126), Vector2(128, 52)])
	cut_edge(roof, 7.0)
	cut_edge(body, 7.0)
	draw_polygon(body, [P.PAPER_DEEP])
	hatch(Rect2(60, 124, 140, 106), P.KITCHEN, 9.0, 3)
	outline(body, P.INK, 3.5, 11)
	draw_polygon(roof, [P.GRAPHITE])
	hatch(Rect2(48, 60, 160, 64), P.INK, 7.0, 8)
	outline(roof, P.INK, 3.5, 17)
	# the window, lamp on
	var win := Rect2(72, 150, 28, 26)
	draw_rect(win, P.TALLOW)
	outline(PackedVector2Array([win.position, win.position + Vector2(win.size.x, 0), win.end, win.position + Vector2(0, win.size.y)]), P.INK, 2.5, 23)
	# the door. precise.
	var door := Rect2(118, 152, 34, 80)
	draw_rect(door, P.INK)
	draw_rect(door.grow(-3.0), P.GRAPHITE.darkened(0.3))
	draw_circle(Vector2(door.end.x - 8.0, door.position.y + 44.0), 2.4, P.PAPER)
	# a chimney, because chimneys were mentioned
	stroke(Vector2(172, 96), Vector2(172, 70), P.INK, 5.0, 31, 0.6)
