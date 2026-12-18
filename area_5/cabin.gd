extends Node2D
@onready var no_knife: TileMapLayer = $Ysort/NoKnife
@onready var knife: TileMapLayer = $Ysort/Knife

func _ready() -> void:
	Game.interacted.connect(_on_interacted)
	pass # Replace with function body.

func _run_dialogue(timeline: String) -> void:
	Game.set_state(Game.State.CUTSCENE)
	Dialogic.start(timeline)
	await Dialogic.timeline_ended
	Game.set_state(Game.State.EXPLORATION)


func _on_interacted(id: String) -> void:
	match id:
		"take_knife":
			no_knife.visible = true
			knife.visible = false
			await _run_dialogue("interact_knife")
			await TransitionManager.fade_out()
			Game.flags["home_stage"] = 4 #to end
			get_tree().change_scene_to_file("res://area_0/area0_2.tscn")
			TransitionManager.fade_in()
			queue_free()
