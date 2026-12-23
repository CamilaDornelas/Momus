class_name ComboLock
extends CanvasLayer
## Cadeado de 4 números: await ComboLock.open(self, [3, 7, 1, 5]).

signal finished(ok: bool)

var _code: Array = []
var _digits := [0, 0, 0, 0]
var _sel := 0
var _numeros: Array[TextureRect] = []
var _frames: Array[TextureRect] = []
var _msg: Label
var _box: TextureRect
var _seta_cima: TextureRect
var _seta_baixo: TextureRect

const FUNDO := preload("res://art/ui/cofre_fundo.png")
const DIGITO := preload("res://art/ui/cofre_digito.png")
const DIGITO_SEL := preload("res://art/ui/cofre_digito_sel.png")
const SETA := preload("res://art/ui/cofre_seta.png")
const NUMEROS := preload("res://art/ui/cofre_numeros.png") # tira com 0 a 9, 20x28 cada
const CREME := Color(0.92, 0.86, 0.68)


static func open(parent: Node, code: Array) -> bool:
	var lock := ComboLock.new()
	lock._code = code
	parent.add_child(lock)
	var ok: bool = await lock.finished
	lock.queue_free()
	return ok


func _ready() -> void:
	layer = 25
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	_box = TextureRect.new()
	_box.texture = FUNDO
	_box.position = Vector2(190, 95)
	add_child(_box)

	var title := _label("CAIXA TRANCADA", Vector2(0, 14), Vector2(260, 20), 14, CREME)
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	_box.add_child(title)

	for i in 4:
		var f := TextureRect.new()
		f.position = Vector2(42 + i * 46, 52)
		_box.add_child(f)
		_frames.append(f)
		var n := TextureRect.new()
		n.position = Vector2(9, 15)
		n.texture = AtlasTexture.new()
		n.texture.atlas = NUMEROS
		f.add_child(n)
		_numeros.append(n)

	_seta_cima = TextureRect.new()
	_seta_cima.texture = SETA
	_box.add_child(_seta_cima)
	_seta_baixo = TextureRect.new()
	_seta_baixo.texture = SETA
	_seta_baixo.flip_v = true
	_box.add_child(_seta_baixo)

	_msg = _label("", Vector2(0, 128), Vector2(260, 14), 11, Color(1, 0.5, 0.5))
	_box.add_child(_msg)

	var hint := _label("Setas: escolher e mudar   E: confirmar   Esc: sair", Vector2(190, 262), Vector2(260, 14), 9, Color(0.75, 0.7, 0.6))
	add_child(hint)
	_update()


func _label(texto: String, pos: Vector2, tam: Vector2, fonte: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.position = pos
	l.size = tam
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", fonte)
	l.add_theme_color_override("font_color", cor)
	return l


func _update() -> void:
	for i in 4:
		_numeros[i].texture.region = Rect2(_digits[i] * 20, 0, 20, 28)
		_frames[i].texture = DIGITO_SEL if i == _sel else DIGITO
	var x := 42 + _sel * 46 + 12
	_seta_cima.position = Vector2(x, 39)
	_seta_baixo.position = Vector2(x, 113)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("move_left"):
		_sel = (_sel + 3) % 4
	elif event.is_action_pressed("move_right"):
		_sel = (_sel + 1) % 4
	elif event.is_action_pressed("move_up"):
		_digits[_sel] = (_digits[_sel] + 1) % 10
		Audio.play_sfx("botao")
	elif event.is_action_pressed("move_down"):
		_digits[_sel] = (_digits[_sel] + 9) % 10
		Audio.play_sfx("botao")
	elif event.is_action_pressed("interact"):
		if _digits == _code:
			finished.emit(true)
		else:
			Audio.play_sfx("erro")
			_msg.text = "Nada acontece."
			var tw := create_tween()
			tw.tween_property(_box, "position:x", 196.0, 0.05)
			tw.tween_property(_box, "position:x", 184.0, 0.05)
			tw.tween_property(_box, "position:x", 190.0, 0.05)
	elif event.is_action_pressed("cancel"):
		finished.emit(false)
	else:
		return
	get_viewport().set_input_as_handled()
	_update()
