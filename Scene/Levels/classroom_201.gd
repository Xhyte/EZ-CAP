extends "res://Scripts/level_base.gd"

@onready var kaset = $kaset
@onready var closeup_kaset = $CloseupKaset

func _ready() -> void:
	super()
	kaset.visible = not GameState.punya_kaset
	kaset.clicked.connect(closeup_kaset.open)
	closeup_kaset.get_node("Ambil").pressed.connect(_ambil_kaset)
	match GameState.tutorial_201:
		0:
			_awal()
		1:
			_setelah_loker()
		2:
			_normal()

func _awal() -> void:
	await get_tree().create_timer(0.5).timeout
	await Dialog.say([
		["Ez", "Jangan panik. Kita harus keluar dari gedung ini."],
		["Karani", "Kamu siapa? Kenapa kampus sepi begini?"],
		["Ez", "Nanti kujelaskan. Cari dulu sesuatu di ruangan ini."],
	])

func _ambil_kaset() -> void:
	GameState.punya_kaset = true
	kaset.visible = false
	closeup_kaset.close()
	show_message("Kaset didapat.")
	if GameState.tutorial_201 == 0:
		await get_tree().create_timer(2.0).timeout
		GameState.tutorial_201 = 1
		$ThreatDirector.trigger()

func _setelah_loker() -> void:
	await get_tree().create_timer(0.5).timeout
	await Dialog.say([
		["Ez", "Itu tadi dia. Kalau lampu berkedip, sembunyi."],
	])
	GameState.selesaikan_stage(1)
	GameState.tutorial_201 = 2
	_normal()

func _normal() -> void:
	$ThreatDirector.auto = true
	$ThreatDirector._schedule()
