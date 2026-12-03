extends CanvasLayer

@onready var image: TextureRect = $Image
@onready var scream = $Scream

var _default_tex: Texture2D
var _default_sound: AudioStream
var _default_offsets: Array

func _ready() -> void:
	_default_tex = image.texture
	_default_sound = scream.stream
	_default_offsets = [image.offset_left, image.offset_top,
			image.offset_right, image.offset_bottom]
	image.visible = false

# Tanpa parameter = Mbah Yan. Gambar/suara lain: Jumpscare.play(1.0, gambar, suara)
func play(duration := 1.0, tex: Texture2D = null, sound: AudioStream = null) -> void:
	print("PLAY biasa dipanggil (Mbah Yan)")
	if tex:
		image.texture = tex
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		_restore_default()
	if sound:
		scream.stream = sound
	image.pivot_offset = image.size / 2.0
	image.scale = Vector2(1.1, 1.1)     # diperbesar agar tepi tidak terlihat saat bergetar
	image.visible = true
	if scream.stream:
		scream.play()
	var start := image.position
	var t := create_tween()
	for i in 8:
		var geser := Vector2(randf_range(-25, 25), randf_range(-25, 25))
		t.tween_property(image, "position", start + geser, duration / 8.0)
	await t.finished
	image.position = start
	image.visible = false
	_restore_default()

func _restore_default() -> void:
	image.texture = _default_tex
	scream.stream = _default_sound
	image.offset_left = _default_offsets[0]
	image.offset_top = _default_offsets[1]
	image.offset_right = _default_offsets[2]
	image.offset_bottom = _default_offsets[3]

# Jumpscare dari scene buatan sendiri (tata letak diatur di editor).
func play_scene(scene: PackedScene, duration := 1.0) -> void:
	print("PLAY_SCENE dipanggil: ", scene.resource_path)
	var node := scene.instantiate() as Control
	add_child(node)
	node.pivot_offset = get_viewport().get_visible_rect().size / 2.0
	node.scale = Vector2(1.05, 1.05)
	var snd: AudioStreamPlayer = null
	for c in node.find_children("*", "AudioStreamPlayer", true, false):
		snd = c
		break
	print("snd: ", snd, " | stream: ", snd.stream if snd else null)
	if snd and snd.stream:
		snd.play()
	elif scream.stream:
		scream.play()
	var start := node.position
	var t := create_tween()
	for i in 8:
		var geser := Vector2(randf_range(-25, 25), randf_range(-25, 25))
		t.tween_property(node, "position", start + geser, duration / 8.0)
	await t.finished
	node.queue_free()
