## The photograph the Guide takes when he closes his eyes to end a loop.
##
## He has no eyes, so it is a photograph of whatever he was TOLD: how many things were in the bag,
## how hungry he was, how many lies. The facts are drawn as marks, never written as numbers — the
## player is not shown data, only a record they can count if they choose to.
##
## Set `facts` (a dictionary from GameState.photographs()) and `depth` (0 = this loop's, higher =
## older and further under) before it draws. The deeper it is, the more burned the edges.
extends Crayon

var facts: Dictionary = {}
var depth := 0

func _draw() -> void:
	var w := size.x
	var h := size.y
	var burn := clampf(depth * 0.16, 0.0, 0.72)
	# the print: a white border with the image inside it, the way a Polaroid is
	var card := PackedVector2Array([Vector2(4, 4), Vector2(w - 4, 4), Vector2(w - 4, h - 4), Vector2(4, h - 4)])
	cut_edge(card, 3.0)
	draw_polygon(card, [P.PAPER.darkened(burn * 0.5)])
	var img := Rect2(10, 10, w - 20, h - 34)
	draw_rect(img, P.PAPER_DEEP.darkened(0.35 + burn * 0.4))

	# what was in the bag: one dark oblong per thing, on the shelf of the image
	var items: Array = facts.get("items", [])
	for i in mini(items.size(), 6):
		draw_rect(Rect2(img.position.x + 6 + i * 11, img.position.y + img.size.y - 18, 8, 12), P.INK.darkened(burn * 0.3))

	# how hungry he was: the moon's grin, as many teeth as the fuse
	var fuse := int(facts.get("fuse", 0))
	var c := img.position + Vector2(img.size.x * 0.5, img.size.y * 0.34)
	draw_arc(c, 13.0, 0.15, PI - 0.15, 14, P.GRAPHITE.darkened(burn * 0.4), 2.0)
	for t in fuse:
		var x := c.x - 8.0 + t * 8.0
		draw_rect(Rect2(x, c.y + 6.0, 5, 5), P.GRAPHITE.darkened(burn * 0.4))

	# the lies, scratched in the margin. one stroke each, five barred.
	var lies := int(facts.get("lies", 0))
	for i in mini(lies, 8):
		var x := 12.0 + i * 6.0
		stroke(Vector2(x, h - 20), Vector2(x + 2, h - 11), P.INK.darkened(burn * 0.3), 1.6, 30 + i, 0.8)

	# burned edges, deeper the further down the wall it is
	if burn > 0.05:
		for i in 26:
			var t := i / 26.0
			var p := Vector2(lerpf(2.0, w - 2.0, t), 2.0 if i % 2 == 0 else h - 2.0)
			draw_circle(p, 1.5 + burn * 3.0, Color(P.INK, burn))
	label("placeholder", Vector2(12, h - 6), Color(P.INK_SOFT, 0.55 - burn * 0.4), 9)
