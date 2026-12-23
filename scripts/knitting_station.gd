extends Area3D
## Opens the recipe selection panel when the player uses the knitting table.
@export var display_name: String = "Вязальный стол"
@export var prompt_text: String = "E — выбрать рецепт и вязать"

func _ready() -> void:
	add_to_group("interactable")
	collision_layer = 2
	collision_mask = 0
	monitorable = true

func interact(player: Node) -> void:
	if player.has_signal("knitting_requested"):
		player.emit_signal("knitting_requested")
