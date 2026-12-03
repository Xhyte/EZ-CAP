extends "res://Scripts/level_base.gd"

@onready var box = $box_batu
@onready var balok = $balok_hilang
@onready var puzzle = $BalokPuzzle
@onready var topi = $box_topi
@onready var topi_puzzle = $TopiPuzzle
@export var kepingan_box: Array[int] = [7, 8]   # kepingan yang jadi hadiah box batu
func _ready() -> void:
	super()
	balok.visible = not GameState.punya_balok
	balok.clicked.connect(_ambil_balok)
	box.clicked.connect(_on_box)
	puzzle.solved.connect(_on_solved)
	for p in 9:
		var k = get_node_or_null("kepingan_%d" % p)
		if k == null:
			continue
		k.visible = not GameState.relief_punya[p]
		k.clicked.connect(_ambil_kepingan.bind(p))
	topi.clicked.connect(_on_topi)
	topi_puzzle.solved.connect(_on_topi_solved)
	if not GameState.narrative_flags.has("205_intro"):
		GameState.narrative_flags["205_intro"] = true
		_intro_ruang()

func _intro_ruang() -> void:
	await get_tree().create_timer(0.3).timeout
	await Dialog.say([
		["", "Bangku-bangku disingkirkan ke tepi. Di tengah ruangan ada box batu; beberapa kepingan relief berserakan di lantai."],
		["Karani", "Ruangan ini sengaja dikosongkan?"],
		["Ez", "Biar nggak ada tempat sembunyi. Lemari itu satu-satunya."],
		["Karani", "Ini yang terakhir sebelum pintu ganda?"],
		["Ez", "Iya. Tapi dia nunggu di sini."],
	])

func _ambil_balok() -> void:
	if GameState.punya_balok:
		return
	GameState.punya_balok = true
	balok.visible = false
	show_message("Sebuah balok batu. Mungkin pas di box itu.")
	await say_once("205_missing_block", [
		["Karani", "Ini balok yang hilang?"],
		["Ez", "Coba pasang di box. Jangan buru-buru."],
	])

func _on_box() -> void:
	if GameState.box_terbuka:
		show_message("Boxnya sudah terbuka.")
	else:
		await say_once("205_box_hint", [
			["", "Satu slot pada susunan batu itu kosong."],
			["Ez", "Mulai dari yang hilang."],
		])
		puzzle.open()

func _on_solved() -> void:
	GameState.box_terbuka = true
	for p in kepingan_box:
		GameState.relief_punya[p] = true
		await ItemPopup.tampil([topi_puzzle.kepingan_gambar[p]], "Isi box batu: kepingan relief (%d/9)" % _jumlah_kepingan())
	await Dialog.say([
		["", "Box batu terbuka. Di dalamnya terdapat kepingan-kepingan relief."],
		["Karani", "Jadi ini tempat semua kepingannya."],
		["Ez", "Kumpulkan semuanya. Lalu coba susun di topi itu."],
	])
	
func _ambil_kepingan(p: int) -> void:
	if GameState.relief_punya[p]:
		return
	GameState.relief_punya[p] = true
	var k = get_node_or_null("kepingan_%d" % p)
	if k:
		k.visible = false
	await ItemPopup.tampil([topi_puzzle.kepingan_gambar[p]], "Kepingan relief (%d/9)" % _jumlah_kepingan())
	await say_once("205_first_shard", [
		["Karani", "Satu lagi kepingan relief."],
		["Ez", "Simpan. Kita cari sisanya."],
	])

func _jumlah_kepingan() -> int:
	var n := 0
	for punya in GameState.relief_punya:
		if punya:
			n += 1
	return n

func _on_topi() -> void:
	if GameState.topi_terbuka:
		show_message("Topinya sudah terbuka.")
	else:
		var jumlah_kepingan := 0
		for punya in GameState.relief_punya:
			if punya:
				jumlah_kepingan += 1
		if jumlah_kepingan < 9:
			await say_once("205_topi_incomplete", [
				["Karani", "Belum semua kepingannya terkumpul."],
				["Ez", "Cari sisanya dulu. Relief itu harus utuh."],
			])
		topi_puzzle.open()

func _on_topi_solved() -> void:
	GameState.topi_terbuka = true
	GameState.selesaikan_stage(5)
	await ItemPopup.tampil(topi_puzzle.kepingan_gambar, "Relief yang utuh.", false)
	await Dialog.say([
		["", "Kepingan relief akhirnya tersusun menjadi gambar utuh: seorang lelaki tua berdiri menjaga tanah dan bangunan-bangunan di sekelilingnya."],
		["Karani", "Dia kelihatan sedih. Bukan marah."],
		["Ez", "Dulu dia yang menjaga tanah ini."],
		["Karani", "Mbah Yan?"],
		["Ez", "Orang yang menjaga terlalu lama bisa lupa mana yang dijaga, mana yang dikurung."],
		["Karani", "Jadi mahasiswa yang terjebak di sini..."],
		["Ez", "Mereka ikut terseret saat tanah ini diganggu. Dia tidak tahu cara melepaskan mereka."],
		["Karani", "Apa masih ada yang bisa kita lakukan?"],
		["Ez", "Kita sudah melakukan yang kita bisa. Sekarang kamu harus keluar."],
		["", "Dari balik pintu kelas, terdengar bunyi pintu ganda bergeser. Udara dingin menyusup masuk."],
		["Karani", "Pintunya terbuka?"],
		["Ez", "Iya. Jangan berhenti di koridor."],
		["Karani", "Kamu ikut, kan?"],
		["Ez", "Ayo. Kita lihat dulu."],
	])
	show_message("Pintu ganda di ujung koridor sudah terbuka.")
