extends CanvasLayer
## CUTSCENE DA FECHADURA (usada no salão, quando a passagem destranca)
## Feita com 2 imagens, sem vídeo:
##   1. Sara olhando pela fechadura (a câmera se aproxima bem devagar)
##   2. A imagem escurece
##   3. A visão do outro lado: a criança sentada no chão (a luz treme)
## As falas ficam no salao.gd, entre as etapas.
##
## Para trocar as imagens: substitua os arquivos em art/cutscenes/ (mesmo nome).
## FOCO = o ponto da imagem (em pixels) para onde a câmera vai.

const TELA := Vector2(640, 360)
const CENTRO_VISTA := Vector2(640, 360) ## centro do buraco na imagem da visão

@onready var preto: ColorRect = $Preto
@onready var sara: Sprite2D = $Sara
@onready var vista: Sprite2D = $Vista

var _tremer: Sprite2D = null ## a imagem que está com a luz tremendo
var _brilho := 1.0
var _tempo := 0.0


func _ready() -> void:
	sara.hide()
	vista.hide()
	preto.modulate.a = 0.0


func _process(delta: float) -> void:
	if _tremer == null:
		return
	_tempo += delta
	if _tempo > 0.07:
		_tempo = 0.0
		_brilho = clampf(_brilho + randf_range(-0.04, 0.04), 0.94, 1.1)
	_tremer.modulate = Color(_brilho, _brilho * 0.97, _brilho * 0.93, _tremer.modulate.a)


## Etapa 1: escurece o salão e mostra a Sara na fechadura, com a câmera chegando perto.
func mostrar_sara() -> void:
	var tw := create_tween()
	tw.tween_property(preto, "modulate:a", 1.0, 0.6)
	await tw.finished
	sara.show()
	sara.modulate.a = 0.0
	_tremer = sara
	var inicio := _escala_tela(sara)
	_ver(sara, Vector2(640, 357), inicio)
	var fade := create_tween()
	fade.tween_property(sara, "modulate:a", 1.0, 0.8)
	# câmera chega bem devagar (continua enquanto as falas aparecem)
	var cam := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	cam.tween_method(func(t: float): _ver(sara, Vector2(640, 357).lerp(Vector2(470, 320), t), lerpf(inicio, inicio * 1.08, t)), 0.0, 1.0, 9.0)
	await fade.finished


## Etapa 2: a imagem da Sara escurece (sem zoom).
func escurecer() -> void:
	var tw := create_tween()
	tw.tween_property(sara, "modulate:a", 0.0, 0.8)
	await tw.finished
	sara.hide()
	await get_tree().create_timer(0.3).timeout


## Etapa 3: a visão do outro lado da fechadura aparece aos poucos.
func mostrar_vista() -> void:
	vista.show()
	vista.modulate.a = 0.0
	_tremer = vista
	_ver(vista, CENTRO_VISTA, _escala_tela(vista))
	var fade := create_tween()
	fade.tween_property(vista, "modulate:a", 1.0, 1.2)
	await fade.finished


## Fim: a visão some e a tela fica preta (a troca de sala acontece no preto).
func fechar() -> void:
	_tremer = null
	var tw := create_tween()
	tw.tween_property(vista, "modulate:a", 0.0, 0.8)
	await tw.finished


## Escala para a imagem cobrir a tela inteira.
func _escala_tela(s: Sprite2D) -> float:
	var tam := s.texture.get_size()
	return maxf(TELA.x / tam.x, TELA.y / tam.y)


## Posiciona a "câmera": o ponto 'foco' da imagem vai para o centro da tela,
## sem deixar aparecer borda vazia.
func _ver(s: Sprite2D, foco: Vector2, escala: float) -> void:
	s.scale = Vector2(escala, escala)
	var tam := s.texture.get_size() * escala
	var pos := TELA / 2 - foco * escala
	pos.x = clampf(pos.x, TELA.x - tam.x, 0.0)
	pos.y = clampf(pos.y, TELA.y - tam.y, 0.0)
	s.position = pos
