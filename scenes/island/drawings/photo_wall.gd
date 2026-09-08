## The wall: hundreds of the same photograph of her, pasted over each other, oldest at the
## bottom, edges more burned the deeper you peel. Each is the burned photo, smaller.
## The Polaroids of past loops will be pasted here too, when they exist.
extends Crayon

func _draw() -> void:
	var w := size.x
	var h := size.y
	var rng := RandomNumberGenerator.new()
	rng.seed = 1147
	var count := 60
	for i in count:
		var depth := 1.0 - float(i) / count       # 1 = oldest, at the bottom of the pile
		var pw := w * 0.16
		var ph := h * 0.2
		var p := Vector2(rng.randf_range(0.0, w - pw), rng.randf_range(0.0, h - ph))
		var burn := 0.15 + depth * 0.6
		var pts := PackedVector2Array()
		var corners := [p, p + Vector2(pw, 0), p + Vector2(pw, ph), p + Vector2(0, ph)]
		for k in 4:
			var a: Vector2 = corners[k]
			var b: Vector2 = corners[(k + 1) % 4]
			for s in 5:
				var t := s / 5.0
				var bite := burn * 0.08 * (1.0 + sin(i * 3.0 + s * 7.0 + k))
				pts.append(a.lerp(b, t).lerp(p + Vector2(pw, ph) * 0.5, bite))
		draw_polygon(pts, [P.PHOTOFADE.lightened(0.15).darkened(depth * 0.35)])
		draw_polyline(pts, Color(P.INK, 0.8), 1.5, false)
		# her, small, back half-turned; the face a hole
		var c := p + Vector2(pw * 0.5, ph * 0.3)
		draw_line(c + Vector2(0, ph * 0.12), c + Vector2(-1, ph * 0.56), P.GRAPHITE, 4.0)
		draw_circle(c, pw * 0.13, P.KITCHEN.darkened(0.3))
		draw_circle(c, pw * 0.1, P.INK)
		# tape, sometimes
		if i % 3 == 0:
			draw_rect(Rect2(p + Vector2(pw * 0.3, -3), Vector2(pw * 0.4, 6)), Color(P.PAPER_DEEP, 0.7))
