extends Control
## BOSS 1 - A BAILARINA (dança de setas)
## A Bailarina mostra uma sequência de passos; o jogador repete com as setas / WASD.
## Fases:
##   Rodadas 1-2: sequência simples, cada vez maior.
##   Rodadas 3-4: espelhos criam cópias. Só o espelho que BRILHA primeiro é o verdadeiro.
##   Rodadas 4-5: Momus provoca durante a vez do jogador.
## Cada erro (ou tempo esgotado) tira AUTOESTIMA. Se zerar -> final ruim.
## Vencer as 5 rodadas -> vitória.
##
## Para deixar mais fácil/difícil, mexa em ROUNDS, ERROR_DAMAGE e TIME_PER_STEP.

const VICTORY_SCENE := "res://scenes/historia/vitoria.tscn"
const DEFEAT_SCENE := "res://scenes/historia/final_ruim.tscn"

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

var _stage: Control
var _bailarina: TextureRect
var _big_arrow: TextureRect
var _mirrors: Array[Panel] = []
var _mirror_arrows: Array[TextureRect] = []
var _mirror_dancers: Array[TextureRect] = []
var _slots: HBoxContainer
var _status: Label
var _timer_bar: ColorRect
var _timer_fill: ColorRect
var _taunt: Label
var _flash: ColorRect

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
	_build()
	Hud.show_hud(true)
	Hud.show_autoestima(true)
	Atmosfera.set_enabled(true)
	Game.set_objective("Repita os passos da Bailarina.")
	Audio.play_music("bailarina")
	_start.call_deferred()


# ---------------------------------------------------------------- montagem da tela
func _build() -> void:
	var bg := TextureRect.new()
	bg.texture = load("res://art/fundos/boss.png")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_stage = Control.new()
	_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_stage)


	# Bailarina no centro
	_bailarina = TextureRect.new()
	_bailarina.texture = _bailarina_tex
	_bailarina.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bailarina.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_bailarina.size = Vector2(150, 144)
	_bailarina.position = Vector2(245, 56)
	_bailarina.pivot_offset = Vector2(75, 144)
	_stage.add_child(_bailarina)

	_big_arrow = TextureRect.new()
	_big_arrow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_big_arrow.size = Vector2(56, 56)
	_big_arrow.position = Vector2(392, 100)
	_big_arrow.hide()
	_stage.add_child(_big_arrow)

	# 3 espelhos (fases com cópias)
	for m in 3:
		var p := Panel.new()
		p.position = Vector2(70 + m * 180, 52)
		p.size = Vector2(140, 150)
		p.add_theme_stylebox_override("panel", _mirror_style(Color(0.55, 0.45, 0.3)))
		p.hide()
		_stage.add_child(p)
		_mirrors.append(p)
		var d := TextureRect.new()
		d.texture = _bailarina_tex
		d.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		d.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		d.size = Vector2(64, 96)
		d.position = Vector2(8, 40)
		d.modulate = Color(0.8, 0.85, 1.0, 0.85)
		p.add_child(d)
		_mirror_dancers.append(d)
		var a := TextureRect.new()
		a.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		a.size = Vector2(44, 44)
		a.position = Vector2(84, 62)
		p.add_child(a)
		_mirror_arrows.append(a)

	_status = Label.new()
	_status.position = Vector2(0, 212)
	_status.size = Vector2(640, 20)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.add_theme_font_size_override("font_size", 14)
	_status.add_theme_color_override("font_color", Color(0.95, 0.85, 0.6))
	add_child(_status)

	_slots = HBoxContainer.new()
	_slots.position = Vector2(0, 238)
	_slots.size = Vector2(640, 32)
	_slots.alignment = BoxContainer.ALIGNMENT_CENTER
	_slots.add_theme_constant_override("separation", 6)
	add_child(_slots)

	# barra de tempo (fundo + preenchimento)
	_timer_bar = ColorRect.new()
	_timer_bar.color = Color(0.2, 0.15, 0.1)
	_timer_bar.position = Vector2(170, 280)
	_timer_bar.size = Vector2(300, 5)
	_timer_bar.hide()
	add_child(_timer_bar)
	_timer_fill = ColorRect.new()
	_timer_fill.color = Color(0.9, 0.75, 0.4)
	_timer_fill.size = Vector2(300, 5)
	_timer_bar.add_child(_timer_fill)

	var help := Label.new()
	help.text = "Repita os passos com as SETAS ou W A S D"
	help.position = Vector2(0, 340)
	help.size = Vector2(640, 16)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_font_size_override("font_size", 9)
	help.add_theme_color_override("font_color", Color(0.6, 0.55, 0.5))
	add_child(help)

	_taunt = Label.new()
	_taunt.add_theme_font_size_override("font_size", 16)
	_taunt.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
	_taunt.modulate.a = 0.0
	add_child(_taunt)

	_flash = ColorRect.new()
	_flash.color = Color(0.8, 0.0, 0.1, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_flash)


func _mirror_style(border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.16, 0.17, 0.22)
	sb.border_color = border
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(40)
	return sb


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
			"(Os espelhos se acendem. Três Bailarinas aparecem.)",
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
		var real := randi() % 3
		var seqs := []
		for m in 3:
			seqs.append(seq if m == real else _random_seq(n))
		for m in 3:
			_mirror_arrows[m].texture = null
			_mirrors[m].add_theme_stylebox_override("panel", _mirror_style(Color(0.55, 0.45, 0.3)))
		# o espelho verdadeiro brilha primeiro
		Audio.play_sfx("brilho")
		_mirrors[real].add_theme_stylebox_override("panel", _mirror_style(Color(1.0, 0.95, 0.6)))
		await _wait(0.45)
		_mirrors[real].add_theme_stylebox_override("panel", _mirror_style(Color(0.55, 0.45, 0.3)))
		await _wait(0.35)
		for k in n:
			for m in 3:
				_mirror_arrows[m].texture = _arrow_tex[seqs[m][k]]
				_pop(_mirror_dancers[m])
			Audio.play_sfx("nota_%d" % seq[k])
			await _wait(show_time)
			for m in 3:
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
		_timer_fill.size.x = 300.0 * clampf(1.0 - t / limit, 0.0, 1.0)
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
		slot.custom_minimum_size = Vector2(30, 30)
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
	_taunt.position = Vector2(randf_range(20, 380), randf_range(40, 180))
	_taunt.modulate.a = 1.0
	Audio.play_sfx("risadas", randf_range(0.9, 1.2), -10.0)
	var tw := create_tween()
	tw.tween_interval(0.8)
	tw.tween_property(_taunt, "modulate:a", 0.0, 0.5)


func _fail(msg: String) -> void:
	_timer_bar.hide()
	Audio.duck_music(false)
	_status.text = msg
	Audio.play_sfx("erro")
	Audio.play_sfx("risadas", 1.0, -4.0)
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
	Transition.go(VICTORY_SCENE)


func _lose() -> void:
	Audio.stop_music(0.5)
	_status.text = ""
	Game.unlock()
	Transition.go(DEFEAT_SCENE)
