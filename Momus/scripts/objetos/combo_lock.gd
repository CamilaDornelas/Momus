class_name ComboLock
extends CanvasLayer
## CADEADO DE 4 NÚMEROS (puzzle da Área 1)
## Uso:  var ok: bool = await ComboLock.open(self, [3, 7, 1, 5])
##  ← →  escolhe o número   ↑ ↓  muda   E  confirma   Esc  sai

signal finished(ok: bool)

var _code: Array = []
var _digits := [0, 0, 0, 0]
var _sel := 0
var _labels: Array[Label] = []
var _frames: Array[Panel] = []
var _msg: Label
var _box: Panel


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

	_box = Panel.new()
	_box.position = Vector2(190, 95)
	_box.size = Vector2(260, 160)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.08, 0.07)
	sb.border_color = Color(0.5, 0.4, 0.25)
	sb.set_border_width_all(2)
	_box.add_theme_stylebox_override("panel", sb)
	add_child(_box)

	var title := Label.new()
	title.text = "CAIXA TRANCADA"
	title.position = Vector2(0, 8)
	title.size = Vector2(260, 20)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	_box.add_child(title)

	for i in 4:
		var f := Panel.new()
		f.position = Vector2(42 + i * 46, 42)
		f.size = Vector2(38, 50)
		_box.add_child(f)
		_frames.append(f)
		var l := Label.new()
		l.size = Vector2(38, 50)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 28)
		f.add_child(l)
		_labels.append(l)

	_msg = Label.new()
	_msg.position = Vector2(0, 100)
	_msg.size = Vector2(260, 16)
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg.add_theme_font_size_override("font_size", 11)
	_msg.add_theme_color_override("font_color", Color(1, 0.5, 0.5))
	_box.add_child(_msg)

	var hint := Label.new()
	hint.text = "Setas: escolher e mudar   E: confirmar   Esc: sair"
	hint.position = Vector2(0, 132)
	hint.size = Vector2(260, 16)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 9)
	hint.add_theme_color_override("font_color", Color(0.75, 0.7, 0.6))
	_box.add_child(hint)
	_update()


func _update() -> void:
	for i in 4:
		_labels[i].text = str(_digits[i])
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.03, 0.03)
		sb.border_color = Color(0.95, 0.8, 0.4) if i == _sel else Color(0.35, 0.3, 0.25)
		sb.set_border_width_all(2)
		_frames[i].add_theme_stylebox_override("panel", sb)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("move_left"):
		_sel = (_sel + 3) % 4
	elif event.is_action_pressed("move_right"):
		_sel = (_sel + 1) % 4
	elif event.is_action_pressed("move_up"):
		_digits[_sel] = (_digits[_sel] + 1) % 10
		Audio.play_sfx("clique")
	elif event.is_action_pressed("move_down"):
		_digits[_sel] = (_digits[_sel] + 9) % 10
		Audio.play_sfx("clique")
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
