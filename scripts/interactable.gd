extends Area3D
## Base script for objects the player can use with the E key.
@export var display_name: String = "Предмет"
@export var prompt_text: String = "E — взаимодействовать"

func _ready() -> void:
	add_to_group("interactable")
	collision_layer = 2
	collision_mask = 0
	monitorable = true

func interact(_player: Node) -> void:
	pass
