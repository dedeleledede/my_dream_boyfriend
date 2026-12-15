extends CanvasLayer

@onready var true_button: TextureButton = %TrueButton
@onready var false_button: TextureButton = %FalseButton

signal answered(value: bool)
@onready var question_label: Label = %Question  

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	true_button.grab_focus()
	pass # Replace with function body.

#to quit with ui cancel
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		false_button.grab_focus()
		get_viewport().set_input_as_handled()

func set_label(text: String) -> void:
	question_label.text = text

func _on_true_button_pressed() -> void:
	answered.emit(true)
	queue_free()

func _on_false_button_pressed() -> void:
	answered.emit(false)
	queue_free()
