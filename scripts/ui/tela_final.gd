extends Control
## TELA FINAL (genérica, serve para qualquer fase)
## Mostra falas sobre fundo escuro e depois um título, um subtítulo e botões.
## Ela NÃO sabe nada de nenhuma fase: quem decide o que aparece é a fase,
## chamando Game.mostrar_tela_final() com um dicionário. Exemplo:
##
##   Game.mostrar_tela_final({
##   	"falas": ["(A música para.)", "Bailarina: ...Eu errei um passo."],
##   	"titulo": "FIM DA DEMO",
##   	"subtitulo": "A Bailarina está livre.",
##   	"cor_titulo": Color(0.95, 0.88, 0.75),   # opcional
##   	"musica": "menu",                        # opcional (nome em audio/musica)
##   	"tentar_de_novo": scene_file_path,       # opcional: mostra "Tentar de novo"
##   	"continuar": "res://scenes/salas/proxima_sala.tscn",  # opcional: mostra "Continuar"
##   	"continuar_spawn": "inicio",             # opcional: ponto de chegada na próxima sala
##   })
##
## O visual (fontes, cores, posição) fica na cena scenes/historia/tela_final.tscn.

const MENU_SCENE := "res://scenes/ui/menu.tscn"

@onready var _final: Control = $Final
@onready var _titulo: Label = $Final/Titulo
@onready var _subtitulo: Label = $Final/Subtitulo
@onready var _continuar: Button = $Final/Continuar
@onready var _tentar: Button = $Final/TentarDeNovo
@onready var _menu: Button = $Final/VoltarMenu

var _dados: Dictionary


func _ready() -> void:
	_dados = Game.tela_final
	Hud.show_hud(false)
	Atmosfera.set_dust(false)
	_final.modulate.a = 0.0

	_titulo.text = _dados.get("titulo", "")
	if _dados.has("cor_titulo"):
		_titulo.add_theme_color_override("font_color", _dados["cor_titulo"])
	_subtitulo.text = _dados.get("subtitulo", "")
	_subtitulo.visible = _subtitulo.text != ""
	_continuar.visible = _dados.get("continuar", "") != ""
	_tentar.visible = _dados.get("tentar_de_novo", "") != ""

	_continuar.pressed.connect(_on_continuar)
	_tentar.pressed.connect(_on_tentar)
	_menu.pressed.connect(func(): Transition.go(MENU_SCENE))

	var musica: String = _dados.get("musica", "")
	if musica != "":
		Audio.play_music(musica)
	else:
		Audio.stop_music()
	_run.call_deferred()


func _run() -> void:
	await get_tree().create_timer(0.8).timeout
	await Dialogue.say(_dados.get("falas", []))
	var tw := create_tween()
	tw.tween_property(_final, "modulate:a", 1.0, 1.2)
	await tw.finished
	for b in [_continuar, _tentar, _menu]:
		if b.visible:
			b.grab_focus()
			break


func _on_continuar() -> void:
	Transition.go(_dados["continuar"], _dados.get("continuar_spawn", ""))


func _on_tentar() -> void:
	Game.reset_autoestima()
	Transition.go(_dados["tentar_de_novo"])
