extends CanvasLayer

const CONFIRM_POPUP = preload("res://game_resources/confirm_popup.tscn")

@onready var slot_nodes: Array = $Anchor/VBoxContainer.get_children().filter(
	func(n): return n.has_signal("chosen"))

var busy := false


func _ready() -> void:
	for i in slot_nodes.size():
		slot_nodes[i].slot = i + 1
		slot_nodes[i].chosen.connect(_on_slot_chosen)
	SaveManager.game_saved.connect(refresh_slots)
	refresh_slots()
	slot_nodes[0].focus_button()


func _unhandled_input(event: InputEvent) -> void:
	if busy:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()


func refresh_slots() -> void:
	for s in slot_nodes:
		s.show_filled(SaveManager.slot_exists(s.slot))


func _on_slot_chosen(slot_index: int) -> void:
	
	if busy:
		return
	busy = true

	var previous_focus = get_viewport().gui_get_focus_owner()

	if SaveManager.slot_exists(slot_index):
		var popup = CONFIRM_POPUP.instantiate()
		add_child(popup)
		popup.set_label("Overwrite Save?")

		var overwrite: bool = await popup.answered

		if not overwrite:
			_finish(previous_focus)
			return

	SaveManager.save_game(slot_index)
	_finish(previous_focus)


func _finish(previous_focus) -> void:
	busy = false
	await get_tree().process_frame
	if is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree():
		previous_focus.grab_focus()
