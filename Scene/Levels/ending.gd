extends Control
@export var musik: AudioStream

func _ready() -> void:
	var title: Label = $Label
	var ending_image: TextureRect = $EndingImage
	title.hide()
	await Dialog.say([
		["", "Koridor itu berubah di sekeliling Kara. Lampu-lampu menyala satu per satu. Tulisan merah memudar, dan bekas telapak tangan di langit-langit menghilang."],
		["", "Di belakangnya, Ez berdiri di antara Kara dan sosok tinggi yang mengejarnya."],
		["Ez", "Jangan nengok. Terus jalan.", "waspada"],
		["Karani", "Ez, kamu ikut, kan?", "cemas"],
		["Ez", "Kamu harus keluar dulu.", "serius"],
		["Karani", "Aku nggak mau ninggalin kamu! Kita bisa cari jalan lain.", "sedih"],
		["Ez", "Nggak ada waktu. Biar aku yang menahan dia.", "serius"],
		["Karani", "Ez!", "takut"],
		["Ez", "Maaf, Kara.", "sedih"],
		["", "Cahaya putih memenuhi ambang pintu."],
		["Ez", "Jangan lupain aku.", "sedih"],
		["Ez", "Cepat pergi sekarang!", "marah"],
	])

	ending_image.show()
	if musik:
		Music.play(musik, -12.0)
	ending_image.show()
	await Dialog.say([
		["", "Kara berlari menuju pintu dengan perasaan sedih dan terpukul"],
		["", "Pintu ganda menutup. Di baliknya, sosok Mbah Yan dan Ez perlahan berubah menjadi butiran debu putih.", "hilang"],
		["", "Wajah-wajah mahasiswa yang terperangkap di dinding akhirnya tenang. Satu per satu, mereka ikut menjadi cahaya dan menghilang."],
	])
	ending_image.hide()

	await Dialog.say([
		["", "Saat membuka mata, Kara kembali duduk di Kelas 201. Suara kampus ramai seperti biasa."],
		["Teman", "Kar! Bangun, dosennya udah mau datang."],
		["Karani", "...Sekarang jam berapa?", "bingung"],
		["Teman", "Jam tiga sore. Kamu ketiduran sebentar."],
		["", "HP Kara menunjukkan pukul 15.00. Di meja sebelah, secangkir kopi masih mengepul."],
		["Karani", "Cuma mimpi...", "sedih"],
		["", "Telapak tangannya masih hangat. Di sana tergeletak satu kelopak melati kecil."],
		["", "Di koridor yang ramai, Kara melewati pintu kelas 201, 202, 203, 204, dan 205. Di ujungnya ada satu pintu yang belum pernah ia buka: Kelas 206."],
		["", "Dari balik pintu itu terdengar tiga ketukan pelan."],
		["Karani", "Besok.", "tenang"],
	])

	title.show()
	await get_tree().create_timer(3.0).timeout
	SceneManager.go_to("res://Scene/Ui/Credits.tscn")
