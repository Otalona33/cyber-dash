class_name GameHud
extends CanvasLayer

## Interface do Cyber Dash: splash, menu, HUD da corrida, pausa,
## fim de jogo e garagem. Toda a UI é montada em código.

signal play_pressed
signal garage_pressed
signal garage_back
signal resume_pressed
signal restart_pressed
signal retry_pressed
signal menu_pressed
signal pause_pressed
signal mute_pressed
signal shoot_pressed
signal vehicle_picked(index: int)
signal skin_picked(index: int)
signal tab_picked(vehicles_tab: bool)

var title_font: FontFile = null
var ui_font: FontFile = null
var logo_tex: Texture2D = null
var backdrop_tex: Texture2D = null

var backdrop: TextureRect = null
var dim: ColorRect = null
var splash_panel: Control = null
var splash_logo: TextureRect = null
var splash_hint: Label = null
var menu_panel: Control = null
var menu_record: Label = null
var menu_mute_btn: Button = null
var hud_panel: Control = null
var score_label: Label = null
var coins_label: Label = null
var rank_label: Label = null
var district_label: Label = null
var power_labels: Array[Label] = []
var banner_title: Label = null
var banner_name: Label = null
var banner_timer: float = 0.0
var shoot_btn: Button = null
var hud_mute_btn: Button = null
var pause_panel: Control = null
var over_panel: Control = null
var over_score: Label = null
var over_coins: Label = null
var garage_panel: Control = null
var garage_coins: Label = null
var garage_cards: VBoxContainer = null
var garage_tab_vehicles: Button = null
var garage_tab_colors: Button = null
var garage_vehicles_tab: bool = true

var save: SaveData = null
var splash_time: float = 0.0

func _ready() -> void:
	title_font = load("res://assets/fonts/orbitron-700.ttf") as FontFile
	ui_font = load("res://assets/fonts/chakra-petch-600.ttf") as FontFile
	logo_tex = load("res://assets/logo/cyber-dash-logo.png") as Texture2D
	backdrop_tex = load("res://assets/background-neon-city.jpg") as Texture2D
	_build_backdrop()
	_build_splash()
	_build_menu()
	_build_hud()
	_build_pause()
	_build_game_over()
	_build_garage()
	show_splash()

func _label(text: String, font: FontFile, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l

func _style(bg: Color, radius: int = 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	s.content_margin_left = 16.0
	s.content_margin_right = 16.0
	s.content_margin_top = 8.0
	s.content_margin_bottom = 8.0
	return s

func _button(text: String, size: int, bg: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", ui_font)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_stylebox_override("normal", _style(bg, 12))
	b.add_theme_stylebox_override("hover", _style(bg.lightened(0.15), 12))
	b.add_theme_stylebox_override("pressed", _style(bg.darkened(0.2), 12))
	b.add_theme_stylebox_override("disabled", _style(Color(0.1, 0.12, 0.2, 0.9), 12))
	return b

func _panel(bg: Color, radius: int = 12) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", _style(bg, radius))
	return p

func _full_rect(c: Control) -> Control:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	return c

func _build_backdrop() -> void:
	backdrop = TextureRect.new()
	backdrop.texture = backdrop_tex
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop.modulate = Color(0.55, 0.55, 0.65)
	_full_rect(backdrop)
	add_child(backdrop)
	dim = ColorRect.new()
	dim.color = Color(0.01, 0.015, 0.05, 0.45)
	_full_rect(dim)
	add_child(dim)

func _build_splash() -> void:
	splash_panel = Control.new()
	_full_rect(splash_panel)
	add_child(splash_panel)
	splash_logo = TextureRect.new()
	splash_logo.texture = logo_tex
	splash_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	splash_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	splash_logo.set_anchors_preset(Control.PRESET_CENTER)
	splash_logo.position = Vector2(-260, -300)
	splash_logo.size = Vector2(520, 520)
	splash_logo.pivot_offset = Vector2(260, 260)
	splash_panel.add_child(splash_logo)
	splash_hint = _label("TOQUE PARA CONTINUAR", ui_font, 30, Color(0.72, 0.84, 1.0))
	splash_hint.set_anchors_preset(Control.PRESET_CENTER_TOP)
	splash_hint.position = Vector2(-220, 900)
	splash_hint.size = Vector2(440, 50)
	splash_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	splash_hint.visible = false
	splash_panel.add_child(splash_hint)

func _build_menu() -> void:
	menu_panel = Control.new()
	_full_rect(menu_panel)
	add_child(menu_panel)
	var logo := TextureRect.new()
	logo.texture = logo_tex
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.set_anchors_preset(Control.PRESET_CENTER_TOP)
	logo.position = Vector2(-270, 30)
	logo.size = Vector2(540, 540)
	menu_panel.add_child(logo)
	menu_mute_btn = _button("SOM", 26, Color(0.04, 0.08, 0.16, 0.85))
	menu_mute_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	menu_mute_btn.position = Vector2(-190, 24)
	menu_mute_btn.size = Vector2(170, 64)
	menu_mute_btn.pressed.connect(func() -> void: mute_pressed.emit())
	menu_panel.add_child(menu_mute_btn)
	var slogan := _label("DESVIE  •  COLETE  •  SOBREVIVA", ui_font, 34, Color(0.08, 0.88, 0.82))
	slogan.set_anchors_preset(Control.PRESET_CENTER_TOP)
	slogan.position = Vector2(-330, 620)
	slogan.size = Vector2(660, 50)
	slogan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_panel.add_child(slogan)
	var feats := _label("6 DISTRITOS  •  5 PODERES  •  GARAGEM", ui_font, 28, Color(0.72, 0.84, 1.0))
	feats.set_anchors_preset(Control.PRESET_CENTER_TOP)
	feats.position = Vector2(-330, 670)
	feats.size = Vector2(660, 44)
	feats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_panel.add_child(feats)
	var record_bg := _panel(Color(0.02, 0.04, 0.1, 0.72))
	record_bg.set_anchors_preset(Control.PRESET_CENTER_TOP)
	record_bg.position = Vector2(-180, 730)
	record_bg.size = Vector2(360, 60)
	menu_panel.add_child(record_bg)
	menu_record = _label("RECORDE  0", ui_font, 34, Color(1.0, 0.8, 0.25))
	menu_record.set_anchors_preset(Control.PRESET_CENTER_TOP)
	menu_record.position = Vector2(-180, 742)
	menu_record.size = Vector2(360, 40)
	menu_record.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_panel.add_child(menu_record)
	var play_btn := _button("TOQUE PARA JOGAR", 40, Color(0.08, 0.88, 0.82))
	play_btn.set_anchors_preset(Control.PRESET_CENTER_TOP)
	play_btn.position = Vector2(-216, 830)
	play_btn.size = Vector2(432, 110)
	play_btn.pressed.connect(func() -> void: play_pressed.emit())
	menu_panel.add_child(play_btn)
	var garage_btn := _button("GARAGEM  •  0 MOEDAS", 32, Color(0.48, 0.28, 0.85))
	garage_btn.set_anchors_preset(Control.PRESET_CENTER_TOP)
	garage_btn.position = Vector2(-216, 960)
	garage_btn.size = Vector2(432, 90)
	garage_btn.pressed.connect(func() -> void: garage_pressed.emit())
	garage_btn.name = "GarageButton"
	menu_panel.add_child(garage_btn)
	var dev := _label("Desenvolvido por Otalona", ui_font, 26, Color(0.6, 0.72, 0.9))
	dev.set_anchors_preset(Control.PRESET_CENTER_TOP)
	dev.position = Vector2(-330, 1120)
	dev.size = Vector2(660, 40)
	dev.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_panel.add_child(dev)

func _build_hud() -> void:
	hud_panel = Control.new()
	_full_rect(hud_panel)
	hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud_panel)
	var score_bg := _panel(Color(0.02, 0.04, 0.1, 0.72))
	score_bg.set_anchors_preset(Control.PRESET_TOP_LEFT)
	score_bg.position = Vector2(18, 18)
	score_bg.size = Vector2(300, 96)
	hud_panel.add_child(score_bg)
	score_label = _label("PONTOS  0", ui_font, 34, Color.WHITE)
	score_label.position = Vector2(32, 28)
	score_label.size = Vector2(280, 44)
	hud_panel.add_child(score_label)
	coins_label = _label("MOEDAS  0", ui_font, 30, Color(1.0, 0.8, 0.25))
	coins_label.position = Vector2(32, 70)
	coins_label.size = Vector2(280, 40)
	hud_panel.add_child(coins_label)
	rank_label = _label("1º", title_font, 52, Color(1.0, 0.85, 0.3))
	rank_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	rank_label.position = Vector2(-60, 16)
	rank_label.size = Vector2(120, 70)
	rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_panel.add_child(rank_label)
	var pause_btn := _button("II", 30, Color(0.04, 0.08, 0.16, 0.85))
	pause_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause_btn.position = Vector2(-84, 18)
	pause_btn.size = Vector2(66, 66)
	pause_btn.pressed.connect(func() -> void: pause_pressed.emit())
	hud_panel.add_child(pause_btn)
	hud_mute_btn = _button("SOM", 24, Color(0.04, 0.08, 0.16, 0.85))
	hud_mute_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	hud_mute_btn.position = Vector2(-168, 18)
	hud_mute_btn.size = Vector2(76, 66)
	hud_mute_btn.pressed.connect(func() -> void: mute_pressed.emit())
	hud_panel.add_child(hud_mute_btn)
	shoot_btn = _button("ATIRAR", 32, Color(0.05, 0.55, 0.75, 0.85))
	shoot_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	shoot_btn.position = Vector2(-190, -190)
	shoot_btn.size = Vector2(160, 160)
	shoot_btn.pressed.connect(func() -> void: shoot_pressed.emit())
	hud_panel.add_child(shoot_btn)
	district_label = _label("METRO NEON", ui_font, 30, Color(0.62, 0.83, 1.0))
	district_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	district_label.position = Vector2(20, -56)
	district_label.size = Vector2(400, 40)
	hud_panel.add_child(district_label)
	for i in range(5):
		var pl := _label("", ui_font, 28, Color.WHITE)
		pl.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		pl.position = Vector2(20, -240 + float(i) * 36)
		pl.size = Vector2(400, 34)
		pl.visible = false
		hud_panel.add_child(pl)
		power_labels.append(pl)
	banner_title = _label("DISTRITO", ui_font, 32, Color(0.7, 0.85, 1.0))
	banner_title.set_anchors_preset(Control.PRESET_CENTER)
	banner_title.position = Vector2(-200, -260)
	banner_title.size = Vector2(400, 44)
	banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_panel.add_child(banner_title)
	banner_name = _label("METRO NEON", title_font, 64, Color(0.08, 0.88, 0.82))
	banner_name.set_anchors_preset(Control.PRESET_CENTER)
	banner_name.position = Vector2(-300, -210)
	banner_name.size = Vector2(600, 80)
	banner_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_panel.add_child(banner_name)

func _build_pause() -> void:
	pause_panel = Control.new()
	_full_rect(pause_panel)
	add_child(pause_panel)
	var box := _panel(Color(0.015, 0.025, 0.08, 0.96))
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.position = Vector2(-288, -260)
	box.size = Vector2(576, 520)
	pause_panel.add_child(box)
	var title := _label("PAUSADO", title_font, 64, Color.WHITE)
	title.set_anchors_preset(Control.PRESET_CENTER)
	title.position = Vector2(-200, -230)
	title.size = Vector2(400, 80)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_panel.add_child(title)
	var cont := _button("CONTINUAR", 36, Color(0.08, 0.88, 0.82))
	cont.set_anchors_preset(Control.PRESET_CENTER)
	cont.position = Vector2(-216, -100)
	cont.size = Vector2(432, 96)
	cont.pressed.connect(func() -> void: resume_pressed.emit())
	pause_panel.add_child(cont)
	var restart := _button("RECOMEÇAR", 36, Color(0.48, 0.28, 0.85))
	restart.set_anchors_preset(Control.PRESET_CENTER)
	restart.position = Vector2(-216, 20)
	restart.size = Vector2(432, 96)
	restart.pressed.connect(func() -> void: restart_pressed.emit())
	pause_panel.add_child(restart)

func _build_game_over() -> void:
	over_panel = Control.new()
	_full_rect(over_panel)
	add_child(over_panel)
	var box := _panel(Color(0.015, 0.025, 0.08, 0.98))
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.position = Vector2(-288, -260)
	box.size = Vector2(576, 520)
	over_panel.add_child(box)
	var title := _label("FIM DE JOGO", title_font, 60, Color(1.0, 0.38, 0.65))
	title.set_anchors_preset(Control.PRESET_CENTER)
	title.position = Vector2(-260, -230)
	title.size = Vector2(520, 80)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	over_panel.add_child(title)
	over_score = _label("PONTOS 0     RECORDE 0", ui_font, 32, Color.WHITE)
	over_score.set_anchors_preset(Control.PRESET_CENTER)
	over_score.position = Vector2(-260, -130)
	over_score.size = Vector2(520, 44)
	over_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	over_panel.add_child(over_score)
	over_coins = _label("+0 MOEDAS", ui_font, 36, Color(1.0, 0.8, 0.25))
	over_coins.set_anchors_preset(Control.PRESET_CENTER)
	over_coins.position = Vector2(-260, -80)
	over_coins.size = Vector2(520, 48)
	over_coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	over_panel.add_child(over_coins)
	var retry := _button("JOGAR DE NOVO", 36, Color(0.08, 0.88, 0.82))
	retry.set_anchors_preset(Control.PRESET_CENTER)
	retry.position = Vector2(-216, 10)
	retry.size = Vector2(432, 96)
	retry.pressed.connect(func() -> void: retry_pressed.emit())
	over_panel.add_child(retry)
	var menu_btn := _button("MENU", 36, Color(0.48, 0.28, 0.85))
	menu_btn.set_anchors_preset(Control.PRESET_CENTER)
	menu_btn.position = Vector2(-216, 130)
	menu_btn.size = Vector2(432, 88)
	menu_btn.pressed.connect(func() -> void: menu_pressed.emit())
	over_panel.add_child(menu_btn)

func _build_garage() -> void:
	garage_panel = Control.new()
	_full_rect(garage_panel)
	add_child(garage_panel)
	var title := _label("GARAGEM", title_font, 60, Color.WHITE)
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	title.position = Vector2(-200, 60)
	title.size = Vector2(400, 80)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	garage_panel.add_child(title)
	garage_coins = _label("0 MOEDAS", ui_font, 32, Color(1.0, 0.8, 0.25))
	garage_coins.set_anchors_preset(Control.PRESET_CENTER_TOP)
	garage_coins.position = Vector2(-200, 140)
	garage_coins.size = Vector2(400, 44)
	garage_coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	garage_panel.add_child(garage_coins)
	garage_tab_vehicles = _button("VEÍCULOS", 30, Color(0.12, 0.8, 0.95))
	garage_tab_vehicles.set_anchors_preset(Control.PRESET_CENTER_TOP)
	garage_tab_vehicles.position = Vector2(-276, 210)
	garage_tab_vehicles.size = Vector2(268, 64)
	garage_tab_vehicles.pressed.connect(func() -> void: tab_picked.emit(true))
	garage_panel.add_child(garage_tab_vehicles)
	garage_tab_colors = _button("CORES", 30, Color(0.10, 0.16, 0.28))
	garage_tab_colors.set_anchors_preset(Control.PRESET_CENTER_TOP)
	garage_tab_colors.position = Vector2(8, 210)
	garage_tab_colors.size = Vector2(268, 64)
	garage_tab_colors.pressed.connect(func() -> void: tab_picked.emit(false))
	garage_panel.add_child(garage_tab_colors)
	garage_cards = VBoxContainer.new()
	garage_cards.set_anchors_preset(Control.PRESET_CENTER_TOP)
	garage_cards.position = Vector2(-276, 300)
	garage_cards.size = Vector2(552, 560)
	garage_cards.add_theme_constant_override("separation", 16)
	garage_panel.add_child(garage_cards)
	var powers := _label("PODERES: ESCUDO  •  ÍMÃ  •  2X  •  CAM. LENTA  •  ESTRELA", ui_font, 26, Color(0.72, 0.84, 1.0))
	powers.set_anchors_preset(Control.PRESET_CENTER_TOP)
	powers.position = Vector2(-330, 890)
	powers.size = Vector2(660, 40)
	powers.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	garage_panel.add_child(powers)
	var back := _button("VOLTAR", 34, Color(0.08, 0.88, 0.82))
	back.set_anchors_preset(Control.PRESET_CENTER_TOP)
	back.position = Vector2(-216, 960)
	back.size = Vector2(432, 90)
	back.pressed.connect(func() -> void: garage_back.emit())
	garage_panel.add_child(back)

func _show_only(panel: Control) -> void:
	for p in [splash_panel, menu_panel, hud_panel, pause_panel, over_panel, garage_panel]:
		p.visible = (p == panel)
	backdrop.visible = panel == splash_panel or panel == menu_panel or panel == garage_panel
	dim.visible = backdrop.visible

func show_splash() -> void:
	splash_time = 0.0
	splash_hint.visible = false
	_show_only(splash_panel)

func show_menu(p_save: SaveData) -> void:
	save = p_save
	menu_record.text = "RECORDE  %d" % save.best
	var gb := menu_panel.get_node("GarageButton") as Button
	gb.text = "GARAGEM  •  %d MOEDAS" % save.total_coins
	_show_only(menu_panel)
	set_mute_label(save.muted)

func show_hud() -> void:
	_show_only(hud_panel)
	banner_timer = 0.0
	banner_title.visible = false
	banner_name.visible = false

func show_pause() -> void:
	_show_only(pause_panel)

func show_game_over(score: int, best: int, run_coins: int) -> void:
	over_score.text = "PONTOS %d     RECORDE %d" % [score, best]
	over_coins.text = "+%d MOEDAS" % run_coins
	_show_only(over_panel)

func show_garage(p_save: SaveData) -> void:
	save = p_save
	_show_only(garage_panel)
	refresh_garage()

func refresh_garage() -> void:
	if save == null:
		return
	garage_coins.text = "%d MOEDAS" % save.total_coins
	garage_tab_vehicles.add_theme_stylebox_override("normal", _style(Color(0.12, 0.8, 0.95) if garage_vehicles_tab else Color(0.10, 0.16, 0.28), 12))
	garage_tab_colors.add_theme_stylebox_override("normal", _style(Color(0.12, 0.8, 0.95) if not garage_vehicles_tab else Color(0.10, 0.16, 0.28), 12))
	for child in garage_cards.get_children():
		child.queue_free()
	for i in range(4):
		var card: Button
		if garage_vehicles_tab:
			var status := "EQUIPADO" if save.selected_vehicle == i else ("USAR" if save.unlocked_vehicles[i] else "%d MOEDAS" % VehicleData.PRICES[i])
			card = _button("%s  •  %s" % [VehicleData.NAMES[i], VehicleData.BRANDS[i]], 28, Color(0.025, 0.045, 0.12, 0.94))
			var st := _label(status, ui_font, 26, Color(0.08, 0.88, 0.82) if save.selected_vehicle == i else Color(0.77, 0.84, 1.0))
			st.position = Vector2(380, 30)
			st.size = Vector2(160, 40)
			st.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			card.add_child(st)
			var idx := i
			card.pressed.connect(func() -> void: vehicle_picked.emit(idx))
		else:
			card = _button(GameData.SKIN_NAMES[i], 28, Color(0.025, 0.045, 0.12, 0.94))
			var swatch := ColorRect.new()
			swatch.color = GameData.SKIN_COLORS[i]
			swatch.position = Vector2(16, 26)
			swatch.size = Vector2(48, 48)
			card.add_child(swatch)
			var status := "EQUIPADO" if save.selected_skin == i else ("USAR" if save.unlocked_skins[i] else "%d MOEDAS" % GameData.SKIN_PRICES[i])
			var st := _label(status, ui_font, 26, Color(0.08, 0.88, 0.82) if save.selected_skin == i else Color(0.77, 0.84, 1.0))
			st.position = Vector2(380, 30)
			st.size = Vector2(160, 40)
			st.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			card.add_child(st)
			var idx := i
			card.pressed.connect(func() -> void: skin_picked.emit(idx))
		card.custom_minimum_size = Vector2(552, 100)
		if (garage_vehicles_tab and save.selected_vehicle == i) or (not garage_vehicles_tab and save.selected_skin == i):
			card.add_theme_stylebox_override("normal", _style(Color(0.10, 0.35, 0.45, 0.95), 12))
		garage_cards.add_child(card)

func set_mute_label(p_muted: bool) -> void:
	var text := "MUDO" if p_muted else "SOM"
	menu_mute_btn.text = text
	hud_mute_btn.text = text

func update_hud(score: int, run_coins: int, zone: int, rank: int, timers: Dictionary) -> void:
	score_label.text = "PONTOS  %d" % score
	coins_label.text = "MOEDAS  %d" % run_coins
	rank_label.text = "%dº" % rank
	district_label.text = GameData.DISTRICTS[zone]
	var names: Array[String] = ["ESCUDO", "ÍMÃ", "2X PONTOS", "CAM. LENTA", "ESTRELA"]
	var colors: Array[Color] = [
		Color(0.3, 0.85, 1.0), Color(1.0, 0.45, 0.8), Color(0.65, 1.0, 0.45),
		Color(0.6, 0.95, 1.0), Color(1.0, 0.62, 0.1),
	]
	for i in range(5):
		var t: float = timers[i]
		var label := power_labels[i]
		if t > 0.0:
			label.visible = true
			label.text = "%s %ds" % [names[i], int(t)] if i != 2 else "2X PONTOS"
			label.add_theme_color_override("font_color", colors[i])
		else:
			label.visible = false

func show_district_banner(zone: int) -> void:
	banner_title.visible = true
	banner_name.visible = true
	banner_name.text = GameData.DISTRICTS[zone]
	banner_name.add_theme_color_override("font_color", GameData.NEON_COLORS[zone])
	banner_timer = 2.6

func _process(delta: float) -> void:
	if splash_panel.visible:
		splash_time += delta
		var p := clampf(splash_time / 1.2, 0.0, 1.0)
		var pulse := 1.0 + 0.02 * sin(splash_time * 5.0)
		splash_logo.scale = Vector2.ONE * (0.8 + 0.2 * p) * pulse
		splash_logo.modulate.a = clampf(splash_time / 0.6, 0.0, 1.0)
		if splash_time > 0.9:
			splash_hint.visible = true
	if banner_timer > 0.0:
		banner_timer = maxf(0.0, banner_timer - delta)
		var a := clampf(banner_timer, 0.0, 1.0)
		banner_title.modulate.a = a
		banner_name.modulate.a = a
		if banner_timer <= 0.0:
			banner_title.visible = false
			banner_name.visible = false
