extends "res://Scripts/level_base.gd"

@onready var hover_label: Label = $HoverHint/Label

func _ready() -> void:
	super()
	for nomor in range(201, 206):
		var pintu: Control = get_node("pintu%d" % nomor)
		pintu.mouse_entered.connect(_tampilkan_info_pintu.bind("Ruang %d" % nomor))
		pintu.mouse_exited.connect(_sembunyikan_info_pintu)
	_pasang_gelap()
	if GameState.stage_selesai >= 2 and not GameState.narrative_flags.has("gamelan"):
		GameState.narrative_flags["gamelan"] = true
		Music.play_sekali(load("res://Sound/gamelan.mp3"))
	if GameState.punya_topi and not GameState.topi_diberikan:
		_serahkan_topi()
	if not GameState.narrative_flags.has("corridor_first_visit"):
		GameState.narrative_flags["corridor_first_visit"] = true
		_intro_koridor()

func _tampilkan_info_pintu(teks: String) -> void:
	hover_label.text = teks
	hover_label.show()

func _sembunyikan_info_pintu() -> void:
	hover_label.hide()

func _intro_koridor() -> void:
	await get_tree().create_timer(0.35).timeout
	await Dialog.say([
		["", "Bau besi menyergap. Noda merah menutupi dinding dan lantai koridor."],
		["Karani", "Ini... bukan cat. Ez, kenapa banyak sekali?", "takut"],
		["Ez", "Jangan dihitung. Jangan sentuh apa-apa.", "serius"],
		["", "Bekas telapak tangan memenuhi langit-langit. Di balik beberapa jendela kelas, tangan menempel dari sisi dalam."],
		["Karani", "Berarti ada yang masih di dalam?", "cemas"],
		["Ez", "Aku nggak bilang begitu. Aku juga nggak bilang nggak.", "waspada"],
		["", "Di ujung koridor berdiri pintu ganda. Dari celahnya hanya terasa dingin."],
		["Karani", "Itu jalan keluar?", "cemas"],
		["Ez", "Itu jalan. Belum tentu keluar. Pintu-pintu kelas ini harus dibuka dulu.", "serius"],
		["Karani", "Kenapa harus aku?", "takut"],
		["Ez", "Karena cuma kamu yang masih bisa buka.", "serius"],
	])

func _pasang_gelap() -> void:
	var fl = CanvasLayer.new()
	fl.layer = 5
	fl.set_script(load("res://Scripts/flicekr_light.gd"))
	var d := ColorRect.new()
	d.name = "Dark"
	d.color = Color.BLACK
	d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fl.add_child(d)
	fl.base_darkness = gelap
	add_child(fl)

func _serahkan_topi() -> void:
	GameState.topi_diberikan = true
	await get_tree().create_timer(0.8).timeout
	await ItemPopup.tampil([load("res://Assets/topi.png")], "Berikan ikat kepala itu pada Ez.", true, "Berikan pada Ez")
	await Dialog.say([
		["", "Karani mengulurkan ikat kepala itu. Ez menerimanya, lalu memakainya perlahan."],
		["Ez", "Sudah lama sekali.", "udeng"],
		["Karani", "Jadi mahasiswa yang terjebak di sini...", "sedih"],
		["Ez", "Mereka ikut terseret saat tanah ini diganggu. Dia tidak tahu cara melepaskan mereka.", "sedih"],
		["Karani", "Apa masih ada yang bisa kita lakukan?", "cemas"],
		["Ez", "Kita sudah melakukan yang kita bisa. Sekarang kamu harus keluar.", "serius"],
	])
	GameState.selesaikan_stage(5)
	await Dialog.say([
		["", "Di ujung koridor, terdengar bunyi pintu ganda bergeser. Udara dingin menyusup masuk."],
		["Karani", "Pintunya terbuka?", "kaget"],
		["Ez", "Iya. Jangan berhenti di koridor.", "udeng"],
		["Karani", "Kamu ikut, kan?", "cemas"],
		["Ez", "Ayo. Kita lihat dulu.", "udeng_senang"],
	])
	show_message("Pintu ganda di ujung koridor sudah terbuka.")
