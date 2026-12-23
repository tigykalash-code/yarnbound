extends Node3D
## Large industrial yarn hangar with a collectible yarn mountain.

const PICKUP_SCRIPT: Script = preload("res://scripts/yarn_pickup.gd")
const DOOR_SCRIPT: Script = preload("res://scripts/door_interactable.gd")

var _floor_material: StandardMaterial3D
var _wall_material: StandardMaterial3D
var _metal_material: StandardMaterial3D
var _wood_material: StandardMaterial3D

func _ready() -> void:
	_create_materials()
	_build_shell()
	_build_yarn_mountain()
	_build_storage_details()
	_build_exit_door()
	_build_lighting()

func _create_materials() -> void:
	_floor_material = _material("#716456", 0.95)
	_wall_material = _material("#b4a18b", 0.92)
	_metal_material = _material("#5d6264", 0.7)
	_wood_material = _material("#8d6044", 0.88)

func _material(color: String, roughness: float) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = Color(color)
	result.roughness = roughness
	return result

func _build_shell() -> void:
	_add_box("HangarFloor", Vector3(36.0, 0.35, 28.0), Vector3(0.0, -0.18, 0.0), _floor_material)
	_add_box("HangarRoof", Vector3(36.0, 0.35, 28.0), Vector3(0.0, 12.0, 0.0), _wall_material)
	_add_box("LeftWall", Vector3(0.35, 12.0, 28.0), Vector3(-18.0, 5.8, 0.0), _wall_material)
	_add_box("RightWall", Vector3(0.35, 12.0, 28.0), Vector3(18.0, 5.8, 0.0), _wall_material)
	_add_box("BackWall", Vector3(36.0, 12.0, 0.35), Vector3(0.0, 5.8, -14.0), _wall_material)

	# Wide opening at the front makes the hangar entrance easy to spot.
	_add_box("FrontWallLeft", Vector3(15.0, 12.0, 0.35), Vector3(-10.5, 5.8, 14.0), _wall_material)
	_add_box("FrontWallRight", Vector3(15.0, 12.0, 0.35), Vector3(10.5, 5.8, 14.0), _wall_material)
	_add_box("FrontWallAboveDoor", Vector3(6.0, 3.0, 0.35), Vector3(0.0, 10.3, 14.0), _wall_material)

	# Industrial support columns stay beside the yarn mound.
	for x in [-16.0, 16.0]:
		for z in [-11.0, 0.0, 11.0]:
			_add_box("SupportColumn", Vector3(0.32, 11.2, 0.32), Vector3(x, 5.6, z), _metal_material, false)
	for z in [-10.0, -3.0, 4.0, 11.0]:
		_add_box("RoofTruss", Vector3(35.0, 0.24, 0.3), Vector3(0.0, 11.1, z), _metal_material, false)

func _build_yarn_mountain() -> void:
	var yarn_colors: Array[Color] = [
		Color("#d9879c"), Color("#e5b96e"), Color("#8faea4"),
		Color("#9e91bb"), Color("#d77b61"), Color("#d8d0bd"),
		Color("#78a4bf"), Color("#c5a078"), Color("#bd7894"),
		Color("#89a6bb"), Color("#d2a45e"), Color("#a0a47a")
	]
	var index := 0
	for row in range(7):
		var count := 13 - row * 2
		for column in range(count):
			var spacing := 1.58
			var x := (float(column) - float(count - 1) * 0.5) * spacing
			var radius := 0.92 + float((column + row) % 3) * 0.08
			var y := radius + float(row) * 1.45
			var z := 2.6 - float(row) * 0.72 + float(column % 2) * 0.12
			var color := yarn_colors[index % yarn_colors.size()]
			_add_yarn_ball(Vector3(x, y, z), radius, color, index, row < 2)
			index += 1

	_add_yarn_ball(Vector3(-11.0, 0.85, 1.0), 0.85, Color("#e8c47a"), index, true)
	index += 1
	_add_yarn_ball(Vector3(11.0, 0.82, 0.4), 0.82, Color("#a7b8d0"), index, true)
	index += 1
	_add_yarn_ball(Vector3(-9.8, 0.8, -7.2), 0.8, Color("#c58baf"), index, true)
	index += 1
	_add_yarn_ball(Vector3(10.2, 0.82, -7.0), 0.82, Color("#8ca69a"), index, true)

func _add_yarn_ball(position: Vector3, radius: float, color: Color, index: int, collectible: bool) -> void:
	var root: Node3D
	if collectible:
		var area := Area3D.new()
		area.name = "YarnPickup_%02d" % index
		area.set_script(PICKUP_SCRIPT)
		area.set("yarn_color_name", _color_name(color))
		area.position = position
		area.collision_layer = 2
		area.collision_mask = 0
		var collision := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = radius * 1.15
		collision.shape = shape
		area.add_child(collision)
		add_child(area)
		root = area
	else:
		root = Node3D.new()
		root.name = "YarnBall_%02d" % index
		root.position = position
		add_child(root)

	var yarn_material := StandardMaterial3D.new()
	yarn_material.albedo_color = color
	yarn_material.roughness = 1.0
	var sphere_mesh := SphereMesh.new()
	sphere_mesh.radius = radius
	sphere_mesh.height = radius * 2.0
	sphere_mesh.radial_segments = 24
	sphere_mesh.rings = 16
	var sphere := MeshInstance3D.new()
	sphere.name = "WoundYarn"
	sphere.mesh = sphere_mesh
	sphere.material_override = yarn_material
	root.add_child(sphere)

	var strand_material := StandardMaterial3D.new()
	strand_material.albedo_color = color.lightened(0.15)
	strand_material.roughness = 1.0
	for band_index in range(2):
		var strand_mesh := TorusMesh.new()
		strand_mesh.inner_radius = radius * 0.82
		strand_mesh.outer_radius = radius * 0.89
		strand_mesh.rings = 24
		strand_mesh.ring_segments = 6
		var strand := MeshInstance3D.new()
		strand.mesh = strand_mesh
		strand.material_override = strand_material
		strand.rotation_degrees = Vector3(48.0 + float(band_index) * 72.0, float(band_index) * 39.0, 12.0)
		root.add_child(strand)

func _color_name(color: Color) -> String:
	if color.r > 0.7 and color.b > 0.45:
		return "Розовая"
	if color.g > color.r and color.g > color.b:
		return "Зелёная"
	if color.b > color.r and color.b > color.g:
		return "Голубая"
	if color.r > 0.7 and color.g > 0.55:
		return "Жёлтая"
	return "Цветная"

func _build_storage_details() -> void:
	for x in [-15.5, 15.5]:
		for z in [-8.0, 0.0, 8.0]:
			_add_box("StorageRack", Vector3(0.8, 3.8, 5.6), Vector3(x, 1.9, z), _metal_material, false)
			for shelf_y in [0.8, 2.0, 3.2]:
				_add_box("RackShelf", Vector3(1.1, 0.14, 5.4), Vector3(x, shelf_y, z), _wood_material, false)
	_add_box("WorkZoneMat", Vector3(6.0, 0.04, 4.0), Vector3(0.0, 0.025, 8.0), _wood_material, false)

func _build_exit_door() -> void:
	_add_box("HangarDoorPanel", Vector3(5.4, 8.6, 0.18), Vector3(0.0, 4.35, 13.72), _wood_material, false)
	_add_box("DoorStripe", Vector3(0.14, 8.5, 0.08), Vector3(0.0, 4.35, 13.6), _metal_material, false)
	_add_box("DoorFrameLeft", Vector3(0.24, 9.0, 0.3), Vector3(-2.9, 4.55, 13.7), _metal_material, false)
	_add_box("DoorFrameRight", Vector3(0.24, 9.0, 0.3), Vector3(2.9, 4.55, 13.7), _metal_material, false)

	var door := Area3D.new()
	door.name = "DoorToShop"
	door.set_script(DOOR_SCRIPT)
	door.set("display_name", "Выход в магазин")
	door.set("prompt_text", "E — вернуться в магазин")
	door.set("destination_position", Vector3(0.0, 0.05, 2.2))
	door.set("destination_yaw", PI)
	door.set("destination_message", "Ты вернулся в магазин игрушек.")
	door.position = Vector3(0.0, 1.2, 11.7)
	door.collision_layer = 2
	door.collision_mask = 0
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(4.8, 2.8, 1.8)
	collision.shape = shape
	door.add_child(collision)
	add_child(door)

func _build_lighting() -> void:
	var world_light := DirectionalLight3D.new()
	world_light.rotation_degrees = Vector3(-55.0, -28.0, 0.0)
	world_light.light_color = Color("#f6dfc2")
	world_light.light_energy = 0.45
	world_light.shadow_enabled = true
	add_child(world_light)
	for x in [-10.0, 0.0, 10.0]:
		for z in [-8.0, 4.0]:
			var lamp := OmniLight3D.new()
			lamp.position = Vector3(x, 10.2, z)
			lamp.light_color = Color("#ffe0b4")
			lamp.light_energy = 1.35
			lamp.omni_range = 13.0
			lamp.shadow_enabled = false
			add_child(lamp)

func _add_box(
	object_name: String,
	size: Vector3,
	position: Vector3,
	material: Material,
	solid: bool = true
) -> Node3D:
	var root: Node3D
	if solid:
		root = StaticBody3D.new()
	else:
		root = Node3D.new()
	root.name = object_name
	root.position = position
	add_child(root)
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = material
	root.add_child(mesh_instance)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		(root as StaticBody3D).add_child(collision)
	return root
