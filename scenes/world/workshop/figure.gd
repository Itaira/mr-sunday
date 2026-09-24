## Figure — a body built, rigged, skinned and animated in code. No Blender, no Mixamo.
##
## A figure is a skeleton made with add_bone() and a mesh made from Kit primitives (a loft for
## the torso, tubes for limbs, a blob for the head — never a face). Each piece of the mesh is
## bound to the bones it should follow and the weights are computed from distance, the way
## Blender's "automatic weights" would: a vertex near the elbow is half upper arm, half forearm.
## Robes and skirts get their own rule so they swing with the legs instead of splitting into
## trousers.
##
## Animation is code too. A motion is a function of time that returns joint angles — a walk is
## a few sines with the right phase offsets, breathing is one — and hands and feet can be pinned
## to points with two-bone IK (the rower's hands stay on the oars, a woman's spoon stays in the
## pot). The motion is sampled on the world clock, `Step.world_t`, fifteen times a second, so the
## figures move like the rest of the island: animated, not simulated.
##
## Figures face -Z (Godot's forward). Origin at the feet, or at the seat for a sitting figure.
class_name Figure
extends Node3D

## the canonical figure's proportions are authored for a 1.7 m adult; `scale_` maps them to height
const BASE_H := 1.7

var kind := "human"                 ## "human" or "dog"
var height := 1.7                   ## standing height, metres
var girth := 0.25                   ## collision radius
var head_scale := 1.0               ## Hell's people have big heads and small bodies
var motion := "idle"
var still := false                  ## hold the motion's first pose and never move (the passenger)
var seat_height := 0.46             ## for "sit": how far below the origin the floor is
var ik: Dictionary = {}             ## "hand_l" / "hand_r" / "foot_l" / "foot_r" -> Vector3, figure-local
var look_target = null              ## a Vector3 in figure-local space the head turns toward, or null
var phase := 0.0                    ## an offset into the motion, so two figures never breathe together
var hold := 1                       ## world frames per sampled pose (2 = 7.5 poses a second)
var driven := false                 ## something else calls evaluate() (a rower is driven by his oars)
var seed_ := 0

var skeleton: Skeleton3D
var body: MeshInstance3D

var _bones: Array = []              ## [{name, parent, head (base units), tail}]
var _index: Dictionary = {}
var _pieces: Array = []             ## [Kit, bones, mode]
var _scale := 1.0
var _rest: Array = []               ## rest head positions, figure units
var _off: Array = []                ## rest offsets from parent
var _last_frame := -1
var _t_start := 0.0
var _motion_start := 0.0

# --- skeletons -------------------------------------------------------------------------------------------
func bone(name_: String, parent: String, head: Vector3, tail: Vector3) -> void:
	_index[name_] = _bones.size()
	_bones.append({"name": name_, "parent": _index.get(parent, -1), "head": head, "tail": tail})

func j(name_: String) -> Vector3:
	## a joint's rest position in base units (for building clothes around it)
	return _bones[_index[name_]].head

func human(height_: float, head_scale_ := 1.0) -> void:
	## the standard human skeleton: hips at the root, a three-bone spine, neck and head, arms to
	## the wrists, legs to the toes. Left is -X (the figure faces -Z).
	kind = "human"
	height = height_
	head_scale = head_scale_
	var head_r := 0.105 * head_scale
	bone("hips", "", Vector3(0, 0.95, 0), Vector3(0, 1.08, 0))
	bone("spine", "hips", Vector3(0, 1.08, 0), Vector3(0, 1.25, 0))
	bone("chest", "spine", Vector3(0, 1.25, 0), Vector3(0, 1.44, 0))
	bone("neck", "chest", Vector3(0, 1.44, 0), Vector3(0, 1.53, 0))
	bone("head", "neck", Vector3(0, 1.53, 0), Vector3(0, 1.53 + head_r * 2.0, 0))
	for s in [["l", -1.0], ["r", 1.0]]:
		var x: float = s[1]
		var n: String = s[0]
		bone("upper_arm_" + n, "chest", Vector3(x * 0.19, 1.41, 0.0), Vector3(x * 0.21, 1.13, 0.01))
		bone("forearm_" + n, "upper_arm_" + n, Vector3(x * 0.21, 1.13, 0.01), Vector3(x * 0.225, 0.88, -0.01))
		bone("hand_" + n, "forearm_" + n, Vector3(x * 0.225, 0.88, -0.01), Vector3(x * 0.23, 0.76, -0.01))
		bone("thigh_" + n, "hips", Vector3(x * 0.095, 0.92, 0.0), Vector3(x * 0.1, 0.5, 0.0))
		bone("shin_" + n, "thigh_" + n, Vector3(x * 0.1, 0.5, 0.0), Vector3(x * 0.1, 0.08, 0.02))
		bone("foot_" + n, "shin_" + n, Vector3(x * 0.1, 0.08, 0.02), Vector3(x * 0.1, 0.02, -0.13))
	var top := 1.53 + head_r * 2.05
	_scale = height / top
	girth = 0.24 * _scale

func dog(length: float) -> void:
	## a quadruped: hips and a spine to the chest, neck, head, a tail in three, four legs.
	## authored for a dog a metre long.
	kind = "dog"
	bone("hips", "", Vector3(0, 0.48, 0.28), Vector3(0, 0.49, 0.05))
	bone("spine", "hips", Vector3(0, 0.49, 0.05), Vector3(0, 0.5, -0.18))
	bone("chest", "spine", Vector3(0, 0.5, -0.18), Vector3(0, 0.55, -0.3))
	bone("neck", "chest", Vector3(0, 0.55, -0.3), Vector3(0, 0.66, -0.4))
	bone("head", "neck", Vector3(0, 0.66, -0.4), Vector3(0, 0.62, -0.62))
	bone("tail", "hips", Vector3(0, 0.52, 0.36), Vector3(0, 0.52, 0.5))
	bone("tail2", "tail", Vector3(0, 0.52, 0.5), Vector3(0, 0.46, 0.66))
	for s in [["l", -1.0], ["r", 1.0]]:
		var x: float = s[1]
		var n: String = s[0]
		bone("fleg_" + n, "chest", Vector3(x * 0.09, 0.45, -0.22), Vector3(x * 0.09, 0.26, -0.2))
		bone("fshin_" + n, "fleg_" + n, Vector3(x * 0.09, 0.26, -0.2), Vector3(x * 0.09, 0.05, -0.21))
		bone("fpaw_" + n, "fshin_" + n, Vector3(x * 0.09, 0.05, -0.21), Vector3(x * 0.09, 0.02, -0.27))
		bone("bleg_" + n, "hips", Vector3(x * 0.09, 0.44, 0.28), Vector3(x * 0.09, 0.24, 0.24))
		bone("bshin_" + n, "bleg_" + n, Vector3(x * 0.09, 0.24, 0.24), Vector3(x * 0.09, 0.07, 0.33))
		bone("bpaw_" + n, "bshin_" + n, Vector3(x * 0.09, 0.07, 0.33), Vector3(x * 0.09, 0.02, 0.28))
	_scale = length / 1.0
	height = 0.7 * _scale
	girth = 0.2 * _scale

# --- building the body ----------------------------------------------------------------------------------------
func piece(bones: Array, mode := "auto", mat := "cloth") -> Kit:
	## a Kit whose geometry will be skinned to `bones`:
	##   "auto"  — by distance to each bone (limbs, necks, a pack strap)
	##   "along" — by position along the bones' axis only (a torso, a spine: no sideways bleed)
	##   "rigid" — to the first bone only (a head, a hat, a hand, a pack)
	##   "skirt" — the hips, and below them the thighs by side and by height (robes, skirts, coats)
	var k := Kit.new(seed_ * 131 + _pieces.size() * 7919)
	k.smooth = true
	k.mat = mat
	k.ao = 0.3
	k.ground_ao = 0.0
	_pieces.append([k, bones, mode])
	return k

func finish() -> void:
	## make the skeleton, the skin and the mesh from what the pieces built
	skeleton = Skeleton3D.new()
	skeleton.name = "Skeleton"
	add_child(skeleton)
	_rest.clear()
	_off.clear()
	for b in _bones:
		var i := skeleton.add_bone(b.name)
		var p: int = b.parent
		if p >= 0:
			skeleton.set_bone_parent(i, p)
		var head: Vector3 = b.head * _scale
		_rest.append(head)
		var off: Vector3 = head - (_rest[p] if p >= 0 else Vector3.ZERO)
		_off.append(off)
		skeleton.set_bone_rest(i, Transform3D(Basis(), off))
	skeleton.reset_bone_poses()
	var skin := Skin.new()
	for i in _bones.size():
		skin.add_bind(i, Transform3D(Basis(), -(_rest[i] as Vector3)))
	var merged: Dictionary = {}    # material key -> arrays in progress
	var mats: Dictionary = {}
	for pc in _pieces:
		var k: Kit = pc[0]
		var bones: Array = pc[1]
		var mode: String = pc[2]
		var idx: Array = []
		for bn in bones:
			idx.append(_index[bn])
		for key in k.keys():
			var a := k.arrays(key)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			for vi in v.size():
				v[vi] = v[vi] * _scale
			if not merged.has(key):
				merged[key] = {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(),
					"b": PackedInt32Array(), "w": PackedFloat32Array()}
				mats[key] = k.mesh_material(key)
			var m: Dictionary = merged[key]
			m.v.append_array(v)
			m.n.append_array(a[Mesh.ARRAY_NORMAL])
			m.c.append_array(a[Mesh.ARRAY_COLOR])
			for vi in v.size():
				var bw := _weigh(v[vi], idx, mode)
				for q in 4:
					m.b.append(bw[q][0])
					m.w.append(bw[q][1])
	var mesh := ArrayMesh.new()
	for key in merged:
		var m: Dictionary = merged[key]
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = m.v
		arr[Mesh.ARRAY_NORMAL] = m.n
		arr[Mesh.ARRAY_COLOR] = m.c
		arr[Mesh.ARRAY_BONES] = m.b
		arr[Mesh.ARRAY_WEIGHTS] = m.w
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		mesh.surface_set_material(mesh.get_surface_count() - 1, mats[key])
	body = MeshInstance3D.new()
	body.name = "Body"
	body.mesh = mesh
	body.skin = skin
	skeleton.add_child(body)
	body.skeleton = NodePath("..")
	_pieces.clear()
	phase = randf_range(0.0, 20.0)
	evaluate(0.0)

func _seg_dist(p: Vector3, bi: int, axial_only: bool) -> float:
	var b: Dictionary = _bones[bi]
	var a: Vector3 = b.head * _scale
	var t: Vector3 = b.tail * _scale
	var d := t - a
	var l2 := d.length_squared()
	var u := clampf((p - a).dot(d) / l2, 0.0, 1.0) if l2 > 0.0 else 0.0
	if axial_only:
		var raw := (p - a).dot(d) / l2 if l2 > 0.0 else 0.0
		return maxf(0.0, maxf(-raw, raw - 1.0)) * sqrt(l2)
	return p.distance_to(a + d * u)

func _weigh(p: Vector3, idx: Array, mode: String) -> Array:
	var out: Array = []
	match mode:
		"rigid":
			out = [[idx[0], 1.0]]
		"skirt":
			# the hips carry the top; below them the cloth follows the thighs a little, split by
			# side, more toward the hem. Enough to swing, never enough to become trousers.
			var hy: float = (_bones[_index["hips"]].head as Vector3).y * _scale
			var ky: float = (_bones[_index["shin_l"]].head as Vector3).y * _scale
			var t := clampf((hy - p.y) / maxf(hy - ky, 0.01), 0.0, 1.0) * 0.8
			var sl := clampf(0.5 - p.x / (0.24 * _scale), 0.0, 1.0)
			out = [[_index["hips"], 1.0 - t], [_index["thigh_l"], t * sl], [_index["thigh_r"], t * (1.0 - sl)]]
		_:
			var axial := mode == "along"
			for bi in idx:
				var d := _seg_dist(p, bi, axial) + (0.03 if axial else 0.02) * _scale
				out.append([bi, 1.0 / (d * d * d)])
			out.sort_custom(func(x, y): return x[1] > y[1])
			out = out.slice(0, 3)
	var total := 0.0
	for e in out:
		total += e[1]
	var res: Array = []
	for e in out:
		res.append([e[0], e[1] / total if total > 0.0 else 1.0])
	while res.size() < 4:
		res.append([0, 0.0])
	return res

# --- playing ------------------------------------------------------------------------------------------
func play(m: String, still_ := false) -> void:
	## change motion. It CUTS: a figure that changes what it is doing while you look away is found
	## in the new pose, never caught sliding into it.
	motion = m
	still = still_
	_motion_start = _clock()
	_last_frame = -1
	evaluate(_clock() - _motion_start)

func motions() -> Array:
	if kind == "dog":
		return ["stand", "walk", "sit", "lie", "look_back"]
	return ["idle", "walk", "sit", "sit_ground", "row", "stir", "warm", "clasp"]

func period(m: String) -> float:
	match m:
		"walk": return 1.1 if kind == "human" else 0.6
		"row": return 2.6
		"stir": return 1.8
		_: return 4.2

func _clock() -> float:
	var st := get_node_or_null("/root/Step") if is_inside_tree() else null
	return st.world_t if st else float(Time.get_ticks_msec()) / 1000.0

func _process(_delta: float) -> void:
	if skeleton == null or still or driven or not is_visible_in_tree():
		return
	var st := get_node_or_null("/root/Step")
	var f: int = st.world_frame if st else Engine.get_process_frames() / 4
	f /= maxi(hold, 1)
	if f == _last_frame:
		return
	_last_frame = f
	evaluate(_clock() - _motion_start + phase)

func evaluate(t: float) -> void:
	## pose the skeleton at time t of the current motion
	if skeleton == null:
		return
	if still:
		t = 0.0
	var pose: Dictionary = _dog_pose(t) if kind == "dog" else _human_pose(t)
	var rot: Array = []
	for i in _bones.size():
		var e: Vector3 = pose.get(_bones[i].name, Vector3.ZERO)
		rot.append(Basis.from_euler(e * (PI / 180.0), EULER_ORDER_YXZ))
	var root_off: Vector3 = pose.get("_root", Vector3.ZERO) * _scale
	var ik_now: Dictionary = pose.get("_ik", {})
	for key in ik:
		ik_now[key] = ik[key]
	if kind == "human":
		if look_target is Vector3:
			_look(rot, root_off, look_target)
		for key in ik_now:
			var n: String = key
			var side := n.substr(n.length() - 1)
			if n.begins_with("hand"):
				_two_bone(rot, root_off, "upper_arm_" + side, "forearm_" + side, "hand_" + side, ik_now[key], Vector3(0, -0.3, 1.0))
			elif n.begins_with("foot"):
				_two_bone(rot, root_off, "thigh_" + side, "shin_" + side, "foot_" + side, ik_now[key], Vector3(0, 0.2, -1.0))
	for i in _bones.size():
		skeleton.set_bone_pose_rotation(i, (rot[i] as Basis).get_rotation_quaternion())
		skeleton.set_bone_pose_position(i, (_off[i] as Vector3) + (root_off if i == 0 else Vector3.ZERO))

# --- kinematics -------------------------------------------------------------------------------------------
func _global(rot: Array, root_off: Vector3, upto: int) -> Array:
	## [global basis, global head position] of bone `upto`, from the rotations so far
	var chain: Array = []
	var i := upto
	while i >= 0:
		chain.push_front(i)
		i = _bones[i].parent
	var g := Basis()
	var p := Vector3.ZERO
	for bi in chain:
		p = p + g * (_off[bi] as Vector3) + (root_off if bi == 0 else Vector3.ZERO)
		g = g * (rot[bi] as Basis)
	return [g, p]

func _two_bone(rot: Array, root_off: Vector3, a_name: String, b_name: String, c_name: String, target: Vector3, pole: Vector3) -> void:
	## put the end of a two-bone chain (a wrist, an ankle) on `target`, the middle joint bending
	## toward `pole` (figure-local)
	var a: int = _index[a_name]
	var b: int = _index[b_name]
	var c: int = _index[c_name]
	var parent: int = _bones[a].parent
	var pg: Array = _global(rot, root_off, parent)
	var parent_basis: Basis = pg[0]
	var root := (pg[1] as Vector3) + parent_basis * (_off[a] as Vector3)
	var l1 := (_off[b] as Vector3).length()
	var l2 := (_off[c] as Vector3).length()
	var to := target - root
	var d := clampf(to.length(), absf(l1 - l2) + 0.001, l1 + l2 - 0.001)
	var u := to.normalized() if to.length() > 0.0001 else Vector3.DOWN
	var v := pole - u * pole.dot(u)
	v = v.normalized() if v.length() > 0.0001 else Vector3.FORWARD
	var cos_a := clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0)
	var elbow := root + u * l1 * cos_a + v * l1 * sqrt(1.0 - cos_a * cos_a)
	var end := root + u * d
	var r1 := (_off[b] as Vector3).normalized()
	var r2 := (_off[c] as Vector3).normalized()
	var ga := Basis(Quaternion(r1, (elbow - root).normalized()))
	var gb := Basis(Quaternion(ga * r2, (end - elbow).normalized())) * ga
	rot[a] = parent_basis.transposed() * ga
	rot[b] = ga.transposed() * gb

func _look(rot: Array, root_off: Vector3, target: Vector3) -> void:
	## turn the neck and head toward a point, in notches: a head that turns in steps
	var g: Array = _global(rot, root_off, _index["head"])
	var to := target - (g[1] as Vector3)
	var local := (g[0] as Basis).transposed() * to
	var yaw := clampf(rad_to_deg(atan2(-local.x, -local.z)), -65.0, 65.0)
	var pitch := clampf(rad_to_deg(atan2(local.y, Vector2(local.x, local.z).length())), -35.0, 30.0)
	yaw = snappedf(yaw, 7.5)
	pitch = snappedf(pitch, 5.0)
	var n: int = _index["neck"]
	var h: int = _index["head"]
	rot[n] = (rot[n] as Basis) * Basis.from_euler(Vector3(deg_to_rad(pitch * 0.4), deg_to_rad(yaw * 0.4), 0), EULER_ORDER_YXZ)
	rot[h] = (rot[h] as Basis) * Basis.from_euler(Vector3(deg_to_rad(pitch * 0.6), deg_to_rad(yaw * 0.6), 0), EULER_ORDER_YXZ)

# --- human motions ----------------------------------------------------------------------------------------
## Angles in degrees, bone-local. x: + swings a limb forward (-Z) / tips the spine back; knees and
## elbows: shin -x bends the knee, forearm +x bends the elbow. z on the arms: -z lifts the left arm
## out, +z the right.

func _human_pose(t: float) -> Dictionary:
	var p := _stand_base(t)
	match motion:
		"walk": _walk(p, t)
		"sit": _sit(p, t)
		"sit_ground": _sit_ground(p, t, false)
		"warm": _sit_ground(p, t, true)
		"row": _row(p, t)
		"stir": _stir(p, t)
		"clasp": _clasp(p, t)
	return p

func _stand_base(t: float) -> Dictionary:
	## standing, alive: a breath every four seconds, the weight shifting from foot to foot, the
	## head drifting. Small numbers; a figure that fidgets reads as a game character.
	var br := sin(t * TAU / 4.2)
	var sw := sin(t * TAU / 7.3)
	var p := {}
	p["_root"] = Vector3(sw * 0.012, br * 0.002, 0)
	p["hips"] = Vector3(0, sw * 2.0, -sw * 1.6)
	p["spine"] = Vector3(-br * 0.8, -sw * 1.2, sw * 1.0)
	p["chest"] = Vector3(-br * 1.4, -sw * 0.8, sw * 0.6)
	p["neck"] = Vector3(-4.0, 0, 0)
	p["head"] = Vector3(-3.0 + sin(t * TAU / 6.7) * 1.5, sin(t * TAU / 9.1) * 4.0, sin(t * TAU / 11.0) * 1.5)
	p["upper_arm_l"] = Vector3(br * 1.2, 0, -4.0)
	p["upper_arm_r"] = Vector3(br * 1.2, 0, 4.0)
	p["forearm_l"] = Vector3(10.0, 0, 0)
	p["forearm_r"] = Vector3(10.0, 0, 0)
	p["thigh_l"] = Vector3(0, 0, sw * 1.6)
	p["thigh_r"] = Vector3(0, 0, sw * 1.6)
	p["shin_l"] = Vector3(-2.0 - maxf(0.0, sw) * 3.0, 0, 0)
	p["shin_r"] = Vector3(-2.0 - maxf(0.0, -sw) * 3.0, 0, 0)
	return p

func _walk(p: Dictionary, t: float) -> void:
	var ph := t * TAU / period("walk")
	var s := sin(ph)
	var c := cos(ph)
	p["_root"] = Vector3(c * 0.015, 0.018 * cos(2.0 * ph) - 0.012, 0)
	p["hips"] = Vector3(0, s * 6.0, c * 3.0)
	p["spine"] = Vector3(-3.0, -s * 3.0, -c * 1.5)
	p["chest"] = Vector3(0, -s * 4.0, -c * 1.5)
	p["thigh_l"] = Vector3(s * 26.0, 0, 0)
	p["thigh_r"] = Vector3(-s * 26.0, 0, 0)
	p["shin_l"] = Vector3(-(6.0 + 42.0 * pow(maxf(0.0, cos(ph - 0.4)), 2.0)), 0, 0)
	p["shin_r"] = Vector3(-(6.0 + 42.0 * pow(maxf(0.0, cos(ph + PI - 0.4)), 2.0)), 0, 0)
	p["foot_l"] = Vector3(12.0 * sin(ph - 1.2), 0, 0)
	p["foot_r"] = Vector3(12.0 * sin(ph + PI - 1.2), 0, 0)
	p["upper_arm_l"] = Vector3(-s * 20.0, 0, -5.0)
	p["upper_arm_r"] = Vector3(s * 20.0, 0, 5.0)
	p["forearm_l"] = Vector3(14.0 + 14.0 * maxf(0.0, -s), 0, 0)
	p["forearm_r"] = Vector3(14.0 + 14.0 * maxf(0.0, s), 0, 0)

func _seated_legs(p: Dictionary, pelvis_y: float, feet_z: float, spread := 0.1) -> void:
	## drop the hips to `pelvis_y` (figure units above the origin) and plant the feet on the floor
	var hips_y: float = (_rest[0] as Vector3).y
	p["_root"] = Vector3(0, (pelvis_y - hips_y) / _scale, 0)
	var ik_: Dictionary = p.get("_ik", {})
	var floor_y := -seat_height if motion in ["sit", "row"] else 0.0
	ik_["foot_l"] = Vector3(-spread * _scale, floor_y + 0.08 * _scale, feet_z * _scale)
	ik_["foot_r"] = Vector3(spread * _scale, floor_y + 0.08 * _scale, feet_z * _scale)
	p["_ik"] = ik_
	p["thigh_l"] = Vector3(88.0, 0, -4.0)
	if motion in ["sit_ground", "warm"]:
		p["_root"] = Vector3(0, (pelvis_y - hips_y) / _scale, 0.08)
	p["thigh_r"] = Vector3(88.0, 0, 4.0)
	p["foot_l"] = Vector3(-8.0, 0, 0)
	p["foot_r"] = Vector3(-8.0, 0, 0)

func _sit(p: Dictionary, t: float) -> void:
	## on a seat whose top is the origin: hips just above it, thighs forward, feet on the floor,
	## hands in the lap, the back sunk into the seat
	var br := sin(t * TAU / 4.6)
	_seated_legs(p, 0.1 * _scale, -0.42)
	p["hips"] = Vector3(8.0, 0, 0)
	p["spine"] = Vector3(4.0, 0, 0)
	p["chest"] = Vector3(-6.0 - br * 1.0, 0, 0)
	p["neck"] = Vector3(-6.0, 0, 0)
	p["head"] = Vector3(-4.0, 0, 6.0)
	var lap := 0.13 * _scale
	var ik_: Dictionary = p["_ik"]
	ik_["hand_l"] = Vector3(-0.1 * _scale, lap, -0.28 * _scale)
	ik_["hand_r"] = Vector3(0.1 * _scale, lap, -0.3 * _scale)

func _sit_ground(p: Dictionary, t: float, warming: bool) -> void:
	## on the floor, knees up, hunched over them. warming: hands held out to a fire, rubbed now
	## and then. otherwise: arms round the knees.
	var br := sin(t * TAU / 5.0)
	_seated_legs(p, 0.1 * _scale, -0.36, 0.13)
	p["hips"] = Vector3(12.0, 0, 0)
	p["spine"] = Vector3(-12.0 - br * 1.2, 0, 0)
	p["chest"] = Vector3(-10.0, 0, 0)
	p["neck"] = Vector3(-2.0, 0, 0)
	p["head"] = Vector3(4.0 + br * 2.0, sin(t * TAU / 13.0) * 5.0, 0)
	var ik_: Dictionary = p["_ik"]
	if warming:
		var rub := sin(t * TAU / 1.4) * 0.025 * (1.0 if fmod(t, 9.0) < 3.0 else 0.0)
		ik_["hand_l"] = Vector3((-0.07 + rub) * _scale, 0.48 * _scale, -0.5 * _scale)
		ik_["hand_r"] = Vector3((0.07 - rub) * _scale, 0.5 * _scale, -0.5 * _scale)
	else:
		ik_["hand_l"] = Vector3(-0.07 * _scale, 0.42 * _scale, -0.4 * _scale)
		ik_["hand_r"] = Vector3(0.07 * _scale, 0.4 * _scale, -0.42 * _scale)

func _row(p: Dictionary, t: float) -> void:
	## the stroke: lean forward to the catch, drive back, arms in to the chest, recover. Without
	## oars given in `ik` the hands trace the stroke on their own.
	_sit(p, t)
	var ph := fmod(t / period("row"), 1.0)
	var lean := row_lean(ph)
	p["hips"] = Vector3(8.0 + lean * 0.5, 0, 0)
	p["spine"] = Vector3(lean * 0.6, 0, 0)
	p["chest"] = Vector3(lean * 0.4, 0, 0)
	p["head"] = Vector3(-lean * 0.5, 0, 0)
	var ik_: Dictionary = p["_ik"]
	var reach := row_reach(ph)
	for s in [["hand_l", -1.0], ["hand_r", 1.0]]:
		ik_[s[0]] = Vector3(s[1] * 0.2 * _scale, (0.3 + 0.08 * sin(ph * TAU)) * _scale, -(0.2 + 0.28 * reach) * _scale)

static func row_lean(ph: float) -> float:
	## degrees of torso lean through a stroke: -24 at the catch, +12 at the finish
	return lerpf(-24.0, 12.0, row_reach_back(ph))

static func row_reach(ph: float) -> float:
	## 1 at the catch (arms out), 0 at the finish (hands at the chest)
	return 1.0 - row_reach_back(ph)

static func row_reach_back(ph: float) -> float:
	# the drive is quick (first 40%), the recovery slow
	if ph < 0.4:
		return smoothstep(0.0, 1.0, ph / 0.4)
	return 1.0 - smoothstep(0.0, 1.0, (ph - 0.4) / 0.6)

func _stir(p: Dictionary, t: float) -> void:
	## at a counter, her back to the room: the right hand going round in a pot, the left on the
	## counter's edge, the head down over it, the hips swaying to something hummed
	var hum := sin(t * TAU / 3.6)
	p["hips"] = Vector3(0, hum * 3.0, hum * 2.5)
	p["_root"] = Vector3(hum * 0.02, 0, 0)
	p["spine"] = Vector3(-6.0, -hum * 2.0, -hum * 1.5)
	p["chest"] = Vector3(-4.0, 0, 0)
	p["neck"] = Vector3(-10.0, 0, 0)
	p["head"] = Vector3(-10.0, 0, hum * 4.0)
	var a := t * TAU / period("stir")
	var ik_: Dictionary = {}
	ik_["hand_r"] = Vector3((0.1 + cos(a) * 0.06) * _scale, 0.98 * _scale, (-0.36 + sin(a) * 0.05) * _scale)
	ik_["hand_l"] = Vector3(-0.2 * _scale, 0.94 * _scale, -0.34 * _scale)
	p["_ik"] = ik_

func _clasp(p: Dictionary, _t: float) -> void:
	## standing, hands folded in front: attentive, patient, for as long as it takes
	var ik_: Dictionary = {}
	ik_["hand_l"] = Vector3(-0.03 * _scale, 0.92 * _scale, -0.16 * _scale)
	ik_["hand_r"] = Vector3(0.03 * _scale, 0.93 * _scale, -0.17 * _scale)
	p["_ik"] = ik_

# --- dog motions ----------------------------------------------------------------------------------------
func _dog_pose(t: float) -> Dictionary:
	var br := sin(t * TAU / 2.2)
	var p := {}
	p["chest"] = Vector3(br * 1.5, 0, 0)
	p["tail"] = Vector3(-10.0, sin(t * TAU / 3.0) * 8.0, 0)
	p["tail2"] = Vector3(-15.0, sin(t * TAU / 3.0 - 0.8) * 10.0, 0)
	p["head"] = Vector3(sin(t * TAU / 7.0) * 3.0, sin(t * TAU / 9.0) * 6.0, 0)
	match motion:
		"walk":
			var ph := t * TAU / period("walk")
			for s in [["l", 0.0], ["r", PI]]:
				var n: String = s[0]
				var o: float = s[1]
				p["fleg_" + n] = Vector3(22.0 * sin(ph + o), 0, 0)
				p["fshin_" + n] = Vector3(-18.0 * maxf(0.0, cos(ph + o)), 0, 0)
				p["bleg_" + n] = Vector3(-22.0 * sin(ph + o + PI * 0.5), 0, 0)
				p["bshin_" + n] = Vector3(20.0 * maxf(0.0, cos(ph + o + PI * 0.5)), 0, 0)
			p["_root"] = Vector3(0, 0.015 * cos(2.0 * ph), 0)
			p["tail"] = Vector3(-5.0, sin(ph) * 14.0, 0)
		"sit":
			# haunches down, front legs straight, chest up
			p["_root"] = Vector3(0, -0.16, 0.04)
			p["hips"] = Vector3(38.0, 0, 0)
			p["spine"] = Vector3(-4.0, 0, 0)
			p["chest"] = Vector3(-12.0, 0, 0)
			p["neck"] = Vector3(-18.0, 0, 0)
			p["head"] = Vector3(8.0, p["head"].y, 0)
			for n in ["l", "r"]:
				p["fleg_" + n] = Vector3(-30.0, 0, 0)
				p["fshin_" + n] = Vector3(4.0, 0, 0)
				p["bleg_" + n] = Vector3(-60.0, 0, 0)
				p["bshin_" + n] = Vector3(100.0, 0, 0)
				p["bpaw_" + n] = Vector3(-60.0, 0, 0)
			p["tail"] = Vector3(-60.0, 20.0, 0)
		"lie":
			# down on the floor under the table, chin on the paws, one ear on the ground
			p["_root"] = Vector3(0, -0.3, 0)
			p["hips"] = Vector3(0, 0, 8.0)
			p["neck"] = Vector3(18.0, 0, 0)
			p["head"] = Vector3(-10.0, 12.0, 6.0)
			for n in ["l", "r"]:
				p["fleg_" + n] = Vector3(80.0, 0, 0)
				p["fshin_" + n] = Vector3(-10.0, 0, 0)
				p["bleg_" + n] = Vector3(-70.0, 0, 0)
				p["bshin_" + n] = Vector3(120.0, 0, 0)
			p["tail"] = Vector3(-60.0, 30.0, 0)
			p["tail2"] = Vector3(-10.0, 20.0, 0)
			p["chest"] = Vector3(br * 2.5, 0, 0)
		"look_back":
			# stopped, the head turned back over the shoulder to see if he is following
			p["neck"] = Vector3(-10.0, 45.0, 0)
			p["head"] = Vector3(4.0, 40.0, 10.0)
			p["spine"] = Vector3(0, 10.0, 0)
			p["tail"] = Vector3(10.0, 0, 0)
			p["tail2"] = Vector3(20.0, 0, 0)
			p["fleg_l"] = Vector3(12.0, 0, 0)
			p["bleg_r"] = Vector3(-10.0, 0, 0)
	return p

# --- rowing a boat ----------------------------------------------------------------------------------------
static func row(boat: Prop, rower: Prop, t: float, stroke := 2.6) -> void:
	## Drive the boat's oars and put the rower's hands on their handles, both from the same
	## clock, so the stroke and the oars can never drift apart. Call on each world step.
	if boat == null or rower == null or rower.figure == null:
		return
	var ph := fmod(t / stroke, 1.0)
	var back := row_reach_back(ph)
	var in_water := ph < 0.42
	var oars := [boat.part("oar_l"), boat.part("oar_r")]
	if oars[0] == null or oars[1] == null:
		return
	var f := rower.figure
	var yaw := lerpf(-38.0, 30.0, back)          # the sweep, about the oarlock
	var dip := -14.0 if in_water else -2.0        # blades down in the water, then up and feathered
	var feather := 0.0 if in_water else 70.0
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		var oar: Node3D = oars[i]
		var lock := Vector3(side * 0.74, 0.71, 1.25)
		oar.transform = Transform3D(Basis.from_euler(Vector3(0, deg_to_rad(-side * yaw), deg_to_rad(side * dip)), EULER_ORDER_YXZ)
			* Basis(Vector3(side, 0, 0), deg_to_rad(feather)), lock)
		var handle := oar.transform * Vector3(-side * 0.55, 0, 0)
		var world_handle := boat.global_transform * handle if boat.is_inside_tree() else boat.transform * handle
		var fig_local := f.global_transform.affine_inverse() * world_handle if f.is_inside_tree() else (rower.transform.affine_inverse() * handle)
		f.ik["hand_l" if i == 0 else "hand_r"] = fig_local
	f.motion = "row"
	f.still = false
	f.driven = true
	f.evaluate(t)
