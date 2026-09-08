## The clock by the door. Stopped at 11:47. The hands are the one thing drawn with care.
extends Crayon

func _draw() -> void:
	var c := size * 0.5
	var r := size.x * 0.4
	var face := circle_pts(c, r, 28, 6, 0.05)
	cut_edge(face, 5.0)
	draw_polygon(face, [P.PAPER_DEEP])
	outline(face, P.INK, 3.0, 6)
	# twelve marks, roughly
	for i in 12:
		var a := TAU * i / 12.0 - PI * 0.5
		var d := Vector2(cos(a), sin(a))
		stroke(c + d * r * 0.8, c + d * r * 0.92, P.INK, 2.0, 20 + i, 0.4)
	# 11:47, exactly. the minute hand on 47; the hour hand nearly on 12.
	var minute := deg_to_rad(47.0 * 6.0 - 90.0)
	var hour := deg_to_rad(11.0 * 30.0 + 47.0 * 0.5 - 90.0)
	draw_line(c, c + Vector2(cos(minute), sin(minute)) * r * 0.82, P.INK, 2.0, true)
	draw_line(c, c + Vector2(cos(hour), sin(hour)) * r * 0.55, P.INK, 3.0, true)
	draw_circle(c, 2.5, P.INK)
	label("11:47", Vector2(c.x - 18, c.y + r + 18), P.INK_SOFT, 12)
