extends Node2D
@onready var note: TileMapLayer = $RulesPuzzle/Note
@onready var base: TileMapLayer = $RulesPuzzle/Base

@onready var _3_flowers: TileMapLayer = $"Ysort/FlowerPuzzle/3Flowers"
@onready var many_flowers: TileMapLayer = $Ysort/FlowerPuzzle/ManyFlowers
@onready var _2_flowers: TileMapLayer = $"Ysort/FlowerPuzzle/2Flowers"

@onready var player: Player = $Ysort/Player
@onready var start: Marker2D = $Start

@onready var block_up: TileMapLayer = $Ysort/BlockUp

@onready var instruction_flowers: Area2D = $InstructionFlowers
@onready var blue_flower: Area2D = $BlueFlower
@onready var red_flower: Area2D = $RedFlower
@onready var white_flower: Area2D = $WhiteFlower
@onready var white_flower_alt: Area2D = $WhiteFlowerAlt


@onready var distractions_1: TileMapLayer = $Ysort/Distractions1
@onready var distractions_2: TileMapLayer = $Ysort/Distractions2


var current_floor = 0

var instruction_puzzle_stage = 0
var flower_puzzle_stage = 0

var watch_running = false

var going_down_sequence = ["up","down","up","down"]


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_tilemap_state(block_up, Game.flags["lovemeter_event2"])
	#print(Game.flags["lovemeter_event2"])
	Game.interacted.connect(_on_interacted)
	reset_floor()
	pass # Replace with function body.

func reset_floor() -> void:
	player.position = start.position
	
	current_floor = 0
	$FloorNumber.set_text(str(current_floor))
	
	instruction_puzzle_stage = 0
	flower_puzzle_stage = 0
	watch_running = false
	
	set_tilemap_state(base, true)
	
	#instructions
	set_tilemap_state(note, false)

	$Instruction.disable()
	
	set_tilemap_state(distractions_1, false)
	set_tilemap_state(distractions_2, false)

	#flowers
	$InstructionFlowers.disable()
	$BlueFlower.disable()
	$RedFlower.disable()
	$WhiteFlower.disable()
	$WhiteFlowerAlt.disable()
	
	set_tilemap_state(_3_flowers, false)
	set_tilemap_state(many_flowers, false)
	set_tilemap_state(_2_flowers, false)

func set_floor_instructions() -> void:
	set_tilemap_state(note, true)
	set_tilemap_state(base, false)

	$Instruction.enable()
	
	match instruction_puzzle_stage:
		3: watch_running = true
		5: set_tilemap_state(distractions_1, true) #distractions 1
		6: 
			set_tilemap_state(distractions_2, true)
			$BlueFlower.enable()
			$RedFlower.enable()
			$WhiteFlower.enable()

func set_floor_flowers() -> void:
	set_tilemap_state(block_up, false)
	set_tilemap_state(base, false)
	if flower_puzzle_stage == 1: #note that explain puzzle
		set_tilemap_state(note, true)
		$InstructionFlowers.enable()
	else:
		$InstructionFlowers.disable()
		set_tilemap_state(note, false)
	
	match flower_puzzle_stage:
		1:
			set_tilemap_state(_2_flowers, true)
			$RedFlower.enable()
			$BlueFlower.enable()
		2:
			pass
		3:
			set_tilemap_state(_2_flowers, false)
			set_tilemap_state(_3_flowers, true)
			$WhiteFlower.enable()
		4:
			set_tilemap_state(_3_flowers, false)
			set_tilemap_state(many_flowers, true)
			$WhiteFlower.disable()
			$WhiteFlowerAlt.enable()
	
	
func _run_dialogue(timeline: String) -> void:
	Game.set_state(Game.State.CUTSCENE)
	Dialogic.start(timeline)
	await Dialogic.timeline_ended
	Game.set_state(Game.State.EXPLORATION)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("run") and watch_running:
		AudioManager.UI_cancel.play()
		reset_floor()

func start_instruction_puzzle() -> void:
	instruction_puzzle_stage = 1
	set_floor_instructions()


func start_flower_puzzle() -> void:
	flower_puzzle_stage = 1
	set_floor_flowers()


func set_tilemap_state(layer: TileMapLayer, active: bool) -> void:
	layer.visible = active
	layer.collision_enabled = active

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _on_interacted(id: String) -> void:
	if current_floor == 0: #base
		match id:
			"up":
				TransitionManager.start_transition_scene() 
				current_floor = current_floor + 1
				player.position = start.position
				$FloorNumber.set_text(str(current_floor))
				start_instruction_puzzle()
				TransitionManager.finish_transition_scene()
				
			"down":
				TransitionManager.start_transition_scene() 
				current_floor = current_floor - 1
				player.position = start.position
				$FloorNumber.set_text(str(current_floor))
				start_flower_puzzle()
				TransitionManager.finish_transition_scene()
	elif instruction_puzzle_stage > 0: #puzzle is instructions
		match id:
			"instruction":
				match instruction_puzzle_stage:
					1:_run_dialogue("instruction_1")
					2:_run_dialogue("instruction_2")
					3:_run_dialogue("instruction_3")
					4:_run_dialogue("instruction_4")
					5:_run_dialogue("instruction_5")
					6:_run_dialogue("instruction_6")
			"flower_blue":
				TransitionManager.start_transition_scene()
				AudioManager.UI_cancel.play()
				reset_floor()
				TransitionManager.finish_transition_scene()
			"flower_red":
				TransitionManager.start_transition_scene()
				AudioManager.UI_cancel.play()
				reset_floor()
				TransitionManager.finish_transition_scene()
			"flower_white":
				TransitionManager.start_transition_scene()
				AudioManager.UI_cancel.play()
				reset_floor()
				TransitionManager.finish_transition_scene()
			"down":
				TransitionManager.start_transition_scene()
				if instruction_puzzle_stage == 1:
					AudioManager.UI_cancel.play()
					reset_floor()
					TransitionManager.finish_transition_scene()
					return
				elif instruction_puzzle_stage >= 4 and current_floor%2 != 0:
					AudioManager.UI_cancel.play()
					reset_floor()
					TransitionManager.finish_transition_scene()
					return
				elif instruction_puzzle_stage >= 6:
					Game.set_state(Game.State.CUTSCENE)
					await TransitionManager.fade_out()
					get_tree().change_scene_to_file("res://area_2/hilltop.tscn")
					TransitionManager.fade_in()
					Game.set_state(Game.State.EXPLORATION)
					return
				else:
					current_floor = current_floor + 1
					instruction_puzzle_stage += 1
					set_floor_instructions()
					player.position = start.position
					$FloorNumber.set_text(str(current_floor))
					TransitionManager.finish_transition_scene()
					return
				
			"up":
				TransitionManager.start_transition_scene()
				if instruction_puzzle_stage >= 4 and current_floor%2 == 0:
					AudioManager.UI_cancel.play()
					reset_floor()
					TransitionManager.finish_transition_scene()
					return
				else:
					current_floor = current_floor + 1
					instruction_puzzle_stage += 1
					set_floor_instructions()
					player.position = start.position
					$FloorNumber.set_text(str(current_floor))
					TransitionManager.finish_transition_scene()
					return
					
#-------------
	elif flower_puzzle_stage > 0: #puzzle is flowers
		match id:
			"up":
				if going_down_sequence[flower_puzzle_stage-1] != id:
					AudioManager.UI_cancel.play()
					reset_floor()
					return
				TransitionManager.start_transition_scene() 
				current_floor = current_floor - 1
				player.position = start.position
				$FloorNumber.set_text(str(current_floor))
				flower_puzzle_stage = flower_puzzle_stage + 1
				set_floor_flowers()
				TransitionManager.finish_transition_scene()
			"down":
				if going_down_sequence[flower_puzzle_stage-1] != id:
					AudioManager.UI_cancel.play()
					reset_floor()
					return
				if len(going_down_sequence) == flower_puzzle_stage:
					Game.set_state(Game.State.CUTSCENE)
					await TransitionManager.fade_out()
					get_tree().change_scene_to_file("res://area_2/city_underground.tscn")
					TransitionManager.fade_in()
					Game.set_state(Game.State.EXPLORATION)
					return
				TransitionManager.start_transition_scene() 
				current_floor = current_floor - 1
				player.position = start.position
				$FloorNumber.set_text(str(current_floor))
				flower_puzzle_stage = flower_puzzle_stage + 1
				set_floor_flowers()
				TransitionManager.finish_transition_scene()
			#----------------
			"instruction_flowers": 
				match flower_puzzle_stage:
					1: _run_dialogue("instruction_flowers")
			"flower_blue":
				match flower_puzzle_stage:
					1: _run_dialogue("flower_blue1")
					2: _run_dialogue("flower_blue2")
					3: _run_dialogue("flower_blue3")
					4: _run_dialogue("flower_blue4")
			"flower_red":
				match flower_puzzle_stage:
					1: _run_dialogue("flower_red1")
					2: _run_dialogue("flower_red2")
					3: _run_dialogue("flower_red3")
					4: _run_dialogue("flower_red4")
			"flower_white":
				match flower_puzzle_stage:
					1: pass
					2: pass
					3: _run_dialogue("flower_white3")
					4: _run_dialogue("flower_red4")
			
	

		
