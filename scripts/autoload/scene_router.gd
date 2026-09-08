## SceneRouter — every scene change is his eyes closing and opening.
## Two black lids come in from top and bottom, the scene swaps behind them,
## the lids go back. Use blink_to() everywhere instead of change_scene.
extends CanvasLayer

signal eyes_closed
signal eyes_opened

var _top: ColorRect
var _bottom: ColorRect
var _busy := false

func _ready() -> void:
	layer = 100
	_top = _make_lid()
	_bottom = _make_lid()
	add_child(_top)
	add_child(_bottom)
	_set_lids(0.0)
	get_viewport().size_changed.connect(func(): _set_lids(_current))

var _current := 0.0

func _make_lid() -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(0.03, 0.04, 0.04)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.anchor_left = 0.0
	r.anchor_right = 1.0
	return r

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

func blink_to(scene_path: String, hold := 0.35) -> void:
	## Close, swap, wait in the dark, open.
	if _busy:
		return
	_busy = true
	await close_eyes()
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
	GameState.reset_run()
	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame
	await get_tree().create_timer(1.2).timeout
	await open_eyes(1.4)
	_busy = false
