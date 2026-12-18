extends Node2D
signal dialogue_requested()
@onready var cutscene_player: AnimationPlayer = $CutscenePlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	AudioManager.fade_in(AudioManager.Music_Who_Are_You)
	Game.interacted.connect(_on_interacted)
	
func emit_event() -> void:
	dialogue_requested.emit()

	
func _on_interacted(id: String) -> void:
	match id:
		"reached_cutscene_lv2":
			Game.set_state(Game.State.CUTSCENE)
			AudioManager.fade_out(AudioManager.Music_Who_Are_You,2)
			AudioManager.fade_in(AudioManager.Music_Stay_With_Me)
			await TransitionManager.fade_out()
			
			
			cutscene_player.play("cutscene_lovemeter2")
			await dialogue_requested
			cutscene_player.pause()
			TransitionManager.fade_in()
			
			Dialogic.start("lovemeter2_a")
			await Dialogic.timeline_ended
			
			cutscene_player.play("cutscene_lovemeter2")
			await dialogue_requested
			cutscene_player.pause()
			
			Dialogic.start("lovemeter2_b")
			await Dialogic.timeline_ended
			
			cutscene_player.play("cutscene_lovemeter2")
			await dialogue_requested
			cutscene_player.pause()
			
			Dialogic.start("lovemeter2_c")
			await Dialogic.timeline_ended
			
			Game.flags["home_stage"] += 1 #2
			Game.flags["lovemeterstage"] += 2 #4
			Game.flags["lovemeter_event2"] = true
			
			AudioManager.fade_out(AudioManager.Music_Stay_With_Me,2)

			await TransitionManager.fade_to_awake()
			get_tree().change_scene_to_file("res://area_0/area0_1.tscn")
			TransitionManager.fade_to_awake_end()
