class_name Player
extends Node3D

## Jogador: troca de faixa, pulo, sombra e visual do veículo.
## A posição lateral é relativa ao centro curvo da pista.

var lane: int = 1
var player_x: float = 0.0
var player_y: float = 0.0
var jump_timer: float = 0.0
var vehicle_id: int = 0
var skin_color: Color = GameData.SKIN_COLORS[0]
var vehicle_root: Node3D = null
var shadow: MeshInstance3D = null
var shadow_mat: StandardMaterial3D = null

func _ready() -> void:
	shadow = VehicleFactory.build_shadow_disc(0.95)
	shadow_mat = shadow.material_override as StandardMaterial3D
	add_child(shadow)
	_build_vehicle()

func _build_vehicle() -> void:
	if vehicle_root != null:
		vehicle_root.queue_free()
		vehicle_root = null
	vehicle_root = VehicleFactory.build_vehicle(vehicle_id, skin_color)
	add_child(vehicle_root)

func set_vehicle(p_vehicle_id: int, p_skin: Color) -> void:
	vehicle_id = p_vehicle_id
	skin_color = p_skin
	_build_vehicle()

func set_skin(p_skin: Color) -> void:
	skin_color = p_skin
	if vehicle_root != null:
		VehicleFactory.set_skin(vehicle_root, p_skin)

func reset() -> void:
	lane = 1
	player_x = 0.0
	player_y = 0.0
	jump_timer = 0.0

func move_lane(direction: int) -> void:
	lane = clampi(lane + direction, 0, 2)

func jump() -> void:
	if jump_timer <= 0.01:
		jump_timer = 0.68

func update_player(delta: float, s_player: float, lane_speed: float, elapsed: float, playing: bool, world_speed: float) -> void:
	var target_x: float = GameData.LANES[lane]
	player_x = lerpf(player_x, target_x, minf(1.0, delta * lane_speed))
	if jump_timer > 0.0:
		jump_timer = maxf(0.0, jump_timer - delta)
		player_y = sin((0.68 - jump_timer) / 0.68 * PI) * 1.62
	else:
		player_y = 0.0
	var bob := 0.0
	if playing:
		bob = sin(elapsed * 9.0) * 0.035
	var base_y := GameData.slope_y(s_player)
	var y := base_y + 0.42 + player_y + bob
	position = Vector3(GameData.curve_x(s_player) + player_x, y, GameData.PLAYER_Z)
	# Inclinação ao trocar de faixa + leve balanço da velocidade.
	var lateral_speed := (target_x - player_x) * lane_speed
	rotation.z = lerpf(rotation.z, clampf(-lateral_speed * 0.06, -0.35, 0.35), minf(1.0, delta * 8.0))
	rotation.y = lerpf(rotation.y, clampf(-lateral_speed * 0.03, -0.2, 0.2), minf(1.0, delta * 8.0))
	# Sombra: encolhe e some conforme o pulo; fica grudada na pista.
	var shadow_scale := clampf(1.0 - player_y * 0.22, 0.6, 1.0)
	shadow.position = Vector3(GameData.curve_x(s_player) + player_x, base_y + 0.02, GameData.PLAYER_Z)
	shadow.scale = Vector3(shadow_scale, 1.0, shadow_scale)
	if shadow_mat != null:
		shadow_mat.albedo_color.a = 0.45 * shadow_scale
	# Rodas giram com a velocidade (nave não tem rodas: sem efeito).
	if vehicle_root != null and playing:
		VehicleFactory.spin_wheels(vehicle_root, world_speed * delta / 0.36)
