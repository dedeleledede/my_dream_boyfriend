extends Node2D


func _ready() -> void:
	AudioManager.fade_in(AudioManager.Music_Cthonic_Cathedral)
	Game.interacted.connect(_on_interacted)
	
func _on_interacted(id: String) -> void:
	match id:
		"go_to_office": 
			AudioManager.fade_out(AudioManager.Music_Cthonic_Cathedral, 2)
			await TransitionManager.fade_out()
			get_tree().change_scene_to_file("res://area_1/office.tscn")
			TransitionManager.fade_in()
