extends TileMapLayer


func _enter_tree() -> void:
	FootstepSoundManager.tilemaps.push_back(self)

func _exit_tree() -> void:
	FootstepSoundManager.tilemaps.erase(self)
