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

func _buka_kertas() -> void:
	GameState.kertas_dilihat = true
	closeup_kertas.open()

func _on_papan() -> void:
	if GameState.stage_selesai >= 4:
		show_message("Papan tulisnya sudah kosong.")
	else:
		puzzle.open()

func _on_solved() -> void:
	GameState.selesaikan_stage(4)
	await Dialog.say([
		["Ez", "Tulisannya menghilang dari papan. Ada yang terbuka di koridor."],
	])
