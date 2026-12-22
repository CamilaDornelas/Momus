extends CanvasLayer
## HUD (autoload "Hud") - a cena fica em scenes/ui/hud.tscn
## Mostra: objetivo atual, itens, barra de autoestima (no boss) e o menu de pausa (Esc).
## O VISUAL (posições, cores, textos, tamanhos) se edita na cena, pelo editor:
##   HUD/Objetivo, HUD/Itens, HUD/Autoestima  -> o que aparece durante o jogo
##   Pausa                                    -> a tela de pausa (Esc)
## Aqui fica só o funcionamento.

const MENU_SCENE := "res://scenes/ui/menu.tscn"

@onready var _root: Control = $HUD
@onready var _objective_panel: PanelContainer = $HUD/Objetivo
@onready var _objective: Label = $HUD/Objetivo/Texto
@onready var _items: Label = $HUD/Itens
@onready var _auto_box: Control = $HUD/Autoestima
@onready var _auto_bar: ProgressBar = $HUD/Autoestima/Barra
@onready var _pause: Control = $Pausa
@onready var _resume_btn: Button = $Pausa/Caixa/Continuar
@onready var _menu_btn: Button = $Pausa/Caixa/VoltarMenu
@onready var _volume: VolumeControls = $Pausa/Caixa/Volume


func _ready() -> void:
	_auto_bar.max_value = Game.AUTOESTIMA_MAX
	_resume_btn.pressed.connect(_resume)
	_menu_btn.pressed.connect(_to_menu)
	_pause.hide()
	Game.items_changed.connect(_refresh_items)
	Game.autoestima_changed.connect(_on_autoestima)
	show_hud(false)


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
