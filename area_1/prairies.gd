extends Node2D

const CONFIRM_POPUP = preload("res://game_resources/confirm_popup.tscn")
@onready var train: TileMapLayer = $Ysort/Train
@onready var cutscene_player: AnimationPlayer = $CutscenePlayer
signal dialogue_requested

func emit_event() -> void:
	dialogue_requested.emit()

const INSPECT_ITEM = preload("res://game_resources/ui_menus/inspect_item.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Game.set_world(Game.World.DREAM)
	if not Game.flags.get("intro_prairies"):
		Game.set_state(Game.State.CUTSCENE)

		cutscene_player.play("intro_prairies")
		await dialogue_requested
		cutscene_player.pause()
		
		Dialogic.start("intro_prairiesa")
		await Dialogic.timeline_ended
		
		Inventory.add_item("map")
		var inspect_item = INSPECT_ITEM.instantiate()
		add_child(inspect_item)
		inspect_item.inspect("map")
		await inspect_item.inspection_closed
		
		Dialogic.start("intro_prairiesb")
		await Dialogic.timeline_ended
		
		cutscene_player.play()
		await dialogue_requested
		cutscene_player.pause()
		
		Dialogic.start("intro_prairiesc")
		await Dialogic.timeline_ended
		
		Game.set_state(Game.State.EXPLORATION)
		
		Game.flags["intro_prairies"] = true
	
	if Game.flags.get("home_stage") >= 2:
		train.visible = true
		train.collision_enabled = true
		$TrainInteract.enable()
	else:
		train.visible = false
		train.collision_enabled = false
		$TrainInteract.disable()
	
	Game.interacted.connect(_on_interacted)
	
func _run_dialogue(timeline: String) -> void:
	Game.set_state(Game.State.CUTSCENE)
	Dialogic.start(timeline)
	await Dialogic.timeline_ended
	Game.set_state(Game.State.EXPLORATION)
	
func _on_interacted(id: String) -> void:
	match id:
		"interact_bed":
			await TransitionManager.fade_out()
			get_tree().change_scene_to_file("res://area_1/forest_1.tscn")
			TransitionManager.fade_in()
			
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
				
		"try_door":
			if Game.flags.get("lovemeter_event1"):
				await TransitionManager.fade_out()
				get_tree().change_scene_to_file("res://area_1/corridor_grass.tscn")
				TransitionManager.fade_in()
			else:
				_run_dialogue("door_locked")
				
