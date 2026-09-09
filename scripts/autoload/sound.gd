## Sound — the one place anything is heard, and the rules about who hears it how.
##
## The bible's rules, made mechanical:
##   - The world is diegetic and lives in a room. Everything on World and Tone sends through Room,
##     so one filter on Room muffles the whole world at once.
##   - **The Guide's voice has no room tone.** Guide sends straight to Master, so it never picks up
##     the reverb and never muffles. When the squint closes the world down, he stays dry and close,
##     which is the whole point: he is not in the room with him.
##   - No music while he is calm. Score sits at -80 dB and is only opened when he lies.
##
## There are no sound files yet, and there must be no stock or generated ones (HANDOFF: "Still
## forbidden: ... stock or generated assets"). Every call here is a no-op with a null stream, so
## scenes can be wired for sound now and stay silent until real recordings land in assets/audio/.
## `Sound.missing` counts what was asked for and had nothing to play — the dev bar can show it the
## way the model slots are counted.
extends Node

const ROOM := "Room"
const WORLD := "World"
const TONE := "Tone"
const GUIDE := "Guide"
const SCORE := "Score"

## how far the squint closes the world down. 20500 is open; ~900 is a hand over both ears.
const OPEN_HZ := 20500.0
const MUFFLED_HZ := 900.0

var missing: Dictionary = {}      ## name -> how many times something silent was asked for
var _lowpass: AudioEffectLowPassFilter
var _room_idx := -1
var _beds: Dictionary = {}        ## name -> AudioStreamPlayer, the room-tone bed per scene
var _tw: Tween

func _ready() -> void:
	_room_idx = AudioServer.get_bus_index(ROOM)
	if _room_idx < 0:
		push_warning("Sound: no Room bus. default_bus_layout.tres is not loaded.")
		return
	for i in AudioServer.get_bus_effect_count(_room_idx):
		var fx := AudioServer.get_bus_effect(_room_idx, i)
		if fx is AudioEffectLowPassFilter:
			_lowpass = fx
	if _lowpass:
		_lowpass.cutoff_hz = OPEN_HZ

# --- the rule -----------------------------------------------------------------
func muffle(amount: float, seconds := 0.22) -> void:
	## 0 is the open world, 1 is the world heard through the squint. The Guide is untouched by
	## this by construction: he is not on Room.
	if not _lowpass:
		return
	if _tw and _tw.is_valid():
		_tw.kill()
	var to := lerpf(OPEN_HZ, MUFFLED_HZ, clampf(amount, 0.0, 1.0))
	if seconds <= 0.0:
		_lowpass.cutoff_hz = to
		return
	_tw = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	_tw.tween_method(func(v: float): _lowpass.cutoff_hz = v, _lowpass.cutoff_hz, to, seconds)

func muffled() -> bool:
	return _lowpass != null and _lowpass.cutoff_hz < OPEN_HZ * 0.9

# --- playing ------------------------------------------------------------------
func at(stream: AudioStream, where: Node3D, bus := WORLD, volume_db := 0.0, pitch := 1.0) -> AudioStreamPlayer3D:
	## A sound with a position in the world. Dies when it finishes.
	if stream == null or where == null:
		_miss(where.name if where else "unnamed")
		return null
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	p.bus = bus
	p.volume_db = volume_db
	p.pitch_scale = pitch
	where.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	return p

func flat(stream: AudioStream, bus := TONE, volume_db := 0.0, pitch := 1.0) -> AudioStreamPlayer:
	## A sound with no position: the Guide, the score, a bed.
	if stream == null:
		_miss(bus)
		return null
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.bus = bus
	p.volume_db = volume_db
	p.pitch_scale = pitch
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	return p

func guide(stream: AudioStream, volume_db := 0.0, pitch := 1.0) -> AudioStreamPlayer:
	## Never positional, never on Room. He is not in the room.
	return flat(stream, GUIDE, volume_db, pitch)

func bed(name_: String, stream: AudioStream, volume_db := -12.0) -> void:
	## The room tone for a scene. One per scene, looping, on Tone. Inscryption's horror is the
	## room tone; this is the hook for it.
	stop_bed(name_)
	if stream == null:
		_miss("bed:" + name_)
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.bus = TONE
	p.volume_db = volume_db
	add_child(p)
	p.play()
	_beds[name_] = p

func stop_bed(name_: String) -> void:
	if _beds.has(name_):
		var p: AudioStreamPlayer = _beds[name_]
		if is_instance_valid(p):
			p.queue_free()
		_beds.erase(name_)

func stop_all_beds() -> void:
	for k in _beds.keys():
		stop_bed(k)

# --- the score ----------------------------------------------------------------
func lying(on: bool, seconds := 1.2) -> void:
	## No music while he is calm. Music only when he is lying.
	var i := AudioServer.get_bus_index(SCORE)
	if i < 0:
		return
	var to := -6.0 if on else -80.0
	create_tween().tween_method(
		func(v: float): AudioServer.set_bus_volume_db(i, v),
		AudioServer.get_bus_volume_db(i), to, seconds)

func _miss(what: String) -> void:
	missing[what] = int(missing.get(what, 0)) + 1

func missing_count() -> int:
	var n := 0
	for k in missing:
		n += int(missing[k])
	return n
