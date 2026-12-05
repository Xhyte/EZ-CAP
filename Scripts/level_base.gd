extends Control

@export var musik: AudioStream
@export var musik_gelap: AudioStream   # dipakai setelah stage 3 (kalau diisi)
@export var gelap := 0.5   # kegelapan dasar ruangan (0 = terang, 1 = hitam)
@export var nama_ruang := ""   # contoh: "Ruang 201", kosong = tidak tampil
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

	if GameState.stage_selesai >= 3:
		if get_node_or_null("Flashlight") == null:
			var fl = load("res://Scene/Objects/senter.tscn").instantiate()
			fl.start_on = true
			add_child(fl)

		if musik_gelap:
			Music.play(musik_gelap)
		else:
			Music.stop() # setelah jeglek: hening kalau tidak ada musik gelap
	elif musik:
		Music.play(musik)

	if nama_ruang != "":
		var lapis := CanvasLayer.new()
		lapis.layer = 55
		add_child(lapis)
		var lbl := Label.new()
		lbl.text = nama_ruang
		lbl.position = Vector2(0, 28)
		lbl.size = Vector2(1920, 50)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 32)
		lbl.add_theme_color_override("font_color", Color(0.9, 0.85, 0.75, 0.85))
		lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		lbl.add_theme_constant_override("outline_size", 8)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lapis.add_child(lbl)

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
