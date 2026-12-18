extends Node2D
@onready var cutscene_player: AnimationPlayer = $CutscenePlayer
@onready var to_bed: Area2D = $ToBed

signal dialogue_requested()

func emit_event() -> void:
	dialogue_requested.emit()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Game.set_world(Game.World.AWAKE)
	await update_cutscenes()
	Game.interacted.connect(_on_interacted)
	print(Game.flags.get("home_event3_1"))
	pass # Replace with function body.

func update_cutscenes():
	match Game.flags.get("home_stage"):
		1:
			if not Game.flags.get("home_event1_3"):
					Game.set_state(Game.State.CUTSCENE)
					await cutscene_home_event1_3()
					Game.flags["home_event1_3"] = true
					Game.set_state(Game.State.EXPLORATION)
		2:
			if not Game.flags.get("home_event2_2"):
					Game.set_state(Game.State.CUTSCENE)
					await cutscene_home_event2_2()
					Game.flags["home_event2_2"] = true
					Game.set_state(Game.State.EXPLORATION)
		3:
			if Game.flags.get("home_event3_1"):
				$ToBed.enable()
			if not Game.flags.get("home_event3_2"):
					AudioManager.fade_out(AudioManager.Music_Stay_With_Me)
					Dialogic.start("home_event3d")
					await Dialogic.timeline_ended
					Game.flags["home_event3_2"] = true
					Game.set_state(Game.State.EXPLORATION)
		4: #ending dream and nightmare
			if not Game.flags.get("home_event4_1"):
					Game.set_state(Game.State.CUTSCENE)
					await cutscene_home_event4_1()
					Game.flags["home_event4_1"] = true
					Game.set_state(Game.State.EXPLORATION)
			else:
				$NightModule.visible = true
				
		5: #ending lucid
			$NightModule.visible = true
			if not Game.flags.get("home_event5_1"):
				Game.set_state(Game.State.CUTSCENE)
				await cutscene_home_event5_1()
				Game.flags["home_event5_1"] = true
				Game.set_state(Game.State.EXPLORATION)

#----------------- stage 1
	
func cutscene_home_event1_3(): #goes to dream
	
	cutscene_player.play("cutscene_home_event1d")
	await dialogue_requested
	cutscene_player.pause()
	Dialogic.start("home_event1e")
	await Dialogic.timeline_ended
	
	cutscene_player.play("cutscene_home_event1d")
	await dialogue_requested
	cutscene_player.pause()
	
	Dialogic.start("home_event1f")
	await Dialogic.timeline_ended
	
	#get_tree().quit()
	Game.set_world(Game.World.DREAM)
	await TransitionManager.fade_out()
	AudioManager.UI_new_game.play()
	await AudioManager.UI_new_game.finished
	
	get_tree().change_scene_to_file("res://area_1/prairies.tscn")
	
	TransitionManager.fade_in()

#----------------- stage 2

func cutscene_home_event2_2(): #goes to dream
	cutscene_player.play("cutscene_home_event2b")
	await dialogue_requested
	cutscene_player.pause()
	
	Dialogic.start("home_event2a")
	await Dialogic.timeline_ended
	
	cutscene_player.play("cutscene_home_event2b")
	await dialogue_requested
	cutscene_player.pause()
	
	await TransitionManager.fade_out()
	TransitionManager.fade_in()
	
	AudioManager.fade_in(AudioManager.Music_Stay_With_Me, 2)
	
	
	cutscene_player.play("cutscene_home_event2b")
	await dialogue_requested
	cutscene_player.pause()
	
	Dialogic.start("home_event2b")
	await Dialogic.timeline_ended
	
	cutscene_player.play("cutscene_home_event2b")
	await dialogue_requested
	cutscene_player.pause()
	
	Dialogic.start("home_event2c")
	await Dialogic.timeline_ended
	
	AudioManager.fade_out(AudioManager.Music_Stay_With_Me, 2)
	
	Game.set_world(Game.World.DREAM)
	await TransitionManager.fade_out()
	AudioManager.UI_new_game.play()
	await AudioManager.UI_new_game.finished
	
	get_tree().change_scene_to_file("res://area_1/prairies.tscn")
	
	TransitionManager.fade_in()
	
#----------------- stage 3
#func cutscene_home_event3_2():
	#Dialogic.start("home_event3c")
	#await Dialogic.timeline_ended

#----------------- stage 4
func cutscene_home_event4_1():
	if Game.flags.get("lovemeterstage") == 10 and Game.flags.get("lovemeter_event5"): #ending is dream
		
		cutscene_player.play("cutscene_home_event4")
		await dialogue_requested
		cutscene_player.pause()
		cutscene_player.play("cutscene_home_event4")
		await dialogue_requested
		cutscene_player.pause()
		
		Game.set_state(Game.State.EXPLORATION)
	else: #generic intro
		cutscene_player.play("cutscene_home_event4")
		await dialogue_requested
		cutscene_player.pause()
		
		Dialogic.start("home_event4a")
		await Dialogic.timeline_ended
		
		cutscene_player.play("cutscene_home_event4")
		await dialogue_requested
		cutscene_player.pause()
		
		if not Game.flags.get("home_event3_1"): #if you don't know that he is sleeping in the couch
			Dialogic.start("home_event4b")
			await Dialogic.timeline_ended

		Game.set_state(Game.State.EXPLORATION)
		
#----------------- stage 5 #only for lucid ending
func cutscene_home_event5_1():
	TransitionManager.fade_in()
	cutscene_player.play("cutscene_home_event4")
	await dialogue_requested
	cutscene_player.pause()

	Dialogic.start("ending_event_lucid_b")
	await Dialogic.timeline_ended
	
	TransitionManager.fade_in()
	cutscene_player.play("cutscene_home_event4")
	await dialogue_requested
	cutscene_player.pause()

func _on_interacted(id: String) -> void:
	match id:
		"intro_bath":
			AudioManager.fade_out(AudioManager.Music_Moments, 2)
			Game.set_state(Game.State.CUTSCENE)
			
			TransitionManager.fade_out()
			
			await TransitionManager.transition_in_complete
			
			TransitionManager.fade_in()
			
			Dialogic.start("home_event1c")
			Game.flags["bf_dialogue_available"] = false
			Game.flags["home_event1_2"] = false
			get_tree().change_scene_to_file("res://area_0/area0_1.tscn")
		"interact_bed_awake":
			Game.set_state(Game.State.CUTSCENE)
			Game.set_world(Game.World.DREAM)
			await TransitionManager.fade_out()
			AudioManager.UI_new_game.play()
			await AudioManager.UI_new_game.finished
			Game.set_state(Game.State.EXPLORATION)
			get_tree().change_scene_to_file("res://area_4/corridors.tscn")
			
			TransitionManager.fade_in()
			
		#"blah":
			#print("blah")
			#$InteractSpot2.enable()
