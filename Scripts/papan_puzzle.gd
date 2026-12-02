extends CanvasLayer
# Puzzle 204: papan tulis aksara Lampung. Pilih kata aksara yang cocok dengan petunjuk (3 ronde).
# Ronde disimpan di GameState, jadi aman kalau panel ditutup paksa Mbah Yan atau pemain ke loker.

signal solved
signal wrong_answer

@export var backdrop: Texture2D                 # close-up papan tulis
# URUTAN WAJIB di Inspector: 0 mati, 1 sendiri, 2 pulang, 3 malam, 4 dia, 5 akan, 6 basing, 7 itera, 8 makan
@export var kata_gambar: Array[Texture2D] = []
@export var free_mistakes := 3
@export var wrong_sanity := 5
@export var petunjuk_pos := Vector2(160, 150)   # kotak teks petunjuk (lebar 1600)
@export var slot_pos := Vector2(810, 330)       # kotak jawaban
@export var opsi_y := 600.0                     # posisi vertikal 4 pilihan

const NAMA := ["mati", "sendiri", "pulang", "malam", "dia", "akan", "basing", "itera", "makan"]
const SLOT_SIZE := Vector2(300, 160)
const OPSI_SIZE := Vector2(300, 160)
const RONDE := [
	{"petunjuk": "Kapan dia datang?", "jawaban": 3, "pilihan": [3, 2, 8, 6]},
	{"petunjuk": "Ke mana dia ingin kembali?", "jawaban": 2, "pilihan": [2, 7, 1, 5]},
	{"petunjuk": "Bagaimana akhir mereka?", "jawaban": 0, "pilihan": [0, 4, 8, 3]},
]

var root: Control
var petunjuk: Label
var info: Label
var slot_img: TextureRect
var opsi_box: HBoxContainer
var mistakes := 0
var terkunci := false

var ronde: int:
	get:
		return GameState.ronde_204
	set(v):
		GameState.ronde_204 = v

func _ready() -> void:
	layer = 9                      # di bawah close-up kertas (layer 10)
	_build()
	root.visible = false

func _build() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.85)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	if backdrop:
		var img := TextureRect.new()
		img.texture = backdrop
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		img.position = Vector2(160, 40)
		img.size = Vector2(1600, 880)
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(img)

	petunjuk = Label.new()
	petunjuk.position = petunjuk_pos
	petunjuk.size = Vector2(1600, 100)
	petunjuk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	petunjuk.add_theme_font_size_override("font_size", 60)
	petunjuk.add_theme_color_override("font_outline_color", Color.BLACK)
	petunjuk.add_theme_constant_override("outline_size", 10)
	root.add_child(petunjuk)

	var slot_bg := ColorRect.new()
	slot_bg.color = Color(1, 1, 1, 0.18)
	slot_bg.position = slot_pos
	slot_bg.size = SLOT_SIZE
	slot_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(slot_bg)

	slot_img = TextureRect.new()
	slot_img.position = slot_pos
	slot_img.size = SLOT_SIZE
	slot_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	slot_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	slot_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(slot_img)

	opsi_box = HBoxContainer.new()
	opsi_box.position = Vector2(0, opsi_y)
	opsi_box.size = Vector2(1920, OPSI_SIZE.y)
	opsi_box.alignment = BoxContainer.ALIGNMENT_CENTER
	opsi_box.add_theme_constant_override("separation", 40)
	root.add_child(opsi_box)

	info = Label.new()
	info.position = Vector2(0, 790)
	info.size = Vector2(1920, 60)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 44)
	info.add_theme_color_override("font_outline_color", Color.BLACK)
	info.add_theme_constant_override("outline_size", 8)
	root.add_child(info)


	var tutup := Button.new()
	tutup.text = "Tutup"
	tutup.add_theme_font_size_override("font_size", 40)
	tutup.custom_minimum_size = Vector2(200, 80)
	tutup.position = Vector2(1660, 940)
	tutup.pressed.connect(close)
	root.add_child(tutup)

func open() -> void:
	if ronde >= RONDE.size():
		solved.emit()
		return
	root.visible = true
	terkunci = false
	_tampil_ronde()

func close() -> void:
	root.visible = false

# Mbah Yan datang: panel ditutup supaya pemain bisa sembunyi. Ronde tetap tersimpan.
func _process(_delta: float) -> void:
	if root == null:
		return
	if root.visible and GameState.threat_active:
		close()

func _kartu(c: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(14)
	return sb

func _tampil_ronde() -> void:
	var data = RONDE[ronde]
	petunjuk.text = "%s  (%d/%d)" % [data["petunjuk"], ronde + 1, RONDE.size()]
	slot_img.texture = null
	info.text = ""
	for c in opsi_box.get_children():
		c.queue_free()
	var pilihan: Array = data["pilihan"].duplicate()
	pilihan.shuffle()
	for idx in pilihan:
		var b := Button.new()
		if idx < kata_gambar.size() and kata_gambar[idx]:
			b.icon = kata_gambar[idx]
		else:
			b.text = NAMA[idx]                      # cadangan kalau gambar belum diisi
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.custom_minimum_size = OPSI_SIZE
		b.add_theme_font_size_override("font_size", 40)
		b.add_theme_color_override("font_color", Color.BLACK)
		b.add_theme_color_override("font_hover_color", Color.BLACK)
		b.add_theme_stylebox_override("normal", _kartu(Color(0.93, 0.9, 0.8)))
		b.add_theme_stylebox_override("hover", _kartu(Color(1, 1, 0.92)))
		b.add_theme_stylebox_override("pressed", _kartu(Color(0.8, 0.77, 0.68)))
		b.pressed.connect(_pilih.bind(idx))
		opsi_box.add_child(b)

func _pilih(idx: int) -> void:
	if terkunci:
		return
	var data = RONDE[ronde]
	if idx == data["jawaban"]:
		terkunci = true
		if idx < kata_gambar.size():
			slot_img.texture = kata_gambar[idx]
		info.text = "Benar."
		ronde += 1
		await get_tree().create_timer(0.9, false).timeout
		terkunci = false
		if ronde >= RONDE.size():
			close()
			solved.emit()
		elif root.visible:
			_tampil_ronde()
	else:
		mistakes += 1
		wrong_answer.emit()
		if mistakes > free_mistakes:
			info.text = "Bukan itu... kepalamu berdenyut."
			GameState.lose_sanity(wrong_sanity)
		else:
			info.text = "Bukan itu. Cek lagi petunjuknya."
