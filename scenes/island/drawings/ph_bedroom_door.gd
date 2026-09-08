## Placeholder for a photograph: the bedroom door of the house, flash on. Seen only in the squint.
## Until the shoot: flat colour, print grain, tape, and the word placeholder in pencil.
extends Crayon

func _draw() -> void:
	var r := Rect2(6, 4, 116, 250)
	draw_rect(r, P.KITCHEN.darkened(0.25))
	for i in 140:
		var p := Vector2(8 + fmod(i * 41.3, 112.0), 6 + fmod(i * 23.7, 246.0))
		draw_rect(Rect2(p, Vector2(2, 1)), Color(P.PAPER_DEEP, 0.3))
	draw_rect(Rect2(22, 18, 84, 236), P.BROWN_PAPER.darkened(0.2))
	draw_circle(Vector2(96, 136), 4.0, P.INK_SOFT)
	# tape at the corners
	for t in [Rect2(-4, 10, 30, 10), Rect2(102, 240, 30, 10)]:
		draw_rect(t, Color(P.PAPER_DEEP, 0.7))
	label("placeholder", Vector2(20, 130), P.PAPER, 13)
	label("ph_bedroom_door", Vector2(10, 232), Color(P.PAPER, 0.7), 10)
