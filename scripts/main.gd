extends Node3D
## Creates the prototype scene, environment and minimal on-screen controls.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const ROOM_BUILDER_SCRIPT: Script = preload("res://scripts/room_builder.gd")


func _ready() -> void:
	_setup_environment()
	_create_room()
	_create_player()
	_create_hud()


func _setup_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#9b7969")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#ead3bd")
	environment.ambient_light_energy = 0.72
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)

	var sunlight := DirectionalLight3D.new()
	sunlight.name = "WarmWindowLight"
	sunlight.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sunlight.light_color = Color("#ffe4c4")
	sunlight.light_energy = 0.58
	sunlight.shadow_enabled = true
	add_child(sunlight)


func _create_room() -> void:
	var room := Node3D.new()
	room.name = "Workshop"
	room.set_script(ROOM_BUILDER_SCRIPT)
	add_child(room)


func _create_player() -> void:
	var player := PLAYER_SCENE.instantiate() as CharacterBody3D
	player.name = "Player"
	player.position = Vector3(0.0, 0.05, 4.25)
	add_child(player)


func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	layer.layer = 5
	add_child(layer)

	var panel := PanelContainer.new()
	panel.name = "ControlsPanel"
	panel.position = Vector2(24.0, 24.0)
	panel.custom_minimum_size = Vector2(390.0, 112.0)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.09, 0.065, 0.055, 0.82)
	panel_style.set_corner_radius_all(12)
	panel_style.content_margin_left = 18.0
	panel_style.content_margin_right = 18.0
	panel_style.content_margin_top = 13.0
	panel_style.content_margin_bottom = 13.0
	panel.add_theme_stylebox_override("panel", panel_style)

	var controls := Label.new()
	controls.text = "YARNBOUND   /   v0.1.0\\nWASD  —  движение\\nSHIFT  —  бег     •     Мышь  —  осмотр\\nESC  —  освободить курсор"
	controls.add_theme_color_override("font_color", Color("#fff0df"))
	controls.add_theme_font_size_override("font_size", 15)
	panel.add_child(controls)
	layer.add_child(panel)

	var crosshair := Label.new()
	crosshair.text = "+"
	crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crosshair.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	crosshair.position = Vector2(630.0, 342.0)
	crosshair.size = Vector2(20.0, 28.0)
	crosshair.add_theme_color_override("font_color", Color(1.0, 0.94, 0.83, 0.88))
	crosshair.add_theme_font_size_override("font_size", 24)
	layer.add_child(crosshair)

	var footer := Label.new()
	footer.text = "МАСТЕРСКАЯ  •  Здесь начинается твоя история"
	footer.position = Vector2(24.0, 672.0)
	footer.add_theme_color_override("font_color", Color("#f4dfc9"))
	footer.add_theme_font_size_override("font_size", 13)
	layer.add_child(footer)
