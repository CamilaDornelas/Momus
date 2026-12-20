extends Control
## TELA DE HISTÓRIA (vitória, derrota/final ruim)
## Mostra falas sobre fundo escuro e depois um título com botões.
## As falas ficam no Inspetor (propriedade "lines"). Título e botões ficam na própria cena.

const MENU_SCENE := "res://scenes/ui/menu.tscn"

@export var lines: PackedStringArray ## Falas antes da tela final
@export var music: String = ""
@export_file("*.tscn") var retry_scene: String = "res://scenes/salas/boss_bailarina.tscn"

# Título, subtítulo e botões ficam na cena (vitoria.tscn / final_ruim.tscn): edite pelo editor.
@onready var _end_box: Control = $Final


func _ready() -> void:
	Hud.show_hud(false)
	Atmosfera.set_dust(false)
	_end_box.modulate.a = 0.0
	if has_node("Final/TentarDeNovo"):
		$Final/TentarDeNovo.pressed.connect(_on_retry)
	$Final/VoltarMenu.pressed.connect(func(): Transition.go(MENU_SCENE))
	if music != "":
		Audio.play_music(music)
	else:
		Audio.stop_music()
	_run.call_deferred()


func _run() -> void:
	await get_tree().create_timer(0.8).timeout
	await Dialogue.say(lines)
	var tw := create_tween()
	tw.tween_property(_end_box, "modulate:a", 1.0, 1.2)
	await tw.finished
	for c in _end_box.get_children():
		if c is Button:
			c.grab_focus()
			break


func _on_retry() -> void:
	Game.reset_autoestima()
	Transition.go(retry_scene)
