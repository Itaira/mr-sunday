## The path, drawn on the ground and laid flat. It forks. Both arms go the same place.
extends Crayon

func _draw() -> void:
	var w := size.x
	var h := size.y
	var col := P.KITCHEN.darkened(0.25)
	# the stem, from the bottom (near the camera) to the middle
	var stem := PackedVector2Array([Vector2(w * 0.44, h), Vector2(w * 0.56, h), Vector2(w * 0.54, h * 0.55), Vector2(w * 0.46, h * 0.55)])
	var right := PackedVector2Array([Vector2(w * 0.46, h * 0.57), Vector2(w * 0.54, h * 0.55), Vector2(w * 0.92, h * 0.16), Vector2(w * 0.86, h * 0.10)])
	var left := PackedVector2Array([Vector2(w * 0.46, h * 0.55), Vector2(w * 0.54, h * 0.57), Vector2(w * 0.22, h * 0.04), Vector2(w * 0.14, h * 0.10)])
	for poly in [stem, right, left]:
		draw_polygon(poly, [Color(col, 0.55)])
		outline(poly, Color(P.INK, 0.35), 1.5, 6)
	# a second set of footprints leaves before you arrive
	for i in 7:
		var t := i / 7.0
		var p := Vector2(w * 0.5, h * 0.56).lerp(Vector2(w * 0.88, h * 0.14), t) + Vector2(sin(i * 2.0) * 6.0, 0)
		draw_circle(p, 3.0, Color(P.INK, 0.5))
