## The moon as the Guide draws it: the same grin, in crayon, by someone who has only heard of it.
extends Crayon

var grin := 1.0

func _draw() -> void:
	var c := size * 0.5
	var r := size.x * 0.36
	# a crescent: the big circle in paper, the bite taken out in the sky's colour is drawn by the
	# station's sheet behind us, so we draw the crescent as its own polygon
	var pts := PackedVector2Array()
	for i in 41:
		var a := lerpf(PI * 0.5, PI * 1.5, float(i) / 40.0)
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	for i in 31:
		var a := lerpf(PI * 1.5, PI * 0.5, float(i) / 30.0)
		pts.append(c + Vector2(r * 0.55, 0) + Vector2(cos(a), sin(a)) * r * 0.82)
	draw_polygon(pts, [P.PAPER])
	hatch(Rect2(c - Vector2(r, r), Vector2(r * 1.2, r * 2.0)), Color(P.TALLOW, 0.45), 7.0, 5)
	outline(pts, P.INK_SOFT, 2.5, 5)
	# the eye, the nose, the grin
	var eye := c + Vector2(-r * 0.45, -r * 0.4)
	stroke(eye + Vector2(-r * 0.16, 0), eye + Vector2(r * 0.16, 0), P.INK, 3.0, 2)
	draw_circle(eye + Vector2(0, r * 0.05), r * 0.05, P.INK)
	stroke(c + Vector2(-r * 0.7, 0), c + Vector2(-r * 1.02, r * 0.1), P.INK, 3.0, 4)
	stroke(c + Vector2(-r * 1.02, r * 0.1), c + Vector2(-r * 0.66, r * 0.22), P.INK, 3.0, 6)
	var m0 := c + Vector2(-r * 0.78, r * 0.36)
	var m1 := c + Vector2(-r * 0.05, r * 0.86)
	var mouth := PackedVector2Array()
	for i in 21:
		var t := float(i) / 20.0
		mouth.append(m0.lerp(m1, t) + Vector2(0, sin(t * PI) * r * 0.16))
	var thick := lerpf(r * 0.035, r * 0.22, grin)
	for i in 21:
		var t := 1.0 - float(i) / 20.0
		mouth.append(m0.lerp(m1, t) + Vector2(0, sin(t * PI) * r * 0.16 + sin(t * PI) * thick))
	draw_polygon(mouth, [P.INK])
	outline(mouth, P.INK, 2.5, 8)
	if grin > 0.2:
		for i in 7:
			var t := (i + 0.5) / 7.0
			var base := m0.lerp(m1, t) + Vector2(0, sin(t * PI) * r * 0.16)
			draw_rect(Rect2(base + Vector2(-r * 0.03, 1), Vector2(r * 0.05, thick * 0.45)), P.PAPER)
