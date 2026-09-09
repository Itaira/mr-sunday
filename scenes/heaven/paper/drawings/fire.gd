## The traveler's fire. Three drawings of flame, swapped at 12 frames a second. Paper only.
## It's the only warm thing on the island, and it's drawn by someone who's never felt one.
extends Crayon

const FPS := 12.0
var _t := 0.0

func _process(delta: float) -> void:
	var before := int(_t * FPS)
	_t += delta
	if int(_t * FPS) != before:
		queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	var frame := (int(_t * FPS) / 2) % 3
	# the logs
	stroke(Vector2(w * 0.2, h * 0.9), Vector2(w * 0.8, h * 0.82), P.GRAPHITE, 7.0, 3, 0.6)
	stroke(Vector2(w * 0.25, h * 0.78), Vector2(w * 0.78, h * 0.92), P.GRAPHITE, 7.0, 4, 0.6)
	# the flames: three tongues, each a cut shape, a different drawing per frame
	var tips := [[0.5, 0.12], [0.44, 0.2], [0.56, 0.16]]
	var tip: Array = tips[frame]
	var outer := PackedVector2Array([Vector2(w * 0.28, h * 0.84), Vector2(w * 0.36, h * 0.5), Vector2(w * tip[0], h * tip[1]), Vector2(w * 0.66, h * 0.46), Vector2(w * 0.74, h * 0.84)])
	var inner := PackedVector2Array([Vector2(w * 0.38, h * 0.84), Vector2(w * 0.42, h * 0.6), Vector2(w * (tip[0] + 0.02), h * (tip[1] + 0.3)), Vector2(w * 0.6, h * 0.62), Vector2(w * 0.64, h * 0.84)])
	cut_edge(outer, 5.0)
	draw_polygon(outer, [P.KITCHEN])
	draw_polygon(inner, [P.TALLOW])
	outline(outer, P.INK, 2.5, 7 + frame)
	draw_polygon(PackedVector2Array([Vector2(w * 0.46, h * 0.84), Vector2(w * 0.5, h * 0.7), Vector2(w * 0.55, h * 0.84)]), [P.PAPER])
