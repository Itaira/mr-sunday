## The shore: a strip that gives underfoot. A row of small graves, each with a lamp. One is out.
extends Crayon

func _draw() -> void:
	var w := size.x
	var h := size.y
	var top := PackedVector2Array()
	var n := 32
	for i in n + 1:
		var t := float(i) / n
		top.append(Vector2(w * t, h * 0.45 + sin(t * 23.0) * 4.0 + cos(t * 61.0) * 2.5))
	var poly := top.duplicate()
	poly.append(Vector2(w, h))
	poly.append(Vector2(0, h))
	cut_edge(poly, 5.0)
	draw_polygon(poly, [P.PAPER_DEEP])
	hatch(Rect2(0, h * 0.5, w, h * 0.5), Color(P.PHOTOFADE, 0.25), 11.0, 4)
	draw_polyline(top, P.INK_SOFT, 2.5, false)
	# the graves and their lamps
	var count := 9
	for k in count:
		var x := w * (0.08 + 0.84 * k / (count - 1)) + sin(k * 3.1) * 6.0
		var y := h * 0.45 + sin(k * 1.3) * 3.0
		draw_rect(Rect2(x - 4, y - 9, 8, 9), P.GRAPHITE)              # the stone
		draw_line(Vector2(x + 7, y), Vector2(x + 7, y - 14), P.GRAPHITE, 1.5)  # the post
		var lit := k != 5
		draw_circle(Vector2(x + 7, y - 16), 3.2, P.TALLOW if lit else P.INK_SOFT)
