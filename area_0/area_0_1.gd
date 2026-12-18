extends Node2D
@onready var cutscene_player: AnimationPlayer = $CutscenePlayer
@onready var boyfriend: CharacterBody2D = $YSort/Boyfriend
signal dialogue_requested()
const CONFIRM_POPUP = preload("res://game_resources/confirm_popup.tscn")

@onready var bf_couch: TileMapLayer = $YSort/BFCouch

func emit_event() -> void:
	dialogue_requested.emit()

var boyfriend_dialogues := {
	1: ["boyfriend_home1a", "boyfriend_home1b", "boyfriend_home1c"],
	3: ["boyfriend_home3a", "boyfriend_home3b", "boyfriend_home3c"]
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	Game.set_world(Game.World.AWAKE)
	Game.interacted.connect(_on_interacted)
	await update_cutscenes()
	
func update_cutscenes():
	match Game.flags.get("home_stage"):
		1:
			if not Game.flags.get("home_event1_1"):
				Game.set_state(Game.State.CUTSCENE)
				await cutscene_home_event1_1()
				
			if not Game.flags.get("home_event1_2") and Game.flags.get("home_event1_1"):
				Game.set_state(Game.State.CUTSCENE)
				await cutscene_home_event1_2()
		2:
			$InteractBalcony.disable()
			$InteractBook.disable()
			$InteractBook2.disable()
			if not Game.flags.get("home_event2_1"):
				Game.set_state(Game.State.CUTSCENE)
				await cutscene_home_event2_1()
		3:
			if not Game.flags.get("home_event3_1"):
				Game.set_state(Game.State.CUTSCENE)
				await cutscene_home_event3_1()
			else:
				Game.flags["bf_dialogue_available"] = true
				boyfriend.set_interactable(true)
				boyfriend.position = Vector2(1036.0,890.0)
				bf_couch.visible = true
		4: #ending dream and nightmare
			$InteractBalcony.disable()
			$InteractBook.disable()
			$InteractBook2.disable()
			$NightModule.visible = true
			$TVLight.visible = true
			$InteractBFCouch.enable()
			boyfriend.visible = false
			bf_couch.visible = true
			var bfcollision = boyfriend.get_node("CollisionShape2D")
			bfcollision.set_deferred("disabled", true)

		5: #ending lucid
			$InteractBalcony.disable()
			$NightModule.visible = true
			$ExitLight.visible = true
			boyfriend.visible = false
			var bfcollision = boyfriend.get_node("CollisionShape2D")
			bfcollision.set_deferred("disabled", true)
			$InteractBalcony2.enable()
			

			print("end2")
		
#----------------- stage 1
func cutscene_home_event1_1():
	TransitionManager.fade_in()
	
	AudioManager.fade_in(AudioManager.Music_Moments)
	
	cutscene_player.play("cutscene_home_event1a")

	await dialogue_requested
	cutscene_player.pause()
	Dialogic.start("home_event1a")
	await Dialogic.timeline_ended
	
	
	cutscene_player.play("cutscene_home_event1a")
	await dialogue_requested
	cutscene_player.pause()
	Dialogic.start("home_event1b")
	await Dialogic.timeline_ended
	
	Game.set_state(Game.State.EXPLORATION)
	Game.flags["home_event1_1"] = true
	cutscene_player.play("cutscene_home_event1b")
	await cutscene_player.animation_finished
	Game.flags["bf_dialogue_available"] = true
	boyfriend.set_interactable(true)
	
	
func cutscene_home_event1_2():
	
	AudioManager.fade_in(AudioManager.Music_Stay_With_Me)
	
	cutscene_player.play("cutscene_home_event1c")
	await dialogue_requested
	cutscene_player.pause()
	await Dialogic.timeline_ended
	
	#TransitionManager.fade_in()
	
	Dialogic.start("home_event1d")
	await Dialogic.timeline_ended
	
	Game.flags["home_event1_2"] = true
	Game.flags["home_event1_3"] = false
	
	AudioManager.fade_out(AudioManager.Music_Stay_With_Me, 2)
	
	get_tree().change_scene_to_file("res://area_0/area0_2.tscn")
		
#----------------- stage 2
func cutscene_home_event2_1():
	
	cutscene_player.play("cutscene_home_event1a")

	await dialogue_requested
	cutscene_player.pause()
	Dialogic.start("home_event1a")
	await Dialogic.timeline_ended
	
	
	cutscene_player.play("cutscene_home_event1a")
	await dialogue_requested
	cutscene_player.pause()
	
	await TransitionManager.fade_out()
	Game.flags["home_event2_1"] = true
	get_tree().change_scene_to_file("res://area_0/area0_2.tscn")
	TransitionManager.fade_in()
	Game.set_state(Game.State.EXPLORATION)




#----------------- stage 3
func cutscene_home_event3_1():
	
	
	cutscene_player.play("cutscene_home_event3a")
	await dialogue_requested
	cutscene_player.pause()
	
	
	cutscene_player.play("cutscene_home_event3a")
	await dialogue_requested
	cutscene_player.pause()
	
	Dialogic.start("home_event3a")
	await Dialogic.timeline_ended
	
	await TransitionManager.fade_out()
	cutscene_player.play("cutscene_home_event3b")
	TransitionManager.fade_in()
	await dialogue_requested
	cutscene_player.pause()
	AudioManager.fade_in(AudioManager.Music_Stay_With_Me)
	Dialogic.start("home_event3b")
	await Dialogic.timeline_ended
	
	cutscene_player.play("cutscene_home_event3b")
	await dialogue_requested
	cutscene_player.pause()
	
	Dialogic.start("home_event3c")
	await Dialogic.timeline_ended
	
	cutscene_player.play("cutscene_home_event3b")
	await dialogue_requested
	cutscene_player.pause()
	
	await TransitionManager.fade_out()
	
	get_tree().change_scene_to_file("res://area_0/area0_2.tscn")
	TransitionManager.fade_in()
	
	Game.flags["home_event3_1"] = true
	boyfriend.set_interactable(true)
	
#----------------- stage 4

func ending_event_nightmare():
	Dialogic.start("ending_event_nightmare_a")
	await Dialogic.timeline_ended
	
	await TransitionManager.fade_out()
	$NightModule.visible = false
	$TVLight.visible = false
	boyfriend.visible = true
	bf_couch.visible = false
	var bfcollision = boyfriend.get_node("CollisionShape2D")
	bfcollision.set_deferred("disabled", false)
	
	TransitionManager.fade_in()
	
	AudioManager.fade_in(AudioManager.Music_Moments)
	
	cutscene_player.play("cutscene_home_event1a")
	await dialogue_requested
	cutscene_player.pause()
	
	Dialogic.start("home_event1a")
	await Dialogic.timeline_ended
	
	cutscene_player.play("cutscene_home_event1a")
	await dialogue_requested
	cutscene_player.pause()
	
	AudioManager.fade_out(AudioManager.Music_Moments, 10)
	
	Dialogic.start("ending_event_nightmare_b")
	await Dialogic.timeline_ended
	
	TransitionManager.fade_in()
	get_tree().change_scene_to_file("res://game_resources/ui_menus/main_menu.tscn")
	
	
func ending_event_lucid():
	Dialogic.start("ending_event_lucid_a")
	await Dialogic.timeline_ended
	
	await TransitionManager.fade_out()
	Game.flags["home_stage"] = 5
	get_tree().change_scene_to_file("res://area_0/area0_2.tscn")
	TransitionManager.fade_in()
	
#----------------- stage 5

#--

func _run_dialogue(timeline: String) -> void:
	Game.set_state(Game.State.CUTSCENE)
	Dialogic.start(timeline)
	await Dialogic.timeline_ended
	Game.set_state(Game.State.EXPLORATION)

#---------------------	

func _on_interacted(id: String) -> void:
	
	
	match id:
		"boyfriend_talked":
			var stage: int = Game.flags.get("home_stage", 1)
			var lines: Array = boyfriend_dialogues.get(stage, [])
			var index: int = Game.flags["boyfriend_talk_index"]
			var limit := mini(lines.size(), boyfriend.max_interactions)
			
			if lines.is_empty():
				return
			
			if index >= limit:
				return

			Game.flags["boyfriend_talk_index"] = index + 1

			if index + 1 >= limit:
				Game.flags["bf_dialogue_available"] = false

			_run_dialogue(lines[index])
		"balcony_try":
			_run_dialogue("interactwith_balcony")
		"book_inspect":
			_run_dialogue("interactwith_book")
		"bookshelf_inspect":
			_run_dialogue("interactwith_bookshelf")
		"interact_bf_couch":
			if Game.flags.get("lovemeterstage") == 10 and Game.flags.get("lovemeter_event5"):
				Game.set_state(Game.State.CUTSCENE)
				AudioManager.fade_in(AudioManager.Music_Long_Ago)
				Dialogic.start("ending_event_dream_a")
				await Dialogic.timeline_ended
				AudioManager.fade_out(AudioManager.Music_Long_Ago, 2)
				
				TransitionManager.fade_in()
				get_tree().change_scene_to_file("res://game_resources/ui_menus/main_menu.tscn")
			else:
				Game.set_state(Game.State.CUTSCENE)
				var answer = CONFIRM_POPUP.instantiate()
				add_child(answer)
				answer.set_label("Kill him?")

				var stab: bool = await answer.answered
				
				
				if stab:
					ending_event_nightmare()
				else:
					ending_event_lucid()
		"go_outside":
			Game.set_state(Game.State.CUTSCENE)
			await TransitionManager.fade_out()
			TransitionManager.fade_in()
			Dialogic.start("ending_event_lucid_c")
			await Dialogic.timeline_ended
			
			TransitionManager.fade_in()
			get_tree().change_scene_to_file("res://game_resources/ui_menus/main_menu.tscn")
			
