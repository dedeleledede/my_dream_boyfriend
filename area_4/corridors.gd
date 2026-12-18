extends Node2D

const CONFIRM_POPUP = preload("res://game_resources/confirm_popup.tscn")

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
		"go_to_stairs":
			Game.set_state(Game.State.CUTSCENE)
			AudioManager.SFX_door_open.play()
			await TransitionManager.fade_out()
			get_tree().change_scene_to_file("res://area_2/stairs.tscn")
			TransitionManager.fade_in()
			Game.set_state(Game.State.EXPLORATION)
		"go_to_birthday":
			AudioManager.SFX_door_open.play()
			SceneManager.travel_to("res://area_4/birthday_party.tscn", 2, 1, Vector2.DOWN)
		"go_to_mirror":
			if Inventory.has_item("key"):
				Game.set_state(Game.State.CUTSCENE)
				AudioManager.SFX_door_open.play()
				await TransitionManager.fade_out()
				get_tree().change_scene_to_file("res://area_4/area0_2_mirror.tscn")
				TransitionManager.fade_in()
				Game.set_state(Game.State.EXPLORATION)
			else:
				_run_dialogue("locked_mirror")
		"go_to_train":
			Game.set_state(Game.State.CUTSCENE)
			var confirm_answer = CONFIRM_POPUP.instantiate()
			add_child(confirm_answer)
			confirm_answer.set_label("Go back to the train?")

			var answer: bool = await confirm_answer.answered
			
			if answer:
				AudioManager.SFX_door_open.play()
				await TransitionManager.fade_out()
				get_tree().change_scene_to_file("res://area_3/train.tscn")
				TransitionManager.fade_in()
				Game.set_state(Game.State.EXPLORATION)
				return
			else:
				Game.set_state(Game.State.EXPLORATION)
				return
		"wrong1": _run_dialogue("wrong1")
		"wrong2": _run_dialogue("wrong2")
		"wrong3": _run_dialogue("wrong4")
		"wrong4": _run_dialogue("wrong3")
	pass
