extends Control
## MENU PRINCIPAL
## O visual (título, capa, botões) está na cena menu.tscn: edite pelo editor.
## O texto de "Como jogar" fica aqui embaixo.

const FIRST_ROOM := "res://scenes/salas/lado_de_fora.tscn"

## Liga/desliga o movimento do fundo (respiração do Momus, brilho vermelho e brasas).
@export var animar_fundo := true

const COMO_JOGAR := """ANDAR: W A S D ou setas
INTERAGIR / AVANÇAR DIÁLOGO: E, Espaço ou Enter
PAUSAR: Esc

Explore o circo e examine tudo o que puder.
Quando aparecer o balão [E] sobre a Sara, dá para interagir.
Junte pistas para resolver os enigmas.

Na dança da Bailarina, repita a sequência de setas.
Cada erro diminui a AUTOESTIMA da Sara.
Se ela chegar a zero... Momus vence."""


# Partes da tela: ficam na cena (menu.tscn). Para mudar de lugar ou de cor, mexa no editor.
@onready var _buttons: VBoxContainer = $Botoes
@onready var _panel: PanelContainer = $Painel
@onready var _panel_text: Label = $Painel/Conteudo/Texto
@onready var _volume: VolumeControls = $Painel/Conteudo/Volume
@onready var _back: Button = $Painel/Conteudo/Voltar


func _ready() -> void:
	Hud.show_hud(false)
	Game.reset_lock()
	Atmosfera.set_enabled(true)
	Atmosfera.set_dust(true)
	Audio.play_music("menu")
	$Botoes/Jogar.pressed.connect(_on_play)
	$Botoes/ComoJogar.pressed.connect(func(): _show_panel(COMO_JOGAR))
	$Botoes/Opcoes.pressed.connect(_show_options)
	$Botoes/Sair.pressed.connect(func(): get_tree().quit())
	_back.pressed.connect(_hide_panel)
	_panel.hide()
	$Botoes/Jogar.grab_focus()
	_animar_fundo()


func _show_panel(text: String) -> void:
	_panel_text.text = text
	_panel_text.custom_minimum_size.x = 390
	_panel_text.add_theme_font_size_override("font_size", 10)
	_panel_text.add_theme_constant_override("line_spacing", -3)
	_volume.hide()
	_panel.show()
	_buttons.hide()
	_fit_panel(420)
	_back.grab_focus()


## Ajusta o tamanho do painel ao conteúdo e centraliza na tela.
func _fit_panel(width: float) -> void:
	_panel.size = Vector2(width, 0)
	_panel.reset_size()
	_panel.position = Vector2((640 - _panel.size.x) / 2.0, maxf(6.0, (360 - _panel.size.y) / 2.0))


func _show_options() -> void:
	_panel_text.text = "OPÇÕES"
	_panel_text.custom_minimum_size.x = 0
	_panel_text.add_theme_font_size_override("font_size", 11)
	_panel_text.add_theme_constant_override("line_spacing", 0)
	_volume.refresh()
	_volume.show()
	_panel.show()
	_buttons.hide()
	_fit_panel(240)
	_volume.first_slider.grab_focus()


func _hide_panel() -> void:
	_panel.hide()
	_buttons.show()
	$Botoes/Jogar.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if _panel.visible and event.is_action_pressed("cancel"):
		_hide_panel()


func _on_play() -> void:
	Game.new_game()
	Transition.go(FIRST_ROOM, "inicio")


## Momus "respira" (a capa cresce bem pouco) e o brilho vermelho atrás dele pulsa.
## Os pontos de origem e tamanhos ficam nos nós Capa, Brilho e Brasas da cena.
func _animar_fundo() -> void:
	$Brasas.emitting = animar_fundo
	if not animar_fundo:
		return
	var resp := create_tween().set_loops()
	resp.tween_property($Capa, "scale", Vector2(1.008, 1.008), 3.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	resp.tween_property($Capa, "scale", Vector2.ONE, 3.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	$Brilho.modulate.a = 0.55
	var pulso := create_tween().set_loops()
	pulso.tween_property($Brilho, "modulate:a", 1.0, 2.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulso.tween_property($Brilho, "modulate:a", 0.55, 2.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
