## SceneRouter — every scene change is his eyes closing and opening.
## Two sheets of black paper come in from top and bottom, cut edges and all; the scene
## swaps behind them; the sheets go back. Use blink_to() everywhere instead of change_scene.
extends CanvasLayer

signal eyes_closed
signal eyes_opened

const LID_COLOUR := Color("141210")  # black paper, not pure black

class Lid extends Control:
	## A sheet of black paper. The edge facing the middle of the screen is cut with scissors.
	var hangs_from_top := true
	var _jit := PackedFloat32Array()
	func _init(top: bool) -> void:
		hangs_from_top = top
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var rng := RandomNumberGenerator.new()
		rng.seed = 11 if top else 23
		for i in 49:
			_jit.append(rng.randf_range(-3.5, 3.5))
		resized.connect(queue_redraw)
	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w <= 0.0 or h <= 0.0:
			return
		# the cut can't be deeper than the sheet is tall, or the polygon folds over itself
		var j := minf(1.0, h / 12.0)
		var pts := PackedVector2Array()
		if hangs_from_top:
			pts.append(Vector2(0, -2))
			pts.append(Vector2(w, -2))
			for i in range(48, -1, -1):
				pts.append(Vector2(w * i / 48.0, h + _jit[i] * j))
		else:
			pts.append(Vector2(0, h + 2))
			pts.append(Vector2(w, h + 2))
			for i in range(48, -1, -1):
				pts.append(Vector2(w * i / 48.0, _jit[i] * j))
		draw_polygon(pts, [LID_COLOUR])

var _top: Lid
var _bottom: Lid
var _busy := false
var _current := 0.0
var _squint_tw: Tween

func _ready() -> void:
	layer = 100
	_top = Lid.new(true)
	_bottom = Lid.new(false)
	for l in [_top, _bottom]:
		l.anchor_left = 0.0
		l.anchor_right = 1.0
		add_child(l)
	_set_lids(0.0)
	get_viewport().size_changed.connect(func(): _set_lids(_current))

func _set_lids(t: float) -> void:
	## t = 0 open, 1 closed
	_current = t
	var h := get_viewport().get_visible_rect().size.y
	_top.anchor_top = 0.0
	_top.anchor_bottom = 0.0
	_top.offset_top = 0.0
	_top.offset_bottom = h * 0.5 * t + 1.0
	_bottom.anchor_top = 1.0
	_bottom.anchor_bottom = 1.0
	_bottom.offset_top = -h * 0.5 * t - 1.0
	_bottom.offset_bottom = 0.0
	_top.visible = t > 0.0
	_bottom.visible = t > 0.0
	_top.queue_redraw()
	_bottom.queue_redraw()

func close_eyes(duration := 0.45) -> void:
	var tw := create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	tw.tween_method(_set_lids, _current, 1.0, duration)
	await tw.finished
	eyes_closed.emit()

func open_eyes(duration := 0.8) -> void:
	var tw := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tw.tween_method(_set_lids, _current, 0.0, duration)
	await tw.finished
	eyes_opened.emit()

func set_squint(amount: float, duration := 0.22) -> void:
	## Half-closed. Through the slit the room is what it actually is. Not a scene change.
	if _busy:
		return
	if _squint_tw and _squint_tw.is_valid():
		_squint_tw.kill()
	_squint_tw = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	_squint_tw.tween_method(_set_lids, _current, amount, duration)

func blink_to(scene_path: String, hold := 0.35) -> void:
	## Close, swap, wait in the dark, open.
	if _busy:
		return
	_busy = true
	await close_eyes()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame
	await get_tree().create_timer(hold).timeout
	await open_eyes()
	_busy = false

func reset_loop_to(scene_path: String) -> void:
	## The real reset. Eyes close, run state is wiped, eyes open somewhere else.
	if _busy:
		return
	_busy = true
	await close_eyes(0.9)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameState.reset_run()
	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame
	await get_tree().create_timer(1.2).timeout
	await open_eyes(1.4)
	_busy = false
