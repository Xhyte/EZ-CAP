extends CanvasLayer
# Puzzle 205: seret 9 kepingan relief ke tempat aslinya di box topi.
# Tiap gambar kepingan berukuran penuh (1293x860) dan sudah pas posisinya kalau diletakkan di board_origin.

signal solved

@export var backdrop: Texture2D
@export var kepingan_gambar: Array[Texture2D] = []   # 01.png sampai 09.png, urut
@export var board_origin := Vector2(313, 110)        # posisi kiri atas relief utuh
@export var snap_dist := 40.0

var root: Control
var info: Label
var piece_layer: Control
var pieces: Array[TextureRect] = []
var masks: Array[Image] = []
var rects: Array[Rect2i] = []
var drag := -1
var grab := Vector2.ZERO
var _selesai := false

func _ready() -> void:
	layer = 9
	pieces.resize(9)
	masks.resize(9)
	rects.resize(9)
	_build()
	root.visible = false

func _build() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.9)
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

	# bayangan samar tiap kepingan di tempat aslinya (petunjuk)
	for i in mini(9, kepingan_gambar.size()):
		var g := TextureRect.new()
		g.texture = kepingan_gambar[i]
		g.position = board_origin
		g.modulate = Color(1, 1, 1, 0.12)
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(g)

	piece_layer = Control.new()
	piece_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	piece_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(piece_layer)

	for i in mini(9, kepingan_gambar.size()):
		var tex := kepingan_gambar[i]
		var im := tex.get_image()
		if im.is_compressed():
			im.decompress()
		masks[i] = im
		rects[i] = im.get_used_rect()
		var t := TextureRect.new()
		t.texture = tex
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_SCALE
		t.size = tex.get_size()
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.set_meta("p", i)
		t.visible = false
		piece_layer.add_child(t)
		pieces[i] = t

	info = Label.new()
	info.position = Vector2(0, 30)
	info.size = Vector2(1920, 70)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 44)
	info.add_theme_color_override("font_outline_color", Color.BLACK)
	info.add_theme_constant_override("outline_size", 8)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(info)

	var tutup := Button.new()
	tutup.text = "Tutup"
	tutup.add_theme_font_size_override("font_size", 40)
	tutup.custom_minimum_size = Vector2(200, 80)
	tutup.position = Vector2(1660, 960)
	tutup.pressed.connect(close)
	root.add_child(tutup)

func open() -> void:
	if GameState.relief_pos.size() != 9:
		GameState.relief_pos.clear()
		for i in 9:
			GameState.relief_pos.append(Vector2(-99999, -99999))
	drag = -1
	var punya := 0
	for p in 9:
		var n := pieces[p]
		if n == null:
			continue
		var owned: bool = GameState.relief_punya[p]
		n.visible = owned
		if not owned:
			continue
		punya += 1
		if GameState.relief_pas[p]:
			n.position = board_origin
			piece_layer.move_child(n, 0)
		else:
			if GameState.relief_pos[p].x < -9000.0:
				GameState.relief_pos[p] = _acak_pos(p)
			n.position = GameState.relief_pos[p]
	if punya == 0:
		info.text = "Kosong. Mungkin ada kepingan di sekitar sini."
	elif punya < 9:
		info.text = "Masih ada kepingan yang belum ketemu."
	else:
		info.text = "Seret kepingan ke tempatnya."
	root.visible = true

func close() -> void:
	drag = -1
	root.visible = false

func _process(_delta: float) -> void:
	if root == null:
		return
	if root.visible and GameState.threat_active:
		close()

func _acak_pos(p: int) -> Vector2:
	var r := rects[p]
	var x := randf_range(40.0 - r.position.x, 1880.0 - r.end.x)
	var y := randf_range(130.0 - r.position.y, 1040.0 - r.end.y)
	return Vector2(x, y)

func _hit(p: int, m: Vector2) -> bool:
	var im := masks[p]
	if im == null:
		return false
	var l := Vector2i(m - pieces[p].position)
	if l.x < 0 or l.y < 0 or l.x >= im.get_width() or l.y >= im.get_height():
		return false
	return im.get_pixelv(l).a > 0.1

func _input(event: InputEvent) -> void:
	if root == null or not root.visible or _selesai:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_ambil(root.get_local_mouse_position())
		else:
			_lepas()
	elif event is InputEventMouseMotion and drag >= 0:
		_geser(root.get_local_mouse_position())

func _ambil(m: Vector2) -> void:
	for i in range(piece_layer.get_child_count() - 1, -1, -1):
		var c := piece_layer.get_child(i)
		var p: int = c.get_meta("p")
		if not c.visible or GameState.relief_pas[p]:
			continue
		if _hit(p, m):
			drag = p
			grab = m - pieces[p].position
			piece_layer.move_child(c, -1)
			get_viewport().set_input_as_handled()
			return

func _geser(m: Vector2) -> void:
	var r := rects[drag]
	var pos := m - grab
	pos.x = clampf(pos.x, -r.position.x, 1920.0 - r.end.x)
	pos.y = clampf(pos.y, -r.position.y, 1080.0 - r.end.y)
	pieces[drag].position = pos
	GameState.relief_pos[drag] = pos

func _lepas() -> void:
	if drag < 0:
		return
	var p := drag
	drag = -1
	if pieces[p].position.distance_to(board_origin) <= snap_dist:
		pieces[p].position = board_origin
		GameState.relief_pos[p] = board_origin
		GameState.relief_pas[p] = true
		piece_layer.move_child(pieces[p], 0)
		_cek()

func _cek() -> void:
	for p in 9:
		if not GameState.relief_pas[p]:
			return
	_selesai = true
	info.text = "Klik!"
	await get_tree().create_timer(0.9, false).timeout
	close()
	solved.emit()
