## Among the talismans: a hat exactly like the Guide's, on a stake, nailed through the crown.
## The hat is precise, like his. The nail is the most careful line in the yard.
extends Crayon

func _draw() -> void:
	var stake := PackedVector2Array([Vector2(60, 128), Vector2(68, 128), Vector2(66, 62), Vector2(62, 62)])
	cut_edge(stake, 5.0)
	draw_polygon(stake, [P.BROWN_PAPER])
	outline(stake, P.INK, 2.5, 4)
	var brim := Rect2(22, 60, 84, 8)
	var crown := Rect2(42, 30, 44, 32)
	draw_rect(brim.grow(3.0), P.PAPER)
	draw_rect(crown.grow(3.0), P.PAPER)
	draw_rect(brim, P.INK)
	draw_rect(crown, P.INK)
	# the nail. through the crown, into the stake.
	draw_line(Vector2(64, 22), Vector2(64, 74), P.GRAPHITE.lightened(0.3), 2.0, true)
	draw_rect(Rect2(60, 20, 8, 3), P.GRAPHITE.lightened(0.3))
