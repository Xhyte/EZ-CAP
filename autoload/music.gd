extends Node
# Musik/ambience global. Lagu tetap jalan saat pindah scene kalau lagunya sama.

var player := AudioStreamPlayer.new()
var sekali := AudioStreamPlayer.new()   # lagu sekali putar, tidak ikut duck/stop
var target_db := -30.0     # volume normal (makin minus makin pelan)
var _tw: Tween
var _berhenti := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(player)
	add_child(sekali)

func play(stream: AudioStream, volume_db := -20.0) -> void:
	if stream == null or player.stream == stream:
		return
	target_db = volume_db
	_berhenti = false
	player.stream = stream
	player.volume_db = -40.0
	player.play()
	_fade_to(target_db, 1.0)

# Dipanggil SceneManager: pelankan saat layar hitam, keraskan lagi setelahnya.
func duck(on: bool, time := 0.4) -> void:
	if _berhenti:
		return
	_fade_to(-40.0 if on else target_db, time)

func stop() -> void:
	_berhenti = true
	_fade_to(-40.0, 0.8)
	_tw.tween_callback(func():
		player.stop()
		player.stream = null)

func _fade_to(db: float, time: float) -> void:
	if _tw:
		_tw.kill()
	_tw = create_tween()
	_tw.tween_property(player, "volume_db", db, time)

func play_sekali(stream: AudioStream, volume_db := -14.0) -> void:
	if stream == null or sekali.playing:
		return
	sekali.stream = stream
	sekali.volume_db = volume_db
	sekali.play()
