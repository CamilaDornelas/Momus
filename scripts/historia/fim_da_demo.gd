extends TelaHistoria
## Fim da demo.

const FALAS := [
	"(Momus ainda te espera.)",
]


func _ready() -> void:
	falas = FALAS
	musica = "menu"
	super._ready()
