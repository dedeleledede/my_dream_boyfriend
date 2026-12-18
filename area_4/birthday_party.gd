extends Node2D
@onready var cutscene_player: AnimationPlayer = $CutscenePlayer
@onready var night_module: CanvasModulate = $NightModule

const INSPECT_ITEM = preload("res://game_resources/ui_menus/inspect_item.tscn")

signal dialogue_requested()
func emit_event() -> void:
	dialogue_requested.emit()

func _ready() -> void:
	Game.interacted.connect(_on_interacted)
	Inventory.add_item("cake")
	Inventory.add_item("candles")
	
	if Game.flags.get("lovemeter_event4"):
		night_module.visible = false
	
	if Inventory.has_item("cake") and Inventory.has_item("candles"):
		if not Game.flags.get("lovemeter_event4"): #start lovemeter4
			Game.set_state(Game.State.CUTSCENE)
			
			AudioManager.Music_HappyBDay.play()
			cutscene_player.play("cutescene_lovemeter4")
			await dialogue_requested
			cutscene_player.pause()
			
			Dialogic.start("lovemeter4_event_a")
			await Dialogic.timeline_ended
			
			AudioManager.fade_out(AudioManager.Music_HappyBDay)
			
			cutscene_player.play("cutescene_lovemeter4")
			await dialogue_requested
			cutscene_player.pause()
			
			Dialogic.start("lovemeter4_event_c")
			await Dialogic.timeline_ended
			
			cutscene_player.play("cutescene_lovemeter4")
			await dialogue_requested
			cutscene_player.pause()
			
			Dialogic.start("lovemeter4_event_d")
			await Dialogic.timeline_ended
			
			Inventory.add_item("map")
		
			var inspect_item = INSPECT_ITEM.instantiate()
			add_child(inspect_item)
			inspect_item.inspect("map")
			await inspect_item.inspection_closed
		
			
			Dialogic.start("lovemeter4_event_e")
			await Dialogic.timeline_ended
			
			Game.flags["lovemeter_event4"] = true
			Game.flags["lovemeterstage"] += 2 #8 or #4
			Game.set_state(Game.State.EXPLORATION)
			
			await TransitionManager.fade_out()
			get_tree().change_scene_to_file("res://area_5/wheat_fields.tscn")
			TransitionManager.fade_in()
			
	else:
		await _run_dialogue("birthday_with_no_cake")
		SceneManager.travel_to("res://area_4/corridors.tscn", 1, 2, Vector2.DOWN)
	

func _run_dialogue(timeline: String) -> void:
	Game.set_state(Game.State.CUTSCENE)
	Dialogic.start(timeline)
	await Dialogic.timeline_ended
	Game.set_state(Game.State.EXPLORATION)
	

func _on_interacted(id: String) -> void:
	match id:
		pass
