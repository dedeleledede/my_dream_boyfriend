extends Control

signal chosen(slot_index: int)

@export var load_mode := false
var slot := 1

@onready var empty_slot: TextureButton = $EmptySlot
@onready var filled_slot: TextureButton = $FilledSlot

@onready var save_question: Label = $EmptySlot/SaveQuestion
@onready var overwrite_question: Label = $FilledSlot/OverwriteQuestion

@onready var lovemeter_gauge: TextureProgressBar = $FilledSlot/LovemeterGauge/TextureProgressBar


func show_filled(filled: bool) -> void:
	var had_focus := empty_slot.has_focus() or filled_slot.has_focus()
	empty_slot.visible = not filled
	filled_slot.visible = filled
	lovemeter_gauge.get_parent_control().visible = filled
	if filled:
		lovemeter_gauge.value = SaveManager.get_slot_lovemeter(slot)
	if had_focus:
		focus_button()


func focus_button() -> void:
	(filled_slot if filled_slot.visible else empty_slot).grab_focus()


func _on_empty_slot_pressed() -> void:
	if load_mode:
		return
	chosen.emit(slot)


func _on_filled_slot_pressed() -> void:
	chosen.emit(slot)


#-------------------------

func _on_empty_slot_focus_entered() -> void:
	if load_mode:
		return
	save_question.visible = true

func _on_empty_slot_focus_exited() -> void:
	if load_mode:
		return
	save_question.visible = false

func _on_empty_slot_mouse_entered() -> void:
	if load_mode:
		return
	save_question.visible = true

func _on_empty_slot_mouse_exited() -> void:
	if load_mode:
		return
	save_question.visible = false


#--------------------------------------

func _on_filled_slot_focus_entered() -> void:
	overwrite_question.visible = not load_mode

func _on_filled_slot_mouse_entered() -> void:
	overwrite_question.visible = not load_mode


#------------------

func _on_filled_slot_focus_exited() -> void:
	overwrite_question.visible = false

func _on_filled_slot_mouse_exited() -> void:
	overwrite_question.visible = false
