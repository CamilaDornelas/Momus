extends Button
## BOTÃO DO MENU
## Botão só de texto, alinhado à esquerda: ao passar o mouse (ou ao selecionar
## pelo teclado/controle) o texto clareia, anda um pouco para a direita e um fio
## vermelho se estica embaixo dele, como um fio de marionete.
## Cores e deslocamento podem ser trocados no Inspetor.

@export var cor_normal := Color(0.79, 0.72, 0.61, 1)
@export var cor_destaque := Color(1.0, 0.96, 0.86, 1)
@export var cor_fio := Color(0.64, 0.09, 0.16, 1)
@export var deslocamento := 5.0

var _fio := 0.0  # 0 a 1: quanto do fio está desenhado e quanto o texto andou
var _estilo := StyleBoxEmpty.new()
var _tween: Tween


func _ready() -> void:
	flat = true
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	_estilo.content_margin_left = 2.0
	for estilo in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		add_theme_stylebox_override(estilo, _estilo)
	for estado in ["font_color", "font_pressed_color", "font_focus_color"]:
		add_theme_color_override(estado, cor_normal)
	add_theme_color_override("font_hover_color", cor_destaque)
	add_theme_color_override("font_hover_pressed_color", cor_destaque)
	mouse_entered.connect(_destacar.bind(true))
	mouse_exited.connect(_sair_mouse)
	focus_entered.connect(_destacar.bind(true))
	focus_exited.connect(_destacar.bind(false))


func _sair_mouse() -> void:
	if not has_focus():
		_destacar(false)


func _destacar(ligado: bool) -> void:
	var cor := cor_destaque if ligado else cor_normal
	add_theme_color_override("font_color", cor)
	add_theme_color_override("font_focus_color", cor)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_fio, _fio, 1.0 if ligado else 0.0, 0.3).set_trans(Tween.TRANS_SINE)


func _set_fio(v: float) -> void:
	_fio = v
	_estilo.content_margin_left = 2.0 + deslocamento * v
	queue_redraw()


func _draw() -> void:
	if _fio <= 0.0:
		return
	var fonte := get_theme_font("font")
	var tamanho := get_theme_font_size("font_size")
	var largura_texto := fonte.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	var x := _estilo.content_margin_left
	var largura := largura_texto * _fio
	var y := size.y - 3.0
	draw_line(Vector2(x, y), Vector2(x + largura, y), Color(cor_fio, 0.35), 3.0)
	draw_line(Vector2(x, y), Vector2(x + largura, y), cor_fio, 1.0)
