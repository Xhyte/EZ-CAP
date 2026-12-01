extends "res://Scripts/level_base.gd"

@onready var box = $box_batu
@onready var balok = $balok_hilang
@onready var puzzle = $BalokPuzzle
@onready var topi = $box_topi
@onready var topi_puzzle = $TopiPuzzle

func _ready() -> void:
	super()
	balok.visible = not GameState.punya_balok
	balok.clicked.connect(_ambil_balok)
	box.clicked.connect(_on_box)
	puzzle.solved.connect(_on_solved)
	for p in 9:
		var k = get_node("kepingan_%d" % p)
		k.visible = not GameState.relief_punya[p]
		k.clicked.connect(_ambil_kepingan.bind(p))
	topi.clicked.connect(_on_topi)
	topi_puzzle.solved.connect(_on_topi_solved)

func _ambil_balok() -> void:
	GameState.punya_balok = true
	balok.visible = false
	show_message("Sebuah balok batu. Mungkin pas di box itu.")

func _on_box() -> void:
	if GameState.box_terbuka:
		show_message("Boxnya sudah terbuka.")
	else:
		puzzle.open()

func _on_solved() -> void:
	GameState.box_terbuka = true
	await Dialog.say([
		["Ez", "Boxnya terbuka! Ada kepingan relief di dalamnya."],
	])
	
func _ambil_kepingan(p: int) -> void:
	GameState.relief_punya[p] = true
	get_node("kepingan_%d" % p).visible = false
	show_message("Kepingan relief.")

func _on_topi() -> void:
	if GameState.topi_terbuka:
		show_message("Topinya sudah terbuka.")
	else:
		topi_puzzle.open()

func _on_topi_solved() -> void:
	GameState.topi_terbuka = true
	GameState.selesaikan_stage(5)
	await Dialog.say([
		["Ez", "Reliefnya utuh... ada sesuatu di dalam topi."],
	])
