extends Node2D
signal dialogue_requested()
@onready var cutscene_player: AnimationPlayer = $CutscenePlayer

@onready var door_light: PointLight2D = $DoorLight
@onready var spotlight: PointLight2D = $Spotlight

const INSPECT_ITEM = preload("res://game_resources/ui_menus/inspect_item.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not Game.flags.get("picked_phone"):
		$Spotlight.visible = true
		AudioManager.fade_in(AudioManager.SFX_phone_ring)
	else:
		$Spotlight.visible = false
		$DoorLight.visible = true
	Game.interacted.connect(_on_interacted)

func emit_event() -> void:
	dialogue_requested.emit()
	
func _run_dialogue(timeline: String) -> void:
	Game.set_state(Game.State.CUTSCENE)
	Dialogic.start(timeline)
	await Dialogic.timeline_ended
	Game.set_state(Game.State.EXPLORATION)
	
func _on_interacted(id: String) -> void:
	match id:
		"try_door":
			if Game.flags.get("picked_phone"):
				Game.set_state(Game.State.CUTSCENE)
				AudioManager.SFX_door_open.play()
				await TransitionManager.fade_out()
				SceneManager.travel_to("res://area_4/corridors.tscn", 1, 3, Vector2.DOWN)
				TransitionManager.fade_in()
				Game.set_state(Game.State.EXPLORATION)
				
			else:
				_run_dialogue("pick_up_the_phone")
				return
				#run dialogue
			pass
		"pick_phone":
			AudioManager.fade_out(AudioManager.SFX_phone_ring)
			await _run_dialogue("phonecall")
			
			Inventory.add_item("map")
			Game.set_state(Game.State.MENU)
			var inspect_item = INSPECT_ITEM.instantiate()
			add_child(inspect_item)
			inspect_item.inspect("map")
			await inspect_item.inspection_closed
			
			Game.set_state(Game.State.EXPLORATION)
			
			await TransitionManager.fade_out()
			TransitionManager.fade_in()
			$DoorLight.visible = true
			$Spotlight.visible = false
			Game.flags["picked_phone"] = true
			pass
