extends Node3D
## Workshop environment only: architecture, windows and quiet decorative furniture.

var _wall: StandardMaterial3D
var _wood: StandardMaterial3D
var _dark_wood: StandardMaterial3D
var _trim: StandardMaterial3D
var _floor: StandardMaterial3D
var _glass: StandardMaterial3D
var _fabric: StandardMaterial3D

func _ready() -> void:
	_create_materials()
	_build_shell()
	_build_windows()
	_build_street_doorway()
	_build_worktable()
	_build_shelves()
	_build_lighting()

func _create_materials() -> void:
	_wall = _material("#e8d8c6", 0.92)
	_wood = _material("#a96f49", 0.86)
	_dark_wood = _material("#684632", 0.9)
	_trim = _material("#d6a77a", 0.78)
	_floor = _material("#8a6148", 0.9)
	_fabric = _material("#b98975", 1.0)
	_glass = StandardMaterial3D.new()
	_glass.albedo_color = Color(0.68, 0.82, 0.9, 0.13)
	_glass.roughness = 0.12
	_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glass.cull_mode = BaseMaterial3D.CULL_DISABLED

func _material(color: String, roughness: float) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = Color(color)
	result.roughness = roughness
	return result

func _build_shell() -> void:
	_add_box("Floor", Vector3(14.0, 0.3, 12.0), Vector3(0.0, -0.15, 0.0), _floor)
	_add_box("Ceiling", Vector3(14.0, 0.25, 12.0), Vector3(0.0, 4.15, 0.0), _wall, false)

	_add_box("LeftWall", Vector3(0.35, 4.2, 12.0), Vector3(-7.0, 2.0, 0.0), _wall)
	# This opening joins the workshop to the hangar corridor.
	_add_box("RightWallRear", Vector3(0.35, 4.2, 4.7), Vector3(7.0, 2.0, -3.65), _wall)
	_add_box("RightWallFront", Vector3(0.35, 4.2, 4.7), Vector3(7.0, 2.0, 3.65), _wall)
	_add_box("RightWallAbovePassage", Vector3(0.35, 1.4, 2.6), Vector3(7.0, 3.5, 0.0), _wall)

	# Back wall has two low windows and a doorway between them.
	_add_box("BackWallLowerLeft", Vector3(5.9, 0.26, 0.35), Vector3(-4.05, 0.13, -6.0), _wall)
	_add_box("BackWallLowerRight", Vector3(5.9, 0.26, 0.35), Vector3(4.05, 0.13, -6.0), _wall)
	_add_box("BackWallUpper", Vector3(14.0, 1.2, 0.35), Vector3(0.0, 3.6, -6.0), _wall)
	_add_box("BackWallLeftOuter", Vector3(2.1, 2.4, 0.35), Vector3(-5.95, 2.4, -6.0), _wall)
	_add_box("BackWallLeftInner", Vector3(1.65, 2.4, 0.35), Vector3(-1.925, 2.4, -6.0), _wall)
	_add_box("BackWallRightInner", Vector3(1.65, 2.4, 0.35), Vector3(1.925, 2.4, -6.0), _wall)
	_add_box("BackWallRightOuter", Vector3(2.1, 2.4, 0.35), Vector3(5.95, 2.4, -6.0), _wall)

	_add_box("FrontWallLeft", Vector3(6.0, 4.2, 0.35), Vector3(-4.0, 2.0, 6.0), _wall)
	_add_box("FrontWallRight", Vector3(6.0, 4.2, 0.35), Vector3(4.0, 2.0, 6.0), _wall)
	_add_box("FrontWallAboveDoor", Vector3(2.0, 1.2, 0.35), Vector3(0.0, 3.6, 6.0), _wall)

func _build_windows() -> void:
	_add_window(-3.8, "LeftWindow")
	_add_window(3.8, "RightWindow")

func _add_window(center_x: float, prefix: String) -> void:
	_add_box(prefix + "Glass", Vector3(2.0, 2.4, 0.035), Vector3(center_x, 1.62, -5.79), _glass, false)
	for side in [-1.0, 1.0]:
		_add_box(prefix + "SideFrame", Vector3(0.12, 2.48, 0.13), Vector3(center_x + side * 1.08, 1.62, -5.76), _trim, false)
	_add_box(prefix + "TopFrame", Vector3(2.28, 0.12, 0.13), Vector3(center_x, 2.92, -5.76), _trim, false)
	_add_box(prefix + "BottomFrame", Vector3(2.28, 0.12, 0.13), Vector3(center_x, 0.36, -5.76), _trim, false)
	_add_box(prefix + "Crossbar", Vector3(2.05, 0.07, 0.14), Vector3(center_x, 1.62, -5.73), _trim, false)
	_add_box(prefix + "Sill", Vector3(2.42, 0.16, 0.34), Vector3(center_x, 0.29, -5.62), _wood, false)

func _build_street_doorway() -> void:
	for side in [-1.0, 1.0]:
		_add_box("StreetDoorFrame", Vector3(0.15, 3.0, 0.18), Vector3(side * 1.12, 1.5, -5.78), _trim, false)
	_add_box("StreetDoorLintel", Vector3(2.35, 0.16, 0.18), Vector3(0.0, 3.02, -5.78), _trim, false)
	var sign := Label3D.new()
	sign.text = "МАСТЕРСКАЯ"
	sign.position = Vector3(0.0, 3.45, -5.72)
	sign.font_size = 40
	sign.pixel_size = 0.008
	sign.modulate = Color("#fff0dc")
	add_child(sign)
	_add_box("WelcomeMat", Vector3(2.2, 0.035, 1.1), Vector3(0.0, 0.02, -5.0), _fabric, false)

func _build_worktable() -> void:
	var table_position := Vector3(-2.25, 0.0, 1.1)
	_add_box("WorktableTop", Vector3(2.8, 0.17, 1.45), table_position + Vector3(0.0, 0.9, 0.0), _wood)
	for x_offset in [-1.18, 1.18]:
		for z_offset in [-0.55, 0.55]:
			_add_box("TableLeg", Vector3(0.16, 0.86, 0.16), table_position + Vector3(x_offset, 0.43, z_offset), _dark_wood)
	_add_box("TableApron", Vector3(2.55, 0.18, 0.12), table_position + Vector3(0.0, 0.72, 0.62), _dark_wood)
	_add_cylinder("YarnBowl", 0.28, 0.16, table_position + Vector3(0.72, 1.06, -0.12), _trim)
	_add_sphere("DecorativeYarnPink", table_position + Vector3(0.68, 1.28, -0.12), 0.15, Color("#c47c9b"))
	_add_sphere("DecorativeYarnSage", table_position + Vector3(-0.55, 1.13, 0.05), 0.13, Color("#83a6a0"))
	_add_cylinder("StoolSeat", 0.38, 0.16, Vector3(-0.1, 0.58, 1.3), _wood)
	for angle in [0.0, 120.0, 240.0]:
		var radians := deg_to_rad(angle)
		_add_box("StoolLeg", Vector3(0.11, 0.55, 0.11), Vector3(-0.1 + cos(radians) * 0.23, 0.28, 1.3 + sin(radians) * 0.23), _dark_wood)

func _build_shelves() -> void:
	for shelf_index in range(3):
		var shelf_y := 0.82 + float(shelf_index) * 1.18
		_add_box("EmptyWallShelf", Vector3(0.62, 0.14, 4.1), Vector3(6.35, shelf_y, -0.45), _wood)
		_add_box("ShelfBack", Vector3(0.12, 0.85, 4.1), Vector3(6.68, shelf_y + 0.45, -0.45), _dark_wood, false)
	var header := Label3D.new()
	header.text = "УЮТНАЯ МАСТЕРСКАЯ"
	header.position = Vector3(6.1, 3.35, -0.4)
	header.rotation_degrees.y = -90.0
	header.font_size = 30
	header.pixel_size = 0.008
	header.modulate = Color("#fff0dc")
	add_child(header)

func _build_lighting() -> void:
	_add_box("CeilingBeam", Vector3(0.22, 0.28, 12.0), Vector3(0.0, 3.98, 0.0), _dark_wood, false)
	_add_box("Rug", Vector3(4.2, 0.035, 3.2), Vector3(1.8, 0.025, 1.2), _fabric, false)
	var lamp := OmniLight3D.new()
	lamp.name = "WarmCeilingLamp"
	lamp.position = Vector3(0.0, 3.45, 0.2)
	lamp.light_color = Color("#ffd7a8")
	lamp.light_energy = 1.15
	lamp.omni_range = 9.0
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

func _add_cylinder(object_name: String, radius: float, height: float, position: Vector3, material: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius * 0.94
	mesh.height = height
	var instance := MeshInstance3D.new()
	instance.name = object_name
	instance.mesh = mesh
	instance.position = position
	instance.material_override = material
	add_child(instance)

func _add_sphere(object_name: String, position: Vector3, radius: float, color: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var material := _material(color.to_html(false), 1.0)
	var instance := MeshInstance3D.new()
	instance.name = object_name
	instance.mesh = mesh
	instance.position = position
	instance.material_override = material
	add_child(instance)
