extends Control
## MENU PRINCIPAL
## Se existir res://art/ui/capa.png, ela aparece como fundo do menu
## (coloque aqui a sua arte de capa).
## EDITE OS CRÉDITOS ABAIXO com o seu nome e os assets de terceiros usados.

const FIRST_ROOM := "res://scenes/salas/praca.tscn"
const COVER := "res://art/ui/capa.png"

const COMO_JOGAR := """ANDAR: W A S D ou setas
INTERAGIR / AVANÇAR DIÁLOGO: E, Espaço ou Enter
PAUSAR: Esc

Explore o circo e examine tudo o que puder.
Quando aparecer o balão [E] sobre a Sara, dá para interagir.
Junte pistas para resolver os enigmas.

Na dança da Bailarina, repita a sequência de setas.
Cada erro diminui a AUTOESTIMA da Sara.
Se ela chegar a zero... Momus vence."""


var _panel: PanelContainer
var _panel_text: Label
var _buttons: VBoxContainer
var _volume: VolumeControls
var _back: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Hud.show_hud(false)
	Game.reset_lock()
	Atmosfera.set_enabled(true)
	Atmosfera.set_dust(true)
	Audio.play_music("menu")

	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.02, 0.03)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	if ResourceLoader.exists(COVER):
		var cover := TextureRect.new()
		cover.texture = load(COVER)
		cover.set_anchors_preset(Control.PRESET_FULL_RECT)
		cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		cover.modulate = Color(0.55, 0.5, 0.5)
		add_child(cover)

	var title := Label.new()
	title.text = "MOMUS"
	title.position = Vector2(0, 46)
	title.size = Vector2(640, 70)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(0.93, 0.85, 0.72))
	title.add_theme_color_override("font_shadow_color", Color(0.5, 0.05, 0.05))
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_constant_override("shadow_offset_y", 3)
	add_child(title)

	var sub := Label.new()
	sub.text = "O  C I R C O"
	sub.position = Vector2(0, 118)
	sub.size = Vector2(640, 20)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", Color(0.8, 0.3, 0.3))
	add_child(sub)

	var tag := Label.new()
	tag.text = "\"Aqui, todo mundo tem um papel.\""
	tag.position = Vector2(0, 140)
	tag.size = Vector2(640, 16)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_font_size_override("font_size", 10)
	tag.add_theme_color_override("font_color", Color(0.65, 0.6, 0.55))
	add_child(tag)

	_buttons = VBoxContainer.new()
	_buttons.position = Vector2(250, 170)
	_buttons.size = Vector2(140, 140)
	_buttons.add_theme_constant_override("separation", 6)
	add_child(_buttons)
	_add_button("Jogar", _on_play)
	_add_button("Como jogar", func(): _show_panel(COMO_JOGAR))
	_add_button("Opções", _show_options)
	_add_button("Sair", func(): get_tree().quit())

	_panel = PanelContainer.new()
	_panel.position = Vector2(110, 40)
	_panel.size = Vector2(420, 280)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.03, 0.04, 0.97)
	sb.border_color = Color(0.55, 0.12, 0.12)
	sb.set_border_width_all(2)
	sb.set_content_margin_all(14)
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)
	var vb := VBoxContainer.new()
	_panel.add_child(vb)
	_panel_text = Label.new()
	_panel_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_panel_text.custom_minimum_size = Vector2(390, 0)
	_panel_text.add_theme_font_size_override("font_size", 11)
	vb.add_child(_panel_text)
	_volume = VolumeControls.new()
	vb.add_child(_volume)
	var back := Button.new()
	back.text = "Voltar"
	back.pressed.connect(_hide_panel)
	vb.add_child(back)
	_back = back
	_panel.hide()

	(_buttons.get_child(0) as Button).grab_focus()


func _add_button(text: String, callback: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 14)
	b.pressed.connect(callback)
	_buttons.add_child(b)


func _show_panel(text: String) -> void:
	_panel_text.text = text
	_panel_text.show()
	_volume.hide()
	_panel.position = Vector2(110, 40)
	_panel.size = Vector2(420, 280)
	_panel.show()
	_buttons.hide()
	_back.grab_focus()


func _show_options() -> void:
	_panel_text.text = "OPÇÕES"
	_volume.refresh()
	_volume.show()
	_panel.position = Vector2(200, 80)
	_panel.size = Vector2(240, 0)
	_panel.reset_size()
	_panel.show()
	_buttons.hide()
	_volume.first_slider.grab_focus()


func _hide_panel() -> void:
	_panel.hide()
	_buttons.show()
	(_buttons.get_child(0) as Button).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if _panel.visible and event.is_action_pressed("cancel"):
		_hide_panel()


func _on_play() -> void:
	Game.new_game()
	Transition.go(FIRST_ROOM, "inicio")
