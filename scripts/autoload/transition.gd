extends CanvasLayer
## TRANSIÇÃO (autoload "Transition")
## Escurece a tela e troca de cena:
##   Transition.go("res://scenes/salas/corredor.tscn", "do_salao")
## O segundo parâmetro é o nome do Marker2D (dentro de "Spawns") onde a Sara aparece.

var _rect: ColorRect
var _going := false


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.color = Color.BLACK
	_rect.modulate.a = 0.0
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_rect)


func fade_out(time: float = 0.4) -> void:
	var tw := create_tween()
	tw.tween_property(_rect, "modulate:a", 1.0, time)
	await tw.finished


func fade_in(time: float = 0.4) -> void:
	var tw := create_tween()
	tw.tween_property(_rect, "modulate:a", 0.0, time)
	await tw.finished


func go(scene_path: String, spawn: String = "") -> void:
	if _going:
		return
	_going = true
	Game.lock()
	Game.next_spawn = spawn
	await fade_out()
	get_tree().paused = false
	Game.reset_lock() # zera ANTES de trocar, para não destravar diálogos da sala nova
	Dialogue.cancel()
	Audio.duck_music(false)
	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame
	await get_tree().process_frame
	_going = false
	await fade_in()
