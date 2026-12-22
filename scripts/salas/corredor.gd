extends Room
## ÁREA 1 - CORREDOR DE SERVIÇO
## Puzzle: o desenho infantil mostra a ORDEM dos símbolos (estrela, lua, coração, coroa).
## Cada símbolo, espalhado pela sala, tem um número ao lado. A senha da caixa é 3-7-1-5.
## Caixa -> Chave pequena -> Armário -> Sapatilha -> abre a porta da Bailarina.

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
	Audio.play_sfx("destrancar")
	await Dialogue.say(["(Clique. A caixa se abre.)"])
	Game.add_item("Chave pequena")
	Audio.play_sfx("pegar_item")
	await Dialogue.say(["(Você pegou: Chave pequena.)"])

	# Susto: uma criança aparece atrás da Sara, sussurra, e some quando ela se vira
	var player := get_player()
	player.facing = Vector2.UP # Sara olhando para a caixa
	crianca_susto.global_position = player.global_position + Vector2(0, 36)
	crianca_susto.show()
	await get_tree().create_timer(0.8).timeout
	await Dialogue.say(["???: Você também acha que está ruim?"])
	player.facing = Vector2.DOWN # Sara se vira
	await _jumpscare()
	crianca_susto.hide()
	await Transition.fade_in(0.5)
	await Dialogue.say([
		"(Quando Sara se vira, não há ninguém ali.)",
		"Sara: ...Uma chave. Mas ela é pequena demais para uma porta.",
	])
	Game.set_objective("Descobrir o que a chave pequena abre.")
	Game.unlock()


## O rosto da criança aparece grande na tela por um instante, com som, tela vermelha
## e tremida, e tudo fica preto. Usa o próprio sprite da criança (só a cabeça).
func _jumpscare() -> void:
	Audio.play_sfx("grito_crianca")
	var camada := CanvasLayer.new()
	camada.layer = 40
	add_child(camada)
	var vermelho := ColorRect.new()
	vermelho.color = Color(0.45, 0.0, 0.02, 0.55)
	vermelho.set_anchors_preset(Control.PRESET_FULL_RECT)
	camada.add_child(vermelho)
	var cabeca := AtlasTexture.new()
	cabeca.atlas = crianca_susto.texture
	cabeca.region = Rect2(4, 0, 24, 24)
	var rosto := TextureRect.new()
	rosto.texture = cabeca
	rosto.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rosto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rosto.stretch_mode = TextureRect.STRETCH_SCALE
	rosto.size = Vector2(312, 312)
	rosto.modulate = Color(1.0, 0.8, 0.8)
	camada.add_child(rosto)
	var centro := Vector2(164, 30)
	for i in 10:
		rosto.position = centro + Vector2(randf_range(-7, 7), randf_range(-5, 5))
		await get_tree().create_timer(0.035).timeout
	await Transition.fade_out(0.06)
	camada.queue_free()
