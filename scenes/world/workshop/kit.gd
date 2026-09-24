## Kit — the workbench. Meshes are built here, in code, instead of in Blender.
##
## A model is a GDScript function that calls a handful of primitives on a Kit: bevelled boxes,
## tubes swept along a path, lathed profiles, lofted rings, lumpy blobs. The Kit accumulates the
## triangles per material, bakes a cheap ambient occlusion into the vertex colours (faces that
## look at the ground are darker, so are the bottoms of things), and hands back an ArrayMesh.
##
## The art direction holds: no textures, no normal maps, one roughness per material. The detail is
## in the silhouette and in the light — so what a Kit is good at is *edges*: a bevel on every
## plank catches the moon, a log is a tube with a wobble in it, a tree tier has a ragged skirt.
## Every colour still comes from the Palette; the Kit only varies it a little per part, the way
## no two boards on a real wall are the same colour.
##
## Winding never has to be thought about: every face is oriented against a direction the
## primitive knows (away from a box's centre, away from a tube's spine, along a lathe profile's
## outward normal). A face wound backwards is invisible, and the island learned that once already.
class_name Kit
extends RefCounted

const P := preload("res://scripts/autoload/palette.gd")

## the frame every primitive is placed in, on top of its own transform
var xf := Transform3D.IDENTITY
## the current material, by key: "matte", "sheen", "iron", "cloth", "skin", "unlit", or one set
## with `material()`
var mat := "matte"
## baked occlusion: how dark a face pointing straight down gets (0 = no effect)
var ao := 0.5
## and how dark things get where they meet the ground, fading out over `ground_fade` metres
var ground_ao := 0.35
var ground_fade := 0.5
## flat faces (the island's look) or smooth normals (bodies, cloth)
var smooth := false
var rng := RandomNumberGenerator.new()
## collision: [Shape3D, Transform3D] pairs, in the model's frame
var shapes: Array = []
## named sub-models that stay separate nodes (a window pane that goes dark, a lid that opens)
var parts: Dictionary = {}          ## name -> [Kit, Transform3D]
## extra nodes that ride along with the model (a Label3D, a light's anchor)
var extras: Array = []

var _surf: Dictionary = {}          ## material key -> {v, n, c}
var _custom: Dictionary = {}        ## material key -> Material

static var _mats: Dictionary = {}

func _init(seed_v := 0) -> void:
	rng.seed = seed_v

# --- frames ------------------------------------------------------------------------------------
static func at(pos: Vector3, rot_deg := Vector3.ZERO, scl := Vector3.ONE) -> Transform3D:
	## a transform from a position, rotation in degrees (applied Y, then X, then Z) and scale
	var b := Basis.from_euler(rot_deg * (PI / 180.0), EULER_ORDER_YXZ).scaled(scl)
	return Transform3D(b, pos)

static func between(a: Vector3, b: Vector3, roll := 0.0) -> Transform3D:
	## a frame at `a` whose +Y points at `b`, for anything that spans two points
	var d := b - a
	var y := d.normalized() if d.length() > 0.0001 else Vector3.UP
	var ref := Vector3.FORWARD if absf(y.dot(Vector3.UP)) > 0.95 else Vector3.UP
	var x := ref.cross(y).normalized()
	var z := x.cross(y).normalized()
	var basis := Basis(x, y, z)
	if roll != 0.0:
		basis = basis * Basis(Vector3.UP, deg_to_rad(roll))
	return Transform3D(basis, a)

# --- colour --------------------------------------------------------------------------------------
func vary(c: Color, amount := 0.06) -> Color:
	## the same palette colour, a little lighter or darker: no two boards are alike
	var v := rng.randf_range(-amount, amount)
	return c.lightened(v) if v > 0.0 else c.darkened(-v)

# --- materials -----------------------------------------------------------------------------------
func material(key: String, m: Material) -> void:
	## register a material for this model only (a glow, a pane)
	_custom[key] = m

static func shared_material(key: String) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.resource_name = "workshop_" + key
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = Color.WHITE
	m.metallic = 0.0
	m.roughness = 0.95
	match key:
		"sheen":
			m.roughness = 0.55
		"iron":
			m.roughness = 0.5
			m.metallic = 0.45
		"cloth":
			m.roughness = 1.0
		"skin":
			m.roughness = 0.75
		"unlit":
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.disable_fog = true
	_mats[key] = m
	return m

static func glow(c: Color, energy := 2.2) -> StandardMaterial3D:
	## a thing that is its own light. Unshaded, so the colour IS the pixel; energy drives bloom.
	var m := StandardMaterial3D.new()
	m.resource_name = "workshop_glow"
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	return m

# --- the lowest level ------------------------------------------------------------------------------
func _s() -> Dictionary:
	if not _surf.has(mat):
		_surf[mat] = {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray()}
	return _surf[mat]

func face(a: Vector3, b: Vector3, c: Vector3, col: Color, want: Vector3, t := Transform3D.IDENTITY) -> void:
	## one flat triangle, turned so its normal agrees with `want` (in the same frame as a, b, c)
	var w := xf * t
	var pa := w * a
	var pb := w * b
	var pc := w * c
	var n := (pc - pa).cross(pb - pa)
	if n.length_squared() < 1e-14:
		return
	var ww := w.basis * want
	if n.dot(ww) < 0.0:
		var tmp := pb
		pb = pc
		pc = tmp
		n = -n
	n = n.normalized()
	var s := _s()
	s.v.append(pa); s.v.append(pb); s.v.append(pc)
	s.n.append(n); s.n.append(n); s.n.append(n)
	s.c.append(col); s.c.append(col); s.c.append(col)

func face_smooth(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3,
		ca: Color, cb: Color, cc: Color, t := Transform3D.IDENTITY) -> void:
	## one triangle with its own vertex normals; wound to agree with them
	var w := xf * t
	var nb_ := w.basis.inverse().transposed()
	var pa := w * a
	var pb := w * b
	var pc := w * c
	var wa := (nb_ * na).normalized()
	var wb := (nb_ * nb).normalized()
	var wc := (nb_ * nc).normalized()
	var fn := (pc - pa).cross(pb - pa)
	if fn.length_squared() < 1e-14:
		return
	var s := _s()
	if fn.dot(wa + wb + wc) < 0.0:
		s.v.append(pa); s.v.append(pc); s.v.append(pb)
		s.n.append(wa); s.n.append(wc); s.n.append(wb)
		s.c.append(ca); s.c.append(cc); s.c.append(cb)
	else:
		s.v.append(pa); s.v.append(pb); s.v.append(pc)
		s.n.append(wa); s.n.append(wb); s.n.append(wc)
		s.c.append(ca); s.c.append(cb); s.c.append(cc)

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, want: Vector3, t := Transform3D.IDENTITY) -> void:
	face(a, b, c, col, want, t)
	face(a, c, d, col, want, t)

# --- grids: the one shape tubes, lathes and lofts are all made of -----------------------------------
func grid(rows: Array, wrap: bool, cols: Array, wants: Array, t := Transform3D.IDENTITY) -> void:
	## rows: Array of PackedVector3Array, all the same length. Row i joins row i+1.
	## cols: one Color per row. wants: per row, either a Vector3 (a point the faces turn away
	## from — the spine of a tube) or an Array of Vector3 directions, one per point.
	if rows.size() < 2:
		return
	var n_pts: int = (rows[0] as PackedVector3Array).size()
	var segs := n_pts if wrap else n_pts - 1
	var normals: Array = []
	if smooth:
		normals = _grid_normals(rows, wrap, wants)
	for i in rows.size() - 1:
		var r0: PackedVector3Array = rows[i]
		var r1: PackedVector3Array = rows[i + 1]
		for j in segs:
			var j1 := (j + 1) % n_pts
			var a := r0[j]
			var b := r0[j1]
			var c := r1[j1]
			var d := r1[j]
			if smooth:
				var n0: PackedVector3Array = normals[i]
				var n1: PackedVector3Array = normals[i + 1]
				var c0: Color = cols[i]
				var c1: Color = cols[i + 1]
				face_smooth(a, b, c, n0[j], n0[j1], n1[j1], c0, c0, c1, t)
				face_smooth(a, c, d, n0[j], n1[j1], n1[j], c0, c1, c1, t)
			else:
				var centroid := (a + b + c + d) * 0.25
				var want := _want_at(wants, i, j, centroid)
				var col: Color = cols[i]
				face(a, b, c, col, want, t)
				face(a, c, d, col, want, t)

func _want_at(wants: Array, i: int, j: int, centroid: Vector3) -> Vector3:
	var w0 = wants[i]
	var w1 = wants[mini(i + 1, wants.size() - 1)]
	if w0 is Vector3:
		var spine: Vector3 = (w0 + w1) * 0.5
		return centroid - spine
	var d0: Array = w0
	var d1: Array = w1
	return (d0[j] as Vector3) + (d1[j] as Vector3)

func _grid_normals(rows: Array, wrap: bool, wants: Array) -> Array:
	var out: Array = []
	var n_rows := rows.size()
	var n_pts: int = (rows[0] as PackedVector3Array).size()
	for i in n_rows:
		var ns := PackedVector3Array()
		ns.resize(n_pts)
		var ri: PackedVector3Array = rows[i]
		var up: PackedVector3Array = rows[mini(i + 1, n_rows - 1)]
		var dn: PackedVector3Array = rows[maxi(i - 1, 0)]
		for j in n_pts:
			var jn := (j + 1) % n_pts if wrap else mini(j + 1, n_pts - 1)
			var jp := (j - 1 + n_pts) % n_pts if wrap else maxi(j - 1, 0)
			var du := ri[jn] - ri[jp]
			var dv := up[j] - dn[j]
			var n := du.cross(dv)
			var wi = wants[i]
			var want: Vector3 = (ri[j] - (wi as Vector3)) if wi is Vector3 else ((wi as Array)[j] as Vector3)
			if n.length_squared() < 1e-12:
				n = want
			if n.dot(want) < 0.0:
				n = -n
			ns[j] = n.normalized()
		out.append(ns)
	return out

# --- primitives ----------------------------------------------------------------------------------
func box(size: Vector3, t: Transform3D, col: Color, bevel := 0.0) -> void:
	## a box centred on t's origin. `bevel` chamfers every edge, which is what makes a plank read
	## as a plank under one hard light: the chamfer catches it.
	var h := size * 0.5
	var b := minf(bevel, minf(h.x, minf(h.y, h.z)) * 0.9)
	if b <= 0.0005:
		for ax in 3:
			for sgn in [-1.0, 1.0]:
				var n := Vector3.ZERO
				n[ax] = sgn
				var u := Vector3.ZERO
				u[(ax + 1) % 3] = h[(ax + 1) % 3]
				var v := Vector3.ZERO
				v[(ax + 2) % 3] = h[(ax + 2) % 3]
				var c := n * h[ax]
				quad(c - u - v, c + u - v, c + u + v, c - u + v, col, n, t)
		return
	var pts := {}
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			for sz in [-1, 1]:
				var s := Vector3(sx, sy, sz)
				pts[s] = [
					Vector3(sx * h.x, sy * (h.y - b), sz * (h.z - b)),
					Vector3(sx * (h.x - b), sy * h.y, sz * (h.z - b)),
					Vector3(sx * (h.x - b), sy * (h.y - b), sz * h.z)]
	# the six faces
	for ax in 3:
		for sg in [-1, 1]:
			var ring: Array = []
			for k in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				var s := Vector3.ZERO
				s[ax] = sg
				s[(ax + 1) % 3] = k[0]
				s[(ax + 2) % 3] = k[1]
				ring.append(pts[s][ax])
			var n := Vector3.ZERO
			n[ax] = sg
			quad(ring[0], ring[1], ring[2], ring[3], col, n, t)
	# the twelve chamfers
	for ax in 3:
		var a1 := (ax + 1) % 3
		var a2 := (ax + 2) % 3
		for s1 in [-1, 1]:
			for s2 in [-1, 1]:
				var lo := Vector3.ZERO
				lo[ax] = -1
				lo[a1] = s1
				lo[a2] = s2
				var hi := lo
				hi[ax] = 1
				var want := Vector3.ZERO
				want[a1] = s1
				want[a2] = s2
				quad(pts[lo][a1], pts[hi][a1], pts[hi][a2], pts[lo][a2], col, want, t)
	# the eight corners
	for s in pts:
		face(pts[s][0], pts[s][1], pts[s][2], col, s, t)

func plank(a: Vector3, b: Vector3, width: float, thick: float, col: Color, bevel := 0.012, roll := 0.0) -> void:
	## a board from a to b: width across, thickness along the frame's z
	var f := between(a, b, roll)
	f.origin = (a + b) * 0.5
	box(Vector3(width, a.distance_to(b), thick), f, col, bevel)

func tube(path: PackedVector3Array, radii: PackedFloat32Array, sides: int, col, t := Transform3D.IDENTITY,
		caps := true, wobble := 0.0, squash := Vector2.ONE) -> void:
	## a circle swept along a path (a branch, a log, an arm). `col` is a Color or one per point.
	## `wobble` roughens the radius per vertex, so a trunk is not a lathe. `squash` makes the
	## section an ellipse (x across, y along the frame's normal), for a limb or a flattened log.
	var n := path.size()
	if n < 2:
		return
	var frames := _frames(path)
	var rows: Array = []
	var cols: Array = []
	var wants: Array = []
	for i in n:
		var fr: Basis = frames[i]
		var ring := PackedVector3Array()
		for j in sides:
			var a := TAU * float(j) / float(sides)
			var r := radii[i] * (1.0 + (rng.randf_range(-wobble, wobble) if wobble > 0.0 else 0.0))
			ring.append(path[i] + fr.x * cos(a) * r * squash.x + fr.z * sin(a) * r * squash.y)
		rows.append(ring)
		cols.append(col[i] if col is Array or col is PackedColorArray else col)
		wants.append(path[i])
	grid(rows, true, cols, wants, t)
	if caps:
		var c0: Color = cols[0]
		var c1: Color = cols[n - 1]
		_cap(rows[0], path[0], path[0] - (path[1] - path[0]), c0, t)
		_cap(rows[n - 1], path[n - 1], path[n - 1] + (path[n - 1] - path[n - 2]), c1, t)

func _cap(ring: PackedVector3Array, centre: Vector3, outward_point: Vector3, col: Color, t: Transform3D) -> void:
	var want := outward_point - centre
	if smooth:
		var w := want.normalized()
		for j in ring.size():
			face_smooth(centre, ring[j], ring[(j + 1) % ring.size()], w, w, w, col, col, col, t)
	else:
		for j in ring.size():
			face(centre, ring[j], ring[(j + 1) % ring.size()], col, want, t)

func _frames(path: PackedVector3Array) -> Array:
	## parallel-transport frames: y along the path, x and z around it, with no sudden twist
	var out: Array = []
	var n := path.size()
	var tan0 := (path[1] - path[0]).normalized()
	var ref := Vector3.FORWARD if absf(tan0.dot(Vector3.UP)) > 0.95 else Vector3.UP
	var x := ref.cross(tan0).normalized()
	for i in n:
		var tn: Vector3
		if i == 0:
			tn = (path[1] - path[0]).normalized()
		elif i == n - 1:
			tn = (path[i] - path[i - 1]).normalized()
		else:
			tn = ((path[i + 1] - path[i]).normalized() + (path[i] - path[i - 1]).normalized()).normalized()
		x = (x - tn * x.dot(tn)).normalized()
		if x.length_squared() < 0.5:
			x = (Vector3.RIGHT if absf(tn.x) < 0.9 else Vector3.FORWARD).cross(tn).normalized()
		var z := x.cross(tn).normalized()
		out.append(Basis(x, tn, z))
	return out

func cylinder(r_bottom: float, r_top: float, h: float, sides: int, t: Transform3D, col: Color, caps := true, wobble := 0.0) -> void:
	## an upright tube from t's origin, h tall
	tube(PackedVector3Array([Vector3.ZERO, Vector3(0, h, 0)]), PackedFloat32Array([r_bottom, r_top]), sides, col, t, caps, wobble)

func lathe(profile: PackedVector2Array, sides: int, t: Transform3D, col, start_deg := 0.0, sweep_deg := 360.0) -> void:
	## a profile of (radius, height) points turned about Y: a lamp, a bowl, a loaf's end, a hat.
	## The profile's outward side is the one on its right as it climbs, so a bowl drawn up the
	## outside and back down the inside comes out with both faces the right way round.
	var n := profile.size()
	var full := is_equal_approx(sweep_deg, 360.0)
	var steps := sides if full else sides + 1
	var rows: Array = []
	var cols: Array = []
	var wants: Array = []
	for i in n:
		var ring := PackedVector3Array()
		var dirs: Array = []
		var d0 := profile[mini(i + 1, n - 1)] - profile[maxi(i - 1, 0)]
		var n2 := Vector2(d0.y, -d0.x).normalized()
		for j in steps:
			var a := deg_to_rad(start_deg + sweep_deg * float(j) / float(sides))
			var radial := Vector3(cos(a), 0, sin(a))
			ring.append(radial * profile[i].x + Vector3(0, profile[i].y, 0))
			dirs.append(radial * n2.x + Vector3.UP * n2.y)
		rows.append(ring)
		cols.append(col[i] if col is Array or col is PackedColorArray else col)
		wants.append(dirs)
	grid(rows, full, cols, wants, t)

func loft(rings: Array, col, t := Transform3D.IDENTITY, cap_bottom := false, cap_top := false, inward := false) -> void:
	## closed rings of points joined in order (a robe from shoulder to hem, a boat's hull).
	## The faces turn away from each ring's centre, or toward it with `inward`.
	var cols: Array = []
	var wants: Array = []
	var n := rings.size()
	for i in n:
		var ring: PackedVector3Array = rings[i]
		var c := Vector3.ZERO
		for p in ring:
			c += p
		c /= float(ring.size())
		if inward:
			var dirs: Array = []
			for p in ring:
				dirs.append(c - p)
			wants.append(dirs)
		else:
			wants.append(c)
		cols.append(col[i] if col is Array or col is PackedColorArray else col)
	grid(rings, true, cols, wants, t)
	if cap_bottom:
		var r0: PackedVector3Array = rings[0]
		var c0: Vector3 = _centre(r0)
		var r1c: Vector3 = _centre(rings[1])
		_cap(r0, c0, c0 + (c0 - r1c), cols[0], t)
	if cap_top:
		var rn: PackedVector3Array = rings[n - 1]
		var cn: Vector3 = _centre(rn)
		var rpc: Vector3 = _centre(rings[n - 2])
		_cap(rn, cn, cn + (cn - rpc), cols[n - 1], t)

static func _centre(ring: PackedVector3Array) -> Vector3:
	var c := Vector3.ZERO
	for p in ring:
		c += p
	return c / float(ring.size())

static func ellipse(centre: Vector3, rx: float, rz: float, sides: int, phase := 0.0, lumps := PackedFloat32Array()) -> PackedVector3Array:
	## a horizontal ring of points, for lofts. `lumps` scales the radius per point.
	var out := PackedVector3Array()
	for j in sides:
		var a := phase + TAU * float(j) / float(sides)
		var k := lumps[j] if j < lumps.size() else 1.0
		out.append(centre + Vector3(cos(a) * rx * k, 0, sin(a) * rz * k))
	return out

func blob(radii: Vector3, t: Transform3D, col: Color, detail := 1, lump := 0.0, lump_scale := 1.6, flat_bottom := false, col_low := Color(0, 0, 0, 0)) -> void:
	## an icosphere, pushed about by noise: a rock, a clump of needles, a head, a loaf.
	## `col_low`, if given, is blended in toward the bottom (moss under a stone, crust under bread).
	var verts: Array = []
	var tris: Array = []
	var ph := (1.0 + sqrt(5.0)) * 0.5
	for v in [Vector3(-1, ph, 0), Vector3(1, ph, 0), Vector3(-1, -ph, 0), Vector3(1, -ph, 0),
			Vector3(0, -1, ph), Vector3(0, 1, ph), Vector3(0, -1, -ph), Vector3(0, 1, -ph),
			Vector3(ph, 0, -1), Vector3(ph, 0, 1), Vector3(-ph, 0, -1), Vector3(-ph, 0, 1)]:
		verts.append((v as Vector3).normalized())
	tris = [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4],
		[11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9],
		[4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	for _d in detail:
		var mid := {}
		var nt: Array = []
		for tr in tris:
			var m: Array = []
			for e in 3:
				var i0: int = tr[e]
				var i1: int = tr[(e + 1) % 3]
				var key := Vector2i(mini(i0, i1), maxi(i0, i1))
				if not mid.has(key):
					verts.append(((verts[i0] as Vector3) + (verts[i1] as Vector3)).normalized())
					mid[key] = verts.size() - 1
				m.append(mid[key])
			nt.append([tr[0], m[0], m[2]])
			nt.append([tr[1], m[1], m[0]])
			nt.append([tr[2], m[2], m[1]])
			nt.append([m[0], m[1], m[2]])
		tris = nt
	var noise := FastNoiseLite.new()
	noise.seed = rng.randi()
	noise.frequency = 1.0
	var pos: Array = []
	for v in verts:
		var u: Vector3 = v
		var k := 1.0 + (noise.get_noise_3dv(u * lump_scale) * lump if lump > 0.0 else 0.0)
		var p := Vector3(u.x * radii.x, u.y * radii.y, u.z * radii.z) * k
		if flat_bottom and p.y < -radii.y * 0.35:
			p.y = -radii.y * 0.35 + (p.y + radii.y * 0.35) * 0.15
		pos.append(p)
	var use_low := col_low.a > 0.0
	var vcols: Array = []
	for p in pos:
		var q: Vector3 = p
		var tt := clampf(0.5 - q.y / (radii.y * 2.0), 0.0, 1.0)
		vcols.append(col.lerp(col_low, tt * tt) if use_low else col)
	if smooth:
		var acc: Array = []
		acc.resize(pos.size())
		for i in pos.size():
			acc[i] = Vector3.ZERO
		for tr in tris:
			var a: Vector3 = pos[tr[0]]
			var b: Vector3 = pos[tr[1]]
			var c: Vector3 = pos[tr[2]]
			var fn := (b - a).cross(c - a)
			for k in 3:
				acc[tr[k]] += fn
		for tr in tris:
			var na: Vector3 = acc[tr[0]]
			var nb: Vector3 = acc[tr[1]]
			var nc: Vector3 = acc[tr[2]]
			# a closed blob: normals point away from its centre
			if na.dot(pos[tr[0]]) < 0.0: na = -na
			if nb.dot(pos[tr[1]]) < 0.0: nb = -nb
			if nc.dot(pos[tr[2]]) < 0.0: nc = -nc
			face_smooth(pos[tr[0]], pos[tr[1]], pos[tr[2]], na.normalized(), nb.normalized(), nc.normalized(),
				vcols[tr[0]], vcols[tr[1]], vcols[tr[2]], t)
	else:
		for tr in tris:
			var a: Vector3 = pos[tr[0]]
			var b: Vector3 = pos[tr[1]]
			var c: Vector3 = pos[tr[2]]
			var cc: Color = (vcols[tr[0]] as Color).lerp(vcols[tr[1]], 0.5).lerp(vcols[tr[2]], 0.33)
			face(a, b, c, cc, (a + b + c) / 3.0, t)

# --- collision -----------------------------------------------------------------------------------
func solid_box(size: Vector3, t: Transform3D) -> void:
	var s := BoxShape3D.new()
	s.size = size
	shapes.append([s, xf * t])

func solid_cylinder(r: float, h: float, t: Transform3D) -> void:
	## upright, from t's origin
	var s := CylinderShape3D.new()
	s.radius = r
	s.height = h
	shapes.append([s, xf * t * Transform3D(Basis(), Vector3(0, h * 0.5, 0))])

func solid_capsule(r: float, h: float, t: Transform3D) -> void:
	var s := CapsuleShape3D.new()
	s.radius = r
	s.height = h
	shapes.append([s, xf * t * Transform3D(Basis(), Vector3(0, h * 0.5, 0))])

# --- parts ---------------------------------------------------------------------------------------
func part(name_: String, pivot: Transform3D) -> Kit:
	## a separate piece with its own node: build it around its pivot (the lid's hinge, the pane's
	## centre) and the scene can find it with Prop.part(name) and move it
	var k := Kit.new()
	k.rng.seed = rng.randi()
	k.ao = ao
	k.ground_ao = 0.0
	k.smooth = smooth
	k._custom = _custom
	parts[name_] = [k, xf * pivot]
	return k

# --- out -----------------------------------------------------------------------------------------
func arrays(key: String, ground_offset := 0.0) -> Array:
	## the finished arrays for one material, occlusion baked into the colours
	var s: Dictionary = _surf[key]
	var cols: PackedColorArray = s.c.duplicate()
	var v: PackedVector3Array = s.v
	var n: PackedVector3Array = s.n
	for i in v.size():
		var sky := 0.5 + 0.5 * n[i].y
		var k := lerpf(1.0 - ao, 1.0, sky)
		if ground_ao > 0.0 and ground_fade > 0.0:
			var g := clampf((v[i].y + ground_offset) / ground_fade, 0.0, 1.0)
			k *= lerpf(1.0 - ground_ao, 1.0, g)
		var c := cols[i]
		cols[i] = Color(c.r * k, c.g * k, c.b * k, c.a)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_COLOR] = cols
	return a

func keys() -> Array:
	return _surf.keys()

func mesh_material(key: String) -> Material:
	return _custom[key] if _custom.has(key) else shared_material(key)

func commit() -> ArrayMesh:
	var m := ArrayMesh.new()
	for key in _surf:
		if (_surf[key].v as PackedVector3Array).is_empty():
			continue
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays(key))
		m.surface_set_material(m.get_surface_count() - 1, mesh_material(key))
		m.surface_set_name(m.get_surface_count() - 1, key)
	return m

func triangle_count() -> int:
	var n := 0
	for key in _surf:
		n += (_surf[key].v as PackedVector3Array).size() / 3
	for p in parts:
		n += (parts[p][0] as Kit).triangle_count()
	return n
