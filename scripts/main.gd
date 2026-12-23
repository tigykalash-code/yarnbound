extends Node3D
## Main gameplay scene: workshop, street, cat visitors, hangar and crafting UI.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const SHOP_SCENE: PackedScene = preload("res://scenes/shop_room.tscn")
const HANGAR_SCENE: PackedScene = preload("res://scenes/yarn_hangar.tscn")
const CAT_SCRIPT: Script = preload("res://scripts/cat_customer.gd")

var _player: CharacterBody3D
var _shop_room: Node3D
var _yarn_label: Label
var _coins_label: Label
var _toys_label: Label
var _prompt_label: Label
var _notice_label: Label
var _notice_timer: Timer
var _pause_layer: CanvasLayer
var _crafting_layer: CanvasLayer
var _inventory_layer: CanvasLayer
var _crafting_status: Label
var _craft_progress: ProgressBar
var _knit_timer: Timer
var _knit_tween: Tween
var _knit_recipe_id: String = ""
var _is_knitting: bool = false
var _inventory_details: Label
var _recipe_buttons: Dictionary = {}
var _customer_timer: Timer
var _active_customers: int = 0
var _customer_serial: int = 0

func _ready() -> void:
	randomize()
	_setup_environment()
	_create_rooms()
	_create_street()
	_create_player()
	_create_hud()
	_create_crafting_ui()
	_create_inventory_ui()
	_start_customer_spawner()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if is_instance_valid(_crafting_layer) and _crafting_layer.visible:
			_close_crafting_menu()
			get_viewport().set_input_as_handled()
			return
		if is_instance_valid(_inventory_layer) and _inventory_layer.visible:
			_close_inventory()
			get_viewport().set_input_as_handled()
			return
		if not get_tree().paused:
			_open_pause_menu()
			get_viewport().set_input_as_handled()

func _setup_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#91a9ad")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#eadcc9")
	environment.ambient_light_energy = 0.78
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)
	var sunlight := DirectionalLight3D.new()
	sunlight.name = "WarmWorkshopLight"
	sunlight.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sunlight.light_color = Color("#ffe7ce")
	sunlight.light_energy = 0.75
	sunlight.shadow_enabled = true
	add_child(sunlight)

func _create_rooms() -> void:
	_shop_room = SHOP_SCENE.instantiate() as Node3D
	_shop_room.name = "ToyShop"
	_shop_room.position = Vector3.ZERO
	add_child(_shop_room)
	var hangar := HANGAR_SCENE.instantiate()
	hangar.name = "YarnHangar"
	hangar.position = Vector3(31.0, 0.0, 0.0)
	add_child(hangar)
	_create_hangar_corridor()

func _create_hangar_corridor() -> void:
	var wall_material := _world_material("#d0bca5")
	var floor_material := _world_material("#85634e")
	_add_world_box("HangarPassageFloor", Vector3(6.3, 0.32, 3.25), Vector3(10.0, -0.16, 0.0), floor_material)
	_add_world_box("HangarPassageCeiling", Vector3(6.3, 0.22, 3.25), Vector3(10.0, 3.15, 0.0), wall_material, false)
	_add_world_box("HangarPassageNorthWall", Vector3(6.3, 3.2, 0.2), Vector3(10.0, 1.48, -1.62), wall_material)
	_add_world_box("HangarPassageSouthWall", Vector3(6.3, 3.2, 0.2), Vector3(10.0, 1.48, 1.62), wall_material)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(10.0, 2.85, 0.0)
	lamp.light_color = Color("#ffe0b4")
	lamp.light_energy = 0.85
	lamp.omni_range = 7.5
	add_child(lamp)

func _create_street() -> void:
	var ground := _world_material("#788a72")
	var pavement := _world_material("#b7a99a")
	var road := _world_material("#596367")
	var white := _world_material("#e8e1d2")
	var green := _world_material("#6e8d68")
	var bark := _world_material("#76513b")
	_add_world_box("StreetGround", Vector3(60.0, 0.35, 26.0), Vector3(0.0, -0.26, -18.0), ground)
	_add_world_box("Sidewalk", Vector3(60.0, 0.12, 4.2), Vector3(0.0, -0.02, -9.5), pavement)
	_add_world_box("Road", Vector3(60.0, 0.12, 7.0), Vector3(0.0, -0.02, -20.0), road)
	_add_world_box("CurbNear", Vector3(60.0, 0.22, 0.22), Vector3(0.0, 0.04, -11.75), white, false)
	_add_world_box("CurbFar", Vector3(60.0, 0.22, 0.22), Vector3(0.0, 0.04, -16.3), white, false)
	for x in range(-27, 29, 6):
		_add_world_box("RoadMarking", Vector3(2.3, 0.025, 0.16), Vector3(float(x), 0.055, -20.0), white, false)
	_add_world_box("WindowWalk", Vector3(14.0, 0.08, 1.25), Vector3(0.0, -0.01, -7.0), pavement, false)

	for x in [-18.0, -10.0, 10.0, 18.0]:
		for z in [-9.0]:
			_add_world_box("TreeTrunk", Vector3(0.34, 2.0, 0.34), Vector3(x, 0.95, z), bark, false)
			_add_world_box("TreeCanopyLower", Vector3(1.7, 1.4, 1.7), Vector3(x, 2.1, z), green, false)
			_add_world_box("TreeCanopyUpper", Vector3(1.25, 1.25, 1.25), Vector3(x + 0.2, 3.0, z - 0.2), ground, false)
	for x in [-12.0, 12.0]:
		var pole := MeshInstance3D.new()
		var pole_mesh := CylinderMesh.new()
		pole_mesh.top_radius = 0.045
		pole_mesh.bottom_radius = 0.075
		pole_mesh.height = 4.2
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
		_add_world_box("StreetLampHead", Vector3(0.5, 0.18, 0.5), Vector3(x, 4.05, -10.2), white, false)

func _world_material(color: String) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color)
	material.roughness = 0.96
	return material

func _add_world_box(object_name: String, size: Vector3, position: Vector3, material: Material, solid: bool = true) -> void:
	var root: Node3D
	if solid:
		root = StaticBody3D.new()
	else:
		root = Node3D.new()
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

func _create_player() -> void:
	_player = PLAYER_SCENE.instantiate() as CharacterBody3D
	_player.name = "Player"
	_player.position = Vector3(0.0, 0.05, 2.2)
	_player.rotation.y = PI
	add_child(_player)
	_player.yarn_changed.connect(_on_yarn_changed)
	_player.economy_changed.connect(_on_economy_changed)
	_player.notice_requested.connect(_show_notice)
	_player.knitting_requested.connect(_open_crafting_menu)
	_player.inventory_requested.connect(_open_inventory)
	_player.toy_crafted.connect(_on_toy_crafted)

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	layer.layer = 5
	add_child(layer)
	var info_panel := PanelContainer.new()
	info_panel.position = Vector2(24.0, 24.0)
	info_panel.custom_minimum_size = Vector2(350.0, 138.0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.09, 0.065, 0.055, 0.86)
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
	title.text = "YARNBOUND  /  v0.3.0"
	title.add_theme_color_override("font_color", Color("#fff0df"))
	title.add_theme_font_size_override("font_size", 15)
	info_column.add_child(title)
	_yarn_label = Label.new()
	_yarn_label.text = "Пряжа: 0"
	_yarn_label.add_theme_color_override("font_color", Color("#f0d5ad"))
	info_column.add_child(_yarn_label)
	_coins_label = Label.new()
	_coins_label.text = "Монеты: 0"
	_coins_label.add_theme_color_override("font_color", Color("#f0d5ad"))
	info_column.add_child(_coins_label)
	_toys_label = Label.new()
	_toys_label.text = "Игрушки: 0  •  E — инвентарь"
	_toys_label.add_theme_color_override("font_color", Color("#f0d5ad"))
	info_column.add_child(_toys_label)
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
	_prompt_label.position = Vector2(340.0, 555.0)
	_prompt_label.size = Vector2(600.0, 42.0)
	_prompt_label.add_theme_color_override("font_color", Color("#fff0df"))
	_prompt_label.add_theme_font_size_override("font_size", 19)
	_prompt_label.visible = false
	layer.add_child(_prompt_label)
	_notice_label = Label.new()
	_notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice_label.position = Vector2(240.0, 620.0)
	_notice_label.size = Vector2(800.0, 42.0)
	_notice_label.add_theme_color_override("font_color", Color("#ffe2b9"))
	_notice_label.add_theme_font_size_override("font_size", 16)
	layer.add_child(_notice_label)
	_notice_timer = Timer.new()
	_notice_timer.one_shot = true
	_notice_timer.wait_time = 3.2
	_notice_timer.timeout.connect(func() -> void: _notice_label.text = "")
	add_child(_notice_timer)
	_player.set_interaction_prompt(_prompt_label)

func _create_crafting_ui() -> void:
	_crafting_layer = CanvasLayer.new()
	_crafting_layer.name = "KnittingMenu"
	_crafting_layer.layer = 12
	_crafting_layer.visible = false
	add_child(_crafting_layer)
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.09, 0.06, 0.05, 0.72)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_crafting_layer.add_child(backdrop)
	var panel := PanelContainer.new()
	panel.position = Vector2(330.0, 72.0)
	panel.size = Vector2(620.0, 570.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#ead9c5")
	style.set_corner_radius_all(18)
	style.content_margin_left = 30.0
	style.content_margin_right = 30.0
	style.content_margin_top = 24.0
	style.content_margin_bottom = 24.0
	panel.add_theme_stylebox_override("panel", style)
	_crafting_layer.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 11)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = "ВЯЗАЛЬНЫЙ СТОЛ"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color("#53392d"))
	heading.add_theme_font_size_override("font_size", 27)
	column.add_child(heading)
	_crafting_status = Label.new()
	_crafting_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_crafting_status.add_theme_color_override("font_color", Color("#765843"))
	column.add_child(_crafting_status)
	_craft_progress = ProgressBar.new()
	_craft_progress.min_value = 0.0
	_craft_progress.max_value = 100.0
	_craft_progress.value = 0.0
	_craft_progress.custom_minimum_size = Vector2(0.0, 16.0)
	_craft_progress.visible = false
	column.add_child(_craft_progress)
	_knit_timer = Timer.new()
	_knit_timer.one_shot = true
	_knit_timer.wait_time = 2.8
	_knit_timer.timeout.connect(_finish_knitting)
	add_child(_knit_timer)
	var intro := Label.new()
	intro.text = "Выбери рецепт. Пряжа спишется только после успешного вязания."
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro.add_theme_color_override("font_color", Color("#765843"))
	intro.add_theme_font_size_override("font_size", 13)
	column.add_child(intro)

	var recipe_order: Array[String] = ["rabbit", "bear", "cat", "star"]
	for recipe_id in recipe_order:
		var recipe: Dictionary = _player.get_recipe_data(recipe_id)
		var button := _make_menu_button("")
		button.pressed.connect(_craft_recipe.bind(recipe_id))
		column.add_child(button)
		_recipe_buttons[recipe_id] = button
	var close_button := _make_menu_button("ЗАКРЫТЬ")
	close_button.pressed.connect(_close_crafting_menu)
	column.add_child(close_button)
	_refresh_crafting_ui()

func _make_menu_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0.0, 50.0)
	button.add_theme_font_size_override("font_size", 15)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#80604b")
	normal.set_corner_radius_all(9)
	button.add_theme_stylebox_override("normal", normal)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color("#98765b")
	hover.set_corner_radius_all(9)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_color_override("font_color", Color("#fff3e5"))
	return button

func _refresh_crafting_ui() -> void:
	if not is_instance_valid(_player):
		return
	_crafting_status.text = "В запасе: %d мотков пряжи  •  Готово игрушек: %d" % [_player.yarn_count, _player.toy_count]
	for recipe_id in _recipe_buttons.keys():
		var recipe: Dictionary = _player.get_recipe_data(String(recipe_id))
		var amount := int(_player.toy_inventory.get(recipe_id, 0))
		var cost := int(recipe.get("yarn_cost", 0))
		var button: Button = _recipe_buttons[recipe_id]
		button.text = "%s   •   %d мотка   •   готово: %d" % [String(recipe.get("name", recipe_id)), cost, amount]
		button.disabled = _player.yarn_count < cost

func _craft_recipe(recipe_id: String) -> void:
	if _is_knitting:
		return
	var recipe: Dictionary = _player.get_recipe_data(recipe_id)
	if recipe.is_empty():
		return
	var yarn_cost := int(recipe.get("yarn_cost", 0))
	if _player.yarn_count < yarn_cost:
		_crafting_status.text = "Не хватает пряжи: нужно %d мотка." % yarn_cost
		_player.show_notice("Для этого рецепта нужно ещё немного пряжи.")
		return
	_is_knitting = true
	_knit_recipe_id = recipe_id
	_crafting_status.text = "Вяжем: %s…" % String(recipe.get("name", recipe_id))
	_craft_progress.value = 0.0
	_craft_progress.visible = true
	for button in _recipe_buttons.values():
		(button as Button).disabled = true
	if _knit_tween != null and _knit_tween.is_running():
		_knit_tween.kill()
	_knit_tween = create_tween()
	_knit_tween.tween_property(_craft_progress, "value", 100.0, 2.8)
	_knit_timer.start()

func _finish_knitting() -> void:
	if not _is_knitting:
		return
	var recipe_id := _knit_recipe_id
	_is_knitting = false
	_knit_recipe_id = ""
	_craft_progress.visible = false
	_craft_progress.value = 0.0
	_player.craft_toy(recipe_id)
	_refresh_crafting_ui()
	_refresh_inventory_ui()

func _open_crafting_menu() -> void:
	if is_instance_valid(_inventory_layer):
		_inventory_layer.visible = false
	_crafting_layer.visible = true
	_refresh_crafting_ui()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _close_crafting_menu() -> void:
	if _is_knitting:
		_player.show_notice("Нужно закончить вязание — осталось совсем немного!")
		return
	_crafting_layer.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _create_inventory_ui() -> void:
	_inventory_layer = CanvasLayer.new()
	_inventory_layer.name = "ToyInventory"
	_inventory_layer.layer = 13
	_inventory_layer.visible = false
	add_child(_inventory_layer)
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.09, 0.06, 0.05, 0.72)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_inventory_layer.add_child(backdrop)
	var panel := PanelContainer.new()
	panel.position = Vector2(400.0, 165.0)
	panel.size = Vector2(480.0, 390.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#ead9c5")
	style.set_corner_radius_all(18)
	style.content_margin_left = 32.0
	style.content_margin_right = 32.0
	style.content_margin_top = 26.0
	style.content_margin_bottom = 26.0
	panel.add_theme_stylebox_override("panel", style)
	_inventory_layer.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = "РЮКЗАК И ИГРУШКИ"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color("#53392d"))
	heading.add_theme_font_size_override("font_size", 25)
	column.add_child(heading)
	_inventory_details = Label.new()
	_inventory_details.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_inventory_details.add_theme_color_override("font_color", Color("#694c3c"))
	_inventory_details.add_theme_font_size_override("font_size", 17)
	column.add_child(_inventory_details)
	var close_button := _make_menu_button("ЗАКРЫТЬ")
	close_button.pressed.connect(_close_inventory)
	column.add_child(close_button)
	_refresh_inventory_ui()

func _refresh_inventory_ui() -> void:
	if not is_instance_valid(_player) or not is_instance_valid(_inventory_details):
		return
	var lines: Array[String] = []
	lines.append("Пряжа: %d мотков" % _player.yarn_count)
	lines.append("Монеты: %d" % _player.coins)
	lines.append("")
	for recipe_id in ["rabbit", "bear", "cat", "star"]:
		var recipe: Dictionary = _player.get_recipe_data(recipe_id)
		lines.append("%s: %d" % [String(recipe.get("name", recipe_id)), int(_player.toy_inventory.get(recipe_id, 0))])
	_inventory_details.text = "\n".join(lines)

func _open_inventory() -> void:
	if is_instance_valid(_crafting_layer):
		_crafting_layer.visible = false
	_refresh_inventory_ui()
	_inventory_layer.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _close_inventory() -> void:
	_inventory_layer.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_yarn_changed(total: int) -> void:
	_yarn_label.text = "Пряжа: %d" % total
	_refresh_crafting_ui()
	_refresh_inventory_ui()

func _on_economy_changed(coins: int, toys: int) -> void:
	_coins_label.text = "Монеты: %d" % coins
	_toys_label.text = "Игрушки: %d  •  E — инвентарь" % toys
	_refresh_inventory_ui()
	_refresh_crafting_ui()

func _on_toy_crafted(toy_id: String) -> void:
	if is_instance_valid(_shop_room) and _shop_room.has_method("add_crafted_toy"):
		_shop_room.call("add_crafted_toy", toy_id)

func _start_customer_spawner() -> void:
	_customer_timer = Timer.new()
	_customer_timer.name = "CatCustomerTimer"
	_customer_timer.wait_time = 5.0
	_customer_timer.one_shot = true
	_customer_timer.timeout.connect(_start_customer_cycle)
	add_child(_customer_timer)
	_customer_timer.start()

func _start_customer_cycle() -> void:
	_spawn_customer()
	_customer_timer.wait_time = 17.0
	_customer_timer.one_shot = false
	_customer_timer.start()

func _spawn_customer() -> void:
	if _active_customers >= 3:
		return
	_customer_serial += 1
	var cat := Node3D.new()
	cat.name = "CatCustomer_%02d" % _customer_serial
	cat.set_script(CAT_SCRIPT)
	add_child(cat)
	cat.connect("finished", Callable(self, "_on_customer_finished"))
	_active_customers += 1
	var fur_colors: Array[Color] = [Color("#d58a55"), Color("#8f9297"), Color("#e4d6bd"), Color("#554d4d"), Color("#c58baf")]
	var fur := fur_colors[(_customer_serial - 1) % fur_colors.size()]
	var outside_x := randf_range(-0.7, 0.7)
	var street_x := randf_range(-9.0, 9.0)
	cat.call(
		"start_visit",
		_player,
		Vector3(street_x, 0.0, -14.0),
		Vector3(outside_x, 0.0, -6.9),
		Vector3(outside_x, 0.0, -4.2),
		Vector3(3.35, 0.0, -2.05),
		Vector3(street_x, 0.0, -14.0),
		fur
	)

func _on_customer_finished() -> void:
	_active_customers = maxi(_active_customers - 1, 0)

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
