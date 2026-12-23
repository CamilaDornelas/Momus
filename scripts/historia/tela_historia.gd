class_name TelaHistoria
extends Control
## Base das telas de história (game over, fim da demo).
## Em _cena(), use falar() em vez de Dialogue.say para o pular funcionar.

const MENU_SCENE := "res://scenes/ui/menu.tscn"

var falas: Array = []
var musica: String = ""
var pulou := false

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
		Audio.play_music(musica, 1.0)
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


func pular() -> void:
	if _terminou or pulou:
		return
	pulou = true
	if Dialogue.active:
		Dialogue.cancel()
		Game.unlock()
	_ao_pular()
	_fim_da_cena()


func _ao_pular() -> void:
	pass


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


func _cena() -> void:
	await falar(falas)
