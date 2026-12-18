extends Node2D
signal dialogue_requested()
@onready var cutscene_player: AnimationPlayer = $CutscenePlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Game.interacted.connect(_on_interacted)

func emit_event() -> void:
	dialogue_requested.emit()

	
func _on_interacted(id: String) -> void:
	match id:
		"cutscene_trigger_forest":
			
			Game.set_state(Game.State.CUTSCENE)
			await TransitionManager.fade_out()
			
			TransitionManager.fade_in()
			cutscene_player.play("lovemeter_1")
			await dialogue_requested
			cutscene_player.pause()
			
			AudioManager.SFX_door_open.play()
			
			cutscene_player.play("lovemeter_1")
			await dialogue_requested
			cutscene_player.pause()
			
			AudioManager.fade_in(AudioManager.Music_Moments)
			Dialogic.start("lovemeter1a")
			await Dialogic.timeline_ended
			AudioManager.fade_out(AudioManager.Music_Moments, 2)
			
			
			
			Game.flags["lovemeter_event1"] = true #1
			Game.flags["lovemeterstage"] += 2 #2
			
			await TransitionManager.fade_out()
			Game.set_state(Game.State.EXPLORATION)
			get_tree().change_scene_to_file("res://area_1/prairies.tscn")
			TransitionManager.fade_in()
