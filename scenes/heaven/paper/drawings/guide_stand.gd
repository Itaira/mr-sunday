## The Guide, standing, from the front. A robe, a head too big with nothing on it, the hat.
## The hat is the precise thing. He shifts his weight in two drawings at 12 frames a second.
extends Crayon

func _process(_delta: float) -> void:
	if Step.paper_ticked:
		queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	# two drawings, each held half a second, and they are genuinely different drawings: the hem
	# swings, the shoulders drop, one arm hangs lower. Shifting the same figure up and down by a
	# pixel and a half is a wobble; replacement animation is what reads as a hand.
	var pose := Step.held(6) % 2
	var o := Vector2(0.0, 1.5 if pose == 0 else -1.5)
	var hem := 0.0 if pose == 0 else w * 0.035
	var drop := 0.0 if pose == 0 else h * 0.012
	var robe := PackedVector2Array([o + Vector2(w * 0.3 - hem, h * 0.98), o + Vector2(w * 0.7 - hem, h * 0.98), o + Vector2(w * 0.64, h * 0.4 + drop), o + Vector2(w * 0.36, h * 0.4 + drop)])
	var head_c := o + Vector2(w * 0.5, h * 0.28 + drop)
	var head := circle_pts(head_c, w * 0.15, 26, 4, 0.05)
	var brim := Rect2(o + Vector2(w * 0.28, h * 0.18), Vector2(w * 0.44, h * 0.03))
	var crown := Rect2(o + Vector2(w * 0.38, h * 0.07), Vector2(w * 0.24, h * 0.115))
	cut_edge(robe, 6.0)
	cut_edge(head, 6.0)
	draw_rect(brim.grow(3.0), P.PAPER)
	draw_rect(crown.grow(3.0), P.PAPER)
	draw_polygon(robe, [P.GRAPHITE.darkened(0.12)])
	outline(robe, P.INK, 3.0, 5)
	stroke(o + Vector2(w * 0.5, h * 0.44), o + Vector2(w * 0.49, h * 0.96), P.INK, 2.0, 12, 1.5)
	# arms. no hands showing.
	stroke(o + Vector2(w * 0.38, h * 0.46 + drop), o + Vector2(w * 0.24 - hem * 0.6, h * 0.70 + drop * 2.0), P.INK, 4.0, 21, 0.6)
	stroke(o + Vector2(w * 0.62, h * 0.46 + drop), o + Vector2(w * 0.76 + hem * 0.4, h * 0.73 - drop), P.INK, 4.0, 22, 0.6)
	# the head. nothing on it. he has never looked at anything.
	draw_polygon(head, [P.GRAPHITE])
	outline(head, P.INK, 2.5, 7)
	draw_rect(brim, P.INK)
	draw_rect(crown, P.INK)
