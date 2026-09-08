## The Guide from behind, rowing. Drawn from description: a robe, an oversized head, a hat.
## The hat is the one thing drawn with adult precision. It's what his father mentioned.
## Two drawings for the oars, swapped at 12 frames a second. Nothing here is alive.
extends Crayon

const FPS := 12.0
var _t := 0.0

func _process(delta: float) -> void:
	var before := int(_t * FPS)
	_t += delta
	if int(_t * FPS) != before:
		queue_redraw()

func _draw() -> void:
	var frame := int(_t * FPS)
	var pose := (frame / 3) % 2
	var bob := 1.5 if (frame / 4) % 2 == 0 else -1.5
	var o := Vector2(0, bob)

	var hull := PackedVector2Array([o + Vector2(30, 222), o + Vector2(226, 222), o + Vector2(204, 254), o + Vector2(52, 254)])
	var robe := PackedVector2Array([o + Vector2(92, 224), o + Vector2(164, 224), o + Vector2(152, 118), o + Vector2(104, 118)])
	var head_c := o + Vector2(128, 96)
	var head := circle_pts(head_c, 31, 28, 4, 0.05)
	var brim := Rect2(o + Vector2(82, 84), Vector2(92, 9))
	var crown := Rect2(o + Vector2(104, 50), Vector2(48, 36))

	var oar_l_hand := o + Vector2(96, 150)
	var oar_r_hand := o + Vector2(160, 150)
	var oar_l_end := o + (Vector2(6, 214) if pose == 0 else Vector2(14, 178))
	var oar_r_end := o + (Vector2(250, 214) if pose == 0 else Vector2(242, 178))

	# cut edges first, so the paper shows around everything
	cut_edge(hull, 6.0)
	cut_edge(robe, 6.0)
	cut_edge(head, 6.0)
	draw_rect(brim.grow(3.0), P.PAPER)
	draw_rect(crown.grow(3.0), P.PAPER)
	draw_line(oar_l_hand, oar_l_end, P.PAPER, 9.0)
	draw_line(oar_r_hand, oar_r_end, P.PAPER, 9.0)

	# the boat, from the stern
	draw_polygon(hull, [P.GRAPHITE])
	outline(hull, P.INK, 3.0, 2)
	stroke(o + Vector2(56, 236), o + Vector2(200, 236), P.INK, 2.5, 9, 0.8)  # the bench
	# the robe
	draw_polygon(robe, [P.GRAPHITE.darkened(0.12)])
	outline(robe, P.INK, 3.0, 5)
	stroke(o + Vector2(128, 130), o + Vector2(126, 220), P.INK, 2.0, 12, 1.5)  # a fold
	# arms, five lines each would be hands; he has none showing
	stroke(o + Vector2(108, 132), oar_l_hand, P.INK, 4.0, 21, 0.6)
	stroke(o + Vector2(148, 132), oar_r_hand, P.INK, 4.0, 22, 0.6)
	# the oars: the sticks the flat stands on
	draw_line(oar_l_hand, oar_l_end, P.GRAPHITE, 4.0)
	draw_line(oar_r_hand, oar_r_end, P.GRAPHITE, 4.0)
	# the head, too big, no face to draw from the back either
	draw_polygon(head, [P.GRAPHITE])
	outline(head, P.INK, 2.5, 7)
	# the hat: precise. no wobble. the wrong thing.
	draw_rect(brim, P.INK)
	draw_rect(crown, P.INK)
