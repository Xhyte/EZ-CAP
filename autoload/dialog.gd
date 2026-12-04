extends CanvasLayer

signal finished

var root: Control
var name_label: Label
var text_label: Label
var portrait: TextureRect

const KARANI_PORTRAIT: Texture2D = preload("res://Assets/KARANI.png")
const EZ_PORTRAIT: Texture2D = preload("res://Assets/EZ.png")
var _tween: Tween
var _active := false
var _typing := false
var _advance := false
var _session := 0

func _ready() -> void:
	layer = 80
	_build()
	root.visible = false

func _build() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.gui_input.connect(_on_gui_input)
	add_child(root)

	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE      # <- baru
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 80
	panel.offset_right = -80
	panel.offset_top = -280
	panel.offset_bottom = -40
	root.add_child(panel)

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE     # <- baru
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	panel.add_child(margin)

	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 20)
	margin.add_child(row)

	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(170, 180)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.visible = false
	row.add_child(portrait)

	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE        # <- baru
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(box)

	name_label = Label.new()
	name_label.add_theme_font_size_override("font_size", 34)
	name_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
	box.add_child(name_label)

	text_label = Label.new()
	text_label.add_theme_font_size_override("font_size", 38)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(text_label)

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		_lanjutkan_dialog()

func _input(event: InputEvent) -> void:
	if not _active:
		return

	if event is InputEventKey \
			and event.pressed \
			and not event.echo \
			and event.keycode == KEY_SPACE:
		get_viewport().set_input_as_handled()
		_lanjutkan_dialog()

func _lanjutkan_dialog() -> void:
	if _typing:
		if _tween:
			_tween.kill()
		text_label.visible_ratio = 1.0
		_typing = false
	else:
		_advance = true

# Pemakaian: await Dialog.say([["Ez", "Akhirnya kamu bangun."], ["Karani", "Siapa kamu?"]])
func say(lines: Array) -> void:
	if _active:
		return
	_session += 1
	var session := _session
	_active = true
	GameState.calm_begin()
	root.visible = true
	for line in lines:
		if session != _session:
			return
		var who: String = line[0]
		var text: String = line[1]
		_set_portrait(who)
		name_label.text = who
		text_label.text = text
		text_label.visible_ratio = 0.0
		_typing = true
		_advance = false
		_tween = create_tween()
		_tween.tween_property(text_label, "visible_ratio", 1.0, maxf(0.3, text.length() * 0.03))
		_tween.finished.connect(func(): _typing = false)
		while not _advance and session == _session:
			await get_tree().process_frame
		if session != _session:
			return
	root.visible = false
	_active = false
	GameState.calm_end()
	finished.emit()

func cancel() -> void:
	if not _active:
		return
	_session += 1
	if _tween and _tween.is_running():
		_tween.kill()
	root.visible = false
	_active = false
	_typing = false
	_advance = false
	GameState.calm_end()
	finished.emit()

func _set_portrait(who: String) -> void:
	match who:
		"Kara", "Karani":
			portrait.texture = KARANI_PORTRAIT
			portrait.visible = true
		"Ez":
			portrait.texture = EZ_PORTRAIT
			portrait.visible = true
		_:
			portrait.texture = null
			portrait.visible = false

func is_active() -> bool:
	return _active
