extends Node3D
## Minimal world scene: locations, first-person movement and pause menu.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const WORKSHOP_SCENE: PackedScene = preload("res://scenes/shop_room.tscn")
const HANGAR_SCENE: PackedScene = preload("res://scenes/yarn_hangar.tscn")

var _pause_layer: CanvasLayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_environment()
	_create_locations()
	_create_player()
	_create_hud()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if get_tree().paused:
			_close_pause_menu()
		else:
			_open_pause_menu()
		get_viewport().set_input_as_handled()

func _setup_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#91a9ad")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#eadcc9")
	environment.ambient_light_energy = 0.82
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)

	var sunlight := DirectionalLight3D.new()
	sunlight.name = "WarmWorldLight"
	sunlight.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sunlight.light_color = Color("#ffe7ce")
	sunlight.light_energy = 0.75
	sunlight.shadow_enabled = true
	add_child(sunlight)

func _create_locations() -> void:
	var workshop := WORKSHOP_SCENE.instantiate() as Node3D
	workshop.name = "Workshop"
	add_child(workshop)

	var hangar := HANGAR_SCENE.instantiate() as Node3D
	hangar.name = "YarnHangar"
	hangar.position = Vector3(31.0, 0.0, 0.0)
	add_child(hangar)

	_create_connecting_corridor()
	_create_street()

func _create_connecting_corridor() -> void:
	var wall_material := _material("#d0bca5")
	var floor_material := _material("#85634e")
	_add_box("PassageFloor", Vector3(6.3, 0.32, 3.25), Vector3(10.0, -0.16, 0.0), floor_material)
	_add_box("PassageCeiling", Vector3(6.3, 0.22, 3.25), Vector3(10.0, 3.15, 0.0), wall_material, false)
	_add_box("PassageNorthWall", Vector3(6.3, 3.2, 0.2), Vector3(10.0, 1.48, -1.62), wall_material)
	_add_box("PassageSouthWall", Vector3(6.3, 3.2, 0.2), Vector3(10.0, 1.48, 1.62), wall_material)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(10.0, 2.85, 0.0)
	lamp.light_color = Color("#ffe0b4")
	lamp.light_energy = 0.85
	lamp.omni_range = 7.5
	add_child(lamp)

func _create_street() -> void:
	var ground := _material("#788a72")
	var pavement := _material("#b7a99a")
	var road := _material("#596367")
	var pale := _material("#e8e1d2")
	var green := _material("#6e8d68")
	var bark := _material("#76513b")

	_add_box("StreetGround", Vector3(60.0, 0.35, 26.0), Vector3(0.0, -0.26, -18.0), ground)
	_add_box("Sidewalk", Vector3(60.0, 0.12, 4.2), Vector3(0.0, -0.02, -9.5), pavement)
	_add_box("Road", Vector3(60.0, 0.12, 7.0), Vector3(0.0, -0.02, -20.0), road)
	_add_box("CurbNear", Vector3(60.0, 0.22, 0.22), Vector3(0.0, 0.04, -11.75), pale, false)
	_add_box("CurbFar", Vector3(60.0, 0.22, 0.22), Vector3(0.0, 0.04, -16.3), pale, false)
	_add_box("WindowWalk", Vector3(14.0, 0.08, 1.25), Vector3(0.0, -0.01, -7.0), pavement, false)

	for x in range(-27, 29, 6):
		_add_box("RoadMarking", Vector3(2.3, 0.025, 0.16), Vector3(float(x), 0.055, -20.0), pale, false)

	for x in [-18.0, -10.0, 10.0, 18.0]:
		_add_box("TreeTrunk", Vector3(0.34, 2.0, 0.34), Vector3(x, 0.95, -9.0), bark, false)
		_add_box("TreeCanopyLower", Vector3(1.7, 1.4, 1.7), Vector3(x, 2.1, -9.0), green, false)
		_add_box("TreeCanopyUpper", Vector3(1.25, 1.25, 1.25), Vector3(x + 0.2, 3.0, -9.2), ground, false)

	for x in [-12.0, 12.0]:
		var pole_mesh := CylinderMesh.new()
		pole_mesh.top_radius = 0.045
		pole_mesh.bottom_radius = 0.075
		pole_mesh.height = 4.2
		var pole := MeshInstance3D.new()
		pole.mesh = pole_mesh
		pole.position = Vector3(x, 2.1, -10.2)
		pole.material_override = bark
		add_child(pole)

		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x, 4.15, -10.2)
		lamp.light_color = Color("#ffe0b7")
		lamp.light_energy = 0.55
		lamp.omni_range = 8.0
		lamp.shadow_enabled = false
		add_child(lamp)
		_add_box("StreetLampHead", Vector3(0.5, 0.18, 0.5), Vector3(x, 4.05, -10.2), pale, false)

func _create_player() -> void:
	var player := PLAYER_SCENE.instantiate() as CharacterBody3D
	player.name = "Player"
	player.position = Vector3(0.0, 0.05, 2.2)
	player.rotation.y = PI
	add_child(player)

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "ControlsHUD"
	layer.layer = 5
	add_child(layer)

	var controls := Label.new()
	controls.text = "WASD — ходьба     SHIFT — бег     SPACE — прыжок     ESC — пауза"
	controls.position = Vector2(24.0, 20.0)
	controls.add_theme_color_override("font_color", Color("#fff0df"))
	controls.add_theme_font_size_override("font_size", 16)
	layer.add_child(controls)

	var crosshair := Label.new()
	crosshair.text = "+"
	crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crosshair.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.position = Vector2(-10.0, -14.0)
	crosshair.size = Vector2(20.0, 28.0)
	crosshair.add_theme_color_override("font_color", Color(1.0, 0.94, 0.83, 0.85))
	crosshair.add_theme_font_size_override("font_size", 22)
	layer.add_child(crosshair)

func _material(color: String) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color)
	material.roughness = 0.96
	return material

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

func _open_pause_menu() -> void:
	if _pause_layer != null:
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true

	_pause_layer = CanvasLayer.new()
	_pause_layer.name = "PauseMenu"
	_pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	_pause_layer.layer = 20
	add_child(_pause_layer)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.10, 0.07, 0.055, 0.82)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_layer.add_child(backdrop)

	var panel := PanelContainer.new()
	panel.position = Vector2(430.0, 205.0)
	panel.size = Vector2(420.0, 290.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#ead9c5")
	style.set_corner_radius_all(18)
	style.content_margin_left = 34.0
	style.content_margin_right = 34.0
	style.content_margin_top = 28.0
	style.content_margin_bottom = 28.0
	panel.add_theme_stylebox_override("panel", style)
	_pause_layer.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)

	var heading := Label.new()
	heading.text = "ПАУЗА"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color("#53392d"))
	heading.add_theme_font_size_override("font_size", 28)
	column.add_child(heading)

	var resume := _pause_button("ПРОДОЛЖИТЬ")
	resume.pressed.connect(_close_pause_menu)
	column.add_child(resume)

	var to_menu := _pause_button("ГЛАВНОЕ МЕНЮ")
	to_menu.pressed.connect(_return_to_menu)
	column.add_child(to_menu)

	var quit := _pause_button("ВЫХОД")
	quit.pressed.connect(func() -> void: get_tree().quit())
	column.add_child(quit)

func _pause_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0.0, 48.0)
	button.add_theme_font_size_override("font_size", 15)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#80604b")
	style.set_corner_radius_all(9)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_color_override("font_color", Color("#fff3e5"))
	return button

func _close_pause_menu() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if is_instance_valid(_pause_layer):
		_pause_layer.queue_free()
	_pause_layer = null

func _return_to_menu() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
