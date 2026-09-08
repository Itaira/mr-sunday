## A second set of footprints, leaving the fire before you arrive. Laid flat on the ground.
extends Crayon

func _draw() -> void:
	var w := size.x
	var h := size.y
	for i in 12:
		var t := i / 12.0
		var p := Vector2(w * 0.85, h * 0.9).lerp(Vector2(w * 0.3, h * 0.08), t)
		var side := 1.0 if i % 2 == 0 else -1.0
		var q := p + Vector2(side * 9.0, 0)
		draw_polygon(circle_pts(q, 6.0, 10, i, 0.15), [Color(P.INK, 0.6)])
		draw_polygon(circle_pts(q + Vector2(0, -9.0), 3.5, 8, i + 3, 0.2), [Color(P.INK, 0.5)])
