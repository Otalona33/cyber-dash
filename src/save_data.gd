class_name SaveData
extends RefCounted

## Progresso salvo do Cyber Dash (recorde, moedas, pintura,
## veículo, desbloqueios e mudo). Arquivo user://cyber-dash.cfg.

const PATH := "user://cyber-dash.cfg"

var best: int = 0
var total_coins: int = 0
var selected_skin: int = 0
var selected_vehicle: int = 0
var unlocked_skins: Array[bool] = [true, false, false, false]
var unlocked_vehicles: Array[bool] = [true, true, false, false]
var muted: bool = false

func load_data() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	best = int(cfg.get_value("progress", "best", 0))
	total_coins = int(cfg.get_value("progress", "coins", 0))
	selected_skin = int(cfg.get_value("progress", "skin", 0))
	selected_vehicle = int(cfg.get_value("progress", "vehicle", 0))
	for i in range(4):
		unlocked_skins[i] = bool(cfg.get_value("progress", "skin_%d" % i, i == 0))
		unlocked_vehicles[i] = bool(cfg.get_value("progress", "vehicle_%d" % i, i <= 1))
	muted = bool(cfg.get_value("progress", "muted", false))
	if selected_skin < 0 or selected_skin >= 4 or not unlocked_skins[selected_skin]:
		selected_skin = 0
	if selected_vehicle < 0 or selected_vehicle >= 4 or not unlocked_vehicles[selected_vehicle]:
		selected_vehicle = 0

func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "best", best)
	cfg.set_value("progress", "coins", total_coins)
	cfg.set_value("progress", "skin", selected_skin)
	cfg.set_value("progress", "vehicle", selected_vehicle)
	for i in range(4):
		cfg.set_value("progress", "skin_%d" % i, unlocked_skins[i])
		cfg.set_value("progress", "vehicle_%d" % i, unlocked_vehicles[i])
	cfg.set_value("progress", "muted", muted)
	cfg.save(PATH)
