extends Area3D
## Sliding physical door to the yarn hangar. It closes after the player walks through.
@export var display_name: String = "Дверь в ангар"
@export var prompt_text: String = "E — открыть дверь"

var _door_body: AnimatableBody3D
var _door_tween: Tween
var _is_open: bool = false

func _ready() -> void:
	add_to_group("interactable")
	collision_layer = 2
	collision_mask = 1
	monitoring = true
	monitorable = true
	body_exited.connect(_on_body_exited)
	_create_door_panel()

func _create_door_panel() -> void:
	_door_body = AnimatableBody3D.new()
	_door_body.name = "DoorPanel"
	_door_body.collision_layer = 1
	_door_body.collision_mask = 0
	_door_body.sync_to_physics = true
	add_child(_door_body)

	var panel_material := StandardMaterial3D.new()
	panel_material.albedo_color = Color("#76513d")
	panel_material.roughness = 0.9
	var panel_mesh := BoxMesh.new()
	panel_mesh.size = Vector3(0.16, 2.75, 2.35)
	var panel_instance := MeshInstance3D.new()
	panel_instance.mesh = panel_mesh
	panel_instance.material_override = panel_material
	_door_body.add_child(panel_instance)

	var panel_collision := CollisionShape3D.new()
	var panel_shape := BoxShape3D.new()
	panel_shape.size = panel_mesh.size
	panel_collision.shape = panel_shape
	_door_body.add_child(panel_collision)

	var inset_material := StandardMaterial3D.new()
	inset_material.albedo_color = Color("#a87551")
	inset_material.roughness = 0.9
	var inset_mesh := BoxMesh.new()
	inset_mesh.size = Vector3(0.035, 2.3, 1.95)
	var inset := MeshInstance3D.new()
	inset.mesh = inset_mesh
	inset.position.x = 0.095
	inset.material_override = inset_material
	_door_body.add_child(inset)

func interact(player: Node) -> void:
	_set_open(not _is_open)
	if player.has_method("show_notice"):
		player.show_notice("Дверь открыта. Проходи в ангар!" if _is_open else "Дверь закрыта.")

func _set_open(open: bool) -> void:
	_is_open = open
	prompt_text = "E — закрыть дверь" if _is_open else "E — открыть дверь"
	if _door_tween != null and _door_tween.is_running():
		_door_tween.kill()
	_door_tween = create_tween()
	_door_tween.set_trans(Tween.TRANS_SINE)
	_door_tween.set_ease(Tween.EASE_IN_OUT)
	var target_position := Vector3(0.0, 0.0, 2.65 if _is_open else 0.0)
	_door_tween.tween_property(_door_body, "position", target_position, 0.55)

func _on_body_exited(body: Node3D) -> void:
	if not (body is CharacterBody3D):
		return
	get_tree().create_timer(1.0).timeout.connect(_close_if_clear)

func _close_if_clear() -> void:
	if not _is_open:
		return
	for body in get_overlapping_bodies():
		if body is CharacterBody3D:
			return
	_set_open(false)
