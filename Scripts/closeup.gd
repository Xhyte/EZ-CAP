extends CanvasLayer
# Tampilan dekat sebuah objek. Panggil open() untuk menampilkan.
# Anak wajib: tombol "Tutup". Anak opsional: Label "Info" untuk pesan.

signal closed

@onready var info: Label = get_node_or_null("Info")

func _ready() -> void:
	layer = 10
	visible = false
	$Tutup.pressed.connect(close)

func open() -> void:
	if info:
		info.text = ""
	visible = true

func close() -> void:
	visible = false
	closed.emit()

func say(text: String) -> void:
	if info:
		info.text = text

# Mbah Yan datang: tutup otomatis supaya pemain bisa sembunyi.
func _process(_delta: float) -> void:
	if visible and GameState.threat_active:
		close()
