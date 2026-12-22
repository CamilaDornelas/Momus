extends TelaHistoria
## GAME OVER (serve para qualquer fase)
## Cutscene com 5 imagens (art/cutscenes/game_over_1 a 5) e as falas de cada uma.
## Depois aparece o título. "Tentar de novo" volta para a fase onde a Sara perdeu
## (guardada em Game.tentar_de_novo pela própria fase).

const FOTOS := [
	preload("res://art/cutscenes/game_over_1.png"), # Sara no palco, Momus no escuro
	preload("res://art/cutscenes/game_over_2.png"), # Sara sorrindo
	preload("res://art/cutscenes/game_over_3.png"), # a mão do Momus
	preload("res://art/cutscenes/game_over_4.png"), # ela aceita
	preload("res://art/cutscenes/game_over_5.png"), # Sara com roupa de circo
]

@onready var foto: TextureRect = $Foto


func _ready() -> void:
	musica = "momus"
	var tentar: Button = $Final/TentarDeNovo
	tentar.visible = Game.tentar_de_novo != ""
	tentar.pressed.connect(_on_tentar)
	foto.modulate.a = 0.0
	super._ready()


func _cena() -> void:
	await _mostrar(0)
	await falar([
		"Momus: Viu só? Você também erra.",
		"Momus: Todo mundo estava olhando.",
	])
	await _mostrar(1)
	await falar(["(Sara percebe que está sorrindo. Ela não sabe desde quando.)"])
	await _mostrar(2)
	await falar(["(Momus estende a mão.)"])
	await _mostrar(3)
	await falar(["(Ela aceita.)"])

	if pulou:
		return
	# Última imagem: começa quase escura e vai clareando aos poucos.
	await _esconder()
	foto.texture = FOTOS[4]
	foto.modulate = Color(0.05, 0.05, 0.05, 1.0)
	var clarear := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	clarear.tween_property(foto, "modulate", Color.WHITE, 7.0)
	await falar([
		"Momus: O espetáculo vai começar.",
		"(As luzes acendem. Sara agora usa uma roupa de circo.)",
	])
	if pulou:
		return
	if clarear.is_running():
		await clarear.finished
	await get_tree().create_timer(1.0).timeout
	await _esconder()


## Troca para a imagem 'i' (a anterior escurece e a nova aparece).
func _mostrar(i: int) -> void:
	if pulou:
		return
	await _esconder()
	foto.texture = FOTOS[i]
	foto.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(foto, "modulate:a", 1.0, 0.8)
	await tw.finished


func _esconder() -> void:
	if foto.modulate.a <= 0.0 or foto.texture == null:
		return
	var tw := create_tween()
	tw.tween_property(foto, "modulate:a", 0.0, 0.5)
	await tw.finished


## Ao pular: a imagem some na hora.
func _ao_pular() -> void:
	foto.hide()


func _on_tentar() -> void:
	Game.reset_autoestima()
	Transition.go(Game.tentar_de_novo)
