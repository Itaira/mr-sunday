## The door. Drawn correctly, with a handle, no wobble, because it's the bedroom door.
## The front door of the cabin and the locked door inside are the same drawing on purpose.
extends Crayon

func _draw() -> void:
	var frame := Rect2(10, 6, 108, 246)
	var leaf := Rect2(16, 12, 96, 240)
	draw_rect(frame.grow(4.0), P.PAPER)
	draw_rect(frame, P.GRAPHITE)
	draw_rect(leaf, P.PAPER_DEEP.darkened(0.08))
	# two panels, ruled
	for r in [Rect2(28, 26, 72, 86), Rect2(28, 128, 72, 106)]:
		draw_rect(r, P.KITCHEN.darkened(0.15))
		draw_rect(r, P.INK, false, 1.5)
		draw_rect(r.grow(-6.0), P.INK, false, 1.0)
	# the handle, and the keyhole under it
	draw_circle(Vector2(100, 132), 5.0, P.INK)
	draw_circle(Vector2(100, 132), 3.0, P.GRAPHITE.lightened(0.2))
	draw_circle(Vector2(100, 146), 2.0, P.INK)
	draw_rect(Rect2(99, 146, 2, 5), P.INK)
	draw_rect(leaf, P.INK, false, 2.0)
