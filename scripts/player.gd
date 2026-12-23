extends CharacterBody3D
## Simple, reusable first-person controller for Yarnbound.

@export var walk_speed: float = 4.2
@export var sprint_speed: float = 6.4
@export var acceleration: float = 15.0
@export var mouse_sensitivity: float = 0.0022
@export var look_up_limit_degrees: float = 86.0

@onready var head: Node3D = $Head

var _gravity: float = 9.8


func _ready() -> void:
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.button_index == MOUSE_BUTTON_LEFT and mouse_button.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var mouse_motion := event as InputEventMouseMotion
		rotate_y(-mouse_motion.relative.x * mouse_sensitivity)
		head.rotate_x(-mouse_motion.relative.y * mouse_sensitivity)
		var limit_radians := deg_to_rad(look_up_limit_degrees)
		head.rotation.x = clampf(head.rotation.x, -limit_radians, limit_radians)


func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_back"
	)
	var local_direction := Vector3(input_vector.x, 0.0, input_vector.y)
	var world_direction := (global_transform.basis * local_direction).normalized()

	var current_speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed
	var target_x := world_direction.x * current_speed
	var target_z := world_direction.z * current_speed

	velocity.x = move_toward(velocity.x, target_x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_z, acceleration * delta)

	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= _gravity * delta

	move_and_slide()
