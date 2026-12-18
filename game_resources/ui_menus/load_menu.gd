extends CanvasLayer

@onready var slot_nodes: Array = $Anchor/VBoxContainer.get_children().filter(
	func(n): return n.has_signal("chosen"))
var loading := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in slot_nodes.size():
		slot_nodes[i].slot = i + 1
		slot_nodes[i].chosen.connect(_on_slot_chosen)
	refresh_slots()
	slot_nodes[0].focus_button()


func _on_slot_chosen(slot_index: int) -> void:
	if loading:
		return
		
	loading = true

	if not SaveManager.load_game(slot_index):
		loading = false
		return

	var path: String = SaveManager.data["current_scene"]

	var tree := get_tree()
	TransitionManager.fade_out()
	await TransitionManager.transition_in_complete
	tree.paused = false
	Game.set_state(Game.State.EXPLORATION)
	if Game.pause_menu != null:
		Game.close_pause()
	tree.paused = false
	
	AudioManager.fade_out(AudioManager.Music_By_your_side, 2)
	
	tree.change_scene_to_file(path)
	TransitionManager.finish_transition_scene()

func refresh_slots() -> void:
	for s in slot_nodes:
		s.show_filled(SaveManager.slot_exists(s.slot))

func _input(event: InputEvent) -> void:
	if loading:
		return
	#if event is InputEventKey and event.pressed and not event.echo:
		#if event.keycode == KEY_K:
			#create_dummy_save()
			#get_viewport().set_input_as_handled()

	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()

	

#func create_dummy_save() -> void:
	#SaveManager.store_player_state("res://area_0/area0_1.tscn", Vector2(100, 200))
	#SaveManager.data["consumed_interactables"]["test_interactable"] = true
#
	#if SaveManager.save_game():
		#print("Dummy save created")
	
