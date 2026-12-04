extends Control
# Sosok berdiri di area ini (setelah stage tertentu). Begitu kursor menyentuhnya, dia langsung hilang.
# Kotak node ini = tempat sosok berdiri sekaligus hitbox-nya.

@export var gambar: Array[Texture2D] = []   # satu dipilih acak tiap scene dimuat
@export var butuh_stage := 3
@export var tunda := 0.0                    # jeda (detik) antara kursor menyentuh dan dia hilang; 0 = langsung
@export var muncul_lagi := 0.0              # 0 = hilang selamanya; lebih dari 0 = muncul lagi setelah sekian detik
@export var kedip_lampu := true             # lampu berkedip saat dia hilang
@export var suara: AudioStream
@export var volume_db := -8.0

var tex: TextureRect
var sfx := AudioStreamPlayer.new()
var _kembali_pada := 0.0
var _menunggu := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	tex = TextureRect.new()
	tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tex.visible = false
	if not gambar.is_empty():
		tex.texture = gambar.pick_random()
	add_child(tex)
	sfx.stream = suara
	sfx.volume_db = volume_db
	add_child(sfx)

func _process(_delta: float) -> void:
	if gambar.is_empty():
		return
	var sudah := GameState.narrative_flags.has(_kunci())
	var ada := GameState.stage_selesai >= butuh_stage and not sudah \
			and Time.get_ticks_msec() / 1000.0 >= _kembali_pada \
			and not GameState.is_calm()
	tex.visible = ada
	if not ada or GameState.is_calm():
		return
	if _menunggu:
		return
	if get_global_rect().has_point(get_global_mouse_position()):
		_sentuh()

func _kunci() -> String:
	return "penampakan_" + str(get_path())

func _hilang() -> void:
	tex.visible = false
	if muncul_lagi > 0.0:
		_kembali_pada = Time.get_ticks_msec() / 1000.0 + muncul_lagi
	else:
		GameState.narrative_flags[_kunci()] = true
	if sfx.stream:
		sfx.play()
	if kedip_lampu:
		get_tree().call_group("flicker_light", "flicker_now")

func _sentuh() -> void:
	if tunda > 0.0:
		_menunggu = true
		await get_tree().create_timer(tunda, false).timeout
		_menunggu = false
	_hilang()
