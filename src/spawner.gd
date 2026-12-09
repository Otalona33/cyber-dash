class_name Spawner
extends Node3D

## Spawner: ondas de obstáculos, moedas, poderes, caixas de item,
## rivais estilo Mario Kart, projéteis e explosões.
## Tudo vive em coordenadas de pista (s = distância); a posição na
## tela deriva de s e de game.s_player (ver GameData.track_pos).

const OBS_LOW: int = 0
const OBS_TALL: int = 1
const OBS_MOVER: int = 2
const OBS_WALL: int = 3

const SPAWN_AHEAD: float = 35.0
const COIN_AHEAD: float = 28.0
const POWER_AHEAD: float = 39.0
const SHOOT_COOLDOWN: float = 0.35

var game = null
var rng := RandomNumberGenerator.new()
var spawn_timer: float = 0.7
var shoot_timer: float = 0.0

var obstacles: Array = []
var pickups: Array = []
var item_boxes: Array = []
var rivals: Array = []
var projectiles: Array = []
var bursts: Array = []

var low_mat: StandardMaterial3D = null
var tall_mat: StandardMaterial3D = null
var mover_mat: StandardMaterial3D = null
var wall_mat: StandardMaterial3D = null
var coin_mat: StandardMaterial3D = null
var stripe_mat: StandardMaterial3D = null
var label_font: FontFile = null

func _ready() -> void:
	rng.seed = 987654
	label_font = load("res://assets/fonts/chakra-petch-600.ttf") as FontFile
	low_mat = StandardMaterial3D.new()
	low_mat.albedo_texture = GameTextures.crate()
	low_mat.roughness = 0.7
	tall_mat = StandardMaterial3D.new()
	tall_mat.albedo_texture = GameTextures.hazard()
	tall_mat.roughness = 0.6
	mover_mat = StandardMaterial3D.new()
	mover_mat.albedo_color = Color(1.0, 0.55, 0.15)
	mover_mat.roughness = 0.5
	wall_mat = StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.85, 0.2, 0.75)
	wall_mat.roughness = 0.5
	coin_mat = StandardMaterial3D.new()
	coin_mat.albedo_color = Color(1.0, 0.77, 0.18)
	coin_mat.metallic = 0.7
	coin_mat.roughness = 0.25
	coin_mat.emission_enabled = true
	coin_mat.emission = Color(0.9, 0.65, 0.1)
	coin_mat.emission_energy_multiplier = 0.6
	stripe_mat = StandardMaterial3D.new()
	stripe_mat.emission_enabled = true
	stripe_mat.emission = Color(1.0, 0.3, 0.5)
	stripe_mat.emission_energy_multiplier = 2.0
	stripe_mat.albedo_color = Color(1.0, 0.3, 0.5)
	for i in range(4):
		bursts.append(_make_burst())

func _box(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m

func _make_label(text: String, size: int, color: Color) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = label_font
	l.font_size = size
	l.pixel_size = 0.01
	l.modulate = color
	l.outline_size = 8
	l.outline_modulate = Color(0.0, 0.0, 0.0, 0.9)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.shaded = false
	return l

func _make_burst() -> Dictionary:
	var root := Node3D.new()
	root.visible = false
	add_child(root)
	var parts: Array = []
	var vels: Array = []
	var mat := StandardMaterial3D.new()
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.6, 0.15)
	mat.emission_energy_multiplier = 2.5
	mat.albedo_color = Color(1.0, 0.6, 0.15)
	for i in range(8):
		var mi := MeshInstance3D.new()
		mi.mesh = _box(Vector3(0.18, 0.18, 0.18))
		mi.material_override = mat
		root.add_child(mi)
		parts.append(mi)
		vels.append(Vector3.ZERO)
	return {"root": root, "parts": parts, "vels": vels, "life": 0.0}

func _trigger_burst(pos: Vector3) -> void:
	for b in bursts:
		if float(b["life"]) > 0.0:
			continue
		b["life"] = 0.5
		var root: Node3D = b["root"]
		root.visible = true
		root.position = pos
		for i in range(8):
			(b["parts"][i] as MeshInstance3D).position = Vector3.ZERO
			(b["parts"][i] as MeshInstance3D).scale = Vector3.ONE
			b["vels"][i] = Vector3(rng.randf_range(-4.0, 4.0), rng.randf_range(1.0, 6.0), rng.randf_range(-4.0, 4.0))
		return

func _clear_array(arr: Array) -> void:
	for item in arr:
		var root: Node3D = item["root"]
		if is_instance_valid(root):
			root.queue_free()
	arr.clear()

func start_run() -> void:
	_clear_array(obstacles)
	_clear_array(pickups)
	_clear_array(item_boxes)
	_clear_array(rivals)
	_clear_array(projectiles)
	spawn_timer = 0.7
	shoot_timer = 0.0
	_spawn_rivals()

func _spawn_rivals() -> void:
	# 3 rivais: kart, compacto e esportivo, com marcas fictícias.
	var defs := [
		{"vehicle": 1, "brand": "TUCANO", "s": 14.0, "lane": 0, "base": 0.94},
		{"vehicle": 2, "brand": "BRISA MOTORS", "s": 22.0, "lane": 2, "base": 1.0},
		{"vehicle": 3, "brand": "FALCÃO", "s": 30.0, "lane": 1, "base": 1.05},
	]
	var skins: Array[Color] = [Color(1.0, 0.35, 0.58), Color(0.12, 0.95, 0.8), Color(1.0, 0.72, 0.2)]
	for i in range(3):
		var d: Dictionary = defs[i]
		var root := Node3D.new()
		add_child(root)
		var vehicle := VehicleFactory.build_vehicle(int(d["vehicle"]), skins[i])
		root.add_child(vehicle)
		var label := _make_label(String(d["brand"]), 32, Color(1.0, 1.0, 1.0, 0.9))
		label.position = Vector3(0.0, 1.7, 0.0)
		root.add_child(label)
		var shadow := VehicleFactory.build_shadow_disc(0.95)
		shadow.position = Vector3(0.0, -0.40, 0.0)
		root.add_child(shadow)
		rivals.append({
			"root": root, "vehicle": vehicle, "s": float(d["s"]),
			"lane": int(d["lane"]), "lane_x": GameData.LANES[int(d["lane"])],
			"base": float(d["base"]), "spin": 0.0, "lane_timer": rng.randf_range(1.5, 3.0),
		})

func player_rank() -> int:
	var rank := 1
	for r in rivals:
		if float(r["s"]) > game.s_player + 0.5:
			rank += 1
	return rank

func shoot() -> void:
	if game == null or not game.is_playing():
		return
	if shoot_timer > 0.0:
		return
	shoot_timer = SHOOT_COOLDOWN
	var root := Node3D.new()
	add_child(root)
	var mat := StandardMaterial3D.new()
	mat.emission_enabled = true
	mat.emission = Color(0.2, 0.95, 1.0)
	mat.emission_energy_multiplier = 3.0
	mat.albedo_color = Color(0.2, 0.95, 1.0)
	var bolt := MeshInstance3D.new()
	bolt.mesh = _box(Vector3(0.16, 0.16, 0.9))
	bolt.material_override = mat
	root.add_child(bolt)
	var glow := MeshInstance3D.new()
	glow.mesh = _box(Vector3(0.3, 0.3, 0.3))
	glow.material_override = mat
	root.add_child(glow)
	projectiles.append({
		"root": root, "s": game.s_player + 2.0,
		"lane_x": game.player.player_x,
	})

func _spawn_obstacle(type: int, lane: int, s: float, free_lane: int = -1) -> void:
	var root := Node3D.new()
	add_child(root)
	var body: MeshInstance3D = null
	var jumpable := false
	var x := GameData.LANES[lane]
	var y := 0.0
	match type:
		OBS_LOW:
			body = MeshInstance3D.new()
			body.mesh = _box(Vector3(1.35, 0.82, 0.95))
			body.material_override = low_mat
			body.position = Vector3(0.0, 0.42, 0.0)
			y = 0.42
			jumpable = true
		OBS_TALL:
			body = MeshInstance3D.new()
			body.mesh = _box(Vector3(1.2, 2.8, 0.9))
			body.material_override = tall_mat
			body.position = Vector3(0.0, 1.4, 0.0)
			y = 1.4
		OBS_MOVER:
			body = MeshInstance3D.new()
			body.mesh = _box(Vector3(1.2, 2.8, 0.9))
			body.material_override = mover_mat
			body.position = Vector3(0.0, 1.4, 0.0)
			y = 1.4
			x = 0.0
		OBS_WALL:
			body = MeshInstance3D.new()
			body.mesh = _box(Vector3(4.4, 2.8, 0.9))
			body.material_override = wall_mat
			var first := (free_lane + 1) % 3
			var second := (free_lane + 2) % 3
			x = (GameData.LANES[first] + GameData.LANES[second]) * 0.5
			body.position = Vector3(0.0, 1.4, 0.0)
			y = 1.4
	root.add_child(body)
	var stripe := MeshInstance3D.new()
	stripe.mesh = _box(Vector3(1.0, 0.12, 0.95) if type == OBS_LOW else Vector3(1.0, 0.14, 0.95))
	stripe.material_override = stripe_mat
	stripe.position = Vector3(0.0, 0.88 if type == OBS_LOW else 2.86, 0.0)
	if type == OBS_WALL:
		stripe.scale = Vector3(4.2, 1.0, 1.0)
	root.add_child(stripe)
	var shadow := VehicleFactory.build_shadow_disc(0.9 if type != OBS_WALL else 2.6)
	shadow.position = Vector3(0.0, -0.40, 0.0)
	root.add_child(shadow)
	obstacles.append({
		"type": type, "lane": free_lane if type == OBS_WALL else lane,
		"root": root, "x": x, "y": y, "jumpable": jumpable,
		"phase": rng.randf() * 6.28, "s": s, "free_lane": free_lane,
	})

func _spawn_pickup(kind: int, lane: int, s: float) -> void:
	var root := Node3D.new()
	add_child(root)
	if kind == GameData.POWER_COIN:
		var coin := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.32
		cyl.bottom_radius = 0.32
		cyl.height = 0.08
		cyl.radial_segments = 18
		coin.mesh = cyl
		coin.material_override = coin_mat
		coin.rotation.x = PI * 0.5
		root.add_child(coin)
	else:
		var sphere := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.39
		sm.height = 0.78
		sphere.mesh = sm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = GameData.POWER_COLORS[kind]
		mat.emission_enabled = true
		mat.emission = GameData.POWER_COLORS[kind]
		mat.emission_energy_multiplier = 1.8
		sphere.material_override = mat
		root.add_child(sphere)
		var label := _make_label(GameData.POWER_LABELS[kind], 40, Color.WHITE)
		root.add_child(label)
	pickups.append({"kind": kind, "lane": lane, "root": root, "s": s, "spin": 0.0, "x": GameData.LANES[lane]})

func _spawn_item_box(lane: int, s: float) -> void:
	var root := Node3D.new()
	add_child(root)
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.2, 0.9, 1.0, 0.55)
	mat.emission_enabled = true
	mat.emission = Color(0.2, 0.9, 1.0)
	mat.emission_energy_multiplier = 1.5
	var box := MeshInstance3D.new()
	box.mesh = _box(Vector3(0.9, 0.9, 0.9))
	box.material_override = mat
	root.add_child(box)
	var label := _make_label("?", 64, Color.WHITE)
	root.add_child(label)
	item_boxes.append({"root": root, "s": s, "lane": lane, "spin": 0.0})

func _spawn_wave() -> void:
	var safe_lane := 0
	var roll := rng.randf()
	var elapsed: float = game.elapsed
	var base_s: float = game.s_player + SPAWN_AHEAD
	if roll < 0.18 and elapsed > 35.0:
		safe_lane = rng.randi_range(0, 2)
		_spawn_obstacle(OBS_WALL, safe_lane, base_s, safe_lane)
	elif roll < 0.36 and elapsed > 15.0:
		_spawn_obstacle(OBS_MOVER, 1, base_s)
		safe_lane = rng.randi_range(0, 2)
	elif roll < 0.58 and elapsed > 20.0:
		var first := rng.randi_range(0, 2)
		var second := (first + 1 + rng.randi_range(0, 1)) % 3
		var third := 3 - first - second
		_spawn_obstacle(OBS_LOW, first, base_s)
		_spawn_obstacle(OBS_LOW, second, base_s + 6.5)
		_spawn_obstacle(OBS_LOW, third, base_s + 13.0)
		safe_lane = (first + 1 + rng.randi_range(0, 1)) % 3
	else:
		var blocked := rng.randi_range(0, 2)
		if rng.randf() < 0.38:
			_spawn_obstacle(OBS_TALL, blocked, base_s)
		else:
			_spawn_obstacle(OBS_LOW, blocked, base_s)
		if elapsed > 30.0 and rng.randf() < 0.30:
			var blocked2 := (blocked + 1 + rng.randi_range(0, 1)) % 3
			if rng.randf() < 0.38:
				_spawn_obstacle(OBS_TALL, blocked2, base_s)
			else:
				_spawn_obstacle(OBS_LOW, blocked2, base_s)
			safe_lane = 3 - blocked - blocked2
		else:
			safe_lane = (blocked + 1 + rng.randi_range(0, 1)) % 3
	for i in range(4):
		_spawn_pickup(GameData.POWER_COIN, safe_lane, game.s_player + COIN_AHEAD + float(i) * 2.4)
	if rng.randf() < 0.17:
		var kind := rng.randi_range(1, 5)
		_spawn_pickup(kind, safe_lane, game.s_player + POWER_AHEAD)
	if rng.randf() < 0.12:
		_spawn_item_box(rng.randi_range(0, 2), game.s_player + POWER_AHEAD + 4.0)
	spawn_timer = maxf(0.78, 1.2 - elapsed * 0.0025) + rng.randf() * 0.32

func _destroy_obstacle(index: int, award: bool) -> void:
	var o: Dictionary = obstacles[index]
	var root: Node3D = o["root"]
	_trigger_burst(root.position)
	root.queue_free()
	obstacles.remove_at(index)
	if award:
		game.add_score(25)

func update(delta: float) -> void:
	if game == null:
		return
	shoot_timer = maxf(0.0, shoot_timer - delta)
	if not game.is_playing():
		return
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		_spawn_wave()
	_update_obstacles(delta)
	_update_pickups(delta)
	_update_item_boxes(delta)
	_update_rivals(delta)
	_update_projectiles(delta)
	_update_bursts(delta)

func _update_obstacles(delta: float) -> void:
	var i := obstacles.size() - 1
	while i >= 0:
		var o: Dictionary = obstacles[i]
		var s: float = o["s"]
		var ahead: float = s - game.s_player
		if ahead < -5.0:
			(o["root"] as Node3D).queue_free()
			obstacles.remove_at(i)
			i -= 1
			continue
		var x: float = o["x"]
		if int(o["type"]) == OBS_MOVER:
			x = sin(game.elapsed * 1.9 + float(o["phase"])) * 2.1
			o["x"] = x
		var pos := GameData.track_pos(s, x, game.s_player)
		(o["root"] as Node3D).position = Vector3(pos.x, GameData.slope_y(s) + 0.0, pos.z)
		# Colisão.
		var hit := false
		if int(o["type"]) == OBS_WALL:
			hit = game.player.lane != int(o["lane"])
		elif int(o["type"]) == OBS_MOVER:
			hit = absf(game.player.player_x - x) < 1.05
		else:
			hit = int(o["lane"]) == game.player.lane
		if absf(ahead) < 0.78 and hit and not (bool(o["jumpable"]) and game.player.player_y > 0.88):
			if game.star_timer > 0.0:
				_destroy_obstacle(i, true)
			elif game.shield_timer > 0.0:
				game.shield_timer = 0.0
				_destroy_obstacle(i, false)
			else:
				game.crash()
				return
		i -= 1

func _update_pickups(delta: float) -> void:
	var i := pickups.size() - 1
	while i >= 0:
		var p: Dictionary = pickups[i]
		var s: float = p["s"]
		var ahead: float = s - game.s_player
		if ahead < -5.0:
			(p["root"] as Node3D).queue_free()
			pickups.remove_at(i)
			i -= 1
			continue
		var x: float = p["x"]
		if int(p["kind"]) == GameData.POWER_COIN and game.magnet_timer > 0.0 and ahead < 10.0 and absf(int(p["lane"]) - game.player.lane) <= 1:
			x = lerpf(x, game.player.player_x, delta * 5.0)
			p["x"] = x
		var y := 0.95 if int(p["kind"]) == GameData.POWER_COIN else 1.25
		var root: Node3D = p["root"]
		var pos := GameData.track_pos(s, x, game.s_player)
		root.position = Vector3(pos.x, GameData.slope_y(s) + y, pos.z)
		p["spin"] = float(p["spin"]) + (220.0 if int(p["kind"]) == GameData.POWER_COIN else 100.0) * delta
		root.rotation.y = deg_to_rad(float(p["spin"]))
		var reach := 1.65 if (game.magnet_timer > 0.0 and int(p["kind"]) == GameData.POWER_COIN) else 0.85
		if absf(ahead) < reach and absf(x - game.player.player_x) < 0.85:
			game.collect(int(p["kind"]))
			root.queue_free()
			pickups.remove_at(i)
		i -= 1

func _update_item_boxes(delta: float) -> void:
	var i := item_boxes.size() - 1
	while i >= 0:
		var b: Dictionary = item_boxes[i]
		var s: float = b["s"]
		var ahead: float = s - game.s_player
		if ahead < -5.0:
			(b["root"] as Node3D).queue_free()
			item_boxes.remove_at(i)
			i -= 1
			continue
		var root: Node3D = b["root"]
		var pos := GameData.track_pos(s, GameData.LANES[int(b["lane"])], game.s_player)
		root.position = Vector3(pos.x, GameData.slope_y(s) + 1.25 + sin(game.elapsed * 3.0) * 0.15, pos.z)
		b["spin"] = float(b["spin"]) + 100.0 * delta
		root.rotation.y = deg_to_rad(float(b["spin"]))
		if absf(ahead) < 0.9 and absf(GameData.LANES[int(b["lane"])] - game.player.player_x) < 0.9:
			game.collect(rng.randi_range(1, 5))
			root.queue_free()
			item_boxes.remove_at(i)
		i -= 1

func _update_rivals(delta: float) -> void:
	for r in rivals:
		var s: float = r["s"]
		# Rubber-banding leve: atrás acelera, na frente desacelera.
		var gap: float = s - game.s_player
		var factor: float = r["base"]
		if gap > 25.0:
			factor *= 0.85
		elif gap < -8.0:
			factor *= 1.2
		if float(r["spin"]) > 0.0:
			r["spin"] = float(r["spin"]) - delta
			factor *= 0.3
		s += game.current_speed * factor * delta
		s = clampf(s, game.s_player - 12.0, game.s_player + 32.0)
		r["s"] = s
		# Troca de faixa de vez em quando.
		r["lane_timer"] = float(r["lane_timer"]) - delta
		if float(r["lane_timer"]) <= 0.0:
			r["lane_timer"] = rng.randf_range(2.0, 4.0)
			r["lane"] = rng.randi_range(0, 2)
		var target_x: float = GameData.LANES[int(r["lane"])]
		r["lane_x"] = lerpf(float(r["lane_x"]), target_x, minf(1.0, delta * 4.0))
		var root: Node3D = r["root"]
		var pos := GameData.track_pos(s, float(r["lane_x"]), game.s_player)
		root.position = Vector3(pos.x, GameData.slope_y(s) + 0.42, pos.z)
		if float(r["spin"]) > 0.0:
			root.rotation.y += 12.0 * delta
		else:
			root.rotation.y = lerpf(root.rotation.y, 0.0, minf(1.0, delta * 4.0))
		VehicleFactory.spin_wheels(r["vehicle"], game.current_speed * factor * delta / 0.36)

func _update_projectiles(delta: float) -> void:
	var i := projectiles.size() - 1
	while i >= 0:
		var pr: Dictionary = projectiles[i]
		var s: float = pr["s"]
		s += (game.current_speed + 45.0) * delta
		pr["s"] = s
		var ahead: float = s - game.s_player
		if ahead > 60.0:
			(pr["root"] as Node3D).queue_free()
			projectiles.remove_at(i)
			i -= 1
			continue
		var root: Node3D = pr["root"]
		var pos := GameData.track_pos(s, float(pr["lane_x"]), game.s_player)
		root.position = Vector3(pos.x, GameData.slope_y(s) + 0.5, pos.z)
		var hit_something := false
		# Acerta obstáculos.
		for j in range(obstacles.size() - 1, -1, -1):
			var o: Dictionary = obstacles[j]
			var ox: float = o["x"]
			if absf(float(pr["lane_x"]) - ox) < 1.0 and absf(s - float(o["s"])) < 1.2:
				_destroy_obstacle(j, true)
				hit_something = true
				break
		# Acerta rivais (rodopio).
		if not hit_something:
			for r in rivals:
				if absf(float(pr["lane_x"]) - float(r["lane_x"])) < 1.0 and absf(s - float(r["s"])) < 1.5:
					r["spin"] = 2.0
					hit_something = true
					break
		if hit_something:
			root.queue_free()
			projectiles.remove_at(i)
		i -= 1

func _update_bursts(delta: float) -> void:
	for b in bursts:
		var life: float = b["life"]
		if life <= 0.0:
			continue
		life -= delta
		b["life"] = life
		var root: Node3D = b["root"]
		if life <= 0.0:
			root.visible = false
			continue
		for j in range(8):
			var part: MeshInstance3D = b["parts"][j]
			var v: Vector3 = b["vels"][j]
			v.y -= 12.0 * delta
			b["vels"][j] = v
			part.position += v * delta
			part.scale = Vector3.ONE * clampf(life * 2.0, 0.05, 1.0)
