extends Node3D

## Cyber Dash — máquina de estados, câmera cinematográfica,
## entrada (teclado + toque) e ciclo da corrida.
## Uso: godot --headless --autotest (argumento de usuário) roda um
## teste automático de ~18 s de corrida e sai com código 0.

enum State { SPLASH, MENU, PLAYING, PAUSED, GAME_OVER, GARAGE }

var state: int = State.SPLASH
var save: SaveData = null

var elapsed: float = 0.0
var s_player: float = 0.0
var current_speed: float = 11.5
var zone: int = 0
var score_float: float = 0.0
var score: int = 0
var run_coins: int = 0
var shield_timer: float = 0.0
var magnet_timer: float = 0.0
var double_timer: float = 0.0
var slow_timer: float = 0.0
var star_timer: float = 0.0
var splash_timer: float = 0.0
var camera_roll: float = 0.0

var autotest: bool = false
var autotest_shoot_timer: float = 0.0

var drag_start: Vector2 = Vector2.ZERO
var drag_active: bool = false

@onready var camera: Camera3D = $Camera3D
@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var track: Track = $Track
@onready var player: Player = $Player
@onready var spawner: Spawner = $Spawner
@onready var hud: GameHud = $HUD
@onready var music: MusicManager = $Music

func _ready() -> void:
	autotest = "--autotest" in OS.get_cmdline_user_args() or "--autotest" in OS.get_cmdline_args()
	save = SaveData.new()
	save.load_data()
	spawner.game = self
	music.set_muted(save.muted)
	hud.play_pressed.connect(start_run)
	hud.garage_pressed.connect(to_garage)
	hud.garage_back.connect(to_menu)
	hud.resume_pressed.connect(resume_game)
	hud.restart_pressed.connect(start_run)
	hud.retry_pressed.connect(start_run)
	hud.menu_pressed.connect(to_menu)
	hud.pause_pressed.connect(pause_game)
	hud.mute_pressed.connect(toggle_mute)
	hud.shoot_pressed.connect(func() -> void: spawner.shoot())
	hud.vehicle_picked.connect(_on_vehicle_picked)
	hud.skin_picked.connect(_on_skin_picked)
	hud.tab_picked.connect(func(v: bool) -> void:
		hud.garage_vehicles_tab = v
		hud.refresh_garage()
	)
	player.set_vehicle(save.selected_vehicle, GameData.SKIN_COLORS[save.selected_skin])
	track.setup(world_env.environment)
	track.set_district(0)
	music.play_menu()
	if autotest:
		print("[AUTOTEST] iniciando corrida automatica")
		start_run()

func is_playing() -> bool:
	return state == State.PLAYING

func add_score(n: int) -> void:
	score_float += float(n)

func collect(kind: int) -> void:
	if kind == GameData.POWER_COIN:
		run_coins += 1
		score_float += 25.0
	elif kind == GameData.POWER_SHIELD:
		shield_timer = GameData.POWER_DURATIONS[kind]
	elif kind == GameData.POWER_MAGNET:
		magnet_timer = GameData.POWER_DURATIONS[kind]
	elif kind == GameData.POWER_DOUBLE:
		double_timer = GameData.POWER_DURATIONS[kind]
	elif kind == GameData.POWER_SLOW:
		slow_timer = GameData.POWER_DURATIONS[kind]
	elif kind == GameData.POWER_STAR:
		star_timer = GameData.POWER_DURATIONS[kind]

func crash() -> void:
	if state != State.PLAYING:
		return
	state = State.GAME_OVER
	save.total_coins += run_coins
	if score > save.best:
		save.best = score
	save.save_data()
	music.play_menu()
	hud.show_game_over(score, save.best, run_coins)
	print("[CYBER DASH] fim de jogo — pontos %d, recorde %d, +%d moedas" % [score, save.best, run_coins])

func start_run() -> void:
	elapsed = 0.0
	s_player = 0.0
	current_speed = 11.5
	zone = 0
	score_float = 0.0
	score = 0
	run_coins = 0
	shield_timer = 0.0
	magnet_timer = 0.0
	double_timer = 0.0
	slow_timer = 0.0
	star_timer = 0.0
	player.reset()
	player.set_vehicle(save.selected_vehicle, GameData.SKIN_COLORS[save.selected_skin])
	track.set_district(0)
	spawner.start_run()
	state = State.PLAYING
	hud.show_hud()
	hud.show_district_banner(0)
	music.play_race()
	print("[CYBER DASH] corrida iniciada — veículo %s" % VehicleData.NAMES[save.selected_vehicle])

func to_menu() -> void:
	state = State.MENU
	music.play_menu()
	hud.show_menu(save)

func to_garage() -> void:
	state = State.GARAGE
	music.play_menu()
	hud.show_garage(save)

func pause_game() -> void:
	if state != State.PLAYING:
		return
	state = State.PAUSED
	music.stop_all()
	hud.show_pause()

func resume_game() -> void:
	if state != State.PAUSED:
		return
	state = State.PLAYING
	music.play_race()
	hud.show_hud()

func toggle_mute() -> void:
	save.muted = not save.muted
	save.save_data()
	music.set_muted(save.muted)
	hud.set_mute_label(save.muted)
	if save.muted:
		music.stop_all()
	elif state == State.PLAYING:
		music.play_race()
	else:
		music.play_menu()

func _on_vehicle_picked(index: int) -> void:
	if save.unlocked_vehicles[index]:
		save.selected_vehicle = index
		save.save_data()
		player.set_vehicle(index, GameData.SKIN_COLORS[save.selected_skin])
	elif save.total_coins >= VehicleData.PRICES[index]:
		save.total_coins -= VehicleData.PRICES[index]
		save.unlocked_vehicles[index] = true
		save.selected_vehicle = index
		save.save_data()
		player.set_vehicle(index, GameData.SKIN_COLORS[save.selected_skin])
	hud.refresh_garage()

func _on_skin_picked(index: int) -> void:
	if save.unlocked_skins[index]:
		save.selected_skin = index
		save.save_data()
		player.set_skin(GameData.SKIN_COLORS[index])
	elif save.total_coins >= GameData.SKIN_PRICES[index]:
		save.total_coins -= GameData.SKIN_PRICES[index]
		save.unlocked_skins[index] = true
		save.selected_skin = index
		save.save_data()
		player.set_skin(GameData.SKIN_COLORS[index])
	hud.refresh_garage()

func _process(delta: float) -> void:
	match state:
		State.SPLASH:
			splash_timer += delta
			_attract(delta, 3.5)
			if splash_timer > 2.0:
				to_menu()
		State.MENU, State.GARAGE:
			_attract(delta, 3.5)
		State.PLAYING:
			_tick_playing(delta)
		State.PAUSED, State.GAME_OVER:
			pass
	_update_camera(delta)
	if autotest:
		_autotest_tick(delta)

func _attract(delta: float, speed: float) -> void:
	s_player += speed * delta
	track.update_track(s_player, zone, delta, speed, false)
	player.update_player(delta, s_player, 12.0, elapsed, false, speed)

func _tick_playing(delta: float) -> void:
	elapsed += delta
	var factor: float = VehicleData.SPEED_FACTORS[save.selected_vehicle]
	current_speed = minf(23.0, 11.5 + elapsed * 0.11 + float(zone) * 0.55) * factor
	var world_speed := current_speed
	if slow_timer > 0.0:
		world_speed *= 0.55
	s_player += world_speed * delta
	score_float += delta * 10.0 * (2.0 if double_timer > 0.0 else 1.0)
	score = int(score_float)
	shield_timer = maxf(0.0, shield_timer - delta)
	magnet_timer = maxf(0.0, magnet_timer - delta)
	double_timer = maxf(0.0, double_timer - delta)
	slow_timer = maxf(0.0, slow_timer - delta)
	star_timer = maxf(0.0, star_timer - delta)
	var new_zone := mini(5, int(elapsed / 24.0))
	if new_zone != zone:
		zone = new_zone
		track.set_district(zone)
		hud.show_district_banner(zone)
	track.update_track(s_player, zone, delta, world_speed, true)
	player.update_player(delta, s_player, VehicleData.LANE_SPEEDS[save.selected_vehicle], elapsed, true, world_speed)
	spawner.update(delta)
	hud.update_hud(score, run_coins, zone, spawner.player_rank(), {
		0: shield_timer, 1: magnet_timer, 2: double_timer, 3: slow_timer, 4: star_timer,
	})

func _update_camera(delta: float) -> void:
	var cam_x := GameData.curve_x(s_player) + player.player_x * 0.55
	var target_pos := Vector3(cam_x, GameData.slope_y(s_player) + 6.8, GameData.PLAYER_Z + 10.2)
	camera.position = camera.position.lerp(target_pos, minf(1.0, delta * 4.0))
	var look := Vector3(GameData.curve_x(s_player + 12.0), GameData.slope_y(s_player + 12.0) + 0.6, GameData.PLAYER_Z - 12.0)
	camera.look_at(look, Vector3.UP)
	var speed_frac := clampf((current_speed - 11.5) / 11.5, 0.0, 1.0)
	camera.fov = lerpf(camera.fov, 66.0 + 12.0 * speed_frac, minf(1.0, delta * 2.0))
	var target_roll := clampf(-(GameData.LANES[player.lane] - player.player_x) * 0.02, -0.05, 0.05)
	camera_roll = lerpf(camera_roll, target_roll, minf(1.0, delta * 4.0))
	camera.rotate_object_local(Vector3.FORWARD, camera_roll)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if state == State.PLAYING:
			pause_game()
		elif state == State.PAUSED:
			resume_game()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key := event as InputEventKey
		if key.keycode == KEY_M:
			toggle_mute()
		if state != State.PLAYING:
			return
		match key.keycode:
			KEY_LEFT, KEY_A:
				player.move_lane(-1)
			KEY_RIGHT, KEY_D:
				player.move_lane(1)
			KEY_UP, KEY_W, KEY_SPACE:
				player.jump()
			KEY_F:
				spawner.shoot()
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			drag_start = touch.position
			drag_active = true
			if state == State.SPLASH:
				to_menu()
		else:
			if drag_active and state == State.PLAYING:
				var d := touch.position - drag_start
				if absf(d.x) > 60.0:
					player.move_lane(-1 if d.x < 0.0 else 1)
				elif d.y < -60.0:
					player.jump()
				elif d.length() < 24.0:
					player.jump()
			drag_active = false
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
			if state == State.SPLASH:
				to_menu()

func _autotest_tick(delta: float) -> void:
	if state == State.GAME_OVER:
		print("[AUTOTEST] corrida terminou (batida) em %.1fs — pontos %d, moedas %d" % [elapsed, score, run_coins])
		get_tree().quit(0)
		return
	if state != State.PLAYING:
		return
	# Bot simples: desvia do obstáculo mais próximo na faixa do jogador.
	var nearest = null
	var nearest_ahead := 999.0
	for o in spawner.obstacles:
		var ahead: float = float(o["s"]) - s_player
		if ahead > 0.0 and ahead < nearest_ahead and absf(float(o["x"]) - player.player_x) < 1.2:
			nearest = o
			nearest_ahead = ahead
	if nearest != null and nearest_ahead < 10.0:
		if bool(nearest["jumpable"]) and nearest_ahead < 5.5:
			player.jump()
		else:
			for lane in [0, 1, 2]:
				if lane == player.lane:
					continue
				var blocked := false
				for o2 in spawner.obstacles:
					var a2: float = float(o2["s"]) - s_player
					if a2 > 0.0 and a2 < 12.0 and absf(float(o2["x"]) - GameData.LANES[lane]) < 1.2:
						blocked = true
						break
				if not blocked:
					player.move_lane(lane - player.lane)
					break
	autotest_shoot_timer -= delta
	if autotest_shoot_timer <= 0.0:
		autotest_shoot_timer = 2.0
		spawner.shoot()
	if elapsed >= 30.0:
		print("[AUTOTEST] OK — 30s de corrida: pontos %d, moedas %d, obstáculos %d, pickups %d, rivais %d, projéteis %d, posição %dº, distrito %s" % [
			score, run_coins, spawner.obstacles.size(), spawner.pickups.size(),
			spawner.rivals.size(), spawner.projectiles.size(), spawner.player_rank(),
			GameData.DISTRICTS[zone],
		])
		get_tree().quit(0)
