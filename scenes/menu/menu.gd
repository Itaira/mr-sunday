## The main menu. Paper. Clean on first launch; after the first loop it's a taped photograph of paper.
extends Control

const PROLOGUE := "res://scenes/prologue/prologue.tscn"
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

@onready var paper: ColorRect = $Paper
@onready var tape: ColorRect = $Tape
@onready var title: Label = $Title
@onready var title_rule: Control = $TitleRule
@onready var weight: Label = $Weight
@onready var btn_new: Button = $Buttons/NewGame
@onready var btn_continue: Button = $Buttons/Continue
@onready var btn_options: Button = $Buttons/Options
@onready var btn_quit: Button = $Buttons/Quit
@onready var hover: Control = $Hover
@onready var options_list: Label = $OptionsList
@onready var thud: Label = $Thud
@onready var hint: Label = $Hint
@onready var eyes: Control = $Eyes
@onready var boat: Control = $Boat
@onready var idle: Timer = $IdleTimer

var _shift := 0
var _waiting_tween: Tween

func _ready() -> void:
	btn_new.pressed.connect(_on_new)
	btn_options.pressed.connect(_on_options)
	btn_quit.pressed.connect(_on_quit)
	btn_quit.mouse_entered.connect(_on_quit_hover)
	btn_continue.mouse_entered.connect(_on_continue_hover)
	btn_continue.mouse_exited.connect(func(): hint.text = "")
	for b in [btn_new, btn_continue, btn_options, btn_quit]:
		b.mouse_entered.connect(_on_hover.bind(b))
		b.mouse_exited.connect(_on_unhover.bind(b))
	idle.timeout.connect(_on_idle)
	title_rule.target = title
	_build()
	# the game arrives with the lids closed; open them.
	SceneRouter.open_eyes(1.2)
	_dev_jump()

func _dev_jump() -> void:
	## dev, web debug builds only: open .../index.html#boat to land on a scene directly.
	if not (OS.is_debug_build() and OS.has_feature("web")):
		return
	var hash: String = str(JavaScriptBridge.eval("location.hash", true))
	var scenes := {"#boat": "res://scenes/island/boat.tscn", "#island": "res://scenes/island/island.tscn", "#prologue": PROLOGUE}
	var spots := ["shore", "fork", "yard", "inside", "road", "gate"]
	if scenes.has(hash):
		SceneRouter.blink_to(scenes[hash], 0.1)
	elif spots.has(hash.trim_prefix("#")):
		load("res://scenes/island/island.gd").spawn = hash.trim_prefix("#")
		SceneRouter.blink_to("res://scenes/island/island.tscn", 0.1)

func _build() -> void:
	var corrupted := GameState.is_corrupted()
	_shift = 0
	title.text = TITLE
	options_list.visible = false
	thud.text = ""
	hint.text = ""
	hover.target = null
	eyes.openness = 0.0
	boat.progress = 0.0
	# the corrupted menu is a photograph of paper, taped down. it uses less, never more.
	paper.material.set_shader_parameter("darken", 0.32 if corrupted else 0.0)
	paper.material.set_shader_parameter("grain", 0.09 if corrupted else 0.06)
	tape.visible = corrupted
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
	hover.target = b

func _on_unhover(b: Button) -> void:
	if hover.target == b:
		hover.target = null

# --- buttons ----------------------------------------------------------------
func _on_new() -> void:
	# a new game, or the second loop. GameState remembers which.
	SceneRouter.blink_to(PROLOGUE)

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
		hint.text = "you never left"

# --- idle: the boat comes ---------------------------------------------------
func _on_idle() -> void:
	if _waiting_tween:
		_waiting_tween.kill()
	_waiting_tween = create_tween().set_parallel(true)
	_waiting_tween.tween_property(boat, "progress", 1.0, 60.0)
	# the eyes open as a photograph would: smoothly. the only smooth thing on the page.
	_waiting_tween.tween_property(eyes, "openness", 1.0, 6.0).set_delay(8.0)

func _stop_waiting() -> void:
	if _waiting_tween:
		_waiting_tween.kill()
		_waiting_tween = null
	if boat.progress > 0.0 or eyes.openness > 0.0:
		var tw := create_tween().set_parallel(true)
		tw.tween_property(boat, "progress", 0.0, 0.4)
		tw.tween_property(eyes, "openness", 0.0, 0.8)
	if GameState.is_corrupted():
		idle.start()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventKey or event is InputEventMouseButton:
		_stop_waiting()
	# dev: L toggles the corrupted state so the menu can be tested without a full loop.
	if OS.is_debug_build() and event.is_action_pressed("ui_debug_loop"):
		GameState.loops_completed = 0 if GameState.is_corrupted() else 1
		GameState.save_game()
		_build()
