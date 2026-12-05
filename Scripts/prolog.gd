extends Control
# Prolog: gambar diam + teks mengetik + suara. Seluruh UI dibuat lewat kode.
# Klik kiri / Space = lanjut. Klik kanan atau tombol "Lewati" = langsung ke game.

@export_file("*.tscn") var next_scene := "res://Scene/Levels/corridor.tscn"
@export var bg_kelas: Texture2D       # kosong = otomatis pakai gambar kelas bawaan
@export var bg_lorong: Texture2D      # kosong = otomatis pakai gambar koridor bawaan
@export var karani: Texture2D         # seret gambar Karani dari FileSystem ke sini
@export var ez: Texture2D             # seret gambar Ez dari FileSystem ke sini

const DEFAULT_KELAS := "res://Assets/kelas pintu kanan.png"
const DEFAULT_LORONG := "res://Assets/Coridor.png"
const HUM_PATH := "res://Sound/Fluorescent Light Humming.mp3"
const HUM_DB := -12.0
const SCREEN := Vector2(1920, 1080)
const CHAR_BOX := Vector2(800, 780)   # kotak tempat gambar karakter (rasio gambar dijaga)
const CHAR_TOP := 80.0

# bg: "" = layar hitam | "kelas" | "lorong"
# dark: 0..1 seberapa gelap | hum: dengung lampu (kalau tidak ditulis, tetap seperti sebelumnya)
# char: "" | "karani" | "ez"
# Beat prolog, dipadatkan ke adegan visual yang tersedia.
const SLIDES := [
	{"text": "Kuliah hari itu panjang. Terlalu panjang.", "bg": "", "hum": true},
	{"text": "Karani menunggu kelas berikutnya di Kelas 201.", "bg": ""},
	{"speaker": "Kara", "text": "Kapan sih dosennya dateng...", "expression": "cemas", "bg": ""},
	{"text": "Kelopak matanya terasa berat. Ia memejamkan mata sebentar.", "bg": ""},
	{"text": "Karani tidak ingat kapan matanya terpejam.", "bg": ""},
	{"text": "Saat terbangun, kelas sudah kosong.", "bg": "kelas", "dark": 0.35, "char": "karani", "hum": false},
	{"speaker": "Kara", "text": "Eh... udah bubar?", "bg": "kelas", "expression": "cemas", "dark": 0.35, "char": "karani"},
	{"text": "Bangku-bangku kosong. Tas dan buku masih tertinggal, tapi debu menutupi ruangan.", "bg": "kelas", "dark": 0.6, "char": "karani"},
	{"speaker": "Kara", "text": "Jam berapa sih ini...", "bg": "kelas", "expression": "bingung", "dark": 0.7, "char": "karani"},
	{"text": "Jam di HP berhenti di 03.00. Tidak ada sinyal. Tidak ada notifikasi.", "bg": "kelas", "dark": 0.72, "char": "karani"},
	{"speaker": "Kara", "text": "Halo...? Ada orang?", "bg": "kelas", "expression": "cemas", "dark": 0.72, "char": "karani"},
	{"text": "Kopi di meja berhenti mengepul. Seolah baru saja ada yang meniupnya.", "bg": "kelas", "dark": 0.78, "char": "karani"},
	{"text": "Bangku paling belakang tadi kosong. Kara yakin.", "bg": "kelas", "dark": 0.82, "char": "karani"},
	{"speaker": "Ez", "text": "Akhirnya kamu bangun.", "bg": "kelas", "expression": "serius", "dark": 0.82, "char": "ez"},
	{"speaker": "Kara", "text": "S-siapa di situ?!", "bg": "kelas", "expression": "kaget", "dark": 0.82, "char": "karani"},
	{"speaker": "Ez", "text": "Pelan-pelan. Nanti yang lain ikut bangun.", "bg": "kelas", "expression": "tenang", "dark": 0.82, "char": "ez"},
	{"speaker": "Kara", "text": "Yang... lain?", "bg": "kelas", "expression": "bingung", "dark": 0.82, "char": "karani"},
	{"speaker": "Ez", "text": "Becanda. Anggep aja gitu.", "bg": "kelas", "expression": "serius", "dark": 0.82, "char": "ez"},
	{"speaker": "Kara", "text": "Kamu siapa? Ini kampus, bukan tempat main.", "bg": "kelas", "expression": "bingung", "dark": 0.82, "char": "karani"},
	{"speaker": "Ez", "text": "Ez.", "bg": "kelas", "expression": "serius", "dark": 0.82, "char": "ez"},
	{"speaker": "Kara", "text": "Ez, kamu ngapain di sini malem-malem?", "bg": "kelas", "expression": "cemas", "dark": 0.82, "char": "karani"},
	{"speaker": "Ez", "text": "Nungguin kamu.", "bg": "kelas", "expression": "serius", "dark": 0.82, "char": "ez"},
	{"speaker": "Kara", "text": "Aku?", "bg": "kelas", "expression": "cemas", "dark": 0.82, "char": "karani"},
	{"speaker": "Ez", "text": "Dari kamu masuk ke sini.", "bg": "kelas", "expression": "serius", "dark": 0.82, "char": "ez"},
	{"speaker": "Kara", "text": "Masuk apanya? Aku di kelas dari tadi. Aku cuma merem sebentar!", "bg": "kelas", "expression": "cemas", "dark": 0.82, "char": "karani"},
	{"speaker": "Ez", "text": "Di sini nggak ada yang namanya sebentar.", "bg": "kelas", "expression": "serius", "dark": 0.82, "char": "ez"},
	{"speaker": "Kara", "text": "Aku mau pulang.", "bg": "kelas", "expression": "cemas", "dark": 0.82, "char": "karani"},
	{"speaker": "Ez", "text": "Iya. Makanya aku di sini.", "bg": "kelas", "expression": "serius", "dark": 0.82, "char": "ez"},
	{"speaker": "Ez", "text": "Aku bakal nemenin kamu keluar. Nggak usah takut. Aku pelindungmu. Setidaknya buat sekarang.", "bg": "kelas", "expression": "serius", "dark": 0.82, "char": "ez"},
	{"speaker": "Kara", "text": "'Buat sekarang' itu maksudnya apa?", "bg": "kelas", "expression": "bingung", "dark": 0.82, "char": "karani"},
	{"speaker": "Ez", "text": "Yang penting kamu nggak sendirian.", "bg": "kelas", "expression": "serius", "dark": 0.82, "char": "ez"},
	{"speaker": "Ez", "text": "Kita mulai dari sini.", "bg": "kelas", "expression": "serius", "dark": 0.82, "char": "ez"},
]

var _bg_front: TextureRect
var _bg_back: TextureRect
var _bg_tex: Texture2D = null
var _drifts := {}
var _dark: ColorRect
var _char: TextureRect
var _char_key := ""
var _char_expression := ""
var _char_tween: Tween
var _speaker_label: Label
var _label: Label
var _hum: AudioStreamPlayer
var _hum_on := false
var _hum_tween: Tween
var _type_tween: Tween
var _index := 0
var _typing := false
var _ketik := AudioStreamPlayer.new()
var _huruf := 0
var _can_input := false
var _done := false

func _ready() -> void:
	if bg_kelas == null:
		bg_kelas = _try_load(DEFAULT_KELAS)
	if bg_lorong == null:
		bg_lorong = _try_load(DEFAULT_LORONG)
	_build()
	_show_slide(0)
	await get_tree().create_timer(0.6).timeout    # cegah klik ganda dari menu utama
	_can_input = true

func _try_load(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null

# ---------------------------------------------------------------- UI

func _build() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE        # input lewat _unhandled_input

	var black := ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(black)

	_bg_front = _make_bg()
	_bg_back = _make_bg()

	_char = TextureRect.new()
	_char.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_char.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_char.size = CHAR_BOX
	_char.modulate.a = 0.0
	_char.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_char)

	_dark = ColorRect.new()
	_dark.color = Color(0, 0, 0, 0)
	_dark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dark)
	move_child(_dark, _char.get_index())

	var strip := Panel.new()
	strip.position = Vector2(80, 800)
	strip.size = Vector2(1760, 240)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color(0.05, 0.03, 0.03, 0.9)
	gaya.border_color = Color(0.45, 0.08, 0.08)
	gaya.set_border_width_all(3)
	gaya.set_corner_radius_all(6)
	strip.add_theme_stylebox_override("panel", gaya)
	add_child(strip)

	_label = Label.new()
	_speaker_label = Label.new()
	_speaker_label.position = Vector2(104, 824)
	_speaker_label.size = Vector2(1632, 46)
	_speaker_label.add_theme_font_size_override("font_size", 34)
	_speaker_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
	_speaker_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_speaker_label)

	_label.position = Vector2(104, 876)
	_label.size = Vector2(1632, 150)
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_label.add_theme_font_size_override("font_size", 38)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)

	var hint := Label.new()
	hint.text = "klik / Space untuk lanjut"
	hint.position = Vector2(SCREEN.x - 440, 1048)
	hint.size = Vector2(400, 30)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.add_theme_font_size_override("font_size", 22)
	hint.modulate.a = 0.3
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint)
	var pulse := create_tween().set_loops()
	pulse.tween_property(hint, "modulate:a", 0.8, 0.9)
	pulse.tween_property(hint, "modulate:a", 0.3, 0.9)

	var skip := Button.new()
	skip.text = "Lewati >>"
	skip.focus_mode = Control.FOCUS_NONE
	skip.add_theme_font_size_override("font_size", 26)
	skip.position = Vector2(1640, 30)
	skip.pressed.connect(_finish)
	add_child(skip)
	add_child(_ketik)
	_ketik.volume_db = -14.0
	if ResourceLoader.exists("res://Sound/digital-text-sound.mp3"):
		_ketik.stream = load("res://Sound/digital-text-sound.mp3")
		
	_hum = AudioStreamPlayer.new()
	if ResourceLoader.exists(HUM_PATH):
		_hum.stream = load(HUM_PATH)
		if _hum.stream is AudioStreamMP3:
			(_hum.stream as AudioStreamMP3).loop = true
	add_child(_hum)

func _process(_delta: float) -> void:
	if not _typing or _ketik.stream == null:
		return
	var n := int(_label.visible_ratio * _label.text.length())
	if n < _huruf + 2:
		return
	_huruf = n
	match _speaker_label.text:
		"":
			return
		"Ez":
			_ketik.pitch_scale = randf_range(0.7, 0.85)
		"Kara", "Karani":
			_ketik.pitch_scale = randf_range(1.0, 1.15)
		_:
			_ketik.pitch_scale = randf_range(0.9, 1.1)
	_ketik.play()
	
func _make_bg() -> TextureRect:
	var r := TextureRect.new()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.pivot_offset = SCREEN / 2.0
	r.modulate.a = 0.0
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r

func _style(color: Color) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = color
	st.set_border_width_all(2)
	st.border_color = Color(0.85, 0.85, 0.85, 0.8)
	st.set_corner_radius_all(6)
	return st

# ---------------------------------------------------------------- alur

func _unhandled_input(event: InputEvent) -> void:
	if _done or not _can_input:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_advance()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_finish()
	elif event.is_action_pressed("ui_accept"):
		_advance()

func _advance() -> void:
	if _typing:                                   # klik saat mengetik = tampilkan semua
		if _type_tween:
			_type_tween.kill()
		_label.visible_ratio = 1.0
		_typing = false
		return
	_index += 1
	if _index >= SLIDES.size():
		_finish()
	else:
		_show_slide(_index)

func _show_slide(i: int) -> void:
	var s: Dictionary = SLIDES[i]
	_set_bg(_bg_for(s.get("bg", "")))
	create_tween().tween_property(_dark, "color:a", float(s.get("dark", 0.0)), 1.5)
	_set_char(s.get("char", ""), s.get("expression", ""))
	var warna := Color.WHITE if s.has("speaker") else Color(0.5, 0.5, 0.55)
	create_tween().tween_property(_char, "self_modulate", warna, 0.15)
	_set_hum(s.get("hum", _hum_on))
	_speaker_label.text = s.get("speaker", "")
	_speaker_label.visible = not _speaker_label.text.is_empty()

	var text: String = s["text"]
	_label.text = text
	_label.visible_ratio = 0.0
	_huruf = 0
	_typing = true
	if _type_tween:
		_type_tween.kill()
	_type_tween = create_tween()
	_type_tween.tween_property(_label, "visible_ratio", 1.0, maxf(0.6, text.length() * 0.04))
	_type_tween.finished.connect(func(): _typing = false)

func _finish() -> void:
	if _done:
		return
	_done = true
	if _hum.playing:
		create_tween().tween_property(_hum, "volume_db", -60.0, 0.4)
	SceneManager.go_to(next_scene)

# ---------------------------------------------------------------- efek

func _bg_for(key: String) -> Texture2D:
	match key:
		"kelas":
			return bg_kelas
		"lorong":
			return bg_lorong
	return null

# Pindah latar dengan crossfade + zoom sangat pelan (Ken Burns).
func _set_bg(tex: Texture2D) -> void:
	if tex == _bg_tex:
		return
	_bg_tex = tex
	if tex == null:                               # kembali ke layar hitam
		create_tween().tween_property(_bg_front, "modulate:a", 0.0, 0.8)
		return
	var incoming := _bg_back
	incoming.texture = tex
	incoming.modulate.a = 0.0
	move_child(incoming, 2)                       # tepat di atas latar lama, di bawah karakter
	create_tween().tween_property(incoming, "modulate:a", 1.0, 0.8)
	_bg_back = _bg_front
	_bg_front = incoming
	_drift(incoming)

func _drift(rect: TextureRect) -> void:
	if _drifts.has(rect):
		_drifts[rect].kill()
	rect.scale = Vector2.ONE
	var t := create_tween()
	t.tween_property(rect, "scale", Vector2(1.08, 1.08), 40.0)
	_drifts[rect] = t

func _set_char(key: String, expression := "") -> void:
	if key == "" and expression == "":
		if key == _char_key:
			return
		_char_key = key
		_char_expression = ""
		if _char_tween:
			_char_tween.kill()
		_char_tween = create_tween()
		_char_tween.tween_property(_char, "modulate:a", 0.0, 0.3)
		return
	if key == "" and expression != "":
		key = _char_key
	if key == "":
		return
	if expression == "":
		expression = _char_expression
	var character_changed := key != _char_key
	var expression_changed := expression != "" and expression != _char_expression
	if not character_changed and not expression_changed:
		return
	_char_key = key
	if expression != "":
		_char_expression = expression
	if _char_tween:
		_char_tween.kill()
	_char_tween = create_tween()
	_char_tween.tween_property(_char, "modulate:a", 0.0, 0.2)

	var tex: Texture2D = null
	var on_left := key == "karani"
	var tint := Color.WHITE
	if expression != "":
		var folder := "Kara" if key == "karani" else "Ez"
		var files := {
			"Kara": {
				"cemas": "Kara2_20261126143933", "bingung": "Kara2_20261126143933",
				"takut": "Kara2_20261126143955", "kaget": "Kara2_20261126143945",
				"sedih": "Kara2_20261126143925", "tenang": "Kara2_20261126143520",
				"senang": "Kara2_20261126143439", "senyum": "Kara2_20261126143420",
			},
			"Ez": {
				"serius": "Tak_berjudul276_20261125163220", "waspada": "Tak_berjudul276_20261125163239",
				"sedih": "Tak berjudul276_20261124231614", "tenang": "Tak berjudul276_20261124232633",
				"senang": "Tak berjudul276_20261124231941", "senyum": "Tak berjudul276_20261124232012",
			},
		}
		if files[folder].has(expression):
			tex = load("res://Assets/%s/%s.png" % [folder, files[folder][expression]]) as Texture2D
	if tex == null:
		if key == "karani":
			tex = karani
		elif key == "ez":
			tex = ez
	if tex == null:
		return
	_char_tween.tween_callback(func():
		_char.texture = tex
		_char.position = Vector2(
				80.0 if on_left else SCREEN.x - 80.0 - CHAR_BOX.x, CHAR_TOP)
		_char.modulate = Color(tint.r, tint.g, tint.b, 0.0))
	_char_tween.tween_property(_char, "modulate:a", 1.0, 0.5)
func _set_hum(on: bool) -> void:
	if on == _hum_on:
		return
	_hum_on = on
	if _hum.stream == null:
		return
	if _hum_tween:
		_hum_tween.kill()
	_hum_tween = create_tween()
	if on:
		_hum.volume_db = -40.0
		_hum.play()
		_hum_tween.tween_property(_hum, "volume_db", HUM_DB, 1.5)
	else:
		_hum_tween.tween_property(_hum, "volume_db", -60.0, 1.0)
		_hum_tween.tween_callback(_hum.stop)
