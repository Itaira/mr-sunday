## A tree, as told. The bark is on the inside, so the outside is pale and smooth.
extends Crayon

var _seed := 1

func _ready() -> void:
	_seed = (int(position.x * 7.0) + int(Time.get_ticks_usec() / 1000)) % 97

func _draw() -> void:
	var w := size.x
	var h := size.y
	var trunk := PackedVector2Array([Vector2(w * 0.42, h), Vector2(w * 0.58, h), Vector2(w * 0.55, h * 0.42), Vector2(w * 0.45, h * 0.42)])
	var canopy := circle_pts(Vector2(w * 0.5, h * 0.3), w * 0.42, 22, _seed, 0.16)
	cut_edge(canopy, 6.0)
	cut_edge(trunk, 6.0)
	draw_polygon(trunk, [P.PAPER_DEEP])
	outline(trunk, P.INK, 2.5, _seed + 2)
	draw_polygon(canopy, [P.GRAPHITE])
	hatch(Rect2(w * 0.1, h * 0.0, w * 0.8, h * 0.6), Color(P.INK, 0.5), 8.0, _seed)
	outline(canopy, P.INK, 2.5, _seed + 5)
	# one fingernail, where the bark was cut
	draw_arc(Vector2(w * 0.5, h * 0.7), 4.0, 0.0, PI, 10, P.PHOTOFADE.darkened(0.2), 2.0)
	# every third tree has something hung in it, on a string, at a child's height
	if _seed % 3 == 0:
		var top := Vector2(w * 0.72, h * 0.42)
		var end := top + Vector2(2, h * 0.16)
		stroke(top, end, P.INK, 1.5, _seed + 9, 1.5)
		match _seed % 2:
			0:  # a shoe. small.
				var shoe := PackedVector2Array([end + Vector2(-6, 0), end + Vector2(6, 0), end + Vector2(9, 8), end + Vector2(-8, 8)])
				cut_edge(shoe, 3.0)
				draw_polygon(shoe, [P.GRAPHITE])
				outline(shoe, P.INK, 1.5, _seed + 3)
			1:  # a bottle, with a paper in it
				var bottle := PackedVector2Array([end + Vector2(-4, 0), end + Vector2(4, 0), end + Vector2(5, 14), end + Vector2(-5, 14)])
				cut_edge(bottle, 3.0)
				draw_polygon(bottle, [P.PAPER_DEEP])
				outline(bottle, P.INK, 1.5, _seed + 5)
				draw_rect(Rect2(end + Vector2(-2, 5), Vector2(4, 6)), P.PAPER)
