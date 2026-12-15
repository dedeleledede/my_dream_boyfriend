extends Node


var tilemaps: Array[TileMapLayer] = []

const footstep_sounds = {
	"grass": [
		preload("res://audio/sfx/grass-01.ogg"),
		preload("res://audio/sfx/grass-02.ogg"),
		preload("res://audio/sfx/grass-03.ogg"),
		preload("res://audio/sfx/grass-04.ogg"),
		preload("res://audio/sfx/grass-05.ogg"),
		preload("res://audio/sfx/grass-06.ogg"),
		preload("res://audio/sfx/grass-07.ogg"),
		preload("res://audio/sfx/grass-08.ogg"),
		
	],
	"wood": [
		preload("res://audio/sfx/wood-01.ogg"), 
		preload("res://audio/sfx/wood-02.ogg"), 
		preload("res://audio/sfx/wood-03.ogg"), 
		preload("res://audio/sfx/wood-04.ogg"), 
		preload("res://audio/sfx/wood-05.ogg"), 
		preload("res://audio/sfx/wood-06.ogg"), 
		preload("res://audio/sfx/wood-07.ogg"), 
		preload("res://audio/sfx/wood-08.ogg")
	]
}

func play_footstep(position: Vector2):
	
	var tile_data = []
	for tilemap in tilemaps:
		var tile_position = tilemap.local_to_map(position)
		var data = tilemap.get_cell_tile_data(tile_position)
		if data:
			tile_data.push_back(data)
	
	if tile_data.size() > 0:
		var tile_type = tile_data.back().get_custom_data("footstep_sound")
		
		if footstep_sounds.has(tile_type):
			var audio_player = AudioStreamPlayer2D.new()
			audio_player.pitch_scale = randf_range(0.8, 1.2)
			audio_player.stream = footstep_sounds[tile_type].pick_random()
			get_tree().root.add_child(audio_player)
			audio_player.global_position = position
			audio_player.play()
			await audio_player.finished
			audio_player.queue_free()
