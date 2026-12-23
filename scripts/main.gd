extends Node3D
## Main gameplay scene: the toy shop, yarn hangar, player and HUD.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const SHOP_SCENE: PackedScene = preload("res://scenes/shop_room.tscn")
const HANGAR_SCENE: PackedScene = preload("res://scenes/yarn_hangar.tscn")

var _player: CharacterBody3D
var _yarn_label: Label
var _coins_label: Label
var _prompt_label: Label
var _notice_label: Label
var _notice_timer: Timer
var _pause_layer: CanvasLayer

func _ready() -> void:
	_setup_environment()
	_create_rooms()
	_create_player()
	_create_hud()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not get_tree().paused:
		_open_pause_menu()
		get_viewport().set_input_as_handled()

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
	sunlight.name = "WarmWorkshopLight"
	sunlight.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sunlight.light_color = Color("#ffe4c4")
	sunlight.light_energy = 0.58
	sunlight.shadow_enabled = true
	add_child(sunlight)

func _create_rooms() -> void:
	var shop := SHOP_SCENE.instantiate()
	shop.name = "ToyShop"
	shop.position = Vector3.ZERO
	add_child(shop)

	var hangar := HANGAR_SCENE.instantiate()
	hangar.name = "YarnHangar"
	hangar.position = Vector3(30.0, 0.0, 0.0)
	add_child(hangar)

func _create_player() -> void:
	_player = PLAYER_SCENE.instantiate() as CharacterBody3D
	_player.name = "Player"
	_player.position = Vector3(0.0, 0.05, 2.2)
	_player.rotation.y = PI
	add_child(_player)
	_player.yarn_changed.connect(_on_yarn_changed)
	_player.economy_changed.connect(_on_economy_changed)
	_player.notice_requested.connect(_show_notice)

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	layer.layer = 5
	add_child(layer)

	var info_panel := PanelContainer.new()
	info_panel.position = Vector2(24.0, 24.0)
	info_panel.custom_minimum_size = Vector2(340.0, 110.0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.09, 0.065, 0.055, 0.84)
	panel_style.set_corner_radius_all(12)
	panel_style.content_margin_left = 16.0
	panel_style.content_margin_right = 16.0
	panel_style.content_margin_top = 12.0
	panel_style.content_margin_bottom = 12.0
	info_panel.add_theme_stylebox_override("panel", panel_style)

	var info_column := VBoxContainer.new()
	info_column.add_theme_constant_override("separation", 6)
	info_panel.add_child(info_column)

	var title := Label.new()
	title.text = "YARNBOUND  /  v0.2.0"
	title.add_theme_color_override("font_color", Color("#fff0df"))
	title.add_theme_font_size_override("font_size", 15)
	info_column.add_child(title)

	_yarn_label = Label.new()
	_yarn_label.text = "Пряжа: 0"
	_yarn_label.add_theme_color_override("font_color", Color("#f0d5ad"))
	info_column.add_child(_yarn_label)

	_coins_label = Label.new()
	_coins_label.text = "Монеты: 0  •  Игрушки: 0"
	_coins_label.add_theme_color_override("font_color", Color("#f0d5ad"))
	info_column.add_child(_coins_label)
	layer.add_child(info_panel)

	var crosshair := Label.new()
	crosshair.text = "+"
	crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crosshair.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	crosshair.position = Vector2(630.0, 342.0)
	crosshair.size = Vector2(20.0, 28.0)
	crosshair.add_theme_color_override("font_color", Color(1.0, 0.94, 0.83, 0.9))
	crosshair.add_theme_font_size_override("font_size", 24)
	layer.add_child(crosshair)

	_prompt_label = Label.new()
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.position = Vector2(390.0, 555.0)
	_prompt_label.size = Vector2(500.0, 42.0)
	_prompt_label.add_theme_color_override("font_color", Color("#fff0df"))
	_prompt_label.add_theme_font_size_override("font_size", 19)
	_prompt_label.visible = false
	layer.add_child(_prompt_label)
	_player.set_interaction_prompt(_prompt_label)

	_notice_label = Label.new()
	_notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice_label.position = Vector2(260.0, 620.0)
	_notice_label.size = Vector2(760.0, 42.0)
	_notice_label.add_theme_color_override("font_color", Color("#ffe2b9"))
	_notice_label.add_theme_font_size_override("font_size", 16)
	layer.add_child(_notice_label)

	_notice_timer = Timer.new()
	_notice_timer.one_shot = true
	_notice_timer.wait_time = 3.0
	_notice_timer.timeout.connect(func() -> void: _notice_label.text = "")
	add_child(_notice_timer)

func _on_yarn_changed(total: int) -> void:
	_yarn_label.text = "Пряжа: %d" % total

func _on_economy_changed(coins: int, toys: int) -> void:
	_coins_label.text = "Монеты: %d  •  Игрушки: %d" % [coins, toys]

func _show_notice(message: String) -> void:
	_notice_label.text = message
	_notice_timer.start()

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
	panel.size = Vector2(420.0, 310.0)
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

	var resume := _make_pause_button("ПРОДОЛЖИТЬ")
	resume.pressed.connect(_close_pause_menu)
	column.add_child(resume)

	var to_menu := _make_pause_button("ГЛАВНОЕ МЕНЮ")
	to_menu.pressed.connect(_return_to_menu)
	column.add_child(to_menu)

	var quit := _make_pause_button("ВЫХОД")
	quit.pressed.connect(func() -> void: get_tree().quit())
	column.add_child(quit)

func _make_pause_button(caption: String) -> Button:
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
