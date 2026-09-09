## The cabin from its own step. A hut the first time; a storey more each time he lies.
## The window is lit while the lamp is on its hook. The doorway is dark; the door is its own flat.
extends Crayon

func _draw() -> void:
	var storeys := clampi(maxi(1, int(GameState.chronicle.get("cabin_storeys", 1))), 1, 3)
	var top := 250.0 - (storeys - 1) * 110.0
	var body := PackedVector2Array([Vector2(62, top), Vector2(450, top), Vector2(454, 470), Vector2(58, 470)])
	var roof := PackedVector2Array([Vector2(36, top + 6), Vector2(476, top + 6), Vector2(256, top - 120)])
	var step := PackedVector2Array([Vector2(196, 466), Vector2(318, 466), Vector2(322, 492), Vector2(192, 492)])
	cut_edge(roof, 9.0)
	cut_edge(body, 9.0)
	cut_edge(step, 6.0)
	draw_polygon(body, [P.PAPER_DEEP])
	hatch(Rect2(64, top + 4, 386, 464 - top), P.KITCHEN, 12.0, 3)
	# the storeys he didn't see the first time: a line between them, and one more window each
	for s in range(1, storeys):
		var y := 250.0 - (s - 1) * 110.0
		stroke(Vector2(64, y), Vector2(450, y), P.INK, 3.0, 40 + s, 1.5)
		var w := Rect2(330, y - 80, 52, 46)
		draw_rect(w, P.INK)
		outline(PackedVector2Array([w.position, w.position + Vector2(w.size.x, 0), w.end, w.position + Vector2(0, w.size.y)]), P.INK, 2.5, 50 + s)
	outline(body, P.INK, 4.0, 11)
	draw_polygon(roof, [P.GRAPHITE])
	hatch(Rect2(44, top - 112, 424, 116), P.INK, 9.0, 8)
	outline(roof, P.INK, 4.0, 17)
	stroke(Vector2(380, top - 40), Vector2(380, top - 96), P.INK, 8.0, 31, 0.6)  # the chimney
	# the window: lit while the lamp is on its hook
	var win := Rect2(108, 300, 62, 54)
	draw_rect(win, P.INK if GameState.has_item("lamp") else P.TALLOW)
	outline(PackedVector2Array([win.position, win.position + Vector2(win.size.x, 0), win.end, win.position + Vector2(0, win.size.y)]), P.INK, 3.0, 23)
	stroke(Vector2(139, 302), Vector2(139, 352), P.INK, 2.0, 24, 0.5)
	# the doorway is a hole in the paper: the door stands in it, and the room shows through when it's open.
	draw_rect(Rect2(222, 326, 68, 142), Color(0, 0, 0, 0), true)
	# the step, and the nail holes by the door where things are hung
	draw_polygon(step, [P.GRAPHITE])
	outline(step, P.INK, 3.0, 29)
	for i in 3:
		draw_circle(Vector2(180 + i * 4.0, 340 + i * 26.0), 1.6, P.INK)
