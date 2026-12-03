extends CanvasLayer
# Puzzle 203: Simon Says di skeleton dummy.
# Ronde dan urutan disimpan di GameState, jadi tetap ada kalau panel ditutup paksa
# (Mbah Yan datang) atau pemain pindah ke loker.

signal solved
signal wrong_answer

@export var backdrop: Texture2D                       # gambar skeleton besar
@export var beep: AudioStream                         # suara pendek (opsional)
@export var round_lengths: Array[int] = [3, 5, 6]     # panjang urutan tiap ronde
@export var show_gap := 0.45                          # jeda antar bagian yang menyala
@export var wrong_sanity := 5
@export var free_mistakes := 3
@export var part_names: Array[String] = ["Tabung Reaksi", "Erlenmeyer", "Tabung Labu BUlat"]
# Posisi tiap bagian di gambar asli (piksel).
@export var part_rects: Array[Rect2] = [
	Rect2(50, 270, 120, 440),    # tabung reaksi
	Rect2(170, 295, 375, 410),   # erlenmeyer
	Rect2(550, 285, 280, 470),   # labu bulat
]
@export var scare_scene: PackedScene

const SHOW_SIZE := 880.0     # tinggi gambar di layar

var player := AudioStreamPlayer.new()
var root: Control
var info: Label
var parts: Array[Control] = []
var input: Array[int] = []
var mistakes := 0
var playing := false
var session := 0             # naik tiap kali urutan diputar ulang/ditutup, untuk membatalkan await lama

# Ronde dan urutan disimpan di GameState.
var seq: Array[int]:
	get:
		return GameState.simon_seq
var ronde: int:
	get:
		return GameState.simon_round
	set(v):
		GameState.simon_round = v

func _ready() -> void:
	layer = 10
	player.stream = beep
	add_child(player)
	_build()
	root.visible = false

func _build() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.85)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)

	info = Label.new()
	info.add_theme_font_size_override("font_size", 40)
	info.position = Vector2(0, 20)
	info.size = Vector2(1920, 60)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(info)

	if backdrop:
		_build_image_parts()
	else:
		_build_button_parts()

	var close_btn := Button.new()
	close_btn.text = "Tutup"
	close_btn.add_theme_font_size_override("font_size", 40)
	close_btn.custom_minimum_size = Vector2(200, 80)
	close_btn.position = Vector2(1660, 940)
	close_btn.pressed.connect(close)
	root.add_child(close_btn)

func _build_image_parts() -> void:
	var tex_size := backdrop.get_size()
	var s := SHOW_SIZE / tex_size.y
	var img := TextureRect.new()
	img.texture = backdrop
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.size = tex_size * s
	img.position = Vector2((1920 - img.size.x) / 2, 90)
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(img)
	for i in part_rects.size():
		var r := part_rects[i]
		var t := ColorRect.new()
		t.color = Color(1, 0.85, 0.4, 0.0)      # alpha 0 = tak terlihat ...
		t.position = r.position * s
		t.size = r.size * s
		t.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		t.gui_input.connect(_on_part_input.bind(i))
		img.add_child(t)
		parts.append(t)

# Cadangan kalau Backdrop kosong: deretan tombol.
func _build_button_parts() -> void:
	var row := HBoxContainer.new()
	row.position = Vector2(0, 400)
	row.size = Vector2(1920, 200)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	root.add_child(row)
	for i in part_rects.size():
		var b := Button.new()
		b.text = part_names[i] if i < part_names.size() else str(i + 1)
		b.custom_minimum_size = Vector2(220, 200)
		b.add_theme_font_size_override("font_size", 32)
		b.pressed.connect(_on_part.bind(i))
		row.add_child(b)
		parts.append(b)

func open() -> void:
	if ronde >= round_lengths.size():
		return
	root.visible = true
	if seq.is_empty():
		_new_sequence()
	_show_sequence()               # urutan yang sama diputar ulang kalau sebelumnya terputus

func close() -> void:
	root.visible = false
	session += 1
	playing = false
	input.clear()

# Mbah Yan datang: panel ditutup supaya pemain bisa sembunyi. Progres tetap tersimpan.
func _process(_delta: float) -> void:
	if root == null:
		return
	if root.visible and GameState.threat_active:
		close()

func _light(i: int) -> void:
	if beep:
		player.pitch_scale = 0.8 + i * 0.12
		player.play()
	var p = parts[i]
	if p is ColorRect:
		p.color.a = 0.5
		create_tween().tween_property(p, "color:a", 0.0, 0.3)
	else:
		p.modulate = Color(1, 0.8, 0.3)
		create_tween().tween_property(p, "modulate", Color.WHITE, 0.3)

func _new_sequence() -> void:
	seq.clear()
	for k in round_lengths[ronde]:
		seq.append(randi() % part_rects.size())

func _show_sequence() -> void:
	session += 1
	var s := session
	playing = true
	input.clear()
	info.text = "Perhatikan urutannya... (ronde %d/%d)" % [ronde + 1, round_lengths.size()]
	await get_tree().create_timer(0.4, false).timeout
	for p in seq:
		if s != session:
			return
		_light(p)
		await get_tree().create_timer(show_gap, false).timeout
	if s != session:
		return
	playing = false
	info.text = "Giliranmu."

func _on_part_input(event: InputEvent, i: int) -> void:
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		_on_part(i)

func _on_part(i: int) -> void:
	if playing:
		return
	if ronde == round_lengths.size() - 1 and input.is_empty() \
			and not GameState.simon_scare:
		GameState.simon_scare = true
		playing = true                      # kunci klik selama jumpscare
		if scare_scene:
			await Jumpscare.play_scene(scare_scene)
		else:
			await Jumpscare.play()
		if GameState.is_dead or not root.visible:
			return
		playing = false
	_light(i)
	input.append(i)
	var k := input.size() - 1
	if input[k] != seq[k]:
		mistakes += 1
		wrong_answer.emit()
		playing = true
		if mistakes > free_mistakes:
			info.text = "Salah..."
			GameState.lose_sanity(wrong_sanity)
		else:
			info.text = "Bukan itu. Perhatikan lagi."
		await get_tree().create_timer(1.0, false).timeout
		if root.visible:
			_show_sequence()
		return
	if input.size() == seq.size():
		ronde += 1
		seq.clear()                # ronde berikutnya akan membuat urutan baru
		playing = true
		if ronde >= round_lengths.size():
			info.text = "Selesai."
			await get_tree().create_timer(0.8, false).timeout
			close()
			solved.emit()
		else:
			info.text = "Benar. Lanjut..."
			await get_tree().create_timer(0.8, false).timeout
			if root.visible:
				_new_sequence()
				_show_sequence()
