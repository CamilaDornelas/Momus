extends TelaHistoria
## FIM DA DEMO
## Aparece depois de vencer a última fase da demo.
## Quando o jogo tiver mais fases, a última fase passa a ir para a próxima sala
## em vez de vir para cá.

const FALAS := [
	"(Momus ainda te espera.)",
]


func _ready() -> void:
	falas = FALAS
	musica = "menu"
	super._ready()
