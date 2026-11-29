extends "res://Scripts/level_base.gd"

@onready var radio = $radio
@onready var angklung = $angklung
@onready var closeup_radio = $CloseupRadio
@onready var puzzle = $AngklungPuzzle

func _ready() -> void:
	super()
	radio.clicked.connect(_on_radio)
	angklung.clicked.connect(_on_angklung)
	closeup_radio.get_node("Pasang").pressed.connect(_pasang_kaset)
	puzzle.solved.connect(_on_solved)

func _on_radio() -> void:
	if GameState.stage_selesai >= 2:
		show_message("Radionya sudah diam.")
	else:
		closeup_radio.open()

func _pasang_kaset() -> void:
	if not GameState.punya_kaset:
		closeup_radio.say("Slot kasetnya kosong.")
		return
	GameState.kaset_dipasang = true
	closeup_radio.say("Kaset berputar... dengarkan baik-baik.")
	puzzle.play_tape()
	await Dialog.say([
		["Ez", "Nada itu... mirip angklung di pojok kelas. Coba tiru."],
	])

func _on_angklung() -> void:
	if GameState.stage_selesai >= 2:
		show_message("Angklungnya sudah diam.")
	elif not GameState.kaset_dipasang:
		show_message("Angklung tua. Entah nada apa yang harus dimainkan.")
	else:
		puzzle.open()

func _on_solved() -> void:
	GameState.selesaikan_stage(2)
	await Dialog.say([
		["Ez", "Kamu dengar itu? Ada pintu yang terbuka."],
	])
