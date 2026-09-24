## Held — replacement animation: a few authored poses of one thing (a flame, a lamp's wick), one
## shown at a time, each held for some frames of the world clock. Never an interpolation between
## them: two real poses alternating is stop-motion, a lerp between them is physics.
## The Workshop makes one of these for every group of parts named "name#0", "name#1", ...
class_name Held
extends Node3D

var hold := 2          ## world frames (1/15 s) each pose is held
var shuffle := true    ## a flame never repeats in order; a pendulum would

var _last := -1

func _process(_delta: float) -> void:
	var st := get_node_or_null("/root/Step")
	var f: int = st.world_frame if st else Engine.get_process_frames() / 4
	var i := f / maxi(hold, 1)
	if i == _last or get_child_count() == 0:
		return
	_last = i
	var n := get_child_count()
	var pick := absi(hash(i * 7919)) % n if shuffle else i % n
	for c in n:
		(get_child(c) as Node3D).visible = c == pick
