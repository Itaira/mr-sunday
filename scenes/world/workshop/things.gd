## Everything else, authored in code: the boat and its oars, the road (the fire, the signpost, the
## gate, the castle), the small things he is offered or finds, and the living world's furniture
## (the plane's seats, the kitchen's table and chairs).
extends Object

const P := preload("res://scripts/autoload/palette.gd")
const CABIN := preload("res://scenes/world/workshop/cabin.gd")

const SLOTS := ["boat", "signpost", "fire", "gate", "castle_far", "bread", "sandwich", "bag", "lantern",
	"seat", "kitchen_table", "kitchen_chair", "plate", "jacket"]

## where the oars pivot on the boat, and how long they are inboard of it (the handle's reach)
const OARLOCK := Vector3(0.74, 0.66, 1.25)
const OAR_INBOARD := 0.62

static func build(slot: String, k: Kit, s: Vector3) -> bool:
	match slot:
		"boat": _boat(k)
		"signpost": _signpost(k)
		"fire": _fire(k)
		"gate": _gate(k)
		"castle_far": _castle(k)
		"bread": _bread(k)
		"sandwich": _sandwich(k)
		"bag": _bag(k)
		"lantern": _lantern(k, Vector3.ZERO)
		"seat": _seat(k)
		"kitchen_table": _kitchen_table(k)
		"kitchen_chair": _kitchen_chair(k)
		"plate": _plate(k, s)
		"jacket": _jacket(k)
		_: return false
	return true

# --- the boat ------------------------------------------------------------------------------------------
static func _half_breadth(z: float) -> float:
	## the hull's plan: full amidships, a fine bow at -z, a wide transom at +z
	var f := (z + 2.1) / 4.1                  # 0 at the bow, 1 at the stern
	if f < 0.5:
		return 0.78 * pow(sin(f / 0.5 * PI * 0.5), 0.75)
	return lerpf(0.78, 0.5, pow((f - 0.5) / 0.5, 2.0))

static func _sheer(z: float) -> float:
	## the gunwale's height: it rises toward the bow
	var f := (z + 2.1) / 4.1
	return 0.62 + 0.2 * pow(1.0 - f, 2.5) + 0.04 * f * f

static func _hull_point(z: float, u: float, side: float) -> Vector3:
	## a point on the hull: u = 0 at the keel, 1 at the gunwale
	var b := _half_breadth(z)
	var sh := _sheer(z)
	var keel := 0.04 + 0.1 * pow(absf((z + 0.2) / 2.1), 3.0)   # a little rocker
	return Vector3(side * b * pow(u, 0.5), keel + (sh - keel) * pow(u, 1.5), z)

static func _boat(k: Kit) -> void:
	## a lapstrake rowing boat: five planks a side, each lapped over the one below so every seam is
	## a line of shadow; a stem at the bow, a transom at the stern, thwarts, floorboards, the
	## lantern on its pole at the bow. The oars are parts, pivoting in their oarlocks, so whoever
	## rows can move them.
	var wood := P.WOOD.darkened(0.42)
	var zs: Array = []
	var nz := 16
	for i in nz:
		zs.append(lerpf(-2.08, 2.0, float(i) / float(nz - 1)))
	var strakes := 5
	for side in [-1.0, 1.0]:
		for s in strakes:
			var col := k.vary(wood, 0.06)
			var outer: Array = []
			var inner: Array = []
			for z in zs:
				var ring_o := PackedVector3Array()
				var ring_i := PackedVector3Array()
				for c in 3:
					var u := (float(s) + float(c) * 0.5 * 1.08) / float(strakes)
					u = minf(u, 1.0)
					var p := _hull_point(z, u, side)
					# the lap: the bottom edge of each plank sits proud of the one below
					var lap := Vector3(side * 0.012 * (1.0 - float(c) * 0.5), 0, 0)
					ring_o.append(p + lap)
					ring_i.append(p + Vector3(side * -0.022, 0.0, 0))
				outer.append(ring_o)
				inner.append(ring_i)
			var wants_o: Array = []
			var wants_i: Array = []
			var cols: Array = []
			for i in zs.size():
				var dirs_o: Array = []
				var dirs_i: Array = []
				var z: float = zs[i]
				for c in 3:
					var p: Vector3 = (outer[i] as PackedVector3Array)[c]
					var d := p - Vector3(0, 0.75, z)
					dirs_o.append(d)
					dirs_i.append(-d)
				wants_o.append(dirs_o)
				wants_i.append(dirs_i)
				cols.append(col)
			# grid() joins rows; here a "row" is one z, so the strake is a strip along the boat
			k.grid(outer, false, cols, wants_o)
			k.grid(inner, false, cols.map(func(c): return (c as Color).darkened(0.15)), wants_i)
	# the gunwales: a rail along each top edge
	for side in [-1.0, 1.0]:
		var rail := PackedVector3Array()
		var radii := PackedFloat32Array()
		for z in zs:
			rail.append(_hull_point(z, 1.0, side) + Vector3(side * -0.005, 0.015, 0))
			radii.append(0.028)
		k.tube(rail, radii, 6, wood.darkened(0.2), Transform3D.IDENTITY, true, 0.0, Vector2(1.0, 0.7))
	# the stem, rising out of the keel at the bow; the keel under it all
	var stem := PackedVector3Array()
	var stem_r := PackedFloat32Array()
	for i in 5:
		var f := float(i) / 4.0
		stem.append(Vector3(0, lerpf(0.05, _sheer(-2.08) + 0.08, f), -2.08 - 0.06 * sin(f * PI * 0.5)))
		stem_r.append(0.035)
	k.tube(stem, stem_r, 6, wood.darkened(0.25))
	k.box(Vector3(0.07, 0.07, 3.9), Kit.at(Vector3(0, 0.02, 0.0)), wood.darkened(0.3), 0.01)
	# the transom: a flat board closing the stern
	var tz := 2.0
	var ring := PackedVector3Array()
	for c in 9:
		ring.append(_hull_point(tz, float(c) / 8.0, -1.0))
	for c in 9:
		ring.append(_hull_point(tz, float(8 - c) / 8.0, 1.0))
	var centre := Vector3(0, _sheer(tz) * 0.6, tz + 0.01)
	for j in ring.size() - 1:
		k.face(centre, ring[j] + Vector3(0, 0, 0.01), ring[j + 1] + Vector3(0, 0, 0.01), wood.darkened(0.1), Vector3(0, 0, 1))
		k.face(centre - Vector3(0, 0, 0.04), ring[j] - Vector3(0, 0, 0.03), ring[j + 1] - Vector3(0, 0, 0.03), wood.darkened(0.25), Vector3(0, 0, -1))
	# floorboards, and the two thwarts: his (-0.6) and the rower's (0.9)
	for i in 5:
		var x := -0.36 + i * 0.18
		k.box(Vector3(0.15, 0.025, 3.0), Kit.at(Vector3(x, 0.12 + absf(x) * 0.25, 0.1)), k.vary(wood.lightened(0.05), 0.05), 0.006)
	for z in [-0.6, 0.9]:
		var hb := _half_breadth(z) - 0.03
		k.box(Vector3(hb * 2.0, 0.045, 0.28), Kit.at(Vector3(0, 0.46, z)), k.vary(wood.lightened(0.08), 0.04), 0.012)
		for sx in [-1.0, 1.0]:
			k.box(Vector3(0.04, 0.34, 0.06), Kit.at(Vector3(sx * (hb - 0.02), 0.3, z)), wood.darkened(0.1), 0.008)
	# the oarlocks, and the lantern's pole at the bow with its crook
	k.mat = "iron"
	for sx in [-1.0, 1.0]:
		var ol := Vector3(sx * OARLOCK.x, OARLOCK.y, OARLOCK.z)
		k.tube(PackedVector3Array([ol + Vector3(0, -0.02, -0.05), ol + Vector3(0, 0.07, -0.05), ol + Vector3(0, 0.07, 0.05), ol + Vector3(0, -0.02, 0.05)]),
			PackedFloat32Array([0.01, 0.01, 0.01, 0.01]), 5, P.GRAPHITE, Transform3D.IDENTITY, false)
	k.mat = "matte"
	k.tube(PackedVector3Array([Vector3(0, 0.35, -1.9), Vector3(0, 1.28, -1.95), Vector3(0, 1.34, -2.02), Vector3(0, 1.3, -2.1)]),
		PackedFloat32Array([0.025, 0.022, 0.02, 0.018]), 6, wood.darkened(0.15))
	var lantern := k.part("lantern", Kit.at(Vector3(0, 1.3, -2.1)))
	_lantern(lantern, Vector3(0, -0.34, 0))
	# the oars, each a part pivoting at its oarlock. At rest they trail back and down into the water.
	for side in [-1.0, 1.0]:
		var oar := k.part("oar_l" if side < 0.0 else "oar_r", Kit.at(Vector3(side * OARLOCK.x, OARLOCK.y + 0.05, OARLOCK.z), Vector3(0, -side * 40.0, -side * 10.0)))
		oar_mesh(oar, side, wood.lightened(0.05))
	# no hull collision: the scenes that stand on the boat use their own seat nodes
	k.solid_box(Vector3(1.5, 0.6, 4.0), Kit.at(Vector3(0, 0.3, 0)))

static func oar_mesh(k: Kit, side: float, col: Color) -> void:
	## an oar lying along the part's x axis: the handle inboard (toward the centreline), the loom
	## through the oarlock at the origin, the blade out over the water
	var out := side
	k.tube(PackedVector3Array([Vector3(-out * OAR_INBOARD, 0, 0), Vector3(-out * (OAR_INBOARD - 0.12), 0, 0)]), PackedFloat32Array([0.018, 0.018]), 6, col.darkened(0.2))
	k.tube(PackedVector3Array([Vector3(-out * (OAR_INBOARD - 0.12), 0, 0), Vector3(0, 0, 0), Vector3(out * 1.2, 0, 0)]), PackedFloat32Array([0.026, 0.028, 0.02]), 6, col)
	k.box(Vector3(0.62, 0.012, 0.13), Kit.at(Vector3(out * 1.5, 0, 0)), col.lightened(0.05), 0.004)

# --- the road ---------------------------------------------------------------------------------------------
static func _signpost(k: Kit) -> void:
	## a post and two boards cut to points, nailed on at slightly wrong angles. nothing written on
	## them that the player can read from the path.
	var wood := P.WOOD.darkened(0.35)
	k.tube(PackedVector3Array([Vector3(0, -0.1, 0), Vector3(0.01, 1.2, 0), Vector3(-0.01, 2.35, 0.01)]), PackedFloat32Array([0.075, 0.07, 0.06]),
		7, [wood.darkened(0.25), wood, wood], Transform3D.IDENTITY, true, 0.06)
	for b in [[1.9, 6.0, 1.0], [1.55, -4.0, 1.0], [1.2, 9.0, -1.0]]:
		var y: float = b[0]
		var tilt: float = b[1]
		var dir: float = b[2]
		var len_ := 0.85
		var fr := Kit.at(Vector3(dir * 0.42, y, 0.07), Vector3(0, 0, tilt))
		var col := k.vary(wood.lightened(0.05), 0.07)
		var hw := len_ * 0.5
		var hh := 0.1
		var pts := [Vector3(-dir * hw, -hh, 0), Vector3(dir * (hw - 0.12), -hh, 0), Vector3(dir * hw, 0, 0), Vector3(dir * (hw - 0.12), hh, 0), Vector3(-dir * hw, hh, 0)]
		for zz in [0.02, -0.02]:
			for j in range(1, 4):
				k.face(pts[0] + Vector3(0, 0, zz), pts[j] + Vector3(0, 0, zz), pts[j + 1] + Vector3(0, 0, zz), col, Vector3(0, 0, zz), fr)
		for j in 5:
			var a: Vector3 = pts[j]
			var bb: Vector3 = pts[(j + 1) % 5]
			k.quad(a + Vector3(0, 0, 0.02), bb + Vector3(0, 0, 0.02), bb - Vector3(0, 0, 0.02), a - Vector3(0, 0, 0.02), col.darkened(0.2), (a + bb) * 0.5, fr)
		k.mat = "iron"
		k.box(Vector3(0.02, 0.02, 0.02), fr * Transform3D(Basis(), Vector3(-dir * 0.34, 0, 0.025)), P.GRAPHITE, 0.0)
		k.mat = "matte"
	k.solid_cylinder(0.08, 2.3, Transform3D.IDENTITY)

static func _fire(k: Kit) -> void:
	## a ring of stones, a teepee of split logs half burnt, embers, and the flame: three poses of it,
	## held on the world clock and swapped out of order, never tweened
	for i in 11:
		var a := TAU * float(i) / 11.0
		k.blob(Vector3(0.13, 0.1, 0.11), Kit.at(Vector3(cos(a) * 0.52, 0.05, sin(a) * 0.52), Vector3(0, -rad_to_deg(a), 0)), k.vary(P.STONE.darkened(0.25), 0.08), 1, 0.25, 2.0, true)
	var char_ := P.BARK.darkened(0.55)
	for i in 5:
		var a := TAU * float(i) / 5.0 + 0.3
		var foot := Vector3(cos(a) * 0.36, 0.03, sin(a) * 0.36)
		CABIN.log_between(k, foot, Vector3(cos(a) * 0.06, 0.48, sin(a) * 0.06), 0.045, [char_, P.BARK.darkened(0.2)][i % 2])
	CABIN.log_between(k, Vector3(-0.4, 0.06, 0.22), Vector3(0.35, 0.05, 0.3), 0.05, P.BARK.darkened(0.3))
	# the embers: a low glowing bed
	var embers := k.part("embers", Kit.at(Vector3(0, 0.03, 0)))
	embers.material("glow", Kit.glow(P.TALLOW.darkened(0.25), 1.6))
	embers.mat = "glow"
	embers.ao = 0.0
	embers.blob(Vector3(0.24, 0.05, 0.24), Transform3D.IDENTITY, Color.WHITE, 1, 0.4, 2.5, true)
	# the flame, three poses
	for f in 3:
		var fl := k.part("flame#%d" % f, Kit.at(Vector3(0, 0.08, 0)))
		fl.material("glow", Kit.glow(P.TALLOW.lightened(0.25), 2.6))
		fl.mat = "glow"
		fl.ao = 0.0
		for t in 4:
			var a := TAU * float(t) / 4.0 + f * 0.7
			var r := 0.1 + 0.03 * ((t + f) % 2)
			var h := 0.4 + 0.25 * fl.rng.randf() + (0.2 if t == f % 4 else 0.0)
			var base := Vector3(cos(a) * r * 0.6, 0, sin(a) * r * 0.6)
			var lean := Vector3(fl.rng.randf_range(-0.06, 0.06), 0, fl.rng.randf_range(-0.06, 0.06))
			fl.tube(PackedVector3Array([base, base + Vector3(0, h * 0.45, 0) + lean * 0.5, base + Vector3(0, h, 0) + lean]),
				PackedFloat32Array([0.07, 0.05, 0.0]), 5, Color.WHITE, Transform3D.IDENTITY, false)

static func _gate(k: Kit) -> void:
	## two trunks for posts, barely squared, and a crossbar lashed across them. A child painted
	## HEAVEN on it; the scene hangs that label, in the child's hand, whatever the model is.
	var wood := P.WOOD.darkened(0.5)
	for x in [-1.8, 1.8]:
		k.tube(PackedVector3Array([Vector3(x, -0.2, 0), Vector3(x + 0.02, 2.0, 0.01), Vector3(x - 0.02, 4.35, 0)]),
			PackedFloat32Array([0.2, 0.17, 0.15]), 8, [wood.darkened(0.2), wood, wood], Transform3D.IDENTITY, true, 0.06)
	k.box(Vector3(4.4, 0.4, 0.14), Kit.at(Vector3(0, 4.0, 0.12), Vector3(0, 0, 1.2)), k.vary(wood.lightened(0.08), 0.03), 0.03)
	for x in [-1.8, 1.8]:
		for j in 3:
			k.tube(PackedVector3Array([Vector3(x - 0.2, 3.85 + j * 0.1, 0.2), Vector3(x + 0.2, 3.9 + j * 0.1, 0.2)]), PackedFloat32Array([0.014, 0.014]), 4, P.SAND.darkened(0.3))
	k.solid_box(Vector3(0.36, 4.3, 0.36), Kit.at(Vector3(-1.8, 2.15, 0)))
	k.solid_box(Vector3(0.36, 4.3, 0.36), Kit.at(Vector3(1.8, 2.15, 0)))

static func _castle(k: Kit) -> void:
	## the castle marked HEAVEN, far off and unlit: one black shape against the fog. Towers of
	## different heights, pointed roofs, a curtain wall with teeth. All silhouette, no light.
	k.mat = "unlit"
	k.ao = 0.0
	k.ground_ao = 0.0
	var black := P.NIGHT.darkened(0.7)
	k.box(Vector3(34.0, 12.0, 8.0), Kit.at(Vector3(0, 6.0, 0)), black)
	for i in 17:
		k.box(Vector3(1.0, 1.4, 8.2), Kit.at(Vector3(-16.0 + i * 2.0, 12.7, 0)), black)
	var towers := [[-15.0, 20.0, 3.4], [-9.0, 30.0, 2.8], [-2.0, 26.0, 4.4], [4.5, 38.0, 3.2], [11.0, 23.0, 3.0], [16.0, 17.0, 2.6]]
	for t in towers:
		var x: float = t[0]
		var h: float = t[1]
		var r: float = t[2]
		var z := sin(x * 0.7) * 3.0
		k.cylinder(r, r * 0.92, h, 8, Kit.at(Vector3(x, 0, z)), black)
		k.cylinder(r * 1.12, r * 1.12, 1.2, 8, Kit.at(Vector3(x, h, z)), black)
		k.cylinder(r * 1.15, 0.0, r * 3.2, 8, Kit.at(Vector3(x, h + 1.2, z)), black, false)
	# one thin spire, too tall to stand up
	k.cylinder(0.9, 0.0, 22.0, 6, Kit.at(Vector3(4.5, 38.0 + 10.0, sin(4.5 * 0.7) * 3.0)), black, false)

# --- small things ------------------------------------------------------------------------------------------
static func _bread(k: Kit) -> void:
	## a round loaf, scored across the top, the crust darker underneath
	k.smooth = true
	k.blob(Vector3(0.15, 0.075, 0.1), Kit.at(Vector3(0, 0.065, 0)), P.KITCHEN.lightened(0.1), 2, 0.08, 3.0, true, P.KITCHEN.darkened(0.3))
	k.smooth = false
	for i in 3:
		var x := -0.07 + i * 0.07
		var y := 0.065 + 0.072 * sqrt(maxf(0.0, 1.0 - pow(x / 0.15, 2.0))) - 0.004
		k.box(Vector3(0.01, 0.006, 0.1), Kit.at(Vector3(x, y, 0), Vector3(0, 25, 0)), P.KITCHEN.lightened(0.35), 0.0)

static func _sandwich(k: Kit) -> void:
	## on a plate, untouched
	_plate(k, Vector3(0.25, 0.02, 0.25))
	k.smooth = true
	for y in [0.028, 0.068]:
		k.box(Vector3(0.14, 0.018, 0.13), Kit.at(Vector3(0, y, 0), Vector3(0, 12, 0)), P.PAPER_DEEP.darkened(0.08), 0.008)
	k.box(Vector3(0.145, 0.016, 0.135), Kit.at(Vector3(0.003, 0.047, 0), Vector3(0, 14, 0)), P.GREEN.darkened(0.25), 0.006)
	k.box(Vector3(0.138, 0.01, 0.13), Kit.at(Vector3(-0.002, 0.057, 0.002), Vector3(0, 9, 0)), P.KITCHEN.darkened(0.2), 0.004)
	k.smooth = false

static func _plate(k: Kit, s: Vector3) -> void:
	var r := s.x * 0.5
	k.mat = "sheen"
	k.lathe(PackedVector2Array([Vector2(0.0, 0.004), Vector2(r * 0.55, 0.0), Vector2(r * 0.62, 0.006), Vector2(r * 0.98, 0.016),
		Vector2(r, 0.02), Vector2(r * 0.96, 0.02), Vector2(r * 0.6, 0.01), Vector2(0.0, 0.01)]), 20, Transform3D.IDENTITY, P.PAPER.darkened(0.08))
	k.mat = "matte"

static func _bag(k: Kit) -> void:
	## his bag: a soft holdall, the flap buckled, a handle, a strap. what he packed to fly to her.
	var col := P.BROWN_PAPER.darkened(0.35)
	k.smooth = true
	k.mat = "cloth"
	k.box(Vector3(0.48, 0.3, 0.26), Kit.at(Vector3(0, 0.15, 0)), col, 0.08)
	k.box(Vector3(0.42, 0.04, 0.27), Kit.at(Vector3(0, 0.3, 0.005)), col.darkened(0.1), 0.02)
	k.smooth = false
	k.mat = "matte"
	for x in [-0.12, 0.12]:
		k.box(Vector3(0.04, 0.2, 0.012), Kit.at(Vector3(x, 0.2, 0.134)), col.darkened(0.25), 0.003)
		k.mat = "iron"
		k.box(Vector3(0.05, 0.035, 0.012), Kit.at(Vector3(x, 0.13, 0.14)), P.KITCHEN.darkened(0.3), 0.004)
		k.mat = "matte"
	k.tube(PackedVector3Array([Vector3(-0.1, 0.3, 0), Vector3(-0.08, 0.4, 0), Vector3(0.08, 0.4, 0), Vector3(0.1, 0.3, 0)]), PackedFloat32Array([0.014, 0.014, 0.014, 0.014]), 6, col.darkened(0.2))
	k.solid_box(Vector3(0.5, 0.34, 0.3), Kit.at(Vector3(0, 0.17, 0)))

static func _lantern(k: Kit, at: Vector3) -> void:
	## a hurricane lantern: a wire frame, a glass globe that glows cold, a bail to hang it by
	k.mat = "iron"
	k.cylinder(0.08, 0.08, 0.04, 10, Kit.at(at), P.GRAPHITE.darkened(0.2))
	k.cylinder(0.05, 0.075, 0.05, 10, Kit.at(at + Vector3(0, 0.25, 0)), P.GRAPHITE.darkened(0.2))
	for i in 4:
		var a := TAU * float(i) / 4.0 + PI * 0.25
		k.tube(PackedVector3Array([at + Vector3(cos(a) * 0.075, 0.04, sin(a) * 0.075), at + Vector3(cos(a) * 0.08, 0.14, sin(a) * 0.08), at + Vector3(cos(a) * 0.06, 0.25, sin(a) * 0.06)]),
			PackedFloat32Array([0.005, 0.005, 0.005]), 4, P.GRAPHITE, Transform3D.IDENTITY, false)
	k.tube(PackedVector3Array([at + Vector3(-0.06, 0.3, 0), at + Vector3(-0.03, 0.36, 0), at + Vector3(0.03, 0.36, 0), at + Vector3(0.06, 0.3, 0)]),
		PackedFloat32Array([0.005, 0.005, 0.005, 0.005]), 4, P.GRAPHITE, Transform3D.IDENTITY, false)
	k.mat = "glass_cold"
	k.material("glass_cold", Kit.glow(P.COLD.lightened(0.15), 2.0))
	var ao := k.ao
	k.ao = 0.0
	k.lathe(PackedVector2Array([Vector2(0.0, 0.04), Vector2(0.045, 0.045), Vector2(0.065, 0.13), Vector2(0.045, 0.22), Vector2(0.0, 0.25)]), 10, Kit.at(at), Color.WHITE)
	k.ao = ao
	k.mat = "matte"

# --- the living world ------------------------------------------------------------------------------------------
static func _seat(k: Kit) -> void:
	## an airline seat, airline blue. the back is at +z (the scene turns it to face the nose), with
	## a paper headrest cover, armrests, a tray latch, a leg frame, the belt lying on the cushion.
	var blue := P.AIRLINE
	var dark := P.AIRLINE.darkened(0.45)
	var frame := P.ENAMEL.darkened(0.35)
	k.smooth = true
	k.mat = "cloth"
	k.box(Vector3(0.46, 0.12, 0.48), Kit.at(Vector3(0, 0.44, -0.01), Vector3(-3, 0, 0)), blue, 0.05)
	k.box(Vector3(0.46, 0.72, 0.12), Kit.at(Vector3(0, 0.84, 0.22), Vector3(-8, 0, 0)), blue, 0.05)
	k.box(Vector3(0.44, 0.1, 0.1), Kit.at(Vector3(0, 1.14, 0.26), Vector3(-8, 0, 0)), dark, 0.04)
	k.smooth = false
	k.mat = "matte"
	k.box(Vector3(0.3, 0.14, 0.006), Kit.at(Vector3(0, 1.1, 0.199), Vector3(-8, 0, 0)), P.PAPER.darkened(0.15), 0.0)
	k.mat = "sheen"
	k.box(Vector3(0.44, 0.62, 0.03), Kit.at(Vector3(0, 0.84, 0.3), Vector3(-8, 0, 0)), P.ENAMEL.darkened(0.2), 0.012)    # the shell behind
	k.box(Vector3(0.36, 0.02, 0.04), Kit.at(Vector3(0, 0.92, 0.32), Vector3(-8, 0, 0)), P.ENAMEL.darkened(0.45), 0.004)
	for x in [-0.25, 0.25]:
		k.box(Vector3(0.05, 0.05, 0.42), Kit.at(Vector3(x, 0.62, 0.02)), frame, 0.015)
		k.box(Vector3(0.04, 0.18, 0.04), Kit.at(Vector3(x, 0.52, 0.2)), frame, 0.01)
	k.mat = "iron"
	for x in [-0.18, 0.18]:
		k.box(Vector3(0.035, 0.36, 0.035), Kit.at(Vector3(x, 0.19, -0.14), Vector3(-10, 0, 0)), frame, 0.008)
		k.box(Vector3(0.035, 0.36, 0.035), Kit.at(Vector3(x, 0.19, 0.16), Vector3(10, 0, 0)), frame, 0.008)
		k.box(Vector3(0.03, 0.03, 0.46), Kit.at(Vector3(x, 0.03, 0.01)), frame, 0.006)
	k.mat = "matte"
	# the belt, lying open across the cushion
	for sx in [-1.0, 1.0]:
		k.box(Vector3(0.2, 0.006, 0.045), Kit.at(Vector3(sx * 0.13, 0.505, 0.06), Vector3(0, sx * 8.0, 0)), P.ENAMEL.darkened(0.5), 0.0)
	k.mat = "iron"
	k.box(Vector3(0.05, 0.012, 0.05), Kit.at(Vector3(0.01, 0.51, 0.06)), P.PAPER_MID, 0.004)
	k.mat = "matte"
	k.solid_box(Vector3(0.48, 0.42, 0.5), Kit.at(Vector3(0, 0.21, 0)))
	k.solid_box(Vector3(0.48, 0.7, 0.1), Kit.at(Vector3(0, 0.8, 0.22)))

static func _kitchen_table(k: Kit) -> void:
	## a 1970s kitchen table under a cloth that hangs over its edges; tapered legs
	var wood := P.WOOD.darkened(0.1)
	k.box(Vector3(1.3, 0.04, 0.9), Kit.at(Vector3(0, 0.72, 0)), wood, 0.01)
	for x in [-0.58, 0.58]:
		for z in [-0.38, 0.38]:
			k.tube(PackedVector3Array([Vector3(x, 0.0, z), Vector3(x, 0.7, z)]), PackedFloat32Array([0.018, 0.028]), 7, wood.darkened(0.15))
	# the cloth: flat on top, then a fall on every side, a little longer than the table
	k.smooth = true
	k.mat = "cloth"
	var cloth := P.CLOTH.lightened(0.14)
	var top := 0.745
	var ring_top := PackedVector3Array()
	var ring_edge := PackedVector3Array()
	var ring_hem := PackedVector3Array()
	var n := 32
	for j in n:
		var a := TAU * float(j) / float(n)
		var d := Vector2(cos(a), sin(a))
		var sq := 1.0 / maxf(absf(d.x) / 0.7, absf(d.y) / 0.5)          # a rounded rectangle
		var e := d * sq
		ring_top.append(Vector3(e.x * 0.94, top, e.y * 0.94))
		ring_edge.append(Vector3(e.x * 1.0, top - 0.02, e.y * 1.0))
		ring_hem.append(Vector3(e.x * 1.02, top - 0.2 - 0.03 * sin(a * 5.0), e.y * 1.02))
	k.loft([ring_hem, ring_edge, ring_top], cloth, Transform3D.IDENTITY, false, true)
	k.smooth = false
	k.mat = "matte"
	k.solid_box(Vector3(1.3, 0.75, 0.9), Kit.at(Vector3(0, 0.375, 0)))

static func _kitchen_chair(k: Kit) -> void:
	## a kitchen chair of the house, back at +z (the kitchen's own convention)
	var wood := P.WOOD.darkened(0.12)
	k.smooth = true
	k.box(Vector3(0.44, 0.045, 0.43), Kit.at(Vector3(0, 0.45, 0)), wood, 0.015)
	k.smooth = false
	for x in [-0.19, 0.19]:
		for z in [-0.18, 0.18]:
			k.tube(PackedVector3Array([Vector3(x * 1.06, 0.0, z * 1.06), Vector3(x, 0.44, z)]), PackedFloat32Array([0.016, 0.02]), 6, wood.darkened(0.1))
	for x in [-0.19, 0.19]:
		k.tube(PackedVector3Array([Vector3(x, 0.45, 0.19), Vector3(x, 0.92, 0.23)]), PackedFloat32Array([0.02, 0.017]), 6, wood.darkened(0.1))
	k.smooth = true
	k.box(Vector3(0.42, 0.14, 0.03), Kit.at(Vector3(0, 0.84, 0.22), Vector3(6, 0, 0)), wood, 0.012)
	k.smooth = false
	k.tube(PackedVector3Array([Vector3(-0.19, 0.62, 0.2), Vector3(0.19, 0.62, 0.2)]), PackedFloat32Array([0.012, 0.012]), 5, wood.darkened(0.1))
	k.solid_box(Vector3(0.45, 0.45, 0.45), Kit.at(Vector3(0, 0.225, 0)))

static func _jacket(k: Kit) -> void:
	## a man's jacket over a chair back, not his size: shoulders, a collar, two sleeves hanging.
	## Lies in the xy plane facing +z, like the placeholder card it replaces.
	var col := P.FOG.lightened(0.12)
	k.smooth = true
	k.mat = "cloth"
	var rings: Array = []
	for i in 5:
		var f := float(i) / 4.0
		var y := lerpf(-0.02, 0.55, f)
		var hw := lerpf(0.25, 0.27, f) if f < 0.8 else lerpf(0.27, 0.12, (f - 0.8) / 0.2)
		rings.append(Kit.ellipse(Vector3(0, y, 0), hw, 0.06, 14))
	k.loft(rings, col, Transform3D.IDENTITY, true, true)
	k.box(Vector3(0.22, 0.06, 0.1), Kit.at(Vector3(0, 0.56, 0.0)), col.darkened(0.15), 0.025)
	for sx in [-1.0, 1.0]:
		k.tube(PackedVector3Array([Vector3(sx * 0.25, 0.5, 0.0), Vector3(sx * 0.29, 0.3, 0.03), Vector3(sx * 0.27, 0.02, 0.05)]),
			PackedFloat32Array([0.055, 0.048, 0.042]), 10, col.darkened(0.06))
	k.smooth = false
	k.mat = "matte"
	for i in 3:
		k.cylinder(0.01, 0.01, 0.006, 6, Kit.at(Vector3(0.03, 0.1 + i * 0.12, 0.06), Vector3(90, 0, 0)), P.INK)
