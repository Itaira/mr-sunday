## The wood, authored in code: four trees that are four silhouettes, the dead trees at the fork,
## and what lies under them. Everything here goes into MultiMeshes by the hundred, so every tree is
## kept under ~2k triangles and all the detail is spent on the outline: ragged tiers that droop,
## a trunk with a root flare and a wobble, broken limbs on the snag.
extends Object

const P := preload("res://scripts/autoload/palette.gd")

const SLOTS := ["tree_a", "tree_b", "tree_c", "tree_d", "dead_tree", "stump", "log", "fern", "rock_a", "rock_b", "rock_c"]

static func build(slot: String, k: Kit, s: Vector3) -> bool:
	match slot:
		"tree_a": _conifer(k, s, "spire")
		"tree_b": _conifer(k, s, "squat")
		"tree_c": _snag(k, s)
		"tree_d": _conifer(k, s, "leaner")
		"dead_tree": _dead_tree(k, s)
		"stump": _stump(k, s)
		"log": _log(k, s)
		"fern": _fern(k, s)
		"rock_a", "rock_b", "rock_c": _rock(k, s, slot)
		_: return false
	return true

# --- trunks ------------------------------------------------------------------------------------------
static func _trunk_path(k: Kit, h: float, lean_deg: float, bend: float, n := 7) -> PackedVector3Array:
	## a trunk's spine: leans from the base, and (with `bend`) turns back toward the sky
	var out := PackedVector3Array()
	var dir := Vector3(sin(deg_to_rad(lean_deg)), cos(deg_to_rad(lean_deg)), 0)
	var p := Vector3.ZERO
	var seg := h / float(n - 1)
	for i in n:
		out.append(p)
		var wob := Vector3(k.rng.randf_range(-0.04, 0.04), 0, k.rng.randf_range(-0.04, 0.04))
		dir = (dir.lerp(Vector3.UP, bend) + wob).normalized()
		p += dir * seg
	return out

static func _trunk(k: Kit, path: PackedVector3Array, r0: float, r1: float, col: Color, sides := 7) -> void:
	## a tapering trunk with a root flare: the bottom metre is wider and lumpier than a pole
	var n := path.size()
	var radii := PackedFloat32Array()
	var cols: Array = []
	var fine := PackedVector3Array()
	# a couple of extra rings at the foot for the flare
	fine.append(path[0])
	fine.append(path[0].lerp(path[1], 0.12))
	fine.append(path[0].lerp(path[1], 0.35))
	for i in range(1, n):
		fine.append(path[i])
	for i in fine.size():
		var f := float(i) / float(fine.size() - 1)
		var r := lerpf(r0, r1, pow(f, 0.8))
		if i == 0:
			r *= 1.75
		elif i == 1:
			r *= 1.3
		elif i == 2:
			r *= 1.08
		radii.append(r)
		cols.append(k.vary(col.darkened(0.25 * (1.0 - f)), 0.04))
	k.tube(fine, radii, sides, cols, Transform3D.IDENTITY, true, 0.1)

static func _point_on(path: PackedVector3Array, f: float) -> Vector3:
	var x := clampf(f, 0.0, 1.0) * float(path.size() - 1)
	var i := mini(int(x), path.size() - 2)
	return path[i].lerp(path[i + 1], x - float(i))

# --- conifers --------------------------------------------------------------------------------------
static func _conifer(k: Kit, s: Vector3, form: String) -> void:
	var r := s.x
	var h := s.y
	var tiers := 8
	var start := 0.24      # where the lowest tier hangs, as a fraction of the height
	var width := 0.9       # the widest tier, as a fraction of r
	var droop := 0.34      # how far a tier's tips hang below its root, per metre of radius
	var gaps := 0.0        # chance a tier is missing (wind, a fall, age)
	var lean := 0.0
	var bend := 0.0
	var shape := 0.9       # the taper of the crown: < 1 is a fuller top
	match form:
		"spire":           # tall and narrow: many small tiers tight to the trunk
			tiers = 10
			start = 0.16
			width = 0.72
			droop = 0.42
			shape = 1.05
		"squat":           # broad and short: few heavy tiers, starting low
			h *= 0.66
			tiers = 6
			start = 0.1
			width = 1.0
			droop = 0.3
			shape = 0.75
		"leaner":          # half-fallen, then grew back toward the sky; missing tiers
			h *= 0.92
			tiers = 7
			start = 0.3
			width = 0.8
			gaps = 0.25
			lean = k.rng.randf_range(26.0, 32.0) * (1.0 if k.rng.randf() < 0.5 else -1.0)
			bend = 0.05
	var path := _trunk_path(k, h, lean, bend)
	k.mat = "matte"
	_trunk(k, path, r * 0.12, r * 0.02, P.BARK)
	var needle := P.MOSS
	for i in tiers:
		var f := float(i) / float(tiers - 1)
		if i > 0 and i < tiers - 1 and k.rng.randf() < gaps:
			continue
		var y_f := lerpf(start, 0.94, f)
		var root := _point_on(path, y_f)
		var tr := r * width * pow(1.0 - f * 0.92, shape) * k.rng.randf_range(0.88, 1.1)
		var th := (h * (1.0 - start) / float(tiers)) * 1.55
		_skirt(k, root, tr, th, tr * droop, needle, 9 + (i % 3))
		# a second, smaller skirt rotated inside the first: the tier reads as layered, not as a hat
		if tr > 0.45:
			_skirt(k, root + Vector3(0, th * 0.25, 0), tr * 0.68, th * 0.8, tr * droop * 0.8, needle.darkened(0.12), 8)
	# the leader: a thin spike above the last tier
	var top := path[path.size() - 1]
	k.tube(PackedVector3Array([top - Vector3(0, h * 0.04, 0), top + Vector3(0, h * 0.05, 0)]),
		PackedFloat32Array([r * 0.06, 0.0]), 5, needle.lightened(0.05), Transform3D.IDENTITY, false)

static func _skirt(k: Kit, root: Vector3, radius: float, height: float, droop: float, col: Color, spokes: int) -> void:
	## one tier of a conifer: an apex on the trunk, a ragged ring of drooping branch tips, and an
	## underside. Tips alternate with notches so the outline is a saw, not a cone.
	var apex := root + Vector3(0, height * 0.72, 0)
	var under := root - Vector3(0, droop * 0.35, 0)
	var ring := PackedVector3Array()
	var ring_col: Array = []
	var phase := k.rng.randf_range(0.0, TAU)
	for j in spokes * 2:
		var a := phase + TAU * float(j) / float(spokes * 2) + k.rng.randf_range(-0.08, 0.08)
		var tip := j % 2 == 0
		var rr := radius * (k.rng.randf_range(0.86, 1.12) if tip else k.rng.randf_range(0.5, 0.64))
		var dy := -droop * (1.0 if tip else 0.45) * k.rng.randf_range(0.8, 1.2)
		ring.append(root + Vector3(cos(a) * rr, dy, sin(a) * rr))
		# the tips are where the moon lands; the inside of the tree is dark
		ring_col.append(k.vary(col.lightened(0.16) if tip else col.darkened(0.1), 0.05))
	var n := ring.size()
	for j in n:
		var a := ring[j]
		var b := ring[(j + 1) % n]
		var c: Color = ring_col[j] if j % 2 == 0 else ring_col[(j + 1) % n]
		var mid := (a + b) * 0.5
		var outward := Vector3(mid.x - root.x, 0, mid.z - root.z).normalized()
		k.face(apex, a, b, c, outward + Vector3(0, 0.8, 0))
		k.face(under, a, b, c.darkened(0.35), outward * 0.3 + Vector3(0, -1, 0))

# --- the dead ---------------------------------------------------------------------------------------
static func _snag(k: Kit, s: Vector3) -> void:
	## a dead tree snapped off: no canopy, bark gone in places, a ragged break at the top, and a
	## few broken limbs. Against the fog this is the silhouette that says something happened here.
	var r := s.x
	var h := s.y * 0.78
	var path := _trunk_path(k, h, k.rng.randf_range(-7.0, 7.0), 0.0, 6)
	var grey := P.BARK.lerp(P.STONE, 0.35)
	_trunk(k, path, r * 0.16, r * 0.1, grey, 8)
	_break(k, path[path.size() - 1], r * 0.1, grey.lightened(0.25))
	for i in 5:
		var f := k.rng.randf_range(0.35, 0.92)
		var root := _point_on(path, f)
		var a := k.rng.randf_range(0.0, TAU)
		var up := k.rng.randf_range(-0.5, 0.6)
		var dir := Vector3(cos(a), up, sin(a)).normalized()
		var length := r * k.rng.randf_range(0.35, 0.95) * (1.2 - f * 0.5)
		var mid := root + dir * length * 0.55 + Vector3(0, -0.08, 0)
		k.tube(PackedVector3Array([root, mid, root + dir * length]), PackedFloat32Array([r * 0.045, r * 0.03, r * 0.012]),
			5, k.vary(grey, 0.06), Transform3D.IDENTITY, true, 0.1)

static func _break(k: Kit, at: Vector3, r: float, pale: Color) -> void:
	## the top of a snapped trunk: splinters, pale where the wood shows. One or two long slivers
	## and the rest short, all at the rim, so the break reads as torn and not as sharpened.
	var n := 8
	var tall := k.rng.randi_range(0, n - 1)
	for j in n:
		var a0 := TAU * float(j) / float(n)
		var a1 := TAU * float(j + 1) / float(n)
		var p0 := at + Vector3(cos(a0) * r, 0, sin(a0) * r)
		var p1 := at + Vector3(cos(a1) * r, 0, sin(a1) * r)
		var hgt := k.rng.randf_range(0.03, 0.14)
		if j == tall or j == (tall + 1) % n:
			hgt = k.rng.randf_range(0.5, 0.9)
		var tip := at + Vector3(cos((a0 + a1) * 0.5) * r * 0.85, hgt, sin((a0 + a1) * 0.5) * r * 0.85)
		k.face(p0, p1, tip, k.vary(pale, 0.1), Vector3(cos((a0 + a1) * 0.5), 0.6, sin((a0 + a1) * 0.5)))
		k.face(p0, p1, at + Vector3(0, 0.02, 0), pale.darkened(0.3), Vector3.UP)

static func _dead_tree(k: Kit, s: Vector3) -> void:
	## the bare trees where the paths part: a trunk and branches that fork twice, all bone and no
	## needle, weathered grey. Recursive, so every one is different.
	var h := s.y
	var r := maxf(s.x, 0.2)
	var grey := P.BARK.lerp(P.STONE, 0.45)
	var path := _trunk_path(k, h * 0.82, k.rng.randf_range(-5.0, 5.0), 0.0, 6)
	_trunk(k, path, r * 0.55, r * 0.14, grey, 7)
	for i in 6:
		var f := lerpf(0.4, 0.95, float(i) / 5.0) + k.rng.randf_range(-0.04, 0.04)
		var root := _point_on(path, f)
		var a := k.rng.randf_range(0.0, TAU) + float(i) * 2.4
		var dir := Vector3(cos(a), k.rng.randf_range(0.25, 0.9), sin(a)).normalized()
		_limb(k, root, dir, h * 0.28 * (1.15 - f * 0.6), r * 0.3 * (1.1 - f * 0.5), grey, 2)

static func _limb(k: Kit, root: Vector3, dir: Vector3, length: float, radius: float, col: Color, depth: int) -> void:
	var bend := Vector3(k.rng.randf_range(-0.3, 0.3), k.rng.randf_range(-0.15, 0.2), k.rng.randf_range(-0.3, 0.3))
	var mid := root + dir * length * 0.5 + bend * length * 0.2
	var end := root + (dir + bend * 0.5).normalized() * length
	k.tube(PackedVector3Array([root, mid, end]), PackedFloat32Array([radius, radius * 0.65, radius * 0.25]),
		5 if depth > 1 else 4, k.vary(col, 0.05), Transform3D.IDENTITY, true, 0.08)
	if depth <= 0:
		return
	for c in 2:
		var f := k.rng.randf_range(0.45, 0.85)
		var at := mid.lerp(end, f) if f > 0.5 else root.lerp(mid, f * 2.0)
		var side := dir.cross(Vector3.UP).normalized() * (1.0 if c == 0 else -1.0)
		var d := (dir + side * k.rng.randf_range(0.4, 0.9) + Vector3(0, k.rng.randf_range(0.0, 0.5), 0)).normalized()
		_limb(k, at, d, length * k.rng.randf_range(0.4, 0.6), radius * 0.5, col, depth - 1)

# --- the floor ----------------------------------------------------------------------------------------
static func _stump(k: Kit, s: Vector3) -> void:
	## cut or snapped; the pale ring on top is the only bright thing down there
	var r := s.x
	var h := s.y
	var sides := 9
	var rings := PackedVector3Array([Vector3.ZERO, Vector3(0, h * 0.15, 0), Vector3(0, h * 0.6, 0), Vector3(0, h, 0)])
	var radii := PackedFloat32Array([r * 1.35, r * 1.08, r * 0.98, r * 0.94])
	k.tube(rings, radii, sides, [P.BARK.darkened(0.3), P.BARK.darkened(0.1), P.BARK, P.BARK.lightened(0.05)], Transform3D.IDENTITY, false, 0.1)
	# the face: a pale disc with a darker heart and a ring of bark
	var top := Vector3(0, h, 0)
	var face_r := r * 0.86
	for j in sides:
		var a0 := TAU * float(j) / float(sides)
		var a1 := TAU * float(j + 1) / float(sides)
		var o0 := top + Vector3(cos(a0) * r * 0.94, 0, sin(a0) * r * 0.94)
		var o1 := top + Vector3(cos(a1) * r * 0.94, 0, sin(a1) * r * 0.94)
		var i0 := top + Vector3(cos(a0) * face_r, 0.01, sin(a0) * face_r)
		var i1 := top + Vector3(cos(a1) * face_r, 0.01, sin(a1) * face_r)
		k.quad(o0, o1, i1, i0, P.BARK.darkened(0.2), Vector3.UP)
		k.face(i0, i1, top + Vector3(0, 0.02, 0), k.vary(P.SAND.lightened(0.12), 0.05), Vector3.UP)
	# a root or two running into the ground
	for i in 3:
		var a := k.rng.randf_range(0.0, TAU)
		var d := Vector3(cos(a), 0, sin(a))
		k.tube(PackedVector3Array([d * r * 0.8 + Vector3(0, h * 0.2, 0), d * r * 1.6 + Vector3(0, 0.02, 0), d * r * 2.3 - Vector3(0, 0.05, 0)]),
			PackedFloat32Array([r * 0.28, r * 0.16, r * 0.05]), 5, P.BARK.darkened(0.25), Transform3D.IDENTITY, true, 0.1)

static func _log(k: Kit, s: Vector3) -> void:
	## a fallen trunk along its own length (x), half sunk, with its broken limbs and cut ends
	var r := s.x
	var length := s.y
	var n := 6
	var path := PackedVector3Array()
	var radii := PackedFloat32Array()
	var cols: Array = []
	for i in n:
		var f := float(i) / float(n - 1)
		path.append(Vector3(-length * 0.5 + length * f, r * 0.72 + k.rng.randf_range(-0.03, 0.03), k.rng.randf_range(-0.06, 0.06)))
		radii.append(lerpf(r, r * 0.72, f))
		cols.append(k.vary(P.BARK.darkened(0.12), 0.05))
	k.tube(path, radii, 8, cols, Transform3D.IDENTITY, false, 0.08)
	for end in [0, n - 1]:
		var c := path[end]
		var out := Vector3(-1 if end == 0 else 1, 0, 0)
		var rr := radii[end]
		for j in 8:
			var a0 := TAU * float(j) / 8.0
			var a1 := TAU * float(j + 1) / 8.0
			k.face(c + Vector3(0, cos(a0), sin(a0)) * rr, c + Vector3(0, cos(a1), sin(a1)) * rr, c + out * 0.01,
				P.SAND.darkened(0.05) if j % 2 == 0 else P.SAND.darkened(0.12), out)
	for i in 3:
		var at := _point_on(path, k.rng.randf_range(0.2, 0.85))
		var a := k.rng.randf_range(0.3, PI - 0.3)
		var d := Vector3(k.rng.randf_range(-0.3, 0.3), sin(a), cos(a)).normalized()
		k.tube(PackedVector3Array([at, at + d * r * 1.6]), PackedFloat32Array([r * 0.18, r * 0.05]), 4, P.BARK.darkened(0.2), Transform3D.IDENTITY, true)

static func _fern(k: Kit, s: Vector3) -> void:
	## five fronds from one crown, each a spine with leaflets that shrink toward the tip, arching
	## out and down. Flat shaded, so every leaflet catches the moon on its own.
	var length := s.x
	var h := s.y
	var fronds := 6
	for i in fronds:
		var a := TAU * float(i) / float(fronds) + k.rng.randf_range(-0.3, 0.3)
		var d := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-d.z, 0, d.x)
		var ln := length * k.rng.randf_range(0.75, 1.1)
		var rise := h * k.rng.randf_range(0.8, 1.15)
		var pts := PackedVector3Array()
		for j in 7:
			var f := float(j) / 6.0
			# up and out, then over: a frond is an arch, not a spike
			pts.append(d * ln * f + Vector3(0, rise * sin(f * PI * 0.8) - f * f * rise * 0.35, 0))
		var green := k.vary(P.MOSS.lightened(0.14), 0.06)
		for j in 6:
			var p0 := pts[j]
			var p1 := pts[j + 1]
			var w := ln * 0.2 * (1.0 - float(j) / 6.5)
			var mid := p0.lerp(p1, 0.5)
			for sg: float in [-1.0, 1.0]:
				var tip := mid + side * w * sg + (p1 - p0) * 0.35 - Vector3(0, w * 0.2, 0)
				k.face(p0, p1, tip, green.darkened(0.08 * j), Vector3.UP)
				k.face(p0, tip, p1, green.darkened(0.25), Vector3.DOWN)

static func _rock(k: Kit, s: Vector3, slot: String) -> void:
	## a stone: a lumpy, faceted blob sunk into the ground, with a darker skirt where it meets it.
	## rock_a is round, rock_b slabby, rock_c a small cluster.
	k.ground_ao = 0.5
	k.ground_fade = 0.25
	var base := P.STONE
	match slot:
		"rock_a":
			k.blob(Vector3(s.x * 0.5, s.y * 0.55, s.z * 0.5), Kit.at(Vector3(0, s.y * 0.3, 0), Vector3(0, k.rng.randf_range(0, 360), 0)),
				k.vary(base, 0.06), 2, 0.28, 1.5, true, P.MOSS.lightened(0.05))
		"rock_b":
			k.blob(Vector3(s.x * 0.62, s.y * 0.38, s.z * 0.45), Kit.at(Vector3(0, s.y * 0.18, 0), Vector3(k.rng.randf_range(-8, 8), k.rng.randf_range(0, 360), 12)),
				k.vary(base.darkened(0.08), 0.06), 2, 0.22, 2.2, true, P.MOSS)
		_:
			k.blob(Vector3(s.x * 0.5, s.y * 0.5, s.z * 0.45), Kit.at(Vector3(0, s.y * 0.25, 0), Vector3(0, k.rng.randf_range(0, 360), 0)),
				k.vary(base, 0.08), 1, 0.3, 1.8, true, P.MOSS)
			k.blob(Vector3(s.x * 0.22, s.y * 0.22, s.z * 0.2), Kit.at(Vector3(s.x * 0.45, s.y * 0.08, s.z * 0.1)),
				k.vary(base.darkened(0.1), 0.06), 1, 0.3, 2.0, true, P.MOSS)
