extends Room
## ÁREA 1 - CORREDOR DE SERVIÇO
## Puzzle: o desenho infantil mostra a ORDEM dos símbolos (estrela, lua, coração, coroa).
## Cada símbolo, espalhado pela sala, tem um número ao lado. A senha da caixa é 3-7-1-5.
## Caixa -> Chave pequena -> Armário -> Sapatilha + Fotografia -> abre a porta da Bailarina.

const SENHA := [3, 7, 1, 5]

@onready var crianca_susto: Sprite2D = $Objetos/CriancaSusto


func _on_room_start() -> void:
	if Game.has_flag("entrou_corredor"):
		return
	Game.set_flag("entrou_corredor")
	await Dialogue.say([
		"Sara: ...Cadê ela?",
		"Sara: Lugar estranho, nem parece o circo.",
		"(Caixas, ferramentas, cartazes velhos. Tudo coberto de poeira.)",
		"(No meio do corredor, uma caixa de ferro com um cadeado de números.)",
	])
	Game.set_objective("Descobrir a senha da caixa trancada.")


func _on_event(event_name: String) -> void:
	match event_name:
		"caixa":
			_abrir_caixa()
		"desenho":
			if not Game.has_flag("caixa_aberta"):
				Game.set_objective("Encontrar os 4 símbolos do desenho pela sala.")
		"armario":
			Game.set_objective("Descobrir onde usar a sapatilha.")


func _abrir_caixa() -> void:
	if Game.has_flag("caixa_aberta"):
		await Dialogue.say(["(A caixa está vazia.)"])
		return
	Game.lock()
	var ok: bool = await ComboLock.open(self, SENHA)
	if not ok:
		Game.unlock()
		return
	Game.set_flag("caixa_aberta")
	Audio.play_sfx("abrir")
	await Dialogue.say(["(Clique. A caixa se abre.)"])
	Game.add_item("Chave pequena")
	Audio.play_sfx("item")
	await Dialogue.say(["(Você pegou: Chave pequena.)"])

	# Susto: uma criança aparece atrás da Sara
	var player := get_player()
	crianca_susto.global_position = player.global_position + Vector2(0, 30)
	crianca_susto.show()
	Audio.play_sfx("susto")
	await Dialogue.say(["???: Você também acha que está ruim?"])
	await Transition.fade_out(0.1)
	crianca_susto.hide()
	await Transition.fade_in(0.3)
	await Dialogue.say([
		"(Quando Sara se vira, não há ninguém ali.)",
		"Sara: ...Uma chave. Mas ela é pequena demais para uma porta.",
	])
	Game.set_objective("Descobrir o que a chave pequena abre.")
	Game.unlock()
