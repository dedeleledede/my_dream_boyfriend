extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not Game.flags.get("saw_chase"):
		AudioManager.Music_Moments_Distorted.play()
	Game.interacted.connect(_on_interacted)

func _run_dialogue(timeline: String) -> void:
	Game.set_state(Game.State.CUTSCENE)
	Dialogic.start(timeline)
	await Dialogic.timeline_ended
	Game.set_state(Game.State.EXPLORATION)

func _on_interacted(id: String) -> void:
	match id:
		"try_to_leave":
			_run_dialogue("try_leave_mirror")
