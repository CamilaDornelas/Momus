extends CharacterBody2D
## SARA (a protagonista)
## Anda em 4 direções e interage com o que estiver perto.
##
## SPRITESHEET (art/personagens/sara.png) - 4 colunas x 4 linhas, cada quadro 32x48:
##   linha 0 = andando para BAIXO
##   linha 1 = andando para a ESQUERDA
##   linha 2 = andando para a DIREITA
##   linha 3 = andando para CIMA
##   coluna 0 = parada; colunas 0 a 3 = ciclo de caminhada
## Desenhe no Aseprite nesse formato e substitua o arquivo. Pronto.

const SPEED := 85.0
const WALK_FPS := 7.0
const STEP_INTERVAL := 0.32

var facing := Vector2.DOWN
var auto_dir := Vector2.ZERO ## Usado em cenas: faz a Sara andar sozinha (com o jogo travado)
var nearby: Array[Node] = []
var _anim_time := 0.0
var _step_time := 0.0
var _show_prompt := false

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group("player")
	_update_sprite(false)


func _physics_process(delta: float) -> void:
	var dir := Vector2.ZERO
	if not Game.is_locked():
		dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	elif auto_dir != Vector2.ZERO:
		dir = auto_dir
	var moving := dir.length() > 0.1
	if moving:
		if absf(dir.x) > absf(dir.y):
			facing = Vector2(signf(dir.x), 0)
		else:
			facing = Vector2(0, signf(dir.y))
	velocity = dir.limit_length(1.0) * SPEED
	move_and_slide()

	if moving:
		_anim_time += delta
		_step_time += delta
		if _step_time >= STEP_INTERVAL:
			_step_time = 0.0
			Audio.play_sfx("passo", randf_range(0.85, 1.15), -12.0)
	else:
		_anim_time = 0.0
		_step_time = STEP_INTERVAL * 0.6
	_update_sprite(moving)

	var prompt := not Game.is_locked() and _best_target() != null
	if prompt != _show_prompt:
		_show_prompt = prompt
		queue_redraw()


func _update_sprite(moving: bool) -> void:
	var row := 0
	if facing == Vector2.LEFT:
		row = 1
	elif facing == Vector2.RIGHT:
		row = 2
	elif facing == Vector2.UP:
		row = 3
	var col := 0
	if moving:
		col = int(_anim_time * WALK_FPS) % sprite.hframes
	sprite.frame_coords = Vector2i(col, row)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not Game.is_locked():
		var target := _best_target()
		if target:
			get_viewport().set_input_as_handled()
			olhar_para(target.global_position)
			target.interact()


## Vira a Sara para um ponto (usado ao interagir e quando alguém fala com ela).
func olhar_para(ponto: Vector2) -> void:
	var d := ponto - global_position
	if d.length() < 2.0:
		return
	if absf(d.x) > absf(d.y):
		facing = Vector2(signf(d.x), 0)
	else:
		facing = Vector2(0, signf(d.y))


## Escolhe o objeto mais perto, dando preferência ao que está na frente da Sara.
func _best_target() -> Node:
	var best: Node = null
	var best_score := INF
	for n in nearby:
		if not is_instance_valid(n) or not n.is_active() or n.auto_enter:
			continue
		var to: Vector2 = n.global_position - global_position
		var score := to.length()
		if to.length() > 1.0 and to.normalized().dot(facing) < -0.3:
			score += 1000.0
		if score < best_score:
			best_score = score
			best = n
	return best


## Sombra no chão + balãozinho "E" em cima da cabeça quando dá para interagir.
func _draw() -> void:
	draw_set_transform(Vector2(0, -1), 0.0, Vector2(1.0, 0.32))
	draw_circle(Vector2.ZERO, 8.0, Color(0.02, 0.0, 0.01, 0.45))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if not _show_prompt:
		return
	var r := Rect2(-6, -62, 12, 11)
	draw_rect(r, Color(0.08, 0.03, 0.04, 0.9))
	draw_rect(r, Color(0.9, 0.75, 0.45), false, 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(-6, -53.5), "E", HORIZONTAL_ALIGNMENT_CENTER, 12, 9, Color(0.95, 0.9, 0.8))
