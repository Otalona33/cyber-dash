class_name Track
extends Node3D

## Pista do Cyber Dash: fita de asfalto com curvas e ladeiras,
## trilhos de neon, marcas de faixa, prédios com janelas acesas,
## arcos de neon e rastros de velocidade. Tudo segue a função de
## curva/ladeira de GameData em função da distância s.

const SEG_LEN: float = 2.0
const SEG_COUNT: int = 62
const BEHIND: float = 14.0
const MARK_COUNT: int = 72
const MARK_SPAN: float = 72.0
const BUILDING_COUNT: int = 36
const BUILDING_SPAN: float = 84.6
const ARCH_COUNT: int = 4
const ARCH_SPACING: float = 45.0
const STREAK_COUNT: int = 24

var environment: Environment = null
var sky_mat: ProceduralSkyMaterial = null
var road_mesh: ArrayMesh = null
var rail_mesh_l: ArrayMesh = null
var rail_mesh_r: ArrayMesh = null
var rail_mat: StandardMaterial3D = null
var arch_mat: StandardMaterial3D = null
var mark_mat: StandardMaterial3D = null
var marks: Array = []
var buildings: Array = []
var arches: Array = []
var streaks: Array = []
var zone: int = 0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 20261209
	_build_road()
	_build_marks()
	_build_buildings()
	_build_arches()
	_build_streaks()

func setup(env: Environment) -> void:
	if env == null:
		env = Environment.new()
	environment = env
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky_mat = ProceduralSkyMaterial.new()
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.7
	environment.fog_enabled = true
	environment.fog_mode = Environment.FOG_MODE_DEPTH
	environment.fog_depth_begin = 25.0
	environment.fog_depth_end = 95.0
	environment.glow_enabled = true
	environment.glow_intensity = 0.5
	environment.glow_bloom = 0.1
	set_district(0)

func set_district(p_zone: int) -> void:
	zone = p_zone
	var sky_c: Color = GameData.SKY_COLORS[zone]
	var neon: Color = GameData.NEON_COLORS[zone]
	if sky_mat != null:
		sky_mat.sky_top_color = sky_c.lightened(0.25)
		sky_mat.sky_horizon_color = sky_c.lerp(neon, 0.35).lightened(0.1)
		sky_mat.ground_bottom_color = Color(0.005, 0.005, 0.015)
		sky_mat.ground_horizon_color = sky_c.darkened(0.4)
	if environment != null:
		environment.fog_light_color = sky_c
	if rail_mat != null:
		rail_mat.emission = neon
		rail_mat.albedo_color = neon
	if arch_mat != null:
		arch_mat.emission = neon
		arch_mat.albedo_color = neon
	for b in buildings:
		(b["strip_mat"] as StandardMaterial3D).emission = neon
		(b["strip_mat"] as StandardMaterial3D).albedo_color = neon

static func _curve_tangent(s: float) -> float:
	# Derivada de curve_x(s): ângulo da tangente da pista.
	return atan(6.0 * 0.009 * cos(s * 0.009) + 3.0 * 0.02 * cos(s * 0.02 + 1.7))

func _ribbon_arrays(s_player: float, half_width: float, y_offset: float, uv_v_scale: float) -> Array:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for i in range(SEG_COUNT + 1):
		var s := s_player - BEHIND + float(i) * SEG_LEN
		var cx := GameData.curve_x(s)
		var y := GameData.slope_y(s) + y_offset
		var z := GameData.PLAYER_Z + BEHIND - float(i) * SEG_LEN
		verts.append(Vector3(cx - half_width, y, z))
		verts.append(Vector3(cx + half_width, y, z))
		normals.append(Vector3.UP)
		normals.append(Vector3.UP)
		uvs.append(Vector2(0.0, s * uv_v_scale))
		uvs.append(Vector2(1.0, s * uv_v_scale))
		if i < SEG_COUNT:
			var a := i * 2
			indices.append_array([a, a + 1, a + 2, a + 1, a + 3, a + 2])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	return arrays

func _build_road() -> void:
	var road_mat := StandardMaterial3D.new()
	road_mat.albedo_texture = GameTextures.asphalt()
	road_mat.albedo_color = Color(1.0, 1.0, 1.0)
	road_mat.roughness = 0.9
	road_mesh = ArrayMesh.new()
	var road_mi := MeshInstance3D.new()
	road_mi.name = "Road"
	road_mi.mesh = road_mesh
	road_mi.material_override = road_mat
	add_child(road_mi)
	rail_mat = StandardMaterial3D.new()
	rail_mat.emission_enabled = true
	rail_mat.emission = GameData.NEON_COLORS[0]
	rail_mat.emission_energy_multiplier = 2.0
	rail_mat.albedo_color = GameData.NEON_COLORS[0]
	rail_mesh_l = ArrayMesh.new()
	rail_mesh_r = ArrayMesh.new()
	var rail_l := MeshInstance3D.new()
	rail_l.name = "RailL"
	rail_l.mesh = rail_mesh_l
	rail_l.material_override = rail_mat
	add_child(rail_l)
	var rail_r := MeshInstance3D.new()
	rail_r.name = "RailR"
	rail_r.mesh = rail_mesh_r
	rail_r.material_override = rail_mat
	add_child(rail_r)

func _rebuild_ribbons(s_player: float) -> void:
	road_mesh.clear_surfaces()
	road_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _ribbon_arrays(s_player, GameData.ROAD_HALF_WIDTH, -0.28, 0.25))
	rail_mesh_l.clear_surfaces()
	rail_mesh_l.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _ribbon_arrays_offset(s_player, -4.45, 0.125, 0.0))
	rail_mesh_r.clear_surfaces()
	rail_mesh_r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _ribbon_arrays_offset(s_player, 4.45, 0.125, 0.0))

func _ribbon_arrays_offset(s_player: float, x_center: float, half_width: float, y_offset: float) -> Array:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for i in range(SEG_COUNT + 1):
		var s := s_player - BEHIND + float(i) * SEG_LEN
		var cx := GameData.curve_x(s) + x_center
		var y := GameData.slope_y(s) + 0.02 + y_offset
		var z := GameData.PLAYER_Z + BEHIND - float(i) * SEG_LEN
		verts.append(Vector3(cx - half_width, y, z))
		verts.append(Vector3(cx + half_width, y, z))
		normals.append(Vector3.UP)
		normals.append(Vector3.UP)
		uvs.append(Vector2(0.0, s * 0.25))
		uvs.append(Vector2(1.0, s * 0.25))
		if i < SEG_COUNT:
			var a := i * 2
			indices.append_array([a, a + 1, a + 2, a + 1, a + 3, a + 2])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	return arrays

func _build_marks() -> void:
	mark_mat = StandardMaterial3D.new()
	mark_mat.albedo_color = Color(0.18, 0.28, 0.42)
	mark_mat.roughness = 0.7
	var box := BoxMesh.new()
	box.size = Vector3(0.07, 0.04, 1.25)
	for i in range(MARK_COUNT):
		var mi := MeshInstance3D.new()
		mi.mesh = box
		mi.material_override = mark_mat
		add_child(mi)
		var line_x := -1.05 if i % 2 == 0 else 1.05
		marks.append({"mi": mi, "s": -60.0 + float(i / 2) * 2.0, "x": line_x})

func _randomize_building(b: Dictionary) -> void:
	b["w"] = 1.4 + rng.randf() * GameData.ZONE_W_MAX[zone]
	b["h"] = GameData.ZONE_H_MIN[zone] + rng.randf() * (GameData.ZONE_H_MAX[zone] - GameData.ZONE_H_MIN[zone])
	b["d"] = 2.2 + rng.randf() * 3.8
	b["x"] = float(b["side"]) * (6.2 + rng.randf() * 5.0)
	var tint := 0.85 + rng.randf() * 0.15
	b["base"] = Color(tint, tint, tint, 1.0)
	(b["body_mat"] as StandardMaterial3D).uv1_scale = Vector3(1.0, maxf(1.0, float(b["h"]) / 8.0), 1.0)

func _build_buildings() -> void:
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	var strip_box := BoxMesh.new()
	strip_box.size = Vector3.ONE
	for i in range(BUILDING_COUNT):
		var side := -1 if i % 2 == 0 else 1
		var body_mat := StandardMaterial3D.new()
		body_mat.albedo_texture = GameTextures.windows()
		body_mat.roughness = 0.85
		var strip_mat := StandardMaterial3D.new()
		strip_mat.emission_enabled = true
		strip_mat.emission = GameData.NEON_COLORS[0]
		strip_mat.emission_energy_multiplier = 2.0
		strip_mat.albedo_color = GameData.NEON_COLORS[0]
		var body := MeshInstance3D.new()
		body.mesh = box
		body.material_override = body_mat
		add_child(body)
		var strip := MeshInstance3D.new()
		strip.mesh = strip_box
		strip.material_override = strip_mat
		add_child(strip)
		var b := {
			"body": body, "strip": strip, "body_mat": body_mat, "strip_mat": strip_mat,
			"s": -72.0 + float(i / 2) * 4.7 + (0.0 if side < 0 else 2.5),
			"side": side, "w": 2.0, "h": 10.0, "d": 3.0, "x": 8.0,
			"base": Color(0.9, 0.9, 0.9),
		}
		_randomize_building(b)
		buildings.append(b)

func _place_building(b: Dictionary, s_player: float) -> void:
	var s: float = b["s"]
	var cx := GameData.curve_x(s)
	var y := GameData.slope_y(s)
	var z := GameData.PLAYER_Z - (s - s_player)
	var w: float = b["w"]
	var h: float = b["h"]
	var d: float = b["d"]
	var x: float = b["x"]
	var side: int = b["side"]
	var tangent := _curve_tangent(s)
	(b["body"] as MeshInstance3D).position = Vector3(cx + x, y + h * 0.5 - 0.12, z)
	(b["body"] as MeshInstance3D).scale = Vector3(w, h, d)
	(b["body"] as MeshInstance3D).rotation.y = tangent
	(b["body_mat"] as StandardMaterial3D).albedo_color = b["base"]
	var strip_h := h * 0.42
	(b["strip"] as MeshInstance3D).position = Vector3(cx + x - float(side) * w * 0.25, y + h * 0.5, z + d * 0.51)
	(b["strip"] as MeshInstance3D).scale = Vector3(0.1, strip_h, 0.06)
	(b["strip"] as MeshInstance3D).rotation.y = tangent

func _build_arches() -> void:
	arch_mat = StandardMaterial3D.new()
	arch_mat.emission_enabled = true
	arch_mat.emission = GameData.NEON_COLORS[0]
	arch_mat.emission_energy_multiplier = 2.2
	arch_mat.albedo_color = GameData.NEON_COLORS[0]
	for i in range(ARCH_COUNT):
		var root := Node3D.new()
		root.name = "Arch%d" % i
		add_child(root)
		var post_l := MeshInstance3D.new()
		post_l.mesh = _box_mesh(Vector3(0.3, 6.5, 0.3))
		post_l.position = Vector3(-4.6, 3.25, 0.0)
		post_l.material_override = arch_mat
		root.add_child(post_l)
		var post_r := MeshInstance3D.new()
		post_r.mesh = _box_mesh(Vector3(0.3, 6.5, 0.3))
		post_r.position = Vector3(4.6, 3.25, 0.0)
		post_r.material_override = arch_mat
		root.add_child(post_r)
		var beam := MeshInstance3D.new()
		beam.mesh = _box_mesh(Vector3(9.8, 0.4, 0.4))
		beam.position = Vector3(0.0, 6.5, 0.0)
		beam.material_override = arch_mat
		root.add_child(beam)
		arches.append({"root": root, "s": 20.0 + float(i) * ARCH_SPACING})

func _box_mesh(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m

func _build_streaks() -> void:
	var streak_mat := StandardMaterial3D.new()
	streak_mat.emission_enabled = true
	streak_mat.emission = Color(0.6, 0.95, 1.0)
	streak_mat.emission_energy_multiplier = 1.6
	streak_mat.albedo_color = Color(0.6, 0.95, 1.0)
	var box := _box_mesh(Vector3(0.05, 0.05, 1.6))
	for i in range(STREAK_COUNT):
		var mi := MeshInstance3D.new()
		mi.mesh = box
		mi.material_override = streak_mat
		add_child(mi)
		streaks.append({
			"mi": mi,
			"x": rng.randf_range(-6.0, 6.0),
			"y": rng.randf_range(0.5, 6.5),
			"z": rng.randf_range(-40.0, 10.0),
		})

func update_track(s_player: float, p_zone: int, delta: float, world_speed: float, active: bool) -> void:
	if p_zone != zone:
		set_district(p_zone)
	_rebuild_ribbons(s_player)
	# Marcas de faixa.
	for m in marks:
		var s: float = m["s"]
		if s < s_player - 12.0:
			s += MARK_SPAN
			m["s"] = s
		var mi: MeshInstance3D = m["mi"]
		mi.position = Vector3(GameData.curve_x(s) + float(m["x"]), GameData.slope_y(s) - 0.06, GameData.PLAYER_Z - (s - s_player))
		mi.rotation.y = _curve_tangent(s)
	# Prédios.
	for b in buildings:
		var s: float = b["s"]
		if s < s_player - 17.0:
			s += BUILDING_SPAN
			b["s"] = s
			_randomize_building(b)
		_place_building(b, s_player)
	# Arcos de neon.
	for a in arches:
		var s: float = a["s"]
		if s < s_player - 10.0:
			s += ARCH_SPACING * ARCH_COUNT
			a["s"] = s
		var root: Node3D = a["root"]
		root.position = Vector3(GameData.curve_x(s), GameData.slope_y(s), GameData.PLAYER_Z - (s - s_player))
		root.rotation.y = _curve_tangent(s)
	# Rastros de velocidade (só com o mundo em movimento).
	if active:
		var cx := GameData.curve_x(s_player)
		for st in streaks:
			var mi: MeshInstance3D = st["mi"]
			var z: float = st["z"] + world_speed * 2.5 * delta
			if z > 12.0:
				z -= 55.0
				st["x"] = rng.randf_range(-6.0, 6.0)
				st["y"] = rng.randf_range(0.5, 6.5)
			st["z"] = z
			mi.position = Vector3(cx + float(st["x"]), float(st["y"]), z)
			mi.visible = true
	else:
		for st in streaks:
			(st["mi"] as MeshInstance3D).visible = false
