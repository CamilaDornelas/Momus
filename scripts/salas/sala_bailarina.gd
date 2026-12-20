extends Room
## ÁREA 2 - SALA DA BAILARINA
## Espelhos estranhos, caixa de música, diário. Depois de ler o diário,
## falar com a Bailarina inicia o boss.

const BOSS_SCENE := "res://scenes/salas/boss_bailarina.tscn"
const RODANDO := preload("res://art/personagens/bailarina_rodando.png")
const PARADA := preload("res://art/personagens/bailarina.png")

@onready var bailarina_sprite: Sprite2D = $Objetos/Bailarina/Sprite2D
var _dance: Tween


func _on_room_start() -> void:
	_start_dance()
	if Game.has_flag("entrou_sala_bailarina"):
		return
	Game.set_flag("entrou_sala_bailarina")
	await Dialogue.say([
		"(Espelhos por todos os lados. Uma música de caixinha toca em algum lugar.)",
		"(No centro da sala, uma menina dança. Sem parar.)",
		"Sara: ...Oi?",
	])
	Game.set_objective("Investigar a sala da Bailarina.")


## A Bailarina gira usando os 4 quadros de bailarina_rodando.png (50x48 cada).
func _start_dance() -> void:
	bailarina_sprite.texture = RODANDO
	bailarina_sprite.hframes = 4
	_dance = create_tween().set_loops()
	for i in 4:
		_dance.tween_callback(bailarina_sprite.set_frame.bind(i))
		_dance.tween_interval(0.16)


func _stop_dance() -> void:
	if _dance:
		_dance.kill()
	bailarina_sprite.texture = PARADA
	bailarina_sprite.hframes = 1
	bailarina_sprite.frame = 0


func _on_event(event_name: String) -> void:
	match event_name:
		"diario":
			Game.set_objective("Falar com a Bailarina.")
		"bailarina":
			_iniciar_boss()


func _iniciar_boss() -> void:
	Game.lock()
	_stop_dance()
	Audio.stop_music(0.5)
	await get_tree().create_timer(0.6).timeout
	await Dialogue.say([
		"(A Bailarina para de girar. Pela primeira vez, ela olha para Sara.)",
		"Bailarina: Você veio dançar comigo?",
		"Sara: Eu li o seu diário. Você não precisa...",
		"Bailarina: Aqui ninguém erra.",
		"Bailarina: Ninguém. Pode. Errar.",
		"Momus: Que maravilha! Um dueto!",
		"Momus: Mostre a todos do que você é capaz, pequena convidada.",
	])
	Game.unlock()
	Transition.go(BOSS_SCENE)
