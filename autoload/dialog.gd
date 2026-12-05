extends CanvasLayer

signal finished

var root: Control
var name_label: Label
var text_label: Label
var portrait: TextureRect
var kiri: TextureRect     # Karani (kiri)
var kanan: TextureRect    # Ez dan lainnya (kanan)
var _ekspresi := {}       # ekspresi terakhir tiap karakter dalam satu dialog
var _tween: Tween
var _active := false
var _typing := false
var _advance := false
var _session := 0
var _ketik := AudioStreamPlayer.new()
var _huruf := 0
var _lewati := false

const KIRI := ["Karani", "Kara"]
const ALIAS := {"Kara": "Karani", "Mbak Asha": "Asha"}

# nama ekspresi -> nama file (tanpa .png). "normal" wajib ada tiap karakter.
const FOLDER := {
	"Ez": "res://Assets/Ez/",
	"Karani": "res://Assets/Kara/",
	"Raini": "res://Assets/Raini/",
	"Asha": "res://Assets/Asha/",
}
const EKSPRESI := {
	"Ez": {
		"normal": "Tak berjudul276_20261124231546",
		"lirik": "Tak berjudul276_20261124231614",
		"senang": "Tak berjudul276_20261124231941",
		"senyum": "Tak berjudul276_20261124232012",
		"tenang": "Tak berjudul276_20261124232633",
		"tawa": "Tak berjudul276_20261124232719",
		"udeng": "Tak berjudul276_20261201215631",
		"udeng_senang": "Tak berjudul276_20261201215649",
		"udeng_tawa": "Tak berjudul276_20261201215721",
		"bicara": "Tak_berjudul276_20261125162651",
		"tegang": "Tak_berjudul276_20261125162709",
		"serius": "Tak_berjudul276_20261125163220",
		"waspada": "Tak_berjudul276_20261125163239",
		"sedih": "Tak berjudul276_20261124231614",
		"marah": "Tak_berjudul276_20261125162709",
	},
	"Karani": {
		"normal": "Kara2_20261126143404",
		"senyum": "Kara2_20261126143420",
		"senang": "Kara2_20261126143439",
		"bingung": "Kara2_20261126143933",
		"marah": "Kara2_20261126143933",
		"lega": "Kara2_20261126143520",
		"datar": "Kara2_20261126143445",
		"tenang": "Kara2_20261126143520",
		"tawa": "Kara2_20261126143537",
		"pucat_tenang": "Kara2_20261126143751",
		"pucat_tawa": "Kara2_20261126143827",
		"pucat_senyum": "Kara2_20261126143915",
		"sedih": "Kara2_20261126143925",
		"cemas": "Kara2_20261126143933",
		"kaget": "Kara2_20261126143945",
		"takut": "Kara2_20261126143955",
	},
	"Raini": {
		"normal": "Tak_berjudul278_20261129115528",
		"sedih": "Tak_berjudul278_20261128155439",
		"senyum": "Tak_berjudul278_20261128155343",
	},
	"Asha": {
		"normal": "Tak_berjudul277_20261126110531",
		"pucat": "Tak_berjudul277_20261129112631",
		"sedih": "Tak_berjudul277_20261129112616",
		"kaget": "Tak_berjudul277_20261129112600",
	},
}

func _ready() -> void:
	layer = 80
	_build()
	add_child(_ketik)
	_ketik.volume_db = -14.0
	if ResourceLoader.exists("res://Sound/digital-text-sound.mp3"):
		_ketik.stream = load("res://Sound/digital-text-sound.mp3")
	root.visible = false
	
func _process(_delta: float) -> void:
	if not _typing or _ketik.stream == null:
		return
	var n := int(text_label.visible_ratio * text_label.text.length())
	if n < _huruf + 2:          # bunyi tiap 2 huruf
		return
	_huruf = n
	if name_label.text == "":   # narasi: sunyi
		return
	match name_label.text:
		"Ez":
			_ketik.pitch_scale = randf_range(0.7, 0.85)
		"Karani", "Kara":
			_ketik.pitch_scale = randf_range(1.0, 1.15)
		"Raini":
			_ketik.pitch_scale = randf_range(1.25, 1.4)
		"Asha", "Mbak Asha":
			_ketik.pitch_scale = randf_range(0.9, 1.0)
		_:
			_ketik.pitch_scale = randf_range(0.9, 1.1)
	_ketik.play()
			
			
func _build() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.gui_input.connect(_on_gui_input)
	add_child(root)

	kiri = _buat_sprite(Vector2(-40, 140))
	kanan = _buat_sprite(Vector2(1060, 140))

	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 80
	panel.offset_right = -80
	panel.offset_top = -280
	panel.offset_bottom = -40
	root.add_child(panel)

	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color(0.05, 0.03, 0.03, 0.9)
	gaya.border_color = Color(0.45, 0.08, 0.08)
	gaya.set_border_width_all(3)
	gaya.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", gaya)

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	panel.add_child(margin)

	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 20)
	margin.add_child(row)

	portrait = TextureRect.new()      # potret kecil lama, tidak dipakai lagi
	portrait.visible = false
	row.add_child(portrait)

	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(box)

	name_label = Label.new()
	name_label.add_theme_font_size_override("font_size", 34)
	name_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
	box.add_child(name_label)

	text_label = Label.new()
	text_label.add_theme_font_size_override("font_size", 38)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(text_label)
	var lewati := Button.new()
	lewati.text = "Lewati >>"
	lewati.focus_mode = Control.FOCUS_NONE
	lewati.add_theme_font_size_override("font_size", 26)
	lewati.position = Vector2(1640, 30)
	lewati.pressed.connect(_lewati_semua)
	root.add_child(lewati)

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		_lanjutkan_dialog()

func _input(event: InputEvent) -> void:
	if not _active:
		return

	if event is InputEventKey \
			and event.pressed \
			and not event.echo \
			and event.keycode == KEY_SPACE:
		get_viewport().set_input_as_handled()
		_lanjutkan_dialog()

func _lanjutkan_dialog() -> void:
	if _typing:
		if _tween:
			_tween.kill()
		text_label.visible_ratio = 1.0
		_typing = false
	else:
		_advance = true

# Pemakaian: await Dialog.say([["Ez", "Akhirnya kamu bangun.", "senang"], ["Karani", "Siapa kamu?"]])
# Elemen ketiga (ekspresi) boleh dikosongkan: ekspresi terakhir dipakai terus.
func say(lines: Array) -> void:
	if _active:
		return
	_session += 1
	var session := _session
	_active = true
	_ekspresi.clear()
	_lewati = false
	GameState.calm_begin()
	root.visible = true
	kiri.visible = false
	kanan.visible = false
	for line in lines:
		if _lewati:
			break
		if session != _session:
			return
		var who: String = line[0]
		var text: String = line[1]
		var ekspresi: String = line[2] if line.size() > 2 else ""
		_set_portrait(who, ekspresi)
		name_label.text = who
		text_label.text = text
		text_label.visible_ratio = 0.0
		_typing = true
		_huruf = 0
		_advance = false
		_tween = create_tween()
		_tween.tween_property(text_label, "visible_ratio", 1.0, maxf(0.3, text.length() * 0.03))
		_tween.finished.connect(func(): _typing = false)
		while not _advance and session == _session:
			await get_tree().process_frame
		if session != _session:
			return
	root.visible = false
	_active = false
	GameState.calm_end()
	finished.emit()

func cancel() -> void:
	if not _active:
		return
	_session += 1
	if _tween and _tween.is_running():
		_tween.kill()
	root.visible = false
	_active = false
	_typing = false
	_advance = false
	GameState.calm_end()
	finished.emit()

func _set_portrait(who: String, ekspresi := "") -> void:
	if ekspresi == "hilang":
		var t := create_tween()
		t.tween_property(kanan, "modulate:a", 0.0, 1.2)
		t.tween_callback(func(): kanan.visible = false)
		return
	var tokoh: String = ALIAS.get(who, who)
	var sisi: TextureRect = null
	if EKSPRESI.has(tokoh):
		if ekspresi != "":
			_ekspresi[tokoh] = ekspresi
		var kunci: String = _ekspresi.get(tokoh, "normal")
		if not EKSPRESI[tokoh].has(kunci):
			push_warning("Ekspresi '%s' untuk %s tidak ada." % [kunci, tokoh])
			kunci = "normal"
		if tokoh == "Ez" and GameState.topi_diberikan and not kunci.begins_with("udeng"):
			match kunci:
				"senang", "senyum":
					kunci = "udeng_senang"
				"tawa":
					kunci = "udeng_tawa"
				_:
					kunci = "udeng"
		if tokoh == "Ez" and GameState.topi_diberikan and not kunci.begins_with("udeng"):
			match kunci:
				"senang", "senyum":
					kunci = "udeng_senang"
				"tawa":
					kunci = "udeng_tawa"
				_:
					kunci = "udeng"
		sisi = kiri if who in KIRI else kanan
		sisi.texture = load(FOLDER[tokoh] + EKSPRESI[tokoh][kunci] + ".png")
		sisi.visible = true
	for s in [kiri, kanan]:
		var warna := Color.WHITE if s == sisi else Color(0.4, 0.4, 0.45)
		create_tween().tween_property(s, "modulate", warna, 0.15)

func _buat_sprite(pos: Vector2) -> TextureRect:
	var s := TextureRect.new()
	s.position = pos
	s.size = Vector2(900, 940)
	s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.visible = false
	root.add_child(s)
	return s
	
func _lewati_semua() -> void:
	_lewati = true
	if _tween:
		_tween.kill()
	_typing = false
	_advance = true
