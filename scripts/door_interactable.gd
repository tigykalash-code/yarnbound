extends Area3D
## Doorway that moves the player between the shop and the yarn hangar.
@export var display_name: String = "Дверь"
@export var prompt_text: String = "E — пройти"
@export var destination_position: Vector3 = Vector3.ZERO
@export var destination_yaw: float = 0.0
@export var destination_message: String = "Ты вошёл в другую комнату."

func _ready() -> void:
	add_to_group("interactable")
	collision_layer = 2
	collision_mask = 0
	monitorable = true

func interact(player: Node) -> void:
	if player.has_method("teleport_to"):
		player.teleport_to(destination_position, destination_yaw)
	if player.has_method("show_notice"):
		player.show_notice(destination_message)
