extends "res://Scripts/level_base.gd"

func _ready() -> void:
	super()
	_pasang_gelap()
	if GameState.punya_topi and not GameState.topi_diberikan:
		_serahkan_topi()
	if not GameState.narrative_flags.has("corridor_first_visit"):
		GameState.narrative_flags["corridor_first_visit"] = true
		_intro_koridor()

func _intro_koridor() -> void:
	await get_tree().create_timer(0.35).timeout
	await Dialog.say([
		["", "Bau besi menyergap. Noda merah menutupi dinding dan lantai koridor."],
		["Karani", "Ini... bukan cat. Ez, kenapa banyak sekali?"],
		["Ez", "Jangan dihitung. Jangan sentuh apa-apa."],
		["", "Bekas telapak tangan memenuhi langit-langit. Di balik beberapa jendela kelas, tangan menempel dari sisi dalam."],
		["Karani", "Berarti ada yang masih di dalam?"],
		["Ez", "Aku nggak bilang begitu. Aku juga nggak bilang nggak."],
		["", "Di ujung koridor berdiri pintu ganda. Dari celahnya hanya terasa dingin."],
		["Karani", "Itu jalan keluar?"],
		["Ez", "Itu jalan. Belum tentu keluar. Pintu-pintu kelas ini harus dibuka dulu."],
		["Karani", "Kenapa harus aku?"],
		["Ez", "Karena cuma kamu yang masih bisa buka."],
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
		["Karani", "Jadi mahasiswa yang terjebak di sini..."],
		["Ez", "Mereka ikut terseret saat tanah ini diganggu. Dia tidak tahu cara melepaskan mereka."],
		["Karani", "Apa masih ada yang bisa kita lakukan?"],
		["Ez", "Kita sudah melakukan yang kita bisa. Sekarang kamu harus keluar."],
	])
	var suara := AudioStreamPlayer.new()
	suara.stream = load("res://Sound/Door opening.mp3")
	add_child(suara)
	suara.play()
	GameState.selesaikan_stage(5)
	await Dialog.say([
		["", "Di ujung koridor, terdengar bunyi pintu ganda bergeser. Udara dingin menyusup masuk."],
		["Karani", "Pintunya terbuka?"],
		["Ez", "Iya. Jangan berhenti di koridor.", "udeng"],
		["Karani", "Kamu ikut, kan?"],
		["Ez", "Ayo. Kita lihat dulu.", "udeng_senang"],
	])
	show_message("Pintu ganda di ujung koridor sudah terbuka.")
