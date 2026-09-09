## The moon. The wrong size every time you look, like it's drawn by someone who's never seen one.
extends Crayon

var _r := 44.0
var _seed := 5

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(Time.get_unix_time_from_system()) % 100000
	_r = rng.randf_range(24.0, 58.0)
	_seed = rng.randi_range(1, 99)

func _draw() -> void:
	var c := size * 0.5
	var pts := circle_pts(c, _r, 30, _seed, 0.07)
	draw_polygon(pts, [P.PAPER])
	# crayon scribble inside, the way a moon gets coloured in
	hatch(Rect2(c - Vector2(_r, _r), Vector2(_r * 2.0, _r * 2.0)), Color(P.TALLOW, 0.5), 7.0, _seed)
	# the scribble spills over the edge; the paper doesn't
	draw_polygon(circle_pts(c, _r * 1.02, 30, _seed, 0.07), [Color(P.PAPER, 0.0)])
	outline(pts, P.INK_SOFT, 2.5, _seed)
