extends Room
## PRAÇA CENTRAL - PRÓLOGO
## 1. Sara entra no circo.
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
	await Dialogue.say([
		"(Voltando para casa, Sara vê luzes onde antes existia só um terreno vazio.)",
		"(Um circo enorme. Sem cartazes. Sem anúncios. Ainda assim, completamente montado.)",
		"(Uma música toca lá dentro. Por curiosidade, ela entra.)",
		"Sara: Quando esse circo chegou aqui?",
	])
	Game.set_objective("Explore o circo.")


func _on_event(event_name: String) -> void:
	match event_name:
		"momus_palco":
			_cena_momus()
		"portao":
			_cena_portao()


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
		"(Um homem vestido de mestre de cerimônias surge no palco.)",
		"(Ele olha para o público. Depois olha diretamente para Sara.)",
		"(E sorri.)",
		"Momus: Ah...",
		"Momus: Temos uma nova convidada.",
	])
	Audio.play_sfx("aplausos")
	await Dialogue.say([
		"(O público aplaude. Mas não há ninguém na plateia.)",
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
	Audio.play_sfx("susto")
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
	Audio.play_sfx("abrir")
	await Dialogue.say(["(No canto direito da praça, algo faz clique.)"])
	Game.set_objective("Encontrar outra saída.")
	Game.unlock()


## Pinta parede por cima da saída (tiles com colisão), fechando a passagem de baixo.
func _fechar_saida() -> void:
	var bordas: TileMapLayer = $Bordas
	for x in range(17, 23):
		bordas.set_cell(Vector2i(x, 21), 0, Vector2i(2, 0))
		bordas.set_cell(Vector2i(x, 22), 0, Vector2i(3, 0))
	if has_node("Sombras"):
		for x in range(17, 23):
			$Sombras.set_cell(Vector2i(x, 20), 0, Vector2i(3, 1))
