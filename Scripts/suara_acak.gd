extends Node
# Suara jauh acak: ketukan, pintu, langkah. Tidak diputar saat dialog atau ancaman.

@export var suara: Array[AudioStream] = []
@export var butuh_stage := 1
@export var stage_tiap: Array[int] = []   # butuh stage tiap suara, urutan sama dengan Suara (kurang dari itu = pakai Butuh Stage)
@export var jeda_min := 25.0          # selang antar suara (detik, acak min..max)
@export var jeda_max := 60.0
@export var volume_min := -24.0       # makin minus makin pelan/jauh
@export var volume_max := -12.0
@export var maks := 0                 # 0 = tanpa batas per kunjungan ke scene

var _player := AudioStreamPlayer.new()
var _kali := 0

func _ready() -> void:
	add_child(_player)
	_loop()

func _loop() -> void:
	while is_inside_tree():
		await get_tree().create_timer(randf_range(jeda_min, jeda_max), false).timeout
		if not is_inside_tree():
			return
		var daftar := _boleh()
		if daftar.is_empty():
			continue
		if GameState.is_calm() or GameState.threat_active or SceneManager.busy:
			continue
		if maks > 0 and _kali >= maks:
			return
		_kali += 1
		_player.stream = daftar.pick_random()
		_player.volume_db = randf_range(volume_min, volume_max)
		_player.pitch_scale = randf_range(0.8, 1.05)
		_player.play()

# Suara yang stage-nya sudah tercapai.
func _boleh() -> Array[AudioStream]:
	var daftar: Array[AudioStream] = []
	for i in suara.size():
		var s: int = stage_tiap[i] if i < stage_tiap.size() else butuh_stage
		if GameState.stage_selesai >= s:
			daftar.append(suara[i])
	return daftar
