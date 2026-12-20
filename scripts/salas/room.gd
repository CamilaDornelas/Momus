class_name Room
extends Node2D
## BASE DE TODAS AS SALAS
## - Coloca a Sara no ponto de chegada certo (nós dentro de "Spawns")
## - Toca a música da sala
## - Recebe os eventos dos objetos (event_name) em _on_event()

@export var music: String = "" ## Nome do arquivo em audio/musica (sem extensão)


func _ready() -> void:
	Hud.show_hud(true)
	Hud.set_objective(Game.objective)
	Atmosfera.set_enabled(true)
	Atmosfera.set_dust(true)
	_place_player()
	if music != "":
		Audio.play_music(music)
	Game.event_triggered.connect(_on_event)
	_on_room_start.call_deferred()


func _place_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var spawns := get_node_or_null("Spawns")
	if player and spawns and Game.next_spawn != "" and spawns.has_node(Game.next_spawn):
		var marker := spawns.get_node(Game.next_spawn) as Node2D
		player.global_position = marker.global_position


func get_player() -> Node2D:
	return get_tree().get_first_node_in_group("player") as Node2D


## Sobrescreva nas salas: roda quando a sala abre.
func _on_room_start() -> void:
	pass


## Sobrescreva nas salas: roda quando um objeto dispara um evento.
func _on_event(_event_name: String) -> void:
	pass
