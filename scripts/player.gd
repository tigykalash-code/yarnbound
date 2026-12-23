extends CharacterBody3D
## First-person controller, yarn collection, crafting and toy inventory.
signal yarn_changed(total: int)
signal economy_changed(coins: int, toys: int)
signal inventory_changed
signal notice_requested(message: String)
signal knitting_requested
signal inventory_requested
signal toy_crafted(toy_id: String)

const TOY_RECIPES: Dictionary = {
	"rabbit": {"name": "Зайчик", "yarn_cost": 4, "price": 22, "color": Color("#d98b9d")},
	"bear": {"name": "Медвежонок", "yarn_cost": 5, "price": 26, "color": Color("#d6a36f")},
	"cat": {"name": "Котик", "yarn_cost": 4, "price": 24, "color": Color("#8faea4")},
	"star": {"name": "Звёздочка", "yarn_cost": 3, "price": 18, "color": Color("#e7c76d")}
}

@export var walk_speed: float = 4.2
@export var sprint_speed: float = 6.4
@export var acceleration: float = 15.0
@export var jump_velocity: float = 5.2
@export var mouse_sensitivity: float = 0.0022
@export var look_up_limit_degrees: float = 86.0
@export var interaction_distance: float = 3.8

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

var yarn_count: int = 0
var coins: int = 0
var toy_count: int = 0
var toy_inventory: Dictionary = {"rabbit": 0, "bear": 0, "cat": 0, "star": 0}
var _gravity: float = 9.8
var _prompt_label: Label
var _current_target: Area3D

func _ready() -> void:
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	add_to_group("player")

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
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_action_just_pressed("inventory"):
		inventory_requested.emit()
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
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
		if not is_on_floor():
			velocity.y -= _gravity * delta
		else:
			velocity.y = 0.0
		move_and_slide()
		return
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var local_direction := Vector3(input_vector.x, 0.0, input_vector.y)
	var world_direction := (global_transform.basis * local_direction).normalized()
	var current_speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed
	velocity.x = move_toward(velocity.x, world_direction.x * current_speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, world_direction.z * current_speed, acceleration * delta)
	if is_on_floor():
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity
		else:
			velocity.y = 0.0
	else:
		velocity.y -= _gravity * delta
	move_and_slide()

func add_yarn(amount: int = 1, color_name: String = "Цветная") -> void:
	var collected := maxi(amount, 0)
	if collected <= 0:
		return
	yarn_count += collected
	yarn_changed.emit(yarn_count)
	inventory_changed.emit()
	show_notice("Подобран моток: %s  •  Пряжи: %d" % [color_name, yarn_count])

func get_recipe_data(toy_id: String) -> Dictionary:
	return TOY_RECIPES.get(toy_id, {})

func craft_toy(toy_id: String) -> bool:
	var recipe: Dictionary = get_recipe_data(toy_id)
	if recipe.is_empty():
		return false
	var cost := int(recipe.get("yarn_cost", 0))
	if yarn_count < cost:
		show_notice("Не хватает пряжи: нужно %d мотка." % cost)
		return false
	yarn_count -= cost
	toy_inventory[toy_id] = int(toy_inventory.get(toy_id, 0)) + 1
	toy_count += 1
	yarn_changed.emit(yarn_count)
	economy_changed.emit(coins, toy_count)
	inventory_changed.emit()
	toy_crafted.emit(toy_id)
	show_notice("Готово! Связана игрушка: %s." % String(recipe.get("name", toy_id)))
	return true

func get_available_toy_ids() -> Array[String]:
	var available: Array[String] = []
	for key in toy_inventory.keys():
		if int(toy_inventory.get(key, 0)) > 0:
			available.append(String(key))
	return available

func sell_toy(toy_id: String) -> bool:
	var recipe: Dictionary = get_recipe_data(toy_id)
	if recipe.is_empty() or int(toy_inventory.get(toy_id, 0)) <= 0:
		return false
	toy_inventory[toy_id] = int(toy_inventory.get(toy_id, 0)) - 1
	toy_count = maxi(toy_count - 1, 0)
	var earned := int(recipe.get("price", 0))
	coins += earned
	economy_changed.emit(coins, toy_count)
	inventory_changed.emit()
	show_notice("Котик купил «%s»! +%d монет." % [String(recipe.get("name", toy_id)), earned])
	return true

func sell_random_toy() -> String:
	var available := get_available_toy_ids()
	if available.is_empty():
		return ""
	var chosen := available[randi_range(0, available.size() - 1)]
	if sell_toy(chosen):
		return chosen
	return ""

func sell_toys() -> void:
	if toy_count <= 0:
		show_notice("Пока нечего продавать. Сначала свяжи игрушку!")
		return
	var sold := 0
	var earned := 0
	for key in toy_inventory.keys():
		var amount := int(toy_inventory.get(key, 0))
		var recipe: Dictionary = get_recipe_data(String(key))
		sold += amount
		earned += amount * int(recipe.get("price", 0))
		toy_inventory[key] = 0
	if sold <= 0:
		return
	toy_count = 0
	coins += earned
	economy_changed.emit(coins, toy_count)
	inventory_changed.emit()
	show_notice("Продано игрушек: %d  •  Получено монет: %d" % [sold, earned])

func teleport_to(destination: Vector3, yaw: float) -> void:
	global_position = destination
	rotation.y = yaw
	velocity = Vector3.ZERO
	_current_target = null
	_set_prompt("")

func show_notice(message: String) -> void:
	notice_requested.emit(message)
