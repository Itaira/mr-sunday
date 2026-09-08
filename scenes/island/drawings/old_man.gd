## The old man on the cabin floor. Knees up, one eye, a scar where the other was.
## The scar is the precise thing. He's drawn from description, by someone who never saw him,
## which is the joke: he's the one telling.
extends Crayon

func _draw() -> void:
	var w := size.x
	var h := size.y
	var body := PackedVector2Array([Vector2(w * 0.28, h * 0.98), Vector2(w * 0.78, h * 0.98), Vector2(w * 0.74, h * 0.62), Vector2(w * 0.56, h * 0.44), Vector2(w * 0.36, h * 0.46), Vector2(w * 0.24, h * 0.66)])
	var knees := PackedVector2Array([Vector2(w * 0.3, h * 0.98), Vector2(w * 0.62, h * 0.98), Vector2(w * 0.6, h * 0.72), Vector2(w * 0.4, h * 0.7)])
	var head_c := Vector2(w * 0.46, h * 0.3)
	var head := circle_pts(head_c, w * 0.19, 26, 14, 0.06)
	cut_edge(body, 6.0)
	cut_edge(knees, 6.0)
	cut_edge(head, 6.0)
	draw_polygon(body, [P.BROWN_PAPER.darkened(0.15)])
	hatch(Rect2(w * 0.26, h * 0.46, w * 0.5, h * 0.5), Color(P.INK, 0.35), 8.0, 4)
	outline(body, P.INK, 3.0, 4)
	draw_polygon(knees, [P.GRAPHITE])
	outline(knees, P.INK, 3.0, 9)
	# hands: five lines each, on the knees
	for hand in [Vector2(w * 0.38, h * 0.7), Vector2(w * 0.58, h * 0.72)]:
		for i in 5:
			stroke(hand, hand + Vector2(-8 + i * 4.0, 12), P.INK, 2.0, 30 + i, 0.6)
	# the head: too big. thin hair, a beard scribbled.
	draw_polygon(head, [P.PAPER_DEEP])
	outline(head, P.INK, 2.5, 14)
	hatch(Rect2(head_c.x - w * 0.14, head_c.y + h * 0.05, w * 0.28, h * 0.12), Color(P.INK_SOFT, 0.7), 4.0, 21)
	for i in 5:
		stroke(head_c + Vector2(-14 + i * 7.0, -h * 0.17), head_c + Vector2(-16 + i * 7.0, -h * 0.24), P.INK_SOFT, 1.5, 40 + i, 1.0)
	# one eye, crayon. round, open.
	draw_circle(head_c + Vector2(w * 0.07, -h * 0.02), 5.0, P.PAPER)
	draw_circle(head_c + Vector2(w * 0.07, -h * 0.02), 2.4, P.INK)
	# the scar: precise. a closed line, stitched, where the other eye was.
	var s0 := head_c + Vector2(-w * 0.12, -h * 0.06)
	var s1 := head_c + Vector2(-w * 0.03, h * 0.02)
	draw_line(s0, s1, P.RED.darkened(0.35), 1.6, true)
	for i in 4:
		var p := s0.lerp(s1, 0.15 + i * 0.23)
		draw_line(p + Vector2(-3, -3), p + Vector2(3, 3), P.RED.darkened(0.35), 1.2, true)
	# the mouth: closed. nothing in it.
	stroke(head_c + Vector2(-8, h * 0.08), head_c + Vector2(10, h * 0.09), P.INK, 1.8, 51, 0.6)
