extends CanvasLayer
# Puzzle 205: 9 balok batu 3x3. Klik balok untuk memutarnya 90 derajat sampai gambarnya cocok.
# Satu balok hilang (dicari di ruangan, lalu dipasang). Progres disimpan di GameState.
# Ukuran tiap baris mengikuti proporsi gambar (bingkai hitam dibuang otomatis).

signal solved

@export var backdrop: Texture2D                   # gambar close-up box (opsional)
@export var balok_gambar: Array[Texture2D] = []   # 9 gambar, nomor 0..8 (kolom demi kolom: atas ke bawah, kiri ke kanan)
@export var index_hilang := 8                     # balok yang hilang
@export var cell_w := 340.0                       # lebar tiap balok (tingginya menyesuaikan gambar)
@export var gap := 8.0
@export var grid_offset := Vector2.ZERO           # geser seluruh grid kalau perlu

var root: Control
var info: Label
var cells: Array[TextureButton] = []
var inner: Array[Vector2] = []                    # ukuran isi tiap sel
var gambar_siap: Array[Texture2D] = []
var ukuran_siap: Array[Vector2] = []
var _tw := {}
var _selesai := false

func _ready() -> void:
	layer = 9
	_siapkan_gambar()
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

	# tinggi tiap baris = rata-rata proporsi gambar di baris itu
	var heights: Array[float] = []
	for row in 3:
		var total := 0.0
		for col in 3:
			var k := col * 3 + row
			var sz: Vector2 = ukuran_siap[k] if k < ukuran_siap.size() else Vector2.ZERO
			total += (sz.y / sz.x) if sz.x > 0.0 else 0.75
		heights.append(cell_w * total / 3.0)

	var w_total := cell_w * 3.0 + gap * 2.0
	var h_total := heights[0] + heights[1] + heights[2] + gap * 2.0
	var origin := Vector2((1920.0 - w_total) / 2.0, 120.0 + (810.0 - h_total) / 2.0) + grid_offset

	for i in 9:
		var col := floori(i / 3.0)
		var row := i % 3
		var y := origin.y
		for r in row:
			y += heights[r] + gap
		var pos := Vector2(origin.x + col * (cell_w + gap), y)
		var cell := Vector2(cell_w, heights[row])

		var bg := ColorRect.new()
		bg.color = Color(0.09, 0.07, 0.055, 1.0)          # bingkai gelap seragam
		bg.position = pos
		bg.size = cell
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(bg)

		var isi := cell - Vector2(12, 12)
		inner.append(isi)
		var b := TextureButton.new()
		b.ignore_texture_size = true
		b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_COVERED
		b.size = isi
		b.position = pos + Vector2(6, 6)
		b.pivot_offset = isi / 2.0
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

# Saat berdiri (90/270 derajat) gambar diperkecil supaya muat di kotak yang sama.
func _skala(i: int, rot: int) -> Vector2:
	if rot % 2 == 0:
		return Vector2.ONE
	var s := minf(inner[i].x / inner[i].y, inner[i].y / inner[i].x)
	return Vector2(s, s)

func _refresh() -> void:
	for i in 9:
		var b := cells[i]
		var ada := not (i == index_hilang and not GameState.balok_terpasang)
		if ada:
			var t: Texture2D = gambar_siap[i] if i < gambar_siap.size() else null
			if t == null and i < balok_gambar.size():
				t = balok_gambar[i]
			b.texture_normal = t
		else:
			b.texture_normal = null
		b.rotation_degrees = GameState.balok_rot[i] * 90.0
		b.scale = _skala(i, GameState.balok_rot[i])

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
	var rot: int = GameState.balok_rot[i]
	var b := cells[i]
	if _tw.has(i) and _tw[i]:
		_tw[i].kill()
	var t := create_tween()
	_tw[i] = t
	t.tween_property(b, "rotation_degrees", b.rotation_degrees + 90.0, 0.12)
	t.parallel().tween_property(b, "scale", _skala(i, rot), 0.12)
	t.finished.connect(func():
		b.rotation_degrees = rot * 90.0
		b.scale = _skala(i, rot))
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

# Potong bingkai hitam dan tepi transparan tiap gambar balok.
func _siapkan_gambar() -> void:
	for tex in balok_gambar:
		if tex == null:
			gambar_siap.append(null)
			ukuran_siap.append(Vector2.ZERO)
			continue
		var im := tex.get_image()
		if im.is_compressed():
			im.decompress()
		var r := _isi(im, im.get_used_rect())
		if r.size.x < 20 or r.size.y < 20:
			r = im.get_used_rect()      # potongan gagal, pakai ukuran asli
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(r)
		gambar_siap.append(at)
		ukuran_siap.append(Vector2(r.size))

func _isi(im: Image, r: Rect2i) -> Rect2i:
	var x0 := r.position.x
	var y0 := r.position.y
	var x1 := r.end.x
	var y1 := r.end.y
	while y0 < y1 and _baris_gelap(im, y0, x0, x1):
		y0 += 1
	while y1 > y0 and _baris_gelap(im, y1 - 1, x0, x1):
		y1 -= 1
	while x0 < x1 and _kolom_gelap(im, x0, y0, y1):
		x0 += 1
	while x1 > x0 and _kolom_gelap(im, x1 - 1, y0, y1):
		x1 -= 1
	return Rect2i(x0, y0, x1 - x0, y1 - y0).grow(-4)

func _baris_gelap(im: Image, y: int, x0: int, x1: int) -> bool:
	var total := 0.0
	for x in range(x0, x1):
		var c := im.get_pixel(x, y)
		total += c.get_luminance() * c.a
	return total / maxf(x1 - x0, 1) < 0.09

func _kolom_gelap(im: Image, x: int, y0: int, y1: int) -> bool:
	var total := 0.0
	for y in range(y0, y1):
		var c := im.get_pixel(x, y)
		total += c.get_luminance() * c.a
	return total / maxf(y1 - y0, 1) < 0.09
