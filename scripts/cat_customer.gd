extends Node3D
## A cozy cat customer walks in from the street, buys one toy and heads home.
signal finished

var _player: Node
var _fur_material: StandardMaterial3D

func start_visit(
	player: Node,
	spawn_position: Vector3,
	door_outside: Vector3,
	door_inside: Vector3,
	counter_position: Vector3,
	street_exit: Vector3,
	fur_color: Color
) -> void:
	_player = player
	global_position = spawn_position
	_build_cat(fur_color)
	var route := create_tween()
	route.set_trans(Tween.TRANS_SINE)
	route.set_ease(Tween.EASE_IN_OUT)
	route.tween_property(self, "global_position", door_outside, 1.8)
	route.tween_property(self, "global_position", door_inside, 1.4)
	route.tween_property(self, "global_position", counter_position, 1.9)
	route.tween_callback(Callable(self, "_buy_toy"))
	route.tween_interval(2.2)
	route.tween_property(self, "global_position", door_inside, 1.5)
	route.tween_property(self, "global_position", street_exit, 2.0)
	route.tween_callback(Callable(self, "_finish_visit"))

func _buy_toy() -> void:
	if not is_instance_valid(_player):
		return
	var bought := ""
	if _player.has_method("sell_random_toy"):
		bought = String(_player.call("sell_random_toy"))
	if bought.is_empty() and _player.has_method("show_notice"):
		_player.call("show_notice", "Котик заглянул в мастерскую, но игрушек пока нет.")

func _finish_visit() -> void:
	finished.emit()
	queue_free()

func _build_cat(fur_color: Color) -> void:
	_fur_material = StandardMaterial3D.new()
	_fur_material.albedo_color = fur_color
	_fur_material.roughness = 1.0
	var dark_material := StandardMaterial3D.new()
	dark_material.albedo_color = Color("#3e3737")
	dark_material.roughness = 0.9
	var nose_material := StandardMaterial3D.new()
	nose_material.albedo_color = Color("#d889a0")
	nose_material.roughness = 0.8

	_add_sphere("Body", Vector3(0.36, 0.28, 0.48), Vector3(0.0, 0.38, -0.05), _fur_material)
	_add_sphere("Head", Vector3(0.32, 0.3, 0.31), Vector3(0.0, 0.51, 0.29), _fur_material)
	for side in [-1.0, 1.0]:
		var ear_mesh := CylinderMesh.new()
		ear_mesh.top_radius = 0.015
		ear_mesh.bottom_radius = 0.105
		ear_mesh.height = 0.25
		var ear := MeshInstance3D.new()
		ear.mesh = ear_mesh
		ear.position = Vector3(side * 0.18, 0.79, 0.27)
		ear.material_override = _fur_material
		add_child(ear)
		_add_sphere("Eye", Vector3(0.035, 0.045, 0.025), Vector3(side * 0.105, 0.53, 0.56), dark_material)
		_add_sphere("Paw", Vector3(0.13, 0.13, 0.15), Vector3(side * 0.22, 0.14, 0.08), _fur_material)
	_add_sphere("Nose", Vector3(0.045, 0.035, 0.035), Vector3(0.0, 0.43, 0.59), nose_material)
	_add_sphere("Tail", Vector3(0.09, 0.09, 0.34), Vector3(0.0, 0.52, -0.46), _fur_material)

func _add_sphere(part_name: String, part_scale: Vector3, part_position: Vector3, material: Material) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 12
	mesh.rings = 8
	var instance := MeshInstance3D.new()
	instance.name = part_name
	instance.mesh = mesh
	instance.scale = part_scale
	instance.position = part_position
	instance.material_override = material
	add_child(instance)
