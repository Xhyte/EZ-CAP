extends CanvasLayer
# Close-up item: gambar di tengah layar + keterangan + tombol Tutup.
# Pemakaian:  await ItemPopup.tampil([gambar], "Keterangan")
# gambar boleh lebih dari satu (ditumpuk). potong = true: tepi transparan dibuang (untuk kepingan).

signal closed

var root: Control
var holder: Control
var label: Label
var tombol: Button
var _terbuka := false
func _ready() -> void:
	layer = 70
	_build()
	root.visible = false

func _build() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.85)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(dim)

	holder = Control.new()
	holder.position = Vector2(460, 110)
	holder.size = Vector2(1000, 640)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(holder)

	label = Label.new()
	label.position = Vector2(260, 780)
	label.size = Vector2(1400, 110)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 40)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 8)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(label)

	tombol = Button.new()
	tombol.text = "Tutup"
	tombol.add_theme_font_size_override("font_size", 36)
	tombol.custom_minimum_size = Vector2(200, 70)
	tombol.position = Vector2(860, 930)
	tombol.pressed.connect(_tutup)
	root.add_child(tombol)

func tampil(gambar: Array, teks := "", potong := true, teks_tombol := "Tutup") -> void:
	if _terbuka:
		return
	_terbuka = true
	for c in holder.get_children():
		c.queue_free()
	for g in gambar:
		var t := g as Texture2D
		if t == null:
			continue
		var gbr := TextureRect.new()
		gbr.texture = _potong(t) if potong else t
		gbr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gbr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		gbr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		gbr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(gbr)
	label.text = teks
	tombol.text = teks_tombol
	tombol.reset_size()
	tombol.position.x = (1920.0 - tombol.size.x) / 2.0
	GameState.calm_begin()
	root.modulate.a = 0.0
	root.visible = true
	create_tween().tween_property(root, "modulate:a", 1.0, 0.2)
	await closed

func _unhandled_input(event: InputEvent) -> void:
	if _terbuka and event.is_action_pressed("ui_cancel"):
		_tutup()
		get_viewport().set_input_as_handled()

func _tutup() -> void:
	if not _terbuka:
		return
	_terbuka = false
	root.visible = false
	GameState.calm_end()
	closed.emit()

func _potong(t: Texture2D) -> Texture2D:
	var im := t.get_image()
	if im == null:
		return t
	if im.is_compressed():
		im.decompress()
	var r := im.get_used_rect()
	if r.size.x < 4 or r.size.y < 4:
		return t
	var at := AtlasTexture.new()
	at.atlas = t
	at.region = Rect2(r)
	return at
