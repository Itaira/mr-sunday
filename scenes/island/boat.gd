## The boat. Placeholder: the bag choice, which isn't one.
extends Control

const MENU := "res://scenes/menu/menu.tscn"

@onready var body: RichTextLabel = $Body
@onready var take_btn: Button = $Choices/Take
@onready var leave_btn: Button = $Choices/Leave
@onready var dev: HBoxContainer = $Dev
@onready var dev_end: Button = $Dev/EndLoop
@onready var dev_menu: Button = $Dev/Menu

var _refusals := 0

func _ready() -> void:
	body.text = _opening()
	take_btn.pressed.connect(_take)
	leave_btn.pressed.connect(_leave)
	dev.visible = OS.is_debug_build()
	dev_end.pressed.connect(func():
		GameState.complete_loop()
		SceneRouter.reset_loop_to(MENU))
	dev_menu.pressed.connect(func(): SceneRouter.blink_to(MENU))

func _opening() -> String:
	var t := "[i]Night. Water. Oars.[/i]\n\n"
	t += "A man in a robe is rowing. He hasn't looked at you.\n\n"
	t += "\"You forgot your bag, sir.\"\n\n"
	if GameState.is_corrupted():
		t += "[color=#6f7873]Something in the bag is glitching, faintly, like a screen that won't settle.[/color]\n\n"
	return t

func _take() -> void:
	GameState.take("bag")
	if GameState.is_corrupted():
		GameState.take("mirror")
	body.text += "\nYou take it. The boat turns toward the shore.\n\n[color=#6f7873]The island is not built yet. That's next.[/color]"
	take_btn.disabled = true
	leave_btn.disabled = true

func _leave() -> void:
	_refusals += 1
	match _refusals:
		1: body.text += "\nThe boat doesn't land.\n"
		2: body.text += "\n\"You'll want it, sir.\"\n"
		_: body.text += "\n\"Everyone comes back for it.\"\n"
