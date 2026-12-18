extends CanvasLayer
@onready var new_game: Button = $MarginContainer/VBoxContainer/NewGame
var hidden_nodes = []
var previous_focus: Control

const CONFIRM_POPUP = preload("res://game_resources/confirm_popup.tscn")
var mute_focus_sound := true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	AudioManager.fade_in(AudioManager.Music_By_your_side)
	new_game.grab_focus()
	mute_focus_sound = false
	pass # Replace with function body.

func open_screen(path: String) -> void:
	previous_focus = get_viewport().gui_get_focus_owner()
	hidden_nodes = get_children().filter(func(n): return n is CanvasItem and n.visible)
	for n in hidden_nodes:
		n.hide()
	var screen = load(path).instantiate()
	add_child(screen)
	screen.tree_exited.connect(show_menu)
	
func show_menu() -> void:
	for n in hidden_nodes:
		n.show()
	hidden_nodes.clear()
	if is_instance_valid(previous_focus):
		previous_focus.grab_focus()

#----------- button presses

func _on_new_game_pressed() -> void:
	SaveManager.new_game()
	
	AudioManager.fade_out(AudioManager.Music_By_your_side, 2)
	var tree := get_tree()
	TransitionManager.fade_out()
	AudioManager.UI_new_game.play()
	await TransitionManager.transition_in_complete
	await AudioManager.UI_new_game.finished
	tree.change_scene_to_file("res://area_0/area0_1.tscn")
	TransitionManager.finish_transition_scene()


func _on_load_pressed() -> void:
	AudioManager.UI_accept.play()
	print("pressed: options")
	open_screen("res://game_resources/ui_menus/load_menu.tscn")


func _on_options_pressed() -> void:
	AudioManager.UI_accept.play()
	print("pressed: options")
	open_screen("res://game_resources/ui_menus/options_menu.tscn")


func _on_quit_pressed() -> void:
	previous_focus = get_viewport().gui_get_focus_owner()

	var exit_return = CONFIRM_POPUP.instantiate()
	add_child(exit_return)
	exit_return.set_label("Exit Game?")

	var quit: bool = await exit_return.answered

	if quit:
		get_tree().quit()
	elif is_instance_valid(previous_focus):
		previous_focus.grab_focus()

#----------- button selection

func _on_new_game_focus_entered() -> void:
	if mute_focus_sound:
		return
	AudioManager.UI_select.play()


func _on_load_focus_entered() -> void:
	AudioManager.UI_select.play()


func _on_options_focus_entered() -> void:
	AudioManager.UI_select.play()


func _on_quit_focus_entered() -> void:
	AudioManager.UI_select.play()
