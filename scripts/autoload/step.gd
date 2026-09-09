## Step — the game's own clock, so nothing moves on the monitor's schedule.
##
## Fran Bow locks everything, cursor included, to 30 FPS, and the stiffness of puppets that never
## tween smoothly IS the stop-motion. The transplantable part is not the number: it is that the
## game has ONE rate and it is not the display's. A free-look 3D game rendered at 12 would feel
## broken at the mouse, so the render stays at whatever the machine gives and the *content* steps:
##
##   paper_t  — 12 a second. Heaven, the flats, the drawings. The bible's "twelve frames a second".
##   world_t  — 15 a second. The island's few moving things, so they read as animated, not simulated.
##
## Read `paper_t` instead of accumulating your own delta, and gate redraws on `paper_ticked`, which
## is true only on the frame a step actually happened.
extends Node

const PAPER_FPS := 12.0
const WORLD_FPS := 15.0

var paper_t := 0.0            ## seconds, but only ever a multiple of 1/12
var world_t := 0.0            ## seconds, but only ever a multiple of 1/15
var paper_frame := 0
var world_frame := 0
var paper_ticked := false     ## true only on the frame the paper clock advanced
var world_ticked := false

var _t := 0.0

func _ready() -> void:
	# autoloads process before the scene, so a station reading paper_t this frame gets this
	# frame's value, not last frame's.
	process_priority = -100

func _process(delta: float) -> void:
	_t += delta
	var pf := int(_t * PAPER_FPS)
	paper_ticked = pf != paper_frame
	paper_frame = pf
	paper_t = float(pf) / PAPER_FPS
	var wf := int(_t * WORLD_FPS)
	world_ticked = wf != world_frame
	world_frame = wf
	world_t = float(wf) / WORLD_FPS

func notch(v: float, size_: float) -> float:
	## For things that must follow the mouse but must not glide: a head that turns in steps.
	return snappedf(v, size_)

func held(frames: int) -> int:
	## Which of N poses is showing, each held `frames` paper frames. For replacement animation:
	## two real drawings alternating, never an interpolation between them.
	return (paper_frame / maxi(frames, 1))
