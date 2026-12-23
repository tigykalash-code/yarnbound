extends CharacterBody3D
## First-person controller, interaction ray and simple prototype inventory.
signal yarn_changed(total: int)
signal economy_changed(coins: int, toys: int)
signal notice_requested(message: String)

@export var walk_speed: float = 4.2
@export var sprint_speed: float = 6.4
@export var acceleration: float = 15.0
@export var mouse_sensitivity: float = 0.0022
@export var look_up_limit_degrees: float = 86.0
@export var interaction_distance: float = 3.8

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

var yarn_count: int = 0
var coins: int = 0
var toy_count: int = 0
var _gravity: float = 9.8
var _prompt_label: Label
var _current_target: Area3D

func _ready() -> void:
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func set_interaction_prompt(label: Label) -> void:
	_prompt_label = label

func _unhandled_input(event: InputEvent) -> void:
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

func _process(_delta: float) -> void:
	_update_interaction()

func _update_interaction() -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		_set_prompt("")
		_current_target = null
		return
	var ray_start := camera.global_position
	var ray_end := ray_start - camera.global_basis.z * interaction_distance
	var query := PhysicsRayQueryParameters3D.create(ray_start, ray_end)
	query.collision_mask = 2
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var target: Area3D = null
	if not hit.is_empty():
		target = hit.get("collider") as Area3D
	if target == null or not target.is_in_group("interactable"):
		_current_target = null
		_set_prompt("")
		return
	_current_target = target
	var prompt := String(target.get("prompt_text"))
	if prompt.is_empty():
		prompt = "E — взаимодействовать"
	_set_prompt(prompt)
	if Input.is_action_just_pressed("interact") and target.has_method("interact"):
		target.call("interact", self)

func _set_prompt(value: String) -> void:
	if is_instance_valid(_prompt_label):
		_prompt_label.text = value
		_prompt_label.visible = not value.is_empty()

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var local_direction := Vector3(input_vector.x, 0.0, input_vector.y)
	var world_direction := (global_transform.basis * local_direction).normalized()
	var current_speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed
	velocity.x = move_toward(velocity.x, world_direction.x * current_speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, world_direction.z * current_speed, acceleration * delta)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= _gravity * delta
	move_and_slide()

func add_yarn(amount: int = 1, color_name: String = "Цветная") -> void:
	yarn_count += maxi(amount, 0)
	yarn_changed.emit(yarn_count)
	show_notice("Подобран моток: %s  •  Пряжи: %d" % [color_name, yarn_count])

func sell_toys() -> void:
	if toy_count <= 0:
		show_notice("Пока нечего продавать. Сначала свяжи игрушки!")
		return
	var earned := toy_count * 10
	coins += earned
	toy_count = 0
	economy_changed.emit(coins, toy_count)
	show_notice("Игрушки проданы! Получено монет: %d" % earned)

func teleport_to(destination: Vector3, yaw: float) -> void:
	global_position = destination
	rotation.y = yaw
	velocity = Vector3.ZERO
	_current_target = null
	_set_prompt("")

func show_notice(message: String) -> void:
	notice_requested.emit(message)
