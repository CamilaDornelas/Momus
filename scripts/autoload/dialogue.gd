extends CanvasLayer
## CAIXA DE DIÁLOGO (autoload "Dialogue")
## Uso:  await Dialogue.say(["Sara: Olá?", "(Ninguém responde.)"])
## - "Nome: texto" mostra o nome de quem fala.
## - Texto entre parênteses é narração.
## - Avança com E / Espaço / Enter / clique.

const CHARS_PER_SECOND := 45.0
const NAME_COLORS := {
	"Momus": Color(0.95, 0.35, 0.35),
	"Sara": Color(0.75, 0.85, 1.0),
	"Bailarina": Color(1.0, 0.7, 0.85),
}

var active := false
var _panel: Panel
var _name: Label
var _text: Label
var _hint: Label
var _pressed := false
var _session := 0


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS

	_panel = Panel.new()
	_panel.position = Vector2(16, 270)
	_panel.size = Vector2(608, 80)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.03, 0.04, 0.94)
	sb.border_color = Color(0.55, 0.12, 0.12)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(3)
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)

	_name = Label.new()
	_name.position = Vector2(12, 4)
	_name.add_theme_font_size_override("font_size", 12)
	_panel.add_child(_name)

	_text = Label.new()
	_text.position = Vector2(12, 20)
	_text.size = Vector2(584, 54)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.add_theme_font_size_override("font_size", 13)
	_text.add_theme_color_override("font_color", Color(0.93, 0.89, 0.82))
	_panel.add_child(_text)

	_hint = Label.new()
	_hint.text = "[E]"
	_hint.position = Vector2(572, 60)
	_hint.add_theme_font_size_override("font_size", 10)
	_hint.add_theme_color_override("font_color", Color(0.8, 0.6, 0.4))
	_panel.add_child(_hint)

	_panel.hide()


func say(lines) -> void:
	if lines == null or lines.size() == 0:
		return
	active = true
	Game.lock()
	_panel.show()
	_session += 1
	var my_session := _session
	for raw in lines:
		if my_session != _session:
			break
		var line: String = raw
		var speaker := ""
		var idx := line.find(": ")
		if idx > 0 and idx < 24 and not line.begins_with("(") and not line.begins_with("\""):
			speaker = line.substr(0, idx)
			line = line.substr(idx + 2)
		_name.text = speaker
		_name.visible = speaker != ""
		_name.add_theme_color_override("font_color", NAME_COLORS.get(speaker, Color(0.9, 0.75, 0.45)))
		_text.add_theme_color_override("font_color",
				Color(0.7, 0.68, 0.65) if line.begins_with("(") else Color(0.95, 0.91, 0.84))
		_text.text = line
		_text.visible_characters = 0
		_hint.hide()
		_pressed = false

		# efeito de máquina de escrever
		var shown := 0.0
		var total := line.length()
		while _text.visible_characters < total:
			if _pressed or my_session != _session:
				_pressed = false
				break
			shown += get_process_delta_time() * CHARS_PER_SECOND
			_text.visible_characters = int(shown)
			await get_tree().process_frame
		_text.visible_characters = -1
		_hint.show()

		while not _pressed and my_session == _session:
			await get_tree().process_frame
		_pressed = false
	if my_session != _session:
		return # cancelado: outra cena já assumiu
	_panel.hide()
	active = false
	Game.unlock()


## Fecha a caixa à força (usado ao trocar de cena).
func cancel() -> void:
	if active:
		_session += 1
		active = false
		_panel.hide()


func _input(event: InputEvent) -> void:
	if not active:
		return
	var mouse: bool = event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT
	if event.is_action_pressed("interact") or mouse:
		_pressed = true
		get_viewport().set_input_as_handled()
