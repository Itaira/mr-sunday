## The cabin. Placeholder: the old man, the locked door, the lamp are next.
## Dev buttons live here for now so the boat and the fork play clean.
extends Control

const MENU := "res://scenes/menu/menu.tscn"
const BOAT := "res://scenes/island/boat.tscn"
const FORK := "res://scenes/island/fork.tscn"

@onready var body: RichTextLabel = $Body
@onready var dev: HBoxContainer = $Dev

func _ready() -> void:
	body.text = "[i]The cabin. Bigger than it should be, and smaller than it was from the shore.[/i]\n\n"
	if GameState.has_flag("followed_dog"):
		body.text += "The dog went ahead. It's not here now.\n\n"
	elif GameState.has_flag("fork_left"):
		body.text += "You went left. It was the cabin anyway.\n\n"
	if GameState.has_item("bag"):
		body.text += "The bag is on your shoulder.\n\n"
	body.text += "[color=#d9cbb2]The old man, the locked door and the night lamp are next.[/color]"
	dev.visible = OS.is_debug_build()
	$Dev/EndLoop.pressed.connect(func():
		GameState.complete_loop()
		SceneRouter.reset_loop_to(MENU))
	$Dev/Menu.pressed.connect(func(): SceneRouter.blink_to(MENU))
	$Dev/Boat.pressed.connect(func(): SceneRouter.blink_to(BOAT))
	$Dev/Fork.pressed.connect(func(): SceneRouter.blink_to(FORK))
