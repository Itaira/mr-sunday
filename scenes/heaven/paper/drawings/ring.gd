## The warding circle, scratched into the ground around the cabin. Laid flat.
## Bigger every visit. He's not keeping something out.
extends Crayon

var radius_px := 200.0
var visits := 1

func _draw() -> void:
	var c := size * 0.5
	var pts := circle_pts(c, radius_px, 64, 3 + visits, 0.03)
	draw_polyline(pts, Color(P.INK, 0.7), 5.0, false)
	draw_line(pts[pts.size() - 1], pts[0], Color(P.INK, 0.7), 5.0)
	draw_polyline(circle_pts(c, radius_px - 7.0, 64, 9 + visits, 0.04), Color(P.INK, 0.35), 3.0, false)
	# small things set along it, a hand's width apart
	var n := 18 + visits * 6
	for i in n:
		var a := TAU * i / n + visits * 0.3
		var p := c + Vector2(cos(a), sin(a)) * (radius_px + sin(i * 2.1) * 6.0)
		match i % 4:
			0: draw_rect(Rect2(p - Vector2(3, 5), Vector2(6, 10)), P.GRAPHITE)
			1: draw_circle(p, 4.0, P.INK)
			2: stroke(p + Vector2(-6, 0), p + Vector2(6, 0), P.INK, 2.5, i, 0.5)
			3: draw_polygon(circle_pts(p, 4.0, 8, i, 0.2), [P.PAPER_DEEP])
