extends Control

func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
	SceneManager.go_to("res://Scene/Ui/credits.tscn")
