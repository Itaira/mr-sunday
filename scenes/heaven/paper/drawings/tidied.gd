## Placeholder for the tidy-up overlay: a child's drawing of the thing, clean, pasted over it.
## The proposal (docs/mechanics-proposals.md §3) asks for ONE OF THESE PER TIDY-ABLE OBJECT — the
## bed made, the plates stacked, the jacket folded — so that tidying changes the image. Until those
## are drawn, this stands in for all of them and says so, the way every other placeholder does.
##
## It must never look finished. A tidied cabin that reads as art would hide how much of the verb
## is still unbuilt, and the verb is the thesis: the coping is the crime's aftermath.
extends Crayon

func _draw() -> void:
	var w := size.x
	var h := size.y
	# a torn square of paper, taped on, with a tick on it
	var sheet := PackedVector2Array([
		Vector2(w * 0.12, h * 0.16), Vector2(w * 0.88, h * 0.12),
		Vector2(w * 0.86, h * 0.86), Vector2(w * 0.14, h * 0.88)])
	cut_edge(sheet, 5.0)
	draw_polygon(sheet, [P.PAPER])
	outline(sheet, P.INK_SOFT, 1.5, 9)
	# the tick a child draws when a thing is done
	stroke(Vector2(w * 0.32, h * 0.52), Vector2(w * 0.46, h * 0.68), P.GRAPHITE, 4.0, 11, 1.2)
	stroke(Vector2(w * 0.46, h * 0.68), Vector2(w * 0.72, h * 0.32), P.GRAPHITE, 4.0, 12, 1.4)
	for t in [Rect2(w * 0.06, h * 0.2, w * 0.16, h * 0.06), Rect2(w * 0.78, h * 0.76, w * 0.16, h * 0.06)]:
		draw_rect(t, Color(P.PAPER_DEEP, 0.7))
	label("placeholder", Vector2(w * 0.2, h * 0.92), P.INK_SOFT, 11)
