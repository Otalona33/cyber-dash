class_name VehicleData
extends RefCounted

## Tabela de veículos (dados — novos veículos e DLCs entram aqui).
## Marcas 100% fictícias, no estilo GTA: nada de marcas reais.
## Campos: nome, marca fictícia, preço em moedas, velocidade de troca
## de faixa, fator de velocidade máxima, descrição.

const NAMES: Array[String] = ["COMETA", "TUCANO", "BRISA 1.0", "FALCÃO GT"]
const BRANDS: Array[String] = ["ÓRBITA", "TUCANO", "BRISA MOTORS", "FALCÃO"]
const PRICES: Array[int] = [0, 0, 150, 300]
const LANE_SPEEDS: Array[float] = [12.0, 16.0, 12.0, 12.0]
const SPEED_FACTORS: Array[float] = [1.0, 0.97, 1.0, 1.08]
const KINDS: Array[String] = ["ship", "kart", "compact", "sport"]
const DESCRIPTIONS: Array[String] = [
	"Nave de corrida — equilíbrio total, a clássica do jogo.",
	"Kart ágil — troca de faixa mais rápida que todos.",
	"Compacto popular — esperto, barato e confiável.",
	"Esportivo veloz — o mais rápido da garagem.",
]

static func count() -> int:
	return NAMES.size()

static func display_name(vehicle_id: int) -> String:
	return NAMES[vehicle_id] + "  •  " + BRANDS[vehicle_id]
