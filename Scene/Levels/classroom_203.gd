extends "res://Scripts/level_base.gd"

@onready var tabung = $tabung
@onready var puzzle = $SimonPuzzle

func _ready() -> void:
	super()
	tabung.clicked.connect(_on_tabung)
	puzzle.solved.connect(_on_solved)
	puzzle.wrong_answer.connect(_on_wrong_answer)
	if not GameState.narrative_flags.has("203_intro"):
		GameState.narrative_flags["203_intro"] = true
		await _intro_lab()
	if not GameState.senter_diberi:
		await _beri_senter()

func _intro_lab() -> void:
	await get_tree().create_timer(0.3).timeout
	await Dialog.say([
		["", "Lab itu gelap. Di meja, beberapa tabung berisi cairan keruh."],
		["Karani", "Ez... aku nggak bisa lihat apa-apa.", "takut"],
		["Ez", "Kamu bawa cahaya sendiri.", "bicara"],
	])

func _beri_senter() -> void:
	await get_tree().create_timer(0.6).timeout
	GameState.senter_diberi = true
	await Dialog.say([
		["Ez", "Pakai ini. Klik kanan untuk menyalakan atau mematikan senter.", "bicara"],
		["Karani", "Ini lab apa? Biologi?", "bingung"],
		["Ez", "Dulu yang ngajar di sini sering lembur.", "waspada"],
		["Karani", "Dosen?", "cemas"],
		["Ez", "Dosen yang nggak pernah pulang.", "bicara"],
	])

func _on_tabung() -> void:
	if GameState.stage_selesai >= 3:
		show_message("Ramuannya sudah jadi.")
	else:
		puzzle.open()

func _on_solved() -> void:
	GameState.selesaikan_stage(3)
	await $FlickerLight.flicker_now()
	await Dialog.say([
		["", "Semua tabung menyala bersamaan. Pendarnya tidak lagi hijau pucat, tapi hangat."],
		["Mbak Asha", "Tidur ya, Nak... Ibu di sini.", "sedih"],
		["Mbak Asha", "...Kamu bukan anakku, ya."],
		["Karani", "Bukan, Bu.", "sedih"],
		["Mbak Asha", "Maaf. Ibu cuma... kangen."],
		["Karani", "Dia... pasti tau Ibu nyari."],
		["Mbak Asha", "...Makasih.", "normal"],
		["", "Pendar tabung meredup satu per satu. Sosok itu ikut hilang bersama cahayanya.", "hilang"],
		["Ez", "Dia belum selesai nyari.", "serius"],
		["Ez", "Gunakan ramuan ini untuk melelehkan kunci pintu berikutnya.", "bicara"],
		["Ez", "Tetap pegang sentermu. Dia lebih sering datang kalau gelap.", "waspada"],
	])

func _on_wrong_answer() -> void:
	if GameState.narrative_flags.has("203_wrong_once"):
		return
	GameState.narrative_flags["203_wrong_once"] = true
	await Dialog.say([
		["Mbak Asha", "Bukan... bukan itu. Kamu bukan anakku.", "pucat"],
		["Karani", "Ez, dia pikir aku anaknya?", "takut"],
		["Ez", "Dia nggak melihatmu. Coba lagi.", "bicara"],
	])
