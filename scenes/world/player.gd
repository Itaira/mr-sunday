## Player — his body. A capsule that walks, jumps and falls, with the camera at eye height.
## Click takes the mouse; the mouse turns him fully; WASD walks; space jumps; esc frees the mouse.
## sit() puts him in a seat: no walking, the head turns as far as a seated man's does.
class_name Player
extends CharacterBody3D

signal interact_pressed
signal tidy_pressed

@export var speed := 3.2
@export var jump_speed := 4.2
@export var sensitivity := 0.11        ## degrees per mouse pixel
@export var eye_height := 1.6
@export var seated_eye_height := 1.15

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var shape: CollisionShape3D = $Shape

var yaw := 0.0            ## degrees, the body
var pitch := 0.0          ## degrees, the head
var yaw_limit := 0.0      ## 0 = free; otherwise +- around seat_yaw
var seat_yaw := 0.0
var seated := false
var can_move := true      ## false: the world holds him still (cutscenes, the menu)
var allow_capture := true ## false while a choice is on screen
var _captured := false
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _seat: Node3D

func _ready() -> void:
	head.position.y = eye_height
	_apply_look()

func captured() -> bool:
	return _captured

func grab_mouse(on: bool) -> void:
	_captured = on
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if on else Input.MOUSE_MODE_VISIBLE

func look(yaw_deg: float, pitch_deg := 0.0) -> void:
	yaw = yaw_deg
	pitch = pitch_deg
	_apply_look()

func _apply_look() -> void:
	if yaw_limit > 0.0:
		yaw = clampf(yaw, seat_yaw - yaw_limit, seat_yaw + yaw_limit)
	pitch = clampf(pitch, -85.0, 85.0)
	rotation_degrees.y = yaw
	head.rotation_degrees.x = pitch

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _captured:
		grab_mouse(false)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseMotion and _captured:
		yaw -= event.relative.x * sensitivity
		pitch -= event.relative.y * sensitivity * 0.8
		_apply_look()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not _captured:
			if allow_capture:
				grab_mouse(true)
				get_viewport().set_input_as_handled()
			return
		interact_pressed.emit()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact"):
		interact_pressed.emit()
	if event.is_action_pressed("tidy"):
		tidy_pressed.emit()

func _physics_process(delta: float) -> void:
	if seated or not can_move:
		velocity = Vector3.ZERO
		return
	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_speed
	var v := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := (transform.basis * Vector3(v.x, 0.0, v.y))
	if dir.length() > 1.0:
		dir = dir.normalized()
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	move_and_slide()

# --- seated --------------------------------------------------------------------
func sit(seat: Node3D, limit := 70.0, duration := 0.8) -> void:
	## the seat's -Z is the way he faces. the body slides into it; the eyes come down.
	seated = true
	_seat = seat
	shape.disabled = true
	velocity = Vector3.ZERO
	seat_yaw = seat.global_rotation_degrees.y
	yaw_limit = 0.0
	var tw := create_tween().set_parallel(true).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "global_position", seat.global_position, duration)
	tw.tween_property(self, "yaw", seat_yaw, duration)
	tw.tween_property(self, "pitch", 0.0, duration)
	tw.tween_property(head, "position:y", seated_eye_height, duration)
	tw.tween_method(func(_t): _apply_look(), 0.0, 1.0, duration)
	await tw.finished
	yaw_limit = limit
	_apply_look()

func stand() -> void:
	seated = false
	_seat = null
	yaw_limit = 0.0
	shape.disabled = false
	head.position.y = eye_height
