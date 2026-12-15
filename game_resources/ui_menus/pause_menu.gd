extends CanvasLayer

@onready var default_focus: TextureButton = $Anchor/Panel/VBoxContainer/Save
var hidden_nodes = []
var previous_focus: Control
@onready var lovemeter_gauge: TextureProgressBar = $Anchor/LovemeterGauge/TextureProgressBar

const CONFIRM_POPUP = preload("res://game_resources/confirm_popup.tscn")


func _ready() -> void:
	%Inventory.disabled = not Game.can_open_inventory()
	lovemeter_gauge.value = Game.flags.get("lovemeterstage")
	default_focus.grab_focus()
	pass # Replace with function body.

func _unhandled_input(event: InputEvent) -> void:
	if not hidden_nodes.is_empty():
		return
	if event.is_action_pressed("pause"):
		get_tree().paused = false
		Game.set_state(Game.State.EXPLORATION)
		queue_free()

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

func _on_credits_pressed() -> void:
	AudioManager.UI_accept.play()
	open_screen("res://game_resources/ui_menus/credits_menu.tscn")

func _on_save_pressed() -> void:
	AudioManager.UI_accept.play()
	open_screen("res://game_resources/ui_menus/save_menu.tscn")
	pass # Replace with function body.


func _on_inventory_pressed() -> void:
	AudioManager.UI_accept.play()
	open_screen("res://game_resources/ui_menus/inventory_menu.tscn")
	pass # Replace with function body.


func _on_options_pressed() -> void:
	AudioManager.UI_accept.play()
	open_screen("res://game_resources/ui_menus/options_menu.tscn")

func _on_exit_pressed() -> void:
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

func _on_save_focus_entered() -> void:
	AudioManager.UI_select.play()


func _on_inventory_focus_entered() -> void:
	AudioManager.UI_select.play()


func _on_options_focus_entered() -> void:
	AudioManager.UI_select.play()


func _on_exit_focus_entered() -> void:
	AudioManager.UI_select.play()

func _on_credits_focus_entered() -> void:
	AudioManager.UI_select.play()
