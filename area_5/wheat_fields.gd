extends Node2D

const CONFIRM_POPUP = preload("res://game_resources/confirm_popup.tscn")

@onready var ground_entry: TileMapLayer = $Background/GroundEntry
@onready var ground_c_4: TileMapLayer = $Background/GroundC4
@onready var ground_b_2: TileMapLayer = $Background/GroundB2
@onready var ground_e_2: TileMapLayer = $Background/GroundE2

@onready var furniture_entry: TileMapLayer = $Ysort/FurnitureEntry
@onready var wheat_entry: TileMapLayer = $Ysort/WheatEntry
@onready var furniture_d_2: TileMapLayer = $Ysort/FurnitureD2
@onready var wheat_c_4: TileMapLayer = $Ysort/WheatC4
@onready var furniture_b_2: TileMapLayer = $Ysort/FurnitureB2
@onready var wheat_b_2: TileMapLayer = $Ysort/WheatB2
@onready var furniture_b_3: TileMapLayer = $Ysort/FurnitureB3
@onready var wheat_full: TileMapLayer = $Ysort/WheatFull
@onready var wheat_e_2: TileMapLayer = $Ysort/WheatE2

const INSPECT_ITEM = preload("res://game_resources/ui_menus/inspect_item.tscn")


@onready var boyfriend: CharacterBody2D = $Ysort/Boyfriend
@onready var player: Player = $Ysort/Player

#map pos:
const grid = [
["Wr","Wr","Wr","Wr","Wr"],
["Wr","B2","B3","Wr","Wr"],
["Wr","Ge","Ge","C4","Wr"],
["Ge","D2","Wr","Wr","Wr"],
["Ge","E2","St","Wr","Wr"],
]
#Ge = generic
#Wr = wrong
#St= start 2, 4

var wrong_counter = 0

var block_wrong = false

const directions = {
	"left": Vector2i(-1, 0),
	"right": Vector2i(1, 0),
	"up": Vector2i(0, -1),
	"down": Vector2i(0, 1),
}

var current_pos := Vector2i(2,4)
# y = 2, x = 4

@onready var cutscene_player: AnimationPlayer = $CutscenePlayer
signal dialogue_requested()
func emit_event() -> void:
	dialogue_requested.emit()

func _ready() -> void:
	Game.set_world(Game.World.DREAM)
	current_pos = str_to_var(Game.flags.get("current_pos_maze"))
	if current_pos != Vector2i(2,4):
		update_pos()
	else:
		reset_map()
	Game.interacted.connect(_on_interacted)
	if not Game.flags.get("intro_wheat_fields"):
		_run_dialogue("intro_wheat_fields")
		Game.flags["intro_wheat_fields"] = true

func update_pos() -> void:
	var checked_cell = check_cell(current_pos)
	
	match checked_cell:
		"St": 
			reset_map()
		"Ge":
			set_map_generic()
		"D2":
			set_map_D2()
		"B2":
			set_map_B2()
		"B3":
			set_map_B3()
		"E2":
			set_map_E2()
					

	
func set_map_D2() -> void:
	
	$EntryDown.enable()
	$GoToTrain.disable()
	if not Inventory.has_item("note_fields"):
		$TakeNote.disable()
	$NoteOnGround.visible = false
	
	set_tilemap_state(ground_entry, false)
	set_tilemap_state(ground_c_4, false)
	set_tilemap_state(ground_b_2, false)
	set_tilemap_state(ground_e_2, false)
	
	set_tilemap_state(furniture_entry, false)
	set_tilemap_state(wheat_entry, false)
	set_tilemap_state(furniture_d_2, true)
	set_tilemap_state(wheat_c_4, false)
	set_tilemap_state(furniture_b_2, false)
	set_tilemap_state(wheat_b_2, false)
	set_tilemap_state(furniture_b_3, false)
	set_tilemap_state(wheat_full, true)
	set_tilemap_state(wheat_e_2, false)
	
	boyfriend.visible = false
	var bfcollision = boyfriend.get_node("CollisionShape2D")
	bfcollision.set_deferred("disabled", true)
	
	

func set_map_C4() -> void:
	#if lovemeter isnt almost full (8), the player wont enter
	
	$EntryDown.enable()
	$GoToTrain.disable()
	if not Inventory.has_item("note_fields"):
		$TakeNote.disable()
	$NoteOnGround.visible = false
	
	set_tilemap_state(ground_entry, false)
	set_tilemap_state(ground_c_4, true)
	set_tilemap_state(ground_b_2, false)
	set_tilemap_state(ground_e_2, false)
	
	set_tilemap_state(furniture_entry, false)
	set_tilemap_state(wheat_entry, false)
	set_tilemap_state(furniture_d_2, false)
	set_tilemap_state(wheat_c_4, true)
	set_tilemap_state(furniture_b_2, false)
	set_tilemap_state(wheat_b_2, false)
	set_tilemap_state(furniture_b_3, false)
	set_tilemap_state(wheat_full, false)
	set_tilemap_state(wheat_e_2, false)
	
	boyfriend.visible = true
	var bfcollision = boyfriend.get_node("CollisionShape2D")
	bfcollision.set_deferred("disabled", false)
	
	
	Game.set_state(Game.State.CUTSCENE)
	AudioManager.fade_in(AudioManager.Music_Who_Are_You)
	
	cutscene_player.play("cutscene_to_dream_ending")
	await dialogue_requested
	cutscene_player.pause()
	
	Dialogic.start("lovemeter_event5")
	await Dialogic.timeline_ended
	
	AudioManager.fade_out(AudioManager.Music_Who_Are_You, 2)
	Game.flags["lovemeterstage"] += 2 #10
	Game.flags["lovemeter_event5"] = true
	Game.flags["home_stage"] = 4 #ending
	
	await TransitionManager.fade_to_awake()
	
	get_tree().change_scene_to_file("res://area_0/area0_2.tscn")
	TransitionManager.fade_to_awake_end()
	
	
	Game.set_state(Game.State.EXPLORATION)

func set_map_B3() -> void:
	$EntryDown.enable()
	$GoToTrain.disable()
	if not Inventory.has_item("note_fields"):
		$TakeNote.disable()
	$NoteOnGround.visible = false
	
	set_tilemap_state(ground_entry, false)
	set_tilemap_state(ground_c_4, false)
	set_tilemap_state(ground_b_2, false)
	set_tilemap_state(ground_e_2, false)
	
	set_tilemap_state(furniture_entry, false)
	set_tilemap_state(wheat_entry, false)
	set_tilemap_state(furniture_d_2, false)
	set_tilemap_state(wheat_c_4, false)
	set_tilemap_state(furniture_b_2, false)
	set_tilemap_state(wheat_b_2, false)
	set_tilemap_state(furniture_b_3, true)
	set_tilemap_state(wheat_full, true)
	set_tilemap_state(wheat_e_2, false)
	
	boyfriend.visible = false
	var bfcollision = boyfriend.get_node("CollisionShape2D")
	bfcollision.set_deferred("disabled", true)

func set_map_B2() -> void:
	$EntryDown.enable()
	$GoToTrain.disable()
	$GoToCabin.enable()
	if not Inventory.has_item("note_fields"):
		$TakeNote.disable()
	$NoteOnGround.visible = false
	
	if not Game.flags.get("intro_cabin"):
		_run_dialogue("intro_cabin")
		Game.flags["intro_cabin"] = true
	
	set_tilemap_state(ground_entry, false)
	set_tilemap_state(ground_c_4, false)
	set_tilemap_state(ground_b_2, true)
	set_tilemap_state(ground_e_2, false)
	
	set_tilemap_state(furniture_entry, false)
	set_tilemap_state(wheat_entry, false)
	set_tilemap_state(furniture_d_2, false)
	set_tilemap_state(wheat_c_4, false)
	set_tilemap_state(furniture_b_2, true)
	set_tilemap_state(wheat_b_2, true)
	set_tilemap_state(furniture_b_3, false)
	set_tilemap_state(wheat_full, false)
	set_tilemap_state(wheat_e_2, false)
	
	boyfriend.visible = false
	var bfcollision = boyfriend.get_node("CollisionShape2D")
	bfcollision.set_deferred("disabled", true)

func set_map_generic() -> void:
	$EntryDown.enable()
	$GoToTrain.disable()
	if not Inventory.has_item("note_fields"):
		$TakeNote.disable()
	$NoteOnGround.visible = false
	
	set_tilemap_state(ground_entry, false)
	set_tilemap_state(ground_c_4, false)
	set_tilemap_state(ground_b_2, false)
	set_tilemap_state(ground_e_2, false)
	
	set_tilemap_state(furniture_entry, false)
	set_tilemap_state(wheat_entry, false)
	set_tilemap_state(furniture_d_2, false)
	set_tilemap_state(wheat_c_4, false)
	set_tilemap_state(furniture_b_2, false)
	set_tilemap_state(wheat_b_2, false)
	set_tilemap_state(furniture_b_3, false)
	set_tilemap_state(wheat_full, true)
	set_tilemap_state(wheat_e_2, false)
	
	boyfriend.visible = false
	var bfcollision = boyfriend.get_node("CollisionShape2D")
	bfcollision.set_deferred("disabled", true)

func set_map_E2() -> void:
	if not Inventory.has_item("note_fields"):
		$NoteOnGround.visible = true
		$TakeNote.enable()
	else:
		$NoteOnGround.visible = false
		
	$EntryDown.enable()
	$GoToTrain.disable()
	$GoToCabin.disable()
	
	set_tilemap_state(ground_entry, false)
	set_tilemap_state(ground_c_4, false)
	set_tilemap_state(ground_b_2, false)
	set_tilemap_state(ground_e_2, true)
	
	set_tilemap_state(furniture_entry, false)
	set_tilemap_state(wheat_entry, false)
	set_tilemap_state(furniture_d_2, false)
	set_tilemap_state(wheat_c_4, false)
	set_tilemap_state(furniture_b_2, false)
	set_tilemap_state(wheat_b_2, false)
	set_tilemap_state(furniture_b_3, false)
	set_tilemap_state(wheat_full, false)
	set_tilemap_state(wheat_e_2, true)


func reset_map() -> void:
	$EntryDown.disable()
	$GoToTrain.enable()
	$GoToCabin.disable()
	if not Inventory.has_item("note_fields"):
		$TakeNote.disable()
	$NoteOnGround.visible = false
	
	if not block_wrong:
		match wrong_counter:
			1: _run_dialogue("wrong_1_fields")
			2: 
				_run_dialogue("wrong_2_fields")
				block_wrong = true
			

	set_tilemap_state(ground_entry, true)
	set_tilemap_state(ground_c_4, false)
	set_tilemap_state(ground_b_2, false)
	set_tilemap_state(ground_e_2, false)
	
	set_tilemap_state(furniture_entry, true)
	set_tilemap_state(wheat_entry, true)
	set_tilemap_state(furniture_d_2, false)
	set_tilemap_state(wheat_c_4, false)
	set_tilemap_state(furniture_b_2, false)
	set_tilemap_state(wheat_b_2, false)
	set_tilemap_state(furniture_b_3, false)
	set_tilemap_state(wheat_full, false)
	set_tilemap_state(wheat_e_2, false)
	
	boyfriend.visible = false
	var bfcollision = boyfriend.get_node("CollisionShape2D")
	bfcollision.set_deferred("disabled", true)

func check_cell(pos: Vector2i) -> String:
	# note: vector2i is [y,x]
	if pos.y < 0 or pos.y >= grid.size() or pos.x < 0 or pos.x >= grid[pos.y].size():
		return "Wr"
	return grid[pos.y][pos.x]

#func _process(_delta: float) -> void:
	#if wrong_counter == 1:
		#print('1')
	#pass

func set_tilemap_state(layer: TileMapLayer, active: bool) -> void:
	layer.visible = active
	layer.collision_enabled = active

func _run_dialogue(timeline: String) -> void:
	Game.set_state(Game.State.CUTSCENE)
	Dialogic.start(timeline)
	await Dialogic.timeline_ended
	Game.set_state(Game.State.EXPLORATION)

func _on_interacted(id: String) -> void:
	print(id)
	if id == "go_to_train":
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
	elif id == "go_to_cabin":
		AudioManager.SFX_door_open.play()
		TransitionManager.start_transition_scene()
		get_tree().change_scene_to_file("res://area_5/cabin.tscn")
		TransitionManager.finish_transition_scene()
		return
		
	elif id == "take_note_wheat":
		Inventory.add_item("note_fields")
		
		Game.set_state(Game.State.MENU)
		var inspect_item = INSPECT_ITEM.instantiate()
		add_child(inspect_item)
		inspect_item.inspect("note_fields")
		await inspect_item.inspection_closed
		
		Game.set_state(Game.State.EXPLORATION)
		
		$NoteOnGround.visible = false
		return

	TransitionManager.start_transition_scene()

	var checked_cell = check_cell(current_pos + directions[id])
	
	if checked_cell == "Wr":
		wrong_counter += 1
		current_pos = Vector2i(2, 4)
		Game.flags["current_pos_maze"] = var_to_str(current_pos)
		reset_map()
		player.position = $DownMarker.position
	else:
		current_pos += directions[id]
		Game.flags["current_pos_maze"] = var_to_str(current_pos)
		match checked_cell:
			"St": 
				reset_map()
			"Ge":
				set_map_generic()
			"D2":
				set_map_D2()
			"B2":
				set_map_B2()
			"B3":
				set_map_B3()
			"E2":
				set_map_E2()
			"C4":
				if Game.flags["lovemeterstage"] >= 8:
					set_map_C4()
				else:
					current_pos += Vector2i(-1, 0)
					player.position = $RightMarker.position
					player.play_anim("idle_left")
					_run_dialogue("not_enough_lovemeter")
					TransitionManager.finish_transition_scene()
					return
					
		match id:
			"left":
				player.position = $RightMarker.position
			"right":
				player.position = $LeftMarker.position
			"up":
				player.position = $DownMarker.position
			"down":
				player.position = $UpMarker.position
		
	TransitionManager.finish_transition_scene()
	
	
	
	
	
	
