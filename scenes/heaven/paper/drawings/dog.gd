## The dog. Theirs, once. Half a skull, and the living half is a puppy's face on an old dog's body.
## The skull half is drawn with adult precision. That's the wrong thing.
## Its tail wags in two drawings at 12 frames a second, because it remembers.
extends Crayon

const FPS := 12.0
var _t := 0.0

func _process(delta: float) -> void:
	var before := int(_t * FPS)
	_t += delta
	if int(_t * FPS) != before:
		queue_redraw()

func _draw() -> void:
	var frame := int(_t * FPS)
	var wag := (frame / 4) % 2
	# body: an old dog's, low and long
	var body := circle_pts(Vector2(70, 58), 26, 22, 9, 0.12)
	for i in body.size():
		body[i] = Vector2(70 + (body[i].x - 70) * 1.5, body[i].y)
	cut_edge(body, 5.0)
	draw_polygon(body, [P.GRAPHITE])
	outline(body, P.INK, 2.5, 3)
	# legs: four lines, tired
	for i in 4:
		var x := 44.0 + i * 16.0
		stroke(Vector2(x, 76), Vector2(x + 2.0, 92), P.INK, 3.0, 20 + i, 0.6)
	# tail
	var tail_end := Vector2(112, 34) if wag == 0 else Vector2(116, 46)
	stroke(Vector2(104, 52), tail_end, P.INK, 3.0, 31, 1.0)
	# the head: two halves
	var hc := Vector2(30, 48)
	# right half: the puppy. crayon. one round eye, a floppy ear.
	draw_polygon(circle_pts(hc, 17, 20, 12, 0.08), [P.GRAPHITE])
	outline(circle_pts(hc, 17, 20, 12, 0.08), P.INK, 2.2, 13)
	draw_circle(hc + Vector2(8, -3), 3.0, P.PAPER)
	draw_circle(hc + Vector2(8, -3), 1.4, P.INK)
	stroke(hc + Vector2(14, -12), hc + Vector2(24, 2), P.INK, 4.0, 17, 0.8)   # the ear
	# left half: the skull. precise. no wobble.
	var skull := PackedVector2Array([hc + Vector2(-17, -12), hc + Vector2(0, -17), hc + Vector2(0, 14), hc + Vector2(-10, 14), hc + Vector2(-17, 4)])
	draw_polygon(skull, [P.PAPER])
	draw_polyline(skull, P.INK, 1.4, true)
	draw_line(skull[0], skull[1], P.INK, 1.4)
	draw_circle(hc + Vector2(-9, -3), 4.0, P.INK)          # the socket
	draw_line(hc + Vector2(-14, 8), hc + Vector2(-2, 8), P.INK, 1.2)   # the jaw line
	for i in 3:
		draw_line(hc + Vector2(-12 + i * 4, 8), hc + Vector2(-12 + i * 4, 12), P.INK, 1.0)  # teeth
