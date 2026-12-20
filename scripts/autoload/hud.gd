extends CanvasLayer
## HUD (autoload "Hud")
## Mostra: objetivo atual, itens, barra de autoestima (no boss) e o menu de pausa (Esc).

const MENU_SCENE := "res://scenes/ui/menu.tscn"

var _root: Control
var _objective_panel: PanelContainer
var _objective: Label
var _items: Label
var _auto_box: VBoxContainer
var _auto_bar: ProgressBar
var _pause: Control
var _resume_btn: Button
var _volume: VolumeControls


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS

	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# Objetivo (canto superior esquerdo)
	_objective_panel = PanelContainer.new()
	_objective_panel.position = Vector2(6, 6)
	_objective_panel.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0.55)))
	_root.add_child(_objective_panel)
	_objective = Label.new()
	_objective.add_theme_font_size_override("font_size", 10)
	_objective.add_theme_color_override("font_color", Color(0.95, 0.85, 0.6))
	_objective_panel.add_child(_objective)

	# Itens (canto superior direito)
	_items = Label.new()
	_items.position = Vector2(334, 6)
	_items.size = Vector2(300, 16)
	_items.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_items.add_theme_font_size_override("font_size", 10)
	_items.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
	_root.add_child(_items)

	# Autoestima (topo, centro) - só aparece quando pedido (boss)
	_auto_box = VBoxContainer.new()
	_auto_box.position = Vector2(220, 22)
	_auto_box.size = Vector2(200, 30)
	_root.add_child(_auto_box)
	var auto_label := Label.new()
	auto_label.text = "AUTOESTIMA"
	auto_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	auto_label.add_theme_font_size_override("font_size", 10)
	auto_label.add_theme_color_override("font_color", Color(1, 0.8, 0.8))
	_auto_box.add_child(auto_label)
	_auto_bar = ProgressBar.new()
	_auto_bar.custom_minimum_size = Vector2(200, 10)
	_auto_bar.max_value = Game.AUTOESTIMA_MAX
	_auto_bar.show_percentage = false
	_auto_bar.add_theme_stylebox_override("background", _box(Color(0.15, 0.05, 0.07)))
	_auto_bar.add_theme_stylebox_override("fill", _box(Color(0.85, 0.2, 0.3)))
	_auto_box.add_child(_auto_bar)

	_build_pause()

	Game.items_changed.connect(_refresh_items)
	Game.autoestima_changed.connect(_on_autoestima)
	show_hud(false)


func _box(color: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_content_margin_all(3)
	sb.set_corner_radius_all(2)
	return sb


func _build_pause() -> void:
	_pause = ColorRect.new()
	(_pause as ColorRect).color = Color(0, 0, 0, 0.78)
	_pause.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_pause)
	var box := VBoxContainer.new()
	box.position = Vector2(230, 50)
	box.size = Vector2(180, 260)
	box.add_theme_constant_override("separation", 6)
	_pause.add_child(box)
	var title := Label.new()
	title.text = "PAUSADO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	box.add_child(title)
	_resume_btn = Button.new()
	_resume_btn.text = "Continuar"
	_resume_btn.pressed.connect(_resume)
	box.add_child(_resume_btn)
	_volume = VolumeControls.new()
	box.add_child(_volume)
	var b2 := Button.new()
	b2.text = "Voltar ao menu"
	b2.pressed.connect(_to_menu)
	box.add_child(b2)
	_pause.hide()


func show_hud(value: bool) -> void:
	_root.visible = value
	if not value:
		show_autoestima(false)
	_refresh_items()


## pos: onde a barra aparece (opcional). Sem pos, fica no topo da tela.
func show_autoestima(value: bool, pos: Vector2 = Vector2(220, 22)) -> void:
	_auto_box.position = pos
	_auto_box.visible = value
	_auto_bar.value = Game.autoestima


func set_objective(text: String) -> void:
	_objective.text = "Objetivo: " + text if text != "" else ""
	_objective_panel.visible = text != ""


func _refresh_items() -> void:
	if Game.items.is_empty():
		_items.text = ""
	else:
		_items.text = "Itens: " + ", ".join(PackedStringArray(Game.items))


func _on_autoestima(value: int) -> void:
	var tw := create_tween()
	tw.tween_property(_auto_bar, "value", float(value), 0.3)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("cancel") or not _root.visible:
		return
	if _pause.visible:
		_resume()
	elif not Game.is_locked():
		_volume.refresh()
		_pause.show()
		get_tree().paused = true
		_resume_btn.grab_focus()
	get_viewport().set_input_as_handled()


func _resume() -> void:
	_pause.hide()
	get_tree().paused = false


func _to_menu() -> void:
	_pause.hide()
	get_tree().paused = false
	Transition.go(MENU_SCENE)
