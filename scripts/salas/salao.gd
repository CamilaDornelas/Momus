extends Room
## SALÃO CENTRAL - PRÓLOGO
## 1. Sara entra no circo (vindo do Lado de fora).
## 2. Ao chegar perto do palco, Momus aparece ("Temos uma nova convidada").
## 3. Ela tenta sair: o portão virou parede.
## 4. A passagem escondida no canto direito (que estava trancada) destranca -> Corredor.

@onready var momus: Sprite2D = $Objetos/Momus
@onready var luz: CanvasModulate = $Luz
@onready var luz_base: Color = $Luz.color


func _on_room_start() -> void:
	if Game.has_flag("saida_sumiu"):
		_fechar_saida()
	if Game.has_flag("prologo"):
		return
	Game.set_flag("prologo")
	get_player().facing = Vector2.UP
	await Dialogue.say([
		"(Lá dentro, a música fica mais alta.)",
		"(Sara olha em volta. As pessoas da fila não estão em lugar nenhum.)",
		"Sara: ...Cadê todo mundo?",
	])
	Game.set_objective("Explore o circo.")


func _on_event(event_name: String) -> void:
	match event_name:
		"momus_palco":
			_cena_momus()
		"portao":
			_cena_portao()
		"passagem":
			_cena_passagem()


func _cena_momus() -> void:
	Game.lock()
	Audio.stop_music(1.0)
	var tw := create_tween()
	tw.tween_property(luz, "color", Color(0.16, 0.1, 0.14), 1.2)
	await tw.finished
	await Dialogue.say(["(As luzes se apagam. Uma música começa.)"])
	Audio.play_music("momus")
	momus.modulate.a = 0.0
	momus.show()
	$Luzes/Lamparina2.base_energy = 1.6 # holofote no palco
	var tw2 := create_tween()
	tw2.tween_property(momus, "modulate:a", 1.0, 1.0)
	await tw2.finished
	await Dialogue.say([
		"(Um homem vestido de palhaço surge no palco.)",
		"(Ele olha para os lados como se tivesse alguém ali. Depois olha diretamente para Sara.)",
		"(E sorri.)",
		"Momus: Ah...",
		"Momus: Temos uma nova convidada.",
	])
	Audio.play_sfx("aplausos")
	await Dialogue.say([
		"(Aplausos. Mas não há ninguém na plateia.)",
		"Momus: Seja bem-vinda.",
	])
	var tw3 := create_tween()
	tw3.tween_property(momus, "modulate:a", 0.0, 0.6)
	tw3.parallel().tween_property(luz, "color", luz_base, 1.5)
	await tw3.finished
	momus.hide()
	$Luzes/Lamparina2.base_energy = 0.7
	await Dialogue.say(["Sara: Isso não teve graça nenhuma. Eu vou embora."])
	Game.set_flag("viu_momus")
	Game.set_objective("Sair do circo pelo portão de entrada.")
	Audio.play_music("circo")
	Game.unlock()


func _cena_portao() -> void:
	Game.lock()
	Audio.play_sfx("portao_parede")
	await Transition.fade_out(0.15)
	Game.set_flag("saida_sumiu")
	_fechar_saida()
	await get_tree().create_timer(0.6).timeout
	await Transition.fade_in(0.6)
	await Dialogue.say([
		"Sara: O quê...?",
		"(Onde deveria existir a saída, existe apenas uma parede.)",
		"Sara: Não... Não, não, não. Tem que ter outro jeito de sair.",
	])
	await get_tree().create_timer(0.4).timeout
	Audio.play_sfx("destrancar")
	await Dialogue.say(["(No canto direito do salão, algo faz clique.)"])
	Game.set_objective("Encontrar outra saída.")
	Game.unlock()


## A passagem escondida destranca: Sara olha pela fechadura e vê uma criança.
## As imagens e os movimentos de câmera ficam em scenes/cutscenes/fechadura.tscn.
func _cena_passagem() -> void:
	Game.lock()
	Audio.play_sfx("destrancar")
	Audio.duck_music(true)
	var cena: Node = load("res://scenes/cutscenes/fechadura.tscn").instantiate()
	add_child(cena)
	await cena.mostrar_sara()
	await Dialogue.say([
		"(A passagem agora está destrancada.)",
		"(Sara se abaixa e olha pelo buraco da fechadura.)",
	])
	await cena.escurecer()
	await cena.mostrar_vista()
	await Dialogue.say([
		"(Lá dentro, uma criança está sentada no chão.)",
		"Criança: Você também veio brincar?",
		"Sara: Qual é o seu nome?",
		"(Silêncio. A criança continua sorrindo.)",
		"(Atrás dela, um corredor que leva a outra sala do circo.)",
	])
	await cena.fechar()
	Audio.duck_music(false)
	Game.set_flag("passagem_aberta")
	Game.unlock()
	Transition.go("res://scenes/salas/corredor.tscn", "do_salao")


## Pinta parede por cima da saída (tiles com colisão), fechando a passagem de baixo.
func _fechar_saida() -> void:
	var bordas: TileMapLayer = $Bordas
	for x in range(17, 23):
		bordas.set_cell(Vector2i(x, 21), 0, Vector2i(2, 0))
		bordas.set_cell(Vector2i(x, 22), 0, Vector2i(3, 0))
	if has_node("Sombras"):
		for x in range(17, 23):
			$Sombras.set_cell(Vector2i(x, 20), 0, Vector2i(3, 1))
