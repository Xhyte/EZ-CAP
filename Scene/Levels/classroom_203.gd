extends "res://Scripts/level_base.gd"

@onready var tabung = $tabung
@onready var puzzle = $SimonPuzzle

func _ready() -> void:
	super()
	tabung.clicked.connect(_on_tabung)
	puzzle.solved.connect(_on_solved)
	if not GameState.senter_diberi:
		_beri_senter()

func _beri_senter() -> void:
	await get_tree().create_timer(0.6).timeout
	GameState.senter_diberi = true
	await Dialog.say([
		["Ez", "Gelap sekali di sini. Pakai ini."],
		["Ez", "Klik kanan untuk menyalakan senter."],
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
		["Ez", "Lampunya... semua padam."],
		["Ez", "Jangan lepas senter. Dia lebih sering datang kalau gelap."],
	])
