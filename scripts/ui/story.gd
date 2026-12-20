extends Control
## TELA DE HISTÓRIA (vitória, derrota/final ruim)
## Mostra falas sobre fundo escuro e depois um título com botões.
## Edite os textos no Inspetor da cena (vitoria.tscn / final_ruim.tscn).

const MENU_SCENE := "res://scenes/ui/menu.tscn"

@export var lines: PackedStringArray
@export var title_text: String = "FIM"
@export var subtitle_text: String = ""
@export var title_color: Color = Color(0.95, 0.88, 0.75)
@export var music: String = ""
@export var show_retry: bool = false
@export_file("*.tscn") var retry_scene: String = "res://scenes/salas/boss_bailarina.tscn"

var _end_box: VBoxContainer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Hud.show_hud(false)
	Atmosfera.set_dust(false)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.01, 0.02)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_end_box = VBoxContainer.new()
	_end_box.position = Vector2(120, 90)
	_end_box.size = Vector2(400, 200)
	_end_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_end_box.add_theme_constant_override("separation", 8)
	_end_box.modulate.a = 0.0
	add_child(_end_box)

	var title := Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", title_color)
	_end_box.add_child(title)

	var sub := Label.new()
	sub.text = subtitle_text
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 12)
	sub.add_theme_color_override("font_color", Color(0.75, 0.7, 0.65))
	_end_box.add_child(sub)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 12)
	_end_box.add_child(spacer)

	if show_retry:
		var retry := Button.new()
		retry.text = "Tentar de novo"
		retry.pressed.connect(_on_retry)
		_end_box.add_child(retry)
	var menu := Button.new()
	menu.text = "Voltar ao menu"
	menu.pressed.connect(func(): Transition.go(MENU_SCENE))
	_end_box.add_child(menu)

	if music != "":
		Audio.play_music(music)
	else:
		Audio.stop_music()
	_run.call_deferred()


func _run() -> void:
	await get_tree().create_timer(0.8).timeout
	await Dialogue.say(lines)
	var tw := create_tween()
	tw.tween_property(_end_box, "modulate:a", 1.0, 1.2)
	await tw.finished
	for c in _end_box.get_children():
		if c is Button:
			c.grab_focus()
			break


func _on_retry() -> void:
	Game.reset_autoestima()
	Transition.go(retry_scene)
