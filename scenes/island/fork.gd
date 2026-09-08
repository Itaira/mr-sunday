## The fork. Placeholder: right to the cabin, left unmarked, the dog only at the edge of the lens.
## Dev buttons live here now so the boat can be played clean.
extends Control

const MENU := "res://scenes/menu/menu.tscn"
const BOAT := "res://scenes/island/boat.tscn"

@onready var body: RichTextLabel = $Body
@onready var dev: HBoxContainer = $Dev

func _ready() -> void:
	body.text = "[i]A fork. Right, a cabin. Left, nothing marked.[/i]\n\n"
	if GameState.has_item("bag"):
		body.text += "The bag is on your shoulder. It's heavier than it looks.\n\n"
	if GameState.has_item("mirror"):
		body.text += "[color=#d9cbb2]Something in it is glitching, faintly.[/color]\n\n"
	body.text += "[color=#d9cbb2]The fork, the cabin and the road are next.[/color]"
	dev.visible = OS.is_debug_build()
	$Dev/EndLoop.pressed.connect(func():
		GameState.complete_loop()
		SceneRouter.reset_loop_to(MENU))
	$Dev/Menu.pressed.connect(func(): SceneRouter.blink_to(MENU))
	$Dev/Boat.pressed.connect(func(): SceneRouter.blink_to(BOAT))
