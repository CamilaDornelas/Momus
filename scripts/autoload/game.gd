extends Node
## ESTADO DO JOGO (autoload "Game")
## Guarda tudo o que precisa sobreviver à troca de salas:
##  - flags: coisas que já aconteceram (ex.: "viu_momus")
##  - itens do inventário
##  - autoestima da Sara
##  - objetivo atual (aparece no HUD)
## Também cria os controles (teclas) do jogo.

signal event_triggered(event_name: String)
signal flags_changed
signal items_changed
signal autoestima_changed(value: int)

const AUTOESTIMA_MAX := 100

var flags: Dictionary = {}
var items: Array[String] = []
var autoestima: int = AUTOESTIMA_MAX
var next_spawn: String = ""
var objective: String = ""
var tela_final: Dictionary = {} ## o que a tela final vai mostrar (ver mostrar_tela_final)
var _lock_count: int = 0


const FONT_PATH := "res://fonts/CrimsonText-SemiBold.ttf"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_input()
	# fonte do jogo inteiro (menus, diálogos, HUD)
	if ResourceLoader.exists(FONT_PATH):
		var f: Font = load(FONT_PATH)
		ThemeDB.fallback_font = f
		ThemeDB.get_default_theme().default_font = f


## Zera tudo para começar um jogo novo.
func new_game() -> void:
	flags.clear()
	items.clear()
	autoestima = AUTOESTIMA_MAX
	next_spawn = "inicio"
	objective = ""
	_lock_count = 0
	flags_changed.emit()
	items_changed.emit()
	autoestima_changed.emit(autoestima)


# ---------- Travar controle (durante diálogos e cenas) ----------
func lock() -> void:
	_lock_count += 1


func unlock() -> void:
	_lock_count = maxi(0, _lock_count - 1)


func reset_lock() -> void:
	_lock_count = 0


func is_locked() -> bool:
	return _lock_count > 0


# ---------- Flags ----------
func has_flag(flag: String) -> bool:
	return flag == "" or flags.get(flag, false)


func set_flag(flag: String) -> void:
	if flag == "" or flags.get(flag, false):
		return
	flags[flag] = true
	flags_changed.emit()


# ---------- Itens ----------
func has_item(item: String) -> bool:
	return item in items


func add_item(item: String) -> void:
	if not has_item(item):
		items.append(item)
		items_changed.emit()


func remove_item(item: String) -> void:
	items.erase(item)
	items_changed.emit()


# ---------- Objetivo e autoestima ----------
func set_objective(text: String) -> void:
	objective = text
	Hud.set_objective(text)


func change_autoestima(delta: int) -> void:
	autoestima = clampi(autoestima + delta, 0, AUTOESTIMA_MAX)
	autoestima_changed.emit(autoestima)


## Abre a tela final genérica (scenes/historia/tela_final.tscn).
## Veja os campos aceitos no topo de scripts/ui/tela_final.gd.
func mostrar_tela_final(dados: Dictionary) -> void:
	tela_final = dados
	Transition.go("res://scenes/historia/tela_final.tscn")


func reset_autoestima() -> void:
	autoestima = AUTOESTIMA_MAX
	autoestima_changed.emit(autoestima)


## Avisa a sala atual que algo aconteceu (ex.: "momus_palco").
func trigger(event_name: String) -> void:
	event_triggered.emit(event_name)


# ---------- Controles ----------
func _setup_input() -> void:
	_add_action("move_up", [KEY_W, KEY_UP])
	_add_action("move_down", [KEY_S, KEY_DOWN])
	_add_action("move_left", [KEY_A, KEY_LEFT])
	_add_action("move_right", [KEY_D, KEY_RIGHT])
	_add_action("interact", [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_Z])
	_add_action("cancel", [KEY_ESCAPE, KEY_X])


func _add_action(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)
