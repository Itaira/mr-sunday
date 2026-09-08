## The bag. This is meant to be a photograph of a real bag, cut out and taped down.
## Until the shoot: brown paper, a zip, and the word placeholder in pencil.
extends Crayon

func _draw() -> void:
	var body := PackedVector2Array([Vector2(14, 44), Vector2(146, 44), Vector2(150, 118), Vector2(10, 118)])
	cut_edge(body, 5.0)
	draw_polygon(body, [P.BROWN_PAPER])
	# grain, so it reads as a print and not a fill
	for i in 60:
		var p := Vector2(12 + fmod(i * 37.3, 136.0), 46 + fmod(i * 19.7, 70.0))
		draw_rect(Rect2(p, Vector2(2, 1)), Color(P.KITCHEN, 0.35))
	# the strap
	draw_arc(Vector2(80, 44), 34.0, PI, TAU, 24, P.GRAPHITE, 4.0)
	# the zip: dashes
	var x := 22.0
	while x < 138.0:
		draw_line(Vector2(x, 62), Vector2(x + 4, 62), P.INK, 2.0)
		x += 8.0
	draw_line(Vector2(20, 60), Vector2(140, 60), Color(P.INK, 0.6), 1.0)
	label("placeholder", Vector2(52, 100), P.INK_SOFT, 13)
