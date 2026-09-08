## GuideLine — one thing the Guide says. Meant to be a scanned drawing of his lettering;
## until each line is drawn, the hand font stands in, with a pencil mark that says so,
## so nothing ships undrawn by accident.
extends Control

@onready var text_label: Label = $Text
@onready var picture: TextureRect = $Picture
@onready var mark: Label = $Mark

func _ready() -> void:
	clear()

func say(text: String, drawing: Texture2D = null) -> void:
	if drawing:
		picture.texture = drawing
		picture.visible = true
		text_label.visible = false
		mark.visible = false
	else:
		text_label.text = text
		text_label.visible = true
		picture.visible = false
		mark.visible = true
	visible = true

func clear() -> void:
	visible = false
	text_label.text = ""
	picture.texture = null
