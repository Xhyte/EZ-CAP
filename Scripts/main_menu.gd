extends Control

@export_file("*.tscn") var start_scene := "res://Scene/Ui/prolog.tscn"
@export var musik_menu: AudioStream

@onready var btn_start: Button = $Center/Buttons/Mulai
@onready var btn_settings: Button = $Center/Buttons/Pengaturan
@onready var btn_quit: Button = $Center/Buttons/Keluar

var settings: SettingsPanel

func _ready() -> void:
	get_tree().paused = false
	GameState.reset()
	if musik_menu:
		Music.play(musik_menu)
	$Center/Buttons.add_theme_constant_override("separation", 18)
	for b in [btn_start, btn_settings, btn_quit]:
		b.custom_minimum_size = Vector2(0, 72)

	settings = SettingsPanel.new()
	settings.visible = false
	settings.closed.connect(func(): settings.visible = false)
	add_child(settings)

	btn_start.pressed.connect(func(): SceneManager.go_to(start_scene))
	btn_settings.pressed.connect(func(): settings.visible = true)
	btn_quit.pressed.connect(func(): get_tree().quit())
