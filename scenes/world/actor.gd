## Actor — makes a rigged model play. A Prop whose .glb has a skeleton gets one.
##
## Scenes ask for a MOTION by name — "idle", "sit", "row" — never for a clip. The Actor finds the
## clip that plays it, in this order:
##
##   1. the model's own AnimationPlayer (a Meshy/Tripo export with its presets, a Mixamo file
##      downloaded "with skin")
##   2. assets/animations/<slot>.glb       — clips made for this one character
##   3. assets/animations/<rig>.glb        — clips SHARED by every model on that rig: "humanoid"
##      for anyone imported with the humanoid BoneMap, "dog" for the dog
##
## Clip names are matched loosely ("Sitting Idle" plays "sit", "mixamo.com/Walking" plays "walk"),
## and a motion with no clip is counted, like a silent sound, so the dev bar says what is missing.
##
## It plays on the WORLD clock, not the monitor's: the AnimationPlayer is switched to manual and
## sampled on every `Step.world_ticked`, fifteen poses a second. The mocap stays mocap; it is just
## shown the way the island shows everything that moves.
class_name Actor
extends Node

## motion -> clip names that play it, in order of preference (compared lower-case, with spaces,
## dashes and dots as underscores, and any "library/" prefix dropped)
const ALIASES := {
	"idle": ["idle", "breathing_idle", "standing_idle", "happy_idle", "idle_neutral"],
	"walk": ["walk", "walking", "walk_forward", "slow_walk"],
	"sit": ["sit", "sitting", "sitting_idle", "seated_idle", "sit_idle", "sitting_chair"],
	"sit_ground": ["sit_ground", "sitting_on_ground", "sit_on_ground", "ground_sit", "sitting_ground"],
	"row": ["row", "rowing", "row_boat"],
	"stir": ["stir", "stirring", "cooking", "stir_pot"],
	"warm": ["warm", "warming_hands", "warm_hands", "sit_ground"],
	"clasp": ["clasp", "hands_clasped", "idle_hands_clasped", "standing_hands_clasped", "idle"],
	"stand": ["stand", "idle", "idle_2"],
	"lie": ["lie", "lying", "lie_down", "laying", "idle_lying"],
	"look_back": ["look_back", "idle_look", "look_around"],
}
## motions performed sitting on a seat: the scene places the prop at the seat's surface, so the
## model (whose origin is at its feet) drops by the seat height while they play
const SEATED := ["sit", "row"]

static var missing: Dictionary = {}          ## "slot: motion" -> true, for the dev bar
static var anim_dir := "res://assets/animations/"

var slot := ""
var player: AnimationPlayer
var model: Node3D
var motion := ""
var clip := ""
var still := false                  ## hold the first pose and never move (the passenger)
var driven := false                 ## someone else seeks it (the rower, by his oars)
var hold := 1                       ## world frames per pose; 2 is 7.5 poses a second
var seat_height := 0.45             ## how far below the seat the floor is, for SEATED motions
var phase := 0.0                    ## so two figures never breathe together
var _start := 0.0
var _last := -1
var _borrowed := false

static func attach(p: Node3D, model_: Node3D, slot_: String) -> Actor:
	## give a model an Actor if it has a skeleton; null if it is not a thing that moves
	if model_.find_children("*", "Skeleton3D", true, false).is_empty():
		return null
	var a := Actor.new()
	a.name = "Actor"
	a.slot = slot_
	a.model = model_
	a.phase = float(absi(hash(slot_)) % 997) * 0.37
	var found := model_.find_children("*", "AnimationPlayer", true, false)
	if found.is_empty():
		a.player = AnimationPlayer.new()
		a.player.name = "AnimationPlayer"
		model_.add_child(a.player)
		a.player.root_node = NodePath("..")
	else:
		a.player = found[0]
	a.player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	a.player.stop()
	p.add_child(a)
	return a

# --- clips ------------------------------------------------------------------------------------------
static func _norm(s: String) -> String:
	var n := s.get_slice("/", s.get_slice_count("/") - 1).to_lower()
	for ch in [" ", "-", ".", "|"]:
		n = n.replace(ch, "_")
	return n

func _find(m: String) -> String:
	var names := player.get_animation_list()
	for pass_ in 2:
		var wanted: Array = ALIASES.get(m, [m])
		for w in wanted:
			for n in names:
				if _norm(n) == w:
					return n
		# the first time round nothing matched: borrow the shared clips and look again
		if pass_ == 0 and _borrow():
			names = player.get_animation_list()
		else:
			break
	return ""

func _borrow() -> bool:
	## pull in the shared libraries: this slot's own, then the rig's
	if _borrowed:
		return false
	_borrowed = true
	var added := false
	var rig := "dog" if slot == "dog" else "humanoid"
	for file in [slot, rig]:
		for ext in [".glb", ".res", ".tres"]:
			var path: String = anim_dir + file + ext
			if not ResourceLoader.exists(path):
				continue
			var res := load(path)
			var libs: Array = []
			if res is AnimationLibrary:
				libs.append([file, res])
			elif res is PackedScene:
				var inst := (res as PackedScene).instantiate()
				for ap in inst.find_children("*", "AnimationPlayer", true, false):
					for ln in (ap as AnimationPlayer).get_animation_library_list():
						libs.append([file + ("_" + ln if ln != "" else ""), (ap as AnimationPlayer).get_animation_library(ln)])
				inst.free()
			for l in libs:
				if not player.has_animation_library(l[0]):
					player.add_animation_library(l[0], l[1])
					added = true
	return added

func has_motion(m: String) -> bool:
	return _find(m) != ""

# --- playing ------------------------------------------------------------------------------------------
func play(m: String, still_ := false) -> bool:
	## Change motion. It CUTS: a figure that changes what it is doing while you look away is found
	## in the new pose, never caught sliding into it. False if nothing plays it.
	motion = m
	still = still_
	clip = _find(m)
	if clip == "":
		missing["%s: %s" % [slot, m]] = true
		return false
	model.position.y = -seat_height if m in SEATED else 0.0
	player.play(clip)
	_start = _now()
	_last = -1
	pose_at(0.0 if still else phase)
	return true

func pose_at(t: float) -> void:
	## show the clip at time t (looping clips wrap, others hold their last pose)
	if clip == "":
		return
	var anim := player.get_animation(clip)
	var length := maxf(anim.length, 0.001)
	var pos := fposmod(t, length) if anim.loop_mode != Animation.LOOP_NONE else minf(t, length)
	player.seek(pos, true)

func pose_at_fraction(f: float) -> void:
	## for things driven from outside: show the clip at a fraction of its length
	if clip == "":
		return
	pose_at(fposmod(f, 1.0) * player.get_animation(clip).length)

func _now() -> float:
	var st := get_node_or_null("/root/Step")
	return st.world_t if st else float(Time.get_ticks_msec()) / 1000.0

func _process(_delta: float) -> void:
	if clip == "" or still or driven or not (model.is_visible_in_tree()):
		return
	var st := get_node_or_null("/root/Step")
	var f: int = (st.world_frame if st else Engine.get_process_frames() / 4) / maxi(hold, 1)
	if f == _last:
		return
	_last = f
	pose_at(_now() - _start + phase)

static func missing_count() -> int:
	return missing.size()

# --- rowing ------------------------------------------------------------------------------------------
static func row(boat: Prop, rower: Prop, t: float, stroke := 2.6) -> void:
	## The stroke, from one clock for both: the boat's oars ("oar_l", "oar_r" — each with its origin
	## at the oarlock) sweep, dip and feather, and the rower's "row" clip is held at the same point
	## of its cycle. Call it on every world step. Missing oars or a missing clip each do nothing.
	if boat == null:
		return
	var ph := fposmod(t / stroke, 1.0)
	# the drive is quick (first 40%), the recovery slow
	var back := smoothstep(0.0, 1.0, ph / 0.4) if ph < 0.4 else 1.0 - smoothstep(0.0, 1.0, (ph - 0.4) / 0.6)
	var in_water := ph < 0.42
	for name_ in ["oar_l", "oar_r"]:
		var oar := boat.part(name_)
		if oar == null:
			continue
		if not oar.has_meta("rest"):
			oar.set_meta("rest", oar.transform)
		var rest: Transform3D = oar.get_meta("rest")
		var side := -1.0 if name_ == "oar_l" else 1.0
		var sweep := deg_to_rad(lerpf(-35.0, 30.0, back)) * -side
		var dip := deg_to_rad(-12.0 if in_water else 4.0) * side
		var feather := deg_to_rad(0.0 if in_water else 60.0)
		oar.transform = Transform3D(rest.basis * Basis(Vector3.UP, sweep) * Basis(Vector3.BACK, dip) * Basis(Vector3.RIGHT, feather), rest.origin)
	if rower and rower.actor:
		var a := rower.actor
		if a.motion != "row" or a.clip == "":
			if not a.play("row"):
				return
		a.driven = true
		a.pose_at_fraction(ph)
