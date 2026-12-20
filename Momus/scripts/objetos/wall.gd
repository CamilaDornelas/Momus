@tool
extends StaticBody2D
## PAREDE INVISÍVEL - só colisão. O visual vem da imagem de fundo da sala ("Fundo").
## No editor aparece como um retângulo azul para você posicionar.

@export var size: Vector2 = Vector2(32, 32):
	set(v):
		size = v
		queue_redraw()
@export var show_in_game: bool = false


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	cs.shape = rect
	add_child(cs)


func _draw() -> void:
	if Engine.is_editor_hint() or show_in_game:
		var r := Rect2(-size / 2.0, size)
		draw_rect(r, Color(0.2, 0.5, 1.0, 0.25))
		draw_rect(r, Color(0.3, 0.6, 1.0, 0.8), false, 1.0)
