extends Node

const PATH := "user://settings.cfg"

var master_volume: float = 1.0
var fullscreen: bool = false

func _ready() -> void:
	load_settings()
	apply()

func apply() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(master_volume))
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	)

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.save(PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		master_volume = cfg.get_value("audio", "master", 1.0)
		fullscreen = cfg.get_value("video", "fullscreen", false)
