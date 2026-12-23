extends CharacterBody3D
## Minimal first-person controller. No gameplay systems are attached.

@export var walk_speed: float = 4.2
@export var sprint_speed: float = 6.4
@export var acceleration: float = 15.0
@export var jump_velocity: float = 5.2
@export var mouse_sensitivity: float = 0.0022
@export var look_up_limit_degrees: float = 86.0

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

var _gravity: float = 9.8

func _ready() -> void:
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var mouse_motion := event as InputEventMouseMotion
		rotate_y(-mouse_motion.relative.x * mouse_sensitivity)
		head.rotate_x(-mouse_motion.relative.y * mouse_sensitivity)
		var limit_radians := deg_to_rad(look_up_limit_degrees)
		head.rotation.x = clampf(head.rotation.x, -limit_radians, limit_radians)

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		input_vector = Vector2.ZERO

	var local_direction := Vector3(input_vector.x, 0.0, input_vector.y)
	var world_direction := (global_transform.basis * local_direction).normalized()
	var current_speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed

	velocity.x = move_toward(velocity.x, world_direction.x * current_speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, world_direction.z * current_speed, acceleration * delta)

	if is_on_floor():
		if Input.is_action_just_pressed("jump") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			velocity.y = jump_velocity
		else:
			velocity.y = 0.0
	else:
		velocity.y -= _gravity * delta

	move_and_slide()
