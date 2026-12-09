class_name VehicleFactory
extends RefCounted

## Constrói veículos detalhados a partir de primitivas do Godot.
## Cada veículo tem silhueta própria e detalhes visíveis de longe:
## rodas com calota, aerofólio, cabine/cockpit com vidro, faróis,
## faixa de neon, escapamento e materiais com brilho.
## Marcas fictícias (ver VehicleData). A frente do veículo é -Z.

# --- Materiais base ---
static func _mat(color: Color, metallic: float = 0.0, roughness: float = 0.6) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	return m

static func _glow(color: Color, energy: float = 2.5) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	return m

static func _body_mat(skin: Color) -> StandardMaterial3D:
	return _mat(skin, 0.55, 0.35)

static func _glass_mat() -> StandardMaterial3D:
	return _mat(Color(0.05, 0.12, 0.30), 0.9, 0.08)

static func _dark_mat() -> StandardMaterial3D:
	return _mat(Color(0.05, 0.05, 0.08), 0.3, 0.6)

static func _tire_mat() -> StandardMaterial3D:
	return _mat(Color(0.03, 0.03, 0.04), 0.0, 0.95)

static func _hub_mat() -> StandardMaterial3D:
	return _mat(Color(0.78, 0.81, 0.88), 0.9, 0.25)

static func _chrome_mat() -> StandardMaterial3D:
	return _mat(Color(0.85, 0.9, 1.0), 1.0, 0.15)

static func _accent_mat() -> StandardMaterial3D:
	return _mat(Color(0.24, 0.91, 1.0), 0.6, 0.3)

# --- Malhas ---
static func _box(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m

static func _sphere(radius: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	m.radial_segments = 24
	m.rings = 16
	return m

static func _cyl(top_radius: float, bottom_radius: float, height: float) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top_radius
	m.bottom_radius = bottom_radius
	m.height = height
	m.radial_segments = 20
	return m

static func _torus(inner_radius: float, outer_radius: float) -> TorusMesh:
	var m := TorusMesh.new()
	m.inner_radius = inner_radius
	m.outer_radius = outer_radius
	m.rings = 12
	m.ring_segments = 24
	return m

static func _part(parent: Node3D, mesh: Mesh, pos: Vector3, material: Material, rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	mi.material_override = material
	parent.add_child(mi)
	return mi

# Uma roda completa (pneu + calota) num nó próprio, para girar no eixo X.
static func _wheel(parent: Node3D, pos: Vector3, radius: float, width: float) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	parent.add_child(root)
	var tire := _part(root, _cyl(radius, radius, width), Vector3.ZERO, _tire_mat(), Vector3(0.0, 0.0, PI * 0.5))
	tire.name = "Tire"
	var hub := _part(root, _cyl(radius * 0.55, radius * 0.55, width + 0.02), Vector3.ZERO, _hub_mat(), Vector3(0.0, 0.0, PI * 0.5))
	hub.name = "Hub"
	return root

static func build_shadow_disc(radius: float = 0.95) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _cyl(radius, radius, 0.02)
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.0, 0.0, 0.0, 0.45)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.material_override = m
	return mi

## Constrói o veículo indicado (0 = nave, 1 = kart, 2 = compacto, 3 = esportivo).
## Devolve o Node3D raiz, com metadados "wheels" (Array[Node3D]) e
## "body_mats" (Array[StandardMaterial3D] tingidos com a cor da pintura).
static func build_vehicle(vehicle_id: int, skin: Color) -> Node3D:
	var root := Node3D.new()
	root.name = "Vehicle"
	var wheels: Array[Node3D] = []
	var body_mats: Array[StandardMaterial3D] = []
	match vehicle_id:
		0:
			_build_ship(root, skin, wheels, body_mats)
		1:
			_build_kart(root, skin, wheels, body_mats)
		2:
			_build_compact(root, skin, wheels, body_mats)
		_:
			_build_sport(root, skin, wheels, body_mats)
	root.set_meta("wheels", wheels)
	root.set_meta("body_mats", body_mats)
	return root

static func set_skin(root: Node3D, skin: Color) -> void:
	if not root.has_meta("body_mats"):
		return
	for m in root.get_meta("body_mats"):
		(m as StandardMaterial3D).albedo_color = skin

static func spin_wheels(root: Node3D, angle: float) -> void:
	if not root.has_meta("wheels"):
		return
	for w in root.get_meta("wheels"):
		(w as Node3D).rotation.x += angle

# --- Nave "Cometa" (ÓRBITA) ---
static func _build_ship(root: Node3D, skin: Color, wheels: Array[Node3D], body_mats: Array[StandardMaterial3D]) -> void:
	var body := _body_mat(skin)
	body_mats.append(body)
	var glass := _glass_mat()
	var accent := _accent_mat()
	var dark := _dark_mat()
	var glow_cyan := _glow(Color(0.2, 0.95, 1.0))
	var glow_white := _glow(Color(1.0, 0.95, 0.8))
	# Fuselagem alongada + nariz pontudo.
	_part(root, _sphere(0.5), Vector3(0.0, 0.05, 0.1), body, Vector3.ZERO, Vector3(0.95, 0.34, 1.5))
	_part(root, _cyl(0.0, 0.40, 0.95), Vector3(0.0, 0.05, -1.15), body, Vector3(-PI * 0.5, 0.0, 0.0))
	# Cockpit de vidro + antena.
	_part(root, _sphere(0.5), Vector3(0.0, 0.28, -0.25), glass, Vector3.ZERO, Vector3(0.44, 0.30, 0.72))
	_part(root, _cyl(0.02, 0.02, 0.3), Vector3(0.0, 0.42, 0.45), dark)
	# Asas varridas + luzes de ponta (vermelho à esquerda, verde à direita).
	_part(root, _box(Vector3(0.78, 0.08, 0.66)), Vector3(-0.72, 0.02, 0.35), accent)
	_part(root, _box(Vector3(0.78, 0.08, 0.66)), Vector3(0.72, 0.02, 0.35), accent)
	_part(root, _sphere(0.07), Vector3(-1.12, 0.02, 0.35), _glow(Color(1.0, 0.15, 0.2)))
	_part(root, _sphere(0.07), Vector3(1.12, 0.02, 0.35), _glow(Color(0.2, 1.0, 0.4)))
	# Motores + brilho do escapamento.
	_part(root, _cyl(0.17, 0.17, 0.62), Vector3(-0.48, 0.0, 0.62), dark, Vector3(PI * 0.5, 0.0, 0.0))
	_part(root, _cyl(0.17, 0.17, 0.62), Vector3(0.48, 0.0, 0.62), dark, Vector3(PI * 0.5, 0.0, 0.0))
	_part(root, _cyl(0.13, 0.13, 0.06), Vector3(-0.48, 0.0, 0.95), glow_cyan, Vector3(PI * 0.5, 0.0, 0.0))
	_part(root, _cyl(0.13, 0.13, 0.06), Vector3(0.48, 0.0, 0.95), glow_cyan, Vector3(PI * 0.5, 0.0, 0.0))
	# Aleta traseira, farol frontal e faixa de neon sob o casco.
	_part(root, _box(Vector3(0.07, 0.5, 0.5)), Vector3(0.0, 0.3, 0.75), body)
	_part(root, _sphere(0.08), Vector3(0.0, 0.05, -1.55), glow_white)
	_part(root, _box(Vector3(1.05, 0.05, 1.7)), Vector3(0.0, -0.30, 0.1), glow_cyan)

# --- Kart "Tucano" (TUCANO) ---
static func _build_kart(root: Node3D, skin: Color, wheels: Array[Node3D], body_mats: Array[StandardMaterial3D]) -> void:
	var body := _body_mat(skin)
	body_mats.append(body)
	var dark := _dark_mat()
	var accent := _accent_mat()
	var glow_cyan := _glow(Color(0.2, 0.95, 1.0))
	var glow_white := _glow(Color(1.0, 0.95, 0.8))
	var chrome := _chrome_mat()
	# Chassi baixo + bico + aerofólio dianteiro.
	_part(root, _box(Vector3(1.25, 0.16, 1.85)), Vector3(0.0, -0.12, 0.0), body)
	_part(root, _box(Vector3(0.95, 0.14, 0.55)), Vector3(0.0, -0.10, -1.05), body)
	_part(root, _box(Vector3(1.35, 0.05, 0.28)), Vector3(0.0, -0.18, -1.25), accent)
	# Banco, encosto, capacete e volante.
	_part(root, _box(Vector3(0.72, 0.32, 0.5)), Vector3(0.0, 0.12, 0.35), dark)
	_part(root, _box(Vector3(0.72, 0.5, 0.12)), Vector3(0.0, 0.30, 0.60), dark)
	_part(root, _sphere(0.23), Vector3(0.0, 0.38, 0.30), _mat(Color(0.95, 0.95, 0.98), 0.2, 0.3))
	_part(root, _torus(0.09, 0.17), Vector3(0.0, 0.22, -0.30), dark, Vector3(-0.5, 0.0, 0.0))
	# 4 rodas expostas com calota.
	wheels.append(_wheel(root, Vector3(-0.62, -0.22, -0.72), 0.34, 0.22))
	wheels.append(_wheel(root, Vector3(0.62, -0.22, -0.72), 0.34, 0.22))
	wheels.append(_wheel(root, Vector3(-0.62, -0.22, 0.72), 0.34, 0.22))
	wheels.append(_wheel(root, Vector3(0.62, -0.22, 0.72), 0.34, 0.22))
	# Aerofólio traseiro duplo sobre suportes.
	_part(root, _box(Vector3(0.06, 0.28, 0.06)), Vector3(-0.45, 0.18, 0.95), dark)
	_part(root, _box(Vector3(0.06, 0.28, 0.06)), Vector3(0.45, 0.18, 0.95), dark)
	_part(root, _box(Vector3(1.30, 0.06, 0.32)), Vector3(0.0, 0.36, 0.98), accent)
	# Farol dianteiro, escapamentos e faixas de neon laterais.
	_part(root, _box(Vector3(0.85, 0.07, 0.05)), Vector3(0.0, -0.08, -1.33), glow_white)
	_part(root, _cyl(0.06, 0.06, 0.30), Vector3(-0.30, -0.05, 1.05), chrome, Vector3(PI * 0.5, 0.0, 0.0))
	_part(root, _cyl(0.06, 0.06, 0.30), Vector3(0.30, -0.05, 1.05), chrome, Vector3(PI * 0.5, 0.0, 0.0))
	_part(root, _box(Vector3(0.03, 0.05, 1.5)), Vector3(-0.64, -0.12, 0.0), glow_cyan)
	_part(root, _box(Vector3(0.03, 0.05, 1.5)), Vector3(0.64, -0.12, 0.0), glow_cyan)

# --- Compacto "Brisa 1.0" (BRISA MOTORS) ---
static func _build_compact(root: Node3D, skin: Color, wheels: Array[Node3D], body_mats: Array[StandardMaterial3D]) -> void:
	var body := _body_mat(skin)
	body_mats.append(body)
	var glass := _glass_mat()
	var dark := _dark_mat()
	var glow_white := _glow(Color(1.0, 0.95, 0.8))
	var glow_red := _glow(Color(1.0, 0.12, 0.15))
	var glow_cyan := _glow(Color(0.2, 0.95, 1.0))
	# Carroceria alta + cabine de vidro + teto.
	_part(root, _box(Vector3(1.50, 0.52, 2.10)), Vector3(0.0, -0.02, 0.0), body)
	_part(root, _box(Vector3(1.18, 0.48, 1.05)), Vector3(0.0, 0.48, 0.08), glass)
	_part(root, _box(Vector3(1.22, 0.06, 1.10)), Vector3(0.0, 0.74, 0.08), body)
	_part(root, _box(Vector3(1.30, 0.10, 0.50)), Vector3(0.0, 0.18, -0.85), body)
	# 4 rodas com calota.
	wheels.append(_wheel(root, Vector3(-0.66, -0.26, -0.72), 0.36, 0.26))
	wheels.append(_wheel(root, Vector3(0.66, -0.26, -0.72), 0.36, 0.26))
	wheels.append(_wheel(root, Vector3(-0.66, -0.26, 0.72), 0.36, 0.26))
	wheels.append(_wheel(root, Vector3(0.66, -0.26, 0.72), 0.36, 0.26))
	# Faróis, lanternas, grade, para-choques e retrovisores.
	_part(root, _box(Vector3(0.32, 0.10, 0.06)), Vector3(-0.45, 0.05, -1.08), glow_white)
	_part(root, _box(Vector3(0.32, 0.10, 0.06)), Vector3(0.45, 0.05, -1.08), glow_white)
	_part(root, _box(Vector3(1.20, 0.09, 0.06)), Vector3(0.0, 0.08, 1.08), glow_red)
	_part(root, _box(Vector3(0.90, 0.16, 0.05)), Vector3(0.0, -0.08, -1.08), dark)
	_part(root, _box(Vector3(1.52, 0.12, 0.12)), Vector3(0.0, -0.20, -1.08), dark)
	_part(root, _box(Vector3(1.52, 0.12, 0.12)), Vector3(0.0, -0.20, 1.08), dark)
	_part(root, _box(Vector3(0.12, 0.10, 0.18)), Vector3(-0.82, 0.32, -0.45), body)
	_part(root, _box(Vector3(0.12, 0.10, 0.18)), Vector3(0.82, 0.32, -0.45), body)
	# Faixa de neon sob o carro.
	_part(root, _box(Vector3(1.30, 0.04, 1.80)), Vector3(0.0, -0.32, 0.0), glow_cyan)

# --- Esportivo "Falcão GT" (FALCÃO) ---
static func _build_sport(root: Node3D, skin: Color, wheels: Array[Node3D], body_mats: Array[StandardMaterial3D]) -> void:
	var body := _body_mat(skin)
	body_mats.append(body)
	var glass := _glass_mat()
	var dark := _dark_mat()
	var accent := _accent_mat()
	var glow_white := _glow(Color(1.0, 0.95, 0.8))
	var glow_red := _glow(Color(1.0, 0.12, 0.15))
	var glow_cyan := _glow(Color(0.2, 0.95, 1.0))
	var chrome := _chrome_mat()
	# Carroceria longa e baixa + cabine inclinada + entrada de ar no capô.
	_part(root, _box(Vector3(1.55, 0.40, 2.40)), Vector3(0.0, -0.10, 0.0), body)
	_part(root, _box(Vector3(1.05, 0.34, 0.95)), Vector3(0.0, 0.28, 0.15), glass, Vector3(-0.12, 0.0, 0.0))
	_part(root, _box(Vector3(0.50, 0.08, 0.40)), Vector3(0.0, 0.14, -0.85), dark)
	# Splitter dianteiro + saias laterais.
	_part(root, _box(Vector3(1.60, 0.06, 0.30)), Vector3(0.0, -0.30, -1.25), dark)
	_part(root, _box(Vector3(0.08, 0.08, 1.60)), Vector3(-0.80, -0.28, 0.0), dark)
	_part(root, _box(Vector3(0.08, 0.08, 1.60)), Vector3(0.80, -0.28, 0.0), dark)
	# Aerofólio traseiro largo sobre suportes.
	_part(root, _box(Vector3(0.06, 0.30, 0.06)), Vector3(-0.50, 0.22, 1.12), dark)
	_part(root, _box(Vector3(0.06, 0.30, 0.06)), Vector3(0.50, 0.22, 1.12), dark)
	_part(root, _box(Vector3(1.50, 0.06, 0.38)), Vector3(0.0, 0.42, 1.18), accent)
	# 4 rodas largas com calota.
	wheels.append(_wheel(root, Vector3(-0.68, -0.26, -0.82), 0.38, 0.30))
	wheels.append(_wheel(root, Vector3(0.68, -0.26, -0.82), 0.38, 0.30))
	wheels.append(_wheel(root, Vector3(-0.68, -0.26, 0.82), 0.38, 0.30))
	wheels.append(_wheel(root, Vector3(0.68, -0.26, 0.82), 0.38, 0.30))
	# Faixas de farol/lanterna, escapamentos duplos e neon sob o carro.
	_part(root, _box(Vector3(1.20, 0.08, 0.06)), Vector3(0.0, 0.02, -1.22), glow_white)
	_part(root, _box(Vector3(1.30, 0.08, 0.06)), Vector3(0.0, 0.02, 1.22), glow_red)
	_part(root, _cyl(0.07, 0.07, 0.25), Vector3(-0.35, -0.18, 1.25), chrome, Vector3(PI * 0.5, 0.0, 0.0))
	_part(root, _cyl(0.07, 0.07, 0.25), Vector3(0.35, -0.18, 1.25), chrome, Vector3(PI * 0.5, 0.0, 0.0))
	_part(root, _box(Vector3(1.40, 0.04, 2.00)), Vector3(0.0, -0.34, 0.0), glow_cyan)
