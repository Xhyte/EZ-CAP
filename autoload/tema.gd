extends Node
# Tema global: semua Button di game memakai gaya ini.

func _ready() -> void:
	_isi(ThemeDB.get_default_theme())

func _isi(t: Theme) -> void:
	t.set_stylebox("normal", "Button", _kotak(Color(0.08, 0.04, 0.04, 0.92), Color(0.35, 0.07, 0.07)))
	t.set_stylebox("hover", "Button", _kotak(Color(0.22, 0.06, 0.06, 0.95), Color(0.8, 0.15, 0.12)))
	t.set_stylebox("pressed", "Button", _kotak(Color(0.38, 0.08, 0.06, 1.0), Color(1.0, 0.3, 0.2)))
	t.set_stylebox("disabled", "Button", _kotak(Color(0.05, 0.05, 0.05, 0.6), Color(0.2, 0.2, 0.2)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_font_size("font_size", "Button", 34)
	t.set_color("font_color", "Button", Color(0.85, 0.8, 0.75))
	t.set_color("font_hover_color", "Button", Color(1.0, 0.92, 0.75))
	t.set_color("font_pressed_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color(0.45, 0.45, 0.45))

func _kotak(bg: Color, garis: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = garis
	s.set_border_width_all(2)
	s.border_width_bottom = 5
	s.set_corner_radius_all(4)
	s.content_margin_top = 14
	s.content_margin_bottom = 14
	s.content_margin_left = 28
	s.content_margin_right = 28
	s.shadow_color = Color(0, 0, 0, 0.5)
	s.shadow_size = 8
	return s
