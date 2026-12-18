extends Node

@onready var pause_menu_scene: PackedScene = preload("res://game_resources/ui_menus/pause_menu.tscn")
var pause_menu: Node = null

#stuff to save

#var DEFAULT_FLAGS := {
	#"boyfriend_talk_index": 0,
	#"lovemeterstage": 1,
	#"home_stage": 1,  #home state is divided by stages to progress
	#"bf_dialogue_available": false,
	#"home_event1_1": false,
	#"home_event1_2": true, #setting it to true first to lock it until requirements are met 
	#"home_event1_3": true, #notice how subsequential events in the same area are locked
	#"home_event2_1": false,
	#"home_event2_2": false,
	#"home_event3_1": false,
	#"home_event3_2": false,
	#"home_event4_1": false,
	#"home_event5_1": false,
	#"ending_event_dream": false,
	#"ending_event_nightmare": false,
	#"ending_event_lucid":false}

var DEFAULT_FLAGS := {
	"boyfriend_talk_index": 0,
	"lovemeterstage": 0,
	"home_stage": 1,  #home state is divided by stages to progress
	"bf_dialogue_available": false,
	"home_event1_1": false,
	"home_event1_2": true, #setting it to true first to lock it until requirements are met 
	"home_event1_3": true, #notice how subsequential events in the same area are locked
	"home_event2_1": false,
	"home_event2_2": false,
	"home_event3_1": false,
	"home_event3_2": false,
	"home_event4_1": false,
	"home_event5_1": false,
	"lovemeter_event1": false,
	"lovemeter_event2": false,
	"lovemeter_event3": false,
	"lovemeter_event4": false,
	"lovemeter_event5": false,
	"intro_wheat_fields": false,
	"intro_prairies": false,
	"intro_cabin": false,
	"picked_phone": false,
	"saw_chase": false,
	"after_chase": false,
	"current_pos_maze": var_to_str(Vector2i(2,4)),
	"ending_event_dream": false,
	"ending_event_nightmare": false,
	"ending_event_lucid":false}
	
#----------------------
#consumed are interactables that are destroyable on use and have been destroyed
var consumed_interactables: Dictionary = {}
#unlocked are interactables that need something to happen before being interactable
var unlocked_interactables: Dictionary = {}

var flags: Dictionary = DEFAULT_FLAGS.duplicate(true)

#----- saving

func reset_progress() -> void:
	flags = DEFAULT_FLAGS.duplicate(true)
	consumed_interactables = {}
	unlocked_interactables = {}
	set_world(World.AWAKE)

func get_save_data() -> Dictionary:
	return {
		"flags": flags.duplicate(true),
		"consumed_interactables": consumed_interactables.duplicate(true),
		"unlocked_interactables": unlocked_interactables.duplicate(true),
		"world": world
	}

func load_save_data(saved: Dictionary) -> void:
	reset_progress()
	flags.merge(saved.get("flags", {}), true)
	for key in DEFAULT_FLAGS:
		if DEFAULT_FLAGS[key] is int:
			flags[key] = int(flags[key])
	consumed_interactables = saved.get("consumed_interactables", {}).duplicate(true)
	unlocked_interactables = saved.get("unlocked_interactables", {}).duplicate(true)
	set_world(int(saved.get("world", World.AWAKE)) as World)


#---------------------- interactions

signal interacted(id: String)

#----------


func mark_consumed(id: String) -> void:
	consumed_interactables[id] = true
	
func is_consumed(id: String) -> bool:
	return consumed_interactables.has(id)
	
func mark_enabled(id: String) -> void:
	unlocked_interactables[id] = true
	
func is_enabled(id: String) -> bool:
	return unlocked_interactables.has(id)

#-----------------
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if pause_menu == null:
			open_pause()
		else:
			close_pause()

func open_pause() -> void:
	if Game.state == Game.State.EXPLORATION:
		pause_menu = pause_menu_scene.instantiate()
		Game.set_state(Game.State.MENU)
		add_child(pause_menu)
		get_tree().paused = true

func close_pause() -> void:
	pause_menu.queue_free()
	pause_menu = null
	get_tree().paused = false
	Game.set_state(Game.State.EXPLORATION)

#----------------------

signal state_changed(old_state: State, new_state: State)
signal world_changed(world: World)

enum State {
	EXPLORATION,
	DIALOGUE,
	MENU,
	HIDING,
	CUTSCENE,
	TRANSITION,
	GAME_OVER
}

enum World {
	AWAKE,
	DREAM
}

var state: State = State.EXPLORATION
var world: World = World.AWAKE

func set_state(new_state: State) -> void:
	if new_state == state:
		return

	var old_state := state
	state = new_state

	state_changed.emit(old_state, new_state)


func set_world(new_world: World) -> void:
	if world == new_world:
		return

	world = new_world
	world_changed.emit(world)


func can_player_move() -> bool:
	return state == State.EXPLORATION


func can_open_inventory() -> bool:
	return (
		#state == State.EXPLORATION
		world == World.DREAM
	)
	
	
