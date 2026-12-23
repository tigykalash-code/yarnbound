extends Control
## Main menu for Yarnbound.

var _controls_label: Label
var _controls_button: Button

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_build_menu()

func _build_menu() -> void:
	var background := ColorRect.new()
	background.color = Color("#33251f")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var upper_glow := ColorRect.new()
	upper_glow.color = Color(0.67, 0.43, 0.31, 0.2)
	upper_glow.size = Vector2(1280.0, 260.0)
	add_child(upper_glow)

	var panel := PanelContainer.new()
	panel.position = Vector2(390.0, 105.0)
	panel.size = Vector2(500.0, 510.0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#ead9c5")
	panel_style.set_corner_radius_all(22)
	panel_style.content_margin_left = 44.0
	panel_style.content_margin_right = 44.0
	panel_style.content_margin_top = 36.0
	panel_style.content_margin_bottom = 34.0
	panel.add_theme_stylebox_override("panel", panel_style)
	add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 15)
	panel.add_child(column)

	var title := Label.new()
	title.text = "YARNBOUND"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("#53392d"))
	title.add_theme_font_size_override("font_size", 42)
	column.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Мастерская, где пряжа никогда не кончается"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_color_override("font_color", Color("#84634d"))
	subtitle.add_theme_font_size_override("font_size", 15)
	column.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 12.0
	column.add_child(spacer)

	var play_button := _make_button("НОВАЯ ИГРА")
	play_button.pressed.connect(_start_game)
	column.add_child(play_button)

	_controls_button = _make_button("УПРАВЛЕНИЕ")
	_controls_button.pressed.connect(_toggle_controls)
	column.add_child(_controls_button)

	var quit_button := _make_button("ВЫХОД")
	quit_button.pressed.connect(func() -> void: get_tree().quit())
	column.add_child(quit_button)

	_controls_label = Label.new()
	_controls_label.text = "WASD — ходьба     SHIFT — бег     SPACE — прыжок\nМышь — осмотр     ПКМ — действие     E — инвентарь\nESC — пауза / закрыть окно"
	_controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_controls_label.add_theme_color_override("font_color", Color("#694c3c"))
	_controls_label.add_theme_font_size_override("font_size", 14)
	_controls_label.visible = false
	column.add_child(_controls_label)

	var version := Label.new()
	version.text = "EARLY ACCESS PROTOTYPE  •  v0.3.0"
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.add_theme_color_override("font_color", Color("#a1846b"))
	version.add_theme_font_size_override("font_size", 11)
	column.add_child(version)

	var bottom_note := Label.new()
	bottom_note.text = "Собери пряжу. Создай что-нибудь тёплое."
	bottom_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bottom_note.position = Vector2(0.0, 660.0)
	bottom_note.size = Vector2(1280.0, 24.0)
	bottom_note.add_theme_color_override("font_color", Color("#e8d5c1"))
	bottom_note.add_theme_font_size_override("font_size", 14)
	add_child(bottom_note)

func _make_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0.0, 54.0)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 17)

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#80604b")
	normal.set_corner_radius_all(10)
	normal.content_margin_top = 10.0
	normal.content_margin_bottom = 10.0
	button.add_theme_stylebox_override("normal", normal)

	var hover := StyleBoxFlat.new()
	hover.bg_color = Color("#98765b")
	hover.set_corner_radius_all(10)
	button.add_theme_stylebox_override("hover", hover)

	var pressed := StyleBoxFlat.new()
	pressed.bg_color = Color("#654936")
	pressed.set_corner_radius_all(10)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color("#fff3e5"))
	button.add_theme_color_override("font_hover_color", Color("#ffffff"))
	return button

func _toggle_controls() -> void:
	_controls_label.visible = not _controls_label.visible
	_controls_button.text = "СКРЫТЬ УПРАВЛЕНИЕ" if _controls_label.visible else "УПРАВЛЕНИЕ"

func _start_game() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
