extends Node2D



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not Game.flags.get("after_chase") and Game.flags.get("saw_chase"):
		Game.flags["after_chase"] = true
		await _run_dialogue("after_chase")
	if Inventory.has_item("cake"):
		$TableSet.visible = false
	Game.interacted.connect(_on_interacted)

func _run_dialogue(timeline: String) -> void:
	Game.set_state(Game.State.CUTSCENE)
	Dialogic.start(timeline)
	await Dialogic.timeline_ended
	Game.set_state(Game.State.EXPLORATION)

func _on_interacted(id: String) -> void:
	match id:
		"take_cake":
			Inventory.add_item("cake")
			await _run_dialogue("take_cake_dialogue")
			$TableSet.visible = false
		"take_candles":
			Inventory.add_item("candles")
			_run_dialogue("take_candle_dialogue")
		"try_to_leave":
			if Game.flags.get("saw_chase") and Inventory.has_item("cake") and Inventory.has_item("candles"):
				SceneManager.travel_to("res://area_4/corridors.tscn", 2, 1, Vector2.DOWN)
			elif not Inventory.has_item("cake") or not Inventory.has_item("candles"):
				_run_dialogue("try_leave_mirror_no_item")
			else:
				await TransitionManager.fade_out()
				AudioManager.fade_out(AudioManager.Music_Moments_Distorted, 25)
				get_tree().change_scene_to_file("res://area_4/long_corridor.tscn")
				TransitionManager.fade_in()
		"try_to_balcony":
			_run_dialogue("wrong3")
