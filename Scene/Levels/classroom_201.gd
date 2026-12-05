extends "res://Scripts/level_base.gd"

@onready var kaset = $kaset
@onready var closeup_kaset = $CloseupKaset
@onready var kunci = $kunci

func _ready() -> void:
	super()
	kaset.visible = not GameState.punya_kaset
	kaset.clicked.connect(closeup_kaset.open)
	kunci.visible = not GameState.punya_kunci
	kunci.clicked.connect(_ambil_kunci)
	closeup_kaset.get_node("Ambil").pressed.connect(_ambil_kaset)
	$ThreatDirector.caught.connect(_tertangkap)
	match GameState.tutorial_201:
		0:
			_awal()
		1:
			if GameState.narrative_flags.has("201_event_selesai"):
				_setelah_loker()
			else:
				# Jangan tampilkan dialog keluar loker sebelum event pengenalan selesai.
				$ThreatDirector.trigger()
		2:
			_normal()

func _awal() -> void:
	await get_tree().create_timer(0.5).timeout
	await Dialog.say([
		["", "Bangku-bangku tertata rapi. Kelas itu terasa lebih dingin daripada yang Kara ingat."],
		["Karani", "Ini kelasku. Tempat dudukku. Kenapa dingin banget?", "cemas"],
		["Ez", "Udah lama nggak ada yang duduk.", "serius"],
		["Karani", "Tapi baru tadi sore...", "cemas"],
		["Ez", "Tadi sore menurut siapa?", "serius"],
		["Karani", "Itu... lemari kebuka sendiri, ya?", "kaget"],
		["Ez", "Dari tadi udah begitu. Inget-inget posisinya.", "waspada"],
		["Karani", "Kenapa? Ada apa di situ?", "cemas"],
		["Ez", "Nanti juga tau sendiri. Untuk sekarang, cari jalan keluar dulu.", "serius"],
	])

func _ambil_kaset() -> void:
	GameState.punya_kaset = true
	kaset.visible = false
	closeup_kaset.close()
	show_message("Kaset didapat.")
	if GameState.tutorial_201 == 0:
		await Dialog.say([
			["", "Label kaset itu hampir luntur. Hanya pesannya yang masih terbaca: 'dengarkan sampai habis'."],
			["Karani", "Kaset apa ini? Ada huruf R di sudutnya.", "cemas"],
			["Ez", "Bawa saja. Nanti kita dengarkan.", "waspada"],
		])
		await get_tree().create_timer(2.0).timeout
		GameState.tutorial_201 = 1
		$ThreatDirector.trigger()

func _ambil_kunci() -> void:
	if GameState.punya_kunci:
		return
	GameState.punya_kunci = true
	kunci.visible = false
	show_message("Kunci didapat.")
	_cek_stage1()
	await Dialog.say([
		["", "Angka 202 tergores di gantungan kunci itu. Kuncinya masih hangat."],
		["Karani", "Ini... tadi nggak ada di sini.", "kaget"],
		["Ez", "Ada. Tadi kamu belum lihat.", "serius"],
		["Karani", "Punya siapa?", "cemas"],
		["Ez", "Punya yang udah nggak butuh.", "serius"],
		["Ez", "Kunci itu mungkin untuk pintu kelas sebelah. Kamu bisa.", "senyum"],
	])

func _setelah_loker() -> void:
	await get_tree().create_timer(0.5).timeout
	await Dialog.say([
		["", "Kara keluar dengan lutut gemetar. Kelas itu tidak berubah, tapi rasanya baru saja mengenalnya."],
		["Karani", "Itu tadi... apa?", "takut"],
		["Ez", "Yang punya rumah. Kita cuma numpang.", "serius"],
		["Ez", "Kalau ketukannya bunyi, jangan dilawan. Cari lemari.", "waspada"],
		["Karani", "Aku nggak sanggup, Ez.", "cemas"],
		["Ez", "Sanggup. Tadi kamu udah ngelakuinnya.", "serius"],
		["Karani", "Kok kamu tenang banget sih?! Kamu bilang mau ngelindungin aku!", "marah"],
		["Ez", "Iya. Dari yang bisa kulawan. Yang tadi bukan.", "sedih"],
		["Ez", "Tadi itu baru permulaan. Berdiri dulu. Pelan-pelan.", "tenang"],
	])
	GameState.tutorial_201 = 2
	_cek_stage1()
	_normal()

func _normal() -> void:
	$ThreatDirector.auto = true
	$ThreatDirector._schedule()

func _cek_stage1() -> void:
	if GameState.punya_kunci and GameState.tutorial_201 == 2:
		GameState.selesaikan_stage(1)

# Pemain tidak sembunyi saat tutorial: ajari caranya, lalu ulangi ancamannya.
func _tertangkap() -> void:
	if GameState.tutorial_201 != 1 or GameState.is_dead:
		return
	await get_tree().create_timer(0.8).timeout
	if not GameState.narrative_flags.has("201_tegur"):
		GameState.narrative_flags["201_tegur"] = true
		await Dialog.say([
			["Ez", "Kamu masih berdiri di situ. Jangan.", "serius"],
			["Karani", "Dia... hampir...", "takut"],
			["Ez", "Dengar baik-baik. Kalau ada langkah kaki lalu ketukan, kamu cuma punya beberapa detik.", "serius"],
			["Ez", "Pergi ke lemari di pojok kelas dan sembunyi sebelum dia sampai.", "waspada"],
			["Karani", "Terus kalau dia masuk?", "cemas"],
			["Ez", "Diam saja di dalam. Aku yang bilang kapan aman.", "serius"],
		])
	else:
		await Dialog.say([
			["Ez", "Lemarinya. Cepat, sebelum dia sampai.", "serius"],
		])
	await get_tree().create_timer(2.0).timeout
	$ThreatDirector.trigger()
