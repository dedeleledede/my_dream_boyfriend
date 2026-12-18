extends Node2D

const INSPECT_ITEM = preload("res://game_resources/ui_menus/inspect_item.tscn")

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
		"take_note": 
			Inventory.add_item("note_office")
		
			Game.set_state(Game.State.MENU)
			var inspect_item = INSPECT_ITEM.instantiate()
			add_child(inspect_item)
			inspect_item.inspect("note_office")
			await inspect_item.inspection_closed
			
			Game.set_state(Game.State.EXPLORATION)
		"exit":
			if Inventory.has_item("note_office"):
				await TransitionManager.fade_out()
				get_tree().change_scene_to_file("res://area_3/train.tscn")
				TransitionManager.fade_in()
			else:
				_run_dialogue("no_item")
