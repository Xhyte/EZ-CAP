extends "res://Scripts/level_base.gd"

@onready var radio = $radio
@onready var angklung = $angklung
@onready var closeup_radio = $CloseupRadio
@onready var puzzle = $AngklungPuzzle
@onready var raini = $RainiPojok

func _ready() -> void:
	super()
	radio.clicked.connect(_on_radio)
	angklung.clicked.connect(_on_angklung)
	closeup_radio.get_node("Pasang").pressed.connect(_pasang_kaset)
	puzzle.solved.connect(_on_solved)
	puzzle.wrong_answer.connect(_on_wrong_answer)
	if not GameState.narrative_flags.has("202_intro"):
		GameState.narrative_flags["202_intro"] = true
		_intro_ruang()

func _intro_ruang() -> void:
	await get_tree().create_timer(0.3).timeout
	# Selesaikan panel intro dulu agar Raini tidak terlihat di balik dialog.
	await Dialog.say([
		["", "Di meja guru ada radio tua dengan slot kaset yang kosong. Di pojok, satu kursi tertarik keluar."],
	])
	await _munculkan_raini()
	await Dialog.say([
		["Karani", "Tadi... ada orang di situ?", "cemas"],
		["Ez", "Mungkin. Dia belum mau dilihat.", "waspada"],
	])

# Raini muncul sebentar setelah panel intro ditutup, lalu hilang sebelum dialog reaksi.
func _munculkan_raini() -> void:
	raini.visible = true
	get_tree().call_group("flicker_light", "flicker_now")
	await get_tree().create_timer(1.0, false).timeout
	raini.visible = false

func _on_radio() -> void:
	if GameState.stage_selesai >= 2:
		show_message("Radionya sudah diam.")
	else:
		if not GameState.kaset_dipasang:
			await say_once("202_radio_hint", [
				["Karani", "Slotnya kosong... tapi suaranya dari mana?", "bingung"],
				["Ez", "Yang dia butuhin cuma kaset.", "bicara"],
			])
		closeup_radio.open()

func _pasang_kaset() -> void:
	if not GameState.punya_kaset:
		closeup_radio.say("Slot kasetnya kosong.")
		return
	if GameState.kaset_dipasang:
		closeup_radio.say("Kasetnya sudah terpasang. Dengarkan lagi kalau perlu.")
		puzzle.play_tape()
		return
	GameState.kaset_dipasang = true
	closeup_radio.say("Kaset berputar... dengarkan baik-baik.")
	puzzle.play_tape()
	await Dialog.say([
		["Ez", "Dengerin baik-baik. Yang pertama buat takut, yang kedua buat inget.", "bicara"],
		["", "Di sela getaran, terdengar bisikan yang nyaris tak tertangkap: 'bukan aku'."],
		["Ez", "Itu bagian yang nggak pernah didengerin siapa-siapa.", "sedih"],
		["Ez", "Sekarang coba tiru polanya di angklung. Dengerin jedanya.", "waspada"],
	])

func _on_angklung() -> void:
	if GameState.stage_selesai >= 2:
		show_message("Angklungnya sudah diam.")
	elif not GameState.kaset_dipasang:
		await say_once("202_angklung_hint", [
			["Karani", "Cuma satu? Satu bambu cuma bunyi satu nada, kan?", "bingung"],
			["Ez", "Satu cukup. Yang diinget bukan nadanya.", "serius"],
			["Karani", "Terus?", "cemas"],
			["Ez", "Dengerin jedanya.", "bicara"],
		])
	else:
		puzzle.open()

func _on_solved() -> void:
	GameState.selesaikan_stage(2)
	await Dialog.say([
		["", "Angklung itu bergetar sendiri, makin pelan, seperti seseorang yang menarik napas terakhirnya."],
		["Raini", "Kamu dengerin sampai habis.", "sedih"],
		["Karani", "Iya.", "cemas"],
		["Raini", "Yang lain nggak."],
		["Karani", "Aku... percaya.", "tenang"],
		["Raini", "Makasih.", "senyum"],
		["", "Sosok di bangku pojok memudar pelan. Kursinya kembali ke tempat semula, tanpa ada yang menariknya.", "hilang"],
		["Karani", "Dia... pergi?", "cemas"],
		["Ez", "Belum. Belum waktunya.", "waspada"],
		["Ez", "Ayo. Jalan berikutnya sudah terbuka.", "serius"],
	])

func _on_wrong_answer() -> void:
	if GameState.narrative_flags.has("202_wrong_once"):
		return
	GameState.narrative_flags["202_wrong_once"] = true
	await Dialog.say([
		["", "Bunyi bambu itu sumbang. Dari sudut kelas terdengar getaran yang sama sebagai jawaban."],
		["Raini", "Kamu juga nggak dengerin...", "sedih"],
		["Ez", "Jangan buru-buru. Ingat jedanya.", "bicara"],
	])
