## Prologue — the plane. Placeholder: text and two choices that are one choice.
extends Control

const NEXT := "res://scenes/island/boat.tscn"

@onready var body: RichTextLabel = $Body
@onready var window_btn: Button = $Choices/Window
@onready var eyes_btn: Button = $Choices/Eyes

func _ready() -> void:
	body.text = _copy()
	window_btn.pressed.connect(_choose.bind("window"))
	eyes_btn.pressed.connect(_choose.bind("eyes"))

func _copy() -> String:
	var t := "[i]Seatbelt sign. The cabin lights are low.[/i]\n\n"
	t += "The man in the seat beside you is asleep with his eyes open.\n\n"
	if GameState.is_corrupted():
		t += "[color=#bfd0ea]You have been here before. The seat remembers.[/color]\n\n"
	return t

func _choose(which: String) -> void:
	GameState.set_flag("prologue_choice_" + which)
	# both choices close his eyes. that's the point.
	window_btn.disabled = true
	eyes_btn.disabled = true
	body.text += "\nYou close your eyes."
	await get_tree().create_timer(1.1).timeout
	SceneRouter.blink_to(NEXT, 1.0)
