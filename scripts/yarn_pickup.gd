extends Area3D
## A single skein that can be collected from the yarn mountain.
@export var yarn_color_name: String = "Цветная"
@export var amount: int = 1

func _ready() -> void:
	add_to_group("interactable")
	collision_layer = 2
	collision_mask = 0
	monitorable = true

func interact(player: Node) -> void:
	if player.has_method("add_yarn"):
		player.add_yarn(amount, yarn_color_name)
	queue_free()
