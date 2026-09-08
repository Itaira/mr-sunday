## Pencil — draws a hand-drawn line under a target control (the hover state of a button).
## The wobble is deterministic so the line doesn't crawl between frames.
extends Control

const P := preload("res://scripts/autoload/palette.gd")

var target: Control = null:
	set(v):
		target = v
		queue_redraw()

func _draw() -> void:
	if target == null or not is_instance_valid(target):
		return
	var r := target.get_global_rect()
	var w := r.size.x
	if target is Button:
		var b := target as Button
		var f := b.get_theme_font("font")
		var fs := b.get_theme_font_size("font_size")
		w = f.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var origin := r.position - global_position
	var y := origin.y + r.size.y - 5.0
	draw_pencil_line(Vector2(origin.x - 2.0, y), Vector2(origin.x + w + 3.0, y + 1.0), P.GRAPHITE)

static func pencil_points(a: Vector2, b: Vector2, seed_: int = 7, wobble := 0.9, segments := 14) -> PackedVector2Array:
	## A straight line as a hand would draw it: slight bow, a little jitter, deterministic.
	var pts := PackedVector2Array()
	var n := Vector2(-(b - a).y, (b - a).x).normalized()
	for i in segments + 1:
		var t := float(i) / segments
		var bow := sin(t * PI) * wobble * 1.4
		var jit := sin(t * 37.0 + seed_) * wobble * 0.5 + cos(t * 91.0 + seed_ * 3) * wobble * 0.35
		pts.append(a.lerp(b, t) + n * (bow + jit))
	return pts

func draw_pencil_line(a: Vector2, b: Vector2, col: Color) -> void:
	draw_polyline(pencil_points(a, b, 7), col, 1.6, true)
	# a second, lighter pass a hair off: pressure
	draw_polyline(pencil_points(a + Vector2(0.4, 0.8), b + Vector2(-0.6, 0.4), 13, 0.7), Color(col, 0.45), 1.0, true)
