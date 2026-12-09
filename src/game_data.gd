class_name GameData
extends RefCounted

## Dados compartilhados do Cyber Dash (porte Godot).
## Espelha as regras da versão libGDX 1.6.0, com curvas/ladeiras,
## tiro, rivais e caixas de item da 1.7.0.

# --- Pista ---
const LANES: Array[float] = [-2.1, 0.0, 2.1]
const ROAD_HALF_WIDTH: float = 4.6
const PLAYER_Z: float = 1.1
const CAMERA_Z: float = 9.4
const CAMERA_HEIGHT: float = 4.6
const SPAWN_Z: float = -58.0
const DESPAWN_Z: float = 6.0
const BASE_SPEED: float = 11.5
const MAX_SPEED: float = 23.0
const DISTRICT_SECONDS: float = 24.0

# --- Distritos (mesmos 6 da versão libGDX) ---
const DISTRICTS: Array[String] = [
	"METRO NEON", "VALE CRISTAL", "PORTO CIBERNÉTICO",
	"CIDADE AURORA", "ZONA INDUSTRIAL", "JARDIM VERTICAL",
]
const SKY_COLORS: Array[Color] = [
	Color(0.018, 0.035, 0.085), Color(0.06, 0.025, 0.12),
	Color(0.015, 0.075, 0.095), Color(0.10, 0.035, 0.10),
	Color(0.10, 0.06, 0.02), Color(0.01, 0.08, 0.04),
]
const NEON_COLORS: Array[Color] = [
	Color(0.08, 0.88, 0.82), Color(0.68, 0.35, 1.0),
	Color(0.15, 0.92, 0.72), Color(1.0, 0.38, 0.70),
	Color(1.0, 0.55, 0.15), Color(0.45, 1.0, 0.35),
]
# Tons de fundo da foto por distrito (como no libGDX).
const BACKDROP_TINTS: Array[Color] = [
	Color.WHITE, Color(0.82, 0.78, 1.0), Color(0.75, 1.0, 0.9),
	Color(1.0, 0.76, 0.9), Color(1.0, 0.85, 0.6), Color(0.8, 1.0, 0.85),
]
# Perfil de prédios por distrito: altura min/max e largura extra max.
const ZONE_H_MIN: Array[float] = [6.0, 8.0, 5.0, 7.0, 4.0, 9.0]
const ZONE_H_MAX: Array[float] = [23.0, 20.0, 18.0, 22.0, 13.0, 26.0]
const ZONE_W_MAX: Array[float] = [2.4, 2.0, 2.8, 2.2, 3.2, 1.8]

# --- Cores de pintura da garagem ---
const SKIN_COLORS: Array[Color] = [
	Color(0.12, 0.95, 0.8), Color(0.72, 0.48, 1.0),
	Color(1.0, 0.35, 0.58), Color(1.0, 0.72, 0.2),
]
const SKIN_NAMES: Array[String] = ["TURQUESA", "VIOLETA", "MAGENTA", "DOURADO"]
const SKIN_PRICES: Array[int] = [0, 60, 120, 200]

# --- Poderes ---
const POWER_COIN: int = 0
const POWER_SHIELD: int = 1
const POWER_MAGNET: int = 2
const POWER_DOUBLE: int = 3
const POWER_SLOW: int = 4
const POWER_STAR: int = 5
const POWER_NAMES: Array[String] = ["MOEDA", "ESCUDO", "ÍMÃ", "2X PONTOS", "CAM. LENTA", "ESTRELA"]
const POWER_COLORS: Array[Color] = [
	Color(1.0, 0.77, 0.18), Color(0.15, 0.72, 1.0), Color(1.0, 0.25, 0.68),
	Color(0.55, 1.0, 0.38), Color(0.55, 0.9, 1.0), Color(1.0, 0.62, 0.1),
]
const POWER_LABELS: Array[String] = ["", "ESC", "ÍMÃ", "2X", "LENTA", "★"]
const POWER_DURATIONS: Array[float] = [0.0, 8.0, 10.0, 10.0, 6.0, 6.0]

# --- Curva e ladeira da pista (em função da distância s em metros) ---
# Curvas suaves: amplitude total de até ~9 m para os lados.
static func curve_x(s: float) -> float:
	return 6.0 * sin(s * 0.009) + 3.0 * sin(s * 0.02 + 1.7)

# Ladeiras suaves: até ~2.4 m de altura.
static func slope_y(s: float) -> float:
	return 1.6 * sin(s * 0.008 + 0.6) + 0.8 * sin(s * 0.019 + 2.0)

# Posição no mundo de um ponto da pista: s = distância ao longo da pista,
# lane_x = deslocamento lateral em relação ao centro, s_player = distância do jogador.
static func track_pos(s: float, lane_x: float, s_player: float) -> Vector3:
	return Vector3(curve_x(s) + lane_x, slope_y(s), PLAYER_Z - (s - s_player))

static func player_track_x(s_player: float, lane_x: float) -> float:
	return curve_x(s_player) + lane_x
