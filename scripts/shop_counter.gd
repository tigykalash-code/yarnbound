extends Area3D
## Toy sales counter, ready for the crafting/economy milestone.
@export var display_name: String = "Прилавок магазина"
@export var prompt_text: String = "E — поговорить с продавцом"

func _ready() -> void:
	add_to_group("interactable")
	collision_layer = 2
	collision_mask = 0
	monitorable = true

func interact(player: Node) -> void:
	if player.has_method("sell_toys"):
		player.sell_toys()
