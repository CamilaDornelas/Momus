extends Control
## BOSS 1 - A BAILARINA (dança de setas)
## A Bailarina mostra uma sequência de passos; o jogador repete com as setas / WASD.
## Fases:
##   Rodadas 1-2: sequência simples, cada vez maior.
##   Rodadas 3-4: espelhos criam cópias. Só o espelho que BRILHA primeiro é o verdadeiro.
##   Rodadas 4-5: Momus provoca durante a vez do jogador.
## Cada erro (ou tempo esgotado) tira AUTOESTIMA. Se zerar -> final ruim.
## Vencer as 5 rodadas -> vitória.
## As falas da vitória e do final ruim ficam aqui embaixo, em _win() e _lose().
##
## Para deixar mais fácil/difícil, mexa em ROUNDS, ERROR_DAMAGE e TIME_PER_STEP.

const ROUNDS := [
	{"len": 3, "show": 0.80, "mirror": false, "taunt": false},
	{"len": 4, "show": 0.70, "mirror": false, "taunt": false},
	{"len": 4, "show": 0.70, "mirror": true, "taunt": false},
	{"len": 5, "show": 0.60, "mirror": true, "taunt": true},
	{"len": 6, "show": 0.48, "mirror": false, "taunt": true},
]
const ERROR_DAMAGE := 25
const ROUND_HEAL := 10
const TIME_PER_STEP := 1.1

const ACTIONS := ["move_up", "move_right", "move_down", "move_left"]
const TAUNTS := [
	"Você vai errar.",
	"Todo mundo está olhando.",
	"Você nunca consegue fazer direito.",
	"Olha só... já está tremendo.",
	"Por que você ainda tenta?",
]
const FAIL_LINES := [
	"Momus: Ha! Errou!",
	"Momus: O público adorou esse tropeço.",
	"Momus: Viu? Você é igualzinha a elas.",
	"Bailarina: Não pode errar... não pode errar...",
	"Momus: De novo! Do começo! Ha ha ha!",
]

var _arrow_tex: Array[Texture2D] = []
var _bailarina_tex: Texture2D
var _spin_frames: Array[Texture2D] = []
var _spin_i := 0
var _momus_tex: Texture2D

# Partes da tela: ficam na cena (boss_bailarina.tscn). Para mudar de lugar, arraste no editor.
@onready var _stage: Control = $Palco
@onready var _bailarina: TextureRect = $Palco/Bailarina
@onready var _big_arrow: TextureRect = $Palco/SetaGrande
@onready var _slots: HBoxContainer = $Passos
@onready var _status: Label = $Status
@onready var _timer_bar: ColorRect = $BarraTempo
@onready var _timer_fill: ColorRect = $BarraTempo/Preenchimento
@onready var _taunt: Label = $Provocacao
@onready var _flash: ColorRect = $Flash
var _mirrors: Array[Control] = []
var _mirror_arrows: Array[TextureRect] = []
var _mirror_dancers: Array[TextureRect] = []

signal frame_tick ## emitido a cada quadro (para quando o jogo pausar, o boss pausar junto)

var _pending := -1
var _accepting := false
var _last_delta := 0.0
var current_seq: Array = [] ## sequência certa da rodada atual (útil para testes)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for i in 4:
		_arrow_tex.append(load("res://art/ui/seta_%d.png" % i))
	_bailarina_tex = load("res://art/personagens/bailarina.png")
	var spin: Texture2D = load("res://art/personagens/bailarina_rodando.png")
	for i in 4:
		var at := AtlasTexture.new()
		at.atlas = spin
		at.region = Rect2(i * 50, 0, 50, 48)
		_spin_frames.append(at)
	_momus_tex = load("res://art/personagens/momus.png")
	# espelhos: cada filho de Palco/Espelhos (Espelho1, Espelho2...) tem Moldura, Reflexo e Seta
	for m in $Palco/Espelhos.get_children():
		_mirrors.append(m)
		_mirror_dancers.append(m.get_node("Reflexo"))
		_mirror_arrows.append(m.get_node("Seta"))
		(m.get_node("Seta") as TextureRect).texture = null
	_status.text = ""
	_timer_fill.size.x = _timer_bar.size.x
	Hud.show_hud(true)
	Hud.show_autoestima(true, Vector2(424, 318))
	Atmosfera.set_enabled(true)
	Game.set_objective("Repita os passos da Bailarina.")
	Audio.play_music("bailarina")
	_start.call_deferred()


# ---------------------------------------------------------------- tempo (respeita a pausa)
func _process(delta: float) -> void:
	_last_delta = delta
	frame_tick.emit()


## Espera X segundos usando um Timer filho desta cena:
## para quando o jogo é pausado e some junto se a cena for fechada (ex.: voltar ao menu).
func _wait(seconds: float) -> void:
	var tm := Timer.new()
	tm.one_shot = true
	tm.wait_time = maxf(seconds, 0.01)
	add_child(tm)
	tm.start()
	await tm.timeout
	tm.queue_free()


# ---------------------------------------------------------------- fluxo do boss
func _start() -> void:
	if not Game.has_flag("boss_intro"):
		Game.set_flag("boss_intro")
		await Dialogue.say([
			"Bailarina: Eu mostro os passos. Você repete.",
			"Bailarina: Não pode errar.",
			"(Observe a sequência de setas e repita com as SETAS ou W A S D.)",
			"(Cada erro diminui sua AUTOESTIMA. Não deixe ela acabar.)",
		])
	else:
		await Dialogue.say(["Bailarina: De novo. Do começo."])

	for i in ROUNDS.size():
		var r: Dictionary = ROUNDS[i]
		await _announce(i, r)
		while true:
			var ok: bool = await _play_round(i, r)
			if Game.autoestima <= 0:
				await _lose()
				return
			if ok:
				break
			await Dialogue.say([FAIL_LINES.pick_random()])
		Game.change_autoestima(ROUND_HEAL)
	await _win()


func _announce(i: int, r: Dictionary) -> void:
	var lines: Array = []
	if i == 1:
		lines = ["Bailarina: Mais um passo."]
	elif i == 2:
		lines = [
			"(Os espelhos da sala se acendem. Em cada um, uma Bailarina.)",
			"Bailarina: Só uma de nós é de verdade.",
			"(Observe qual espelho BRILHA primeiro e repita os passos dele.)",
		]
	elif i == 3:
		lines = [
			"(A música acelera.)",
			"Momus: Posso participar? Adoro ver crianças tentando.",
		]
	elif i == 4:
		lines = [
			"(Os espelhos se apagam. Só resta a Bailarina.)",
			"Bailarina: O último. O mais difícil.",
			"Momus: Todo mundo está olhando, Sara.",
		]
	if not lines.is_empty():
		await Dialogue.say(lines)
	var mirror: bool = r["mirror"]
	_bailarina.visible = not mirror
	for p in _mirrors:
		p.visible = mirror
	_status.text = "Rodada %d de %d" % [i + 1, ROUNDS.size()]
	await _wait(0.9)


func _random_seq(n: int) -> Array:
	var s := []
	for k in n:
		s.append(randi() % 4)
	return s


func _play_round(_i: int, r: Dictionary) -> bool:
	var n: int = r["len"]
	var show_time: float = r["show"]
	var seq := _random_seq(n)
	current_seq = seq
	_clear_slots(n)
	_status.text = "Observe..."
	Audio.duck_music(true)
	await _wait(0.5)

	if r["mirror"]:
		var real := randi() % _mirrors.size()
		var seqs := []
		for m in _mirrors.size():
			seqs.append(seq if m == real else _random_seq(n))
		for m in _mirrors.size():
			_mirror_arrows[m].texture = null
			_mirrors[m].get_child(0).modulate = Color.WHITE
		# o espelho verdadeiro brilha primeiro
		Audio.play_sfx("brilho")
		_mirrors[real].get_child(0).modulate = Color(2.2, 1.8, 0.9)
		await _wait(0.45)
		_mirrors[real].get_child(0).modulate = Color.WHITE
		await _wait(0.35)
		for k in n:
			for m in _mirrors.size():
				_mirror_arrows[m].texture = _arrow_tex[seqs[m][k]]
				_pop(_mirror_dancers[m])
			Audio.play_sfx("nota_%d" % seq[k])
			await _wait(show_time)
			for m in _mirrors.size():
				_mirror_arrows[m].texture = null
			await _wait(0.12)
	else:
		for k in n:
			_big_arrow.texture = _arrow_tex[seq[k]]
			_big_arrow.show()
			_bailarina.texture = _spin_frames[_spin_i % 4]
			_spin_i += 1
			_pop(_bailarina)
			Audio.play_sfx("nota_%d" % seq[k])
			await _wait(show_time)
			_big_arrow.hide()
			_bailarina.texture = _bailarina_tex
			await _wait(0.12)

	# vez do jogador
	_status.text = "Sua vez!"
	var limit := TIME_PER_STEP * n + 1.5
	var t := 0.0
	var idx := 0
	var next_taunt := randf_range(0.4, 1.2)
	_pending = -1
	_accepting = true
	_timer_bar.show()
	while idx < n:
		if t >= limit:
			_accepting = false
			await _fail("Tempo esgotado!")
			return false
		if _pending != -1:
			var d := _pending
			_pending = -1
			if d == seq[idx]:
				_fill_slot(idx, d, true)
				Audio.play_sfx("nota_%d" % d)
				idx += 1
			else:
				_fill_slot(idx, d, false)
				_accepting = false
				await _fail("Errou o passo!")
				return false
		if r["taunt"]:
			next_taunt -= _last_delta
			if next_taunt <= 0.0:
				_show_taunt()
				next_taunt = randf_range(1.0, 1.8)
		_timer_fill.size.x = _timer_bar.size.x * clampf(1.0 - t / limit, 0.0, 1.0)
		await frame_tick
		t += _last_delta
	_accepting = false
	_timer_bar.hide()
	Audio.duck_music(false)
	Audio.play_sfx("acerto")
	_status.text = "Perfeito!"
	await _wait(0.9)
	return true


func _unhandled_input(event: InputEvent) -> void:
	if not _accepting:
		return
	for i in 4:
		if event.is_action_pressed(ACTIONS[i]):
			_pending = i
			get_viewport().set_input_as_handled()
			return


# ---------------------------------------------------------------- efeitos
func _clear_slots(n: int) -> void:
	for c in _slots.get_children():
		c.queue_free()
	for k in n:
		var slot := TextureRect.new()
		slot.custom_minimum_size = Vector2(24, 24)
		slot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		slot.modulate = Color(1, 1, 1, 0.15)
		_slots.add_child(slot)


func _fill_slot(idx: int, dir: int, correct: bool) -> void:
	var slot := _slots.get_child(idx) as TextureRect
	slot.texture = _arrow_tex[dir]
	slot.modulate = Color(0.6, 1.0, 0.6) if correct else Color(1.0, 0.3, 0.3)


func _pop(node: Control) -> void:
	node.pivot_offset = node.size * Vector2(0.5, 1.0)
	var tw := create_tween()
	tw.tween_property(node, "scale", Vector2(1.08, 0.94), 0.07)
	tw.tween_property(node, "scale", Vector2.ONE, 0.12)


func _show_taunt() -> void:
	_taunt.text = "Momus: " + TAUNTS.pick_random()
	# só nas laterais, para não cobrir a Bailarina nem as setas
	var w := _taunt.get_minimum_size().x
	var lado_esq := randf() < 0.5
	var x := randf_range(12, 40) if lado_esq else 640.0 - w - randf_range(12, 40)
	_taunt.position = Vector2(x, randf_range(130, 200))
	_taunt.modulate.a = 1.0
	Audio.play_sfx(_risada(), randf_range(0.95, 1.05), -10.0)
	var tw := create_tween()
	tw.tween_interval(0.8)
	tw.tween_property(_taunt, "modulate:a", 0.0, 0.5)


func _fail(msg: String) -> void:
	_timer_bar.hide()
	Audio.duck_music(false)
	_status.text = msg
	Audio.play_sfx("erro")
	Audio.play_sfx(_risada(), 1.0, -2.0)
	Game.change_autoestima(-ERROR_DAMAGE)
	_flash.color.a = 0.45
	var tw := create_tween()
	tw.tween_property(_flash, "color:a", 0.0, 0.5)
	var shake := create_tween()
	for k in 6:
		shake.tween_property(_stage, "position", Vector2(randf_range(-5, 5), randf_range(-4, 4)), 0.04)
	shake.tween_property(_stage, "position", Vector2.ZERO, 0.04)
	await _wait(1.0)


func _win() -> void:
	Audio.stop_music(1.0)
	_status.text = ""
	await Dialogue.say(["(A última nota ecoa pela sala.)", "(A Bailarina para.)"])
	Game.unlock()
	Game.mostrar_tela_final({
		"falas": [
			"(A música para.)",
			"(A Bailarina para de dançar. Pela primeira vez, ela não está sorrindo.)",
			"Bailarina: ...Eu errei um passo. Na frente de todo mundo.",
			"Bailarina: Ele disse que aqui ninguém erra. Que se eu continuasse sorrindo, ia parar de doer.",
			"Bailarina: Mas não parou.",
			"Sara: Você pode parar agora. Tá tudo bem errar.",
			"(A Bailarina chora. É a primeira emoção de verdade que Sara vê neste lugar.)",
			"Bailarina: ...Tem outras crianças. Ele guarda as coisas delas no corredor dos quadros.",
			"Bailarina: E cuidado com as gêmeas. Elas não lembram qual delas é qual.",
			"(Em algum lugar do circo, Momus está rindo.)",
		],
		"titulo": "FIM DA DEMO",
		"subtitulo": "A Bailarina está livre. Mas o circo ainda tem muitas crianças... e Momus está só começando.",
		"musica": "menu",
		# Quando existir a próxima fase, troque o fim da demo por:
		# "continuar": "res://scenes/salas/PROXIMA_SALA.tscn", "continuar_spawn": "inicio",
	})


func _lose() -> void:
	Audio.stop_music(0.5)
	_status.text = ""
	Game.unlock()
	Game.mostrar_tela_final({
		"falas": [
			"(Os passos se misturam. As risadas ficam cada vez mais altas.)",
			"Momus: Viu só? Você também erra.",
			"Momus: Todo mundo estava olhando.",
			"(Sara percebe que está sorrindo. Ela não sabe desde quando.)",
			"(Momus estende a mão.)",
			"(Ela aceita.)",
			"Momus: O espetáculo vai começar.",
			"(As luzes acendem. Sara agora usa uma roupa de circo.)",
		],
		"titulo": "FINAL RUIM",
		"subtitulo": "Sara agora faz parte do circo.",
		"cor_titulo": Color(0.85, 0.2, 0.25),
		"musica": "momus",
		"tentar_de_novo": scene_file_path, # volta para o começo deste boss
	})


## Sorteia uma das risadas do Momus (audio/sfx/risada_1 a risada_4).
func _risada() -> String:
	return "risada_%d" % randi_range(1, 4)
