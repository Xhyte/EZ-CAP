extends "res://Scripts/level_base.gd"
# Loker: pintu terbuka -> langkah mendekat -> Mbah Yan berada di kelas beberapa detik
# (selama itu QTE berulang dengan jeda, mata turun pelan) -> langkah menjauh -> boleh keluar.

@export var approach_time := 4.0          # lama suara langkah mendekat
@export var presence_min := 10.0          # lama Mbah Yan berada di kelas (acak min..max)
@export var presence_max := 18.0
@export var qte_gap := 2.0                # jeda antar QTE
@export var leave_time := 3.0             # lama suara langkah menjauh
@export var door_sound: AudioStream = preload("res://Sound/smashing-door.mp3")
@export var door_delay := 1.0             # jeda setelah suara pintu sebelum langkah terdengar
@export var eye_posisi: Array[Rect2] = []   # tiap titik: Position (x,y) + Size (lebar,tinggi). Kosong = pakai Eye di editor
@export var eye_rotasi: Array[float] = []   # derajat, urutannya sama dengan eye_posisi (kurang dari itu = pakai rotasi Eye di editor)
@export var intip_min := 1.0                  # lama dia menatap ke dalam (detik, acak min..max)
@export var intip_max := 1.8
@export var jeda_min := 1.5                   # lama dia menghilang sebelum muncul lagi
@export var jeda_max := 3.5
@export var suara_dekat: Array[AudioStream] = []   # suara kecil acak di luar loker
@export var suara_jeda_min := 2.0
@export var suara_jeda_max := 5.0
@export var suara_volume_min := -26.0
@export var suara_volume_max := -14.0

@onready var skill_check = $Skillcheck
@onready var exit_slit = $ExitSlit
@onready var eye: Control = $Eye
@onready var footsteps = $Footsteps
@onready var lapisan: ColorRect = $Gelap
var eye_home := Vector2.ZERO             # tempat mata mengintip (posisi Eye di editor)
var eye_size := Vector2.ZERO
var eye_rot := 0.0
var gelap_base := 0.3

var door_player := AudioStreamPlayer.new()
var hum_player := AudioStreamPlayer.new()
var acak_player := AudioStreamPlayer.new()
var threat_running := false
var presence_left := 0.0                  # sisa waktu Mbah Yan di kelas (detik)

func _ready() -> void:
	super._ready()
	door_player.stream = door_sound
	add_child(door_player)
	var hum := load("res://Sound/Fluorescent Light Humming.mp3")
	if hum is AudioStreamMP3:
		hum.loop = true
	hum_player.stream = hum
	hum_player.volume_db = -50.0
	add_child(hum_player)
	add_child(acak_player)
	eye.visible = false
	eye_home = eye.position
	eye_size = eye.size
	eye_rot = eye.rotation_degrees
	gelap_base = lapisan.color.a
	if GameState.threat_active:
		GameState.threat_active = false
		start_threat()
	else:
		show_message("Tidak ada siapa-siapa. Aman.")

# Waktu keberadaan Mbah Yan berkurang lewat _process, jadi ikut berhenti saat pause.
func _process(delta: float) -> void:
	if presence_left > 0.0:
		presence_left -= delta

# Jalan pintas untuk menguji: tekan T.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_T:
		start_threat()

func start_threat() -> void:
	if threat_running:
		return
	threat_running = true
	_lock_exit(true)

	# 0. Dia membuka pintu kelas
	show_message("Pintu terbuka... dia masuk.")
	await _wait(1.0)
	if not is_inside_tree():
		return
	if door_player.stream:
		door_player.play()
	await _wait(door_delay)
	if not is_inside_tree():
		return

	show_message("Langkah mendekat... jangan bergerak.")
	hum_player.play()
	create_tween().tween_property(hum_player, "volume_db", -22.0, approach_time)

	# 1. Langkah makin dekat
	if footsteps.stream:
		footsteps.volume_db = -20.0
		footsteps.play()
		create_tween().tween_property(footsteps, "volume_db", 0.0, approach_time)
	await _wait(approach_time)
	if not is_inside_tree():
		return

	# 2. Mbah Yan ada di kelas: mata turun pelan, QTE berulang sampai waktunya habis
	if GameState.tutorial_201 == 1:
		await Dialog.say([
			["Ez", "Dia sudah masuk. Jangan bergerak.", "serius"],
			["Ez", "Kalau matanya muncul di celah, tekan Space atau klik saat jarum masuk zona putih.", "waspada"],
		])
		if not is_inside_tree():
			return
	presence_left = randf_range(presence_min, presence_max)
	_suara_loop()
	_kedip_loop()
	while presence_left > 0.0:
		skill_check.start()
		var ok: bool = await skill_check.finished
		if not is_inside_tree():
			return
		if not ok:
			await Jumpscare.play()
			if not is_inside_tree():
				return
			GameState.lose_sanity(25)
			if GameState.is_dead:
				return                        # layar game over yang mengambil alih
		await _wait(qte_gap)                  # jeda sebelum QTE berikutnya
		if not is_inside_tree():
			return
	eye.visible = false
	lapisan.color.a = gelap_base

	# 3. Langkah menjauh, baru boleh keluar
	show_message("Langkah menjauh...")
	var tw := create_tween()
	tw.tween_property(hum_player, "volume_db", -50.0, leave_time)
	tw.tween_callback(hum_player.stop)
	if footsteps.stream:
		create_tween().tween_property(footsteps, "volume_db", -40.0, leave_time)
	await _wait(leave_time)
	if not is_inside_tree():
		return
	footsteps.stop()
	show_message("Sudah aman.")
	_lock_exit(false)
	threat_running = false
	# Dialog pasca-loker di kelas 201 hanya boleh muncul setelah tutorial ancaman selesai.
	if GameState.tutorial_201 == 1:
		GameState.narrative_flags["201_event_selesai"] = true

# Timer yang ikut berhenti saat game di-pause (create_timer biasa tidak).
func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout

func _lock_exit(on: bool) -> void:
	exit_slit.locked = on
	exit_slit.locked_text = "Jangan bergerak..."


func _kedip_loop() -> void:
	eye.visible = false
	var terakhir := -1
	await _wait(randf_range(1.0, 2.5))              # jeda sebelum kemunculan pertama
	while presence_left > 0.0 and is_inside_tree():
		# pilih tempat muncul (tidak sama dengan yang sebelumnya)
		if eye_posisi.size() > 0:
			var i := randi() % eye_posisi.size()
			if eye_posisi.size() > 1 and i == terakhir:
				i = (i + 1) % eye_posisi.size()
			terakhir = i
			eye.position = eye_posisi[i].position
			eye.size = eye_posisi[i].size
			eye.rotation_degrees = eye_rotasi[i] if i < eye_rotasi.size() else eye_rot
		else:
			eye.position = eye_home
			eye.size = eye_size
			eye.rotation_degrees = eye_rot
		# muncul mendadak, lampu berkedip sekali
		eye.visible = true
		lapisan.color.a = 0.8
		await _wait(0.07)
		if not is_inside_tree():
			return
		lapisan.color.a = gelap_base + 0.15
		await _wait(randf_range(intip_min, intip_max))   # menatap ke dalam
		if not is_inside_tree():
			return
		# hilang mendadak
		eye.visible = false
		lapisan.color.a = gelap_base
		await _wait(randf_range(jeda_min, jeda_max))     # menghilang
		if not is_inside_tree():
			return
	eye.visible = false
	lapisan.color.a = gelap_base

func _suara_loop() -> void:
	await _wait(randf_range(suara_jeda_min, suara_jeda_max))
	while presence_left > 0.0 and is_inside_tree():
		if suara_dekat.size() > 0:
			acak_player.stream = suara_dekat.pick_random()
			acak_player.volume_db = randf_range(suara_volume_min, suara_volume_max)
			acak_player.pitch_scale = randf_range(0.85, 1.05)
			acak_player.play()
		await _wait(randf_range(suara_jeda_min, suara_jeda_max))
