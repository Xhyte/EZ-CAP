extends "res://Scripts/level_base.gd"

@onready var kertas = $kertas
@onready var closeup_kertas = $CloseupKertas
@onready var papan = $papan
@onready var puzzle = $PapanPuzzle

func _ready() -> void:
	super()
	kertas.clicked.connect(_buka_kertas)
	papan.clicked.connect(_on_papan)
	puzzle.solved.connect(_on_solved)
	puzzle.wrong_answer.connect(_on_wrong_answer)
	if not GameState.narrative_flags.has("204_intro"):
		GameState.narrative_flags["204_intro"] = true
		_intro_ruang()
	_hint_setelah_menit()

func _hint_setelah_menit() -> void:
	if GameState.narrative_flags.has("204_hint_once"):
		return
	var waktu_bermain := 0.0
	while GameState.stage_selesai < 4 and is_inside_tree():
		await get_tree().create_timer(1.0, false).timeout
		if GameState.stage_selesai >= 4 or not is_inside_tree():
			return
		if not GameState.is_calm() and not GameState.threat_active \
				and not puzzle.root.visible and not closeup_kertas.visible:
			waktu_bermain += 1.0
			if waktu_bermain >= 60.0:
				GameState.narrative_flags["204_hint_once"] = true
				await Dialog.say([["", "Coba lihat kamus untuk mencocokkan kata dengan yang ada di papan tulis!"]])
				return

func _intro_ruang() -> void:
	await get_tree().create_timer(0.3).timeout
	await Dialog.say([
		["Karani", "Kok... sepi banget?", "cemas"],
		["Ez", "Iya.", "serius"],
		["Karani", "Itu bagus, kan?", "cemas"],
		["Ez", "Itu aneh.", "waspada"],
		["", "Kelas ini terlalu biasa, seolah disiapkan untuk menyambut seseorang."],
	])

func _buka_kertas() -> void:
	if not GameState.kertas_dilihat:
		GameState.kertas_dilihat = true
		await say_once("204_paper_found", [
			["Karani", "Ini... kamusnya?", "bingung"],
			["Ez", "Mungkin. Baca kata-katanya, lalu cocokkan dengan papan.", "bicara"],
		])
	GameState.kertas_dilihat = true
	closeup_kertas.open()

func _on_papan() -> void:
	if GameState.stage_selesai >= 4:
		show_message("Papan tulisnya sudah kosong.")
	else:
		if not GameState.kertas_dilihat:
			await say_once("204_board_hint", [
				["Karani", "Ini huruf apa? Kok kayak bukan huruf.", "bingung"],
				["Ez", "Aksara. Ada kamusnya di kelas ini. Cari dulu.", "bicara"],
			])
			return
		puzzle.open()

func _on_solved() -> void:
	GameState.selesaikan_stage(4)
	await Dialog.say([
		["", "Tiga jawaban yang dipilih adalah malam, pulang, dan mati."],
		["Karani", "Dia akan pulang malam...", "cemas"],
		["Karani", "Ini udah malam. Pulang ke mana?", "bingung"],
		["Ez", "Ke sini.", "serius"],
		["Karani", "Dia siapa, Ez?", "cemas"],
		["Ez", "Orang-orang manggil dia Mbah Yan. Dia yang jaga tanah ini, sebelum ada kelas dan papan tulis.", "bicara"],
		["Karani", "Terus kenapa dia ngejar aku?", "takut"],
		["Ez", "Tanahnya diganggu. Orang yang jaga sesuatu terlalu lama sendirian, lama-lama lupa mana yang dijaga, mana yang dikurung.", "sedih"],
		["Karani", "Kamu kasihan sama dia?", "cemas"],
		["Ez", "Aku cuma tahu.", "sedih"],
		["Ez", "Tinggal satu pintu sebelum pintu yang paling akhir. Ayo.", "bicara"],
	])

func _on_wrong_answer() -> void:
	if GameState.narrative_flags.has("204_wrong_once"):
		return
	GameState.narrative_flags["204_wrong_once"] = true
	await Dialog.say([
		["Karani", "Bukan ini... aku harus baca petunjuknya lagi.", "cemas"],
		["Ez", "Jangan menebak. Pilih kata yang memang tertulis di kertas.", "bicara"],
	])
