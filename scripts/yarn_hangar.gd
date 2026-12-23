extends Node3D
## Scenic yarn hangar. Skeins are environmental props, not collectibles.

var _floor_material: StandardMaterial3D
var _wall_material: StandardMaterial3D
var _metal_material: StandardMaterial3D
var _wood_material: StandardMaterial3D

func _ready() -> void:
	_create_materials()
	_build_shell()
	_build_yarn_mountain()
	_build_storage_details()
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
	_add_box("WestWallRear", Vector3(0.35, 12.0, 11.8), Vector3(-18.0, 5.8, -8.1), _wall_material)
	_add_box("WestWallFront", Vector3(0.35, 12.0, 11.8), Vector3(-18.0, 5.8, 8.1), _wall_material)
	_add_box("WestWallAbovePassage", Vector3(0.35, 9.0, 3.8), Vector3(-18.0, 7.5, 0.0), _wall_material)
	_add_box("EastWall", Vector3(0.35, 12.0, 28.0), Vector3(18.0, 5.8, 0.0), _wall_material)
	_add_box("BackWall", Vector3(36.0, 12.0, 0.35), Vector3(0.0, 5.8, -14.0), _wall_material)
	_add_box("FrontWall", Vector3(36.0, 12.0, 0.35), Vector3(0.0, 5.8, 14.0), _wall_material)

	for x in [-16.0, 16.0]:
		for z in [-11.0, 0.0, 11.0]:
			_add_box("SupportColumn", Vector3(0.32, 11.2, 0.32), Vector3(x, 5.6, z), _metal_material, false)
	for z in [-10.0, -3.0, 4.0, 11.0]:
		_add_box("RoofTruss", Vector3(35.0, 0.24, 0.3), Vector3(0.0, 11.1, z), _metal_material, false)

	var sign := Label3D.new()
	sign.text = "ГОРЫ ЦВЕТНОЙ ПРЯЖИ"
	sign.position = Vector3(-14.5, 4.0, 0.0)
	sign.rotation_degrees.y = 90.0
	sign.font_size = 48
	sign.pixel_size = 0.01
	sign.modulate = Color("#fff0dc")
	add_child(sign)

func _build_yarn_mountain() -> void:
	var yarn_colors: Array[Color] = [
		Color("#d9879c"), Color("#e5b96e"), Color("#8faea4"),
		Color("#9e91bb"), Color("#d77b61"), Color("#d8d0bd"),
		Color("#78a4bf"), Color("#c5a078"), Color("#bd7894"),
		Color("#89a6bb"), Color("#d2a45e"), Color("#a0a47a")
	]

	var ball_mesh := SphereMesh.new()
	ball_mesh.radius = 0.36
	ball_mesh.height = 0.72
	ball_mesh.radial_segments = 16
	ball_mesh.rings = 10
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.275
	ring_mesh.outer_radius = 0.315
	ring_mesh.rings = 20
	ring_mesh.ring_segments = 6

	var ball_transforms: Array[Transform3D] = []
	var ball_colors: Array[Color] = []
	var ring_transforms: Array[Transform3D] = []
	var ring_colors: Array[Color] = []
	var index := 0

	for layer in range(12):
		var half_width := 9.6 - float(layer) * 0.66
		var column_count := int(floor((half_width * 2.0) / 0.74)) + 1
		var depth_count := 16 - layer
		for depth_index in range(depth_count):
			for column in range(column_count):
				var x := -half_width + float(column) * 0.74
				var z := -5.4 + float(depth_index) * 0.72 + float(layer % 2) * 0.12
				var radius := 0.34 + float((index * 7 + layer) % 5) * 0.012
				var y := radius + float(layer) * 0.60 + float((column + depth_index) % 2) * 0.035
				var position := Vector3(x, y, z)
				var color := yarn_colors[index % yarn_colors.size()]
				var scale_factor := radius / 0.36
				ball_transforms.append(Transform3D(Basis().scaled(Vector3.ONE * scale_factor), position))
				ball_colors.append(color)
				for band in range(2):
					var rotation := Basis().rotated(Vector3.RIGHT, deg_to_rad(48.0 + float(band) * 72.0))
					rotation = rotation.rotated(Vector3.UP, deg_to_rad(float((index * 19 + band * 37) % 180)))
					ring_transforms.append(Transform3D(rotation.scaled(Vector3.ONE * scale_factor), position))
					ring_colors.append(color.lightened(0.15))
				index += 1

	_add_multimesh("YarnMountainBalls", ball_mesh, ball_transforms, ball_colors)
	_add_multimesh("YarnMountainStrands", ring_mesh, ring_transforms, ring_colors)

	# A low barrier marks the climbable edge; the mountain remains scenery for now.
	var blocker := StaticBody3D.new()
	blocker.name = "MountainBaseCollision"
	var blocker_shape := BoxShape3D.new()
	blocker_shape.size = Vector3(18.0, 1.35, 7.4)
	var blocker_collision := CollisionShape3D.new()
	blocker_collision.shape = blocker_shape
	blocker.position = Vector3(0.0, 0.68, -0.65)
	blocker.add_child(blocker_collision)
	add_child(blocker)

func _add_multimesh(instance_name: String, mesh: Mesh, transforms: Array[Transform3D], colors: Array[Color]) -> void:
	if transforms.is_empty():
		return
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for i in range(transforms.size()):
		multi.set_instance_transform(i, transforms[i])
		multi.set_instance_color(i, colors[i])
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.albedo_color = Color.WHITE
	material.roughness = 1.0
	var instance := MultiMeshInstance3D.new()
	instance.name = instance_name
	instance.multimesh = multi
	instance.material_override = material
	add_child(instance)

func _build_storage_details() -> void:
	for x in [-15.5, 15.5]:
		for z in [-8.0, 0.0, 8.0]:
			_add_box("StorageRack", Vector3(0.8, 3.8, 5.6), Vector3(x, 1.9, z), _metal_material, false)
			for shelf_y in [0.8, 2.0, 3.2]:
				_add_box("RackShelf", Vector3(1.1, 0.14, 5.4), Vector3(x, shelf_y, z), _wood_material, false)
	_add_box("RestAreaMat", Vector3(6.0, 0.04, 4.0), Vector3(-11.0, 0.025, 8.0), _wood_material, false)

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
			lamp.light_energy = 1.25
			lamp.omni_range = 13.0
			lamp.shadow_enabled = false
			add_child(lamp)

func _add_box(object_name: String, size: Vector3, position: Vector3, material: Material, solid: bool = true) -> void:
	var root: Node3D = StaticBody3D.new() if solid else Node3D.new()
	root.name = object_name
	root.position = position
	add_child(root)
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	root.add_child(instance)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		(root as StaticBody3D).add_child(collision)
