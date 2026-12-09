class_name MusicManager
extends Node

## Música do Cyber Dash: uma faixa calma no menu e uma energética
## na corrida, em loop, com mudo persistido.
## Trilhas de Kevin MacLeod (CC-BY) — ver ASSET_CREDITS.md.

var menu_player: AudioStreamPlayer = null
var race_player: AudioStreamPlayer = null
var muted: bool = false

func _ready() -> void:
	menu_player = AudioStreamPlayer.new()
	menu_player.name = "MenuMusic"
	menu_player.stream = load("res://assets/music/menu-synthwave.mp3") as AudioStream
	menu_player.volume_db = -6.0
	add_child(menu_player)
	race_player = AudioStreamPlayer.new()
	race_player.name = "RaceMusic"
	race_player.stream = load("res://assets/music/race-synthwave.mp3") as AudioStream
	race_player.volume_db = -6.0
	add_child(race_player)

func set_muted(p_muted: bool) -> void:
	muted = p_muted
	_update()

func play_menu() -> void:
	_play(menu_player, race_player)

func play_race() -> void:
	_play(race_player, menu_player)

func stop_all() -> void:
	if menu_player != null and menu_player.playing:
		menu_player.stop()
	if race_player != null and race_player.playing:
		race_player.stop()

func _play(wanted: AudioStreamPlayer, other: AudioStreamPlayer) -> void:
	if other != null and other.playing:
		other.stop()
	if muted:
		if wanted != null and wanted.playing:
			wanted.stop()
		return
	if wanted != null and not wanted.playing:
		wanted.play()

func _update() -> void:
	if menu_player != null and menu_player.playing and muted:
		menu_player.stop()
	if race_player != null and race_player.playing and muted:
		race_player.stop()
