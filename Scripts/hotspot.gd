extends Control

signal message_requested(text: String)
signal clicked     # untuk objek puzzle (tanpa scene tujuan dan tanpa pesan)

@export_file("*.tscn") var target_scene := ""     # scene tujuan (kosongkan jika bukan pintu)
@export var go_back := false                      # true = kembali ke scene sebelumnya (keluar loker)
@export var locked := false                       # terkunci?
@export var locked_text := "Pintu ini terkunci."
@export var message := ""                         # teks jika objek biasa diklik
@export var butuh_stage := 0
@export var door_sound: AudioStream               # suara saat dibuka (kosong = tanpa suara & tanpa jeda)
@export var hold_time := 6.0                      # lama layar hitam, hanya jika door_sound diisi
@export var kunci_saat_ancaman := false           # centang untuk pintu keluar kelas
@onready var highlight: CanvasItem = get_node_or_null("Highlight")

func _ready() -> void:
	add_to_group("hotspots")
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if highlight:
		highlight.modulate.a = 0.0
	mouse_entered.connect(_on_hover.bind(true))
	mouse_exited.connect(_on_hover.bind(false))

func _on_hover(on: bool) -> void:
	if highlight:
		create_tween().tween_property(highlight, "modulate:a", 1.0 if on else 0.0, 0.15)
	else:
		modulate = Color(1.3, 1.3, 1.3) if on else Color.WHITE

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton \
			and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if kunci_saat_ancaman and GameState.threat_active:
			message_requested.emit("Pintunya terkunci sendiri...!")
			return
		if locked or GameState.stage_selesai < butuh_stage:
			message_requested.emit(locked_text)
		elif go_back:
			_go(GameState.previous_scene)
		elif target_scene != "":
			_go(target_scene)
		elif message != "":
			message_requested.emit(message)
		else:
			clicked.emit()

func _go(dest: String) -> void:
	if dest == "":
		push_warning("Hotspot '%s': scene tujuan kosong." % name)
		return
	# catat scene saat ini agar bisa kembali (mis. keluar dari loker)
	GameState.previous_scene = get_tree().current_scene.scene_file_path
	var hold := hold_time if door_sound else 0.0
	SceneManager.go_to(dest, 0.4, hold, door_sound)

func _has_point(point: Vector2) -> bool:
	var poly := get_node_or_null("Highlight") as Polygon2D
	if poly:
		return Geometry2D.is_point_in_polygon(point - poly.position, poly.polygon)
	return Rect2(Vector2.ZERO, size).has_point(point)
