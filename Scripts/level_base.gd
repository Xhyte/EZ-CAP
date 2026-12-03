extends Control

@export var musik: AudioStream
@export var musik_gelap: AudioStream   # dipakai setelah stage 3 (kalau diisi)
@export var gelap := 0.5   # kegelapan dasar ruangan (0 = terang, 1 = hitam)
@onready var message_label: Label = $MessageLabel
var _tween: Tween

func _ready() -> void:
	message_label.modulate.a = 0.0
	var lampu = get_node_or_null("FlickerLight")
	if lampu:
		lampu.base_darkness = gelap
		lampu.dark.modulate.a = gelap
	# _ready anak dijalankan lebih dulu, jadi semua hotspot sudah terdaftar
	for h in get_tree().get_nodes_in_group("hotspots"):
		h.message_requested.connect(show_message)
	# Setelah stage 3, semua tempat gelap: pasang senter kalau scene ini belum punya.
	if GameState.stage_selesai >= 3 and get_node_or_null("Flashlight") == null:
		var fl = load("res://Scene/Objects/senter.tscn").instantiate()
		fl.start_on = true
		add_child(fl)
	if GameState.stage_selesai >= 3 and musik_gelap:
		Music.play(musik_gelap)
	elif musik:
		Music.play(musik)

func say_once(key: String, lines: Array) -> void:
	if GameState.narrative_flags.has(key):
		return
	GameState.narrative_flags[key] = true
	await Dialog.say(lines)

func show_message(text: String) -> void:
	if _tween:
		_tween.kill()
	message_label.text = text
	message_label.modulate.a = 1.0
	_tween = create_tween()
	_tween.tween_interval(1.5)
	_tween.tween_property(message_label, "modulate:a", 0.0, 0.5)
