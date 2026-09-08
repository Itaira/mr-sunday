## Two eyes, drawn in pencil. openness 0 = a line, 1 = open.
## Closed they are two pencil strokes. Open, the iris is the one thing on the menu
## that isn't a drawing: a photograph (placeholder: a photo-fade tint) inside a pencil lid.
## They live on the menu and on the cover of the site for the same reason.
@tool
extends Control

const P := preload("res://scripts/autoload/palette.gd")

@export_range(0.0, 1.0) var openness := 0.0:
	set(v):
		openness = v
		queue_redraw()
@export var eye_width := 56.0
@export var gap := 28.0

func _draw() -> void:
	var h := eye_width * 0.58 * openness
	for i in 2:
		var cx := eye_width * 0.5 + i * (eye_width + gap)
		var c := Vector2(cx, size.y * 0.5)
		var l := c - Vector2(eye_width * 0.5, 0)
		var r := c + Vector2(eye_width * 0.5, 0)
		if openness < 0.04:
			_stroke(l, r, 3 + i * 5, 1.1)
			continue
		# lids: two bowed strokes, upper and lower
		_lid(l, r, -h * 0.5, 11 + i * 3)
		_lid(l, r, h * 0.5, 17 + i * 3)
		if openness > 0.15:
			var rad := minf(h, eye_width) * 0.27
			# the photograph: no pencil, just a print tint
			draw_circle(c, rad, P.PHOTOFADE.darkened(0.55))
			draw_circle(c, rad * 0.55, P.INK)
			# pencil rim around it, one imperfect pass
			draw_arc(c + Vector2(0.4, 0.3), rad + 0.6, 0.2, TAU - 0.3, 28, P.GRAPHITE, 1.2, true)

func _lid(l: Vector2, r: Vector2, bulge: float, seed_: int) -> void:
	var pts := PackedVector2Array()
	var n := 18
	for k in n + 1:
		var t := float(k) / n
		var y := sin(t * PI) * bulge
		var jit := sin(t * 41.0 + seed_) * 0.5 + cos(t * 73.0 + seed_) * 0.3
		pts.append(l.lerp(r, t) + Vector2(0, y + jit))
	draw_polyline(pts, P.GRAPHITE, 1.5, true)
	draw_polyline(pts, Color(P.GRAPHITE, 0.35), 3.0, true)

func _stroke(a: Vector2, b: Vector2, seed_: int, wobble: float) -> void:
	var pts := PackedVector2Array()
	var n := 14
	for k in n + 1:
		var t := float(k) / n
		var jit := sin(t * 37.0 + seed_) * wobble * 0.6 + cos(t * 91.0 + seed_ * 3) * wobble * 0.4
		pts.append(a.lerp(b, t) + Vector2(0, jit + sin(t * PI) * 0.8))
	draw_polyline(pts, P.GRAPHITE, 1.6, true)
	draw_polyline(pts, Color(P.GRAPHITE, 0.3), 3.2, true)
