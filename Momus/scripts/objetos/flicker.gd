extends PointLight2D
## LUZ DE LAMPARINA - pisca de leve, como chama de vela.

@export var flicker: float = 0.12 ## Quanto a luz oscila (0 = parada)

var base_energy := 1.0 ## energia "normal" (mude esta, não a energy)
var _t := 0.0


func _ready() -> void:
	base_energy = energy
	_t = randf() * 10.0


func _process(delta: float) -> void:
	_t += delta
	var n := sin(_t * 7.3) * 0.5 + sin(_t * 13.1 + 1.7) * 0.3 + randf_range(-0.2, 0.2)
	energy = base_energy * (1.0 + flicker * n)
