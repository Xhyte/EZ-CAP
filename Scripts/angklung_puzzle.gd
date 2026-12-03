extends CanvasLayer
# Puzzle 202: dengarkan melodi dari kaset, lalu ulangi di angklung.

signal solved
signal wrong_answer

@export var notes: Array[AudioStream] = []      # 8 file: do re mi fa sol la si do tinggi
@export var melody_sound: AudioStream           # rekaman melodi (isi kaset)
@export var backdrop: Texture2D                 # gambar angklung besar
@export var melody: Array[int] = [5, 4, 2, 1, 0]
@export var note_gap := 0.6
@export var wrong_sanity := 5
@export var free_mistakes := 3           # salah sebanyak ini tidak kena sanity
var mistakes := 0

# Posisi tiap tabung di gambar asli (piksel), urut do -> do tinggi (gambar sudah di-flip).
@export var tube_rects: Array[Rect2] = [
	Rect2(400, 300, 58, 570),
	Rect2(478, 300, 56, 550),
	Rect2(552, 300, 54, 530),
	Rect2(622, 300, 52, 510),
	Rect2(684, 300, 50, 500),
	Rect2(744, 300, 50, 470),
	Rect2(804, 300, 48, 450),
	Rect2(862, 300, 48, 420),
]

const IMG_SIZE := 1280.0     # ukuran asli gambar angklung
const SHOW_SIZE := 900.0     # ukuran gambar di layar

var player := AudioStreamPlayer.new()
var tape := AudioStreamPlayer.new()
var root: Control
var info: Label
var tubes: Array[Control] = []
var input: Array[int] = []
var playing := false

func _ready() -> void:
	layer = 10
	tape.stream = melody_sound
	add_child(player)
	add_child(tape)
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
		_build_image_tubes()
	else:
		_build_number_tubes()

	var bottom := HBoxContainer.new()
	bottom.position = Vector2(0, 900)
	bottom.size = Vector2(1920, 80)
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 40)
	root.add_child(bottom)

	var replay := Button.new()
	replay.text = "Dengar lagi"
	replay.custom_minimum_size = Vector2(260, 80)
	replay.add_theme_font_size_override("font_size", 36)
	replay.pressed.connect(_play_melody)
	bottom.add_child(replay)

	var close_btn := Button.new()
	close_btn.text = "Tutup"
	close_btn.custom_minimum_size = Vector2(260, 80)
	close_btn.add_theme_font_size_override("font_size", 36)
	close_btn.pressed.connect(close)
	bottom.add_child(close_btn)

# Satu gambar angklung besar + area klik tak terlihat di atas tiap tabung.
func _build_image_tubes() -> void:
	var s := SHOW_SIZE / IMG_SIZE
	var img := TextureRect.new()
	img.texture = backdrop
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.size = Vector2(SHOW_SIZE, SHOW_SIZE)
	img.position = Vector2((1920 - SHOW_SIZE) / 2, 80)
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(img)
	for i in tube_rects.size():
		var r := tube_rects[i]
		var t := ColorRect.new()
		t.color = Color(1, 0.85, 0.4, 0.0)      # alpha 0 = tak terlihat (ubah ke 0.3 untuk mengecek posisi)
		t.position = r.position * s
		t.size = r.size * s
		t.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		t.gui_input.connect(_on_tube_input.bind(i))
		img.add_child(t)
		tubes.append(t)

# Cadangan kalau Backdrop kosong: tombol angka.
func _build_number_tubes() -> void:
	var row := HBoxContainer.new()
	row.position = Vector2(0, 400)
	row.size = Vector2(1920, 260)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	root.add_child(row)
	for i in tube_rects.size():
		var b := Button.new()
		b.text = str(i + 1)
		b.custom_minimum_size = Vector2(120, 260)
		b.add_theme_font_size_override("font_size", 48)
		b.pressed.connect(_on_tube.bind(i))
		row.add_child(b)
		tubes.append(b)

func open() -> void:
	root.visible = true
	info.text = "Ulangi melodi dari kaset."

func close() -> void:
	root.visible = false
	tape.stop()
	input.clear()

func play_tape() -> void:
	if melody_sound:
		tape.play()

# Mbah Yan datang: panel ditutup supaya pemain bisa sembunyi.
func _process(_delta: float) -> void:
	if root == null:
		return
	if root.visible and GameState.threat_active:
		close()

func _note(i: int, sound := true) -> void:
	if sound and i < notes.size():
		player.stream = notes[i]
		player.play()
	var b = tubes[i]
	if b is ColorRect:
		b.color.a = 0.45
		create_tween().tween_property(b, "color:a", 0.0, 0.3)
	else:
		b.modulate = Color(1, 0.8, 0.3)
		create_tween().tween_property(b, "modulate", Color.WHITE, 0.3)

func _play_melody() -> void:
	if playing:
		return
	playing = true
	input.clear()
	info.text = "Dengarkan..."
	if melody_sound:
		tape.play()
	for n in melody:
		if not root.visible:
			break
		_note(n, melody_sound == null)     # ada rekaman = tabung hanya menyala
		await get_tree().create_timer(note_gap, false).timeout
	playing = false
	info.text = "Ulangi melodinya."

func _on_tube_input(event: InputEvent, i: int) -> void:
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		_on_tube(i)

func _on_tube(i: int) -> void:
	if playing:
		return
	_note(i)
	input.append(i)
	var last := input.size() - 1
	if input[last] != melody[last]:
		mistakes += 1
		input.clear()
		wrong_answer.emit()
		if mistakes > free_mistakes:
			info.text = "Salah... nadanya sumbang."
			GameState.lose_sanity(wrong_sanity)
		else:
			info.text = "Bukan itu. Coba dengar lagi."
		return
	if input.size() == melody.size():
		info.text = "Benar!"
		await get_tree().create_timer(0.8, false).timeout
		close()
		solved.emit()
