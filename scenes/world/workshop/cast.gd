## The cast, built in code on Figure's rig. Who they are comes from the bible:
##
##   guide      Mr Sunday. A robed man with an oversized head of smooth bone — no eye sockets,
##              he has never looked at anything — under a wide hat. Barefoot. Rows the boat.
##   old_man    sits on the cabin floor in a coat; turns toward the door only unseen.
##   traveler   by the fire on the road, knees up, hands out to it; the cold lantern on her pack.
##   her        at the stove, her back to the room, stirring and swaying to what she hums.
##   attendant  the plane, standing, hands folded.
##   passenger  the plane, seated, asleep with his eyes open: perfectly still.
##   dog        low and dark. the witness. found in a new pose each time he looks back.
##
## In Hell heads are a little too big and bodies a little too small; the living world keeps
## normal proportions. Nobody has a face. Colours are the palette's, and dark.
extends Object

const P := preload("res://scripts/autoload/palette.gd")
const CABIN := preload("res://scenes/world/workshop/cabin.gd")
const THINGS := preload("res://scenes/world/workshop/things.gd")

const SLOTS := ["guide", "old_man", "traveler", "her", "attendant", "passenger", "dog"]

static func has(slot: String) -> bool:
	return SLOTS.has(slot)

static func make(slot: String, _size: Vector3) -> Figure:
	var f := Figure.new()
	f.name = "Figure"
	f.seed_ = absi(hash(slot)) % 10007
	var m := "idle"
	var still := false
	match slot:
		"guide":
			_guide(f)
		"old_man":
			_old_man(f)
			m = "sit_ground"
			still = true
		"traveler":
			_traveler(f)
			m = "warm"
		"her":
			_her(f)
			m = "stir"
		"attendant":
			_attendant(f)
			m = "clasp"
		"passenger":
			_passenger(f)
			m = "sit"
			still = true
		"dog":
			_dog(f)
			m = "stand"
		_:
			return null
	f.finish()
	f.play(m, still)
	return f

# --- body parts, in base units (a 1.7 m adult) --------------------------------------------------------------
static func _ring(y: float, rx: float, rz: float, z := 0.0, folds := 0.0, n := 18, fold_count := 7.0) -> PackedVector3Array:
	var lumps := PackedFloat32Array()
	for i in n:
		lumps.append(1.0 + folds * sin(float(i) / float(n) * TAU * fold_count))
	return Kit.ellipse(Vector3(0, y, z), rx, rz, n, 0.0, lumps)

static func _torso(f: Figure, rings: Array, col, cap_bottom := true, cap_top := true, mode := "along", bones := ["hips", "spine", "chest", "neck"], mat := "cloth") -> void:
	## rings: [y, rx, rz, z?, folds?] from bottom to top
	var k := f.piece(bones, mode, mat)
	var rr: Array = []
	for r in rings:
		rr.append(_ring(r[0], r[1], r[2], r[3] if r.size() > 3 else 0.0, r[4] if r.size() > 4 else 0.0))
	k.loft(rr, col, Transform3D.IDENTITY, cap_bottom, cap_top)

static func _arm(f: Figure, side: String, radii: Array, col, flare := 0.0) -> void:
	## shoulder to wrist, with enough rings for the elbow to bend cleanly. `flare` widens the cuff
	## into a sleeve (the Guide's robe).
	var x := -1.0 if side == "l" else 1.0
	var sh := f.j("upper_arm_" + side)
	var el := f.j("forearm_" + side)
	var wr := f.j("hand_" + side)
	var path := PackedVector3Array([sh + Vector3(-x * 0.07, -0.01, 0), sh, sh.lerp(el, 0.5), el, el.lerp(wr, 0.5), wr + (wr - el).normalized() * (0.03 + flare * 0.3)])
	var r := PackedFloat32Array([radii[0] * 0.7, radii[0], lerpf(radii[0], radii[1], 0.5), radii[1], lerpf(radii[1], radii[2], 0.5) + flare * 0.5, radii[2] + flare])
	var k := f.piece(["chest", "upper_arm_" + side, "forearm_" + side, "hand_" + side])
	k.tube(path, r, 12, col, Transform3D.IDENTITY, true)

static func _hand(f: Figure, side: String, col: Color, thin := false) -> void:
	var x := -1.0 if side == "l" else 1.0
	var wr := f.j("hand_" + side)
	var k := f.piece(["hand_" + side], "rigid", "skin")
	var w := 0.028 if thin else 0.036
	k.blob(Vector3(w, 0.07, 0.048), Kit.at(wr + Vector3(x * 0.005, -0.065, -0.01)), col, 2)
	k.blob(Vector3(0.016, 0.035, 0.016), Kit.at(wr + Vector3(-x * 0.012, -0.045, -0.045), Vector3(20, 0, 0)), col, 1)

static func _leg(f: Figure, side: String, radii: Array, col) -> void:
	var hip := f.j("thigh_" + side)
	var knee := f.j("shin_" + side)
	var ank := f.j("foot_" + side)
	var path := PackedVector3Array([hip + Vector3(0, 0.07, 0), hip, hip.lerp(knee, 0.5), knee, knee.lerp(ank, 0.5), ank])
	var r := PackedFloat32Array([radii[0] * 0.95, radii[0], lerpf(radii[0], radii[1], 0.45), radii[1], lerpf(radii[1], radii[2], 0.6), radii[2]])
	var k := f.piece(["hips", "thigh_" + side, "shin_" + side, "foot_" + side])
	k.tube(path, r, 12, col, Transform3D.IDENTITY, true)

static func _foot(f: Figure, side: String, col: Color, bare := false) -> void:
	var ank := f.j("foot_" + side)
	var k := f.piece(["foot_" + side], "rigid", "skin" if bare else "sheen")
	if bare:
		k.blob(Vector3(0.042, 0.03, 0.11), Kit.at(Vector3(ank.x, 0.03, -0.045)), col, 2)
	else:
		k.blob(Vector3(0.05, 0.045, 0.125), Kit.at(Vector3(ank.x, 0.042, -0.04)), col, 2, 0.0, 1.0, true)

static func _neck(f: Figure, r: float, col) -> void:
	var k := f.piece(["chest", "neck", "head"], "auto", "skin")
	k.tube(PackedVector3Array([f.j("neck") - Vector3(0, 0.04, 0), f.j("neck"), f.j("head") + Vector3(0, 0.03, 0)]), PackedFloat32Array([r * 1.2, r, r * 0.95]), 10, col, Transform3D.IDENTITY, false)

static func _head_centre(f: Figure) -> Vector3:
	return f.j("head") + Vector3(0, 0.105 * f.head_scale * 0.95, -0.005)

static func _head(f: Figure, col: Color, shape := Vector3(0.9, 1.1, 1.0)) -> void:
	## the head: smooth, and nothing on it. Never a face.
	var r := 0.105 * f.head_scale
	var k := f.piece(["head"], "rigid", "skin")
	k.blob(shape * r, Kit.at(_head_centre(f)), col, 3)

# --- the Guide --------------------------------------------------------------------------------------
static func _guide(f: Figure) -> void:
	f.human(1.85, 1.5)
	var robe := P.GRAPHITE.darkened(0.3)
	var bone := P.BONE.darkened(0.3)
	# under the robe: thin legs, bare feet on the ground ("it doesn't mind him")
	for s in ["l", "r"]:
		_leg(f, s, [0.06, 0.045, 0.035], bone.darkened(0.3))
		_foot(f, s, bone.darkened(0.1), true)
	# the robe: fitted from the shoulders to the waist, then falling in folds to the ankle
	_torso(f, [[0.9, 0.19, 0.14, 0.0, 0.02], [1.05, 0.165, 0.115], [1.2, 0.18, 0.12], [1.33, 0.215, 0.13], [1.42, 0.2, 0.115], [1.47, 0.08, 0.07]], robe, false, true)
	_torso(f, [[0.1, 0.33, 0.28, 0.02, 0.07], [0.35, 0.29, 0.24, 0.01, 0.06], [0.62, 0.23, 0.18, 0.0, 0.05], [0.8, 0.205, 0.16, 0.0, 0.03], [0.92, 0.19, 0.14, 0.0, 0.02]],
		[robe.darkened(0.25), robe.darkened(0.1), robe, robe, robe], true, false, "skirt", ["hips"])
	# a cowl bunched round the neck, falling down the back
	var cowl := f.piece(["chest", "neck"], "auto")
	cowl.tube(PackedVector3Array([Vector3(-0.13, 1.44, 0.02), Vector3(0, 1.47, 0.09), Vector3(0.13, 1.44, 0.02)]), PackedFloat32Array([0.05, 0.065, 0.05]), 10, robe.lightened(0.05))
	cowl.blob(Vector3(0.14, 0.11, 0.06), Kit.at(Vector3(0, 1.36, 0.12)), robe.darkened(0.05), 2)
	# a rope belt
	var belt := f.piece(["hips", "spine"], "along")
	belt.tube(_loop(1.02, 0.175, 0.125), _const(20, 0.014), 6, P.SAND.darkened(0.2), Transform3D.IDENTITY, false)
	# wide sleeves; thin bone hands
	for s in ["l", "r"]:
		_arm(f, s, [0.07, 0.065, 0.07], robe, 0.035)
		_hand(f, s, bone, true)
	_neck(f, 0.035, bone.darkened(0.1))
	# the head: too big, smooth bone, a little long at the back. no sockets, no mouth. nothing.
	_head(f, bone, Vector3(0.88, 1.08, 1.05))
	var hat := f.piece(["head"], "rigid", "cloth")
	var hc := _head_centre(f)
	CABIN.hat(hat, Kit.at(hc + Vector3(0, 0.105 * f.head_scale * 0.55, 0.01), Vector3(-4, 0, 3)), 1.35)

static func _loop(y: float, rx: float, rz: float, n := 20) -> PackedVector3Array:
	var pts := Kit.ellipse(Vector3(0, y, 0), rx, rz, n)
	pts.append(pts[0])
	return pts

static func _const(n: int, v: float) -> PackedFloat32Array:
	var a := PackedFloat32Array()
	for i in n + 1:
		a.append(v)
	return a

# --- the old man ------------------------------------------------------------------------------------
static func _old_man(f: Figure) -> void:
	f.human(1.62, 1.2)
	var coat := P.STONE.darkened(0.45)
	var trousers := P.NIGHT.lightened(0.08)
	var skin := P.PAPER_DARK.darkened(0.45)
	for s in ["l", "r"]:
		_leg(f, s, [0.075, 0.055, 0.045], trousers)
		_foot(f, s, P.BARK.darkened(0.4))
	# a coat too big for him, to the knee, hunched in
	_torso(f, [[0.9, 0.18, 0.14], [1.05, 0.17, 0.13], [1.2, 0.185, 0.14], [1.33, 0.2, 0.14, 0.02], [1.42, 0.19, 0.12, 0.02], [1.47, 0.08, 0.07]], coat, false, true)
	_torso(f, [[0.48, 0.25, 0.2, 0.0, 0.04], [0.7, 0.22, 0.17, 0.0, 0.03], [0.9, 0.18, 0.14]], coat.darkened(0.08), true, false, "auto", ["hips", "thigh_l", "thigh_r"])
	# a scarf wound twice
	var scarf := f.piece(["chest", "neck"], "auto")
	scarf.tube(_loop(1.46, 0.075, 0.07, 14), _const(14, 0.03), 8, P.KITCHEN.darkened(0.6), Transform3D.IDENTITY, false)
	scarf.tube(PackedVector3Array([Vector3(0.05, 1.45, -0.07), Vector3(0.07, 1.3, -0.14), Vector3(0.06, 1.15, -0.14)]), PackedFloat32Array([0.03, 0.028, 0.025]), 8, P.KITCHEN.darkened(0.6))
	for s in ["l", "r"]:
		_arm(f, s, [0.07, 0.06, 0.05], coat)
		_hand(f, s, skin)
	_neck(f, 0.045, skin)
	_head(f, skin, Vector3(0.9, 1.05, 1.0))

# --- the traveler ------------------------------------------------------------------------------------
static func _traveler(f: Figure) -> void:
	f.human(1.68, 1.2)
	var coat := P.BROWN_PAPER.darkened(0.55)
	var hood := P.BROWN_PAPER.darkened(0.45)
	var skin := P.PAPER_DARK.darkened(0.35)
	for s in ["l", "r"]:
		_leg(f, s, [0.075, 0.052, 0.042], P.NIGHT.lightened(0.1))
		_foot(f, s, P.BARK.darkened(0.3))
	_torso(f, [[0.9, 0.18, 0.13], [1.05, 0.16, 0.115], [1.2, 0.175, 0.125], [1.33, 0.19, 0.125], [1.42, 0.18, 0.11], [1.47, 0.07, 0.065]], coat, false, true)
	_torso(f, [[0.3, 0.26, 0.22, 0.0, 0.05], [0.6, 0.22, 0.17, 0.0, 0.04], [0.9, 0.18, 0.13]], coat.darkened(0.08), true, false, "auto", ["hips", "thigh_l", "thigh_r"])
	for s in ["l", "r"]:
		_arm(f, s, [0.065, 0.055, 0.045], coat)
		_hand(f, s, skin)
	_neck(f, 0.04, skin)
	_head(f, skin, Vector3(0.88, 1.05, 0.98))
	# the hood, up: a shell round the head, open at the front, so there is only shadow where a
	# face would be
	var h := f.piece(["head"], "rigid")
	var hc := _head_centre(f)
	var r := 0.105 * f.head_scale
	h.lathe(PackedVector2Array([Vector2(r * 1.1, -r * 0.9), Vector2(r * 1.2, 0.0), Vector2(r * 1.1, r * 0.8), Vector2(r * 0.6, r * 1.2), Vector2(0.0, r * 1.28)]),
		14, Kit.at(hc + Vector3(0, 0, 0.02)), hood, 300.0, 300.0)
	# the pack on her back (+z), a bedroll across its top, and the cold lantern hanging off it
	var pack := f.piece(["chest"], "rigid")
	pack.box(Vector3(0.3, 0.4, 0.18), Kit.at(Vector3(0, 1.2, 0.22)), P.BARK.darkened(0.2), 0.05)
	pack.box(Vector3(0.24, 0.12, 0.05), Kit.at(Vector3(0, 1.12, 0.32)), P.BARK.darkened(0.35), 0.02)
	pack.tube(PackedVector3Array([Vector3(-0.2, 1.44, 0.22), Vector3(0.2, 1.44, 0.22)]), PackedFloat32Array([0.065, 0.065]), 10, P.STONE.darkened(0.3))
	for x in [-0.1, 0.1]:
		pack.tube(PackedVector3Array([Vector3(x, 1.42, 0.12), Vector3(x * 1.3, 1.38, -0.05), Vector3(x * 1.4, 1.2, -0.1), Vector3(x * 1.2, 1.05, -0.02)]),
			PackedFloat32Array([0.018, 0.018, 0.018, 0.018]), 5, P.BARK.darkened(0.4), Transform3D.IDENTITY, false)
	var lantern := f.piece(["chest"], "rigid")
	lantern.ao = 0.0
	THINGS._lantern(lantern, Vector3(0.21, 0.98, 0.26))

# --- her ------------------------------------------------------------------------------------------------
static func _her(f: Figure) -> void:
	## faceless, and only ever seen from behind: so the back of her is where the detail goes —
	## the hair pinned up, the apron's bow, the cardigan's hem
	f.human(1.65, 1.0)
	var dress := P.PAPER_MID.darkened(0.25)
	var cardigan := P.PHOTOFADE.darkened(0.55)
	var skin := P.PAPER_SHADE.darkened(0.25)
	var hair := P.BARK.darkened(0.1)
	for s in ["l", "r"]:
		_leg(f, s, [0.07, 0.048, 0.035], P.PAPER_DARK.darkened(0.3))
		_foot(f, s, P.ENAMEL.darkened(0.4))
	_torso(f, [[0.9, 0.17, 0.13], [1.02, 0.145, 0.11], [1.18, 0.16, 0.12], [1.3, 0.175, 0.12], [1.4, 0.165, 0.1], [1.46, 0.06, 0.055]], cardigan, false, true)
	_torso(f, [[0.42, 0.25, 0.21, 0.0, 0.04], [0.65, 0.22, 0.18, 0.0, 0.03], [0.88, 0.18, 0.14], [0.98, 0.17, 0.13]], dress, true, false, "skirt", ["hips"])
	# the apron: its strings round the waist and a bow at the small of the back
	var apron := f.piece(["hips", "spine"], "along")
	apron.tube(_loop(1.0, 0.172, 0.132), _const(20, 0.01), 6, P.CLOTH.darkened(0.15), Transform3D.IDENTITY, false)
	for sx in [-1.0, 1.0]:
		apron.blob(Vector3(0.05, 0.028, 0.018), Kit.at(Vector3(sx * 0.045, 1.0, 0.14), Vector3(0, 0, sx * 20.0)), P.CLOTH.darkened(0.15), 1)
		apron.tube(PackedVector3Array([Vector3(sx * 0.01, 1.0, 0.14), Vector3(sx * 0.03, 0.9, 0.15), Vector3(sx * 0.05, 0.8, 0.15)]), PackedFloat32Array([0.012, 0.011, 0.01]), 5, P.CLOTH.darkened(0.15))
	for s in ["l", "r"]:
		_arm(f, s, [0.06, 0.05, 0.04], cardigan)
		_hand(f, s, skin)
	_neck(f, 0.04, skin)
	_head(f, skin, Vector3(0.86, 1.05, 0.98))
	# hair: a shell over the back and top of the head, pinned into a low bun
	var hr := f.piece(["head"], "rigid")
	var hc := _head_centre(f)
	var r := 0.105 * f.head_scale
	hr.blob(Vector3(r * 0.95, r * 1.1, r * 1.03), Kit.at(hc + Vector3(0, 0.012, 0.012)), hair, 2, 0.05, 3.0)
	hr.blob(Vector3(r * 0.5, r * 0.42, r * 0.4), Kit.at(hc + Vector3(0, -r * 0.55, r * 0.95)), hair.darkened(0.1), 2, 0.1, 4.0)

# --- the plane --------------------------------------------------------------------------------------------
static func _attendant(f: Figure) -> void:
	f.human(1.72, 1.0)
	var uniform := P.AIRLINE.darkened(0.45)
	var skin := P.PAPER_SHADE.darkened(0.3)
	for s in ["l", "r"]:
		_leg(f, s, [0.068, 0.046, 0.034], P.PAPER_DARK.darkened(0.35))
		_foot(f, s, P.NIGHT)
	_torso(f, [[0.88, 0.17, 0.13], [1.02, 0.145, 0.11], [1.18, 0.16, 0.12], [1.3, 0.175, 0.12], [1.4, 0.17, 0.1], [1.46, 0.06, 0.055]], uniform, false, true)
	_torso(f, [[0.5, 0.18, 0.15], [0.72, 0.19, 0.15], [0.88, 0.17, 0.13]], uniform.darkened(0.15), true, false, "skirt", ["hips"])
	var scarf := f.piece(["chest", "neck"], "auto")
	scarf.tube(_loop(1.44, 0.07, 0.065, 14), _const(14, 0.02), 6, P.PAPER.darkened(0.15), Transform3D.IDENTITY, false)
	scarf.blob(Vector3(0.04, 0.03, 0.015), Kit.at(Vector3(0.03, 1.4, -0.08)), P.PAPER.darkened(0.15), 1)
	for s in ["l", "r"]:
		_arm(f, s, [0.058, 0.048, 0.038], uniform)
		_hand(f, s, skin)
	_neck(f, 0.038, skin)
	_head(f, skin)
	var hr := f.piece(["head"], "rigid")
	var hc := _head_centre(f)
	var r := 0.105
	hr.blob(Vector3(r * 0.95, r * 1.08, r * 1.02), Kit.at(hc + Vector3(0, 0.014, 0.012)), P.INK, 2)
	hr.blob(Vector3(r * 0.45, r * 0.45, r * 0.4), Kit.at(hc + Vector3(0, r * 0.2, r * 0.95)), P.INK, 2)
	hr.cylinder(r * 0.6, r * 0.62, r * 0.45, 14, Kit.at(hc + Vector3(0.02, r * 0.85, -0.01), Vector3(-8, 0, 6)), uniform.lightened(0.05))

static func _passenger(f: Figure) -> void:
	f.human(1.78, 1.0)
	var suit := P.FOG.darkened(0.2)
	var skin := P.PAPER_SHADE.darkened(0.35)
	for s in ["l", "r"]:
		_leg(f, s, [0.08, 0.058, 0.048], suit.darkened(0.15))
		_foot(f, s, P.NIGHT)
	_torso(f, [[0.86, 0.18, 0.13], [1.05, 0.17, 0.12], [1.2, 0.185, 0.13], [1.33, 0.205, 0.13], [1.42, 0.2, 0.11], [1.47, 0.07, 0.065]], suit, true, true)
	var collar := f.piece(["chest", "neck"], "auto")
	collar.tube(_loop(1.46, 0.062, 0.058, 14), _const(14, 0.018), 6, P.PAPER.darkened(0.2), Transform3D.IDENTITY, false)
	for s in ["l", "r"]:
		_arm(f, s, [0.068, 0.058, 0.048], suit)
		_hand(f, s, skin)
	_neck(f, 0.045, skin)
	_head(f, skin)
	var hr := f.piece(["head"], "rigid")
	hr.blob(Vector3(0.1, 0.1, 0.105), Kit.at(_head_centre(f) + Vector3(0, 0.03, 0.01)), P.INK.lightened(0.05), 2)

# --- the dog ----------------------------------------------------------------------------------------------
static func _zring(c: Vector3, rx: float, ry: float, n := 14) -> PackedVector3Array:
	## a ring standing across the z axis: a section through a four-legged body
	var out := PackedVector3Array()
	for i in n:
		var a := TAU * float(i) / float(n)
		out.append(c + Vector3(cos(a) * rx, sin(a) * ry, 0))
	return out

static func _dog(f: Figure) -> void:
	f.dog(1.0)
	var coat := P.BARK.darkened(0.45)
	var pale := P.BARK.darkened(0.1)
	var body := f.piece(["hips", "spine", "chest"], "along")
	body.loft([_zring(Vector3(0, 0.5, 0.38), 0.07, 0.08), _zring(Vector3(0, 0.49, 0.3), 0.11, 0.12), _zring(Vector3(0, 0.5, 0.12), 0.11, 0.11),
		_zring(Vector3(0, 0.49, -0.05), 0.12, 0.13), _zring(Vector3(0, 0.47, -0.2), 0.12, 0.16), _zring(Vector3(0, 0.5, -0.3), 0.1, 0.12)],
		[coat, coat, coat, coat, coat.lightened(0.05), coat], Transform3D.IDENTITY, true, true)
	var neck := f.piece(["chest", "neck", "head"], "auto")
	neck.tube(PackedVector3Array([Vector3(0, 0.5, -0.26), Vector3(0, 0.58, -0.34), Vector3(0, 0.67, -0.42)]), PackedFloat32Array([0.09, 0.075, 0.065]), 12, coat)
	var head := f.piece(["head"], "rigid", "skin")
	head.blob(Vector3(0.075, 0.07, 0.085), Kit.at(Vector3(0, 0.69, -0.46)), coat, 2)
	head.blob(Vector3(0.04, 0.038, 0.075), Kit.at(Vector3(0, 0.66, -0.56), Vector3(8, 0, 0)), pale.darkened(0.2), 2)
	head.blob(Vector3(0.018, 0.014, 0.012), Kit.at(Vector3(0, 0.67, -0.63)), P.NIGHT, 1)
	# ears: one up, one fallen over
	head.blob(Vector3(0.028, 0.05, 0.014), Kit.at(Vector3(-0.05, 0.75, -0.44), Vector3(0, 0, 25)), coat.darkened(0.1), 1)
	head.blob(Vector3(0.028, 0.05, 0.014), Kit.at(Vector3(0.06, 0.72, -0.44), Vector3(0, 10, -75)), coat.darkened(0.1), 1)
	for s in ["l", "r"]:
		var x := -1.0 if s == "l" else 1.0
		var fl := f.piece(["chest", "fleg_" + s, "fshin_" + s, "fpaw_" + s])
		fl.tube(PackedVector3Array([Vector3(x * 0.08, 0.5, -0.22), Vector3(x * 0.09, 0.45, -0.22), Vector3(x * 0.09, 0.26, -0.2), Vector3(x * 0.09, 0.05, -0.21)]),
			PackedFloat32Array([0.06, 0.05, 0.03, 0.025]), 10, coat)
		var bl := f.piece(["hips", "bleg_" + s, "bshin_" + s, "bpaw_" + s])
		bl.tube(PackedVector3Array([Vector3(x * 0.08, 0.5, 0.26), Vector3(x * 0.09, 0.44, 0.28), Vector3(x * 0.09, 0.24, 0.24), Vector3(x * 0.09, 0.07, 0.33)]),
			PackedFloat32Array([0.075, 0.065, 0.035, 0.025]), 10, coat)
		var fp := f.piece(["fpaw_" + s], "rigid")
		fp.blob(Vector3(0.03, 0.022, 0.04), Kit.at(Vector3(x * 0.09, 0.022, -0.23)), pale.darkened(0.25), 1)
		var bp := f.piece(["bpaw_" + s], "rigid")
		bp.blob(Vector3(0.03, 0.022, 0.045), Kit.at(Vector3(x * 0.09, 0.022, 0.3)), pale.darkened(0.25), 1)
	var tail := f.piece(["hips", "tail", "tail2"])
	tail.tube(PackedVector3Array([Vector3(0, 0.51, 0.34), Vector3(0, 0.52, 0.44), Vector3(0, 0.5, 0.56), Vector3(0, 0.45, 0.66)]), PackedFloat32Array([0.035, 0.03, 0.022, 0.008]), 8, coat)
