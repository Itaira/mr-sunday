## The cabin and everything in it, authored in code.
##
## The cabin is built to the measurements island.gd already places things by: 4.9 × 5.2, walls
## 2.6 high, the door hole 0.9 wide in the middle of the front, the window hole on the front-left
## at x = -1.45, the step in front. Round logs in courses that interleave at the corners and run
## past them, pale chinking between, a shingled roof with its gables boarded, a stove pipe through
## it. The pane is a separate part ("pane") so the scene can put the window out when the lamp is
## taken; the hatch's lid is a part ("lid") hinged on its back edge.
extends Object

const P := preload("res://scripts/autoload/palette.gd")

const SLOTS := ["cabin", "door", "door_locked", "stove", "bed", "table", "chair", "shelf", "lamp",
	"clock", "hatch", "well", "hat", "talismans", "cabin_far"]

const W := 4.9
const D := 5.2
const WALL_H := 2.6
const LOG := 0.26

static func build(slot: String, k: Kit, s: Vector3) -> bool:
	match slot:
		"cabin": _cabin(k, false)
		"cabin_far": _cabin(k, true)
		"door": _door(k, false)
		"door_locked": _door(k, true)
		"stove": _stove(k)
		"bed": _bed(k)
		"table": _table(k)
		"chair": _chair(k)
		"shelf": _shelf(k)
		"lamp": _lamp(k)
		"clock": _clock(k, s)
		"hatch": _hatch(k)
		"well": _well(k)
		"hat": _hat_post(k)
		"talismans": _talismans(k)
		_: return false
	return true

# --- wood, the material most of this is made of ---------------------------------------------------
static func log_between(k: Kit, a: Vector3, b: Vector3, r: float, col: Color, ends := true) -> void:
	## a round log from a to b with a little sag and a wobble, and pale end grain where it's cut
	var mid := (a + b) * 0.5 + Vector3(0, -0.01, 0) + Vector3(k.rng.randf_range(-0.01, 0.01), 0, k.rng.randf_range(-0.01, 0.01))
	var path := PackedVector3Array([a, a.lerp(mid, 0.5), mid, mid.lerp(b, 0.5), b])
	var rr := r * k.rng.randf_range(0.92, 1.06)
	var radii := PackedFloat32Array([rr, rr * 0.98, rr * 0.96, rr * 0.95, rr * 0.93])
	k.tube(path, radii, 8, k.vary(col, 0.07), Transform3D.IDENTITY, false, 0.05)
	if ends:
		end_grain(k, a, (a - b).normalized(), rr)
		end_grain(k, b, (b - a).normalized(), rr * 0.93)

static func end_grain(k: Kit, c: Vector3, out: Vector3, r: float) -> void:
	## a cut end: bark rim, pale wood, a darker heart
	var fr := Kit.between(c, c + out)
	var n := 8
	for j in n:
		var a0 := TAU * float(j) / float(n)
		var a1 := TAU * float(j + 1) / float(n)
		var o0 := fr * Vector3(cos(a0) * r, 0, sin(a0) * r)
		var o1 := fr * Vector3(cos(a1) * r, 0, sin(a1) * r)
		var i0 := fr * Vector3(cos(a0) * r * 0.8, 0.004, sin(a0) * r * 0.8)
		var i1 := fr * Vector3(cos(a1) * r * 0.8, 0.004, sin(a1) * r * 0.8)
		k.quad(o0, o1, i1, i0, P.BARK.darkened(0.1), out)
		k.face(i0, i1, fr * Vector3(0, 0.006, 0), P.SAND.lightened(0.08) if j % 2 == 0 else P.SAND, out)

static func board(k: Kit, size: Vector3, at: Vector3, col: Color, rot := Vector3.ZERO, bevel := 0.01) -> void:
	k.box(size, Kit.at(at, rot), k.vary(col, 0.06), bevel)

# --- the cabin --------------------------------------------------------------------------------------
static func _cabin(k: Kit, far: bool) -> void:
	## `far` is the one seen from the boat across the water: the same cabin, fewer logs, no inside
	var hw := W * 0.5
	var hd := D * 0.5
	var wood := P.WOOD.darkened(0.3)
	var over := 0.28              # how far the logs run past the corners
	var courses := int(WALL_H / LOG)
	var step_ := LOG * (2 if far else 1)
	k.ground_ao = 0.4
	k.ground_fade = 0.8
	# the walls: side courses run along z, the front and back sit half a log up and run along x,
	# so the corners interleave. every log runs past the corner. pale chinking fills each joint,
	# set back so the logs shade it.
	var chink := P.STONE.lightened(0.05)
	for i in range(0, courses, 2 if far else 1):
		var y_side := LOG * 0.5 + i * LOG
		var y_end := y_side + LOG * 0.5
		for sx in [-1.0, 1.0]:
			log_between(k, Vector3(sx * hw, y_side, -hd - over), Vector3(sx * hw, y_side, hd + over), LOG * 0.5, wood)
			if i > 0 and not far:
				k.box(Vector3(0.17, 0.07, D - 0.3), Kit.at(Vector3(sx * hw, y_side - LOG * 0.5, 0)), k.vary(chink, 0.05), 0.0)
		if y_end > WALL_H:
			continue
		log_between(k, Vector3(-hw - over, y_end, -hd), Vector3(hw + over, y_end, -hd), LOG * 0.5, wood)
		if not far:
			k.box(Vector3(W - 0.3, 0.07, 0.17), Kit.at(Vector3(0, y_end - LOG * 0.5, -hd)), k.vary(chink, 0.05), 0.0)
		# the front: cut around the window (x -1.9..-1.0, y 1.0..1.9) and the door (x -0.45..0.45, to 2.05)
		var in_window := y_end > 0.95 and y_end < 1.95
		var in_door := y_end < 2.1
		var pieces: Array = []
		if in_door and in_window:
			pieces = [[-hw - over, -1.95], [-0.95, -0.5], [0.5, hw + over]]
		elif in_door:
			pieces = [[-hw - over, -0.5], [0.5, hw + over]]
		else:
			pieces = [[-hw - over, hw + over]]
		for pc in pieces:
			log_between(k, Vector3(pc[0], y_end, hd), Vector3(pc[1], y_end, hd), LOG * 0.5, wood)
			if not far:
				var x0: float = maxf(pc[0], -hw + 0.15)
				var x1: float = minf(pc[1], hw - 0.15)
				if x1 - x0 > 0.1:
					k.box(Vector3(x1 - x0, 0.07, 0.17), Kit.at(Vector3((x0 + x1) * 0.5, y_end - LOG * 0.5, hd)), k.vary(chink, 0.05), 0.0)
	# the roof: rafters, two shingled slopes, a ridge cap, boarded gables
	var eave_y := WALL_H + 0.1
	var ridge_y := eave_y + 1.7
	var rw := hw + 0.6
	var rd := hd + 0.5
	var slope := atan2(ridge_y - eave_y, rw)
	var run := sqrt(rw * rw + (ridge_y - eave_y) * (ridge_y - eave_y))
	var roof_col := P.WOOD.darkened(0.62)
	for sx in [-1.0, 1.0]:
		var rot := Vector3(0, 0, -rad_to_deg(slope) * sx)
		# the deck under the shingles
		var centre := Vector3(sx * rw * 0.5, (eave_y + ridge_y) * 0.5, 0)
		k.box(Vector3(run, 0.06, rd * 2.0), Kit.at(centre, rot), roof_col.darkened(0.2), 0.0)
		if far:
			continue
		# shingle rows from the eave up, each row overlapping the one below, butts staggered
		var rows := 11
		for r in rows:
			var f := (float(r) + 0.5) / float(rows)
			var along := run * (1.0 - f)
			var base := Vector3(sx * (rw - along * cos(slope)) , eave_y + along * sin(slope), 0)
			var z := -rd + k.rng.randf_range(0.0, 0.2)
			var up_n := Vector3(sx * sin(slope), cos(slope), 0)
			while z < rd:
				var sw := k.rng.randf_range(0.22, 0.4)
				sw = minf(sw, rd - z)
				if sw > 0.05:
					var sh_col := k.vary(roof_col, 0.1)
					var at := base + up_n * 0.05 + Vector3(0, 0, z + sw * 0.5)
					k.box(Vector3(run / float(rows) * 1.5, 0.035, sw - 0.012), Kit.at(at, rot + Vector3(k.rng.randf_range(-1.5, 1.5), 0, 0)), sh_col, 0.0)
				z += sw
		# rafter tails under the eave
		for zi in 7:
			var z := -rd + 0.25 + zi * ((rd * 2.0 - 0.5) / 6.0)
			k.box(Vector3(0.7, 0.1, 0.08), Kit.at(Vector3(sx * (hw + 0.35), eave_y - 0.12 + 0.35 * tan(slope) * -1.0 + 0.18, z), rot), wood.darkened(0.2), 0.01)
	# ridge cap
	k.box(Vector3(0.22, 0.12, rd * 2.0 + 0.1), Kit.at(Vector3(0, ridge_y + 0.06, 0)), roof_col.darkened(0.1), 0.02)
	# gables: vertical boards and battens in the triangle above the front and back walls
	for sz in [-1.0, 1.0]:
		var nboards := 12
		for b in nboards:
			var x := -hw + (float(b) + 0.5) * (W / float(nboards))
			var top := eave_y + (1.0 - absf(x) / rw) * (ridge_y - eave_y) - 0.05
			var h := top - (WALL_H - 0.05)
			if h <= 0.05:
				continue
			board(k, Vector3(W / float(nboards) - 0.01, h, 0.04), Vector3(x, WALL_H - 0.05 + h * 0.5, sz * (hd + 0.02)), wood.darkened(0.12), Vector3.ZERO, 0.006)
			if not far and b % 2 == 0:
				board(k, Vector3(0.05, h, 0.03), Vector3(x + W / float(nboards) * 0.5, WALL_H - 0.05 + h * 0.5, sz * (hd + 0.05)), wood.darkened(0.25), Vector3.ZERO, 0.004)
	# the stove pipe out through the roof, where the stove stands inside (back-left)
	var pipe_at := Vector3(-hw + 0.75, 0, -hd + 0.6)
	var roof_here := eave_y + (1.0 - absf(pipe_at.x) / rw) * (ridge_y - eave_y)
	k.mat = "iron"
	k.cylinder(0.075, 0.075, 0.9, 8, Kit.at(Vector3(pipe_at.x, roof_here - 0.1, pipe_at.z)), P.GRAPHITE.darkened(0.2))
	k.cylinder(0.14, 0.02, 0.12, 8, Kit.at(Vector3(pipe_at.x, roof_here + 0.8, pipe_at.z)), P.GRAPHITE.darkened(0.3))
	k.mat = "matte"
	if far:
		_window_pane(k, hd)
		return
	# the floor inside: planks on the slab
	var n_planks := 16
	for i in n_planks:
		var x := -hw + 0.14 + (float(i) + 0.5) * ((W - 0.28) / float(n_planks))
		board(k, Vector3((W - 0.28) / float(n_planks) - 0.008, 0.04, D - 0.28), Vector3(x, 0.1, 0), P.WOOD.darkened(0.55), Vector3.ZERO, 0.004)
	k.box(Vector3(W + 0.2, 0.08, D + 0.2), Kit.at(Vector3(0, 0.04, 0)), P.WOOD.darkened(0.7), 0.0)
	# the ceiling: boards, and two beams across
	k.box(Vector3(W, 0.05, D), Kit.at(Vector3(0, WALL_H + 0.03, 0)), P.WOOD.darkened(0.6), 0.0)
	for z in [-1.2, 1.2]:
		log_between(k, Vector3(-hw, WALL_H - 0.12, z), Vector3(hw, WALL_H - 0.12, z), 0.1, wood.darkened(0.15))
	# the door frame: two jambs and a lintel, the window frame, sill and pane
	for x in [-0.5, 0.5]:
		board(k, Vector3(0.1, 2.05, 0.32), Vector3(x, 1.08, hd), wood.lightened(0.05))
	board(k, Vector3(1.1, 0.14, 0.34), Vector3(0, 2.12, hd), wood.lightened(0.05))
	_window_frame(k, hd, wood)
	_window_pane(k, hd)
	# the step: two planks on two stones
	for sx in [-0.55, 0.55]:
		k.blob(Vector3(0.2, 0.1, 0.25), Kit.at(Vector3(sx, 0.06, hd + 0.55)), k.vary(P.STONE, 0.06), 1, 0.3, 2.0, true)
	for z in [0.35, 0.7]:
		board(k, Vector3(1.6, 0.06, 0.34), Vector3(0, 0.17, hd + z), P.WOOD.darkened(0.4), Vector3(0, 0, k.rng.randf_range(-1.5, 1.5)))
	# a woodpile against the right wall: somebody meant to stay the winter
	for row in 3:
		for i in 6 - row:
			var z := -1.2 + i * 0.3 + row * 0.15
			var y := 0.12 + row * 0.24
			log_between(k, Vector3(hw + 0.35, y, z), Vector3(hw + 0.95, y, z + k.rng.randf_range(-0.03, 0.03)), 0.12, P.BARK.darkened(0.1))
	# collision: the walls, with the door open to walk through. the floor and the step do not
	# block: CharacterBody3D doesn't climb steps.
	k.solid_box(Vector3(0.28, WALL_H, D + 0.3), Kit.at(Vector3(-hw, WALL_H * 0.5, 0)))
	k.solid_box(Vector3(0.28, WALL_H, D + 0.3), Kit.at(Vector3(hw, WALL_H * 0.5, 0)))
	k.solid_box(Vector3(W + 0.3, WALL_H, 0.28), Kit.at(Vector3(0, WALL_H * 0.5, -hd)))
	k.solid_box(Vector3(hw - 0.45, WALL_H, 0.28), Kit.at(Vector3(-hw + (hw - 0.45) * 0.5, WALL_H * 0.5, hd)))
	k.solid_box(Vector3(hw - 0.45, WALL_H, 0.28), Kit.at(Vector3(0.45 + (hw - 0.45) * 0.5, WALL_H * 0.5, hd)))
	k.solid_box(Vector3(0.9, WALL_H - 2.05, 0.28), Kit.at(Vector3(0, 2.05 + (WALL_H - 2.05) * 0.5, hd)))

static func _window_frame(k: Kit, hd: float, wood: Color) -> void:
	var cx := -1.45
	var cy := 1.45
	var z := hd + 0.1
	var c := wood.lightened(0.1)
	board(k, Vector3(1.04, 0.09, 0.14), Vector3(cx, cy + 0.47, z), c)
	board(k, Vector3(1.14, 0.07, 0.22), Vector3(cx, cy - 0.48, z + 0.04), c)       # the sill, proud
	board(k, Vector3(0.09, 0.9, 0.14), Vector3(cx - 0.47, cy, z), c)
	board(k, Vector3(0.09, 0.9, 0.14), Vector3(cx + 0.47, cy, z), c)
	# the cross: four panes, and the shutters, one hanging crooked
	board(k, Vector3(0.04, 0.86, 0.05), Vector3(cx, cy, z + 0.03), c.darkened(0.2), Vector3.ZERO, 0.004)
	board(k, Vector3(0.86, 0.04, 0.05), Vector3(cx, cy, z + 0.03), c.darkened(0.2), Vector3.ZERO, 0.004)
	for i in 4:
		board(k, Vector3(0.11, 0.92, 0.03), Vector3(cx - 0.52 - 0.06 - i * 0.115, cy, z + 0.02), P.WOOD.darkened(0.45), Vector3(0, 0, 0))
	for i in 4:
		board(k, Vector3(0.11, 0.9, 0.03), Vector3(cx + 0.58 + i * 0.1, cy - 0.1 - i * 0.03, z + 0.03), P.WOOD.darkened(0.45), Vector3(0, 0, -9.0))

static func _window_pane(k: Kit, hd: float) -> void:
	## the four panes as one part the scene can put out: the window glows while the lamp is on
	## its hook, and goes dark when it isn't
	var pane := k.part("pane", Kit.at(Vector3(-1.45, 1.45, hd + 0.06)))
	pane.material("glass", Kit.glow(P.TALLOW))
	pane.mat = "glass"
	pane.ao = 0.0
	pane.box(Vector3(0.86, 0.86, 0.02), Transform3D.IDENTITY, Color.WHITE, 0.0)

# --- doors ----------------------------------------------------------------------------------------
static func _door(k: Kit, locked: bool) -> void:
	## a plank door: five boards with gaps you could see light through, two battens and a brace,
	## iron strap hinges on the left, a latch. The locked one has a hasp and a padlock.
	var w := 0.9
	var h := 2.0
	var n := 5
	var col := P.WOOD.darkened(0.25)
	for i in n:
		var x := -w * 0.5 + (float(i) + 0.5) * (w / float(n))
		board(k, Vector3(w / float(n) - 0.012, h - k.rng.randf_range(0.0, 0.02), 0.035), Vector3(x, h * 0.5, 0.0), col, Vector3.ZERO, 0.006)
	for y in [0.3, 1.7]:
		board(k, Vector3(w - 0.06, 0.12, 0.03), Vector3(0, y, -0.03), col.darkened(0.12))
	# the Z brace, from the bottom hinge side up to the top latch side
	var a := Vector3(-w * 0.5 + 0.08, 0.36, -0.035)
	var b := Vector3(w * 0.5 - 0.08, 1.64, -0.035)
	k.plank(a, b, 0.1, 0.028, col.darkened(0.12), 0.006)
	k.mat = "iron"
	for y in [0.3, 1.7]:
		k.box(Vector3(0.42, 0.04, 0.012), Kit.at(Vector3(-w * 0.5 + 0.2, y, 0.024)), P.GRAPHITE.darkened(0.3), 0.004)
	k.box(Vector3(0.04, 0.14, 0.04), Kit.at(Vector3(w * 0.5 - 0.1, 1.0, 0.04)), P.GRAPHITE, 0.008)
	k.tube(PackedVector3Array([Vector3(w * 0.5 - 0.1, 1.07, 0.06), Vector3(w * 0.5 - 0.1, 1.07, 0.1), Vector3(w * 0.5 - 0.1, 0.93, 0.1), Vector3(w * 0.5 - 0.1, 0.93, 0.06)]),
		PackedFloat32Array([0.01, 0.01, 0.01, 0.01]), 5, P.GRAPHITE.darkened(0.2))
	if locked:
		k.box(Vector3(0.2, 0.05, 0.012), Kit.at(Vector3(w * 0.5 - 0.05, 1.2, 0.025)), P.GRAPHITE.darkened(0.2), 0.004)
		k.box(Vector3(0.08, 0.09, 0.03), Kit.at(Vector3(w * 0.5 - 0.05, 1.12, 0.05)), P.GRAPHITE.lightened(0.1), 0.01)
		k.tube(PackedVector3Array([Vector3(w * 0.5 - 0.075, 1.16, 0.05), Vector3(w * 0.5 - 0.075, 1.21, 0.05), Vector3(w * 0.5 - 0.025, 1.21, 0.05), Vector3(w * 0.5 - 0.025, 1.16, 0.05)]),
			PackedFloat32Array([0.007, 0.007, 0.007, 0.007]), 5, P.GRAPHITE.lightened(0.1))
	k.mat = "matte"
	k.solid_box(Vector3(w, h, 0.08), Kit.at(Vector3(0, h * 0.5, 0)))

# --- furniture ------------------------------------------------------------------------------------
static func _stove(k: Kit) -> void:
	## a box stove, cast iron, on four legs; a door with a latch, a pipe to the ceiling. cold.
	var iron := P.GRAPHITE.darkened(0.15)
	k.mat = "iron"
	k.box(Vector3(0.66, 0.52, 0.56), Kit.at(Vector3(0, 0.46, 0)), iron, 0.03)
	k.box(Vector3(0.72, 0.05, 0.62), Kit.at(Vector3(0, 0.745, 0)), iron.darkened(0.1), 0.012)
	k.box(Vector3(0.7, 0.04, 0.6), Kit.at(Vector3(0, 0.2, 0)), iron.darkened(0.1), 0.01)
	for x in [-0.28, 0.28]:
		for z in [-0.22, 0.22]:
			k.lathe(PackedVector2Array([Vector2(0.035, 0.0), Vector2(0.03, 0.08), Vector2(0.045, 0.18), Vector2(0.0, 0.19)]), 6, Kit.at(Vector3(x, 0.0, z)), iron)
	# the fire door on the front, its latch, and a row of draught holes
	k.box(Vector3(0.36, 0.28, 0.03), Kit.at(Vector3(-0.06, 0.46, 0.29)), iron.lightened(0.08), 0.01)
	k.box(Vector3(0.1, 0.03, 0.03), Kit.at(Vector3(0.16, 0.46, 0.31)), iron.lightened(0.2), 0.008)
	for i in 5:
		k.box(Vector3(0.03, 0.03, 0.012), Kit.at(Vector3(-0.18 + i * 0.06, 0.32, 0.31)), P.NIGHT, 0.0)
	# two lids on the top
	for x in [-0.15, 0.15]:
		k.cylinder(0.12, 0.12, 0.015, 10, Kit.at(Vector3(x, 0.77, 0.02)), iron.lightened(0.05))
	# the pipe, with its damper, up to the ceiling
	k.cylinder(0.075, 0.075, 1.8, 10, Kit.at(Vector3(0.15, 0.77, -0.1)), iron.darkened(0.2), false)
	k.cylinder(0.085, 0.085, 0.04, 10, Kit.at(Vector3(0.15, 1.3, -0.1)), iron, true)
	k.mat = "matte"
	k.solid_box(Vector3(0.7, 0.8, 0.6), Kit.at(Vector3(0, 0.4, 0)))

static func _bed(k: Kit) -> void:
	## made. nobody has slept in it. the pillow is dented.
	var wood := P.WOOD.darkened(0.3)
	# the frame: rails, posts, a headboard of three planks at the back (-z)
	for x in [-0.43, 0.43]:
		board(k, Vector3(0.06, 0.16, 2.0), Vector3(x, 0.26, 0), wood)
	for z in [-0.98, 0.98]:
		board(k, Vector3(0.9, 0.16, 0.06), Vector3(0, 0.26, z), wood)
	for x in [-0.43, 0.43]:
		board(k, Vector3(0.08, 0.72, 0.08), Vector3(x, 0.36, -1.0), wood, Vector3.ZERO, 0.015)
		board(k, Vector3(0.08, 0.42, 0.08), Vector3(x, 0.21, 1.0), wood, Vector3.ZERO, 0.015)
	for i in 3:
		board(k, Vector3(0.8, 0.1, 0.03), Vector3(0, 0.44 + i * 0.1, -1.0), wood.lightened(0.05), Vector3.ZERO, 0.006)
	# the mattress and the blanket, soft
	k.smooth = true
	k.mat = "cloth"
	k.box(Vector3(0.84, 0.14, 1.9), Kit.at(Vector3(0, 0.39, 0)), P.CLOTH.darkened(0.45), 0.05)
	k.box(Vector3(0.9, 0.05, 1.25), Kit.at(Vector3(0, 0.475, 0.32)), P.KITCHEN.darkened(0.55), 0.02)
	k.box(Vector3(0.9, 0.08, 0.14), Kit.at(Vector3(0, 0.48, -0.26)), P.KITCHEN.darkened(0.5), 0.035)   # turned down
	# the pillow, with the dent in it
	k.blob(Vector3(0.3, 0.07, 0.17), Kit.at(Vector3(0, 0.5, -0.72)), P.CLOTH.darkened(0.3), 2, 0.0)
	k.blob(Vector3(0.1, 0.03, 0.08), Kit.at(Vector3(0.02, 0.55, -0.72)), P.CLOTH.darkened(0.5), 1, 0.0)
	k.smooth = false
	k.mat = "matte"
	k.solid_box(Vector3(0.9, 0.5, 2.0), Kit.at(Vector3(0, 0.25, 0)))

static func _table(k: Kit) -> void:
	var wood := P.WOOD.darkened(0.22)
	for i in 4:
		board(k, Vector3(1.2, 0.045, 0.195), Vector3(0, 0.728, -0.3 + i * 0.2), wood, Vector3(0, 0, k.rng.randf_range(-0.3, 0.3)), 0.008)
	for z in [-0.34, 0.34]:
		board(k, Vector3(1.0, 0.1, 0.03), Vector3(0, 0.65, z), wood.darkened(0.12))
	for x in [-0.5, 0.5]:
		board(k, Vector3(0.03, 0.1, 0.62), Vector3(x, 0.65, 0), wood.darkened(0.12))
	for x in [-0.52, 0.52]:
		for z in [-0.32, 0.32]:
			_turned_leg(k, Vector3(x, 0, z), 0.705, wood)
	k.solid_box(Vector3(1.2, 0.75, 0.8), Kit.at(Vector3(0, 0.375, 0)))

static func _turned_leg(k: Kit, at: Vector3, h: float, col: Color) -> void:
	## a lathe-turned leg: square at the top where the apron meets it, beads, a taper, a foot
	k.box(Vector3(0.06, 0.12, 0.06), Kit.at(at + Vector3(0, h - 0.06, 0)), col, 0.006)
	k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.028, 0.0), Vector2(0.03, 0.03), Vector2(0.022, 0.05),
		Vector2(0.018, h * 0.45), Vector2(0.03, h * 0.55), Vector2(0.024, h * 0.6), Vector2(0.03, h * 0.66),
		Vector2(0.025, h - 0.12), Vector2(0.0, h - 0.12)]), 8, Kit.at(at), col)

static func _chair(k: Kit) -> void:
	## seat, a back of three slats (at -z), four legs splayed a degree or two, stretchers
	var wood := P.WOOD.darkened(0.25)
	board(k, Vector3(0.45, 0.04, 0.44), Vector3(0, 0.45, 0), wood, Vector3.ZERO, 0.012)
	for x in [-0.19, 0.19]:
		for z in [-0.19, 0.19]:
			var foot := Vector3(x * 1.08, 0.0, z * 1.08)
			k.tube(PackedVector3Array([foot, Vector3(x, 0.44, z)]), PackedFloat32Array([0.018, 0.022]), 6, k.vary(wood, 0.05))
	for z in [-0.19, 0.19]:
		k.tube(PackedVector3Array([Vector3(-0.2, 0.16, z), Vector3(0.2, 0.16, z)]), PackedFloat32Array([0.012, 0.012]), 5, wood.darkened(0.1))
	for x in [-0.19, 0.19]:
		k.tube(PackedVector3Array([Vector3(x, 0.44, -0.2), Vector3(x * 1.02, 0.94, -0.24)]), PackedFloat32Array([0.022, 0.018]), 6, k.vary(wood, 0.05))
	board(k, Vector3(0.42, 0.08, 0.025), Vector3(0, 0.9, -0.235), wood, Vector3(-5, 0, 0), 0.008)
	for i in 3:
		board(k, Vector3(0.045, 0.36, 0.018), Vector3(-0.1 + i * 0.1, 0.67, -0.22), wood.lightened(0.04), Vector3(-5, 0, 0), 0.005)
	k.solid_box(Vector3(0.45, 0.45, 0.45), Kit.at(Vector3(0, 0.225, 0)))

static func _shelf(k: Kit) -> void:
	## a plank on two brackets, and jars. the labels are photographs of jars.
	var wood := P.WOOD.darkened(0.25)
	board(k, Vector3(1.2, 0.035, 0.25), Vector3(0, 0, 0), wood, Vector3.ZERO, 0.008)
	for x in [-0.45, 0.45]:
		board(k, Vector3(0.03, 0.2, 0.03), Vector3(x, -0.12, -0.11), wood.darkened(0.15))
		k.plank(Vector3(x, -0.2, -0.11), Vector3(x, -0.02, 0.07), 0.03, 0.025, wood.darkened(0.15), 0.004)
	for i in 5:
		var x := -0.46 + i * 0.23 + k.rng.randf_range(-0.03, 0.03)
		var h := k.rng.randf_range(0.12, 0.22)
		var r := k.rng.randf_range(0.04, 0.055)
		var jar := P.STONE.lerp(P.SICK.darkened(0.6), k.rng.randf_range(0.0, 0.35))
		k.mat = "sheen"
		k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(r, 0.0), Vector2(r * 1.05, h * 0.2), Vector2(r, h * 0.85),
			Vector2(r * 0.7, h * 0.92), Vector2(r * 0.7, h), Vector2(0.0, h)]), 10, Kit.at(Vector3(x, 0.018, 0)), k.vary(jar, 0.08))
		k.mat = "matte"
		# the lid, and the label: a paper band that faces the room
		k.cylinder(r * 0.78, r * 0.78, 0.025, 10, Kit.at(Vector3(x, 0.018 + h, 0)), P.GRAPHITE)
		k.box(Vector3(r * 1.3, h * 0.4, 0.004), Kit.at(Vector3(x, 0.018 + h * 0.5, r * 1.02)), P.PAPER_DEEP.darkened(0.25), 0.0)

static func _lamp(k: Kit) -> void:
	## an oil lamp: a turned base, a glass font, a chimney. the flame is a part, and it glows.
	var brass := P.KITCHEN.darkened(0.35)
	k.mat = "iron"
	k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.075, 0.0), Vector2(0.075, 0.012), Vector2(0.05, 0.025),
		Vector2(0.02, 0.06), Vector2(0.025, 0.08), Vector2(0.0, 0.08)]), 12, Transform3D.IDENTITY, brass)
	k.mat = "sheen"
	k.lathe(PackedVector2Array([Vector2(0.0, 0.08), Vector2(0.03, 0.08), Vector2(0.07, 0.12), Vector2(0.065, 0.16),
		Vector2(0.03, 0.18), Vector2(0.0, 0.18)]), 12, Transform3D.IDENTITY, P.TALLOW.darkened(0.55))
	k.mat = "iron"
	k.cylinder(0.035, 0.035, 0.03, 10, Kit.at(Vector3(0, 0.18, 0)), brass)
	# the glass chimney, and the flame inside it
	var flame := k.part("flame", Kit.at(Vector3(0, 0.21, 0)))
	flame.material("glass", Kit.glow(P.TALLOW, 2.4))
	flame.mat = "glass"
	flame.ao = 0.0
	flame.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.03, 0.0), Vector2(0.045, 0.04), Vector2(0.03, 0.1),
		Vector2(0.025, 0.14), Vector2(0.0, 0.14)]), 10, Transform3D.IDENTITY, P.TALLOW.lightened(0.15))
	k.mat = "matte"

static func _clock(k: Kit, _s: Vector3) -> void:
	## a round wall clock, face up along +Y (the scene turns it onto the wall). Stopped at 11:47.
	## Not 11:48: the bible's draft pile uses 11:48 as the flaw that marks a page as a fabrication.
	var r := 0.2
	k.mat = "sheen"
	k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(r, 0.0), Vector2(r, 0.04), Vector2(r * 0.92, 0.06), Vector2(r * 0.88, 0.045), Vector2(0.0, 0.045)]),
		20, Transform3D.IDENTITY, P.WOOD.darkened(0.4))
	k.mat = "matte"
	k.cylinder(r * 0.86, r * 0.86, 0.004, 20, Kit.at(Vector3(0, 0.045, 0)), P.PAPER.darkened(0.35), true)
	for i in 12:
		var a := TAU * float(i) / 12.0
		var d := Vector3(sin(a), 0, -cos(a))
		var long := i % 3 == 0
		k.box(Vector3(0.008, 0.004, 0.03 if long else 0.018), Kit.at(Vector3(0, 0.05, 0) + d * r * 0.74, Vector3(0, -rad_to_deg(a), 0)), P.INK, 0.0)
	# the hands: 11:47. twelve o'clock is -z once the scene turns the face onto the wall.
	var hour := deg_to_rad((11.0 + 47.0 / 60.0) * 30.0)
	var minute := deg_to_rad(47.0 * 6.0)
	for hd in [[hour, r * 0.45, 0.014], [minute, r * 0.7, 0.008]]:
		var a: float = hd[0]
		var d := Vector3(sin(a), 0, -cos(a))
		k.box(Vector3(hd[2], 0.004, hd[1]), Kit.at(Vector3(0, 0.056, 0) + d * hd[1] * 0.4, Vector3(0, -rad_to_deg(a), 0)), P.INK, 0.0)
	k.cylinder(0.012, 0.012, 0.012, 8, Kit.at(Vector3(0, 0.05, 0)), P.INK)

static func _hatch(k: Kit) -> void:
	## a trapdoor in the floor: a frame, a black hole under it, and the lid (a part, hinged on its
	## back edge at -z, so rotating it about x opens it)
	var wood := P.WOOD.darkened(0.5)
	for z in [-0.52, 0.52]:
		board(k, Vector3(1.1, 0.03, 0.06), Vector3(0, 0.015, z), wood.darkened(0.1))
	for x in [-0.52, 0.52]:
		board(k, Vector3(0.06, 0.03, 1.0), Vector3(x, 0.015, 0), wood.darkened(0.1))
	k.box(Vector3(0.98, 0.01, 0.98), Kit.at(Vector3(0, -0.02, 0)), P.NIGHT.darkened(0.6), 0.0)
	var lid := k.part("lid", Kit.at(Vector3(0, 0.03, -0.49)))
	for i in 5:
		board(lid, Vector3(0.19, 0.04, 0.97), Vector3(-0.39 + i * 0.195, 0.0, 0.485), wood, Vector3.ZERO, 0.006)
	for z in [0.2, 0.78]:
		board(lid, Vector3(0.9, 0.025, 0.08), Vector3(0, -0.03, z), wood.darkened(0.15))
	lid.mat = "iron"
	lid.tube(PackedVector3Array([Vector3(0.22, 0.02, 0.9), Vector3(0.3, 0.03, 0.9), Vector3(0.38, 0.02, 0.9)]),
		PackedFloat32Array([0.012, 0.012, 0.012]), 5, P.GRAPHITE.lightened(0.1))
	for x in [-0.3, 0.3]:
		lid.box(Vector3(0.05, 0.012, 0.22), Kit.at(Vector3(x, 0.022, 0.1)), P.GRAPHITE.darkened(0.2), 0.003)

static func _well(k: Kit) -> void:
	## a ring of fitted stones, three courses high, a crank on two posts, a bucket that hangs over
	## a shaft with no water in it
	var r := 0.62
	for course in 3:
		var n := 11 + course
		for i in n:
			var a := TAU * (float(i) + 0.5 * course) / float(n)
			var at := Vector3(cos(a) * r, 0.14 + course * 0.24, sin(a) * r)
			k.blob(Vector3(0.19, 0.12, 0.13), Kit.at(at, Vector3(0, -rad_to_deg(a), k.rng.randf_range(-6, 6))),
				k.vary(P.STONE.darkened(0.15), 0.08), 1, 0.2, 2.2, false)
	k.cylinder(r - 0.1, r - 0.1, 0.02, 12, Kit.at(Vector3(0, 0.02, 0)), P.NIGHT.darkened(0.5), true)
	var wood := P.WOOD.darkened(0.45)
	for x in [-0.78, 0.78]:
		board(k, Vector3(0.1, 1.55, 0.1), Vector3(x, 0.78, 0), wood, Vector3(0, 0, -x * 3.0), 0.015)
	log_between(k, Vector3(-0.85, 1.4, 0), Vector3(0.85, 1.4, 0), 0.06, wood)
	k.box(Vector3(0.05, 0.3, 0.04), Kit.at(Vector3(0.95, 1.28, 0)), wood.darkened(0.1), 0.008)
	k.tube(PackedVector3Array([Vector3(0.1, 1.38, 0), Vector3(0.1, 0.95, 0)]), PackedFloat32Array([0.008, 0.008]), 4, P.SAND.darkened(0.2), Transform3D.IDENTITY, false)
	k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.09, 0.0), Vector2(0.11, 0.2), Vector2(0.1, 0.2), Vector2(0.08, 0.02), Vector2(0.0, 0.02)]),
		10, Kit.at(Vector3(0.1, 0.75, 0)), P.WOOD.darkened(0.35))
	k.solid_cylinder(r + 0.15, 0.7, Transform3D.IDENTITY)

static func _hat_post(k: Kit) -> void:
	## a rough post driven into the ground, and on it a hat exactly like the Guide's, nailed through
	var wood := P.WOOD.darkened(0.4)
	k.tube(PackedVector3Array([Vector3(0, -0.1, 0), Vector3(0.01, 0.7, 0.0), Vector3(-0.01, 1.42, 0.01)]),
		PackedFloat32Array([0.05, 0.045, 0.04]), 6, [wood.darkened(0.2), wood, wood], Transform3D.IDENTITY, true, 0.1)
	hat(k, Kit.at(Vector3(0, 1.36, 0), Vector3(-6, 20, 4)), 1.0)
	k.mat = "iron"
	k.cylinder(0.012, 0.012, 0.06, 5, Kit.at(Vector3(0.0, 1.62, 0)), P.GRAPHITE.lightened(0.2), true)
	k.mat = "matte"

static func hat(k: Kit, t: Transform3D, scale: float) -> void:
	## the Guide's hat: a wide soft brim and a tall crown with a dent, a band round it.
	## Shared with the Guide himself, so the one on the post is *exactly* like his.
	var s := scale
	k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.34 * s, -0.015 * s), Vector2(0.36 * s, 0.0), Vector2(0.3 * s, 0.02 * s),
		Vector2(0.14 * s, 0.03 * s), Vector2(0.13 * s, 0.2 * s), Vector2(0.11 * s, 0.26 * s), Vector2(0.03 * s, 0.24 * s), Vector2(0.0, 0.25 * s)]),
		16, t, P.GRAPHITE.darkened(0.25))
	k.lathe(PackedVector2Array([Vector2(0.137 * s, 0.03 * s), Vector2(0.137 * s, 0.07 * s)]), 16, t, P.INK.darkened(0.3))

static func _talismans(k: Kit) -> void:
	## the circle's marker: a cairn of flat stones, sticks bound with string, a thing hung off them
	var y := 0.0
	for i in 5:
		var rr := 0.17 - i * 0.025
		var h := k.rng.randf_range(0.05, 0.08)
		k.blob(Vector3(rr, h, rr * k.rng.randf_range(0.8, 1.0)), Kit.at(Vector3(k.rng.randf_range(-0.02, 0.02), y + h * 0.8, 0), Vector3(k.rng.randf_range(-5, 5), k.rng.randf_range(0, 360), 0)),
			k.vary(P.STONE, 0.08), 1, 0.2, 2.0, true)
		y += h * 1.5
	for i in 3:
		var a := TAU * float(i) / 3.0
		k.tube(PackedVector3Array([Vector3(cos(a) * 0.03, y - 0.05, sin(a) * 0.03), Vector3(cos(a) * 0.1, y + 0.45, sin(a) * 0.1)]),
			PackedFloat32Array([0.012, 0.006]), 4, P.BARK.lightened(0.1))
	k.tube(PackedVector3Array([Vector3(0.05, y + 0.25, 0.0), Vector3(0.0, y + 0.26, 0.06), Vector3(-0.05, y + 0.25, 0.0)]), PackedFloat32Array([0.006, 0.006, 0.006]), 4, P.PAPER_DARK)
	k.box(Vector3(0.06, 0.08, 0.006), Kit.at(Vector3(0.0, y + 0.18, 0.07), Vector3(0, 0, 8)), P.PAPER_DEEP.darkened(0.3), 0.0)
