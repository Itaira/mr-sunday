## The main menu: the shore at night, rendered live behind the title. The camera drifts along
## the waterline; the moon grins over the water; the boat waits out on it. After the first loop
## the menu is corrupted: the lantern is out, the grin is full, and the options say what they say.
extends WorldStation

const PROLOGUE := "res://scenes/prologue/plane.tscn"
const TITLE := "Mr Sunday"
const TARGET := "Corvin"

const CLEAN_OPTIONS := [
	"Volume",
	"Subtitles",
	"Fullscreen",
]
const CORRUPT_OPTIONS := [
	"Difficulty: Eternal",
	"Subtitles: They can't hear you either",
	"Volume: Muffled (recommended)",
	"Language: ▚▞▚ ▞▚▞ ▚▞",
	"Brightness: Blind Man's View",
	"Autosave: i want to die i want to die i want to die",
	"Field of view: Frog Eyes",
	"Player name: Corvin",
]

@onready var title: Label = $UI/Title
@onready var title_rule: Control = $UI/TitleRule
@onready var weight: Label = $UI/Weight
@onready var btn_new: Button = $UI/Buttons/NewGame
@onready var btn_continue: Button = $UI/Buttons/Continue
@onready var btn_options: Button = $UI/Buttons/Options
@onready var btn_quit: Button = $UI/Buttons/Quit
@onready var menu_hover: Control = $UI/MenuHover
@onready var options_list: Label = $UI/OptionsList
@onready var thud: Label = $UI/Thud
@onready var menu_hint: Label = $UI/MenuHint
@onready var idle: Timer = $IdleTimer

var _shift := 0
var _waiting_tween: Tween
var _drift: Tween
var _moon: Moon
var _boat: Prop
var _lantern: Lamp
var _guide: Prop
var _boat_far := Vector3(-14.0, -0.2, 36.0)
var _boat_near := Vector3(0.9, -0.2, 8.4)

func _build_world() -> void:
	kind = "island"
	var t := Terrain.make(Rect2(-90, -200, 180, 216), 7, [PackedVector2Array([Vector2(0, 9), Vector2(0, -12)])], [], 6.0)
	world.add_child(t)
	world.add_child(Water.make())
	_moon = Moon.make(Vector3(-0.35, 0.3, 0.88), 420.0, 170.0)   # over the water, where he looks
	world.add_child(_moon)
	world.add_child(Forest.make(t, 140 if Look.is_web else 300, [Rect2(-90, -4, 180, 30)], [], 3, Rect2(-70, -120, 140, 118), 2.0, 2.4))
	_boat = Prop.make("boat", "none", Vector3.ONE, Color.WHITE, false)
	Shells.boat(_boat)
	_boat.position = _boat_far
	_boat.rotation_degrees.y = 160.0
	world.add_child(_boat)
	var guide := Prop.make("guide", "none", Vector3.ONE, Color.WHITE, false)
	Shells.figure_seated(guide)
	guide.position = Vector3(0, 0.5, 0.9)
	guide.rotation_degrees.y = 0.0     # models face +Z: he faces the stern, and rows
	_boat.add_child(guide)
	if guide.actor:
		guide.actor.seat_height = 0.38
	_guide = guide
	_lantern = Lamp.make(P.COLD, 2.0, 8.0, 0.25)
	_lantern.position = Vector3(0, 1.1, -2.1)
	_boat.add_child(_lantern)
	light(Vector3(12.5, 1.9, -29.0), P.TALLOW, 3.0, 8.0, 0.08).name = "TheWindow"
	for i in 4:
		var r := Prop.make("rock_%s" % ["a", "b", "c"][i % 3], "rock", Vector3(0.9 + (i % 2) * 0.5, 0.7, 1.0), Color.WHITE, false)
		r.position = Vector3(-7.0 + i * 4.4, t.height_at(-7.0 + i * 4.4, 4.0), 4.0)
		world.add_child(r)
	# he isn't here yet: the camera stands on the sand and looks out
	player.can_move = false
	player.allow_capture = false
	crosshair.visible = false
	hint.text = ""

func _opening() -> void:
	take_spawn()
	teleport(Vector3(-4.0, 0, 2.5), 170.0)
	player.look(170.0, 4.0)
	_start_drift()
	btn_new.pressed.connect(_on_new)
	btn_continue.pressed.connect(_on_continue)
	btn_options.pressed.connect(_on_options)
	btn_quit.pressed.connect(_on_quit)
	btn_quit.mouse_entered.connect(_on_quit_hover)
	btn_continue.mouse_entered.connect(_on_continue_hover)
	btn_continue.mouse_exited.connect(func(): menu_hint.text = "")
	for b in [btn_new, btn_continue, btn_options, btn_quit]:
		b.mouse_entered.connect(_on_hover.bind(b))
		b.mouse_exited.connect(_on_unhover.bind(b))
	idle.timeout.connect(_on_idle)
	title_rule.target = title
	_build()
	# the game arrives with the lids closed; open them.
	SceneRouter.open_eyes(1.2)
	_dev_jump()

func _start_drift() -> void:
	if _drift:
		_drift.kill()
	_drift = create_tween().set_loops().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	_drift.tween_property(player, "global_position:x", 4.0, 70.0)
	_drift.parallel().tween_property(player, "yaw", 186.0, 70.0)
	_drift.tween_property(player, "global_position:x", -4.0, 70.0)
	_drift.parallel().tween_property(player, "yaw", 170.0, 70.0)

func _process(delta: float) -> void:
	super(delta)
	if _boat:
		_boat.rotation_degrees.z = sin(_t * 0.9) * 1.4
		_boat.position.y = -0.2 + sin(_t * 0.7) * 0.05
		if Step.world_ticked:
			Actor.row(_boat, _guide, Step.world_t)
	player.rotation_degrees.y = player.yaw   # the drift tween writes yaw; the body follows

func _dev_jump() -> void:
	## dev, web debug builds only: open .../index.html#boat to land on a scene directly.
	if not (OS.is_debug_build() and OS.has_feature("web")):
		return
	var hash: String = str(JavaScriptBridge.eval("location.hash", true))
	var scenes := {"#plane": PROLOGUE, "#kitchen": "res://scenes/prologue/kitchen.tscn", "#boat": "res://scenes/island/boat.tscn", "#island": "res://scenes/island/island.tscn", "#heaven": "res://scenes/heaven/gate.tscn"}
	if scenes.has(hash):
		SceneRouter.blink_to(scenes[hash], 0.1)
	elif DEV_SPOTS.has(hash.trim_prefix("#")):
		WorldStation.spawn = hash.trim_prefix("#")
		SceneRouter.blink_to("res://scenes/island/island.tscn", 0.1)

func _build() -> void:
	var corrupted := GameState.is_corrupted()
	_shift = 0
	title.text = TITLE
	options_list.visible = false
	thud.text = ""
	menu_hint.text = ""
	menu_hover.target = null
	_boat.position = _boat_far
	# the corrupted menu uses less, never more: the lantern is out, and the moon has stopped pretending
	_lantern.visible = not corrupted
	var glow := _boat.part("lantern_glow")   # a boat.glb may carry the lit glass as its own node
	if glow:
		glow.visible = not corrupted
	_moon.set_grin(1.0 if corrupted else 0.0)
	if corrupted:
		weight.text = "(the bag is heavier now)"
		btn_continue.disabled = true
		options_list.text = "\n".join(_corrupt_options())
		idle.start()
	else:
		weight.text = ""
		btn_continue.disabled = GameState.bag.is_empty() and GameState.flags.is_empty()
		options_list.text = "\n".join(CLEAN_OPTIONS)
		idle.stop()

func _corrupt_options() -> Array:
	var list := CORRUPT_OPTIONS.duplicate()
	if Time.get_datetime_dict_from_system().weekday == 0:  # Sunday
		list.append("Today: yes")
	return list

# --- hover: a pencil line under the word ------------------------------------
func _on_hover(b: Button) -> void:
	if b.disabled:
		return
	menu_hover.target = b

func _on_unhover(b: Button) -> void:
	if menu_hover.target == b:
		menu_hover.target = null

# --- buttons ----------------------------------------------------------------
func _on_new() -> void:
	# a new game, or the second loop. GameState remembers which.
	SceneRouter.blink_to(PROLOGUE)

func _on_continue() -> void:
	# back to the island; the save knows what he has done
	SceneRouter.blink_to("res://scenes/island/island.tscn")

func _on_options() -> void:
	options_list.visible = not options_list.visible

func _on_quit() -> void:
	if GameState.is_corrupted():
		thud.text = "thud."
		thud.add_theme_font_size_override("font_size", 15 + mini(GameState.launches, 8))
		# TODO(audio): a body landing. louder every launch. AudioStreamPlayer + assets/audio/thud.ogg
		await get_tree().create_timer(1.6).timeout
	if OS.has_feature("web"):
		return  # you can't quit a browser tab from inside it. he stays.
	get_tree().quit()

func _on_quit_hover() -> void:
	if not GameState.is_corrupted():
		return
	_shift = mini(_shift + 1, TARGET.length() - 1)
	var s := ""
	for i in TITLE.length():
		s += TARGET[i] if (i < _shift and i < TARGET.length()) else TITLE[i]
	title.text = s
	title_rule.queue_redraw()

func _on_continue_hover() -> void:
	if GameState.is_corrupted():
		menu_hint.text = "you never left"

# --- idle: the boat comes ---------------------------------------------------
func _on_idle() -> void:
	if _waiting_tween:
		_waiting_tween.kill()
	_waiting_tween = create_tween().set_parallel(true).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	_waiting_tween.tween_property(_boat, "position:x", _boat_near.x, 60.0)
	_waiting_tween.tween_property(_boat, "position:z", _boat_near.z, 60.0)
	# the grin opens as a photograph would: smoothly. the only smooth thing on the shore.
	_waiting_tween.tween_method(func(g: float): _moon.set_grin(g), 0.0, 1.0, 6.0).set_delay(8.0)

func _stop_waiting() -> void:
	if _waiting_tween:
		_waiting_tween.kill()
		_waiting_tween = null
	if _boat.position.distance_to(_boat_far) > 0.1:
		var tw := create_tween().set_parallel(true)
		tw.tween_property(_boat, "position:x", _boat_far.x, 0.6)
		tw.tween_property(_boat, "position:z", _boat_far.z, 0.6)
	if GameState.is_corrupted():
		_moon.set_grin(1.0)
		idle.start()
	else:
		_moon.set_grin(0.0)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventKey or event is InputEventMouseButton:
		_stop_waiting()
	# dev: L toggles the corrupted state so the menu can be tested without a full loop.
	if OS.is_debug_build() and event.is_action_pressed("ui_debug_loop"):
		GameState.loops_completed = 0 if GameState.is_corrupted() else 1
		GameState.save_game()
		_build()
