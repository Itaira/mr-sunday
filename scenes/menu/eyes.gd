## Two eyes. openness 0 = a line, 1 = open with a pupil.
## They live on the menu and on the cover of the site for the same reason.
@tool
extends Control

@export_range(0.0, 1.0) var openness := 0.0:
	set(v):
		openness = v
		queue_redraw()
@export var eye_width := 56.0
@export var gap := 28.0
@export var ink := Color(0.81, 0.83, 0.8)
@export var pupil := Color(0.04, 0.06, 0.05)

func _draw() -> void:
	var h := maxf(2.0, eye_width * 0.55 * openness)
	for i in 2:
		var cx := eye_width * 0.5 + i * (eye_width + gap)
		var cy := size.y * 0.5
		draw_polygon(_ellipse(Vector2(cx, cy), eye_width * 0.5, h * 0.5), [ink])
		if openness > 0.15:
			var r := minf(h, eye_width) * 0.28
			draw_circle(Vector2(cx, cy), r, pupil)
			draw_circle(Vector2(cx, cy), r * 0.6, ink.darkened(0.8))

func _ellipse(c: Vector2, rx: float, ry: float, n := 40) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts
