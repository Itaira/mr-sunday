## Crayon — helpers for drawings made from description. Every drawing script extends this.
## Lines wobble deterministically; nothing is anti-aliased into softness; edges are cut paper.
class_name Crayon
extends Control

const P := preload("res://scripts/autoload/palette.gd")
const HAND := preload("res://assets/fonts/Schoolbell-Regular.ttf")

func stroke(a: Vector2, b: Vector2, col: Color, width := 3.0, seed_ := 1, wobble := 1.2) -> void:
	var pts := PackedVector2Array()
	var n := 12
	var nrm := Vector2(-(b - a).y, (b - a).x).normalized()
	for i in n + 1:
		var t := float(i) / n
		var j := sin(t * 29.0 + seed_) * wobble + cos(t * 67.0 + seed_ * 2) * wobble * 0.5
		pts.append(a.lerp(b, t) + nrm * (j + sin(t * PI) * wobble * 0.8))
	draw_polyline(pts, col, width, false)
	draw_polyline(pts, Color(col, 0.35), width * 1.9, false)

func outline(poly: PackedVector2Array, col: Color, width := 3.0, seed_ := 1) -> void:
	for i in poly.size():
		stroke(poly[i], poly[(i + 1) % poly.size()], col, width, seed_ + i)

func cut_edge(poly: PackedVector2Array, width := 4.0) -> void:
	## the paper the thing was cut from shows around it
	var closed := poly.duplicate()
	closed.append(poly[0])
	draw_polyline(closed, P.PAPER, width, false)

func hatch(rect: Rect2, col: Color, spacing := 6.0, seed_ := 3) -> void:
	## crayon fill: diagonal scribble, never even
	var x := rect.position.x - rect.size.y
	var k := 0
	while x < rect.end.x:
		var a := Vector2(x, rect.end.y)
		var b := Vector2(x + rect.size.y, rect.position.y)
		a.x = clampf(a.x, rect.position.x, rect.end.x)
		b.x = clampf(b.x, rect.position.x, rect.end.x)
		stroke(a, b, Color(col, 0.75), 2.2, seed_ + k, 0.8)
		x += spacing + sin(float(k) * 1.7 + seed_) * spacing * 0.35
		k += 1

func label(text: String, at: Vector2, col: Color, size := 14) -> void:
	draw_string(HAND, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

func circle_pts(c: Vector2, r: float, n := 24, seed_ := 5, wobble := 0.06) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		var rr := r * (1.0 + sin(a * 3.0 + seed_) * wobble + cos(a * 7.0 + seed_) * wobble * 0.5)
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	return pts
