extends CanvasLayer
## CUTSCENE DO INÍCIO (usada no lado de fora, quando o jogo começa)
##   1. Sara voltando para casa pela rua (inicio_rua.png)
##   2. De costas, ela vê o circo no fim da rua (inicio_circo.png)
## As falas ficam no lado_de_fora.gd, entre as etapas.
## Para trocar as imagens: substitua os arquivos em art/cutscenes/ (mesmo nome).

const TELA := Vector2(640, 360)

@onready var preto: ColorRect = $Preto
@onready var rua: Sprite2D = $Rua
@onready var circo: Sprite2D = $Circo

var _tremer: Sprite2D = null ## a imagem que está com a luz tremendo
var _brilho := 1.0
var _tempo := 0.0


func _ready() -> void:
	rua.hide()
	circo.hide()
	preto.modulate.a = 1.0 # começa preto, para não aparecer a sala antes


func _process(delta: float) -> void:
	if _tremer == null:
		return
	_tempo += delta
	if _tempo > 0.08:
		_tempo = 0.0
		_brilho = clampf(_brilho + randf_range(-0.03, 0.03), 0.95, 1.05)
	_tremer.modulate = Color(_brilho, _brilho * 0.98, _brilho * 0.95, _tremer.modulate.a)


## Etapa 1: a rua aparece, com a câmera chegando bem devagar.
func mostrar_rua() -> void:
	await _aparecer(rua, Vector2(640, 357), Vector2(560, 330))


## Etapa 2: a rua some e aparece a Sara de costas vendo o circo.
func mostrar_circo() -> void:
	var tw := create_tween()
	tw.tween_property(rua, "modulate:a", 0.0, 0.8)
	await tw.finished
	rua.hide()
	await get_tree().create_timer(0.2).timeout
	await _aparecer(circo, Vector2(640, 360), Vector2(700, 300))


## Fim: a imagem some e o jogo aparece.
func fechar() -> void:
	var tw := create_tween()
	tw.tween_property(circo, "modulate:a", 0.0, 0.8)
	tw.tween_property(preto, "modulate:a", 0.0, 0.8)
	await tw.finished
	queue_free()


func _aparecer(s: Sprite2D, foco_inicio: Vector2, foco_fim: Vector2) -> void:
	s.show()
	s.modulate.a = 0.0
	_tremer = s
	var base := maxf(TELA.x / s.texture.get_size().x, TELA.y / s.texture.get_size().y)
	_ver(s, foco_inicio, base)
	var cam := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	cam.tween_method(func(t: float): _ver(s, foco_inicio.lerp(foco_fim, t), lerpf(base, base * 1.06, t)), 0.0, 1.0, 10.0)
	var fade := create_tween()
	fade.tween_property(s, "modulate:a", 1.0, 1.2)
	await fade.finished


## O ponto 'foco' da imagem vai para o centro da tela, sem mostrar borda vazia.
func _ver(s: Sprite2D, foco: Vector2, escala: float) -> void:
	s.scale = Vector2(escala, escala)
	var tam := s.texture.get_size() * escala
	var pos := TELA / 2 - foco * escala
	pos.x = clampf(pos.x, TELA.x - tam.x, 0.0)
	pos.y = clampf(pos.y, TELA.y - tam.y, 0.0)
	s.position = pos
