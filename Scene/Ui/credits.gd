extends Control

@onready var credits_text: Label = $CreditsText

@export var scroll_speed := 30.0      # makin kecil makin pelan
@export var musik: AudioStream

func _ready() -> void:
		credits_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if musik:
			Music.play(musik)
			
		await get_tree().process_frame
		var viewport_size := get_viewport_rect().size

		credits_text.position = Vector2(100, viewport_size.y)
		credits_text.size = Vector2(viewport_size.x - 200, 100)

		await get_tree().process_frame
		credits_text.size.y = credits_text.get_combined_minimum_size().y

		var end_y := -credits_text.size.y
		var duration := (viewport_size.y + credits_text.size.y) / scroll_speed

		var tween := create_tween()
		tween.set_trans(Tween.TRANS_LINEAR)
		tween.tween_property(credits_text, "position:y", end_y, duration)
		await tween.finished

		SceneManager.go_to("res://Scene/Ui/main_menu.tscn")
