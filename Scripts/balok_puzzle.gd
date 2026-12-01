extends CanvasLayer
# Puzzle 205: 9 balok batu 3x3. Klik balok untuk memutarnya 90 derajat sampai gambarnya cocok.
# Satu balok hilang (dicari di ruangan, lalu dipasang). Progres disimpan di GameState.

signal solved

@export var backdrop: Texture2D                   # gambar close-up box (opsional)
@export var balok_gambar: Array[Texture2D] = []   # 9 gambar, urut kiri ke kanan, atas ke bawah
@export var index_hilang := 8                     # balok yang hilang (0 = kiri atas, 8 = kanan bawah)
@export var cell_size := 230.0
@export var gap := 8.0
@export var grid_offset := Vector2.ZERO           # geser seluruh grid kalau perlu

var root: Control
var info: Label
var cells: Array[TextureButton] = []
var _tw := {}
var _selesai := false

func _ready() -> void:
	layer = 9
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

	info = Label.new()
	info.position = Vector2(0, 40)
	info.size = Vector2(1920, 70)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 44)
	info.add_theme_color_override("font_outline_color", Color.BLACK)
	info.add_theme_constant_override("outline_size", 8)
	root.add_child(info)

	var w := cell_size * 3.0 + gap * 2.0
	var origin := Vector2((1920.0 - w) / 2.0, 170.0) + grid_offset
	for i in 9:
		var col := floori(i / 3.0)
		var row := i % 3
		var pos := origin + Vector2(col, row) * (cell_size + gap)

		var bg := ColorRect.new()
		bg.color = Color(0, 0, 0, 0.45)
		bg.position = pos
		bg.size = Vector2(cell_size, cell_size)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(bg)

		var b := TextureButton.new()
		b.ignore_texture_size = true
		b.stretch_mode = TextureButton.STRETCH_SCALE
		b.size = Vector2(cell_size, cell_size)
		b.position = pos
		b.pivot_offset = Vector2(cell_size, cell_size) / 2.0
		b.pressed.connect(_on_cell.bind(i))
		root.add_child(b)
		cells.append(b)

	var tutup := Button.new()
	tutup.text = "Tutup"
	tutup.add_theme_font_size_override("font_size", 40)
	tutup.custom_minimum_size = Vector2(200, 80)
	tutup.position = Vector2(1660, 940)
	tutup.pressed.connect(close)
	root.add_child(tutup)

func open() -> void:
	if GameState.balok_rot.is_empty():
		_acak()
	root.visible = true
	info.text = "Putar balok sampai gambarnya utuh."
	_refresh()

func close() -> void:
	root.visible = false

# Mbah Yan datang: panel ditutup supaya pemain bisa sembunyi. Progres tetap tersimpan.
func _process(_delta: float) -> void:
	if root == null:
		return
	if root.visible and GameState.threat_active:
		close()

func _acak() -> void:
	GameState.balok_rot.clear()
	for i in 9:
		GameState.balok_rot.append(randi_range(1, 3))   # semua balok perlu diputar

func _refresh() -> void:
	for i in 9:
		var b := cells[i]
		var ada := not (i == index_hilang and not GameState.balok_terpasang)
		if ada and i < balok_gambar.size():
			b.texture_normal = balok_gambar[i]
		else:
			b.texture_normal = null
		b.rotation_degrees = GameState.balok_rot[i] * 90.0

func _on_cell(i: int) -> void:
	if _selesai:
		return
	# slot kosong: pasang balok yang hilang kalau sudah ditemukan
	if i == index_hilang and not GameState.balok_terpasang:
		if GameState.punya_balok:
			GameState.balok_terpasang = true
			info.text = "Balok terpasang."
			_refresh()
		else:
			info.text = "Ada satu balok yang hilang..."
		return
	GameState.balok_rot[i] = (GameState.balok_rot[i] + 1) % 4
	var b := cells[i]
	if _tw.has(i) and _tw[i]:
		_tw[i].kill()
	var t := create_tween()
	_tw[i] = t
	t.tween_property(b, "rotation_degrees", b.rotation_degrees + 90.0, 0.12)
	t.finished.connect(func(): b.rotation_degrees = GameState.balok_rot[i] * 90.0)
	_cek()

func _cek() -> void:
	if not GameState.balok_terpasang:
		return
	for r in GameState.balok_rot:
		if r % 4 != 0:
			return
	_selesai = true
	info.text = "Klik!"
	await get_tree().create_timer(0.9, false).timeout
	close()
	solved.emit()
