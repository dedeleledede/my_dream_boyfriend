extends Node2D
@onready var player: Player = $Ysort/Player


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Game.interacted.connect(_on_interacted)

func _run_dialogue(timeline: String) -> void:
	Game.set_state(Game.State.CUTSCENE)
	Dialogic.start(timeline)
	await Dialogic.timeline_ended
	Game.set_state(Game.State.EXPLORATION)

func _on_interacted(id: String) -> void:
	match id:
		"cutscene_trigger2":
			Game.flags["saw_chase"] = true
			player.play_anim("idle_left")
			await TransitionManager.fade_out()
			TransitionManager.fade_in()
			await _run_dialogue("chase_intro")
			
			await TransitionManager.fade_out()
			SceneManager.travel_to("res://area_4/area0_1_mirror.tscn", 1, 2, Vector2.RIGHT)
			TransitionManager.fade_in()
			
			
