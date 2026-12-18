extends Node2D

var to_corridor_answer = ["1","4","3"]
var to_wheat_field_answer = ["2","1","2"]

var input_answer = []

@onready var timer: Timer = $Timer
@onready var player: Player = $Ysort/Player
@onready var timer_hud: CanvasLayer = $TimerHUD


func _ready() -> void:
	AudioManager.fade_in(AudioManager.Ambience_train)
	Game.set_world(Game.World.DREAM)
	Game.interacted.connect(_on_interacted)
	
	if Game.flags.get("home_stage") == 2 and not Game.flags.get("lovemeter_event3") : 
		#saw 2 home event and not the 3 lovemeter event
		player.play_anim("idle_right")
		await _run_dialogue("train_timer_dialogue")
		$TimerHUD.visible = true
		timer.start()



func _process(_delta: float) -> void:
	$TimerHUD/TimerLabel.set_text(str($Timer.get_time_left()).pad_decimals(0))
	
	
func _run_dialogue(timeline: String) -> void:
	Game.set_state(Game.State.CUTSCENE)
	Dialogic.start(timeline)
	await Dialogic.timeline_ended
	Game.set_state(Game.State.EXPLORATION)

#---------------------	

func _on_interacted(id: String) -> void:
	AudioManager.UI_accept.play()
	input_answer.append(id)
	
	if len(input_answer) == 3:
		if input_answer == to_wheat_field_answer:
			await _run_dialogue("train_right_answer")
			AudioManager.fade_out(AudioManager.Ambience_train)
			await TransitionManager.fade_out()
			get_tree().change_scene_to_file("res://area_5/wheat_fields.tscn")
			TransitionManager.fade_in()
		elif input_answer == to_corridor_answer:
			await _run_dialogue("train_right_answer")
			AudioManager.fade_out(AudioManager.Ambience_train)
			await TransitionManager.fade_out()
			get_tree().change_scene_to_file("res://area_4/corridors.tscn")
			TransitionManager.fade_in()
		else: #wrong answer
			await _run_dialogue("train_wrong_answer")
			input_answer.clear()

	#print(input_answer)



func _on_timer_timeout() -> void: #end of the line
	AudioManager.fade_out(AudioManager.Ambience_train)
	await TransitionManager.fade_out()
	TransitionManager.fade_in()
	AudioManager.fade_in(AudioManager.Music_Dissociation)
	await _run_dialogue("lovemeter_event_3")
	
	Game.flags["home_stage"] += 1 #3
	Game.flags["lovemeterstage"] += 2 #6
	Game.flags["lovemeter_event3"] = true
	
	AudioManager.fade_out(AudioManager.Music_Dissociation, 2)

	await TransitionManager.fade_to_awake()
	get_tree().change_scene_to_file("res://area_0/area0_1.tscn")
	TransitionManager.fade_to_awake_end()
	
