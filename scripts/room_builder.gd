extends Node3D
## Procedurally builds the first cozy workshop from simple, reusable meshes.

var _wall_material: StandardMaterial3D
var _wood_material: StandardMaterial3D
var _dark_wood_material: StandardMaterial3D
var _trim_material: StandardMaterial3D
var _floor_material: StandardMaterial3D
var _glass_material: StandardMaterial3D
var _fabric_material: StandardMaterial3D


func _ready() -> void:
	_create_materials()
	_build_room_shell()
	_build_windows()
	_build_door()
	_build_worktable()
	_build_shelves()
	_build_yarn_mountain()
	_build_lighting_details()


func _create_materials() -> void:
	_wall_material = _make_material("#e8d8c6", 0.92)
	_wood_material = _make_material("#a96f49", 0.86)
	_dark_wood_material = _make_material("#684632", 0.9)
	_trim_material = _make_material("#d6a77a", 0.78)
	_floor_material = _make_material("#8a6148", 0.9)
	_fabric_material = _make_material("#b98975", 1.0)

	_glass_material = StandardMaterial3D.new()
	_glass_material.albedo_color = Color(0.48, 0.72, 0.82, 0.48)
	_glass_material.roughness = 0.2
	_glass_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA


func _make_material(color: String, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color)
	material.roughness = roughness
	return material


func _build_room_shell() -> void:
	_add_box("Floor", Vector3(14.0, 0.3, 12.0), Vector3(0.0, -0.15, 0.0), _floor_material)
	_add_box("Ceiling", Vector3(14.0, 0.25, 12.0), Vector3(0.0, 4.15, 0.0), _wall_material, false)

	_add_box("LeftWall", Vector3(0.35, 4.2, 12.0), Vector3(-7.0, 2.0, 0.0), _wall_material)
	_add_box("RightWall", Vector3(0.35, 4.2, 12.0), Vector3(7.0, 2.0, 0.0), _wall_material)

	# The rear wall is split around two wide windows.
	_add_box("BackWallLower", Vector3(14.0, 1.2, 0.35), Vector3(0.0, 0.6, -6.0), _wall_material)
	_add_box("BackWallUpper", Vector3(14.0, 1.2, 0.35), Vector3(0.0, 3.6, -6.0), _wall_material)
	_add_box("BackWallLeft", Vector3(2.15, 2.4, 0.35), Vector3(-5.925, 2.4, -6.0), _wall_material)
	_add_box("BackWallMiddle", Vector3(5.5, 2.4, 0.35), Vector3(0.0, 2.4, -6.0), _wall_material)
	_add_box("BackWallRight", Vector3(2.15, 2.4, 0.35), Vector3(5.925, 2.4, -6.0), _wall_material)

	# Entry wall with a closed decorative door opening.
	_add_box("FrontWallLeft", Vector3(6.0, 4.2, 0.35), Vector3(-4.0, 2.0, 6.0), _wall_material)
	_add_box("FrontWallRight", Vector3(6.0, 4.2, 0.35), Vector3(4.0, 2.0, 6.0), _wall_material)
	_add_box("FrontWallAboveDoor", Vector3(2.0, 1.2, 0.35), Vector3(0.0, 3.6, 6.0), _wall_material)


func _build_windows() -> void:
	_add_window(-3.8, "LeftWindow")
	_add_window(3.8, "RightWindow")


func _add_window(center_x: float, window_name: String) -> void:
	_add_box(window_name + "Glass", Vector3(2.0, 1.72, 0.035), Vector3(center_x, 2.4, -5.79), _glass_material, false)

	for side in [-1.0, 1.0]:
		_add_box(
			window_name + "SideFrame",
			Vector3(0.12, 2.05, 0.13),
			Vector3(center_x + side * 1.08, 2.4, -5.76),
			_trim_material,
			false
		)
	_add_box(window_name + "TopFrame", Vector3(2.28, 0.12, 0.13), Vector3(center_x, 3.42, -5.76), _trim_material, false)
	_add_box(window_name + "BottomFrame", Vector3(2.28, 0.12, 0.13), Vector3(center_x, 1.38, -5.76), _trim_material, false)
	_add_box(window_name + "Crossbar", Vector3(2.05, 0.07, 0.14), Vector3(center_x, 2.4, -5.73), _trim_material, false)


func _build_door() -> void:
	_add_box("DoorPanel", Vector3(1.72, 2.78, 0.14), Vector3(0.0, 1.39, 5.78), _dark_wood_material)
	_add_box("DoorInset", Vector3(1.35, 2.35, 0.035), Vector3(0.0, 1.42, 5.69), _wood_material, false)

	for side in [-1.0, 1.0]:
		_add_box("DoorFrame", Vector3(0.14, 2.95, 0.2), Vector3(side * 0.96, 1.48, 5.72), _trim_material, false)
	_add_box("DoorLintel", Vector3(2.05, 0.16, 0.2), Vector3(0.0, 2.98, 5.72), _trim_material, false)

	var handle := MeshInstance3D.new()
	var handle_mesh := SphereMesh.new()
	handle_mesh.radius = 0.075
	handle_mesh.height = 0.15
	handle.mesh = handle_mesh
	handle.position = Vector3(0.62, 1.35, 5.66)
	handle.material_override = _trim_material
	add_child(handle)


func _build_worktable() -> void:
	var table_position := Vector3(-2.25, 0.0, 1.1)
	_add_box("WorktableTop", Vector3(2.8, 0.17, 1.45), table_position + Vector3(0.0, 0.9, 0.0), _wood_material)

	for x_offset in [-1.18, 1.18]:
		for z_offset in [-0.55, 0.55]:
			_add_box(
				"TableLeg",
				Vector3(0.16, 0.86, 0.16),
				table_position + Vector3(x_offset, 0.43, z_offset),
				_dark_wood_material
			)

	_add_box("TableApronFront", Vector3(2.55, 0.18, 0.12), table_position + Vector3(0.0, 0.72, 0.62), _dark_wood_material)
	_add_box("TableApronSide", Vector3(0.12, 0.18, 1.2), table_position + Vector3(1.28, 0.72, 0.0), _dark_wood_material)

	# A small yarn bowl and two sample skeins make the worktable feel lived-in.
	_add_cylinder("YarnBowl", 0.28, 0.16, table_position + Vector3(0.72, 1.06, -0.12), _trim_material)
	_add_yarn_ball(table_position + Vector3(0.68, 1.31, -0.12), 0.17, Color("#c47c9b"), "TableYarnPink")
	_add_yarn_ball(table_position + Vector3(-0.55, 1.13, 0.05), 0.15, Color("#83a6a0"), "TableYarnSage")

	# A simple stool is tucked under the right side of the table.
	_add_cylinder("StoolSeat", 0.38, 0.16, Vector3(-0.1, 0.58, 1.3), _wood_material)
	for angle in [0.0, 120.0, 240.0]:
		var radians := deg_to_rad(angle)
		var leg_pos := Vector3(-0.1 + cos(radians) * 0.23, 0.28, 1.3 + sin(radians) * 0.23)
		_add_box("StoolLeg", Vector3(0.11, 0.55, 0.11), leg_pos, _dark_wood_material)


func _build_shelves() -> void:
	for shelf_index in range(3):
		var shelf_y := 0.82 + float(shelf_index) * 1.22
		_add_box(
			"WallShelf",
			Vector3(0.6, 0.13, 3.8),
			Vector3(-6.35, shelf_y, -0.55),
			_wood_material
		)
		for support_z in [-2.2, 1.1]:
			_add_box(
				"ShelfBracket",
				Vector3(0.45, 0.5, 0.12),
				Vector3(-6.58, shelf_y - 0.29, support_z),
				_dark_wood_material,
				false
			)

	var shelf_colors: Array[Color] = [
		Color("#d98b9d"),
		Color("#e5bd72"),
		Color("#86aaa0"),
		Color("#9b91bd"),
		Color("#e5d8bf"),
		Color("#c87856")
	]
	for index in range(shelf_colors.size()):
		var row := index / 3
		var column := index % 3
		var ball_position := Vector3(-6.02, 1.12 + float(row) * 1.22, -1.7 + float(column) * 1.1)
		_add_yarn_ball(ball_position, 0.28, shelf_colors[index], "ShelfYarn" + str(index))


func _build_yarn_mountain() -> void:
	var yarn_colors: Array[Color] = [
		Color("#d9879c"),
		Color("#e5b96e"),
		Color("#8faea4"),
		Color("#9e91bb"),
		Color("#d77b61"),
		Color("#d8d0bd"),
		Color("#78a4bf"),
		Color("#c5a078")
	]

	var ball_number := 0
	for row in range(4):
		var count := 5 - row
		for column in range(count):
			var x := (float(column) - float(count - 1) * 0.5) * 0.82
			var y := 0.46 + float(row) * 0.68
			var z := -3.62 + float(row) * 0.24 + float(column % 2) * 0.08
			var color := yarn_colors[ball_number % yarn_colors.size()]
			_add_yarn_ball(Vector3(x, y, z), 0.43, color, "YarnBall" + str(ball_number))
			ball_number += 1

	# Loose skeins around the base make the pile look less geometric.
	_add_yarn_ball(Vector3(-2.85, 0.42, -3.2), 0.38, Color("#e8c47a"), "LooseYarnA")
	_add_yarn_ball(Vector3(2.72, 0.4, -3.35), 0.36, Color("#a7b8d0"), "LooseYarnB")
	_add_yarn_ball(Vector3(-2.45, 0.38, -4.7), 0.33, Color("#c58baf"), "LooseYarnC")
	_add_yarn_ball(Vector3(2.42, 0.38, -4.65), 0.34, Color("#8ca69a"), "LooseYarnD")


func _build_lighting_details() -> void:
	_add_box("CeilingBeam", Vector3(0.22, 0.28, 12.0), Vector3(0.0, 3.98, 0.0), _dark_wood_material, false)
	_add_box("Rug", Vector3(4.2, 0.035, 3.2), Vector3(1.8, 0.025, 1.2), _fabric_material, false)

	var lamp := OmniLight3D.new()
	lamp.name = "WarmCeilingLamp"
	lamp.position = Vector3(0.0, 3.45, 0.2)
	lamp.light_color = Color("#ffd7a8")
	lamp.light_energy = 1.15
	lamp.omni_range = 9.0
	lamp.shadow_enabled = false
	add_child(lamp)

	var lamp_shade := MeshInstance3D.new()
	var shade_mesh := CylinderMesh.new()
	shade_mesh.top_radius = 0.22
	shade_mesh.bottom_radius = 0.38
	shade_mesh.height = 0.22
	lamp_shade.mesh = shade_mesh
	lamp_shade.position = Vector3(0.0, 3.55, 0.2)
	lamp_shade.material_override = _trim_material
	add_child(lamp_shade)


func _add_yarn_ball(position: Vector3, radius: float, color: Color, ball_name: String) -> void:
	var yarn_root := Node3D.new()
	yarn_root.name = ball_name
	yarn_root.position = position
	add_child(yarn_root)

	var yarn_material := StandardMaterial3D.new()
	yarn_material.albedo_color = color
	yarn_material.roughness = 1.0

	var sphere_mesh := SphereMesh.new()
	sphere_mesh.radius = radius
	sphere_mesh.height = radius * 2.0
	sphere_mesh.radial_segments = 20
	sphere_mesh.rings = 12

	var sphere := MeshInstance3D.new()
	sphere.name = "SoftYarn"
	sphere.mesh = sphere_mesh
	sphere.material_override = yarn_material
	yarn_root.add_child(sphere)

	# Fine raised rings suggest strands of yarn without image textures.
	var strand_material := StandardMaterial3D.new()
	strand_material.albedo_color = color.lightened(0.13)
	strand_material.roughness = 1.0
	for band_index in range(2):
		var strand_mesh := TorusMesh.new()
		strand_mesh.inner_radius = radius * 0.82
		strand_mesh.outer_radius = radius * 0.89
		strand_mesh.rings = 28
		strand_mesh.ring_segments = 6

		var strand := MeshInstance3D.new()
		strand.mesh = strand_mesh
		strand.material_override = strand_material
		strand.rotation_degrees = Vector3(48.0 + float(band_index) * 72.0, float(band_index) * 38.0, 12.0)
		yarn_root.add_child(strand)


func _add_cylinder(object_name: String, radius: float, height: float, position: Vector3, material: Material) -> void:
	var cylinder_mesh := CylinderMesh.new()
	cylinder_mesh.top_radius = radius
	cylinder_mesh.bottom_radius = radius * 0.94
	cylinder_mesh.height = height

	var instance := MeshInstance3D.new()
	instance.name = object_name
	instance.mesh = cylinder_mesh
	instance.material_override = material
	instance.position = position
	add_child(instance)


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
