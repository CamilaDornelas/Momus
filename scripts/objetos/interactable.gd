@tool
class_name Interactable
extends Area2D
## OBJETO INTERATIVO - serve para quase tudo: objetos, personagens, portas e gatilhos.
## Tudo é configurado no Inspetor, sem programar:
##
##  Falas ............ o que aparece quando a Sara interage (1ª vez / próximas vezes)
##  Aparece/Some ..... só existe se uma flag estiver ativa / some quando outra flag ativar
##  Requisitos ....... exige uma flag ou um item antes de funcionar
##  Resultado ........ dá itens, ativa uma flag, avisa a sala (evento), troca de cena
##
## Para pôr arte: adicione um Sprite2D como filho e desmarque "show_placeholder".

@export var size: Vector2 = Vector2(24, 24):
	set(v):
		size = v
		queue_redraw()
@export var solid: bool = true ## Bloqueia a passagem da Sara?
@export var reach: float = 10.0 ## Distância extra para conseguir interagir
@export var show_placeholder: bool = true: ## Desenha um retângulo provisório
	set(v):
		show_placeholder = v
		queue_redraw()
@export var placeholder_color: Color = Color(0.55, 0.42, 0.32):
	set(v):
		placeholder_color = v
		queue_redraw()
@export var hint: bool = true ## Brilho piscando enquanto o objeto ainda não foi examinado
@export var hint_offset: Vector2 = Vector2.ZERO ## Posição do brilho (0,0 = em cima do objeto)
@export var shadow_radius: float = 0.0 ## Sombra no chão (para personagens). 0 = sem sombra
@export var label: String = "":
	set(v):
		label = v
		queue_redraw()

@export_group("Falas")
@export var lines: PackedStringArray ## Primeira interação
@export var lines_after: PackedStringArray ## Interações seguintes (se vazio, repete as primeiras)

@export_group("Aparece e some")
@export var only_if_flag: String = "" ## Só existe se esta flag estiver ativa
@export var hide_if_flag: String = "" ## Some quando esta flag ativar

@export_group("Requisitos")
@export var required_flag: String = ""
@export var required_flag_lines: PackedStringArray ## Falas se a flag ainda não estiver ativa
@export var required_item: String = ""
@export var consume_item: bool = false ## O item sai do inventário ao usar
@export var missing_item_lines: PackedStringArray ## Falas se a Sara não tiver o item
@export var used_item_lines: PackedStringArray ## Falas ao usar o item

@export_group("Resultado")
@export var give_items: PackedStringArray ## Itens ganhos na 1ª interação
@export var set_flag: String = "" ## Flag ativada na 1ª interação
@export var event_name: String = "" ## Avisa o script da sala (ver _on_event)
@export var sfx: String = "" ## Som ao interagir (nome do arquivo em audio/sfx)
@export_file("*.tscn") var go_to_scene: String = "" ## Troca de sala/cena
@export var go_to_spawn: String = "" ## Nome do Marker2D de chegada na outra sala
@export var auto_enter: bool = false ## Ativa sozinho quando a Sara encosta (gatilho)
@export var one_shot: bool = false ## Some depois de usado

var _body: StaticBody2D
var _busy := false
var _hinting := false


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size + Vector2.ONE * (0.0 if auto_enter else reach * 2.0)
	shape.shape = rect
	add_child(shape)
	if solid and not auto_enter:
		_body = StaticBody2D.new()
		var cs := CollisionShape2D.new()
		var r2 := RectangleShape2D.new()
		r2.size = size
		cs.shape = r2
		_body.add_child(cs)
		add_child(_body)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	Game.flags_changed.connect(_refresh)
	_refresh()


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var h := _should_hint()
	if h or h != _hinting:
		_hinting = h
		queue_redraw()


func _should_hint() -> bool:
	return hint and not auto_enter and not _busy and is_active() \
			and not Game.has_flag(_key("visto"))


func is_active() -> bool:
	if not Game.has_flag(only_if_flag):
		return false
	if hide_if_flag != "" and Game.has_flag(hide_if_flag):
		return false
	if one_shot and Game.has_flag(_key("usado")):
		return false
	return true


func _refresh() -> void:
	var a := is_active()
	visible = a
	if _body:
		_body.set_deferred("collision_layer", 1 if a else 0)


func _key(kind: String) -> String:
	var scene_path := ""
	if get_tree() and get_tree().current_scene:
		scene_path = get_tree().current_scene.scene_file_path
	return "%s|%s|%s" % [kind, scene_path, name]


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	if not body.nearby.has(self):
		body.nearby.append(self)
	if auto_enter and is_active() and not Game.is_locked():
		interact()


func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		body.nearby.erase(self)


func interact() -> void:
	if _busy or not is_active():
		return
	_busy = true
	Game.lock()
	if sfx != "":
		Audio.play_sfx(sfx)
	var ok: bool = await _run()
	Game.unlock()
	_busy = false
	if ok:
		if event_name != "":
			Game.trigger(event_name)
		if go_to_scene != "":
			Transition.go(go_to_scene, go_to_spawn)


func _run() -> bool:
	if not Game.has_flag(required_flag):
		await Dialogue.say(required_flag_lines)
		return false
	if required_item != "" and not Game.has_flag(_key("item_usado")):
		if not Game.has_item(required_item):
			await Dialogue.say(missing_item_lines)
			return false
		if consume_item:
			Game.remove_item(required_item)
		Game.set_flag(_key("item_usado"))
		Audio.play_sfx("pegar_item")
		await Dialogue.say(used_item_lines)

	var first := not Game.has_flag(_key("visto"))
	if first or lines_after.is_empty():
		await Dialogue.say(lines)
	else:
		await Dialogue.say(lines_after)
	Game.set_flag(_key("visto"))

	if first:
		for item in give_items:
			Game.add_item(item)
			Audio.play_sfx("pegar_item")
			await Dialogue.say(["(Você pegou: %s.)" % item])
		if set_flag != "":
			Game.set_flag(set_flag)
	if one_shot:
		Game.set_flag(_key("usado"))
	return true


func _draw() -> void:
	var editor := Engine.is_editor_hint()
	if shadow_radius > 0.0:
		draw_set_transform(Vector2(0, -1), 0.0, Vector2(1.0, 0.32))
		draw_circle(Vector2.ZERO, shadow_radius, Color(0.02, 0.0, 0.01, 0.45))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if not editor and _hinting:
		var p := hint_offset if hint_offset != Vector2.ZERO else Vector2(0, -size.y / 2.0 - 7.0)
		var t := Time.get_ticks_msec() / 1000.0 + position.x * 0.01
		var a := 0.35 + 0.65 * (0.5 + 0.5 * sin(t * 3.5))
		var raio := 2.0 + 1.5 * (0.5 + 0.5 * sin(t * 3.5))
		var c := Color(1.0, 0.93, 0.7, a)
		draw_line(p + Vector2(-raio - 1, 0), p + Vector2(raio + 1, 0), c, 1.0)
		draw_line(p + Vector2(0, -raio - 1), p + Vector2(0, raio + 1), c, 1.0)
		draw_circle(p, 1.2, c)
	var r := Rect2(-size / 2.0, size)
	if show_placeholder:
		draw_rect(r, placeholder_color)
		draw_rect(r, placeholder_color.darkened(0.5), false, 1.0)
	elif editor:
		var c := Color(0.3, 1.0, 0.4) if auto_enter else Color(1.0, 0.8, 0.2)
		draw_rect(r, Color(c, 0.2))
		draw_rect(r, c, false, 1.0)
	if label != "" and (show_placeholder or editor):
		var w := maxf(size.x, 90.0)
		draw_string(ThemeDB.fallback_font, Vector2(-w / 2.0, -size.y / 2.0 - 3.0), label,
				HORIZONTAL_ALIGNMENT_CENTER, w, 8, Color(1, 1, 1, 0.85))
