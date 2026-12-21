extends Room
## LADO DE FORA - COMEÇO DO JOGO
## 1. Sara está voltando para casa, de noite.
## 2. Ao se aproximar, a câmera sobe e mostra o circo inteiro e a placa MOMUS.
## 3. Ela entra no fim da fila: a fila anda, as pessoas somem pela entrada,
##    a Sara caminha até a porta e entra -> Salão (dentro do circo).
## A câmera segue a Sara porque a sala é mais alta que a tela.

@onready var camera: Camera2D = $Camera
var _seguindo := true


func _process(_delta: float) -> void:
	if _seguindo:
		var p := get_player()
		if p:
			camera.global_position = p.global_position + Vector2(0, -20)


func _on_room_start() -> void:
	camera.global_position = get_player().global_position + Vector2(0, -20)
	camera.reset_smoothing()
	if Game.has_flag("chegou_circo"):
		return
	Game.set_flag("chegou_circo")
	# Cutscene do início: imagens em scenes/cutscenes/inicio.tscn
	Game.lock()
	var cena: Node = load("res://scenes/cutscenes/inicio.tscn").instantiate()
	add_child(cena)
	await cena.mostrar_rua()
	await Dialogue.say(["(Uma noite como outra qualquer. Sara está voltando para casa.)"])
	await cena.mostrar_circo()
	await Dialogue.say(["(Mas, no terreno vazio do fim da rua, alguma coisa mudou.)"])
	await cena.fechar()
	Game.unlock()
	await Dialogue.say(["Sara: ...Música? A essa hora?"])
	Game.set_objective("Ver de onde vem a música.")


func _on_event(event_name: String) -> void:
	match event_name:
		"ver_circo":
			_cena_circo()
		"entrar_fila":
			_cena_fila()


## A câmera sobe devagar e mostra o circo inteiro.
func _cena_circo() -> void:
	Game.lock()
	Game.set_flag("viu_circo")
	_seguindo = false
	var volta := camera.global_position
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(camera, "global_position", Vector2(320, 180), 2.5)
	await tw.finished
	await Dialogue.say([
		"(Um circo enorme.)",
		"(Ela não sabe quando ele chegou. Não houve anúncios. Não existem cartazes.)",
		"(Ainda assim, está completamente montado. As luzes acesas. A música tocando.)",
		"(Em cima da entrada, uma placa enorme:)",
		"(MOMUS)",
	])
	var tw2 := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw2.tween_property(camera, "global_position", volta, 1.5)
	await tw2.finished
	_seguindo = true
	await Dialogue.say(["(Tem uma fila entrando. Ninguém fala nada.)"])
	Game.set_objective("Entrar na fila.")
	Game.unlock()


## A fila anda: cada pessoa vai até a entrada e some. Depois a Sara vai até a porta.
func _cena_fila() -> void:
	var escolha: int = await Dialogue.ask("(Entrar na fila?)", ["Sim", "Ainda não"])
	if escolha != 0:
		return # "Ainda não": Sara pode continuar explorando
	Game.lock()
	await Dialogue.say(["(Sara entra no fim da fila.)"])
	var entrada := Vector2(322, 340)
	var fila := ["Pessoa1", "Pessoa2", "Pessoa3", "Pessoa4", "FimDaFila"]
	var ultimo: Tween
	for nome in fila:
		var pessoa := get_node("Objetos/" + nome) as Node2D
		var tempo := maxf(0.4, (pessoa.position.y - entrada.y) / 30.0)
		ultimo = create_tween()
		ultimo.tween_property(pessoa, "position", entrada, tempo)
		ultimo.tween_property(pessoa, "modulate:a", 0.0, 0.4)
		ultimo.tween_callback(pessoa.hide)
		ultimo.tween_callback(pessoa.set_position.bind(Vector2(-200, -200))) # tira do caminho
		await get_tree().create_timer(0.7).timeout
	await ultimo.finished
	await _andar_ate(Vector2(entrada.x, get_player().global_position.y))
	await _andar_ate(entrada + Vector2(0, 6))
	await get_tree().create_timer(0.4).timeout
	await Dialogue.say(["(A entrada está escura. A música vem lá de dentro.)", "(Por curiosidade, ela entra.)"])
	Game.unlock()
	Transition.go("res://scenes/salas/salao.tscn", "inicio")


## Faz a Sara andar sozinha até um ponto (com animação de caminhada).
func _andar_ate(alvo: Vector2) -> void:
	var p := get_player()
	var limite := 6.0
	while p.global_position.distance_to(alvo) > 2.0 and limite > 0.0:
		p.auto_dir = (alvo - p.global_position).normalized()
		await get_tree().physics_frame
		limite -= get_physics_process_delta_time()
	p.auto_dir = Vector2.ZERO
