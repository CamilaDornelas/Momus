class_name TelaHistoria
extends Control
## BASE DAS TELAS DE HISTÓRIA (game over, fim da demo...)
## Mostra as falas sobre fundo escuro e depois o título e os botões (nó "Final").
## Cada tela tem o seu próprio script, que estende este e define "falas" e "musica".
## Para uma tela com imagens (cutscene), o script dela troca a função _cena().
## PULAR: o botão "Pular [Esc]" (ou a tecla Esc) vai direto para o título e os botões.
## Dentro de _cena(), use "await falar([...])" em vez de Dialogue.say, para respeitar o pular.
## O visual (título, subtítulo, cores, botões) fica na cena de cada tela.

const MENU_SCENE := "res://scenes/ui/menu.tscn"

var falas: Array = [] ## preenchida pelo script de cada tela
var musica: String = ""
var pulou := false ## vira true quando o jogador pula a cena

var _pular: Button
var _terminou := false
signal _cena_acabou

@onready var _final: Control = $Final


func _ready() -> void:
	Hud.show_hud(false)
	Atmosfera.set_dust(false)
	_final.modulate.a = 0.0
	_criar_botao_pular()
	$Final/VoltarMenu.pressed.connect(func(): Transition.go(MENU_SCENE))
	if musica != "":
		Audio.play_music(musica)
	else:
		Audio.stop_music()
	_run.call_deferred()


func _run() -> void:
	await get_tree().create_timer(0.8).timeout
	_rodar_cena()
	if not _terminou:
		await _cena_acabou
	_pular.hide()
	var tw := create_tween()
	tw.tween_property(_final, "modulate:a", 1.0, 1.2)
	await tw.finished
	for c in _final.get_children():
		if c is Button and c.visible:
			c.grab_focus()
			break


func _rodar_cena() -> void:
	await _cena()
	_fim_da_cena()


func _fim_da_cena() -> void:
	if _terminou:
		return
	_terminou = true
	_cena_acabou.emit()


## Pula a cena: fecha a caixa de diálogo e vai direto para o título.
func pular() -> void:
	if _terminou or pulou:
		return
	pulou = true
	if Dialogue.active:
		Dialogue.cancel()
		Game.unlock() # a caixa cancelada não destrava o jogo sozinha
	_ao_pular()
	_fim_da_cena()


## As telas com imagens trocam esta função para esconder as imagens ao pular.
func _ao_pular() -> void:
	pass


## Igual ao Dialogue.say, mas não mostra nada se a cena foi pulada.
func falar(linhas: Array) -> void:
	if pulou:
		return
	await Dialogue.say(linhas)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cancel") and _pular.visible:
		pular()
		get_viewport().set_input_as_handled()


func _criar_botao_pular() -> void:
	_pular = Button.new()
	_pular.text = "Pular [Esc]"
	_pular.flat = true
	_pular.focus_mode = Control.FOCUS_NONE
	_pular.add_theme_font_size_override("font_size", 11)
	_pular.add_theme_color_override("font_color", Color(0.75, 0.68, 0.6, 0.8))
	_pular.position = Vector2(560, 6)
	_pular.pressed.connect(pular)
	add_child(_pular)


## O que acontece antes do título aparecer. Por padrão, só as falas.
func _cena() -> void:
	await falar(falas)
