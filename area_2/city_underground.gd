extends Node2D

@onready var cutscene_player: AnimationPlayer = $CutscenePlayer
signal dialogue_requested()
const CONFIRM_POPUP = preload("res://game_resources/confirm_popup.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	AudioManager.fade_out(AudioManager.SFX_phone_ring)
	if Inventory.has_item("key"):
		$Ysort/Key.visible = false
	AudioManager.fade_in(AudioManager.Music_Go_Down)
	Game.interacted.connect(_on_interacted)

func emit_event() -> void:
	dialogue_requested.emit()
	
func _on_interacted(id: String) -> void:
	match id:
		"try_to_leave":
			Game.set_state(Game.State.CUTSCENE)
			var confirm_answer = CONFIRM_POPUP.instantiate()
			add_child(confirm_answer)
			confirm_answer.set_label("Go back?")

			var answer: bool = await confirm_answer.answered
			
			if answer:
				await TransitionManager.fade_out()
				get_tree().change_scene_to_file("res://area_2/stairs.tscn")
				TransitionManager.fade_in()
				Game.set_state(Game.State.EXPLORATION)
				AudioManager.fade_out(AudioManager.Music_Go_Down)
				return
			else:
				Game.set_state(Game.State.EXPLORATION)
				return
		"reached_cutscene_park":
			Game.set_state(Game.State.CUTSCENE)
			
			await TransitionManager.fade_out()
			TransitionManager.fade_in()
			cutscene_player.play("event_park")
			await dialogue_requested
			cutscene_player.pause()
			
			Dialogic.start("cutscene_parka")
			await Dialogic.timeline_ended
			
			cutscene_player.play("event_park")
			await dialogue_requested
			cutscene_player.pause()
			
			Dialogic.start("cutscene_parkb")
			await Dialogic.timeline_ended
			
			cutscene_player.play("event_park")
			await dialogue_requested
			cutscene_player.pause()
			
			AudioManager.UI_accept.play()
			$Ysort/Key.visible = false

			Dialogic.start("cutscene_parkc")
			await Dialogic.timeline_ended
			
			Inventory.add_item("key")
			Game.set_state(Game.State.EXPLORATION)
			
		"try_door":
			Game.set_state(Game.State.CUTSCENE)
			AudioManager.SFX_door_open.play()
			await TransitionManager.fade_out()
			get_tree().change_scene_to_file("res://area_2/dark_house.tscn")
			TransitionManager.fade_in()
			Game.set_state(Game.State.EXPLORATION)
			AudioManager.fade_out(AudioManager.Music_Go_Down)
			pass
