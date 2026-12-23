extends Node3D
## Procedurally builds the cozy toy workshop with real windows and a street entrance.

const SLIDING_DOOR_SCRIPT: Script = preload("res://scripts/sliding_door.gd")

var _wall_material: StandardMaterial3D
var _wood_material: StandardMaterial3D
var _dark_wood_material: StandardMaterial3D
var _trim_material: StandardMaterial3D
var _floor_material: StandardMaterial3D
var _glass_material: StandardMaterial3D
var _fabric_material: StandardMaterial3D
var _crafted_toy_count: int = 0

func _ready() -> void:
	_create_materials()
	_build_room_shell()
	_build_windows()
	_build_customer_entry()
	_build_door()
	_build_worktable()
	_build_shelves()
	_build_sales_counter()
	_build_lighting_details()

func _create_materials() -> void:
	_wall_material = _make_material("#e8d8c6", 0.92)
	_wood_material = _make_material("#a96f49", 0.86)
	_dark_wood_material = _make_material("#684632", 0.9)
	_trim_material = _make_material("#d6a77a", 0.78)
	_floor_material = _make_material("#8a6148", 0.9)
	_fabric_material = _make_material("#b98975", 1.0)
	_glass_material = StandardMaterial3D.new()
	_glass_material.albedo_color = Color(0.68, 0.82, 0.9, 0.13)
	_glass_material.roughness = 0.12
	_glass_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glass_material.cull_mode = BaseMaterial3D.CULL_DISABLED

func _make_material(color: String, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color)
	material.roughness = roughness
	return material

func _build_room_shell() -> void:
	_add_box("Floor", Vector3(14.0, 0.3, 12.0), Vector3(0.0, -0.15, 0.0), _floor_material)
	_add_box("Ceiling", Vector3(14.0, 0.25, 12.0), Vector3(0.0, 4.15, 0.0), _wall_material, false)

	_add_box("LeftWall", Vector3(0.35, 4.2, 12.0), Vector3(-7.0, 2.0, 0.0), _wall_material)
	# The right wall has a real opening into the connecting corridor.
	_add_box("RightWallRear", Vector3(0.35, 4.2, 4.7), Vector3(7.0, 2.0, -3.65), _wall_material)
	_add_box("RightWallFront", Vector3(0.35, 4.2, 4.7), Vector3(7.0, 2.0, 3.65), _wall_material)
	_add_box("RightWallAbovePassage", Vector3(0.35, 1.4, 2.6), Vector3(7.0, 3.5, 0.0), _wall_material)

	# Lower rear wall sections leave a central entrance for the visiting cats.
	_add_box("BackWallLowerLeft", Vector3(5.9, 0.26, 0.35), Vector3(-4.05, 0.13, -6.0), _wall_material)
	_add_box("BackWallLowerRight", Vector3(5.9, 0.26, 0.35), Vector3(4.05, 0.13, -6.0), _wall_material)
	_add_box("BackWallUpper", Vector3(14.0, 1.2, 0.35), Vector3(0.0, 3.6, -6.0), _wall_material)
	# These panels preserve the two large window openings and the cat doorway.
	_add_box("BackWallLeftOuter", Vector3(2.1, 2.4, 0.35), Vector3(-5.95, 2.4, -6.0), _wall_material)
	_add_box("BackWallLeftInner", Vector3(1.65, 2.4, 0.35), Vector3(-1.925, 2.4, -6.0), _wall_material)
	_add_box("BackWallRightInner", Vector3(1.65, 2.4, 0.35), Vector3(1.925, 2.4, -6.0), _wall_material)
	_add_box("BackWallRightOuter", Vector3(2.1, 2.4, 0.35), Vector3(5.95, 2.4, -6.0), _wall_material)

	# Front wall has the original decorative room entrance.
	_add_box("FrontWallLeft", Vector3(6.0, 4.2, 0.35), Vector3(-4.0, 2.0, 6.0), _wall_material)
	_add_box("FrontWallRight", Vector3(6.0, 4.2, 0.35), Vector3(4.0, 2.0, 6.0), _wall_material)
	_add_box("FrontWallAboveDoor", Vector3(2.0, 1.2, 0.35), Vector3(0.0, 3.6, 6.0), _wall_material)

func _build_windows() -> void:
	_add_window(-3.8, "LeftWindow")
	_add_window(3.8, "RightWindow")

func _add_window(center_x: float, window_name: String) -> void:
	# No opaque backing wall sits behind the panes; the street remains visible.
	_add_box(window_name + "Glass", Vector3(2.0, 2.4, 0.035), Vector3(center_x, 1.62, -5.79), _glass_material, false)
	for side in [-1.0, 1.0]:
		_add_box(
			window_name + "SideFrame",
			Vector3(0.12, 2.48, 0.13),
			Vector3(center_x + side * 1.08, 1.62, -5.76),
			_trim_material,
			false
		)
	_add_box(window_name + "TopFrame", Vector3(2.28, 0.12, 0.13), Vector3(center_x, 2.92, -5.76), _trim_material, false)
	_add_box(window_name + "BottomFrame", Vector3(2.28, 0.12, 0.13), Vector3(center_x, 0.36, -5.76), _trim_material, false)
	_add_box(window_name + "Crossbar", Vector3(2.05, 0.07, 0.14), Vector3(center_x, 1.62, -5.73), _trim_material, false)
	_add_box(window_name + "Sill", Vector3(2.42, 0.16, 0.34), Vector3(center_x, 0.29, -5.62), _wood_material, false)

func _build_customer_entry() -> void:
	# Cats walk in from the sidewalk through the doorway between the windows.
	for side in [-1.0, 1.0]:
		_add_box("CatDoorFrame", Vector3(0.15, 3.0, 0.18), Vector3(side * 1.12, 1.5, -5.78), _trim_material, false)
	_add_box("CatDoorLintel", Vector3(2.35, 0.16, 0.18), Vector3(0.0, 3.02, -5.78), _trim_material, false)
	var sign := Label3D.new()
	sign.text = "ДОБРО ПОЖАЛОВАТЬ, КОТИКИ!"
	sign.position = Vector3(0.0, 3.45, -5.72)
	sign.font_size = 32
	sign.pixel_size = 0.007
	sign.modulate = Color("#fff0dc")
	add_child(sign)
	_add_box("WelcomeMat", Vector3(2.2, 0.035, 1.1), Vector3(0.0, 0.02, -5.0), _fabric_material, false)

func _build_door() -> void:
	# Keep the original front entrance visibly closed; the hangar passage is the side door.
	_add_box("FrontShopDoorPanel", Vector3(1.72, 2.78, 0.14), Vector3(0.0, 1.39, 5.78), _dark_wood_material, true)
	_add_box("FrontDoorInset", Vector3(1.35, 2.35, 0.035), Vector3(0.0, 1.42, 5.69), _wood_material, false)
	for side in [-1.0, 1.0]:
		_add_box("FrontDoorFrame", Vector3(0.14, 2.95, 0.2), Vector3(side * 0.96, 1.48, 5.72), _trim_material, false)
	_add_box("FrontDoorLintel", Vector3(2.05, 0.16, 0.2), Vector3(0.0, 2.98, 5.72), _trim_material, false)
	_add_box("FrontDoorHandle", Vector3(0.08, 0.08, 0.08), Vector3(0.62, 1.35, 5.66), _trim_material, false)
	for side in [-1.0, 1.0]:
		_add_box("HangarDoorFrame", Vector3(0.18, 3.05, 0.18), Vector3(6.82, 1.5, side * 1.28), _trim_material, false)
	_add_box("HangarDoorLintel", Vector3(0.18, 0.18, 2.72), Vector3(6.82, 3.04, 0.0), _trim_material, false)
	var label := Label3D.new()
	label.text = "АНГАР С ПРЯЖЕЙ"
	label.position = Vector3(6.48, 3.35, 0.0)
	label.rotation_degrees.y = -90.0
	label.font_size = 36
	label.pixel_size = 0.008
	label.modulate = Color("#fff0dc")
	add_child(label)

	var door := Area3D.new()
	door.name = "SlidingDoorToHangar"
	door.set_script(SLIDING_DOOR_SCRIPT)
	door.position = Vector3(6.82, 1.42, 0.0)
	door.collision_layer = 2
	door.collision_mask = 1
	var area_collision := CollisionShape3D.new()
	var area_shape := BoxShape3D.new()
	area_shape.size = Vector3(3.8, 3.1, 3.8)
	area_collision.shape = area_shape
	door.add_child(area_collision)
	add_child(door)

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

	_add_cylinder("YarnBowl", 0.28, 0.16, table_position + Vector3(0.72, 1.06, -0.12), _trim_material)
	_add_yarn_ball(table_position + Vector3(0.68, 1.31, -0.12), 0.17, Color("#c47c9b"), "TableYarnPink")
	_add_yarn_ball(table_position + Vector3(-0.55, 1.13, 0.05), 0.15, Color("#83a6a0"), "TableYarnSage")

	_add_cylinder("StoolSeat", 0.38, 0.16, Vector3(-0.1, 0.58, 1.3), _wood_material)
	for angle in [0.0, 120.0, 240.0]:
		var radians := deg_to_rad(angle)
		var leg_pos := Vector3(-0.1 + cos(radians) * 0.23, 0.28, 1.3 + sin(radians) * 0.23)
		_add_box("StoolLeg", Vector3(0.11, 0.55, 0.11), leg_pos, _dark_wood_material)

	_add_interaction_area(
		"KnittingStation",
		Vector3(-2.25, 1.55, 1.1),
		Vector3(3.4, 2.7, 2.5),
		"res://scripts/knitting_station.gd",
		{"display_name": "Вязальный стол", "prompt_text": "E — выбрать рецепт и вязать"}
	)

func _build_shelves() -> void:
	for shelf_index in range(3):
		var shelf_y := 0.82 + float(shelf_index) * 1.18
		_add_box("ToyDisplayShelf", Vector3(0.62, 0.14, 4.1), Vector3(6.35, shelf_y, -0.45), _wood_material)
		_add_box("ToyShelfBack", Vector3(0.12, 0.85, 4.1), Vector3(6.68, shelf_y + 0.45, -0.45), _dark_wood_material, false)
	_add_plush_toy(Vector3(5.93, 0.92, -1.65), Color("#d98b9d"), "Зайчик", "rabbit")
	_add_plush_toy(Vector3(5.93, 0.92, -0.35), Color("#d6a36f"), "Медвежонок", "bear")
	_add_plush_toy(Vector3(5.93, 0.92, 1.0), Color("#8faea4"), "Котик", "cat")
	_add_plush_toy(Vector3(5.93, 2.1, -1.0), Color("#e7c76d"), "Звёздочка", "star")
	_add_plush_toy(Vector3(5.93, 2.1, 0.75), Color("#d77b61"), "Грибочек", "bear")
	var header := Label3D.new()
	header.text = "ВЯЗАНЫЕ ИГРУШКИ"
	header.position = Vector3(6.1, 3.35, -0.4)
	header.rotation_degrees.y = -90.0
	header.font_size = 38
	header.pixel_size = 0.008
	header.modulate = Color("#fff0dc")
	add_child(header)

func add_crafted_toy(toy_id: String) -> void:
	var recipe_colors := {
		"rabbit": Color("#d98b9d"),
		"bear": Color("#d6a36f"),
		"cat": Color("#8faea4"),
		"star": Color("#e7c76d")
	}
	var recipe_names := {
		"rabbit": "Зайчик",
		"bear": "Медвежонок",
		"cat": "Котик",
		"star": "Звёздочка"
	}
	var index := _crafted_toy_count
	_crafted_toy_count += 1
	var position := Vector3(-3.12 + float(index % 3) * 0.82, 0.99, 1.1 + float((index / 3) % 2) * 0.34)
	_add_plush_toy(position, recipe_colors.get(toy_id, Color("#c58baf")), String(recipe_names.get(toy_id, "Игрушка")), toy_id)

func _add_plush_toy(position: Vector3, color: Color, toy_name: String, toy_id: String) -> void:
	var root := Node3D.new()
	root.name = toy_name
	root.position = position
	root.rotation_degrees.y = -90.0
	add_child(root)
	var plush := _make_material_color(color)
	var dark := _make_material_color(Color("#443a38"))
	var accent := _make_material_color(Color("#f3d8c8"))

	if toy_id == "star":
		_add_plush_sphere(root, "StarCenter", Vector3(0.25, 0.25, 0.18), Vector3(0.0, 0.28, 0.0), plush)
		for angle in range(5):
			var radians := deg_to_rad(float(angle) * 72.0)
			_add_plush_sphere(root, "StarPoint", Vector3(0.13, 0.16, 0.14), Vector3(cos(radians) * 0.22, 0.28 + sin(radians) * 0.22, 0.0), plush)
	else:
		_add_plush_sphere(root, "Body", Vector3(0.22, 0.3, 0.18), Vector3(0.0, 0.31, 0.0), plush)
		_add_plush_sphere(root, "Head", Vector3(0.23, 0.22, 0.2), Vector3(0.0, 0.67, 0.02), plush)
		for side in [-1.0, 1.0]:
			_add_plush_sphere(root, "Arm", Vector3(0.1, 0.18, 0.11), Vector3(side * 0.25, 0.38, 0.02), plush)
			_add_plush_sphere(root, "Foot", Vector3(0.12, 0.1, 0.13), Vector3(side * 0.12, 0.08, 0.05), plush)
			_add_plush_sphere(root, "Eye", Vector3(0.027, 0.035, 0.025), Vector3(side * 0.085, 0.7, 0.205), dark)
		_add_plush_sphere(root, "Nose", Vector3(0.04, 0.03, 0.025), Vector3(0.0, 0.62, 0.22), accent)
		if toy_id == "rabbit":
			for side in [-1.0, 1.0]:
				_add_plush_sphere(root, "LongEar", Vector3(0.075, 0.22, 0.075), Vector3(side * 0.13, 0.98, 0.0), plush)
		elif toy_id == "cat":
			for side in [-1.0, 1.0]:
				var ear_mesh := CylinderMesh.new()
				ear_mesh.top_radius = 0.008
				ear_mesh.bottom_radius = 0.095
				ear_mesh.height = 0.22
				var ear := MeshInstance3D.new()
				ear.mesh = ear_mesh
				ear.position = Vector3(side * 0.14, 0.91, 0.02)
				ear.material_override = plush
				root.add_child(ear)
			_add_plush_sphere(root, "Tail", Vector3(0.07, 0.07, 0.24), Vector3(0.0, 0.34, -0.27), plush)
		else:
			for side in [-1.0, 1.0]:
				_add_plush_sphere(root, "RoundEar", Vector3(0.1, 0.1, 0.08), Vector3(side * 0.17, 0.86, 0.0), plush)

func _add_plush_sphere(parent: Node3D, part_name: String, part_scale: Vector3, part_position: Vector3, material: Material) -> void:
	var sphere_mesh := SphereMesh.new()
	sphere_mesh.radius = 0.5
	sphere_mesh.height = 1.0
	sphere_mesh.radial_segments = 12
	sphere_mesh.rings = 8
	var instance := MeshInstance3D.new()
	instance.name = part_name
	instance.mesh = sphere_mesh
	instance.scale = part_scale
	instance.position = part_position
	instance.material_override = material
	parent.add_child(instance)

func _make_material_color(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	return material

func _build_sales_counter() -> void:
	_add_box("SalesCounterBody", Vector3(2.2, 0.92, 1.15), Vector3(3.9, 0.52, -0.65), _dark_wood_material)
	_add_box("SalesCounterTop", Vector3(2.35, 0.14, 1.28), Vector3(3.9, 1.05, -0.65), _wood_material)
	_add_box("CashRegisterBase", Vector3(0.48, 0.18, 0.36), Vector3(3.9, 1.2, -0.65), _trim_material, false)
	var register_screen := MeshInstance3D.new()
	var screen_mesh := BoxMesh.new()
	screen_mesh.size = Vector3(0.42, 0.28, 0.07)
	register_screen.mesh = screen_mesh
	register_screen.position = Vector3(3.9, 1.4, -0.65)
	register_screen.material_override = _dark_wood_material
	add_child(register_screen)
	var sign := Label3D.new()
	sign.text = "КАССА"
	sign.position = Vector3(3.9, 2.0, -0.65)
	sign.font_size = 42
	sign.pixel_size = 0.008
	sign.modulate = Color("#fff0dc")
	add_child(sign)
	_add_interaction_area(
		"ToySalesCounter",
		Vector3(3.0, 1.0, -0.65),
		Vector3(1.7, 2.0, 1.8),
		"res://scripts/shop_counter.gd",
		{"display_name": "Прилавок магазина", "prompt_text": "E — продать все готовые игрушки"}
	)

func _add_interaction_area(object_name: String, position: Vector3, box_size: Vector3, script_path: String, properties: Dictionary) -> Area3D:
	var area := Area3D.new()
	area.name = object_name
	area.set_script(load(script_path))
	for property_name in properties:
		area.set(property_name, properties[property_name])
	area.position = position
	area.collision_layer = 2
	area.collision_mask = 0
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box_size
	collision.shape = shape
	area.add_child(collision)
	add_child(area)
	return area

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
	var yarn_material := _make_material_color(color)
	var sphere_mesh := SphereMesh.new()
	sphere_mesh.radius = radius
	sphere_mesh.height = radius * 2.0
	sphere_mesh.radial_segments = 16
	sphere_mesh.rings = 10
	var sphere := MeshInstance3D.new()
	sphere.mesh = sphere_mesh
	sphere.material_override = yarn_material
	yarn_root.add_child(sphere)
	for band_index in range(2):
		var strand_mesh := TorusMesh.new()
		strand_mesh.inner_radius = radius * 0.82
		strand_mesh.outer_radius = radius * 0.9
		var strand := MeshInstance3D.new()
		strand.mesh = strand_mesh
		strand.material_override = _make_material_color(color.lightened(0.12))
		strand.rotation_degrees = Vector3(45.0 + float(band_index) * 72.0, float(band_index) * 39.0, 12.0)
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

func _add_box(object_name: String, size: Vector3, position: Vector3, material: Material, solid: bool = true) -> Node3D:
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
